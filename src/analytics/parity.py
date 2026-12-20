"""Static 4D vs. dynamic 5D Chess parity-invariant analysis and exact BFS verification.

Key theorems verified here:
1. Static 4D lattice {0, ..., n-1}^2 x {0, ..., T-1} x {0, ..., L-1} (cf. Rinaldi & Chiru, 2026):
   - Rook (m=1), Knight, Unicorn (m=3), King, Queen: 1 connected parity class (100% reachable).
   - Bishop (m=2): preserves pi_4(x, y, t, l) = (x + y + t + l) mod 2 -> 2 disjoint classes (1/2).
   - Dragon (m=4): preserves (x - y, x - t, x - l) mod 2 -> 8 disjoint classes (1/8).
2. Dynamic 5D Chess (turn advancement t -> t + 1 automatically increments t without
   changing (x, y, l), and timeline branching shifts l -> l_new without changing (x, y)):
   - Bishop (m=2): turn advancement flips pi_4 every full turn, breaking BOTH 4D parity
     AND 2D square color (x + y) mod 2. Across turns, a single Bishop reaches 100% of
     all squares (both light and dark) on every timeline.
   - Unicorn (m=3): remains unconfined (100% of squares).
   - Dragon (m=4): turn advancement and branching break (x - t) mod 2 and (x - l) mod 2,
     BUT every Dragon move has |dx| = |dy| = k => (dx + dy) = 0 mod 2, and neither turn
     advancement nor branching changes (x, y). Hence 2D square color (x + y) mod 2 is
     an UNBREAKABLE permanent invariant: a 5D Dragon is forever confined to 1/2 of all
     squares (one 2D square color across the entire multiverse).
"""

from __future__ import annotations

from collections import deque
from typing import Dict, Set, Tuple

from .polycube import ALL_DIRS_4D, DIRS_BY_DEGREE, KNIGHT_JUMPS_4D, SquareCoord


def _piece_steps(piece: str):
    if piece == "R":
        return DIRS_BY_DEGREE[1], True
    if piece == "B":
        return DIRS_BY_DEGREE[2], True
    if piece == "U":
        return DIRS_BY_DEGREE[3], True
    if piece == "D":
        return DIRS_BY_DEGREE[4], True
    if piece == "Pr":
        return DIRS_BY_DEGREE[1] + DIRS_BY_DEGREE[2], True
    if piece == "Q":
        return ALL_DIRS_4D, True
    if piece == "K":
        return ALL_DIRS_4D, False
    if piece == "N":
        return KNIGHT_JUMPS_4D, False
    raise ValueError(f"Unknown piece for parity analysis: {piece!r}")


def static_4d_reachability(
    piece: str,
    n: int = 4,
    T: int = 4,
    L: int = 4,
    start: SquareCoord = (0, 0, 0, 0),
) -> Dict[str, object]:
    """Exact BFS reachability on a static 4D lattice [0..n-1]^2 x [0..T-1] x [0..L-1]."""
    dirs, is_slider = _piece_steps(piece)
    visited: Set[SquareCoord] = {start}
    queue = deque([start])

    while queue:
        x0, y0, t0, l0 = queue.popleft()
        for dx, dy, dt, dl in dirs:
            k = 1
            while True:
                nxt = (x0 + k * dx, y0 + k * dy, t0 + k * dt, l0 + k * dl)
                x, y, t, l = nxt
                if 0 <= x < n and 0 <= y < n and 0 <= t < T and 0 <= l < L:
                    if nxt not in visited:
                        visited.add(nxt)
                        queue.append(nxt)
                    if not is_slider:
                        break
                    k += 1
                else:
                    break

    total = n * n * T * L
    pi2_vals = {(x + y) % 2 for x, y, _, _ in visited}
    pi4_vals = {(x + y + t + l) % 2 for x, y, t, l in visited}
    same_board_colors = {
        (x + y) % 2
        for x, y, t, l in visited
        if t == start[2] and l == start[3]
    }
    return {
        "reachable": len(visited),
        "total": total,
        "fraction": len(visited) / total,
        "global_2d_colors": len(pi2_vals),
        "same_board_2d_colors": len(same_board_colors),
        "pi4_classes": len(pi4_vals),
    }


def dynamic_5d_reachability(
    piece: str,
    n: int = 4,
    T: int = 4,
    L: int = 4,
    start: SquareCoord = (0, 0, 0, 0),
    allow_turn_pass: bool = True,
    allow_branching: bool = False,
) -> Dict[str, object]:
    """Exact BFS reachability on a 4D lattice augmented with 5D game mechanics:
    - `allow_turn_pass=True`: automatic turn progression t -> t + 1 preserving (x, y, l).
    - `allow_branching=True`: timeline-cloning shift l -> l' preserving (x, y) when a
      backward-time move (dt < 0) lands on a historical board and spawns a new timeline.

    Verifies the 3-tier Dragon parity hierarchy (1/8 static -> 1/4 with turn pass ->
    1/2 with branching, permanently bound to 2D color (x + y) mod 2) vs. Bishop
    (1/2 static -> 1 with turn pass, breaking both 2D and 4D parity).
    """
    dirs, is_slider = _piece_steps(piece)
    visited: Set[SquareCoord] = {start}
    queue = deque([start])

    while queue:
        x0, y0, t0, l0 = queue.popleft()
        for dx, dy, dt, dl in dirs:
            k = 1
            while True:
                nxt = (x0 + k * dx, y0 + k * dy, t0 + k * dt, l0 + k * dl)
                x, y, t, l = nxt
                if 0 <= x < n and 0 <= y < n and 0 <= t < T and 0 <= l < L:
                    if nxt not in visited:
                        visited.add(nxt)
                        queue.append(nxt)
                    # Backward-time move into the past can branch onto a new timeline l_new
                    if allow_branching and dt < 0:
                        for l_new in range(L):
                            if l_new != l:
                                branched = (x, y, t, l_new)
                                if branched not in visited:
                                    visited.add(branched)
                                    queue.append(branched)
                    if not is_slider:
                        break
                    k += 1
                else:
                    break
        if allow_turn_pass and t0 + 1 < T:
            nxt = (x0, y0, t0 + 1, l0)
            if nxt not in visited:
                visited.add(nxt)
                queue.append(nxt)

    total = n * n * T * L
    pi2_vals = {(x + y) % 2 for x, y, _, _ in visited}
    pi4_vals = {(x + y + t + l) % 2 for x, y, t, l in visited}
    final_slice = {(x, y) for x, y, t, l in visited if t == T - 1 and l == start[3]}
    final_slice_colors = {(x + y) % 2 for x, y in final_slice}
    return {
        "reachable": len(visited),
        "total": total,
        "fraction": len(visited) / total,
        "global_2d_colors": len(pi2_vals),
        "final_board_reachable_squares": len(final_slice),
        "final_board_2d_colors": len(final_slice_colors),
        "pi4_classes": len(pi4_vals),
    }


def parity_summary(n: int = 4, T: int = 4, L: int = 4) -> Dict[str, Dict[str, object]]:
    """Compare static 4D, dynamic turn-pass 5D, and branching 5D reachability."""
    return {
        p: {
            "static": static_4d_reachability(p, n=n, T=T, L=L),
            "turn_pass": dynamic_5d_reachability(p, n=n, T=T, L=L, allow_branching=False),
            "branching": dynamic_5d_reachability(p, n=n, T=T, L=L, allow_branching=True),
        }
        for p in ("R", "N", "B", "U", "D", "Pr", "Q", "K")
    }
