#!/usr/bin/env python3
"""Run W, where a piece is worth most (data/piece_values/PROTOCOL.md).

  piece_values.py book <odds_where output> <out dir>      where.g.gz and where_positions.jsonl.gz
  piece_values.py report <out dir> <game files ...>       the tests of the protocol
  piece_values.py more <out dir> <game files ...>         secondary and exploratory numbers, W_numbers.json

Positions come from Kairos games never used before (the holdout games of Section 16.2). In each, one
Rook, Knight or Bishop of the side to move is taken from the last board of a timeline, as in a capture:
from a board it must move on ("must"), one it may move on ("may"), or one where the opponent moves next
("wait"). The cost of a piece is how much the side to move scores less without it, in Elo.
"""
import collections
import gzip
import json
import random
import re
import sys
from pathlib import Path

from odds_more import ELO, combo, fieller, gz, holm, load, logit, pval, show

GROUPS = {1: 4000, 2: 6000, 3: 6000}  # positions with 1, 2 and 3 or more active timelines
CENTRE = {f + r for f in "cdef" for r in "3456"}
RIM = {f + r for f in "abcdefgh" for r in "18"} | {f + r for f in "ah" for r in "234567"}
KINDS = "RNB"


def ring(sq):
    return "centre" if sq in CENTRE else "rim" if sq in RIM else "between"


def ahead(sq, black):
    """In the opponent's half of the board."""
    return (int(sq[1]) >= 5) != black


def book(src, out):
    """One position per source game; the rarest group chooses first, as in run M."""
    pos = [json.loads(x) for x in open(src)]
    random.Random(20261218).shuffle(pos)
    used, take = set(), {g: [] for g in GROUPS}
    for g in (3, 2, 1):
        for r in pos:
            if min(r["active"], 3) == g and r["id"] not in used and len(take[g]) < GROUPS[g]:
                used.add(r["id"])
                take[g].append(r)
    lines, info = [], []
    for g in GROUPS:
        assert len(take[g]) == GROUPS[g], (g, len(take[g]))
        for r in take[g]:
            names = ["base"] + [f"{c['board']} {i}" for i, c in enumerate(r["cells"])]
            lines += [f"G 1 {r['base']} moves"] + [f"G 1 {c['fen']} moves" for c in r["cells"]]
            info.append(json.dumps({"group": g, "names": names, **{k: v for k, v in r.items() if k not in ("base",)},
                                    "cells": [{k: v for k, v in c.items() if k != "fen"} for c in r["cells"]]}))
    out.mkdir(parents=True, exist_ok=True)
    gz(out / "where.g.gz", lines)
    gz(out / "where_positions.jsonl.gz", info)
    n = collections.Counter((json.loads(x)["group"], c["board"], c["kind"]) for x in info for c in json.loads(x)["cells"])
    print(len(lines), "lines,", len(info), "positions")
    for k in sorted(n):
        print(" ", k, n[k])


def games(d, files):
    """Score of the side to move, per position and line."""
    info = [json.loads(x) for x in gzip.open(d / "where_positions.jsonl.gz", "rt")]
    keys, text = {}, (x.strip()[4:].removesuffix(" moves") for x in gzip.open(d / "where.g.gz", "rt"))
    for i, r in enumerate(info):
        for j in range(len(r["names"])):
            keys.setdefault(next(text), []).append((i, j))
    y, why = collections.defaultdict(list), collections.Counter()
    for r in load(files):
        e = r["reason"].split(":")[0].split(" (")[0]
        why[e] += 1
        if e not in ("protocol", "illegal action", "nobestmove with legal actions"):
            for k in keys[r["position"]]:
                y[k].append(r["score"] if r["new_first"] else 1 - r["score"])
    print(sum(why.values()), "games, endings", dict(why))
    return info, y


def cells_for(info, y, select):
    """Cells "base" and "cut" for every class that select(position, cell) returns (or None)."""
    cells = collections.defaultdict(list)
    for i, r in enumerate(info):
        base = y.get((i, 0), [])
        for j, c in enumerate(r["cells"], 1):
            k = select(r, c)
            cut = y.get((i, j), [])
            if k is None or not base or not cut:
                continue
            cells[(k, "base")] += [(i, s) for s in base]
            cells[(k, "cut")] += [(i, s) for s in cut]
    return cells


def cost(k):
    return {(k, "base"): 1, (k, "cut"): -1}


def mean_cost(keys, have):
    """Equal weight for each class in keys (cost averaged over them)."""
    keys = [k for k in keys if (k, "cut") in have]
    w = collections.Counter()
    for k in keys:
        for c, v in cost(k).items():
            w[c] += v / len(keys)
    return dict(w)


def diff(a, b):
    w = collections.Counter(a)
    for c, v in b.items():
        w[c] -= v
    return dict(w)


def contrast(C, have, a, b):
    """a minus b within each (group, kind), averaged with weights n_a n_b / (n_a + n_b), the number of
    positions behind each difference, so that rare pairs (a Rook in the centre) count little."""
    w, tot = collections.Counter(), 0.0
    for g in GROUPS:
        for k in KINDS:
            ka, kb = (g, a, k), (g, b, k)
            if (ka, "cut") in have and (kb, "cut") in have:
                na, nb = (len({i for i, _ in C[(x, "cut")]}) for x in (ka, kb))
                h = na * nb / (na + nb)
                tot += h
                for c, v in diff(cost(ka), cost(kb)).items():
                    w[c] += h * v
    return {c: v / tot for c, v in w.items()}


def report(d, files):
    info, y = games(d, files)
    many = lambda r: r["group"] >= 2
    out = {}

    print("\n== Values of the pieces (cost of taking one away, 'must' boards)")
    C = cells_for(info, y, lambda r, c: (r["group"], c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    for g in GROUPS:
        for k in KINDS:
            if ((g, k), "cut") in L:
                n = len({i for i, _ in C[((g, k), "cut")]})
                print(f"  {g} timeline{'s' if g > 1 else ''} {k}: {show(*combo(L, I, cost((g, k))))}  in {n} positions")

    print("\n== Main tests 1 and 2: on which board (2 and more timelines, R, N and B with equal weight, both groups equal)")
    C = cells_for(info, y, lambda r, c: (r["group"], c["board"], c["kind"]) if many(r) else None)
    L, I, _ = logit(C)
    have = {k[0] for k in C}
    by = {b: mean_cost([(g, b, k) for g in (2, 3) for k in KINDS], {(k, "cut") for k in have}) for b in ("must", "may", "wait")}
    for b, w in by.items():
        print(f"  {b}: {show(*combo(L, I, w))}")
    for name, (a, b) in {"must minus wait": ("must", "wait"), "must minus may": ("must", "may")}.items():
        e, se = combo(L, I, diff(by[a], by[b]))
        out[name] = (e, se)

    print("\n== Main test 3: centre minus rim ('must' boards, within each group and kind, weighted by positions)")
    C = cells_for(info, y, lambda r, c: (r["group"], ring(c["sq"]), c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    for g in GROUPS:
        for k in KINDS:
            row = [f"{z} {show(*combo(L, I, cost((g, z, k))))} ({len({i for i, _ in C[((g, z, k), 'cut')]})})"
                   for z in ("centre", "between", "rim") if ((g, z, k), "cut") in have]
            print(f"  {g} {k}: " + "; ".join(row))
    out["centre minus rim"] = combo(L, I, contrast(C, have, "centre", "rim"))

    print("\n== Main tests (Holm over the three)")
    ph = holm({k: pval(*v) for k, v in out.items()})
    for k, (e, se) in out.items():
        print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {ph[k]:.2g}")

    print("\n== Replication of run M on new games ('must' boards, 2 and more timelines, both groups equal; Holm over the two)")
    C = cells_for(info, y, lambda r, c: (r["group"], c["kind"]) if c["board"] == "must" and many(r) else None)
    L, I, _ = logit(C)
    rep = {f"Rook minus {n}": diff(mean_cost([(g, "R") for g in (2, 3)], {(k, "cut") for k, _ in C}),
                                   mean_cost([(g, k) for g in (2, 3)], {(k, "cut") for k, _ in C}))
           for n, k in (("Bishop", "B"), ("Knight", "N"))}
    ph = holm({k: pval(*combo(L, I, w)) for k, w in rep.items()})
    for k, w in rep.items():
        e, se = combo(L, I, w)
        print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {ph[k]:.2g}")

    print("\n== Exploratory: the opponent's half minus one's own half ('must' boards, within each group and kind, weighted by positions)")
    C = cells_for(info, y, lambda r, c: (r["group"], ahead(c["sq"], r["black"]), c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    e, se = combo(L, I, contrast(C, have, True, False))
    print(f"  ahead minus home: {show(e, se)}, p {pval(e, se):.2g}")

    print("\n== Exploratory: by stage (actions played: 8 to 19, 20 to 39, 40 and more; 'must' boards, kinds equal)")
    stage = lambda a: "8-19" if a < 20 else "20-39" if a < 40 else "40+"
    C = cells_for(info, y, lambda r, c: (r["group"], stage(r["action"]), c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    for g in GROUPS:
        for s in ("8-19", "20-39", "40+"):
            ks = [(g, s, k) for k in KINDS]
            if all((k, "cut") in have for k in ks):
                parts = " ".join(f"{k[2]} {combo(L, I, cost(k))[0] * ELO:+.0f}" for k in ks)
                print(f"  {g} timelines, actions {s}: mean {show(*combo(L, I, mean_cost(ks, have)))}  ({parts})")
    print("  1 timeline, actions 40+ detail:")
    for k in KINDS:
        key = (1, "40+", k)
        n = len({i for i, _ in C[(key, "cut")]})
        print(f"    {k}: {show(*combo(L, I, cost(key)))} in {n} positions")
    for k in ("B", "N"):
        e, se = combo(L, I, diff(cost((1, "40+", "R")), cost((1, "40+", k))))
        print(f"    R - {k}: {show(e, se)}, p {pval(e, se):.3g}")


def own_minor(base, line, black):
    """Kinds of Rook, Knight and Bishop of the side to move on the last board of a line."""
    last = {}
    for fen, l, t, c in re.findall(r"\[([^:\]]+):([+-]?\d+):(\d+):([wb])\]", base):
        key = (int(t), c == "b")
        if int(l) == line and key >= last.get("key", (-1, False)):
            last = {"key": key, "fen": fen}
    pieces = last.get("fen", "")
    return {k for k in KINDS if (k.lower() if black else k) in pieces}


def more(d, files):
    """Secondary and exploratory numbers of the protocol that the report doesn't print."""
    info, y = games(d, files)
    full = {}
    for x in gzip.open(d / "where_candidates.jsonl.gz", "rt"):
        r = json.loads(x)
        for c in r["cells"]:
            if c["board"] == "must":
                full[(r["id"], r["action"], c["line"])] = own_minor(r["base"], c["line"], r["black"]) == set(KINDS)
    out = {}

    print("\n== Secondary: the pieces in Bishops ('must' boards)")
    C = cells_for(info, y, lambda r, c: (r["group"], c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    for g in GROUPS:
        out[f"must {g}"] = {k: combo(L, I, cost((g, k)))[0] * ELO for k in KINDS}
        out[f"must {g} se"] = {k: combo(L, I, cost((g, k)))[1] * ELO for k in KINDS}
        out[f"mean {g}"] = [x * ELO for x in combo(L, I, mean_cost([(g, k) for k in KINDS], {(k, "cut") for k, _ in C}))]
        print(f"  {g}: R {fieller(L, I, cost((g, 'R')), cost((g, 'B')))}, N {fieller(L, I, cost((g, 'N')), cost((g, 'B')))}, "
              f"mean of R, N, B {show(*combo(L, I, mean_cost([(g, k) for k in KINDS], {(k, 'cut') for k, _ in C})))}")

    print("\n== Exploratory: the main tests 1 and 2 for each group and kind")
    C = cells_for(info, y, lambda r, c: (r["group"], c["board"], c["kind"]) if r["group"] >= 2 else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    for g in (2, 3):
        for b in ("must", "may", "wait"):
            out[f"{b} {g}"] = {k: combo(L, I, cost((g, b, k)))[0] * ELO for k in KINDS}
            out[f"{b} {g} se"] = {k: combo(L, I, cost((g, b, k)))[1] * ELO for k in KINDS}
        for k in KINDS:
            print(f"  {g} {k}: " + "; ".join(f"{b} {show(*combo(L, I, cost((g, b, k))))}" for b in ("must", "may", "wait")))
        for a, b in (("must", "wait"), ("must", "may")):
            w = diff(mean_cost([(g, a, k) for k in KINDS], have), mean_cost([(g, b, k) for k in KINDS], have))
            print(f"  {g}, {a} minus {b}: {show(*combo(L, I, w))}")

    print("\n== Exploratory: is the side in check once the piece is taken? (all cells)")
    C = cells_for(info, y, lambda r, c: c["check"])
    L, I, _ = logit(C)
    for k in (False, True):
        if (k, "cut") in L:
            print(f"  check {k}: {show(*combo(L, I, cost(k)))} in {len({i for i, _ in C[(k, 'cut')]})} positions")

    print("\n== Exploratory: 'must' boards that hold a Rook, a Knight and a Bishop of the side, as in run M, or not")
    C = cells_for(info, y, lambda r, c: (r["group"], full[(r["id"], r["action"], c["line"])], c["kind"]) if c["board"] == "must" else None)
    L, I, _ = logit(C)
    have = {(k, "cut") for k, _ in C}
    for g in GROUPS:
        for f in (True, False):
            ks = [(g, f, k) for k in KINDS]
            if all(k in {h for h, _ in have} for k in ks):
                n = len({i for k in ks for i, _ in C[(k, "cut")]})
                out[f"full {g} {f}"] = [x * ELO for x in combo(L, I, mean_cost(ks, have))]
                print(f"  {g} timelines, all three {'there' if f else 'not there'}: mean {show(*combo(L, I, mean_cost(ks, have)))} in {n} positions")
        if all(((g, f, k), "cut") in have for f in (True, False) for k in KINDS):
            w = diff(mean_cost([(g, True, k) for k in KINDS], have), mean_cost([(g, False, k) for k in KINDS], have))
            print(f"  {g} timelines, there minus not: {show(*combo(L, I, w))}, p {pval(*combo(L, I, w)):.2g}")

    (d / "W_numbers.json").write_text(json.dumps(out, indent=1))


if __name__ == "__main__":
    cmd, a = sys.argv[1], sys.argv[2:]
    if cmd == "book":
        book(a[0], Path(a[1]))
    elif cmd == "more":
        more(Path(a[0]), a[1:])
    else:
        report(Path(a[0]), a[1:])
