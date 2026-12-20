#!/usr/bin/env python3
"""The d-Pawn runs DC, DN, DNX, DK, DX, DC100, DN100 and DD (data/odds_dpawn/PROTOCOL_DP.md).

  odds_dpawn2.py report <data dir>     every run's costs and the main tests, from <dir>/<RUN>.jsonl.gz

All runs play the first lines of run P's book (control, no d-Pawn, no f-Pawn, interleaved), each
line twice, NEW as White and NEW as Black. The cost of a Pawn is minus the mean over both colours
of the change in log-odds of the side without it, against the side of the same colour played by
the same engine in the control games, in Elo. Standard errors are clustered by opening, also
between cells and between runs, since every run uses the same openings.
"""
import collections
import sys
from pathlib import Path

from odds_main import CELLS
from odds_more import combo, holm, load, logit, pval, show

# run: (NEW, BASE); one name means both sides are the same engine.
RUNS = {
    "DC": "Kairos, hand-written evaluation, 10,000 positions",
    "DN": "Kairos without mobility terms, 10,000 positions",
    "DNX": "NEW without mobility terms, BASE with them, 10,000 positions",
    "DK": "Kairos with its network, 50 positions",
    "DX": "NEW Kairos at 50 positions, BASE ftxi at 1 s",
    "DC100": "Kairos, hand-written evaluation, 100,000 positions",
    "DN100": "Kairos without mobility terms, 100,000 positions",
    "DD": "Kairos with its network, 1,000,000 positions",
}
MIXED = ("DNX", "DX")
OTHER = {"w": "b", "b": "w"}


def cells_of(run, files):
    cells, why = collections.defaultdict(list), collections.Counter()
    for r in load(files):
        e = r["reason"].split(":")[0].split(" (")[0]
        why[e] += 1
        if e in ("protocol", "illegal action", "nobestmove with legal actions"):
            continue
        p, s = CELLS[r["position"]]
        new = "w" if r["new_first"] else "b"  # NEW's colour
        white = r["score"] if r["new_first"] else 1 - r["score"]
        key = " ".join(r["moves"].split(" submit")[:4])
        if p == "none":  # NEW's score by its colour
            cells[run, "none", new].append((key, white if new == "w" else 1 - white))
        else:  # the score of the side without the Pawn, by its colour and by which engine it is
            role = "new" if new == s else "base"
            cells[run, p, s, role].append((key, white if s == "w" else 1 - white))
    return cells, why


def cost(run, p, role):
    """Weights of the cost of Pawn p when `role` (new, base or both) plays the side without it."""
    w = collections.Counter()
    roles = ("new", "base") if role == "both" else (role,)
    for r in roles:
        for s in "wb":
            k = -.5 / len(roles)
            w[run, p, s, r] += k
            if r == "new":  # NEW's control score with that colour
                w[run, "none", s] -= k
            else:  # BASE's control score with colour s is 1 - NEW's with the other colour
                w[run, "none", OTHER[s]] += k
    return w


def report(d):
    cells, have = {}, []
    for run in RUNS:
        f = Path(d) / f"{run}.jsonl.gz"
        if not f.exists():
            continue
        c, why = cells_of(run, [f])
        cells.update(c)
        have.append(run)
        print(f"{run}: {RUNS[run]}. {sum(why.values())} games, endings {dict(why)}")
    L, I, S = logit(cells)
    res = {}
    print("\nCost of the Pawn (positive = the side without it scores worse), against the control")
    for run in have:
        sw, sb = S[run, "none", "w"], S[run, "none", "b"]
        print(f"\n{run}  control: NEW scores {sw[0]:.3f} as White in {sw[1]}, {sb[0]:.3f} as Black in {sb[1]}")
        roles = (("new", "NEW lacks it"), ("base", "BASE lacks it"), ("both", "both")) if run in MIXED else (("both", ""),)
        for p in ("Pd", "Pf"):
            for role, lab in roles:
                res[run, p, role] = combo(L, I, cost(run, p, role))
                rs = ("new", "base") if role == "both" else (role,)
                sc = ", ".join(f"{t} {sum(S[run, p, s, r][0] * S[run, p, s, r][1] for r in rs) / sum(S[run, p, s, r][1] for r in rs):.3f}"
                               for s, t in (("w", "as White"), ("b", "as Black")))
                print(f"  {p} {lab:14s} {show(*res[run, p, role])}   without it scores {sc}")

    def diff(a, b):
        w = collections.Counter(cost(*a))
        w.subtract(cost(*b))
        return combo(L, I, w)

    def dmf(run, role):  # the d-Pawn's cost minus the f-Pawn's, the same role: the gap in strength cancels
        w = collections.Counter(cost(run, "Pd", role))
        w.subtract(cost(run, "Pf", role))
        return w

    tests = {}
    if "DN" in have:
        tests["1a. d-Pawn in DN (no mobility terms)"] = res["DN", "Pd", "both"]
    if {"DN", "DC"} <= set(have):
        tests["1b. d-Pawn, DN minus DC"] = diff(("DN", "Pd", "both"), ("DC", "Pd", "both"))
    if "DNX" in have:
        w = dmf("DNX", "base")
        w.subtract(dmf("DNX", "new"))
        tests["2. DNX, d minus f when the side without it has the mobility terms, minus when it hasn't"] = combo(L, I, w)
    if "DX" in have:
        tests["3a. DX, d minus f, ftxi lacks it against Kairos"] = combo(L, I, dmf("DX", "base"))
        tests["3b. DX, d minus f, Kairos lacks it against ftxi"] = combo(L, I, dmf("DX", "new"))
    if tests:
        h = holm({k: pval(*v) for k, v in tests.items()})
        print("\nMain tests (Holm over those present)")
        for k, (e, se) in tests.items():
            print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {h[k]:.2g}")
    print("\nExploratory")
    for a, b, lab in (("DN", "DC", "f-Pawn, DN minus DC"), ("DN100", "DN", "d-Pawn, DN100 minus DN"),
                      ("DC100", "DC", "d-Pawn, DC100 minus DC"), ("DN100", "DC100", "d-Pawn, DN100 minus DC100")):
        if {a, b} <= set(have):
            p = "Pf" if lab.startswith("f") else "Pd"
            print(f"  {lab}: {show(*diff((a, p, 'both'), (b, p, 'both')))}")
    for run in have:
        print(f"  {run}, d-Pawn minus f-Pawn: " + "; ".join(
            f"{r} lacks them {show(*combo(L, I, dmf(run, r)))}" for r in (("new", "base") if run in MIXED else ("both",))))
    if "DNX" in have:
        print(f"  f-Pawn in DNX, BASE lacks it minus NEW lacks it: {show(*diff(('DNX', 'Pf', 'base'), ('DNX', 'Pf', 'new')))}")
    if "DX" in have:
        print(f"  f-Pawn in DX, Kairos lacks it: {show(*res['DX', 'Pf', 'new'])}; ftxi lacks it: {show(*res['DX', 'Pf', 'base'])}")
    if {"DX", "DK"} <= set(have):
        print(f"  d-Pawn, Kairos lacks it against ftxi (DX) minus against itself (DK): {show(*diff(('DX', 'Pd', 'new'), ('DK', 'Pd', 'both')))}")


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "report":
        report(sys.argv[2])
    else:
        sys.exit(__doc__)
