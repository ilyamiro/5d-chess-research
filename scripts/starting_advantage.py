#!/usr/bin/env python3
"""How decided the positions of run Y are, and what a piece costs within one position (Section 17.9).

The cost of a piece in runs M, W and Y is a change in the log-odds of the mean score over many positions.
Where more positions are decided before a piece is taken, that number shrinks even if a piece matters just
as much in each of them. This prints, by number of timelines, how often the two games from one untouched
position end the same way, and fits the games with a starting advantage of its own for every position
(normal, one spread per group). For run W it compares the kinds of board within the same positions, and the
centre with the rim in the same model. Exploratory, written after the results of both runs were known.

  starting_advantage.py [resamples]
"""
import collections
import gzip
import json
import math
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

import piece_values as pv

DATA = Path(__file__).resolve().parents[1] / "data"
WHY = DATA / "why"
ELO = 400 / math.log(10)
GROUPS = {"1": "3", "2": "2", "3+": "4"}  # number of timelines -> part of run Y
ERRORS = ("protocol", "illegal action", "nobestmove with legal actions")
NODES, WEIGHTS = np.polynomial.hermite_e.hermegauss(25)
WEIGHTS = WEIGHTS / WEIGHTS.sum()


def log_sigmoid(z):
    return -np.logaddexp(0, -z)


def fit(cells, slope):
    """Costs of R, N and B within a position, in Elo, and the spread of the starting advantage in log-odds.
    cells: {(kind, wins untouched, games, wins without the piece, games): weight}."""
    a, w = np.array(list(cells), float), np.array(list(cells.values()), float)
    kind = a[:, 0].astype(int)
    x, y = (np.repeat(NODES, 25), np.tile(NODES, 25)) if slope else (NODES, 0 * NODES)
    p = np.outer(WEIGHTS, WEIGHTS).ravel() if slope else WEIGHTS

    def nll(t):
        z = t[0] + math.exp(np.clip(t[1], -5, 3)) * x[None, :]
        cut = z - t[2:5][kind][:, None] - (math.exp(np.clip(t[5], -5, 3)) * y[None, :] if slope else 0)
        ll = (a[:, [1]] * log_sigmoid(z) + (a[:, [2]] - a[:, [1]]) * log_sigmoid(-z)
              + a[:, [3]] * log_sigmoid(cut) + (a[:, [4]] - a[:, [3]]) * log_sigmoid(-cut))
        m = ll.max(1, keepdims=True)
        return -(w * (m[:, 0] + np.log(np.exp(ll - m) @ p))).sum() / w.sum()

    t = minimize(nll, [0, .3, .5, .5, .5] + [0.] * slope, method="BFGS").x
    return t[2:5] * ELO, math.exp(t[1])


def average(cells):
    """The paper's cost: log-odds of the mean score, untouched minus without the piece, in Elo."""
    out = []
    for k in range(3):
        s = np.sum([np.array(c[1:]) * w for c, w in cells.items() if c[0] == k], axis=0)
        out.append(math.log(s[0] / (s[1] - s[0])) - math.log(s[2] / (s[3] - s[2])))
    return np.array(out) * ELO


def group(job):
    g, resamples = job
    info = [json.loads(x) for x in gzip.open(WHY / f"why{GROUPS[g]}_positions.jsonl.gz", "rt")]
    text = (x.strip()[4:].removesuffix(" moves") for x in gzip.open(WHY / f"why{GROUPS[g]}_lines.g.gz", "rt"))
    keys = {next(text): (i, j) for i, r in enumerate(info) for j in range(len(r["names"]))}
    y = collections.defaultdict(list)
    for x in gzip.open(WHY / f"Y{GROUPS[g]}.jsonl.gz", "rt"):
        r = json.loads(x)
        if r["reason"].split(":")[0].split(" (")[0] not in ERRORS:
            y[keys[r["position"]]].append((r["score"] if r["new_first"] else 1 - r["score"], json.dumps(r["moves"])))
    pairs = [y[i, 0] for i in range(len(info)) if len(y[i, 0]) == 2]
    same = [a[0] == b[0] for a, b in pairs]
    twin = [a[1] == b[1] for a, b in pairs]
    out = {"positions": len(info), "same": np.mean(same), "identical": np.mean(twin),
           "same, no twins": np.mean([s for s, t in zip(same, twin) if not t])}
    rng = np.random.default_rng(1)
    for twins in ("all games", "identical games once"):
        units = []
        for i, r in enumerate(info):
            u = []
            for j, k in enumerate(r["names"][1:], 1):
                b, c = y[i, 0], y[i, j]
                if twins != "all games":
                    b, c = ({m: (s, m) for s, m in v}.values() for v in (b, c))
                b, c = [s for s, _ in b], [s for s, _ in c]
                if b and c and all(s in (0, 1) for s in b + c):
                    u.append(("RNB".index(k), sum(b), len(b), sum(c), len(c)))
            units.append(u)
        cells = collections.Counter(c for u in units for c in u)
        out[twins] = {"average": average(cells), "own": fit(cells, False), "varies": fit(cells, True)}
        draws = []
        for _ in range(resamples):
            c = collections.Counter(x for i in rng.integers(0, len(units), len(units)) for x in units[i])
            draws.append([average(c), fit(c, False)[0]])
        out[twins]["draws"] = np.array(draws)  # resample, version, piece
    return g, out


def show(label, est, draws):
    """Mean cost of the three pieces and its share of the one-timeline cost, Rook in Bishops."""
    line = f"  {label:42}" + "".join(f"{est[g].mean():7.0f}" for g in GROUPS)
    for g in ("2", "3+"):
        line += f"   {est[g].mean() / est['1'].mean():.2f}"
        if draws is not None:
            q = np.percentile(draws[g].mean(1) / draws["1"].mean(1), [2.5, 97.5])
            line += f" [{q[0]:.2f}, {q[1]:.2f}]"
    print(line + "   R/B " + " ".join(f"{est[g][0] / est[g][2]:.2f}" for g in GROUPS))


def same_positions(job):
    """Run W: a piece on a 'must' board against one on another kind of board of the same position."""
    name, x, resamples = job  # x: mean scores untouched, without the 'must' piece, without the other piece
    def costs(m):
        o = np.log(m / (1 - m)) * ELO
        return np.array([o[0] - o[1], o[0] - o[2], o[2] - o[1]])
    rng = np.random.default_rng(1)
    q = np.percentile([costs(x[rng.integers(0, len(x), len(x))].mean(0)) for _ in range(resamples)], [2.5, 97.5], axis=0)
    c = costs(x.mean(0))
    return f"  {name}: {len(x)} positions, {c[0]:.0f} against {c[1]:.0f} Elo, difference {c[2]:.0f} [{q[0][2]:.0f}, {q[1][2]:.0f}]"


def squares(job):
    name, cells = job
    own, spread = fit(cells, False)
    return (f"  {name}: average score {', '.join(f'{v:.0f}' for v in average(cells))}, "
            f"own starting advantage {', '.join(f'{v:.0f}' for v in own)} (spread {spread:.2f})")


def run_w(resamples):
    info, y = pv.games(DATA / "piece_values", [DATA / "piece_values/W.jsonl.gz"])
    boards, rings = [], []
    for g in (2, 3):
        for other in ("may", "wait"):
            x = []
            for i, r in enumerate(info):
                c = {k["board"]: y.get((i, j)) for j, k in enumerate(r["cells"], 1)}
                if r["group"] == g and y.get((i, 0)) and c.get("must") and c.get(other):
                    x.append([np.mean(y[i, 0]), np.mean(c["must"]), np.mean(c[other])])
            boards.append((f"{g}{'+' * (g == 3)} timelines, must against {other}", np.array(x), resamples))
    for g in (1, 2, 3):
        cells = collections.Counter()
        for i, r in enumerate(info):
            for j, k in enumerate(r["cells"], 1):
                b, c = y.get((i, 0), []), y.get((i, j), [])
                if r["group"] == g and k["board"] == "must" and k["kind"] in "NB" and b and c and all(s in (0, 1) for s in b + c):
                    cells[("centre", "between", "rim").index(pv.ring(k["sq"])), sum(b), len(b), sum(c), len(c)] += 1
        rings.append((f"{g}{'+' * (g == 3)} timelines", cells))
    return boards, rings


if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 200
    boards, rings = run_w(n)
    with Pool(4) as pool:
        w = pool.map_async(same_positions, boards), pool.map_async(squares, rings)
        res = dict(pool.map(group, [(g, n) for g in GROUPS], chunksize=1))
        w = [x.get() for x in w]
    print("Two games from the same untouched position")
    for g, o in res.items():
        print(f"  {g:3} {o['positions']:6} positions, same result {o['same']:.1%}, identical {o['identical']:.1%}, "
              f"same result without identical pairs {o['same, no twins']:.1%}")
    shares = {}
    print("\nMean cost of a Rook, Knight and Bishop in Elo with 1, 2 and 3+ timelines, then the shares of the first for 2 and 3+")
    for twins in ("all games", "identical games once"):
        r = {g: res[g][twins] for g in GROUPS}
        print(twins)
        d = {g: r[g]["draws"] for g in GROUPS}
        show("log-odds of the average score (the paper)", {g: r[g]["average"] for g in GROUPS}, {g: d[g][:, 0] for g in GROUPS})
        show("own starting advantage", {g: r[g]["own"][0] for g in GROUPS}, {g: d[g][:, 1] for g in GROUPS})
        show("the piece's effect varies as well", {g: r[g]["varies"][0] for g in GROUPS}, None)
        print("  spread of the starting advantage:", ", ".join(f"{g}: {r[g]['own'][1]:.2f}" for g in GROUPS))
        own = {g: r[g]["own"][0].mean() for g in GROUPS}
        shares[twins] = [[own[g] / own["1"], *np.percentile(d[g][:, 1].mean(1) / d["1"][:, 1].mean(1), [2.5, 97.5])] for g in GROUPS]
        # What the paper's measure would show if a piece cost the same within every position.
        cost, shown = r["1"]["own"][0].mean() / ELO, {}
        for g in GROUPS:
            p = [WEIGHTS @ (1 / (1 + np.exp(-(r[g]["own"][1] * NODES - c)))) for c in (0, cost)]
            shown[g] = (math.log(p[0] / (1 - p[0])) - math.log(p[1] / (1 - p[1]))) * ELO
        print("  shares the paper's measure would show if a piece cost the same within every position:",
              ", ".join(f"{g}: {shown[g] / shown['1']:.2f}" for g in ("2", "3+")))
    (WHY / "starting_advantage.json").write_text(json.dumps(shares, indent=1) + "\n")  # for Figure 14
    print("\nRun W, both boards in the same positions, mean cost of the piece taken (Rook, Knight or Bishop)", *w[0], sep="\n")
    print("\nRun W, Knights and Bishops on 'must' boards, cost in the centre, between and on the rim", *w[1], sep="\n")
