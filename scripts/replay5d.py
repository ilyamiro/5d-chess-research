"""Minimal 5D replay of Kairos game records: which piece makes each move, captures, travel.

replay(position, moves) yields per action (side, [move dicts]); each move dict has
piece, captured, travel ('none', 'jump' to another timeline's end, 'branch'), src, dst, l/t.
Boards are keyed (l, t, c) with c = 0 for White to move, 1 for Black.
"""
import re

TOK = re.compile(r"\((-?\d+)T(-?\d+)\)([a-h])([1-8])(?:\((-?\d+)T(-?\d+)\))?([a-h])([1-8])(?:=?([QRBNqrbn]))?$")


def parse_fen(position):
    boards = {}
    for body, l, t, c in re.findall(r"\[([^:\]]+):(-?\d+):(-?\d+):([wb])\]", position):
        rows = body.split("/")
        b = [[None] * 8 for _ in range(8)]  # b[y][x], y = 0 is rank 1
        for i, row in enumerate(rows):
            y, x = 7 - i, 0
            for ch in row.replace("*", ""):
                if ch.isdigit():
                    x += int(ch)
                else:
                    b[y][x] = ch
                    x += 1
        boards[int(l), int(t), 0 if c == "w" else 1] = b
    return boards


def nxt(t, c):
    return (t, 1) if c == 0 else (t + 1, 0)


class Game:
    def __init__(self, position):
        self.boards = parse_fen(position)
        self.end = {}
        for (l, t, c) in self.boards:
            if l not in self.end or (t, c) > self.end[l]:
                self.end[l] = (t, c)
        self.bad = 0

    def copy(self, key):
        return [row[:] for row in self.boards[key]]

    def apply(self, tok, side):
        m = TOK.match(tok)
        if not m:
            self.bad += 1
            return None
        sl, st = int(m[1]), int(m[2])
        sx, sy = ord(m[3]) - 97, int(m[4]) - 1
        dl = int(m[5]) if m[5] is not None else sl
        dt = int(m[6]) if m[6] is not None else st
        dx, dy = ord(m[7]) - 97, int(m[8]) - 1
        c = 0 if side == "w" else 1
        src = (sl, st, c)
        if src not in self.boards or self.end.get(sl) != (st, c):
            self.bad += 1
            return None
        sb = self.copy(src)
        piece = sb[sy][sx]
        if piece is None or (piece.isupper() != (side == "w")):
            self.bad += 1
            return None
        sb[sy][sx] = None
        promo = m[9]
        out = {"piece": piece.upper(), "src": (sl, st, sx, sy), "dst": (dl, dt, dx, dy), "captured": None}
        if (dl, dt) == (sl, st):
            cap = sb[dy][dx]
            # castling
            if piece.upper() == "K" and abs(dx - sx) == 2:
                rx, nx = (7, 5) if dx > sx else (0, 3)
                sb[sy][nx], sb[sy][rx] = sb[sy][rx], None
                out["castle"] = True
            # en passant
            if piece.upper() == "P" and dx != sx and cap is None:
                cap = sb[sy][dx]
                sb[sy][dx] = None
            if piece.upper() == "P" and dy in (0, 7):
                piece = (promo or "Q").upper() if side == "w" else (promo or "q").lower()
            sb[dy][dx] = piece
            out["captured"] = cap.upper() if cap else None
            out["travel"] = "none"
            key = (sl,) + nxt(st, c)
            self.boards[key] = sb
            self.end[sl] = nxt(st, c)
            return out
        # to another board
        dst = (dl, dt, c)
        if dst not in self.boards:
            self.bad += 1
            return None
        db = self.copy(dst)
        cap = db[dy][dx]
        if piece.upper() == "P" and dy in (0, 7):
            piece = (promo or "Q").upper() if side == "w" else (promo or "q").lower()
        db[dy][dx] = piece
        out["captured"] = cap.upper() if cap else None
        # the source board moves on
        self.boards[(sl,) + nxt(st, c)] = sb
        self.end[sl] = nxt(st, c)
        if self.end.get(dl) == (dt, c):
            out["travel"] = "jump"
            self.boards[(dl,) + nxt(dt, c)] = db
            self.end[dl] = nxt(dt, c)
        else:
            out["travel"] = "branch"
            nl = (max(self.end) + 1) if side == "w" else (min(self.end) - 1)
            self.boards[(nl,) + nxt(dt, c)] = db
            self.end[nl] = nxt(dt, c)
            out["new_line"] = nl
        out["back"] = (dt, c) < (st, c)
        return out


def replay(position, moves):
    g = Game(position)
    side = "w"
    cur = []
    for tok in moves.split():
        if tok == "submit":
            yield side, cur
            cur = []
            side = "b" if side == "w" else "w"
            continue
        cur.append(g.apply(tok, side))
    if cur:
        yield side, cur
    replay.bad = g.bad
