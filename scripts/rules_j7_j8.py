"""Checks rules J7 and J8 on Kairos's move lists (ktools rules dump).

J7: a piece that moves straight back in time on its own timeline is blocked by an own piece on that
square of the earlier board (its own earlier copy when it stood still), and can go when it's free.
J8: a sliding piece can't pass a board that doesn't exist; a Knight jumps over it.
The positions (data/rules_check/random_positions.g.gz) are random games that prefer time travel,
made with ktools of the fork's `odds` branch (commit 59e2b69):
  ktools randplay 40 150 11 branchy < start.g > random_positions.g     (start.g: the Turn Zero start)
  ktools rules 0 nomate < random_positions.g > dump.rules              (every listed move, per position)
  python3 scripts/rules_j7_j8.py dump.rules > data/rules_check/j7_j8.txt
"""
import collections
import itertools
import re
import sys


def parse_fen(fen):
    sq = {}
    for r, row in enumerate(fen.split("/")):
        x = 0
        for tok in re.findall(r"[A-Za-z]\*?|\d+", row):
            if tok[0].isdigit():
                x += int(tok)
            else:
                sq[x, 7 - r] = tok[0]
                x += 1
    return sq


def positions(path):
    cur = None
    for line in open(path):
        k = line[:2]
        if line.startswith("G "):
            if cur:
                yield cur
            cur = {"boards": {}, "moves": set()}
        elif k == "I ":
            cur["player"] = int(line.split()[2])
        elif k == "B ":
            _, l, t, c, fen = line.split()
            cur["boards"][int(l), int(t), int(c)] = parse_fen(fen)
        elif k == "m ":
            a, b = line[2:].strip().split(">")
            cur["moves"].add((tuple(map(int, a.split(","))), tuple(map(int, b.split(",")))))
    if cur:
        yield cur


DIRS = [d for d in itertools.product((-1, 0, 1), repeat=4) if any(d)]
SLIDE = {"r": lambda d: sum(map(abs, d)) == 1, "b": lambda d: sum(map(abs, d)) == 2,
         "q": lambda d: True, "u": lambda d: sum(map(abs, d)) == 3, "d": lambda d: sum(map(abs, d)) == 4,
         "s": lambda d: sum(map(abs, d)) <= 2}
KNIGHT = {v for p in itertools.permutations(range(4), 2) for a in (-2, 2) for b in (-1, 1)
          for v in [tuple(a if i == p[0] else b if i == p[1] else 0 for i in range(4))]}

c = collections.Counter()
examples = collections.defaultdict(list)
for pos in positions(sys.argv[1]):
    P, B, M = pos["player"], pos["boards"], pos["moves"]
    own = (lambda ch: ch.isupper()) if P == 0 else (lambda ch: ch.islower())
    ends = {}
    for (l, t, col) in B:
        if (l not in ends) or (t, col) > ends[l]:
            ends[l] = (t, col)
    froms = {a for a, _ in M}
    for (l, (t, col)) in ends.items():
        if col != P:
            continue
        for (x, y), ch in B[l, t, col].items():
            if not own(ch) or (l, t, x, y) not in froms and ch.lower() not in "rqk":
                continue
            p, s = ch.lower(), (l, t, x, y)
            dest = {b for a, b in M if a == s}
            # J7: straight back in time on the own timeline
            if p in "rqk" and (l, t - 1, P) in B:
                before = B[l, t - 1, P].get((x, y))
                back = {b for b in dest if b[0] == l and b[2:] == (x, y) and b[1] < t}
                if before and own(before):
                    c[f"J7 {p}: own piece on the square one turn earlier"] += 1
                    if back:
                        c[f"J7 {p}: VIOLATION, moved back through it"] += 1
                        examples["J7"].append((s, sorted(back)))
                    if before.lower() == p:
                        c[f"J7 {p}: ... and it is the same kind of piece (its copy)"] += 1
                elif before is None:
                    c[f"J7 {p}: square one turn earlier is empty"] += 1
                    if (l, t - 1, x, y) in back:
                        c[f"J7 {p}: ... and the move back is listed"] += 1
                    else:
                        examples["J7 empty but no move"].append(s)
            # J8: sliding pieces never pass a missing board
            if p in SLIDE:
                for d in DIRS:
                    if not SLIDE[p](d):
                        continue
                    dx, dy, dt, dl = d
                    k, missing_at, blocked = 1, None, False
                    while k <= 16:
                        q = (x + k * dx, y + k * dy, t + k * dt, l + k * dl)
                        if not (0 <= q[0] < 8 and 0 <= q[1] < 8):
                            break
                        b = B.get((q[3], q[2], P))
                        if b is None:
                            if missing_at is None and not blocked:
                                missing_at = k
                            k += 1
                            if k > 16 or (dl == 0 and dt == 0):
                                break
                            continue
                        if missing_at is not None:
                            occ = b.get((q[0], q[1]))
                            if not (occ and own(occ)):
                                c[f"J8 {p}: a board beyond a missing one could be reached"] += 1
                                if (q[3], q[2], q[0], q[1]) in dest:
                                    c[f"J8 {p}: VIOLATION, the move is listed"] += 1
                                    examples["J8"].append((s, q))
                            break
                        if b.get((q[0], q[1])):
                            blocked = True
                            break
                        k += 1
            if p == "n":
                for v in KNIGHT:
                    dx, dy, dt, dl = v
                    q = (x + dx, y + dy, t + dt, l + dl)
                    if not (0 <= q[0] < 8 and 0 <= q[1] < 8):
                        continue
                    b = B.get((q[3], q[2], P))
                    # the boards the jump passes: halfway along the axis of length 2
                    if abs(dl) == 2:
                        mid = {(l + dl // 2, t2, P) for t2 in {t, t + dt}}
                    elif abs(dt) == 2:
                        mid = {(l2, t + dt // 2, P) for l2 in {l, l + dl}}
                    else:
                        continue
                    if b is None or any(m in B for m in mid):
                        continue
                    occ = b.get((q[0], q[1]))
                    if occ and own(occ):
                        continue
                    c["J8 n: jump over a missing board to an existing one"] += 1
                    if (q[3], q[2], q[0], q[1]) in dest:
                        c["J8 n: ... and the move is listed"] += 1
                    else:
                        examples["J8 knight missing"].append((s, q))
    c["positions"] += 1

for k in sorted(c):
    print(f"{c[k]:8d}  {k}")
for k, v in examples.items():
    print(k, len(v), v[:3])
