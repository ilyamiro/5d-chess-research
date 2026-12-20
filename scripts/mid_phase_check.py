#!/usr/bin/env python3
"""Runs M and M2: does a piece cost less with more timelines, or only because those positions come later in the game?

Exploratory, written 18 December 2026 after the main results of M and M2 were seen.
Mean cost of the Rook, Knight and Bishop ("past"), split by group and by actions left in the source game, by action
number, and within the 3+ group by the number of timelines.

  mid_phase_check.py <game files ...>
"""
import sys, collections
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import odds_more as om
d = Path(__file__).resolve().parent.parent / "data" / "odds_more"
info, y = om.midgames(d, sys.argv[1:])
def split(fn, title):
    cells = collections.defaultdict(list)
    for (i, c), v in y.items():
        s = fn(info[i])
        if s is None: continue
        cells[s, c] += [(i, x) for x in v]
    L, I, S = om.logit(cells)
    print(f"\n-- {title}")
    for s in sorted({k[0] for k in cells}):
        w = collections.Counter()
        for k in "RNB":
            if (s, k + " past") in L:
                w[s, "base"] += 1/3; w[s, k + " past"] -= 1/3
        e, se = om.combo(L, I, w)
        out = []
        for k in "RNB":
            e2, se2 = om.combo(L, I, {(s, "base"): 1, (s, k + " past"): -1})
            out.append(f"{k} {e2*om.ELO:5.0f}")
        n = S[s, "base"][1]
        print(f"  {str(s):28s} base n={n:5d}  R+N+B mean {om.show(e, se)}   " + "  ".join(out))
left = lambda r: r["of"] - r["action"]
def bins(x, cuts):
    for c in cuts:
        if x <= c: return f"<= {c}"
    return f"> {cuts[-1]}"
split(lambda r: (r["group"], bins(left(r), [14, 25, 40])), "group, then actions left in the source game")
split(lambda r: (r["group"], bins(r["action"], [12, 20, 35, 50])), "group, then action number")
split(lambda r: (min(r["active"], 6), bins(left(r), [14, 25])) if r["group"] == 3 else None, "3+ group: timelines, then actions left")
split(lambda r: min(r["active"], 5) if r["group"] == 3 else None, "3+ group by timelines")
