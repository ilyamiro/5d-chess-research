#!/usr/bin/env python3
"""Games that start with one piece missing (NEXT_STEPS.md, Section 1).

  odds_pilot.py books <kairos data/book.g> <dir>   write one opening file per side and missing piece
  odds_pilot.py report <dir>                       effect of each missing piece from <dir>/*.jsonl

The piece is missing on both starting boards (turn 0 and turn 1), so no copy of it is left in the
past. Openings are the first 4 actions of the Kairos book; those that touch its square are skipped.
Games: sprt --new kairos --base kairos --book <dir>/<file>.g --unpaired --nodes 1000 --games-out ...
"""
import collections
import json
import math
import re
import sys
from pathlib import Path

BACK, PAWNS = "R*NBQK*BNR*", "P*P*P*P*P*P*P*P*"
BOARD = f"{BACK.lower()}/{PAWNS.lower()}/8/8/8/8/{PAWNS}/{BACK}"
PIECES = {"Pa": "a2", "Pd": "d2", "Pf": "f2", "Ph": "h2", "N": "b1", "Ng": "g1", "B": "c1", "Bf": "f1", "R": "a1", "Rh": "h1", "Q": "d1"}


def without(side, sq):
    """Starting board with the piece on `sq` (White's square) missing for `side`."""
    row = re.findall(r"[A-Z]\*?", PAWNS if sq[1] == "2" else BACK)
    row["abcdefgh".index(sq[0])] = "1"
    old, new = (PAWNS if sq[1] == "2" else BACK), "".join(row)
    return BOARD.replace(old, new) if side == "w" else BOARD.replace(old.lower(), new.lower())


def books(src, out):
    start = f"[{BOARD}:0:0:b][{BOARD}:0:1:w]"
    ops = set()
    for line in open(src):
        if start in line and " moves " in line:
            a = [x.strip() for x in line.split(" moves ")[1].split("submit") if x.strip()][:4]
            if len(a) == 4 and all(re.fullmatch(r"\(0T\d+\)[a-h]\d[a-h]\d", x) for x in a):
                ops.add(tuple(a))
    out.mkdir(parents=True, exist_ok=True)
    jobs = [("w0", BOARD, None)]
    for p, sq in PIECES.items():
        jobs += [(f"w{p}", without("w", sq), sq), (f"b{p}", without("b", sq), sq[0] + {"1": "8", "2": "7"}[sq[1]])]
    for name, board, sq in jobs:
        use = [o for o in sorted(ops) if sq is None or not any(sq in m.split(")")[1] for m in o)]
        with open(out / f"{name}.g", "w") as f:
            for o in use:
                f.write(f"G 1 size 8x8 odd fen [{board}:0:0:b][{board}:0:1:w] moves {' '.join(m + ' submit' for m in o)}\n")
        print(name, len(use), "openings")


def cell(path, missing_white):
    """Score of the side without the piece: log-odds and variance clustered by opening."""
    g = [json.loads(x) for x in open(path)]
    y = [(r["score"] if r["new_first"] else 1 - r["score"]) for r in g]
    y = y if missing_white else [1 - v for v in y]
    n, s = len(y), (sum(y) + .5) / (len(y) + 1)
    cl = collections.defaultdict(float)
    for r, v in zip(g, y):
        cl[" ".join(r["moves"].split(" submit")[:4])] += v - s
    k = len(cl)
    return math.log(s / (1 - s)), k / (k - 1) * sum(v * v for v in cl.values()) / (n * s * (1 - s)) ** 2, s, n, k


def report(d):
    E = {}
    for p in PIECES:
        if not (d / f"w{p}.jsonl").exists():
            continue
        (a, va, sa, na, ka), (b, vb, sb, nb, kb) = cell(d / f"w{p}.jsonl", True), cell(d / f"b{p}.jsonl", False)
        E[p] = (-(a + b) / 2, (va + vb) / 4)
        e, se = E[p][0], E[p][1] ** .5
        print(f"{p:3s} games {na + nb}  openings {ka}+{kb}  score without it: White {sa:.3f} Black {sb:.3f}"
              f"  effect {e:.3f} (se {se:.3f}) = {e * 400 / math.log(10):.0f} Elo [{(e - 1.96 * se) * 173.7:.0f}, {(e + 1.96 * se) * 173.7:.0f}]")
    for x, y in (("R", "N"), ("R", "B"), ("Rh", "N"), ("Rh", "B"), ("B", "N"), ("Pf", "Pa"), ("Pf", "Pd"), ("Pf", "Ph")):
        if x in E and y in E:
            z = (E[x][0] - E[y][0]) / (E[x][1] + E[y][1]) ** .5
            print(f"  {x} - {y}: {E[x][0] - E[y][0]:+.3f}, z {z:+.2f}, p {math.erfc(abs(z) / 2**.5):.3f}")


if sys.argv[1] == "books":
    books(sys.argv[2], Path(sys.argv[3]))
else:
    report(Path(sys.argv[2]))
