#!/usr/bin/env python3
"""Run P: the d-Pawn against a ten times stronger opponent (data/odds_dpawn/PROTOCOL.md).

  odds_dpawn.py book <data/odds_main/book.g.gz> <out dir>   the control, d-Pawn and f-Pawn lines of level B
  odds_dpawn.py report <dir or files ...>                   effects and tests from the game files

NEW searches 100,000 positions per move and BASE 10,000 (sprt --nodes-new). Every line is played
twice, NEW as White and NEW as Black, so each missing Pawn meets both a stronger and a weaker
opponent. Costs are measured against the control games with the same gap in strength and colours.
"""
import collections
import gzip
import sys
from pathlib import Path

from odds_main import CELLS
from odds_more import combo, gz, holm, load, logit, pval, show

KEEP = ("none", "Pd", "Pf")


def book(src, out):
    lines = [x.rstrip("\n") for x in gzip.open(src, "rt")]
    keep = [x for x in lines if CELLS[x.split(" moves ")[0][4:]][0] in KEEP]
    out.mkdir(parents=True, exist_ok=True)
    gz(out / "dpawn.g.gz", keep)
    print(len(lines), "lines in level B's book,", len(keep), "kept")


def report(files):
    cells, why = collections.defaultdict(list), collections.Counter()
    for r in load(files):
        e = r["reason"].split(":")[0].split(" (")[0]
        why[e] += 1
        if e in ("protocol", "illegal action", "nobestmove with legal actions"):
            continue
        p, s = CELLS[r["position"]]
        white = r["score"] if r["new_first"] else 1 - r["score"]  # NEW plays White when new_first
        strong = "w" if r["new_first"] else "b"
        key = " ".join(r["moves"].split(" submit")[:4])
        if p == "none":  # the score of the weaker side, by its colour
            weak = "b" if strong == "w" else "w"
            cells["none", weak].append((key, white if weak == "w" else 1 - white))
        else:  # the score of the side without the Pawn, by its colour and by who is stronger
            role = "weak" if strong != s else "strong"
            cells[p, s, role].append((key, white if s == "w" else 1 - white))
    print(sum(why.values()), "games, endings", dict(why))
    L, I, S = logit(cells)
    print(f"\nnothing missing: the weaker side scores {S['none', 'w'][0]:.3f} as White in {S['none', 'w'][1]}, "
          f"{S['none', 'b'][0]:.3f} as Black in {S['none', 'b'][1]}")

    def cost(p, role):
        # minus the change in log-odds of the side without the Pawn, against the control side of the
        # same colour and strength (the weaker side of the control, or the stronger one)
        w = collections.Counter()
        for s in "wb":
            w[p, s, role] -= .5
            if role == "weak":
                w["none", s] += .5
            else:  # the stronger side of the control has the other colour's weak score
                w["none", "b" if s == "w" else "w"] -= .5
        return w

    print("\nCost of the Pawn (positive = the side without it scores worse), against the control")
    res = {}
    for p in ("Pd", "Pf"):
        for role, lab in (("weak", "the side with all its Pawns is ten times stronger"),
                          ("strong", "the side without the Pawn is ten times stronger")):
            res[p, role] = combo(L, I, cost(p, role))
            line = f"  {p}, {lab}: {show(*res[p, role])}"
            line += "   scores " + ", ".join(f"as {t} {S[p, s, role][0]:.3f} in {S[p, s, role][1]}" for s, t in (("w", "White"), ("b", "Black")))
            print(line)
    d = cost("Pd", "weak")
    d.subtract(cost("Pd", "strong"))
    tests = {"d-Pawn, the side with all its Pawns stronger": res["Pd", "weak"],
             "d-Pawn, difference between the two (stronger opponent minus weaker)": combo(L, I, d)}
    h = holm({k: pval(*v) for k, v in tests.items()})
    print("\nMain tests (Holm over the two)")
    for k, (e, se) in tests.items():
        print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {h[k]:.2g}")
    f = cost("Pf", "weak")
    f.subtract(cost("Pf", "strong"))
    print(f"\nExploratory: the same difference for the f-Pawn: {show(*combo(L, I, f))}")


if __name__ == "__main__":
    if sys.argv[1] == "book":
        book(sys.argv[2], Path(sys.argv[3]))
    else:
        report(sys.argv[2:])
