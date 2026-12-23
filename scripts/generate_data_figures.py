#!/usr/bin/env python3
"""Figures 3, 6 and 8-11 of paper_draft.md (run after extract_positions.py and the regression scripts)."""
import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parents[1]
D, F = ROOT / "data" / "position_features", ROOT / "figures"
INK, INK2, GRID, BASE = "#191919", "#666666", "#e7e7e7", "#c2c2c2"
BLUE, ORANGE, AQUA = "#257de0", "#f47230", "#00b894"
SEQ = LinearSegmentedColormap.from_list("b", ["#ffffff", "#cce3fd", "#84b9f3", "#338ced"])
NAMES = {"P": "Pawn", "N": "Knight", "B": "Bishop", "R": "Rook", "Q": "Queen"}
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "text.color": INK, "axes.labelcolor": INK2,
                     "xtick.color": INK2, "ytick.color": INK2, "axes.edgecolor": BASE, "axes.spines.top": False,
                     "axes.spines.right": False, "axes.titlesize": 10, "axes.titlelocation": "left",
                     "savefig.dpi": 300, "savefig.bbox": "tight", "savefig.pad_inches": .03})


def save(fig, name):
    fig.savefig(F / name)
    plt.close(fig)
    print("saved", name)


def fig_2d():
    """Moves from every square of one empty board."""
    def count(p, x, y):
        rook, bish = [(1, 0), (-1, 0), (0, 1), (0, -1)], [(1, 1), (1, -1), (-1, 1), (-1, -1)]
        ok = lambda a, b: 0 <= a < 8 and 0 <= b < 8
        if p == "Knight":
            return sum(ok(x + a, y + b) for a in (-2, -1, 1, 2) for b in (-2, -1, 1, 2) if abs(a) != abs(b))
        if p == "King":
            return sum(ok(x + a, y + b) for a, b in rook + bish)
        return sum(ok(x + k * a, y + k * b) for a, b in (rook if p == "Rook" else bish) for k in range(1, 8))

    fig, axs = plt.subplots(1, 4, figsize=(8, 2.6))
    for ax, p in zip(axs, ["Rook", "Bishop", "King", "Knight"]):
        g = np.array([[count(p, x, y) for x in range(8)] for y in range(8)])
        ax.imshow(g, cmap=SEQ, vmin=0, vmax=20, origin="lower")
        for y in range(8):
            for x in range(8):
                ax.text(x, y, g[y, x], ha="center", va="center", fontsize=7.5)
        ax.set_title(f"{p}: {g.sum()}/64 = {g.mean():g}")
        ax.set_xticks(range(8), "abcdefgh")
        ax.set_yticks(range(8), range(1, 9))
        ax.tick_params(length=0)
        ax.spines[:].set_visible(False)
    fig.tight_layout()
    save(fig, "fig_2d_mobility.png")


def fig_own_past():
    """Schematic: a Rook that stays on its square meets its own copy one turn back.
    Drawn at the width it has in the short paper, like fig_reduction, so that its text stays readable."""
    fig, axs = plt.subplots(1, 2, figsize=(4.8, 1.35))
    for ax, moved in zip(axs, (False, True)):
        for t in range(4):
            x0 = t * 5.2
            for i in range(4):
                for j in range(4):
                    ax.add_patch(plt.Rectangle((x0 + i, j), 1, 1, fc="#f3f3f3" if (i + j) % 2 else "#ffffff", ec="none"))
            ax.add_patch(plt.Rectangle((x0, 0), 4, 4, fc="none", ec=BLUE if t == 3 else BASE, lw=1.5 if t == 3 else 1))
            rx, ry = (0, 3) if (t < 3 and moved) else (2, 1)
            ax.text(x0 + rx + .5, ry + .45, "\u265c", fontsize=11, ha="center", va="center",
                    color=INK if t == 3 else "#8a8a8a", zorder=4)
            ax.text(x0 + 2, -.9, "now" if t == 3 else f"{3 - t} back", ha="center", color=INK2, fontsize=7)
        end = 5.2 * 2 + 3.25 if not moved else 2.5
        ax.annotate("", xy=(end, 1.5), xytext=(3 * 5.2 + 2.0, 1.5), arrowprops=dict(arrowstyle="-|>", color=ORANGE, lw=1.5), zorder=3)
        ax.set_title("(b) Just arrived: the past is open" if moved else
                     "(a) Stood still: its own copy blocks it", fontsize=7.5)
        ax.set_xlim(-.3, 20)
        ax.set_ylim(-1.3, 4.3)
        ax.set_aspect("equal")
        ax.axis("off")
    fig.tight_layout()
    save(fig, "fig_own_past.png")


def mob(name, by):
    s = pd.read_parquet(D / f"{name}_mobility.parquet").groupby(by).sum(numeric_only=True)
    return s


def fig_reduction():
    fig, axs = plt.subplots(1, 2, figsize=(4.8, 2.1), sharex=True, sharey=True)
    order = ["Q", "B", "N", "R"]
    for ax, (name, ttl) in zip(axs, (("human", "(a) Human games"), ("kairos", "(b) Kairos engine games"))):
        s = mob(name, "piece")
        for i, p in enumerate(reversed(order)):
            r = s.loc[p]
            e = r.empty_sq / r.n
            o = r.occ / r.n
            a = e - (r.own_past_lost / r.n if p in "RQ" else 0)
            ax.plot([o, e], [i, i], color=BASE, lw=2, zorder=1)
            ax.scatter(e, i, s=30, color=BLUE, zorder=3, ec="white", lw=1)
            if p in "RQ":
                ax.scatter(a, i, s=30, color=AQUA, zorder=3, ec="white", lw=1, marker="D")
                ax.text(a, i - .2, f"{a:.1f}", ha="center", va="top", fontsize=7)
            ax.scatter(o, i, s=30, color=ORANGE, zorder=3, ec="white", lw=1, marker="s")
            ax.text(e, i + .2, f"{e:.1f}", ha="center", fontsize=7)
            ax.text(o, i - .2, f"{o:.1f}", ha="center", va="top", fontsize=7)
        ax.set_yticks(range(4), [NAMES[p] for p in reversed(order)], fontsize=8)
        ax.set_ylim(-.7, 3.6)
        ax.set_xlim(0, 64)
        ax.grid(axis="x", color=GRID, lw=.8)
        ax.set_axisbelow(True)
        ax.tick_params(length=0, labelsize=7.5)
        ax.set_title(ttl, fontsize=8)
        ax.set_xlabel("Average number of moves", fontsize=7.5)
    h = [plt.Line2D([], [], marker=m, color="none", mfc=c, mec="white", ms=6) for m, c in (("o", BLUE), ("D", AQUA), ("s", ORANGE))]
    fig.legend(h, ["Empty boards", "After its own past copies block it", "Real boards"],
               ncol=3, fontsize=7.5, columnspacing=1.2, handletextpad=.2, loc="lower center", frameon=False, bbox_to_anchor=(.5, -.07))
    fig.tight_layout()
    save(fig, "fig_mobility_reduction.png")


def fig_turns():
    fig, axs = plt.subplots(1, 2, figsize=(8, 3.0), sharey=True)
    for ax, (name, ttl) in zip(axs, (("human", "(a) Human games"), ("kairos", "(b) Kairos engine games"))):
        s = mob(name, ["piece", "turn_bin"])
        for p, c, m in (("N", BLUE, "o"), ("B", AQUA, "D"), ("R", ORANGE, "s")):
            y = (s.loc[p].occ / s.loc[p].n).to_numpy()
            ax.plot(range(5), y, color=c, lw=2, marker=m, ms=7, mec="white", label=NAMES[p])
            dy = {"N": .55 if name == "kairos" else -.45, "B": -.1 if name == "kairos" else .45, "R": 0}[p]
            ax.text(4.12, y[-1] + dy, f"{NAMES[p]} {y[-1]:.1f}", va="center", fontsize=8.5)
        ax.set_xticks(range(5), ["1\u20135", "6\u201310", "11\u201315", "16\u201320", "21+"])
        ax.set_xlim(-.2, 5.1)
        ax.set_ylim(0, 14)
        ax.grid(axis="y", color=GRID, lw=.8)
        ax.set_axisbelow(True)
        ax.tick_params(length=0)
        ax.set_title(ttl)
        ax.set_xlabel("Turn of the present")
    axs[0].set_ylabel("Moves on real boards")
    axs[0].legend(frameon=False, loc="upper left", fontsize=8.5)
    fig.tight_layout()
    save(fig, "fig_mobility_by_turn.png")


def fig_values():
    r = json.loads((D / "regression_results.json").read_text())
    fig, axs = plt.subplots(1, 2, figsize=(8, 3.2), sharey=True, gridspec_kw={"width_ratios": [1.35, 1]})
    std = {"N": 3, "B": 3, "R": 5, "Q": 9}
    order = ["R", "N", "B", "Q"]
    for ax, key, ttl in ((axs[0], "allTZ_L1", "(a) Kairos, 47,681 games"), (axs[1], "human_L1", "(b) Human, 2,600 games")):
        for i, p in enumerate(order):
            v, lo, hi = r[key]["per_P"][p]
            ax.plot([lo, hi], [i, i], color=BLUE, lw=2)
            ax.scatter(v, i, s=64, color=BLUE, ec="white", lw=1.5, zorder=3)
            ax.scatter(std[p], i, s=60, color=ORANGE, marker="D", ec="white", lw=1.5, zorder=2)
            ax.text(v, i + .2, f"{v:.1f}", ha="center", fontsize=8.5)
        ax.axvline(0, color=BASE, lw=1)
        ax.set_yticks(range(4), [NAMES[p] for p in order])
        ax.set_ylim(-.5, 3.6)
        ax.grid(axis="x", color=GRID, lw=.8)
        ax.set_axisbelow(True)
        ax.tick_params(length=0)
        ax.set_title(ttl)
        ax.set_xlabel("Value in Pawns")
    axs[0].set_xlim(-.5, 11.5)
    axs[1].set_xlim(-1.8, 9.8)
    h = [plt.Line2D([], [], marker="o", color=BLUE, lw=2, mec="white", ms=8),
         plt.Line2D([], [], marker="D", color="none", mfc=ORANGE, mec="white", ms=8)]
    fig.legend(h, ["5D estimate with 95% interval", "Normal chess value (3, 3, 5, 9)"], ncol=2, loc="lower center",
               frameon=False, bbox_to_anchor=(.5, -.07))
    fig.tight_layout()
    save(fig, "fig_piece_values.png")


def fig_loser(shares):
    fig, ax = plt.subplots(figsize=(7.2, 3))
    x = np.arange(5)
    ax.axhline(50, color=INK2, lw=1, ls=(0, (4, 3)))
    for name, c, m, lab in (("kairos", BLUE, "o", "Kairos"), ("human", ORANGE, "s", "Human")):
        y = [100 * v for v in shares[name]]
        ax.plot(x, y, color=c, lw=2, marker=m, ms=8, mec="white", label=lab)
        for i, v in enumerate(y):
            up = (name == "kairos") == (shares["kairos"][i] >= shares["human"][i])
            v_pos = v + (2.4 if up else -5)
            ax.text(i, v_pos, f"{v:.0f}%", ha="center", fontsize=8.5, zorder=5,
                    bbox=dict(fc="white", ec="none", pad=.6))
    ax.text(4.45, 51, "half", color=INK2, fontsize=8.5)
    ax.set_xticks(x, ["21 or more", "11\u201320", "5\u201310", "3\u20134", "1\u20132"])
    ax.set_xlim(-.3, 4.8)
    ax.set_ylim(38, 84)
    ax.set_xlabel("Player turns left until the game ended")
    ax.set_ylabel("Made by the eventual loser (%)")
    ax.set_title("New timelines made by the player who goes on to lose")
    ax.grid(axis="y", color=GRID, lw=.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0)
    ax.legend(frameon=False, loc="upper left")
    save(fig, "fig_who_branches.png")


if __name__ == "__main__":
    fig_2d()
    fig_own_past()
    fig_reduction()
    fig_turns()
    fig_values()
    r = json.loads((D / "regression_results.json").read_text())
    fig_loser(r["branching_by_loser"])
