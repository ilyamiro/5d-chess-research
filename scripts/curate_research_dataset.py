#!/usr/bin/env python3
"""Audit and curate a research-grade 5D Chess dataset from PlankfullFire/kairos-5d-chess-games
(75 strategic multi-era SPRT shards, ~616k raw games) alongside our verified human corpus.

Produces in data/curated_research_dataset/:
  1. kairos_peak_curated.jsonl.gz        - 25,000 highest-utility balanced peak-era Turn Zero games
                                           (opening-capped, timeline-regime stratified, depth-filtered)
  2. kairos_variants_and_fairy.jsonl.gz  - 100% of clean unique fairy-piece games (Unicorn, Dragon,
                                           Princess, Brawn, Common King, Royal Queen) + stratified
                                           Reversed Royalty, Two Timelines, Reversed White, Default
  3. kairos_era_ladder.jsonl.gz          - 16,000 balanced Turn Zero games (4,000 x 4 engine eras)
                                           for eval-circularity vs. search-depth convergence tests
  4. kairos_ablations.jsonl.gz           - Up to 12,000 paired games from Kairos eval-ablation SPRTs
  5. curated_ai_manifest.parquet / .csv  - Unified metadata + utility subscores for all curated AI games
  6. raw_pool_audit.json                 - Full pre- vs. post-curation audit metrics
"""

from __future__ import annotations

import csv
import gzip
import hashlib
import json
import math
import os
import re
import statistics
import time
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
HF_DIR = ROOT / "data" / "hf_kairos_games"
SPRT_DIR = HF_DIR / "sprt"
OUT_DIR = ROOT / "data" / "curated_research_dataset"

TL_RE = re.compile(r"\((-?\d+)T(-?\d+)\)")
TRAVEL_RE = re.compile(r"\((-?\d+)T(-?\d+)\)[a-h]\d+\((-?\d+)T(-?\d+)\)[a-h]\d+")

CLEAN_REASONS = {"checkmate", "stalemate", "exiled kings"}
FAULT_REASONS = {"nobestmove with legal actions", "time forfeit"}


def classify_variant(position: str) -> tuple[str, bool, int]:
    """Return (variant_name, is_fairy, init_timelines)."""
    p = position or ""
    init_tl = 2 if "even fen" in p else 1
    if "rusyksdr" in p.lower() or "rnbcqbnr" in p.lower():
        return "Fairy - Global", True, init_tl
    if "r*nbycbnr*" in p.lower() or "r*nbyk*bnr*" in p.lower():
        return "Fairy - Royal Queen & Common King", True, init_tl
    if ":0:0:b]" in p and "r*nbqk*bnr*" in p.lower() and "r*nbqk*bnr*" in p.lower():
        return "Standard - Turn Zero", False, 1
    if "size 8x8 even fen" in p and "r*nbqk*bnr*" in p.lower():
        return "Standard - Two Timelines", False, 2
    if "r*qbnk*bnr*" in p.lower() and "R*QBNK*BNR*" in p:
        return "Standard - Reversed Royalty", False, 1
    if "r*nbqk*bnr*" in p and "R*NBK*QBNR*" in p:
        return "Standard - Reversed White", False, 1
    if "r*nbqk*bnr*" in p and "R*NBQK*BNR*" in p:
        return "Standard - Default", False, 1
    # Check any fairy letters in FEN piece area
    if "fen [" in p:
        fen_part = p.split("fen ", 1)[1]
        pieces = "".join(seg.split(":")[0] for seg in fen_part.split("["))
        if any(c in pieces.lower() for c in ("u", "d", "s", "w", "c", "y")):
            return "Fairy - Other", True, init_tl
    return "Other", False, init_tl


def timeline_bin(n_tl: int) -> str:
    if n_tl <= 1:
        return "L=1"
    if n_tl == 2:
        return "L=2"
    if n_tl <= 4:
        return "L=3-4"
    if n_tl <= 7:
        return "L=5-7"
    return "L>=8"


def compute_utility(
    mean_depth: float,
    has_depths: bool,
    pv_consistency: float,
    open_eval_abs: float | None,
    n_timelines: int,
    n_time_travels: int,
    n_multi_board_actions: int,
    eval_std: float,
    eval_sign_flips: int,
    engine_actions: int,
    sprt_abs_elo: float,
) -> tuple[float, dict[str, float]]:
    """Principled composite research-value score in [0, 100]."""
    # 1. Search depth & PV reliability [0, 25]
    if has_depths and mean_depth > 0:
        u_depth = min(25.0, max(0.0, 25.0 * (mean_depth - 2.0) / 8.0)) * (0.7 + 0.3 * pv_consistency)
    else:
        u_depth = 12.0  # neutral placeholder for earlier eras without depths field

    # 2. Opening competitiveness / balance [0, 20]
    if open_eval_abs is not None:
        u_balance = 20.0 * math.exp(-((open_eval_abs / 220.0) ** 2))
    else:
        u_balance = 10.0

    # 3. Genuine 5D multiverse richness [0, 20]
    u_multiverse = (
        min(10.0, 2.5 * max(0, n_timelines - 1))
        + min(6.0, 1.5 * n_time_travels)
        + min(4.0, 0.4 * n_multi_board_actions)
    )

    # 4. Tactical / material tension [0, 15]
    u_tension = min(10.0, eval_std / 35.0) + min(5.0, 1.5 * eval_sign_flips)

    # 5. Substantive middle/endgame length [0, 10]
    u_length = 10.0 * math.exp(-(((engine_actions - 48.0) / 36.0) ** 2))

    # 6. Opponent Elo parity [0, 10]
    u_parity = 10.0 * math.exp(-((sprt_abs_elo / 10.0) ** 2))

    total = u_depth + u_balance + u_multiverse + u_tension + u_length + u_parity
    return round(total, 3), {
        "u_depth": round(u_depth, 2),
        "u_balance": round(u_balance, 2),
        "u_multiverse": round(u_multiverse, 2),
        "u_tension": round(u_tension, 2),
        "u_length": round(u_length, 2),
        "u_parity": round(u_parity, 2),
    }


def process_shard(args: tuple[str, str, str, float]) -> dict[str, Any]:
    """Stream-audit one .jsonl.gz shard and return compact per-game feature records + stats."""
    sprt_name, era_group, date_str, sprt_abs_elo = args
    path = SPRT_DIR / f"{sprt_name}.jsonl.gz"

    stats: dict[str, Any] = {
        "sprt": sprt_name,
        "era_group": era_group,
        "date": date_str,
        "sprt_abs_elo": round(sprt_abs_elo, 2),
        "raw_games": 0,
        "clean_games": 0,
        "fault_games": 0,
        "reasons": Counter(),
        "results": Counter(),
        "variants": Counter(),
        "tl_bins": Counter(),
        "depths_sum": 0.0,
        "depths_n": 0,
        "actions_sum": 0,
    }
    records: list[dict[str, Any]] = []

    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as f:
        for line_idx, line in enumerate(f):
            if not line.strip():
                continue
            obj = json.loads(line)
            stats["raw_games"] += 1

            reason = (obj.get("reason") or "unknown").strip()
            result = (obj.get("result") or "*").strip()
            pos = obj.get("position") or ""
            moves = obj.get("moves") or ""
            eng_actions = int(obj.get("actions") or 0)
            open_actions = int(obj.get("opening_actions") or 0)

            variant, is_fairy, init_tl = classify_variant(pos)
            stats["reasons"][reason] += 1
            stats["results"][result] += 1
            stats["variants"][variant] += 1
            stats["actions_sum"] += eng_actions

            is_fault = (reason in FAULT_REASONS) or reason.startswith("protocol")
            if is_fault:
                stats["fault_games"] += 1
                continue

            is_clean_term = reason in CLEAN_REASONS and result in {"1-0", "0-1", "1/2-1/2"}
            if is_clean_term:
                stats["clean_games"] += 1

            # Parse timeline/branching geometry from moves
            coords = TL_RE.findall(moves)
            if coords:
                ls = [int(c[0]) for c in coords]
                ts = [int(c[1]) for c in coords]
                n_tl = len(set(ls))
                l_span = max(ls) - min(ls) + 1
                max_t = max(ts)
            else:
                n_tl, l_span, max_t = init_tl, init_tl, 1

            tbin = timeline_bin(n_tl)
            stats["tl_bins"][tbin] += 1

            travels = TRAVEL_RE.findall(moves)
            n_travels = sum(1 for a, b, c, d in travels if a != c or b != d)

            action_chunks = [ch.strip() for ch in moves.split(" submit") if ch.strip()]
            n_multi_board = sum(1 for ch in action_chunks if ch.count("T") >= 2)

            # Opening hash & full game hash
            op_k = open_actions if open_actions > 0 else min(8, len(action_chunks))
            op_prefix = " submit ".join(action_chunks[:op_k])
            opening_hash = hashlib.md5((pos + "|" + op_prefix).encode()).hexdigest()[:12]
            game_hash = hashlib.sha256((pos + "|" + moves).encode()).hexdigest()[:16]

            # Depths & PV consistency
            depths_raw = obj.get("depths")
            has_depths = False
            mean_depth = 0.0
            p25_depth = 0.0
            if isinstance(depths_raw, list):
                ds = [float(d) for d in depths_raw if isinstance(d, (int, float)) and d > 0]
                if ds:
                    has_depths = True
                    mean_depth = sum(ds) / len(ds)
                    ds.sort()
                    p25_depth = ds[len(ds) // 4]
                    stats["depths_sum"] += mean_depth
                    stats["depths_n"] += 1

            pv_raw = obj.get("pv_played")
            pv_cons = 1.0
            if isinstance(pv_raw, list) and pv_raw:
                vals = [1 for v in pv_raw if v]
                pv_cons = len(vals) / len(pv_raw)

            # Eval trajectory (convert side-to-move scores to alternating fixed-player view)
            evals_raw = obj.get("evals")
            open_eval_abs: float | None = None
            eval_std = 0.0
            eval_max_swing = 0.0
            eval_sign_flips = 0
            mate_announced = False
            if isinstance(evals_raw, list) and evals_raw:
                fixed_non_mate: list[float] = []
                for idx_e, ev in enumerate(evals_raw):
                    if not isinstance(ev, (int, float)):
                        continue
                    if abs(ev) >= 15000:
                        mate_announced = True
                        continue
                    fv = float(ev) if (idx_e % 2 == 0) else -float(ev)
                    fixed_non_mate.append(fv)
                if fixed_non_mate:
                    open_eval_abs = abs(fixed_non_mate[0])
                    if len(fixed_non_mate) >= 2:
                        eval_std = statistics.pstdev(fixed_non_mate)
                        swings = [abs(fixed_non_mate[i] - fixed_non_mate[i - 1]) for i in range(1, len(fixed_non_mate))]
                        eval_max_swing = max(swings)
                        # Count sign flips exceeding a 60cp deadband (ignoring tiny 0-crossings)
                        last_sign = 0
                        for fv in fixed_non_mate:
                            sgn = 1 if fv > 60 else (-1 if fv < -60 else 0)
                            if sgn != 0:
                                if last_sign != 0 and sgn != last_sign:
                                    eval_sign_flips += 1
                                last_sign = sgn

            # Only retain candidates that can qualify for ANY curated split
            if not is_clean_term:
                continue
            min_act = 6 if is_fairy else 10
            if eng_actions < min_act:
                continue

            u_total, u_parts = compute_utility(
                mean_depth=mean_depth,
                has_depths=has_depths,
                pv_consistency=pv_cons,
                open_eval_abs=open_eval_abs,
                n_timelines=n_tl,
                n_time_travels=n_travels,
                n_multi_board_actions=n_multi_board,
                eval_std=eval_std,
                eval_sign_flips=eval_sign_flips,
                engine_actions=eng_actions,
                sprt_abs_elo=sprt_abs_elo,
            )

            records.append({
                "game_hash": game_hash,
                "opening_hash": opening_hash,
                "sprt": sprt_name,
                "line_idx": line_idx,
                "era_group": era_group,
                "date": date_str,
                "sprt_abs_elo": round(sprt_abs_elo, 2),
                "pair": int(obj.get("pair") or -1),
                "book_id": obj.get("book"),
                "variant": variant,
                "is_fairy": is_fairy,
                "result": result,
                "reason": reason,
                "opening_actions": open_actions,
                "engine_actions": eng_actions,
                "n_timelines": n_tl,
                "l_span": l_span,
                "max_turn": max_t,
                "timeline_bin": tbin,
                "n_time_travels": n_travels,
                "n_multi_board_actions": n_multi_board,
                "has_depths": has_depths,
                "mean_depth": round(mean_depth, 2),
                "p25_depth": round(p25_depth, 2),
                "pv_consistency": round(pv_cons, 3),
                "open_eval_abs": round(open_eval_abs, 1) if open_eval_abs is not None else -1.0,
                "eval_std": round(eval_std, 1),
                "eval_max_swing": round(eval_max_swing, 1),
                "eval_sign_flips": eval_sign_flips,
                "mate_announced": mate_announced,
                "utility": u_total,
                **u_parts,
            })

    stats["reasons"] = dict(stats["reasons"])
    stats["results"] = dict(stats["results"])
    stats["variants"] = dict(stats["variants"])
    stats["tl_bins"] = dict(stats["tl_bins"])
    return {"stats": stats, "records": records}


def select_opening_capped(
    pool: list[dict[str, Any]],
    target: int,
    max_per_opening: int,
    prefer_pairs: bool = True,
) -> list[dict[str, Any]]:
    """Select up to `target` games maximizing utility while capping opening-prefix repetition
    and preserving color-swapped (sprt, pair) halves together when both are eligible."""
    if not pool or target <= 0:
        return []

    by_pair: dict[tuple[str, int], list[dict[str, Any]]] = defaultdict(list)
    singles: list[dict[str, Any]] = []
    if prefer_pairs:
        for r in pool:
            if r["pair"] >= 0:
                by_pair[(r["sprt"], r["pair"])].append(r)
            else:
                singles.append(r)
    else:
        singles = list(pool)

    # Build selection units: complete pairs get a slight +1.5 utility bonus to favor balanced color swaps
    units: list[tuple[float, list[dict[str, Any]]]] = []
    for _, grp in by_pair.items():
        if len(grp) == 2:
            score = 0.5 * (grp[0]["utility"] + grp[1]["utility"]) + 1.5
            units.append((score, grp))
        else:
            for r in grp:
                units.append((r["utility"], [r]))
    for r in singles:
        units.append((r["utility"], [r]))

    units.sort(key=lambda x: x[0], reverse=True)

    chosen: list[dict[str, Any]] = []
    op_counts: Counter[str] = Counter()
    chosen_hashes: set[str] = set()

    for _, grp in units:
        if len(chosen) + len(grp) > target:
            if len(grp) == 2 and len(chosen) + 1 == target:
                # Take the single best half if 1 slot remains
                best_r = max(grp, key=lambda x: x["utility"])
                if best_r["game_hash"] not in chosen_hashes and op_counts[best_r["opening_hash"]] < max_per_opening:
                    chosen.append(best_r)
                    chosen_hashes.add(best_r["game_hash"])
                    op_counts[best_r["opening_hash"]] += 1
            continue
        if any(r["game_hash"] in chosen_hashes for r in grp):
            continue
        # Check opening cap
        op_needed = Counter(r["opening_hash"] for r in grp)
        if any(op_counts[oh] + cnt > max_per_opening for oh, cnt in op_needed.items()):
            continue
        for r in grp:
            chosen.append(r)
            chosen_hashes.add(r["game_hash"])
            op_counts[r["opening_hash"]] += 1
        if len(chosen) >= target:
            break

    return chosen


def select_stratified_by_timeline(
    pool: list[dict[str, Any]],
    target: int,
    bin_weights: dict[str, float],
    max_per_opening: int,
) -> list[dict[str, Any]]:
    """Stratify selection across timeline bins (`L=1`, `L=2`, `L=3-4`, `L=5-7`, `L>=8`),
    rolling any unmet quota cleanly to remaining bins while respecting opening caps."""
    by_bin: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for r in pool:
        by_bin[r["timeline_bin"]].append(r)

    selected: list[dict[str, Any]] = []
    used_hashes: set[str] = set()
    op_counts: Counter[str] = Counter()

    # Pass 1: per-bin quotas
    for tbin, w in bin_weights.items():
        q = int(round(target * w))
        cand = [r for r in by_bin.get(tbin, []) if r["game_hash"] not in used_hashes]
        picked = select_opening_capped(cand, q, max_per_opening=max(2, int(max_per_opening * max(w, 0.25))))
        for r in picked:
            if op_counts[r["opening_hash"]] < max_per_opening:
                selected.append(r)
                used_hashes.add(r["game_hash"])
                op_counts[r["opening_hash"]] += 1

    # Pass 2: fill any remaining slots from full pool respecting global opening cap
    if len(selected) < target:
        rem = [r for r in pool if r["game_hash"] not in used_hashes]
        rem.sort(key=lambda x: x["utility"], reverse=True)
        for r in rem:
            if op_counts[r["opening_hash"]] >= max_per_opening:
                continue
            selected.append(r)
            used_hashes.add(r["game_hash"])
            op_counts[r["opening_hash"]] += 1
            if len(selected) >= target:
                break

    return selected


def materialize_splits(splits: dict[str, list[dict[str, Any]]]) -> None:
    """Single sequential pass per needed shard to write curated .jsonl.gz split files."""
    # Map (sprt, line_idx) -> list of (split_name, meta_record)
    needed: dict[str, dict[int, list[tuple[str, dict[str, Any]]]]] = defaultdict(lambda: defaultdict(list))
    for sname, recs in splits.items():
        for r in recs:
            needed[r["sprt"]][r["line_idx"]].append((sname, r))

    handles = {
        sname: gzip.open(OUT_DIR / f"{sname}.jsonl.gz", "wt", encoding="utf-8")
        for sname in splits
    }
    try:
        for sprt_name, line_map in sorted(needed.items()):
            path = SPRT_DIR / f"{sprt_name}.jsonl.gz"
            with gzip.open(path, "rt", encoding="utf-8", errors="replace") as f:
                for line_idx, line in enumerate(f):
                    targets = line_map.get(line_idx)
                    if not targets:
                        continue
                    obj = json.loads(line)
                    for sname, meta in targets:
                        enriched = dict(obj)
                        enriched["_curated"] = {
                            "split": sname,
                            "game_hash": meta["game_hash"],
                            "opening_hash": meta["opening_hash"],
                            "era_group": meta["era_group"],
                            "date": meta["date"],
                            "variant": meta["variant"],
                            "is_fairy": meta["is_fairy"],
                            "n_timelines": meta["n_timelines"],
                            "l_span": meta["l_span"],
                            "max_turn": meta["max_turn"],
                            "n_time_travels": meta["n_time_travels"],
                            "n_multi_board_actions": meta["n_multi_board_actions"],
                            "mean_depth": meta["mean_depth"],
                            "open_eval_abs": meta["open_eval_abs"],
                            "eval_std": meta["eval_std"],
                            "eval_sign_flips": meta["eval_sign_flips"],
                            "utility": meta["utility"],
                        }
                        handles[sname].write(json.dumps(enriched, separators=(",", ":")) + "\n")
    finally:
        for h in handles.values():
            h.close()


def main() -> None:
    t0 = time.time()
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    selected_shards: dict[str, str] = json.loads((HF_DIR / "selected_shards.json").read_text())
    index_rows = {r["sprt"]: r for r in csv.DictReader((HF_DIR / "index.csv").open())}

    tasks = []
    for sprt_name, era_group in sorted(selected_shards.items()):
        r = index_rows[sprt_name]
        w, d, l = int(r["candidate_wins"]), int(r["draws"]), int(r["candidate_losses"])
        tot = max(1, w + d + l)
        sc = max(1e-6, min(1.0 - 1e-6, (w + 0.5 * d) / tot))
        abs_elo = abs(-400.0 * math.log10(1.0 / sc - 1.0))
        tasks.append((sprt_name, era_group, r["date"][:10], abs_elo))

    print(f"Auditing {len(tasks)} SPRT shards across {min(12, os.cpu_count() or 4)} workers...")
    shard_stats = []
    all_candidates: list[dict[str, Any]] = []
    with ProcessPoolExecutor(max_workers=min(12, os.cpu_count() or 4)) as ex:
        for res in ex.map(process_shard, tasks):
            shard_stats.append(res["stats"])
            all_candidates.extend(res["records"])

    raw_total = sum(s["raw_games"] for s in shard_stats)
    clean_total = sum(s["clean_games"] for s in shard_stats)
    fault_total = sum(s["fault_games"] for s in shard_stats)
    print(f"Scanned {raw_total:,} raw games in {time.time()-t0:.1f}s -> {len(all_candidates):,} clean eligible records.")

    # Global deduplication across ALL 75 shards (keep highest mean_depth, then utility)
    dedup: dict[str, dict[str, Any]] = {}
    for r in all_candidates:
        h = r["game_hash"]
        prev = dedup.get(h)
        if prev is None or (r["has_depths"], r["mean_depth"], r["utility"]) > (
            prev["has_depths"], prev["mean_depth"], prev["utility"]
        ):
            dedup[h] = r

    unique_pool = list(dedup.values())
    dup_removed = len(all_candidates) - len(unique_pool)
    print(f"Global dedup: {len(unique_pool):,} unique clean games ({dup_removed:,} cross/intra-shard duplicates removed).")

    # --- SPLIT 1: kairos_peak_curated (25,000 highest-utility peak Turn Zero games) ---
    peak_pool = [
        r for r in unique_pool
        if r["era_group"] == "peak_balanced"
        and r["variant"] == "Standard - Turn Zero"
        and r["has_depths"]
        and r["mean_depth"] >= 4.0
        and r["engine_actions"] >= 12
        and (r["open_eval_abs"] < 0 or r["open_eval_abs"] <= 400.0)
    ]
    tl_weights = {"L=1": 0.14, "L=2": 0.16, "L=3-4": 0.28, "L=5-7": 0.26, "L>=8": 0.16}
    peak_curated = select_stratified_by_timeline(peak_pool, target=25000, bin_weights=tl_weights, max_per_opening=28)

    # --- SPLIT 2: kairos_variants_and_fairy (100% of clean unique fairy + stratified non-T0 variants) ---
    fairy_all = sorted([r for r in unique_pool if r["is_fairy"]], key=lambda x: x["utility"], reverse=True)
    variant_quotas = {
        "Standard - Reversed Royalty": 4000,
        "Standard - Two Timelines": 3000,
        "Standard - Reversed White": 2000,
        "Standard - Default": 2000,
    }
    variants_curated = list(fairy_all)
    for vname, q in variant_quotas.items():
        vpool = [r for r in unique_pool if r["variant"] == vname and r["engine_actions"] >= 10]
        # Prefer peak/late eras slightly via utility (depths already boost late eras)
        variants_curated.extend(select_opening_capped(vpool, target=q, max_per_opening=20, prefer_pairs=True))

    # --- SPLIT 3: kairos_era_ladder (4,000 x 4 eras = 16,000 balanced Turn Zero games) ---
    era_ladder: list[dict[str, Any]] = []
    for era_name in ["era1_early_hce", "era2_hce_evalnet", "era3_nnue_mid", "peak_balanced"]:
        epool = [
            r for r in unique_pool
            if r["era_group"] == era_name
            and r["variant"] == "Standard - Turn Zero"
            and r["sprt_abs_elo"] <= 15.0
            and r["engine_actions"] >= 12
        ]
        picked_era = select_stratified_by_timeline(epool, target=4000, bin_weights=tl_weights, max_per_opening=12)
        era_ladder.extend(picked_era)

    # --- SPLIT 4: kairos_ablations (up to 1,000 paired games per ablation / 5D eval experiment) ---
    ablation_sprts = [
        "abl2_piece", "abl2_pawn", "abl2_psqt", "abl_ch_mob", "abl_ch_piece",
        "abl_ch_king", "abl_ch_threat", "values_5d", "hce_kingless",
        "piece_value_lone", "piece_value_lone2", "xs_jur",
    ]
    ablations_curated: list[dict[str, Any]] = []
    for sp in ablation_sprts:
        spool = [r for r in unique_pool if r["sprt"] == sp and r["variant"] == "Standard - Turn Zero"]
        ablations_curated.extend(select_opening_capped(spool, target=1000, max_per_opening=10, prefer_pairs=True))

    splits = {
        "kairos_peak_curated": peak_curated,
        "kairos_variants_and_fairy": variants_curated,
        "kairos_era_ladder": era_ladder,
        "kairos_ablations": ablations_curated,
    }

    print("\nMaterializing curated .jsonl.gz splits...")
    materialize_splits(splits)

    # Build unified curated AI manifest (Parquet + CSV)
    manifest_rows = []
    for sname, recs in splits.items():
        for r in recs:
            row = dict(r)
            row["split"] = sname
            manifest_rows.append(row)
    df = pd.DataFrame(manifest_rows)
    df.to_parquet(OUT_DIR / "curated_ai_manifest.parquet", index=False)
    df.to_csv(OUT_DIR / "curated_ai_manifest.csv", index=False)

    # Summarize pre- vs post-curation audit
    raw_by_era: dict[str, dict[str, Any]] = defaultdict(lambda: {
        "shards": 0, "raw_games": 0, "clean_games": 0, "fault_games": 0,
        "depths_sum": 0.0, "depths_n": 0, "actions_sum": 0,
        "variants": Counter(), "reasons": Counter(), "results": Counter(), "tl_bins": Counter(),
    })
    for s in shard_stats:
        e = raw_by_era[s["era_group"]]
        e["shards"] += 1
        e["raw_games"] += s["raw_games"]
        e["clean_games"] += s["clean_games"]
        e["fault_games"] += s["fault_games"]
        e["depths_sum"] += s["depths_sum"]
        e["depths_n"] += s["depths_n"]
        e["actions_sum"] += s["actions_sum"]
        e["variants"].update(s["variants"])
        e["reasons"].update(s["reasons"])
        e["results"].update(s["results"])
        e["tl_bins"].update(s["tl_bins"])

    era_summary = {}
    for eg, d in raw_by_era.items():
        era_summary[eg] = {
            "shards": d["shards"],
            "raw_games": d["raw_games"],
            "clean_games": d["clean_games"],
            "fault_games": d["fault_games"],
            "mean_depth": round(d["depths_sum"] / d["depths_n"], 2) if d["depths_n"] else None,
            "mean_engine_actions": round(d["actions_sum"] / max(1, d["raw_games"]), 1),
            "variants": dict(d["variants"]),
            "reasons": dict(d["reasons"]),
            "results": dict(d["results"]),
            "tl_bins": dict(d["tl_bins"]),
        }

    split_summary = {}
    for sname, recs in splits.items():
        sdf = pd.DataFrame(recs)
        split_summary[sname] = {
            "n_games": len(recs),
            "unique_openings": int(sdf["opening_hash"].nunique()) if len(recs) else 0,
            "mean_utility": round(float(sdf["utility"].mean()), 2) if len(recs) else 0.0,
            "mean_depth": round(float(sdf.loc[sdf["has_depths"], "mean_depth"].mean()), 2) if len(recs) and sdf["has_depths"].any() else None,
            "mean_timelines": round(float(sdf["n_timelines"].mean()), 2) if len(recs) else 0.0,
            "mean_engine_actions": round(float(sdf["engine_actions"].mean()), 1) if len(recs) else 0.0,
            "variants": dict(Counter(sdf["variant"])) if len(recs) else {},
            "tl_bins": dict(Counter(sdf["timeline_bin"])) if len(recs) else {},
            "results": dict(Counter(sdf["result"])) if len(recs) else {},
            "eras": dict(Counter(sdf["era_group"])) if len(recs) else {},
            "file_size_mb": round((OUT_DIR / f"{sname}.jsonl.gz").stat().st_size / (1024 * 1024), 2),
        }

    audit = {
        "raw_pool": {
            "shards_scanned": len(tasks),
            "raw_games": raw_total,
            "clean_games": clean_total,
            "fault_games": fault_total,
            "eligible_before_dedup": len(all_candidates),
            "unique_clean_after_dedup": len(unique_pool),
            "duplicates_removed": dup_removed,
            "total_fairy_unique_clean": len(fairy_all),
            "by_era": era_summary,
        },
        "curated_splits": split_summary,
        "elapsed_sec": round(time.time() - t0, 1),
    }
    (OUT_DIR / "raw_pool_audit.json").write_text(json.dumps(audit, indent=2), encoding="utf-8")

    print("\n=== CURATED RESEARCH DATASET SUMMARY ===")
    for sname, info in split_summary.items():
        print(
            f"  {sname:28s}: {info['n_games']:6,d} games | {info['unique_openings']:5,d} openings | "
            f"U={info['mean_utility']:5.2f} | depth={str(info['mean_depth']):4s} | "
            f"avgTL={info['mean_timelines']:.2f} | {info['file_size_mb']:.1f} MB"
        )
        if sname == "kairos_variants_and_fairy":
            print(f"    variants: {info['variants']}")
        if sname == "kairos_peak_curated":
            print(f"    tl_bins : {info['tl_bins']}")
            print(f"    results : {info['results']}")
    print(f"\nCompleted in {time.time() - t0:.1f}s.")


if __name__ == "__main__":
    main()
