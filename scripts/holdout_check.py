#!/usr/bin/env python3
"""Table 14 on Kairos games not used before (data/holdout/PROTOCOL.md). Inside nix-shell:

  holdout_check.py select    same selection rules as curate_research_dataset.py on the games left after
                             removing every curated game -> data/holdout/{games.jsonl.gz, manifest.parquet}
  holdout_check.py extract   replay them with extract_positions.walk -> data/holdout/positions.parquet
  holdout_check.py check     Table 14's fit on the old games through this code (must give 47,681 games)
  holdout_check.py fit       main tests on the new games, and new minus old from one joint fit
"""
import gzip
import json
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import Pool

import numpy as np
import pandas as pd

import curate_research_dataset as cu
from first_regression import ROOT, design, fieller, fit, keep, load_kairos, prep, run

OUT = ROOT / "data" / "holdout"
TZ = "Standard - Turn Zero"
PIECES = list("PNBRQ")


def select():
    shards = json.loads((cu.HF_DIR / "selected_shards.json").read_text())
    index = {r["sprt"]: r for r in cu.csv.DictReader((cu.HF_DIR / "index.csv").open())}
    tasks = []
    for name, era in sorted(shards.items()):  # as in cu.main
        r = index[name]
        w, d, l = int(r["candidate_wins"]), int(r["draws"]), int(r["candidate_losses"])
        sc = max(1e-6, min(1 - 1e-6, (w + 0.5 * d) / max(1, w + d + l)))
        tasks.append((name, era, r["date"][:10], abs(-400.0 * cu.math.log10(1.0 / sc - 1.0))))
    cand = []
    with ProcessPoolExecutor(max_workers=12) as ex:
        for res in ex.map(cu.process_shard, tasks):
            cand.extend(res["records"])
    dedup = {}
    for r in cand:  # as in cu.main
        p = dedup.get(r["game_hash"])
        if p is None or (r["has_depths"], r["mean_depth"], r["utility"]) > (p["has_depths"], p["mean_depth"], p["utility"]):
            dedup[r["game_hash"]] = r
    old = pd.read_parquet(cu.OUT_DIR / "curated_ai_manifest.parquet")
    used = set(old.game_hash)
    pool = [r for h, r in dedup.items() if h not in used]
    print(f"{len(dedup):,} unique games, {len(used):,} used before, {len(pool):,} left")

    tlw = {"L=1": 0.14, "L=2": 0.16, "L=3-4": 0.28, "L=5-7": 0.26, "L>=8": 0.16}
    peak = [r for r in pool if r["era_group"] == "peak_balanced" and r["variant"] == TZ and r["has_depths"]
            and r["mean_depth"] >= 4.0 and r["engine_actions"] >= 12
            and (r["open_eval_abs"] < 0 or r["open_eval_abs"] <= 400.0)]
    splits = {"kairos_peak_curated": cu.select_stratified_by_timeline(peak, 25000, tlw, 28), "kairos_era_ladder": []}
    for era in ["era1_early_hce", "era2_hce_evalnet", "era3_nnue_mid", "peak_balanced"]:
        ep = [r for r in pool if r["era_group"] == era and r["variant"] == TZ and r["sprt_abs_elo"] <= 15.0
              and r["engine_actions"] >= 12]
        splits["kairos_era_ladder"] += cu.select_stratified_by_timeline(ep, 4000, tlw, 12)
    splits["kairos_ablations"] = []
    for sp in ["abl2_piece", "abl2_pawn", "abl2_psqt", "abl_ch_mob", "abl_ch_piece", "abl_ch_king", "abl_ch_threat",
               "values_5d", "hce_kingless", "piece_value_lone", "piece_value_lone2", "xs_jur"]:
        spool = [r for r in pool if r["sprt"] == sp and r["variant"] == TZ]
        splits["kairos_ablations"] += cu.select_opening_capped(spool, 1000, 10, prefer_pairs=True)

    OUT.mkdir(exist_ok=True)
    cu.OUT_DIR = OUT  # materialize_splits writes <split>.jsonl.gz there
    cu.materialize_splits(splits)
    rows = [dict(r, split=s) for s, rs in splits.items() for r in rs]
    m = pd.DataFrame(rows)
    assert not set(m.game_hash) & used
    m.to_parquet(OUT / "manifest.parquet", index=False)
    print(m.groupby("split").agg(games=("game_hash", "size"), depth=("mean_depth", "mean")))
    print("old", old[old.split != "kairos_variants_and_fairy"].groupby("split").agg(
        games=("game_hash", "size"), depth=("mean_depth", "mean")))


def items():
    seen = set()
    for s in ["kairos_peak_curated", "kairos_era_ladder", "kairos_ablations"]:
        with gzip.open(OUT / f"{s}.jsonl.gz", "rt") as fh:
            for line in fh:
                r = json.loads(line)
                if r["_curated"]["game_hash"] not in seen:
                    seen.add(r["_curated"]["game_hash"])
                    yield {"position": r["position"], "moves": r["moves"], "_curated": r["_curated"]}, False


def extract():
    import extract_positions as ex
    pos, bad = [], []
    with Pool(12, maxtasksperchild=40) as pool:
        for res in pool.imap_unordered(ex.do_kairos, items(), chunksize=50):
            if isinstance(res[0], str):
                bad.append(res)
            else:
                pos.append(res[0])
    df = pd.concat(pos)
    df.to_parquet(OUT / "positions.parquet", index=False)
    print("games", df.gid.nunique(), "positions", len(df), "failed", len(bad), bad[:3])


def load_new():
    k = pd.read_parquet(OUT / "positions.parquet")
    m = pd.read_parquet(OUT / "manifest.parquet").drop_duplicates("game_hash")
    m = m[m.result.isin(["1-0", "0-1"])]
    d = k.merge(m[["game_hash", "opening_hash", "variant", "opening_actions", "result", "split"]],
                left_on="gid", right_on="game_hash")
    d["y"] = (d.result == "1-0").astype(int)
    d["cluster"], d["first"] = d.opening_hash, d.opening_actions
    return d


def table14(d):
    d = keep(d[d.variant == TZ])
    return d[d.Lact == 1]


def show(label, b, V, ix, n):
    print(f"\n== {label}: {n}")
    for p in PIECES:
        r = fieller(b, V, ix[p], ix["B"])
        print(f"  {p}  {b[ix[p]]:+.4f} ({V[ix[p], ix[p]] ** .5:.4f})   /B {r[0]:.2f} [{r[1]:.2f}, {r[2]:.2f}]"
              if r[1] is not None else f"  {p}  {b[ix[p]]:+.4f}   /B {r[0]:.2f} unbounded")


def contrast(b, V, i, j):
    e = b[i] - b[j]
    se = (V[i, i] + V[j, j] - 2 * V[i, j]) ** .5
    return e, se, cu.math.erfc(abs(e / se) / 2 ** .5)


def holm(ps):
    out, m = {}, 0.0
    for r, k in enumerate(sorted(ps, key=ps.get)):
        m = max(m, min(1.0, ps[k] * (len(ps) - r)))
        out[k] = m
    return out


def check():
    d = table14(load_kairos())
    b, V, ix = run(d, "old games through holdout_check", show=False)
    show("old games, Table 14", b, V, ix, f"{d.gid.nunique():,} games, {len(d):,} positions")


def fit_new():
    new = table14(load_new())
    b, V, ix = run(new, "new", show=False)
    show("NEW games, Table 14's model", b, V, ix,
         f"{new.gid.nunique():,} games, {len(new):,} positions, {new.cluster.nunique():,} openings")
    t = {"Rook minus Bishop": contrast(b, V, ix["R"], ix["B"]), "Rook minus Knight": contrast(b, V, ix["R"], ix["N"])}
    h = holm({k: v[2] for k, v in t.items()})
    print("\nMain tests (Holm over the two)")
    for k, (e, se, p) in t.items():
        print(f"  {k}: {e:+.4f} ({se:.4f}), p {p:.2g}, Holm {h[k]:.2g}")

    old = table14(load_kairos())
    Xo, Xn = design(old), design(new)
    cols = [c for c in Xo.columns if c in Xn.columns]
    A = pd.concat([pd.concat([Xo[cols].add_prefix("old_"), 0 * Xo[cols].add_prefix("new_")], axis=1),
                   pd.concat([0 * Xn[cols].add_prefix("old_"), Xn[cols].add_prefix("new_")], axis=1)], ignore_index=True)
    both = pd.concat([old.assign(gid="o" + old.gid), new.assign(gid="n" + new.gid)], ignore_index=True)
    M, y, w, cl = prep(both, A)
    bb, VV = fit(M, y, w, cl)
    jx = {c: k for k, c in enumerate(A.columns)}
    res = {p: contrast(bb, VV, jx["new_" + p], jx["old_" + p]) for p in PIECES}
    h = holm({p: v[2] for p, v in res.items()})
    print("\nPlanned comparison, new minus old (one joint fit, clustered by opening; Holm over five)")
    for p, (e, se, pv) in res.items():
        print(f"  {p}: {e:+.4f} ({se:.4f}), p {pv:.2g}, Holm {h[p]:.2g}")
    print("\nExploratory, by part of the new games")
    for s, g in new.groupby("split"):
        try:
            b, V, ix = run(g, "new_" + s, show=False)
            print(f"  {s:20s} {g.gid.nunique():6,} games  R/B {b[ix['R']] / b[ix['B']]:.2f}  N/B {b[ix['N']] / b[ix['B']]:.2f}"
                  f"  Q/B {b[ix['Q']] / b[ix['B']]:.2f}  R-B {b[ix['R']] - b[ix['B']]:+.3f}  R-N {b[ix['R']] - b[ix['N']]:+.3f}")
        except np.linalg.LinAlgError:
            print(f"  {s}: singular")


if __name__ == "__main__":
    {"select": select, "extract": extract, "check": check, "fit": fit_new}[sys.argv[1]]()
