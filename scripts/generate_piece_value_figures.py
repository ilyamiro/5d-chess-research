#!/usr/bin/env python3
"""Figures 14 and 15 of paper_draft.md, from runs M, M2, W and Y (run after piece_values.py more).

Figure 14: the cost of a Rook, Knight or Bishop taken from the last board only ("now"), by the number of
active timelines, as a share of its cost with one timeline, for runs M, M2, W and Y (Y3, Y2 and Y4).
Figure 15: run W, the cost of each piece by the kind of board it is taken from.
"""
import collections
import gzip
import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from odds_more import ELO, combo, logit, midgames  # noqa: E402
import piece_values as pv  # noqa: E402

F = ROOT / "figures"
INK, INK2, GRID, BASE = "#191919", "#666666", "#e7e7e7", "#c2c2c2"
BLUE, ORANGE, AQUA, YELLOW = "#257de0", "#f47230", "#00b894", "#f2a600"
NAMES = {"N": "Knight", "B": "Bishop", "R": "Rook"}
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "text.color": INK, "axes.labelcolor": INK2,
                     "xtick.color": INK2, "ytick.color": INK2, "axes.edgecolor": BASE, "axes.spines.top": False,
                     "axes.spines.right": False, "axes.titlesize": 10, "axes.titlelocation": "left",
                     "savefig.dpi": 300, "savefig.bbox": "tight", "savefig.pad_inches": .03})


def save(fig, name):
    fig.savefig(F / name)
    plt.close(fig)
    print("saved", name)


def ratio(L, I, top, bottom):
    """Fieller's 95% interval for the ratio of two combinations, as numbers."""
    (a, sa), (b, sb) = combo(L, I, top), combo(L, I, bottom)
    both = collections.Counter(top)
    both.update(bottom)
    cov, z2 = (combo(L, I, both)[1] ** 2 - sa ** 2 - sb ** 2) / 2, 1.96 ** 2
    A, B, C = b * b - z2 * sb ** 2, a * b - z2 * cov, a * a - z2 * sa ** 2
    r = (B * B - A * C) ** .5
    return a / b, (B - r) / A, (B + r) / A


def mean_now(gs_key):
    """Weights for the mean cost of R, N and B taken from the last board, for one group."""
    w = collections.Counter()
    for k in "RNB":
        w[gs_key, "base"] += 1 / 3
        w[gs_key, f"{k} now"] -= 1 / 3
    return w


def shares_mid(name):
    d = ROOT / "data" / "odds_more"
    info, y = midgames(d, [d / f"{name}.jsonl.gz"])
    cells = collections.defaultdict(list)
    for (i, c), v in y.items():
        g = info[i]["group"]
        cells[g, c] += [(i, x) for x in v]
        if c.endswith("past") and c[0] in "RNB" and c[0] + " now" not in info[i]["cells"]:
            cells[g, c[0] + " now"] += [(i, x) for x in v]
    L, I, _ = logit(cells)
    out = [ratio(L, I, mean_now(g), mean_now(1)) for g in (1, 2, 3)]
    print(name, "now, mean of R N B in Elo:", [round(combo(L, I, mean_now(g))[0] * ELO, 1) for g in (1, 2, 3)],
          "shares:", [tuple(round(x, 2) for x in r) for r in out])
    return out


def shares_w():
    d = ROOT / "data" / "piece_values"
    info, y = pv.games(d, [d / "W.jsonl.gz"])
    C = pv.cells_for(info, y, lambda r, c: (r["group"], c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    m = {g: pv.mean_cost([(g, k) for k in "RNB"], have) for g in (1, 2, 3)}
    out = [ratio(L, I, m[g], m[1]) for g in (1, 2, 3)]
    act = [r["active"] for r in info if r["group"] == 3]
    inv = sum(1 / a for a in act) / len(act)  # an average per board predicts the mean of 1/L, not 1/mean(L)
    print("W shares:", [tuple(round(x, 2) for x in r) for r in out], "mean active lines in group 3:",
          round(sum(act) / len(act), 2), "mean of 1/active:", round(inv, 3))
    return out, inv


def shares_y():
    """Run Y: one rule for every group (Y3 one timeline, Y2 two, Y4 three or more), both pools."""
    import why_runs as wr
    d = ROOT / "data" / "why"
    cells = collections.defaultdict(list)
    for n, g in ((3, 1), (2, 2), (4, 3)):
        info, y = wr.scores(d, f"why{n}", d / f"Y{n}.jsonl.gz", False)
        wr.book_cells(cells, g, info, y, lambda r: "all")
    L, I, _ = logit(cells)

    def m(g):
        w = collections.Counter()
        for k in "RNB":
            w[(g, "all", k), "base"] += 1 / 3
            w[(g, "all", k), "cut"] -= 1 / 3
        return w
    out = [ratio(L, I, m(g), m(1)) for g in (1, 2, 3)]
    print("Y shares:", [tuple(round(x, 2) for x in r) for r in out])
    return out


def fig_timelines():
    """Drawn at the width it has in the short paper, so that its text stays readable."""
    w, n3 = shares_w()  # n3: mean of 1/active timelines in run W's last group
    own = json.loads((ROOT / "data/why/starting_advantage.json").read_text())["all games"]  # starting_advantage.py
    runs = (("Run W, new games", w, BLUE, "o"), ("Run M", shares_mid("M"), ORANGE, "s"),
            ("Run M2, ten times the search", shares_mid("M2"), AQUA, "D"),
            ("Run Y, one rule", shares_y(), YELLOW, "^"),
            ("Run Y, own starting advantage", own, INK, "v"))
    fig, ax = plt.subplots(figsize=(2.8, 1.7))
    ax.plot([0, 1, 2], [1, 1 / 2, n3], color=INK2, lw=1.2, ls=":", zorder=1,
            label=f"Average per board (1, 0.5, {n3:.2f})")
    for j, (lab, s, c, m) in enumerate(runs):
        x = [i + (j - 2) * .09 for i in range(3)]
        for xi, (v, lo, hi) in zip(x, s):
            ax.plot([xi, xi], [lo, hi], color=c, lw=1.5, zorder=2)
        ax.plot(x, [v for v, _, _ in s], color=c, lw=1.2, marker=m, ms=5.5, mec="white", mew=.8, label=lab, zorder=3)
    ax.set_xticks(range(3), ["1", "2", "3 or more"], fontsize=8)
    ax.set_xlim(-.3, 2.4)
    ax.set_ylim(0, 1.12)
    ax.set_xlabel("Active timelines", fontsize=8)
    ax.set_ylabel("Cost as a share of the cost\nwith one timeline", fontsize=8)
    ax.grid(axis="y", color=GRID, lw=.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, labelsize=8)
    ax.legend(frameon=False, loc="upper left", bbox_to_anchor=(1.02, 1), fontsize=7.5, borderaxespad=0)
    save(fig, "fig_where_timelines.png")


def fig_board():
    n = json.loads((ROOT / "data" / "piece_values" / "W_numbers.json").read_text())
    fig, axs = plt.subplots(1, 2, figsize=(8, 3.0), sharey=True)
    boards = (("must", "Must move there", BLUE, "o"), ("may", "May move there", ORANGE, "s"),
              ("wait", "Opponent moves there next", AQUA, "D"))
    for ax, g, ttl in ((axs[0], 2, "(a) Two timelines"), (axs[1], 3, "(b) Three or more")):
        for j, (b, lab, c, m) in enumerate(boards):
            for i, k in enumerate("RNB"):
                v, se = n[f"{b} {g}"][k], n[f"{b} {g} se"][k]
                yv = i + (1 - j) * .22
                ax.plot([v - 1.96 * se, v + 1.96 * se], [yv, yv], color=c, lw=2)
                ax.scatter(v, yv, s=56, color=c, marker=m, ec="white", lw=1.5, zorder=3,
                           label=lab if i == 0 else None)
        ax.axvline(0, color=BASE, lw=1)
        ax.set_yticks(range(3), [NAMES[k] for k in "RNB"])
        ax.set_ylim(-.5, 2.5)
        ax.grid(axis="x", color=GRID, lw=.8)
        ax.set_axisbelow(True)
        ax.tick_params(length=0)
        ax.set_title(ttl)
        ax.set_xlabel("Cost of taking the piece away (Elo)")
    h, lab = axs[0].get_legend_handles_labels()
    fig.legend(h, lab, ncol=3, loc="lower center", frameon=False, bbox_to_anchor=(.5, -.1))
    fig.tight_layout()
    save(fig, "fig_where_board.png")


if __name__ == "__main__":
    fig_timelines()
    fig_board()
