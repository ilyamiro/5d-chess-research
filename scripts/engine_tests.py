#!/usr/bin/env python3
"""Engine tests of Sections 20.1 and 20.4 (data/engine_tests/PROTOCOL.md). The games run on GitHub Actions.

  engine_tests.py book <pool.g ...> <evals.jsonl> <out.g.gz>   the first 2,000 openings within 50 of even
  engine_tests.py report NAME=<files> ...                       Elo of NEW against BASE, Holm over the names
  engine_tests.py timelines NAME=<files> ...                    timelines created by NEW and by BASE (replay)

NEW is Kairos with one research switch (KAIROS_TL=zero or KAIROS_MAT=average), BASE is Kairos as it is.
`score` is NEW's score and `new_first` means NEW plays White. The replay needs the engine module:
PYTHONPATH=repos/5dchess_engine/build.
"""
import collections
import gzip
import json
import math
import re
import sys
from multiprocessing import Pool
from pathlib import Path

ELO = 400 / math.log(10)
N_OPENINGS, EVEN, AHEAD = 2000, 50, 100
ERRORS = ("protocol", "illegal action", "nobestmove")
FULL = "size 8x8 odd fen [r*nbqk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBQK*BNR*:0:0:b]" \
       "[r*nbqk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBQK*BNR*:0:1:w]"


def opening(moves):
    return " ".join(moves.split(" submit")[:4])


def book(args):
    *pools, evals, out = args
    ev = collections.defaultdict(list)
    for line in open(evals):
        r = json.loads(line)
        ev[opening(r["moves"])].append(r["evals"][0])
    ops, seen = [], set()
    for p in pools:
        for line in open(p):
            pos, o = line.split(" moves ")
            o = o.strip()
            assert pos == "G 1 " + FULL
            if o not in seen and len(ev[opening(o)]) == 2 and abs(sum(ev[opening(o)]) / 2) <= EVEN:
                seen.add(o)
                ops.append(o)
    print(len(ops), "distinct openings within", EVEN, "of even; using", N_OPENINGS)
    assert len(ops) >= N_OPENINGS
    with gzip.GzipFile(out, "wb", mtime=0) as f:
        f.write("".join(f"G 1 {FULL} moves {o}\n" for o in ops[:N_OPENINGS]).encode())


def load(spec):
    name, files = spec.split("=", 1)
    rows = []
    for f in files.split(","):
        for p in sorted(Path(f).rglob("*.jsonl*")) if Path(f).is_dir() else [Path(f)]:
            with (gzip.open(p, "rt") if p.suffix == ".gz" else open(p)) as fh:
                rows += [json.loads(x) for x in fh]
    return name, rows


def clustered_mean(rows, val):
    """Mean of val(r) and its standard error, clustered by opening."""
    xs = [(opening(r["moves"]), val(r)) for r in rows]
    m = sum(x for _, x in xs) / len(xs)
    by = collections.defaultdict(float)
    for k, x in xs:
        by[k] += x - m
    g = len(by)
    se = math.sqrt(g / (g - 1) * sum(v * v for v in by.values())) / len(xs)
    return m, se, g


def norm_p(z):
    return math.erfc(abs(z) / math.sqrt(2))


def holm(ps):
    order = sorted(range(len(ps)), key=lambda i: ps[i])
    out, run = [0.0] * len(ps), 0.0
    for j, i in enumerate(order):
        run = max(run, min(1.0, (len(ps) - j) * ps[i]))
        out[i] = run
    return out


def elo(s):
    s = min(max(s, 1e-6), 1 - 1e-6)  # a score of exactly 0 or 1 only happens in tiny test samples
    return ELO * math.log(s / (1 - s))


def report(specs):
    res = []
    for spec in specs:
        name, rows = load(spec)
        bad = collections.Counter(r["reason"] for r in rows if r["reason"].startswith(ERRORS))
        rows = [r for r in rows if not r["reason"].startswith(ERRORS)]  # left out, as the protocol says
        s, se, g = clustered_mean(rows, lambda r: r["score"])
        w = sum(r["score"] == 1 for r in rows)
        d = sum(r["score"] == 0.5 for r in rows)
        res.append((name, len(rows), g, w, d, s, se, norm_p((s - 0.5) / se), bad))
    ps = holm([r[7] for r in res])
    print("NEW is Kairos with the switch, BASE is Kairos as it is; Elo of NEW against BASE, clustered by opening.")
    for (name, n, g, w, d, s, se, p, bad), ph in zip(res, ps):
        lo, hi = elo(s - 1.96 * se), elo(s + 1.96 * se)
        print(f"{name}: {n} games, {g} openings, NEW {w} wins {d} draws {n - w - d} losses, score {s:.4f} ({se:.4f}), "
              f"Elo {elo(s):+.1f} [{lo:+.1f}, {hi:+.1f}], p {p:.2g}, Holm p {ph:.2g}" + (f", left out {dict(bad)}" if bad else ""))


def kairos_pgn(r):
    """The same conversion as scripts/extract_positions.py."""
    head = '[Mode "5D"]\n[Size "8x8"]\n[Board "custom"]\n'
    fen = "\n".join(re.findall(r"\[[^\]]*\]", r["position"])) + "\n"
    acts = [re.sub(r"([a-h]\d)Q\b", r"\1=Q", a.strip()) for a in r["moves"].split("submit") if a.strip()]
    body = "".join(f"{i // 2 + 1}.{acts[i]}" + (f" / {acts[i + 1]}" if i + 1 < len(acts) else "") + "\n"
                   for i in range(0, len(acts), 2))
    return head + fen + body


def made(r):
    """For each action after the book: (NEW made it, timelines it created, the mover's own score)."""
    import engine
    g = engine.game.from_pgn(kairos_pgn(r))
    lines = []
    while True:
        lines.append(len({l for l, *_ in g.get_current_boards()}))
        if not g.has_parent():
            break
        g.visit_parent()
    lines.reverse()
    out = []
    for j in range(r["book"], len(lines) - 1):
        white = j % 2 == 0
        out.append((white == r["new_first"], lines[j + 1] - lines[j], r["evals"][j - r["book"]]))
    return opening(r["moves"]), out


def timelines(specs):
    print(f"Timelines created per game (replayed); 'ahead' means the mover's own score was at least {AHEAD} with the action.")
    for spec in specs:
        name, rows = load(spec)
        rows = [r for r in rows if not r["reason"].startswith(ERRORS)]
        with Pool(12) as pool:
            done = pool.map(made, rows, chunksize=20)
        per = [(k, sum(c for nw, c, _ in a if nw), sum(c for nw, c, _ in a if not nw)) for k, a in done]
        fake = [{"moves": k, "x": n - b} for k, n, b in per]
        m, se, _ = clustered_mean(fake, lambda r: r["x"])
        tn = sum(n for _, n, _ in per) / len(per)
        tb = sum(b for _, _, b in per) / len(per)
        print(f"{name}: {len(per)} games, NEW {tn:.3f} BASE {tb:.3f} per game, NEW minus BASE {m:+.3f} ({se:.3f}), p {norm_p(m / se):.2g}")
        for who, nw in (("NEW", True), ("BASE", False)):
            acts = [(c, e) for _, a in done for x, c, e in a if x == nw and e is not None and abs(e) < 10000]
            for lab, f in (("ahead", lambda e: e >= AHEAD), ("level", lambda e: -AHEAD < e < AHEAD), ("behind", lambda e: e <= -AHEAD)):
                sub = [c > 0 for c, e in acts if f(e)]
                if sub:
                    print(f"  {who} {lab}: {len(sub)} actions, {sum(sub)} created a timeline ({100 * sum(sub) / len(sub):.2f}%)")


if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    {"book": book, "report": report, "timelines": timelines}[cmd](args)
