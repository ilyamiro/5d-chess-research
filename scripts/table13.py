"""Usage (inside nix-shell): python3 scripts/table13.py > data/position_features/table13.txt

Table 13 of the paper in one run: every way of counting material, on the same positions, weights (1/n_g),
clusters and 5 folds as first_regression.cv(), for human and Kairos games, each with and without the
end of every game (last 4 actions for humans, last 10 for Kairos, as in Section 16.6).
Adds the rows of aggregation_check.py (own piece weights for 1, 2 and 3+ active timelines; Fractal's
fixed weights). Changes nothing in the repository.
"""
import sys
import numpy as np
import pandas as pd

sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parent))
import first_regression as fr  # noqa: E402

FRACTAL_W = np.array([1, 1 / 2, 1 / 3.5, 1 / 6.5, 1 / 12])  # 1, 2, 3-4, 5-8, 9+ active timelines


def group(L, edges):
    g = np.zeros(len(L), int)
    for k, lo in enumerate(edges):
        g[L >= lo] = k
    return g


def X_for(d, kind):
    if kind in ("const", "none", "active", "all", "mean", "split", "mean+worst", "active+worst"):
        X = fr.design(d, kind)
        return X[["const"]] if kind == "const" else X
    L = d.Lact.to_numpy(float)
    c = {"const": np.ones(len(d))}
    if kind == "fractal_fixed":
        w = FRACTAL_W[group(d.Lact.to_numpy(), [1, 2, 3, 5, 9])]
        for p in fr.STD:
            c[p] = d["a_" + p].to_numpy(float) * w
    else:  # sum_by_group / mean_by_group: own piece weights for 1, 2 and 3+ active timelines
        g = group(d.Lact.to_numpy(), [1, 2, 3])
        div = L if kind == "mean_by_group" else 1.0
        for k in range(3):
            m = (g == k).astype(float)
            if k > 0:
                c[f"grp{k}"] = m
            for p in fr.STD:
                c[f"{p}_{k}"] = d["a_" + p].to_numpy(float) / div * m
    c.update(fr.controls(d))
    X = pd.DataFrame(c, index=d.index).astype(float)
    return X.loc[:, (X.std() > 1e-12) | (X.columns == "const")]


KINDS = ["const", "none", "active", "all", "mean", "split", "mean+worst", "active+worst",
         "fractal_fixed", "sum_by_group", "mean_by_group"]


def cv(d, label, folds=5):
    u = d.cluster.unique()
    rng = np.random.default_rng(0)
    f = dict(zip(u, rng.permutation(len(u)) % folds))
    fold = d.cluster.map(f).to_numpy()
    print(f"\n-- {label}: {d.gid.nunique():,} games, {len(d):,} positions "
          f"(log-loss, difference to the active sum ± se by cluster, columns)")
    g_by = {}
    for kind in KINDS:
        X = X_for(d, kind)
        A, y, w, cl = fr.prep(d, X)
        ll = np.zeros(len(y))
        for k in range(folds):
            tr, te = fold != k, fold == k
            b, _ = fr.fit(A[tr], y[tr], w[tr], pd.factorize(cl[tr])[0])
            p = np.clip(1 / (1 + np.exp(-A[te] @ b)), 1e-9, 1 - 1e-9)
            ll[te] = -(y[te] * np.log(p) + (1 - y[te]) * np.log(1 - p))
        g_by[kind] = (float(np.average(ll, weights=w)), pd.Series(ll * w).groupby(d.cluster.to_numpy()).sum(), X.shape[1])
    # standard errors by cluster (game for humans, opening for Kairos): ratio estimator of the
    # weighted mean difference, linearised; equals sd/sqrt(n) when every cluster is one game
    W = pd.Series(np.asarray(w, float)).groupby(d.cluster.to_numpy()).sum()
    base = g_by["active"][1]
    for kind, (m, g, ncol) in g_by.items():
        diff = g - base
        mean = diff.sum() / W.sum()
        r = diff - mean * W
        n = len(r)
        se = (n / (n - 1) * (r ** 2).sum()) ** 0.5 / W.sum()
        print(f"  {kind:14s} {m:.4f}  {mean:+.4f} ± {se:.4f}  ({ncol})")


if __name__ == "__main__":
    cv(fr.keep(fr.load_human()), "human")
    cv(fr.keep(fr.load_human(), "one", 2, 4), "human, last 4 actions left out")
    ka = fr.load_kairos()
    tz = ka[ka.variant == "Standard - Turn Zero"]
    del ka
    cv(fr.keep(tz[tz.peak]), "kairos")
    cv(fr.keep(tz[tz.peak], "one", 2, 10), "kairos, last 10 actions left out")
