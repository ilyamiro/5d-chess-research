#!/usr/bin/env python3
"""Landmark check of the timeline advantage (paper Section 16.6, NEXT_STEPS report 3 item 6).

Usage (inside nix-shell, from scripts/): python3 landmark_check.py > ../data/position_features/landmark_check.txt

Table 18 left out the last k actions of every game, which uses when the game ends. Here every game
that is still running at action a gives its one position at that action, so the fit uses only what
happened before a. Same estimator, controls and clusters as first_regression.py (one position per
game, so the 1/n_g weights are all 1 within one landmark). Stacked fits pool several landmarks with
weights 1/(landmarks of the game) and the same clusters. The stacked positions also get Table 13's
comparison of the ways of counting material (table13.cv, same folds and models).
"""
import numpy as np
import pandas as pd

from first_regression import design, fit, load_human, load_kairos, prep
from table13 import cv as table13_cv

LAND = {"kairos": (20, 30, 40, 50, 60), "human": (10, 20, 30, 40)}


def recency(d):
    """Actions since the last new timeline of the game (NaN if none yet); uses only the past."""
    d = d.sort_values(["gid", "i"])
    L = d.LW + d.LB
    new = L.groupby(d.gid).diff().fillna(0) > 0
    last = d.i.where(new).groupby(d.gid).ffill()
    return d.assign(since=d.i - last)


def at(d, a, quiet=False):
    """Positions at action a of games still running there (action a is not the last one)."""
    s = d[(d.i == a) & (d.i < d.n_actions) & (d.i >= d["first"])]
    if quiet:  # the paper's usual filter: no check, no capture on the next action
        s = s[~s.check & (s.next_capture == 0)]
    return s


def ta(D):
    X = design(D)
    # small groups: a column with under 30 non-zero values (an extra King in 2 games) runs off to infinity
    X = X.loc[:, [c in ("const", "TA") or (X[c] != 0).sum() >= 30 for c in X.columns]]
    A, y, w, cl = prep(D, X)
    b, V = fit(A, y, w, cl)
    k = list(X.columns).index("TA")
    return b[k], V[k, k] ** 0.5


def show(lab, D):
    if D.gid.nunique() < 150 or (D.LB != D.LW).sum() < 50:
        print(f"  {lab:34s} games {D.gid.nunique():6,d}  too few")
        return
    try:
        b, se = ta(D)
    except np.linalg.LinAlgError:
        print(f"  {lab:34s} games {D.gid.nunique():6,d}  the fit does not converge")
        return
    left = (D.n_actions - D.i).median()
    print(f"  {lab:34s} games {D.gid.nunique():6,d}  lead≠0 {np.mean(D.LB != D.LW):.2f}  "
          f"median actions left {left:4.0f}  TA {b:+.3f} ({se:.3f})")


for nm, src in (("kairos", None), ("human", None)):
    if nm == "kairos":
        ka = load_kairos()
        src = ka[(ka.variant == "Standard - Turn Zero") & ka.peak]
        del ka
    else:
        src = load_human()
    print(f"\n== {nm}: timeline advantage (TA, log-odds per timeline) at fixed actions")
    for quiet in (False, True):
        print(f" positions {'with the usual filter' if quiet else 'as they are (no filter)'}")
        for a in LAND[nm]:
            S = at(src, a, quiet)
            show(f"action {a}, all", S)
            show(f"action {a}, 2 timelines", S[S.Lact == 2])
            show(f"action {a}, 3 or more", S[S.Lact >= 3])
    # stacked: all landmarks together, each game weighted 1/(its landmarks); clusters as before
    S = pd.concat([at(src, a) for a in LAND[nm]])
    print(" 3 or more timelines at actions 30 to 60 (human 20 to 40), by actions since the last new timeline")
    R = recency(src)
    R = pd.concat([at(R, a) for a in LAND[nm][1:]])
    R = R[R.Lact >= 3]
    for lab, m in (("last new timeline 1 to 4 actions ago", R.since <= 4),
                   ("5 to 9 actions ago", (R.since >= 5) & (R.since <= 9)),
                   ("10 or more actions ago", R.since >= 10)):
        show(lab, R[m])
    print(" stacked over all landmarks, no filter")
    for lab, m in (("all", S.Lact > 0), ("2 timelines", S.Lact == 2), ("3 or more", S.Lact >= 3)):
        show(f"stacked, {lab}", S[m])
    print(" the same stacked positions, but only those more than 10 actions before the end (uses the future, as Table 18)")
    far = S.i < S.n_actions - 10
    for lab, m in (("all", far), ("2 timelines", far & (S.Lact == 2)), ("3 or more", far & (S.Lact >= 3))):
        show(f"stacked, far from the end, {lab}", S[m])
    # Table 13 (sum against average) on the same stacked positions, and on those far from the end
    for lab, D in (("Table 13 at fixed actions", S), ("Table 13 at fixed actions, more than 10 before the end", S[far])):
        try:
            table13_cv(D, f"{nm}, {lab}")
        except np.linalg.LinAlgError:
            print(f"\n-- {nm}, {lab}: a fit does not converge")
