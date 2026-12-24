#!/usr/bin/env python3
"""Figure 12 of paper_draft.md, from the reports in data/odds_main."""
import re
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

from generate_data_figures import BASE, BLUE, GRID, INK2, ORANGE, ROOT, save

NAMES = {"Ra": "Rook a", "Rh": "Rook h", "Nb": "Knight b", "Ng": "Knight g", "Bc": "Bishop c", "Bf": "Bishop f",
         "Pa": "Pawn a", "Pd": "Pawn d", "Pf": "Pawn f", "Ph": "Pawn h"}


def costs(level):
    text = (ROOT / "data" / "odds_main" / f"report_{level}.txt").read_text()
    return {m[1]: tuple(map(float, m.groups()[1:])) for m in
            re.finditer(r"^(\w+)\s+games.*cost\s+(-?[\d.]+) Elo \[(-?\d+), (-?\d+)\]", text, re.M)}


def fig_missing_piece():
    fig, ax = plt.subplots(figsize=(6.5, 3.9))
    for level, color, dy, label in (("B", BLUE, -.16, "10,000 per move"), ("D_D2", ORANGE, .16, "100,000 per move")):
        c = costs(level)
        for i, p in enumerate(NAMES):
            e, lo, hi = c[p]
            ax.plot([lo, hi], [i + dy] * 2, color=color, lw=2, solid_capstyle="round", zorder=2)
            ax.plot(e, i + dy, "o", ms=6.5, color=color, mec="white", mew=1, zorder=3, label=label if i == 0 else None)
    ax.axvline(0, color=INK2, lw=1, zorder=1)
    for y in (1.5, 3.5, 5.5):
        ax.axhline(y, color=BASE, lw=.6)
    ax.set_yticks(range(len(NAMES)), NAMES.values())
    ax.invert_yaxis()
    ax.tick_params(length=0)
    ax.grid(axis="x", color=GRID, lw=.8)
    ax.set_axisbelow(True)
    ax.spines["left"].set_visible(False)
    ax.set_xlabel("What it costs to start without the piece, in Elo")
    ax.legend(frameon=False, loc="lower right")
    save(fig, "fig_missing_piece.png")


if __name__ == "__main__":
    fig_missing_piece()
