#!/usr/bin/env python3
"""Checks on the first regressions: single-timeline stratum, contrasts with Holm, fairy pieces.

Usage (inside nix-shell): python3 scripts/regression_checks.py   (after extract_positions.py)
"""
import json
import math

import numpy as np
import pandas as pd

import first_regression as fr
from first_regression import DAT, RES, design, fit, keep, load_human, load_kairos, prep, run


def pval(z):
    return math.erfc(abs(z) / 2**0.5)


def contrast(b, V, ix, plus, minus):
    d = b[ix[plus]] - (b[ix[minus]] if minus else 0)
    v = V[ix[plus], ix[plus]]
    if minus:
        v += V[ix[minus], ix[minus]] - 2 * V[ix[plus], ix[minus]]
    return d, v**0.5, pval(d / v**0.5)


def holm(ps):
    o = sorted(ps, key=ps.get)
    out, m = {}, 0.0
    for r, k in enumerate(o):
        m = max(m, min(1.0, ps[k] * (len(o) - r)))
        out[k] = m
    return out


def focal(D, label):
    X = design(D)
    X["R_x_T"] = X.R * (D.present - D.present.mean())
    b, V, ix = run(D, label + "_focal", X=X, show=False)
    t = {"R - N": contrast(b, V, ix, "R", "N"), "B - N": contrast(b, V, ix, "B", "N"),
         "R x T": contrast(b, V, ix, "R_x_T", None)}
    if "TA" in ix:
        t["TA - Q"] = contrast(b, V, ix, "TA", "Q")
    if "K_act" in ix:
        t["extra king"] = contrast(b, V, ix, "K_act", None)
    h = holm({k: v[2] for k, v in t.items()})
    print(f"\nfocal tests {label}")
    for k, v in t.items():
        print(f"  {k:11s} {v[0]:+.4f} se {v[1]:.4f} p {v[2]:.2g} Holm {h[k]:.2g}")
    RES[label + "_focal_tests"] = {k: [*map(float, v), h[k]] for k, v in t.items()}


def boot_ratio(D, B=2000):
    """Percentile cluster bootstrap of value/Pawn, for comparison with Fieller."""
    X = design(D)
    A, y, w, cl = prep(D, X)
    k = cl.max() + 1
    rng = np.random.default_rng(0)
    out = []
    for _ in range(B):
        c = np.bincount(rng.integers(0, k, k), minlength=k)[cl]
        m = c > 0
        b, _ = fit(A[m], y[m], (w * c)[m], cl[m])
        out.append(b)
    out = np.array(out)
    ix = {c: j for j, c in enumerate(X.columns)}
    r = {p: np.percentile(out[:, ix[p]] / out[:, ix["P"]], [2.5, 97.5]).round(2).tolist() for p in "NBRQ"}
    print("  bootstrap value/Pawn", r, " share R<N:", np.mean(out[:, ix["R"]] < out[:, ix["N"]]),
          "R<B:", np.mean(out[:, ix["R"]] < out[:, ix["B"]]))
    return r


def line(k):
    v = RES[k]
    print(f"  {k:34s} games {v['games']:6,d} pos {v['positions']:9,d} P {v['coef']['P'][0]:+.4f}({v['coef']['P'][1]:.4f}) " +
          " ".join(f"{p} {v['per_P'][p][0]:.2f}" + ("[unb]" if v['per_P'][p][1] is None else f"[{v['per_P'][p][1]:.2f},{v['per_P'][p][2]:.2f}]")
                   for p in "NBRQ" if p in v["per_P"]) + f"  R/B {v['per_B']['R'][0]:.2f} N/B {v['per_B']['N'][0]:.2f}")


hu, ka = load_human(), load_kairos()
tz = ka[ka.variant == "Standard - Turn Zero"]
pk = tz[tz.peak]
focal(keep(hu), "human")
focal(keep(pk), "kairos")
one = lambda d: d[d.Lact == 1]
focal(one(keep(hu)), "human_L1")
focal(one(keep(pk)), "kairos_L1")
focal(one(keep(tz)), "kairos_allTZ_L1")

print("\nSingle-timeline stratum, checks")
for lab, d, kw in [("peak_L1", pk, {}), ("peak_L1_nofilter", pk, dict(flt="none")), ("peak_L1_two", pk, dict(flt="two")),
                   ("peak_L1_mate4", pk, dict(mate=4)), ("peak_L1_mate10", pk, dict(mate=10)), ("peak_L1_turn5", pk, dict(t0=5)),
                   ("allTZ_L1", tz, {}), ("human_L1_nofilter", hu, dict(flt="none")), ("human_L1_chk", hu, {})]:
    run(one(keep(d, **kw)), lab, show=False)
    line(lab)
run(one(keep(pk)), "peak_L1_unweighted", weighted=False, show=False)
line("peak_L1_unweighted")
for e, g in tz[tz.era.notna()].groupby("era"):
    run(one(keep(g)), f"L1_{e}", show=False)
    line(f"L1_{e}")
boot_ratio(one(keep(hu)))
RES["kairos_L1_boot"] = boot_ratio(one(keep(pk)), 300)

print("\nMaterial alone on one timeline: how much does it predict? (CV)")
fr.cv(one(keep(hu)), ["const", "none", "active"], "human_L1")
fr.cv(one(keep(pk)), ["const", "none", "active"], "kairos_L1")

print("\nPiece x turn on one timeline (per 10 turns)")
for lab, D in (("human_L1", one(keep(hu))), ("kairos_allTZ_L1", one(keep(tz)))):
    X = design(D)
    t = (D.present - 15) / 10
    for p in "PNBRQ":
        X[p + "xT"] = X[p] * t
    X["T"] = t
    run(D, lab + "_x_turn", X=X)
for lab, lo, hi in (("2-10", 2, 10), ("11-20", 11, 20), ("21+", 21, 999)):
    D = one(keep(tz))
    run(D[(D.present >= lo) & (D.present <= hi)], f"allTZ_L1_turn_{lab}", show=False)
    line(f"allTZ_L1_turn_{lab}")

print("\nFairy - Global")
F = keep(ka[ka.variant == "Fairy - Global"]).copy()
F["cluster"] = F.gid  # only 14 openings, too few to cluster by
fp = list("PNBRQUDSWCY")
run(F, "fairy_all", pieces=fp)
run(one(F), "fairy_L1", pieces=fp)

print("\nTimeline lead by active timelines and distance from the end, Kairos")
for mate in (0, 4, 10, 20):
    for lab, f in (("L2", lambda d: d[d.Lact == 2]), ("L3plus", lambda d: d[d.Lact >= 3]), ("all", lambda d: d)):
        for nm, src in (("kairos", pk), ("human", hu)):
            if nm == "human" and mate > 4:  # too few positions left
                continue
            b, V, ix = run(f(keep(src, mate=mate)), f"TA_{nm}_{lab}_mate{mate}", show=False)
            print(f"  {nm:6s} mate>{mate:2d} {lab:7s} TA {b[ix['TA']]:+.3f} se {V[ix['TA'], ix['TA']] ** .5:.3f}  stm {b[ix['stm_white']]:+.3f}")
print("\nWho creates the timelines? Share of new timelines made by the eventual loser, by distance from the end")
RES["branching_by_loser"] = {}
for nm, src in (("kairos", pk), ("human", hu)):
    RES["branching_by_loser"][nm] = []
    d = src.sort_values(["gid", "i"])
    made = (d.LW + d.LB).groupby(d.gid).diff().shift(-1).fillna(0).to_numpy() > 0  # this action creates one
    made &= (d.i < d.n_actions).to_numpy()
    white_moves = (d.stm == 0).to_numpy()
    loser = white_moves == (d.y == 0).to_numpy()
    left = (d.n_actions - d.i).to_numpy()  # actions to the end, 1 = the last one
    first = made & ((d.LW + d.LB) == 0).to_numpy()
    print(f"  {nm}: first timeline of the game made by the eventual winner {1 - loser[first].mean():.3f} (n {first.sum():,})")
    for a, b in ((1, 2), (3, 4), (5, 10), (11, 20), (21, 999)):
        m = made & (left >= a) & (left <= b)
        base = (d.i < d.n_actions).to_numpy() & (left >= a) & (left <= b)
        RES["branching_by_loser"][nm].insert(0, float(loser[m].mean()))  # far from the end first
        print(f"    {a:3d}-{b:3d} actions left: new timelines {m.sum():7,d}, by loser {loser[m].mean():.3f} (all actions by loser {loser[base].mean():.3f})")

old = json.loads((DAT / "regression_results.json").read_text())
old.update(RES)
(DAT / "regression_results.json").write_text(json.dumps(old, indent=1))
