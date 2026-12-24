#!/usr/bin/env python3
"""The full piece-value table (paper Section 22): every method of the paper side by side, in Bishops.

  piece_value_table.py            prints the table and writes data/piece_values/all_methods.csv

Nothing here is estimated again. Every number is read from a report file or a results file that an
earlier script wrote, so each row can be traced to its source (the 'source' column).
"""
import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "data"
NUM = r"([-+]?\d+\.\d+)"


def average(path):
    """'Rook average ... = 0.56 Bishops [0.51, 0.62]' lines of odds_main.py and odds_more.py."""
    out = {}
    for line in open(path):
        m = re.match(rf"(Rook|Knight|Queen)\s+average.*= {NUM} Bishops \[{NUM}, {NUM}\]", line)
        if m:
            out[{"Rook": "R", "Knight": "N", "Queen": "Q"}[m[1]]] = tuple(map(float, m.groups()[1:]))
    return out


def middle(path, run):
    """'R past cost ... in Bishops 0.62 [0.55, 0.68]' lines of the middle-game runs, by group."""
    rows, group = [], None
    for line in open(path):
        if line.startswith("== "):
            group = line[3:].split(":")[0]
            rows.append([group, {}])
        m = re.match(rf"([RNQP]) past cost .* in Bishops {NUM} \[{NUM}, {NUM}\]", line)
        if m and rows:
            rows[-1][1][m[1]] = tuple(map(float, m.groups()[1:]))
    return [(f"{run}, {g}", v) for g, v in rows if v and g != "2 and more"]


def regression():
    r = json.load(open(D / "position_features/regression_results.json"))["allTZ_L1"]["per_B"]
    old = {k: tuple(r[k]) for k in "NRQP"}
    new = {}
    for line in open(D / "holdout/report.txt"):
        m = re.match(rf"\s+([PNRQ])\s+\S+ \(\S+\)\s+/B {NUM} \[{NUM}, {NUM}\]", line)
        if m:
            new[m[1]] = tuple(map(float, m.groups()[1:]))
    return old, new


def table():
    rows = []
    old, new = regression()
    rows.append(("Regression on finished games, one timeline", "Kairos games used for Table 14", old, "regression_results.json allTZ_L1"))
    rows.append(("Regression on finished games, one timeline", "Kairos games not used before", new, "holdout/report.txt"))
    for lvl, what in (("A", "1,000 positions"), ("B", "10,000 positions (main)"), ("C", "10,000, no network"), ("D_D2", "100,000 positions")):
        rows.append(("Missing from the start", f"Kairos {lvl[0]}, {what}", average(D / f"odds_main/report_{lvl}.txt"), f"odds_main/report_{lvl}.txt"))
    for run, what in (("E", "equal piece values"), ("X", "values of normal chess")):
        rows.append(("Missing from the start", f"Kairos {run}, {what}", average(D / f"odds_more/report_{run}.txt"), f"odds_more/report_{run}.txt"))
    for f, what in (("F2_F2b", "ftxi F2, 1 s (main)"), ("F3", "ftxi F3, 1 s, faster copy")):
        rows.append(("Missing from the start", what, average(D / f"odds_main/report_{f}.txt"), f"odds_main/report_{f}.txt"))
    for run, what in (("M", "Kairos, 10,000 positions"), ("M2", "Kairos, 100,000 positions")):
        for name, v in middle(D / f"odds_more/report_{run}.txt", run):
            rows.append(("Taken in the middle of the game", f"{name.split(', ')[1]} ({what})", v, f"odds_more/report_{run}.txt"))
    return rows


def fmt(v):
    return f"{v[0]:.2f} ({v[1]:.2f} to {v[2]:.2f})" if v else ""


if __name__ == "__main__":
    rows = table()
    with open(D / "piece_values/all_methods.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["method", "games", "piece", "in_bishops", "low", "high", "source"])
        for meth, what, vals, src in rows:
            for k, v in vals.items():
                w.writerow([meth, what, k, *v, src])
    print("| Method | Games | Rook | Knight | Queen | Pawn |\n|:--|:--|:--:|:--:|:--:|:--:|")
    for meth, what, v, src in rows:
        print(f"| {meth} | {what} | {fmt(v.get('R'))} | {fmt(v.get('N'))} | {fmt(v.get('Q'))} | {fmt(v.get('P'))} |")
