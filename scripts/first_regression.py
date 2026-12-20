#!/usr/bin/env python3
"""First outcome regressions on the replayed positions (METHODOLOGY_NOTES.md §2, linear part).

Usage (inside nix-shell): python3 scripts/first_regression.py
Reads data/position_features/*.parquet, writes data/position_features/regression_results.json
and prints every table used in paper_draft.md Section 6.

Estimator: logistic estimating equations, each position weighted 1/n_g (n_g = kept positions of its
game), independence working correlation, cluster-robust sandwich covariance (clusters: games for
human data, openings for Kairos). Ratios: cluster-robust Fieller intervals.
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DAT = ROOT / "data" / "position_features"
Z = 1.959964
STD = list("PNBRQ")
RES: dict = {}


# ---------------------------------------------------------------- estimator
def fit(X, y, w, cl, steps=50):
    """Weighted logit by Newton steps; returns coefficients and cluster-robust covariance."""
    b = np.zeros(X.shape[1])
    for _ in range(steps):
        p = 1 / (1 + np.exp(-X @ b))
        H = (X * (w * p * (1 - p))[:, None]).T @ X
        s = np.linalg.solve(H, X.T @ (w * (y - p)))
        b += s
        if np.abs(s).max() < 1e-9:
            break
    p = 1 / (1 + np.exp(-X @ b))
    H = (X * (w * p * (1 - p))[:, None]).T @ X
    U = X * (w * (y - p))[:, None]
    G = np.zeros((cl.max() + 1, X.shape[1]))
    np.add.at(G, cl, U)
    Hi = np.linalg.inv(H)
    k = G.shape[0]
    return b, Hi @ (G.T @ G) @ Hi * k / (k - 1)


def fieller(b, V, i, j):
    """Interval for b[i]/b[j]; None bounds when the set is unbounded."""
    r = b[i] / b[j]
    a = b[j] ** 2 - Z**2 * V[j, j]
    h = b[i] * b[j] - Z**2 * V[i, j]
    c = b[i] ** 2 - Z**2 * V[i, i]
    disc = h * h - a * c
    if a <= 0 or disc < 0:
        return r, None, None
    return r, (h - disc**0.5) / a, (h + disc**0.5) / a


# ---------------------------------------------------------------- design
def controls(d):
    """Timeline advantage for White (Black made more), extra inactive margin, kings, side to move."""
    ta = (d.LB - d.LW).astype(float)
    ina = np.maximum(d.LB - d.LW - 1, 0) - np.maximum(d.LW - d.LB - 1, 0)
    cols = {"TA": ta, "TA_inactive": ina.astype(float), "K_act": d.a_K.astype(float),
            "K_inact": d.i_K.astype(float), "stm_white": 1.0 - d.stm}
    if "rec_w" in d:
        cols["rec_w"], cols["rec_b"] = d.rec_w.astype(float), d.rec_b.astype(float)
    return cols


def design(d, phi="active", pieces=STD):
    c = {"const": np.ones(len(d))}
    for p in pieces:
        if phi == "all":
            c[p] = (d["a_" + p] + d["i_" + p]).astype(float)
        elif phi in ("mean", "mean+worst"):
            c[p] = d["a_" + p] / d.Lact
        elif phi != "none":
            c[p] = d["a_" + p].astype(float)
        if phi == "split":
            c[p + "_inact"] = d["i_" + p].astype(float)
    if phi.endswith("+worst"):
        c["worst_W"], c["worst_B"], c["sd"] = d.bal_min, d.bal_max, d.bal_sd
    c.update(controls(d))
    X = pd.DataFrame(c, index=d.index).astype(float)
    return X.loc[:, (X.std() > 1e-12) | (X.columns == "const")]


def keep(d, flt="one", t0=2, mate=0):
    m = (d.i < d.n_actions - mate) & (d.i >= d.first)
    m &= d.present >= t0
    if flt != "none":
        m &= ~d.check
    if flt in ("one", "two"):
        m &= d.next_capture == 0
    if flt == "two":
        m &= d.next2_capture == 0
    return d[m]


def prep(d, X):
    w = 1 / d.groupby("gid").gid.transform("size").to_numpy(float)
    cl = pd.factorize(d.cluster)[0]
    return X.to_numpy(float), d.y.to_numpy(float), w, cl


def run(d, label, phi="active", pieces=STD, weighted=True, show=True, X=None):
    X = design(d, phi, pieces) if X is None else X
    A, y, w, cl = prep(d, X)
    if not weighted:
        w = np.ones_like(w)
    b, V = fit(A, y, w, cl)
    ix = {c: k for k, c in enumerate(X.columns)}
    out = dict(games=int(d.gid.nunique()), positions=len(d), clusters=int(cl.max() + 1),
               coef={c: [float(b[k]), float(V[k, k] ** 0.5)] for c, k in ix.items()})
    for den in ("P", "B"):
        if den in ix:
            out["per_" + den] = {c: fieller(b, V, ix[c], ix[den]) for c in
                                 [*pieces, "TA", "K_act", "K_inact"] if c in ix}
    RES[label] = out
    if show:
        print(f"\n== {label}: {out['games']:,} games, {out['positions']:,} positions, {out['clusters']:,} clusters")
        for c, k in ix.items():
            line = f"  {c:12s} {b[k]:+8.4f}  se {V[k, k] ** 0.5:.4f}"
            for den in ("P", "B"):
                r = out.get("per_" + den, {}).get(c)
                if r:
                    ci = "unbounded" if r[1] is None else f"[{r[1]:.2f}, {r[2]:.2f}]"
                    line += f"   /{den} {r[0]:6.2f} {ci}"
            print(line)
    return b, V, ix


def cv(d, phis, label, folds=5):
    """Grouped CV by cluster: game-weighted log-loss and Brier score."""
    u = d.cluster.unique()
    rng = np.random.default_rng(0)
    f = dict(zip(u, rng.permutation(len(u)) % folds))
    fold = d.cluster.map(f).to_numpy()
    out = {}
    for phi in phis:
        X = design(d, phi)
        if phi == "const":
            X = X[["const"]]
        A, y, w, cl = prep(d, X)
        ll = np.zeros(len(y))
        br = np.zeros(len(y))
        for k in range(folds):
            tr, te = fold != k, fold == k
            b, _ = fit(A[tr], y[tr], w[tr], pd.factorize(cl[tr])[0])
            p = np.clip(1 / (1 + np.exp(-A[te] @ b)), 1e-9, 1 - 1e-9)
            ll[te] = -(y[te] * np.log(p) + (1 - y[te]) * np.log(1 - p))
            br[te] = (p - y[te]) ** 2
        out[phi] = [float(np.average(ll, weights=w)), float(np.average(br, weights=w))]
        # standard error of the improvement over the active-sum model, by cluster (ratio estimator)
        g = pd.Series(ll * w).groupby(d.cluster.to_numpy()).sum()
        if phi == "active":
            base = g
        out[phi].append(g)
    W = pd.Series(np.asarray(w, float)).groupby(d.cluster.to_numpy()).sum()
    print(f"\n-- CV {label} (log-loss, Brier, diff vs active sum ± se by cluster)")
    for phi, v in out.items():
        g = v.pop()
        diff = g - base
        mean = float(diff.sum() / W.sum())
        r = diff - mean * W
        n = len(r)
        se = float((n / (n - 1) * (r ** 2).sum()) ** 0.5 / W.sum())
        v += [mean, se]
        print(f"  {phi:14s} {v[0]:.5f} {v[1]:.5f}  {v[2]:+.5f} ± {v[3]:.5f}")
    RES["cv_" + label] = out


# ---------------------------------------------------------------- data
def load_human():
    h = pd.read_parquet(DAT / "human_positions.parquet")
    m = pd.read_csv(ROOT / "data" / "human_corpus" / "manifest.csv")
    m = m[(m.parse_ok == 1) & m.decisive_result.isin(["1-0", "0-1"]) & (m.variant == "Standard - Turn Zero")]
    w, b = m.white.fillna(""), m.black.fillna("")
    arch = m.corpus_stratum == "mauer01_archive"
    m = m.assign(rec_w=(arch & (((w == "") & (b == "Opponent")) | w.str.contains("mauer", case=False))).astype(int),
                 rec_b=(arch & (((b == "") & (w == "Opponent")) | b.str.contains("mauer", case=False))).astype(int),
                 y=(m.decisive_result == "1-0").astype(int))
    d = h.merge(m[["game_id", "corpus_stratum", "rec_w", "rec_b", "y"]], left_on="gid", right_on="game_id")
    d["cluster"], d["first"] = d.gid, 0
    return d


def load_kairos():
    k = pd.read_parquet(DAT / "kairos_positions.parquet")
    m = pd.read_parquet(ROOT / "data" / "curated_research_dataset" / "curated_ai_manifest.parquet")
    peak = set(m[m.split == "kairos_peak_curated"].game_hash)
    era = m[m.split == "kairos_era_ladder"].set_index("game_hash").era_group
    m = m.drop_duplicates("game_hash")
    m = m[m.result.isin(["1-0", "0-1"])]
    d = k.merge(m[["game_hash", "opening_hash", "variant", "opening_actions", "result"]],
                left_on="gid", right_on="game_hash")
    d["y"] = (d.result == "1-0").astype(int)
    d["cluster"], d["first"] = d.opening_hash, d.opening_actions
    d["peak"], d["era"] = d.gid.isin(peak), d.gid.map(era)
    return d


def main():
    phis = ["const", "none", "active", "all", "mean", "split", "mean+worst", "active+worst"]
    hu = load_human()
    H = keep(hu)
    run(H, "human")
    run(H[H.corpus_stratum == "community"], "community")
    run(H[H.corpus_stratum == "mauer01_archive"], "archive")
    run(H[H.rec_b == 1], "archive_recorder_black")
    run(H, "human_pooled", weighted=False)
    cv(H, phis, "human")
    for f in ("none", "check", "one", "two"):
        run(keep(hu, f), "human_filter_" + f, show=False)

    ka = load_kairos()
    tz = ka[ka.variant == "Standard - Turn Zero"]
    del ka
    pk = tz[tz.peak]
    K = keep(pk)
    run(K, "kairos")
    run(K, "kairos_pooled", weighted=False)
    cv(K, phis, "kairos")
    for f in ("none", "check", "one", "two"):
        run(keep(pk, f), "kairos_filter_" + f, show=False)
    for t0, mate, n in ((5, 0, "from_turn_5"), (2, 4, "mate_distance_4")):
        run(keep(pk, "one", t0, mate), "kairos_" + n, show=False)
        run(keep(hu, "one", t0, mate), "human_" + n, show=False)
    for e, g in tz[tz.era.notna()].groupby("era"):
        run(keep(g), "era_" + str(e))
    run(K, "kairos_split", phi="split")
    run(K, "kairos_joint", phi="active+worst")
    run(H, "human_split", phi="split")

    # number of active timelines
    for name, D in (("human", H), ("kairos", K)):
        for lab, m in (("L1", D.Lact == 1), ("L2", D.Lact == 2), ("L3plus", D.Lact >= 3)):
            run(D[m], f"{name}_{lab}")
    # rook x present turn, timeline advantage x heavy material (queens and bishops on active boards, per board)
    for name, D in (("human", H), ("kairos", K)):
        X = design(D)
        X["T_c"] = D.present - D.present.mean()
        X["R_x_T"] = X.R * X["T_c"]
        hv = (D.t_Q + D.t_B) / D.Lact
        X["heavy_c"] = hv - hv.mean()
        X["TA_x_heavy"] = X.TA * X["heavy_c"]
        run(D, name + "_interactions", X=X)
    (DAT / "regression_results.json").write_text(json.dumps(RES, indent=1))
    print("\n-- filters and ablations (value in Pawns)")
    for k, v in RES.items():
        if "filter" in k or "from_turn" in k or "mate_dist" in k or "pooled" in k or k in ("human", "kairos"):
            print(f"  {k:24s} n={v['positions']:9,d} P={v['coef']['P'][0]:.4f} " +
                  " ".join(f"{p}={v['per_P'][p][0]:.2f}" for p in ["N", "B", "R", "Q", "TA"]))


if __name__ == "__main__":
    main()
