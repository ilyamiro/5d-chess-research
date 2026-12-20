"""Brute-force and algebraic verification tests for src/analytics."""

from __future__ import annotations

import math
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from src.analytics import (
    MultiversePolycube,
    analytical_all_pieces,
    analytical_mobility,
    brute_force_all_pieces,
    brute_force_mobility,
    dimensionless_table,
    dynamic_5d_reachability,
    feys_strength,
    hyperbox,
    hyperbox_closed_form,
    one_sided_staircase,
    one_sided_staircase_closed_form,
    rook_knight_critical_q,
    self_blocked_mobility,
    staggered_tips,
    static_4d_reachability,
    two_sided_staircase,
    two_sided_staircase_closed_form,
)
from src.analytics.polycube import ALL_DIRS_4D, ALL_PIECE_KEYS, DIRS_BY_DEGREE, SLIDER_DEGREES


# ---------------------------------------------------------------------------
# 1. Exact 2D baseline & Feys (2026) anchor values
# ---------------------------------------------------------------------------

def test_2d_baseline_and_feys_strength():
    box_2d = hyperbox(T=1, L=1, n=8)
    m = analytical_all_pieces(box_2d)
    assert m["R"] == pytest.approx(14.0, abs=1e-12)
    assert m["B"] == pytest.approx(8.75, abs=1e-12)
    assert m["Q"] == pytest.approx(22.75, abs=1e-12)
    assert m["Pr"] == pytest.approx(22.75, abs=1e-12)
    assert m["K"] == pytest.approx(6.5625, abs=1e-12)
    assert m["N"] == pytest.approx(5.25, abs=1e-12)
    assert m["U"] == pytest.approx(0.0, abs=1e-12)
    assert m["D"] == pytest.approx(0.0, abs=1e-12)
    assert m["P_W_cap"] == pytest.approx(1.75, abs=1e-12)
    assert m["P_W_step"] == pytest.approx(1.0, abs=1e-12)
    assert m["Br_W_cap"] == pytest.approx(1.75, abs=1e-12)

    # Exact Feys (2026) Definition 2.2 probabilities on 8x8 (denom = 64 * 63 = 4032)
    assert feys_strength(box_2d, "R") == pytest.approx(896 / 4032, abs=1e-12)
    assert feys_strength(box_2d, "N") == pytest.approx(336 / 4032, abs=1e-12)
    assert feys_strength(box_2d, "K") == pytest.approx(420 / 4032, abs=1e-12)
    assert feys_strength(box_2d, "Q") == pytest.approx(1456 / 4032, abs=1e-12)
    # Double-Bishop in Feys is 560/4032; single color-bound 2D Bishop is half (280/4032)
    assert feys_strength(box_2d, "B") == pytest.approx(560 / 4032, abs=1e-12)


# ---------------------------------------------------------------------------
# 2. Hyperbox: closed-form == separation formula == brute force
# ---------------------------------------------------------------------------

@pytest.mark.parametrize(
    "T,L,n",
    [
        (1, 1, 8),
        (2, 1, 8),
        (3, 2, 8),
        (5, 3, 8),
        (7, 3, 8),
        (9, 4, 8),
        (4, 5, 5),
        (6, 4, 6),
    ],
)
def test_hyperbox_triple_agreement(T: int, L: int, n: int):
    poly = hyperbox(T=T, L=L, n=n)
    cf = hyperbox_closed_form(T=T, L=L, n=n)
    sep = analytical_all_pieces(poly)
    bf = brute_force_all_pieces(poly)

    for p in ALL_PIECE_KEYS:
        assert cf[p] == pytest.approx(sep[p], abs=1e-11), f"CF vs sep mismatch on {p} ({T},{L},{n})"
        assert sep[p] == pytest.approx(bf[p], abs=1e-11), f"Sep vs BF mismatch on {p} ({T},{L},{n})"

    # Disjoint union identities
    assert cf["Q"] == pytest.approx(cf["R"] + cf["B"] + cf["U"] + cf["D"], abs=1e-11)
    assert cf["Pr"] == pytest.approx(cf["R"] + cf["B"], abs=1e-11)


def test_asymptotic_hyperbox_exact_rational_formulas():
    # For T >= L >= 8, n = 8, verify exact polynomial closed forms
    for T, L in [(12, 8), (20, 10), (30, 15)]:
        cf = hyperbox_closed_form(T=T, L=L, n=8)
        assert cf["R"] == pytest.approx(T + L + 12.0, abs=1e-11)
        assert cf["B"] == pytest.approx(L + 49.75 - 84.0 / L, abs=1e-11)
        assert cf["U"] == pytest.approx(54.25 - 126.0 / L, abs=1e-11)
        assert cf["D"] == pytest.approx(17.5 - 42.0 / L, abs=1e-11)
        assert cf["Pr"] == pytest.approx(T + 2 * L + 61.75 - 84.0 / L, abs=1e-11)
        assert cf["Q"] == pytest.approx(T + 2 * L + 133.5 - 252.0 / L, abs=1e-11)
        assert cf["K"] == pytest.approx(44.375 - 30.25 / L, abs=1e-11)
        assert cf["N"] == pytest.approx(28.75 - 26.0 / L, abs=1e-11)
        assert cf["P_W_cap"] == pytest.approx(2.75 - 1.0 / L, abs=1e-11)
        assert cf["Br_W_cap"] == pytest.approx(6.50 - 3.75 / L, abs=1e-11)


# ---------------------------------------------------------------------------
# 3. One-sided staircase: closed-form == separation == brute force
# ---------------------------------------------------------------------------

@pytest.mark.parametrize(
    "T,L,d,n",
    [
        (7, 3, 0, 8),
        (7, 3, 1, 8),
        (7, 3, 2, 8),
        (7, 3, 3, 8),
        (10, 4, 2, 8),
        (10, 4, 3, 6),
        (6, 3, 2, 5),
        (1, 1, 0, 8),
        (2, 2, 1, 8),
    ],
)
def test_one_sided_staircase_triple_agreement(T: int, L: int, d: int, n: int):
    poly = one_sided_staircase(T=T, L=L, d=d, n=n)
    cf = one_sided_staircase_closed_form(T=T, L=L, d=d, n=n)
    sep = analytical_all_pieces(poly)
    bf = brute_force_all_pieces(poly)

    for p in ALL_PIECE_KEYS:
        assert cf[p] == pytest.approx(sep[p], abs=1e-11), f"1-stair CF vs sep on {p}"
        assert sep[p] == pytest.approx(bf[p], abs=1e-11), f"1-stair sep vs BF on {p}"


# ---------------------------------------------------------------------------
# 4. Symmetric two-sided staircase: closed-form == separation == brute force
# ---------------------------------------------------------------------------

@pytest.mark.parametrize(
    "T,m,d,n",
    [
        (5, 1, 0, 8),
        (5, 1, 1, 8),
        (5, 1, 2, 8),
        (7, 1, 2, 8),
        (7, 1, 3, 8),
        (7, 2, 1, 8),
        (7, 2, 2, 8),
        (7, 2, 3, 8),
        (9, 2, 4, 6),
        (3, 1, 2, 5),
        (2, 1, 1, 8),
    ],
)
def test_two_sided_staircase_triple_agreement(T: int, m: int, d: int, n: int):
    poly = two_sided_staircase(T=T, m=m, d=d, n=n)
    cf = two_sided_staircase_closed_form(T=T, m=m, d=d, n=n)
    sep = analytical_all_pieces(poly)
    bf = brute_force_all_pieces(poly)

    for p in ALL_PIECE_KEYS:
        assert cf[p] == pytest.approx(sep[p], abs=1e-11), f"2-stair CF vs sep on {p}"
        assert sep[p] == pytest.approx(bf[p], abs=1e-11), f"2-stair sep vs BF on {p}"

    # Perfect White/Black symmetry on symmetric two-sided staircase
    assert cf["P_W_cap"] == pytest.approx(cf["P_B_cap"], abs=1e-12)
    assert cf["Br_W_cap"] == pytest.approx(cf["Br_B_cap"], abs=1e-12)


# ---------------------------------------------------------------------------
# 5. General ragged polycubes: unequal tips (forward time!), active_only, holes
# ---------------------------------------------------------------------------

def test_ragged_unequal_tips_forward_time_and_active_frontier():
    # Two-sided ragged multiverse with unequal tips + 1 inactive White timeline (l = +3)
    # L_B = 1 (l = -1), L_W = 3 (l = +1, +2, +3) -> active range is [-1, +2]; l=+3 inactive!
    intervals = {
        -1: (3, 7),
         0: (1, 9),   # leading tip -> enables dt = +1, +2 forward time travel from l=-1, +1!
         1: (2, 6),   # lagging tip -> playable board at t=6 can jump forward to t=7, 8 on l=0!
         2: (4, 8),
         3: (5, 7),   # inactive White surplus branch
    }
    for active_only in (False, True):
        poly = staggered_tips(intervals, active_only=active_only, n=8)
        if active_only:
            assert poly.num_frontier == 4
            assert (7, 3) not in poly.frontier
        else:
            assert poly.num_frontier == 5

        # Verify forward time travel is genuinely active on this geometry
        assert poly.jump_fraction((1, -1)) > 0.0 or poly.jump_fraction((1, 1)) > 0.0

        sep = analytical_all_pieces(poly)
        bf = brute_force_all_pieces(poly)
        for p in ALL_PIECE_KEYS:
            assert sep[p] == pytest.approx(bf[p], abs=1e-11), (
                f"Ragged mismatch on {p} (active_only={active_only})"
            )
        assert sep["Q"] == pytest.approx(sep["R"] + sep["B"] + sep["U"] + sep["D"], abs=1e-11)
        assert sep["Pr"] == pytest.approx(sep["R"] + sep["B"], abs=1e-11)


def test_nonconvex_polycube_with_hole_knight_leaps_sliders_stop():
    # Create a 3-timeline multiverse with an interior hole at (t=3, l=0)
    # Sliders must stop before (3, 0); Knights leap right across (3, 0) to (2, 0) or (2, 1).
    boards = {
        (t, l) for l in (-1, 0, 1) for t in range(1, 6)
    } - {(3, 0)}
    frontier = frozenset({(5, -1), (5, 0), (5, 1)})
    poly = MultiversePolycube(boards=frozenset(boards), frontier=frontier, n=6)

    sep = analytical_all_pieces(poly)
    bf = brute_force_all_pieces(poly)
    for p in ALL_PIECE_KEYS:
        assert sep[p] == pytest.approx(bf[p], abs=1e-11), f"Holey mismatch on {p}"

    # Verify Rook strictly drops when (3,0) is removed, while Knight still reaches (4, -1) etc.
    full = MultiversePolycube(boards=frozenset(boards | {(3, 0)}), frontier=frontier, n=6)
    assert analytical_mobility(poly, "R") < analytical_mobility(full, "R")


# ---------------------------------------------------------------------------
# 6. Parity invariants: static 4D vs. dynamic 5D Chess
# ---------------------------------------------------------------------------

def test_static_4d_vs_dynamic_5d_parity_theorems():
    # Static 4D lattice (4 x 4 x 4 x 4 = 256 squares)
    s_b = static_4d_reachability("B", n=4, T=4, L=4)
    assert s_b["fraction"] == pytest.approx(0.5, abs=1e-12)
    assert s_b["pi4_classes"] == 1
    assert s_b["same_board_2d_colors"] == 1
    assert s_b["global_2d_colors"] == 2  # switches 2D color across odd (t+l) boards!

    s_u = static_4d_reachability("U", n=4, T=4, L=4)
    assert s_u["fraction"] == pytest.approx(1.0, abs=1e-12)

    s_d = static_4d_reachability("D", n=4, T=4, L=4)
    assert s_d["fraction"] == pytest.approx(1.0 / 8.0, abs=1e-12)
    assert s_d["global_2d_colors"] == 1

    for p in ("R", "N", "Pr", "Q", "K"):
        res = static_4d_reachability(p, n=4, T=4, L=4)
        assert res["fraction"] == pytest.approx(1.0, abs=1e-12), f"Static {p} should reach 100%"

    # Dynamic 5D Chess (with automatic turn progression t -> t + 1)
    d_b = dynamic_5d_reachability("B", n=4, T=4, L=4)
    assert d_b["pi4_classes"] == 2
    assert d_b["final_board_2d_colors"] == 2
    assert d_b["final_board_reachable_squares"] == 16  # 100% of final 4x4 board!

    d_u = dynamic_5d_reachability("U", n=4, T=4, L=4)
    assert d_u["final_board_2d_colors"] == 2
    assert d_u["final_board_reachable_squares"] == 16

    # THEOREM: 3-tier Dragon parity hierarchy!
    #   Tier 1 (static 4D): I_xy, I_xl, I_xt all invariant -> 1/8 of lattice
    #   Tier 2 (+ turn pass): I_xt breaks, I_xy & I_xl survive -> 1/4 of fixed timeline (4/16)
    #   Tier 3 (+ branching): I_xl breaks, I_xy = (x + y) mod 2 NEVER breaks -> 1/2 (8/16, 1 color!)
    d_d_pass = dynamic_5d_reachability("D", n=4, T=4, L=4, allow_branching=False)
    assert d_d_pass["global_2d_colors"] == 1
    assert d_d_pass["final_board_2d_colors"] == 1
    assert d_d_pass["final_board_reachable_squares"] == 4   # 1/4: (x, y) both even on l = 0!
    assert d_d_pass["pi4_classes"] == 2

    d_d_branch = dynamic_5d_reachability("D", n=4, T=4, L=4, allow_branching=True)
    assert d_d_branch["global_2d_colors"] == 1
    assert d_d_branch["final_board_2d_colors"] == 1
    assert d_d_branch["final_board_reachable_squares"] == 8  # 1/2: all light squares, 0 dark!
    assert d_d_branch["pi4_classes"] == 2


# ---------------------------------------------------------------------------
# 7. Parametric (1 - q) temporal self-blocking exact brute-force verification
# ---------------------------------------------------------------------------

def _brute_force_own_past_blocked(poly: MultiversePolycube, piece: str) -> float:
    """Brute-force count when the piece's own prior copy sits at (x0, y0, t0 - 1, l0)."""
    n = poly.n
    boards = poly.boards
    frontier = poly.frontier
    total = 0
    count = 0

    if piece in SLIDER_DEGREES:
        dirs = tuple(d for deg in SLIDER_DEGREES[piece] for d in DIRS_BY_DEGREE[deg])
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in range(n):
                    count += 1
                    blocker = (x0, y0, t0 - 1, l0)
                    for dx, dy, dt, dl in dirs:
                        k = 1
                        while True:
                            pos = (x0 + k * dx, y0 + k * dy, t0 + k * dt, l0 + k * dl)
                            x, y, t, l = pos
                            if 0 <= x < n and 0 <= y < n and (t, l) in boards and pos != blocker:
                                total += 1
                                k += 1
                            else:
                                break
        return total / count

    if piece == "K":
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in range(n):
                    count += 1
                    blocker = (x0, y0, t0 - 1, l0)
                    for dx, dy, dt, dl in ALL_DIRS_4D:
                        pos = (x0 + dx, y0 + dy, t0 + dt, l0 + dl)
                        x, y, t, l = pos
                        if 0 <= x < n and 0 <= y < n and (t, l) in boards and pos != blocker:
                            total += 1
        return total / count

    raise ValueError(piece)


def test_self_blocking_exact_agreement_and_critical_q():
    poly = two_sided_staircase(T=7, m=1, d=2, n=8)
    for p in ("R", "B", "U", "D", "Pr", "Q", "K"):
        expected = _brute_force_own_past_blocked(poly, p)
        got = self_blocked_mobility(poly, p, q=1.0)
        assert got == pytest.approx(expected, abs=1e-11), f"Self-block mismatch on {p}"

    # Verify q* gives exact Rook == Knight crossover
    box = hyperbox(T=10, L=3, n=8)
    q_star = rook_knight_critical_q(box)
    assert 0.0 < q_star < 1.0
    assert self_blocked_mobility(box, "R", q=q_star) == pytest.approx(
        self_blocked_mobility(box, "N", q=q_star), abs=1e-12
    )

    # Dimensionless table sanity: standard-4 shares sum to 100%
    tbl = dimensionless_table(box, q=0.5)
    share_sum = sum(tbl[p]["std4_share_pct"] for p in ("R", "N", "B", "Q"))
    assert share_sum == pytest.approx(100.0, abs=1e-11)
    assert tbl["Q"]["queen_frac"] == pytest.approx(1.0, abs=1e-12)
    assert tbl["N"]["knight_3_scale"] == pytest.approx(3.0, abs=1e-12)
    assert not math.isnan(tbl["P_W_cap"]["per_pawn_cap"])
    assert tbl["P_W_cap"]["per_pawn_cap"] == pytest.approx(1.0, abs=1e-12)
