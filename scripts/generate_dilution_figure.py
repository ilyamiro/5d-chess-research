#!/usr/bin/env python3
"""Figure 13 of paper_draft.md: the cost of taking a Rook, Knight or Bishop away in the middle of the game,
by the number of active timelines, for runs M (10,000 positions per move) and M2 (100,000).

Exploratory (written 18 December 2026 after the results of M and M2 were seen). Prints the numbers it plots.
  generate_dilution_figure.py            (reads data/odds_more/M.jsonl.gz and M2.jsonl.gz)
"""
import collections
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

sys.path.insert(0, str(Path(__file__).resolve().parent))
import odds_more as om  # noqa: E402
from generate_data_figures import BLUE, GRID, INK2, ORANGE, ROOT, save  # noqa: E402

D = ROOT / "data" / "odds_more"


def by_timelines(run):
    info, y = om.midgames(D, [D / f"{run}.jsonl.gz"])
    cells, act = collections.defaultdict(list), collections.defaultdict(list)
    for (i, c), v in y.items():
        n = min(info[i]["active"], 5)
        cells[n, c] += [(i, x) for x in v]
        if c == "base":
            act[n].append(info[i]["active"])
    L, I, S = om.logit(cells)
    out = {}
    for n in sorted({k[0] for k in cells}):
        w = collections.Counter()
        for k in "RNB":
            w[n, "base"] += 1 / 3
            w[n, k + " past"] -= 1 / 3
        e, se = om.combo(L, I, w)
        x = sum(act[n]) / len(act[n])
        inv = sum(1 / a for a in act[n]) / len(act[n])
        out[n] = (x, e * om.ELO, se * om.ELO, S[n, "base"][1], inv)
        extra = f"  E[1/L]={inv:.4f}" if n == 5 else ""
        print(f"{run} timelines {n}{'+' if n == 5 else ' '} (mean {x:.2f})  positions {S[n, 'base'][1]:5d}  "
              f"R+N+B mean cost {e * om.ELO:6.1f} Elo [{(e - 1.96 * se) * om.ELO:.0f}, {(e + 1.96 * se) * om.ELO:.0f}]{extra}")
    return out


def main():
    fig, ax = plt.subplots(figsize=(6.5, 3.9))
    m = by_timelines("M")
    m2 = by_timelines("M2")
    one = m[1][1]
    print(f"Average-per-board prediction for M: 2={one/2:.1f}, 3={one/3:.1f}, 4={one/4:.1f}, 5+ (E[1/L])={one*m[5][4]:.1f} (1/E[L]={one/m[5][0]:.1f})")
    xs = [1 + k / 20 for k in range(0, 121)]
    ax.plot([1, 7], [one, one], "--", color=INK2, lw=1.2, zorder=1)
    ax.text(7, one - 8, "if material added up", ha="right", va="top", color=INK2, fontsize=9)
    ax.plot(xs, [one / x for x in xs], ":", color=INK2, lw=1.5, zorder=1)
    ax.text(7, one / 4 + 6, "if it were averaged (cost / n)", ha="right", va="bottom", color=INK2, fontsize=9)
    for res, color, dx, label in ((m, BLUE, -.06, "10,000 positions per move (M)"),
                                  (m2, ORANGE, .06, "100,000 positions per move (M2)")):
        for n, (x, e, se, _, _) in res.items():
            ax.plot([x + dx] * 2, [e - 1.96 * se, e + 1.96 * se], color=color, lw=2, solid_capstyle="round", zorder=2)
        ax.plot([v[0] + dx for v in res.values()], [v[1] for v in res.values()], "-o", color=color, lw=2, ms=7,
                mec="white", mew=1.5, zorder=3, label=label)
    ax.set_xticks([1, 2, 3, 4, m[5][0]], ["1", "2", "3", "4", f"5 or more\n(on average {m[5][0]:.1f})"])
    ax.set_xlim(.7, 7.2)
    ax.set_ylim(-60, 330)
    ax.axhline(0, color=INK2, lw=.8, zorder=1)
    ax.grid(axis="y", color=GRID, lw=.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    ax.set_xlabel("Active timelines in the position")
    ax.set_ylabel("Cost of a Rook, Knight or Bishop, in Elo")
    ax.legend(frameon=False, loc="upper right", bbox_to_anchor=(1, .93))
    save(fig, "fig_dilution.png")


if __name__ == "__main__":
    main()
