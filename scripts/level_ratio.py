#!/usr/bin/env python3
"""Does a missing Rook get closer to a missing Bishop with more search? (data/odds_main/PROTOCOL_D2.md)

  level_ratio.py <games of level B> -- <games of level D ...>   [--against]

The Rook in Bishops at both levels and their difference. Both levels use the same openings, so the standard
error adds up every opening's influence on both ratios. --against counts the games that the engine left
unfinished as losses without a Rook and wins without any other piece.
"""
import collections
import math
import sys

import odds_main
from odds_more import combo, fieller, holm, load, logit, pval, show

PAIRS = {"R": ("Ra", "Rh"), "N": ("Nb", "Ng"), "B": ("Bc", "Bf")}


def cells(files, tag, against):
    out = collections.defaultdict(list)
    for r in load(files):
        p, side = odds_main.CELLS[r["position"]]
        white = r["score"] if r["new_first"] else 1 - r["score"]
        y = 1 - white if side == "b" else white
        if r["reason"].startswith(("protocol", "illegal action", "nobestmove with legal actions")):
            if not against:
                continue
            y = 0 if p in PAIRS["R"] else 1
        out[tag, p, side].append((" ".join(r["moves"].split(" submit")[:4]), y))
    return out


def cost(tag, k, f=1.0):
    return {(tag, p, s): -f / 4 for p in PAIRS[k] for s in "wb"}


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if x != "--against"]
    i = a.index("--")
    against = "--against" in sys.argv
    L, I, S = logit({**cells(a[:i], "B", against), **cells(a[i + 1:], "D", against)})
    ratio, move = {}, collections.defaultdict(float)
    for tag, sign in (("B", -1), ("D", 1)):
        r, b = combo(L, I, cost(tag, "R"))[0], combo(L, I, cost(tag, "B"))[0]
        ratio[tag] = r / b
        w = {**cost(tag, "R", 1 / b), **cost(tag, "B", -r / b / b)}
        for c, k in w.items():
            for o, v in I[c].items():
                move[o] += sign * k * v
        print(f"level {tag}: Rook in Bishops {fieller(L, I, cost(tag, 'R'), cost(tag, 'B'))}, "
              f"Knight {fieller(L, I, cost(tag, 'N'), cost(tag, 'B'))}")
        tests = {k: combo(L, I, {**cost(tag, "R"), **cost(tag, k, -1.0)}) for k in "BN"}
        h = holm({k: pval(*v) for k, v in tests.items()})
        for k, v in tests.items():
            print(f"  Rooks - {k}: {show(*v)}, Holm {h[k]:.2g}")
    d, se = ratio["D"] - ratio["B"], sum(v * v for v in move.values()) ** .5
    print(f"Rook in Bishops, D minus B: {d:+.3f} [{d - 1.96 * se:.3f}, {d + 1.96 * se:.3f}], p {math.erfc(abs(d / se) / 2 ** .5):.2g}")
