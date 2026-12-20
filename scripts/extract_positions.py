#!/usr/bin/env python3
"""Replay every human and Kairos game in ftxi and write one row per position, plus mobility sums.

Usage (inside nix-shell): python3 scripts/extract_positions.py
Writes data/position_features/{human,kairos}_{positions,mobility}.parquet

A position is the state at the start of a player's action (the whole turn, up to submit).
"Full turn" distances follow the paper: one step along t is two half-boards, so only boards of the
mover's colour matter for that player's moves.
"""
from __future__ import annotations

import gzip
import json
import math
import re
import sys
from collections import defaultdict
from functools import lru_cache
from itertools import product
from multiprocessing import Pool
from pathlib import Path

import engine
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "position_features"
sys.path.insert(0, str(OUT))
CUR = ROOT / "data" / "curated_research_dataset"
PIECES = "PNBRQKUDSWCY"  # ftxi letters: U unicorn, D dragon, S princess, W brawn, C common king, Y royal queen
from phantom_check import flags as check_flags  # noqa: E402  (built by scripts/build_phantom_check.sh)

W_REF = {"P": 1.0, "N": 1.75, "B": 3.21, "R": 1.95, "Q": 5.09}  # Kairos ratios, only for the per-board balance
MOB = "NBRQK"
N = 8

DIRS = [d for d in product((-1, 0, 1), repeat=4) if any(d)]
DEG = {"R": (1,), "B": (2,), "U": (3,), "D": (4,), "Q": (1, 2, 3, 4)}
SL = {p: [d for d in DIRS if sum(map(abs, d)) in DEG[p]] for p in DEG}
KN = [d for d in product((-2, -1, 0, 1, 2), repeat=4) if sorted(map(abs, d)) == [0, 0, 1, 2]]
MUS = [(a, b) for a, b in product((-1, 0, 1), repeat=2) if (a, b) != (0, 0)]
JMPS = sorted({(d[2], d[3]) for d in KN} | set(MUS))


@lru_cache(maxsize=50_000)
def grid(fen: str):
    """Board rows top to bottom -> tuple of 64 chars indexed [8*y + x]."""
    out = []
    for row in reversed(fen.split(":")[0].split("/")):
        for ch in row:
            if ch.isdigit():
                out.extend("." * int(ch))
            elif ch.isalpha():
                out.append(ch)
    return tuple(out)


@lru_cache(maxsize=50_000)
def counts(fen: str):
    g = grid(fen)
    return tuple(g.count(p) for p in PIECES), tuple(g.count(p.lower()) for p in PIECES)


@lru_cache(maxsize=200_000)
def empty_from(p: str, x: int, y: int, rays: tuple, jumps: tuple) -> int:
    """Moves of p from (x, y) on this multiverse shape with every other piece removed."""
    K = dict(zip(MUS, rays))
    J = dict(zip(JMPS, jumps))
    n = 0
    if p in SL:
        for dx, dy, dt, dl in SL[p]:
            k = K[(dt, dl)] if (dt or dl) else 99
            if dx:
                k = min(k, N - 1 - x if dx > 0 else x)
            if dy:
                k = min(k, N - 1 - y if dy > 0 else y)
            n += k
        return n
    for dx, dy, dt, dl in (DIRS if p == "K" else KN):
        if 0 <= x + dx < N and 0 <= y + dy < N and ((dt, dl) == (0, 0) or J[(dt, dl)]):
            n += 1
    return n


@lru_cache(maxsize=50_000)
def empty_avg(p: str, rays: tuple, jumps: tuple) -> float:
    return sum(empty_from(p, x, y, rays, jumps) for x in range(N) for y in range(N)) / (N * N)


def is_capture(pgn: str) -> bool:
    return "x" in re.sub(r"\{[^}]*\}", "", pgn)


def walk(pgn: str, gid: str, want_mob: bool):
    """Walk a replayed game from its last position back to the first."""
    g = engine.game.from_pgn(pgn)
    chk = check_flags(pgn)
    states, actions = [], []
    while True:
        states.append(snapshot(g, want_mob))
        if not g.has_parent():
            break
        g.visit_parent()
        actions.append(g.get_child_actions(engine.SHOW_CAPTURE)[0].pgn)
    states.reverse()
    actions.reverse()
    rows, mob = [], defaultdict(lambda: [0.0] * 9)
    for i, (row, mstats) in enumerate(states):
        row.update(gid=gid, i=i, n_actions=len(actions), check=chk[i])
        a = actions[i] if i < len(actions) else None
        row["next_capture"] = is_capture(a) if a else None
        row["next_travel"] = (">>" in a) if a else None
        a2 = actions[i + 1] if i + 1 < len(actions) else None
        row["next2_capture"] = is_capture(a2) if a2 else None
        rows.append(row)
        if a is not None and mstats:
            tb = min((row["present"] - 1) // 5, 4)  # turns 1-5, 6-10, 11-15, 16-20, 21+
            lb = min(row["Lact"], 3)
            for p, v in mstats.items():
                for j, z in enumerate(v):
                    mob[p, tb, lb][j] += z
    return pack(rows), [dict(gid=gid, piece=p, turn_bin=tb, line_bin=lb, n=v[0], occ=v[1], empty_sq=v[2], empty_avg=v[3], back_exists=v[4],
                       stayed=v[5], back_open=v[6], straight_back_empty=v[7], own_past_lost=v[8]) for (p, tb, lb), v in mob.items()]


def pack(rows):
    """Small column arrays instead of dicts, to keep memory down."""
    df = pd.DataFrame(rows)
    for c in ("next_capture", "next_travel", "next2_capture"):
        df[c] = df[c].map({True: 1, False: 0}).fillna(-1).astype("int8")  # -1: no such action
    for c in df.columns:
        if df[c].dtype == "int64":
            df[c] = df[c].astype("int16")
        elif df[c].dtype == "float64":
            df[c] = df[c].astype("float32")
    return df


def snapshot(g, want_mob: bool):
    boards = g.get_current_boards()
    pt, stm = g.get_current_present()
    tips = {}
    for l, t, c, fen in boards:
        if l not in tips or (t, c) > tips[l][0]:
            tips[l] = ((t, c), fen)
    LW = max(max(tips), 0)
    LB = max(-min(tips), 0)
    act = defaultdict(int)
    ina = defaultdict(int)
    tot = [0] * len(PIECES)
    bal = []
    lag = []
    for l, ((t, c), fen) in tips.items():
        w, b = counts(fen)
        active = -(LW + 1) <= l <= LB + 1
        tgt = act if active else ina
        d = 0.0
        for k, p in enumerate(PIECES):
            tgt[p] += w[k] - b[k]
            if active:
                tot[k] += w[k] + b[k]
                d += W_REF.get(p, 0.0) * (w[k] - b[k])
        if active:
            bal.append(d)
            lag.append(2 * t + c - (2 * pt + stm))
    m = sum(bal) / len(bal)
    row = dict(stm=int(stm), present=pt, L=len(tips), LW=LW, LB=LB, Lact=len(bal), n_boards=len(boards),
               bal_min=min(bal), bal_max=max(bal), bal_mean=m,
               bal_sd=math.sqrt(sum((x - m) ** 2 for x in bal) / len(bal)), lead=sum(lag) / len(lag))
    for k, p in enumerate(PIECES):
        row["a_" + p] = act[p]
        row["i_" + p] = ina[p]
        row["t_" + p] = tot[k]
    if not want_mob:
        return row, None
    # Mobility of every movable piece of the side to move
    col = {(t, l): fen for l, t, c, fen in boards if bool(c) == bool(stm)}
    shape = {}
    mst = {p: [0.0] * 9 for p in MOB}
    for v in g.get_movable_pieces():
        vx, vy, vt, vl = v.x(), v.y(), v.t(), v.l()
        key = (vt, vl)
        gr = grid(col[key])
        p = gr[8 * vy + vx].upper()
        if p not in mst:
            continue
        if key not in shape:
            rays = []
            for dt, dl in MUS:
                k = 0
                while (vt + (k + 1) * dt, vl + (k + 1) * dl) in col:
                    k += 1
                rays.append(k)
            shape[key] = (tuple(rays), tuple((vt + a, vl + b) in col for a, b in JMPS))
        rays, jumps = shape[key]
        moves = g.gen_move_if_playable(v)
        s = mst[p]
        s[0] += 1
        s[1] += len(moves)
        s[2] += empty_from(p, vx, vy, rays, jumps)
        s[3] += empty_avg(p, rays, jumps)
        prev = col.get((vt - 1, vl))
        if prev is not None:
            s[4] += 1
            own = grid(prev)[8 * vy + vx] == gr[8 * vy + vx]
            s[5] += own
            s[8] += own * rays[MUS.index((-1, 0))]
            s[6] += any(m.x() == vx and m.y() == vy and m.l() == vl and m.t() < vt for m in moves)
            s[7] += rays[MUS.index((-1, 0))]
    return row, mst


def kairos_pgn(r: dict) -> str:
    head = '[Mode "5D"]\n[Size "8x8"]\n[Board "custom"]\n'
    fen = "\n".join(re.findall(r"\[[^\]]*\]", r["position"])) + "\n"
    # promotions: "a7a8Q" -> "a7a8=Q"
    acts = [re.sub(r"([a-h]\d)Q\b", r"\1=Q", a.strip()) for a in r["moves"].split("submit") if a.strip()]
    body = "".join(f"{i // 2 + 1}.{acts[i]}" + (f" / {acts[i + 1]}" if i + 1 < len(acts) else "") + "\n"
                   for i in range(0, len(acts), 2))
    return head + fen + body


def do_human(r):
    try:
        return walk((ROOT / "data" / "human_corpus" / r["file"]).read_text(), r["game_id"], r["variant"] == "Standard - Turn Zero")
    except Exception as e:
        return r["game_id"], repr(e)[:200]


def do_kairos(arg):
    r, want = arg
    gid = r["_curated"]["game_hash"]
    try:
        return walk(kairos_pgn(r), gid, want)
    except Exception as e:
        return gid, repr(e)[:200]


def run(name, fn, items, positions=True):
    pos, mob, bad = [], [], []
    with Pool(12, maxtasksperchild=40) as pool:
        for res in pool.imap_unordered(fn, items, chunksize=50):
            if isinstance(res[0], str):
                bad.append(res)
                continue
            mob.extend(res[1])
            if not positions:
                continue
            pos.append(res[0])
            if len(pos) >= 4000:
                pos = [pd.concat(pos)]
    pd.DataFrame(mob).to_parquet(OUT / f"{name}_mobility.parquet", index=False)
    if not positions:
        print(name, "mobility rows", len(mob), "failed", len(bad))
        return
    df = pd.concat(pos)
    df.to_parquet(OUT / f"{name}_positions.parquet", index=False)
    print(name, "games", df.gid.nunique(), "positions", len(df), "failed", len(bad), bad[:3], flush=True)


def kairos_items():
    seen = set()
    n_mob = 0
    for f in ["peak_curated", "variants_and_fairy", "era_ladder", "ablations"]:
        with gzip.open(CUR / f"kairos_{f}.jsonl.gz", "rt") as fh:
            for line in fh:
                r = json.loads(line)
                h = r["_curated"]["game_hash"]
                if h in seen:
                    continue
                seen.add(h)
                # mobility on the strongest split only (every 4th game, 6,250 games)
                want = f == "peak_curated" and len(seen) % 4 == 0
                yield {"position": r["position"], "moves": r["moves"], "_curated": r["_curated"]}, want


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    which = sys.argv[1:] or ["human", "kairos"]
    if "human" in which:
        m = pd.read_csv(ROOT / "data" / "human_corpus" / "manifest.csv")
        m = m[m.parse_ok == 1]
        run("human", do_human, m[["file", "game_id", "variant"]].to_dict("records"))
    if "kairos-mobility" in which:  # only the sampled games, positions file left as is
        run("kairos", do_kairos, (x for x in kairos_items() if x[1]), positions=False)
    if "kairos" in which:
        run("kairos", do_kairos, kairos_items())
