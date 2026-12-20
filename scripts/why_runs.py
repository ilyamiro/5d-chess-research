#!/usr/bin/env python3
"""Run Y: why runs M and W disagree about a piece with two timelines (data/why/PROTOCOL.md).

  why_runs.py book <old candidates> <holdout candidates> <out dir>    the four books Y1 to Y4
  why_runs.py report <book dir> <games dir> [--with-errors]           the tests of the protocol
                                                                     (games dir holds Y1.jsonl.gz to Y4.jsonl.gz)
  why_runs.py explore <book dir> <games dir>                          exploratory: Y1 and runs M and W with both rules
  why_runs.py replay <book dir> <Z dir> [name=file ...]               run Z (PROTOCOL_Z.md): exact replays of M, W and Y1

Y1 plays M's and W's own two-timeline positions again, side by side, each line four times.
Y2, Y3 and Y4 are new positions from both pools (M's old pool and the holdout games), drawn by one rule
(odds_why build): a board the side to move must play on with at least one of its Rooks, Knights or
Bishops, from which one of each kind that is there is taken, from the last board only.
Y2 has two timelines, Y3 one and Y4 three or more.
"""
import collections
import gzip
import json
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SEED = 20261219


def gz(path, lines):
    with gzip.open(path, "wt") as f:
        f.write("\n".join(lines) + "\n")


def texts(path):
    return [x.strip() for x in gzip.open(path, "rt")]


def y1():
    """M's and W's two-timeline positions: base and every 'now' cell of a Rook, Knight or Bishop
    taken from a board that must be moved on."""
    info, lines = [], []
    mid = [json.loads(x) for x in gzip.open(ROOT / "data/odds_more/mid_positions.jsonl.gz", "rt")]
    t, k = texts(ROOT / "data/odds_more/mid.g.gz"), 0
    for i, r in enumerate(mid):
        own = dict(zip(r["cells"], t[k:k + len(r["cells"])]))
        k += len(r["cells"])
        if r["group"] != 2:
            continue
        names, ls = ["base"], [own["base"]]
        for p in "RNB":
            # Where the piece never stood on earlier boards, M played only its 'past' line: the same position.
            x = own.get(f"{p} now") or own.get(f"{p} past")
            if x:
                names.append(p)
                ls.append(x)
        info.append({"run": "M", "index": i, "id": r["id"], "group": 2, "names": names})
        lines += ls
    assert k == len(t)
    where = [json.loads(x) for x in gzip.open(ROOT / "data/piece_values/where_positions.jsonl.gz", "rt")]
    t, k = texts(ROOT / "data/piece_values/where.g.gz"), 0
    for i, r in enumerate(where):
        own = t[k:k + len(r["names"])]
        k += len(r["names"])
        if r["group"] != 2:
            continue
        names, ls = ["base"], [own[0]]
        for j, c in enumerate(r["cells"], 1):
            if c["board"] == "must":
                names.append(c["kind"])
                ls.append(own[j])
        if len(names) > 1:
            info.append({"run": "W", "index": i, "id": r["id"], "group": 2, "names": names})
            lines += ls
    assert k == len(t)
    return info, lines


def new(cands, group, cap=None):
    """Positions of one group from the candidates of both pools, at most cap per pool."""
    info, lines = [], []
    for pool, rows in cands.items():
        rows = [r for r in rows if r["group"] == group]
        random.Random(SEED + group).shuffle(rows)
        for r in rows[:cap]:
            info.append({"run": pool, "id": r["id"], "group": group, "names": ["base"] + [c["kind"] for c in r["cells"]],
                         **{k: v for k, v in r.items() if k not in ("base", "cells", "id", "group")},
                         "cells": [{k: v for k, v in c.items() if k != "fen"} for c in r["cells"]]})
            lines += [r["base"]] + [c["fen"] for c in r["cells"]]
    return info, lines


def book(old, holdout, out):
    out.mkdir(parents=True, exist_ok=True)
    cands = {p: [json.loads(x) for x in open(f)] for p, f in (("old", old), ("holdout", holdout))}
    plan = {"why1": (y1(), 2), "why2": (new(cands, 2), 1), "why3": (new(cands, 1, 4000), 1), "why4": (new(cands, 3), 1)}
    for name, ((info, lines), copies) in plan.items():
        lines = [x if x.startswith("G 1 ") else f"G 1 {x} moves" for x in lines]
        # The same position sometimes comes from two games (Kairos repeats some games). A line that
        # appears twice would be counted for both places, so only the first such position is kept.
        seen, keep, uniq, k, dropped = set(), [], [], 0, 0
        for r in info:
            ls = lines[k:k + len(r["names"])]
            k += len(r["names"])
            if seen.isdisjoint(ls) and len(set(ls)) == len(ls):
                seen.update(ls)
                keep.append(r)
                uniq += ls
            else:
                dropped += 1
        assert k == len(lines)
        info = keep
        print(name, "positions left out as repeats:", dropped)
        gz(out / f"{name}_lines.g.gz", uniq)  # one line per cell, in the order of the positions file
        gz(out / f"{name}.g.gz", uniq * copies)  # the book that is played (Y1: every line twice)
        gz(out / f"{name}_positions.jsonl.gz", [json.dumps(r) for r in info])
        by = collections.Counter(r["run"] for r in info)
        print(name, len(info), "positions", dict(by), len(uniq), "lines,", len(uniq) * copies * 2, "games")


def load_games(f, with_errors):
    """(position text, score of the side to move) for every game, and the endings."""
    why, out = collections.Counter(), []
    with (gzip.open if str(f).endswith(".gz") else open)(f, "rt") as h:
        for x in h:
            r = json.loads(x)
            e = r["reason"].split(":")[0].split(" (")[0]
            why[e] += 1
            # A protocol error already scores the game as a loss for the side that timed out.
            if with_errors or e not in ("protocol", "illegal action", "nobestmove with legal actions"):
                out.append((r["position"], r["score"] if r["new_first"] else 1 - r["score"]))
    return out, why


def scores(bookdir, name, f, with_errors):
    """Positions of a book and {(position, cell): [scores]}."""
    info = [json.loads(x) for x in gzip.open(bookdir / f"{name}_positions.jsonl.gz", "rt")]
    text = (x.strip()[4:].removesuffix(" moves") for x in gzip.open(bookdir / f"{name}_lines.g.gz", "rt"))
    keys = {}
    for i, r in enumerate(info):
        for j in range(len(r["names"])):
            t = next(text)
            assert t not in keys
            keys[t] = (i, j)
    games, why = load_games(f, with_errors)
    y = collections.defaultdict(list)
    for t, s in games:
        y[keys[t]].append(s)
    n = sum(why.values())
    print(f"{name}: {n} games, endings {dict(why)}, protocol errors {why['protocol'] / max(n, 1):.2%}")
    return info, y


def cluster(r):
    """M's and W's positions are clustered by their index in their own run, so that Y1 and the run share it."""
    return (r["run"], r["index"]) if "index" in r else (r["run"], r["id"])


def add(cells, key, r, base, cut):
    """One piece taken in one position: its cells (key, "base") and (key, "cut") over the same position."""
    if base and cut:
        c = cluster(r)
        cells[key, "base"] += [(c, s) for s in base]
        cells[key, "cut"] += [(c, s) for s in cut]


def book_cells(cells, tag, info, y, select):
    """select(position) gives a class or None; the key is (tag, class, kind)."""
    for i, r in enumerate(info):
        k = select(r)
        if k is not None:
            for j, kind in enumerate(r["names"][1:], 1):
                add(cells, (tag, k, kind), r, y.get((i, 0)), y.get((i, j)))


def run_m(cells, y1info, files=None, tag="run"):
    """Run M's own games (or an exact replay's) for Y1's M positions, the same cells Y1 played."""
    sys.path.insert(0, str(ROOT / "scripts"))
    from odds_more import midgames
    info, y = midgames(ROOT / "data/odds_more", files or [ROOT / "data/odds_more/M.jsonl.gz"])
    for r in y1info:
        if r["run"] == "M":
            i = r["index"]
            for kind in r["names"][1:]:
                cut = y.get((i, f"{kind} now")) or y.get((i, f"{kind} past"))
                add(cells, (tag, "M", kind), r, y.get((i, "base")), cut)


def run_w(cells, y1info, files=None, tag="run"):
    sys.path.insert(0, str(ROOT / "scripts"))
    from piece_values import games
    info, y = games(ROOT / "data/piece_values", files or [ROOT / "data/piece_values/W.jsonl.gz"])
    for r in y1info:
        if r["run"] == "W":
            i = r["index"]
            must = [j for j, c in enumerate(info[i]["cells"], 1) if c["board"] == "must"]
            assert [info[i]["cells"][j - 1]["kind"] for j in must] == r["names"][1:]
            for j, kind in zip(must, r["names"][1:]):
                add(cells, (tag, "W", kind), r, y.get((i, 0)), y.get((i, j)))


def report(bookdir, gamedir, with_errors=False):
    sys.path.insert(0, str(ROOT / "scripts"))
    from odds_more import ELO, logit, combo, show, pval, holm, fieller
    cells, have = collections.defaultdict(list), {}
    for n in (1, 2, 3, 4):
        f = gamedir / f"Y{n}.jsonl.gz"
        if f.exists():
            have[n] = scores(bookdir, f"why{n}", f, with_errors)
    if 1 in have:
        info, y = have[1]
        book_cells(cells, "Y1", info, y, lambda r: r["run"])
        run_m(cells, info)
        run_w(cells, info)
    other = lambda r: "must" if "must" in r["d"]["others"] else "not"
    full = lambda r: {"R", "N", "B"} <= set(r["names"])
    for n in (2, 3, 4):
        if n in have:
            info, y = have[n]
            book_cells(cells, f"Y{n}", info, y, lambda r: r["run"])
            book_cells(cells, f"Y{n}", info, y, lambda r: "all")
        if n == 2 and n in have:
            book_cells(cells, "Y2", info, y, other)
            book_cells(cells, "Y2", info, y, lambda r: None if other(r) == "must" else ("full" if full(r) else "part"))
            # Exploratory: M's rule (the board has all three kinds) and W's (the other timeline isn't one that must be moved on).
            book_cells(cells, "Y2", info, y, lambda r: r["run"] + " M rule" if full(r) else None)
            book_cells(cells, "Y2", info, y, lambda r: r["run"] + " W rule" if other(r) != "must" else None)
    L, I, S = logit(cells)

    def mean(tag, k):
        kinds = [x for x in "RNB" if ((tag, k, x), "cut") in L]
        w = collections.Counter()
        for x in kinds:
            w[(tag, k, x), "base"] += 1 / len(kinds)
            w[(tag, k, x), "cut"] -= 1 / len(kinds)
        return w

    def minus(a, b):
        w = collections.Counter(a)
        w.subtract(b)
        return w

    def npos(tag, k):
        return len({c for x in "RNB" for c, _ in cells.get(((tag, k, x), "cut"), [])})

    def line(label, w):
        e, se = combo(L, I, w)
        print(f"  {label}: {show(e, se)}, p {pval(e, se):.2g}")
        return e, se

    print("\nMean cost of a Rook, a Knight and a Bishop (equal weight), Elo, positions")
    for tag, k in [("Y1", "M"), ("Y1", "W"), ("run", "M"), ("run", "W"), ("Y2", "old"), ("Y2", "holdout"), ("Y2", "all"),
                   ("Y2", "must"), ("Y2", "not"), ("Y2", "full"), ("Y2", "part"), ("Y3", "old"), ("Y3", "holdout"), ("Y3", "all"),
                   ("Y4", "old"), ("Y4", "holdout"), ("Y4", "all")]:
        if ((tag, k, "R"), "cut") in L:
            e, se = combo(L, I, mean(tag, k))
            per = "  ".join(f"{x} {(L[(tag, k, x), 'base'] - L[(tag, k, x), 'cut']) * ELO:.1f}"
                            for x in "RNB" if ((tag, k, x), "cut") in L)
            print(f"  {tag} {k:8s} {show(e, se)}  ({npos(tag, k)} positions; {per})")
    main = {}
    if 1 in have:
        main["1. Y1, W's positions minus M's"] = combo(L, I, minus(mean("Y1", "W"), mean("Y1", "M")))
        main["2. M's positions, Y1 minus run M"] = combo(L, I, minus(mean("Y1", "M"), mean("run", "M")))
    if 2 in have:
        main["3. Y2, holdout minus old"] = combo(L, I, minus(mean("Y2", "holdout"), mean("Y2", "old")))
    print("\nMain tests (Holm over the three)")
    h = holm({k: pval(*v) for k, v in main.items()})
    for k, (e, se) in main.items():
        print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {h[k]:.2g}")
    if 2 in have:
        sec = {"4. Y2, other timeline must minus not": combo(L, I, minus(mean("Y2", "must"), mean("Y2", "not"))),
               "5. Y2, other not must, full board minus not": combo(L, I, minus(mean("Y2", "full"), mean("Y2", "part")))}
        print("\nSecondary tests (Holm over the two)")
        h = holm({k: pval(*v) for k, v in sec.items()})
        for k, (e, se) in sec.items():
            print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {h[k]:.2g}")
    print("\nAlso secondary")
    if 1 in have:
        line("W's positions, Y1 minus run W", minus(mean("Y1", "W"), mean("run", "W")))
        line("run W minus run M on the same positions as Y1", minus(mean("run", "W"), mean("run", "M")))
    for n in (3, 4):
        if n in have:
            line(f"Y{n}, holdout minus old", minus(mean(f"Y{n}", "holdout"), mean(f"Y{n}", "old")))
    if 2 in have and 3 in have:
        for k in ("old", "holdout", "all"):
            print(f"  Y2 as a share of Y3, {k}: {fieller(L, I, mean('Y2', k), mean('Y3', k))}")
            if 4 in have:
                print(f"  Y4 as a share of Y3, {k}: {fieller(L, I, mean('Y4', k), mean('Y3', k))}")
    print("\nRook and Knight in Bishops, both pools")
    for n in (2, 3, 4):
        if n in have:
            k = (f"Y{n}", "all")
            one = lambda x: {(k + (x,), "base"): 1, (k + (x,), "cut"): -1}
            print(f"  Y{n}: Rook {fieller(L, I, one('R'), one('B'))}, Knight {fieller(L, I, one('N'), one('B'))}")
    if all(n in have for n in (2, 3, 4)):
        out = {f"Y{n}": [x * ELO for x in combo(L, I, mean(f"Y{n}", "all"))] for n in (2, 3, 4)}
        (gamedir / "Y_numbers.json").write_text(json.dumps(out, indent=1) + "\n")
    if 2 in have:
        print("\nExploratory: the rules of runs M and W inside each pool of Y2")
        for p in ("old", "holdout"):
            for r in ("M rule", "W rule"):
                e, se = combo(L, I, mean("Y2", f"{p} {r}"))
                print(f"  {p} {r}: {show(e, se)} ({npos('Y2', p + ' ' + r)} positions)")
            line(f"{p}, W rule minus M rule", minus(mean("Y2", f"{p} W rule"), mean("Y2", f"{p} M rule")))


def explore(bookdir, gamedir):
    """Exploratory, on the same night: M's and W's positions in Y1 once both rules are applied to both
    (the board has a Rook, a Knight and a Bishop; the other timeline isn't one that must be moved on),
    within each kind of other timeline. The same for runs M and W."""
    sys.path.insert(0, str(ROOT / "scripts"))
    from odds_more import ELO, logit, combo, show, pval
    desc = {}
    for run in "MW":
        for x in gzip.open(bookdir / f"{run}_desc.jsonl.gz", "rt"):
            r = json.loads(x)
            desc[r["key"]] = r["d"]
    info, y = scores(bookdir, "why1", gamedir / "Y1.jsonl.gz", False)
    for r in info:
        d = desc[f"{r['run']}{r['index']}"]
        assert d["active"] == 2
        r["other"] = d["others"][0]
        r["full"] = all(n > 0 for n in d["own"][1:4])  # own Knights, Bishops and Rooks on the board ([P, N, B, R, Q])
    cells = collections.defaultdict(list)
    sel = lambda r: f"{r['run']} {r['other']}" if r["full"] and r["other"] != "must" else None
    book_cells(cells, "Y1", info, y, sel)
    book_cells(cells, "Y1", info, y, lambda r: r["run"] + (" full" if r["full"] else " part") + (" must" if r["other"] == "must" else ""))
    run_m(cells, [r for r in info if sel(r)])
    run_w(cells, [r for r in info if sel(r)])
    # run_m and run_w key their cells ("run", M or W, kind); split them by the other timeline too.
    for (key, part), v in list(cells.items()):
        if key[0] == "run":
            other = {cluster(r): r["other"] for r in info}
            for c, s in v:
                cells[("run", f"{key[1]} {other[c]}", key[2]), part].append((c, s))
    L, I, S = logit(cells)

    def mean(tag, k):
        w = collections.Counter()
        for x in "RNB":
            w[(tag, k, x), "base"] += 1 / 3
            w[(tag, k, x), "cut"] -= 1 / 3
        return w

    def npos(tag, k):
        return len({c for x in "RNB" for c, _ in cells.get(((tag, k, x), "cut"), [])})

    print("\nY1 by run, board and other timeline (mean cost, positions)")
    for k in sorted({k[1] for k, _ in cells if k[0] == "Y1"}):
        print(f"  {k:16s} {show(*combo(L, I, mean('Y1', k)))} ({npos('Y1', k)})")
    for tag in ("Y1", "run"):
        w, tot = collections.Counter(), 0
        print(f"\n{tag}: W minus M, full boards, other timeline not one that must be moved on")
        for o in ("may", "wait"):
            a, b = mean(tag, f"W {o}"), mean(tag, f"M {o}")
            na, nb = npos(tag, f"W {o}"), npos(tag, f"M {o}")
            d = collections.Counter(a)
            d.subtract(b)
            e, se = combo(L, I, d)
            print(f"  other {o}: {show(e, se)} (W {na}, M {nb})")
            h = na * nb / (na + nb)
            tot += h
            for c, v in d.items():
                w[c] += h * v
        e, se = combo(L, I, {c: v / tot for c, v in w.items()})
        print(f"  both: {show(e, se)}, p {pval(e, se):.2g}")


def chi2_sf(x, df):
    """Upper tail of the chi-squared distribution (closed forms for whole degrees of freedom)."""
    import math
    if df % 2 == 0:
        return math.exp(-x / 2) * sum((x / 2) ** k / math.factorial(k) for k in range(df // 2))
    t, term = math.erfc(math.sqrt(x / 2)), math.sqrt(2 * x / math.pi) * math.exp(-x / 2)
    for k in range(1, (df + 1) // 2):
        t += term
        term *= x / (2 * k + 1)
    return t


def replay(bookdir, zdir, override=()):
    """Run Z: ZM1-3 and ZW1-3 replay runs M and W exactly, ZY1-2 replay Y1. All on Y1's positions.
    override: name=file pairs that stand in for a run's games (to test the script)."""
    sys.path.insert(0, str(ROOT / "scripts"))
    from odds_more import ELO, logit, combo, show, pval, holm
    files = {n: zdir / f"{n}.jsonl.gz" for n in ("ZM1", "ZM2", "ZM3", "ZW1", "ZW2", "ZW3", "ZY1", "ZY2")}
    files.update({k: Path(v) for k, v in (x.split("=", 1) for x in override)})
    y1info, _ = scores(bookdir, "why1", bookdir / "Y1.jsonl.gz", False)
    cells = collections.defaultdict(list)
    run_m(cells, y1info)
    run_w(cells, y1info)
    book_cells(cells, "Y1", *scores(bookdir, "why1", bookdir / "Y1.jsonl.gz", False), lambda r: r["run"])
    pools = {"exact": [], "Y1 setup": [], "exact, waves 1 and 2": []}
    for n, f in files.items():
        if n.startswith("ZY"):
            info, y = scores(bookdir, "why1", f, False)
            book_cells(cells, n, info, y, lambda r: r["run"])
            pools["Y1 setup"].append(n)
        else:
            (run_m if n.startswith("ZM") else run_w)(cells, y1info, [f], n)
            pools["exact"].append(n)
            if n[-1] in "12":
                pools["exact, waves 1 and 2"].append(n)
    # Pooled cells: the games of several runs on the same positions, one cell per kind.
    for pool, names in pools.items():
        for (key, part), v in list(cells.items()):
            if key[0] in names:
                cells[(pool, key[1], key[2]), part] += v
    L, I, S = logit(cells)

    def mean(tag, side):
        w = collections.Counter()
        for x in "RNB":
            w[(tag, side, x), "base"] += 1 / 3
            w[(tag, side, x), "cut"] -= 1 / 3
        return w

    def minus(a, b):
        w = collections.Counter(a)
        w.subtract(b)
        return w

    def gap(tag):
        return minus(mean(tag, "W"), mean(tag, "M"))

    print("\nMean cost on Y1's two-timeline positions, Elo")
    for tag in ["run", "Y1"] + list(files) + list(pools):
        sides = [x for x in "MW" if ((tag, x, "R"), "cut") in L]
        if sides:
            print(f"  {tag:22s} " + "  ".join(f"{x}: {show(*combo(L, I, mean(tag, x)))}" for x in sides)
                  + (f"  gap W-M: {show(*combo(L, I, gap(tag)))}" if len(sides) == 2 else ""))
    e, se = combo(L, I, minus(gap("exact"), gap("Y1 setup")))
    print(f"\nMain test: gap, exact minus Y1 setup: {show(e, se)}, p {pval(e, se):.2g}")
    sec = {"1. W's positions, exact minus Y1 setup": combo(L, I, minus(mean("exact", "W"), mean("Y1 setup", "W"))),
           "2. M's positions, exact minus Y1 setup": combo(L, I, minus(mean("exact", "M"), mean("Y1 setup", "M")))}
    # 3. Repeats of one setup: d = estimates minus the first, covariance from the shared clusters.
    chi, df, parts = 0.0, 0, []
    for side, names in (("M", [n for n in pools["exact"] if n.startswith("ZM")]), ("W", [n for n in pools["exact"] if n.startswith("ZW")]),
                        ("M", pools["Y1 setup"]), ("W", pools["Y1 setup"])):
        if len(names) < 2:
            continue
        d = [minus(mean(n, side), mean(names[0], side)) for n in names[1:]]
        v = [combo(L, I, x) for x in d]
        if len(d) == 1:
            c = (v[0][0] / v[0][1]) ** 2
        else:
            (a, sa), (b, sb) = v
            both = collections.Counter(d[0])
            both.update(d[1])
            cov = (combo(L, I, both)[1] ** 2 - sa ** 2 - sb ** 2) / 2
            det = sa ** 2 * sb ** 2 - cov ** 2
            c = (a * a * sb ** 2 - 2 * a * b * cov + b * b * sa ** 2) / det
        chi += c
        df += len(d)
        parts.append(f"{side} {'/'.join(names)}: chi2 {c:.2f} on {len(d)}")
    p3 = chi2_sf(chi, df)
    h = holm({**{k: pval(*v) for k, v in sec.items()}, "3": p3})
    print("Secondary tests (Holm over the three)")
    for k, (e, se) in sec.items():
        print(f"  {k}: {show(e, se)}, p {pval(e, se):.2g}, Holm {h[k]:.2g}")
    print(f"  3. Repeats of one setup agree: chi2 {chi:.2f} on {df}, p {p3:.2g}, Holm {h['3']:.2g}  ({'; '.join(parts)})")
    print("\nReported without a test")
    for lab, w in [("M's positions, exact minus run M", minus(mean("exact", "M"), mean("run", "M"))),
                   ("W's positions, exact minus run W", minus(mean("exact", "W"), mean("run", "W"))),
                   ("gap, exact minus the original runs", minus(gap("exact"), gap("run"))),
                   ("M's positions, Y1 setup minus Y1", minus(mean("Y1 setup", "M"), mean("Y1", "M"))),
                   ("W's positions, Y1 setup minus Y1", minus(mean("Y1 setup", "W"), mean("Y1", "W"))),
                   ("gap, exact waves 1 and 2 minus Y1 setup", minus(gap("exact, waves 1 and 2"), gap("Y1 setup")))]:
        e, se = combo(L, I, w)
        print(f"  {lab}: {show(e, se)}, p {pval(e, se):.2g}")


if __name__ == "__main__":
    cmd, a = sys.argv[1], sys.argv[2:]
    if cmd == "book":
        book(a[0], a[1], Path(a[2]))
    elif cmd == "report":
        report(Path(a[0]), Path(a[1]), "--with-errors" in a)
    elif cmd == "replay":
        replay(Path(a[0]), Path(a[1]), a[2:])
    elif cmd == "explore":
        explore(Path(a[0]), Path(a[1]))
