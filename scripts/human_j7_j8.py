#!/usr/bin/env python3
"""J7 and J8 in human games: walk the path of every sliding move to another board.

human_j7_j8.py <pgn dir> [files...]

Replays the human 5dpgn records (Turn Zero, or a custom start given as 5DFEN
header lines) with scripts/replay5d.py. For every Rook, Bishop, Queen or
Princess move that leaves its board, it steps along the path one square at a
time and records whether a board on the way is missing (J8: sliders may not
cross it) or a square on the way is occupied (ordinary blocking, and J7 when
the occupant is the piece's own earlier copy). Games played in the official
client would contain such moves if the client allowed them.
"""
import os
import re
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from replay5d import Game  # noqa: E402

T0 = ("[r*nbqk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBQK*BNR*:0:0:b]"
      "[r*nbqk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBQK*BNR*:0:1:w]")
HUMAN = re.compile(r"\(([-+]?\d+)T(\d+)\)([A-Z]?)([a-h][1-8])(?:>>?x?\(([-+]?\d+)T(\d+)\))?x?([a-h][1-8])(?:=?([QRBNS]))?")
SLIDERS = {"R": 1, "B": 2, "Q": 0, "S": 0}  # axes the piece must use (0 = any)


def start_position(text):
    head = dict(re.findall(r'\[(\w+) "([^"]*)"\]', text))
    board = head.get("Board") or head.get("Variant") or ""
    fens = re.findall(r"^\[([^\]\"]+:-?\d+:-?\d+:[wb])\]$", text, re.M)
    if fens:
        return "".join("[%s]" % f for f in fens)
    if board == "Standard - Turn Zero":
        return T0
    return None


def halves(text):
    body = " ".join(l for l in text.splitlines() if not l.startswith("["))
    body = re.sub(r"\{[^}]*\}", " ", body)
    body = re.sub(r"\(>L-?\d+\)|\((?:[+-]\d\d:\d\d)\)", " ", body)
    body = re.sub(r"(1-0|0-1|1/2-1/2)\s*$", " ", body.strip())
    out = []
    for part in re.split(r"(?:^|\s)\d+\.", " " + body):
        if not part.strip():
            continue
        for h in part.split("/"):
            out.append(h.strip())
    return out


def walk(g, side, sl, st, sx, sy, dl, dt, dx, dy, piece):
    """Squares strictly between source and destination along the move's line.
    Returns None if the move isn't a straight line for this piece."""
    c = 0 if side == "w" else 1
    d = [dl - sl, dt - st, dx - sx, dy - sy]
    k = max(abs(v) for v in d)
    if k == 0 or any(v not in (0, k, -k) for v in d):
        return None
    axes = sum(1 for v in d if v)
    need = SLIDERS[piece]
    if need and axes != need:
        return None
    if piece == "S" and axes > 2:
        return None
    step = [v // k for v in d]
    path = []
    for i in range(1, k):
        l, t, x, y = sl + step[0] * i, st + step[1] * i, sx + step[2] * i, sy + step[3] * i
        b = g.boards.get((l, t, c))
        if b is None:
            path.append(("missing", (l, t, x, y), None))
        else:
            path.append(("square", (l, t, x, y), b[y][x]))
    return path


def opportunities(g, side, tally, played):
    """Before a half-action: for each own Rook, Queen or Princess on a board the
    side may move on, can it go straight back in time? 'j7 open': the square one
    turn earlier is free or an enemy (legal under J7). 'dissent only': J7 blocks
    it because its own copy stands there, but skipping its own copies would
    reach a free or enemy square (legal only if the past copy didn't block)."""
    c = 0 if side == "w" else 1
    for l, (t, cc) in g.end.items():
        if cc != c:
            continue
        b = g.boards[(l, t, c)]
        for y in range(8):
            for x in range(8):
                p = b[y][x]
                if not p or p.upper() not in "RQS" or p.isupper() != (side == "w"):
                    continue
                prev = g.boards.get((l, t - 1, c))
                if prev is None:
                    continue
                q = prev[y][x]
                sq = "(%dT%d)" % (l, t)
                sqn = "abcdefgh"[x] + str(y + 1)
                moved = re.search(re.escape(sq) + "[A-Z]?" + sqn + r">>x?\(%d" % l + r"T\d+\)" + sqn, played)
                if q is None or q.isupper() != (side == "w"):
                    tally["chance j7 open"] += 1
                    tally["chance j7 open, taken"] += bool(moved)
                    continue
                if q != p:
                    continue
                tt = t - 1
                while (l, tt, c) in g.boards and g.boards[(l, tt, c)][y][x] == p:
                    tt -= 1
                if (l, tt, c) in g.boards:
                    r = g.boards[(l, tt, c)][y][x]
                    if r is None or r.isupper() != (side == "w"):
                        tally["chance dissent only"] += 1
                        tally["chance dissent only, taken"] += bool(moved)


def main():
    pgn_dir, files = sys.argv[1], sys.argv[2:] or sorted(os.listdir(sys.argv[1]))
    tally = Counter()
    examples = {}
    for f in files:
        text = open(os.path.join(pgn_dir, f), encoding="utf-8", errors="replace").read().replace("\r", "")
        pos = start_position(text)
        if pos is None or re.search(r"\([+-]0T", text):
            tally["games skipped (other variant)"] += 1
            continue
        hs = halves(text)
        if any(t and not HUMAN.fullmatch(re.sub(r"[+#~*!?]+$", "", t)) for h in hs for t in h.split()):
            tally["games skipped (short notation)"] += 1
            continue
        g = Game(pos)
        tally["games"] += 1
        side = "w"
        stopped = False
        for h in hs:
            opportunities(g, side, tally, h)
            for m in HUMAN.finditer(h):
                sl, st = int(m[1]), int(m[2])
                letter = m[3] or "P"
                dl = int(m[5]) if m[5] is not None else sl
                dt = int(m[6]) if m[6] is not None else st
                sx, sy = ord(m[4][0]) - 97, int(m[4][1]) - 1
                dx, dy = ord(m[7][0]) - 97, int(m[7][1]) - 1
                if (dl, dt) != (sl, st) and letter in SLIDERS:
                    path = walk(g, side, sl, st, sx, sy, dl, dt, dx, dy, letter)
                    if path is None:
                        tally["slider moves not on a line"] += 1
                    else:
                        tally["slider moves to another board"] += 1
                        straight = dl == sl and (dx, dy) == (sx, sy)
                        if straight:
                            tally["  straight back in time (same timeline, same square)"] += 1
                        own = letter if side == "w" else letter.lower()
                        kinds = set()
                        for kind, sq, occ in path:
                            if kind == "missing":
                                kinds.add("J8: crosses a missing board")
                            elif occ is not None:
                                kinds.add("J7: passes its own earlier copy" if (occ == own and (sq[2], sq[3]) == (sx, sy) and straight)
                                          else "passes another piece")
                        for kd in kinds:
                            tally["  " + kd] += 1
                            examples.setdefault(kd, []).append((f, m[0]))
                        if not path:
                            tally["  one step, nothing in between"] += 1
                tok = "(%dT%d)%s(%dT%d)%s%s" % (sl, st, m[4], dl, dt, m[7], (m[8] or "").lower())
                if (dl, dt) == (sl, st):
                    tok = "(%dT%d)%s%s%s" % (sl, st, m[4], m[7], (m[8] or "").lower())
                if g.apply(tok, side) is None:
                    tally["games stopped (replay could not apply a move)"] += 1
                    stopped = True
                    break
            if stopped:
                break
            side = "b" if side == "w" else "w"
    for k, v in tally.items():
        print(f"{k}: {v}")
    for kd, ex in examples.items():
        print(kd, "examples:", ex[:8])


if __name__ == "__main__":
    main()
