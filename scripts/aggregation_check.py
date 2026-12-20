"""Usage (inside nix-shell): python3 scripts/aggregation_check.py

Sum against average per board, with and without separate piece weights per number of active timelines.

Same positions, weights (1/n_g), clusters and 5 folds as scripts/first_regression.py's cv().
Imports that script; changes nothing in the repository.
"""
import sys
import numpy as np
import pandas as pd

sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parent))
import first_regression as fr  # noqa: E402

STACKS = [(1, 1), (2, 2), (3, 4), (5, 8), (9, 10**9)]
FRACTAL_W = [1, 1 / 2, 1 / 3.5, 1 / 6.5, 1 / 12]


def stack_of(L):
    s = np.zeros(len(L), int)
    for k, (lo, hi) in enumerate(STACKS):
        s[(L >= lo) & (L <= hi)] = k
    return s


def X_for(d, kind):
    L = d.Lact.to_numpy(float)
    st = stack_of(d.Lact.to_numpy())
    c = {"const": np.ones(len(d))}
    if kind.startswith("pow"):
        a = float(kind[3:])
        for p in fr.STD:
            c[p] = d["a_" + p].to_numpy(float) / L**a
    elif kind == "fractal_fixed":
        w = np.array(FRACTAL_W)[st]
        for p in fr.STD:
            c[p] = d["a_" + p].to_numpy(float) * w
    elif kind in ("sum_by_stack", "mean_by_stack"):
        # piece weights for 1, 2 and 3 or more active timelines (Table 17's groups; the finer
        # stacks are too thin in the human games for separate weights)
        div = L if kind == "mean_by_stack" else 1.0
        st = np.minimum(st, 2)
        for k in range(3):
            m = (st == k).astype(float)
            if m.sum() == 0:
                continue
            if k > 0:
                c[f"stack{k}"] = m
            for p in fr.STD:
                c[f"{p}_{k}"] = d["a_" + p].to_numpy(float) / div * m
    c.update(fr.controls(d))
    X = pd.DataFrame(c, index=d.index).astype(float)
    return X.loc[:, (X.std() > 1e-12) | (X.columns == "const")]


def cv(d, kinds, label, folds=5):
    u = d.cluster.unique()
    rng = np.random.default_rng(0)
    f = dict(zip(u, rng.permutation(len(u)) % folds))
    fold = d.cluster.map(f).to_numpy()
    print(f"\n-- {label}: {d.gid.nunique():,} games, {len(d):,} positions; "
          f"share by stack {np.bincount(stack_of(d.Lact.to_numpy()), minlength=5) / len(d)}")
    res, base = {}, None
    for kind in kinds:
        X = X_for(d, kind)
        A, y, w, cl = fr.prep(d, X)
        ll = np.zeros(len(y))
        for k in range(folds):
            tr, te = fold != k, fold == k
            b, _ = fr.fit(A[tr], y[tr], w[tr], pd.factorize(cl[tr])[0])
            p = np.clip(1 / (1 + np.exp(-A[te] @ b)), 1e-9, 1 - 1e-9)
            ll[te] = -(y[te] * np.log(p) + (1 - y[te]) * np.log(1 - p))
        g = pd.Series(ll * w).groupby(d.gid.to_numpy()).sum()
        if base is None:
            base = g
        diff = g - base
        res[kind] = float(np.average(ll, weights=w))
        print(f"  {kind:14s} {res[kind]:.5f}  {diff.mean():+.5f} ± {diff.std() / len(diff) ** 0.5:.5f}"
              f"  ({X.shape[1]} columns)")
    return res


KINDS = ["pow0", "pow1", "pow0.5", "pow1.5", "pow2", "fractal_fixed", "sum_by_stack", "mean_by_stack"]

H = fr.keep(fr.load_human())
cv(H, KINDS, "human")
ka = fr.load_kairos()
tz = ka[ka.variant == "Standard - Turn Zero"]
del ka
K = fr.keep(tz[tz.peak])
cv(K, KINDS, "kairos")
# the same with the last 10 actions of every game left out (the end-of-game effect of Section 16.6)
cv(fr.keep(tz[tz.peak], "one", 2, 10), KINDS, "kairos, last 10 actions left out")
cv(fr.keep(fr.load_human(), "one", 2, 4), KINDS, "human, last 4 actions left out")
