#!/usr/bin/env python3
"""Corpus descriptives and measured mobility for paper_draft.md (run after extract_positions.py)."""
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
D = ROOT / "data" / "position_features"


def mobility(name, by=("piece",)):
    m = pd.read_parquet(D / f"{name}_mobility.parquet")
    s = m.groupby(list(by)).sum(numeric_only=True)
    out = pd.DataFrame({"pieces": s.n, "empty_avg": s.empty_avg / s.n, "empty_own_square": s.empty_sq / s.n,
                        "occupied": s.occ / s.n, "share_kept": s.occ / s.empty_sq, "q_stayed": s.stayed / s.back_exists,
                        "back_ray_open": s.back_open / s.back_exists, "back_ray_len": s.straight_back_empty / s.back_exists,
                        "own_past_lost": s.own_past_lost / s.n})
    return m, out


def boot(m, B=1000, seed=0):
    """95% game-level bootstrap intervals for occupied mobility and q."""
    g = m.groupby(["gid", "piece"])[["n", "occ", "stayed", "back_exists", "empty_sq"]].sum().unstack(fill_value=0)
    a = {c: g[c].to_numpy(float) for c in ["n", "occ", "stayed", "back_exists", "empty_sq"]}
    rng = np.random.default_rng(seed)
    k = len(g)
    res = []
    for _ in range(B):
        w = np.bincount(rng.integers(0, k, k), minlength=k)
        t = {c: w @ v for c, v in a.items()}
        res.append(np.stack([t["occ"] / t["n"], t["stayed"] / t["back_exists"], t["occ"] / t["empty_sq"]]))
    lo, hi = np.percentile(np.stack(res), [2.5, 97.5], axis=0)
    for j, p in enumerate(g["n"].columns):
        print(f"  {p}: occupied [{lo[0, j]:.2f}, {hi[0, j]:.2f}]  q [{lo[1, j]:.3f}, {hi[1, j]:.3f}]  kept [{lo[2, j]:.3f}, {hi[2, j]:.3f}]")
    r = {p: j for j, p in enumerate(g["n"].columns)}
    s = np.stack(res)[:, 0, :]
    print("  share of resamples with R < B < N:", np.mean((s[:, r["R"]] < s[:, r["B"]]) & (s[:, r["B"]] < s[:, r["N"]])))


pd.set_option("display.width", 220)
for name in ("human", "kairos"):
    p = pd.read_parquet(D / f"{name}_positions.parquet")
    if name == "human":
        meta = pd.read_csv(ROOT / "data/human_corpus/manifest.csv").set_index("game_id")
        p["grp"] = p.gid.map(meta.corpus_stratum)
        p["var"] = p.gid.map(meta.variant)
    else:
        meta = pd.read_parquet(ROOT / "data/curated_research_dataset/curated_ai_manifest.parquet").drop_duplicates("game_hash").set_index("game_hash")
        p["grp"] = p.gid.map(meta.split)
        p["var"] = p.gid.map(meta.variant)
    tz = p[p["var"] == "Standard - Turn Zero"]
    print(f"\n##### {name}: {p.gid.nunique():,} games, {len(p):,} positions; Turn Zero {tz.gid.nunique():,} games, {len(tz):,} positions")
    last = tz[tz.i == tz.n_actions]
    print(last.groupby("grp")[["n_actions", "present", "L", "n_boards"]].agg(["mean", "median"]).round(2).to_string())
    print("final timelines share:", last.L.clip(upper=8).value_counts(normalize=True).sort_index().round(3).to_dict(), "max", last.L.max())
    print("positions by active timelines:", tz.Lact.clip(upper=8).value_counts(normalize=True).sort_index().round(3).to_dict())
    mv = tz[tz.i < tz.n_actions]
    print("in check %.3f, next action captures %.3f, travels %.3f" % (mv.check.mean(), (mv.next_capture == 1).mean(), (mv.next_travel == 1).mean()))
    print("capture|travel %.3f capture|no travel %.3f" % ((mv[mv.next_travel == 1].next_capture == 1).mean(), (mv[mv.next_travel == 0].next_capture == 1).mean()))
    first = mv[mv.next_travel == 1].groupby("gid").present.min()
    print("games with a board-to-board move %.3f, median turn of the first %.0f" % (len(first) / mv.gid.nunique(), first.median()))
    ta = last.LB - last.LW
    print("final |timeline lead|:", ta.abs().value_counts(normalize=True).sort_index().head(5).round(3).to_dict())
    m, t = mobility(name)
    print(t.round(3).to_string())
    # Game-weighted mobility (row weight 1/total_pieces_in_game, and ratio of equal-game means)
    tot = m.groupby("gid").n.transform("sum")
    print("  game-weighted share_kept (row weight 1/total_pieces_in_game | ratio of equal-game means, occ):")
    for pc in "RBN":
        mp, tp = m[m.piece == pc], tot[m.piece == pc]
        w_tot = (mp.occ / tp).sum() / (mp.empty_sq / tp).sum()
        gg = mp.groupby("gid")[["occ", "empty_sq", "n"]].sum()
        g_occ, g_emp = (gg.occ / gg.n).mean(), (gg.empty_sq / gg.n).mean()
        print(f"    {pc}: {w_tot:.3f} | {g_occ / g_emp:.3f} (mean occ {g_occ:.2f})")
    boot(m)
    _, t2 = mobility(name, ("piece", "turn_bin"))
    print(t2[["occupied", "share_kept", "q_stayed", "back_ray_open"]].unstack().round(2).to_string())
    _, t3 = mobility(name, ("piece", "line_bin"))
    print(t3[["occupied", "empty_avg", "q_stayed"]].unstack().round(2).to_string())
