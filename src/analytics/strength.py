"""Dimensionless scaling, Feys (2026) empty-board legal-pair strength probabilities,
and parametric (1 - q) temporal self-blocking along the straight-back -t ray."""

from __future__ import annotations

from typing import Dict, Mapping, Sequence

from .polycube import MultiversePolycube, analytical_all_pieces, analytical_mobility

STANDARD_FOUR = ("R", "N", "B", "Q")


def feys_strength(
    poly: MultiversePolycube,
    piece: str,
    mobility: float | None = None,
) -> float:
    """Feys (2026) empty-board legal-pair strength probability generalized to 4D polycubes:

        Str(p; F_play, S) = M(p; F_play, S) / (n^2 * |S| - 1),

    the probability that choosing a uniform starting square q in F_play and a uniform
    distinct target square q' in S \\ {q} yields a legal empty-board move of piece p.
    Reduces identically to Feys (2026) Definition 2.2 when |S| = 1 (2D n x n board).
    """
    m_val = analytical_mobility(poly, piece) if mobility is None else mobility
    return m_val / (poly.total_squares - 1)


def self_blocked_mobility(
    poly: MultiversePolycube,
    piece: str,
    q: float,
    base_mobility: float | None = None,
) -> float:
    """Analytical own-past temporal self-blocking model parameterized by prior-turn
    stationarity probability q in [0, 1].

    If a piece remained stationary at (x, y) on turn t_0 - 1 (probability q), its own
    historical copy occupies (x, y, t_0 - 1, l_0):
      - Rook, Princess, Queen lose their entire straight-back ray (0, 0, -1, 0),
        reducing expected mobility by q * mean_{F_play} K_{(-1, 0)}(t_0, l_0).
      - King / Common King loses its single straight-back step (0, 0, -1, 0),
        reducing expected mobility by q * J_{(-1, 0)}.
      - Bishop, Unicorn, Dragon, Knight, Pawn, Brawn suffer ZERO own-past occlusion
        because every dt < 0 move changes at least one of (x, y, l).
    """
    if not (0.0 <= q <= 1.0):
        raise ValueError(f"Stationarity probability q must lie in [0, 1], got {q}")
    m0 = analytical_mobility(poly, piece) if base_mobility is None else base_mobility
    if piece in ("R", "Pr", "Q"):
        return m0 - q * poly.mean_ray_length((-1, 0))
    if piece in ("K", "CK"):
        return m0 - q * poly.jump_fraction((-1, 0))
    return m0


def rook_knight_critical_q(poly: MultiversePolycube) -> float:
    """Stationarity threshold q* where self-blocked Rook mobility equals Knight mobility.

    Returns:
      - <= 0.0 if Knight already matches or exceeds Rook even at q = 0;
      - > 1.0 if Rook stays strictly above Knight even at q = 1;
      - q* in (0, 1] otherwise, so Rook < Knight whenever q > q*.
    """
    m_r = analytical_mobility(poly, "R")
    m_n = analytical_mobility(poly, "N")
    mean_back = poly.mean_ray_length((-1, 0))
    if mean_back == 0.0:
        return 0.0 if m_r <= m_n else float("inf")
    return (m_r - m_n) / mean_back


def dimensionless_table(
    poly: MultiversePolycube,
    q: float = 0.0,
    pieces: Sequence[str] = ("P_W_cap", "Br_W_cap", "R", "N", "B", "U", "D", "Pr", "K", "Q"),
) -> Dict[str, Dict[str, float]]:
    """Compute dimensionless scaling metrics for a given polycube and stationarity q."""
    raw = analytical_all_pieces(poly)
    adj = {p: self_blocked_mobility(poly, p, q=q, base_mobility=raw[p]) for p in raw}

    std_sum = sum(adj[p] for p in STANDARD_FOUR)
    p_cap = adj["P_W_cap"]
    q_mob = adj["Q"]
    n_mob = adj["N"]

    rows: Dict[str, Dict[str, float]] = {}
    for p in pieces:
        m_val = adj[p]
        rows[p] = {
            "mobility": m_val,
            "feys_str_pct": 100.0 * feys_strength(poly, p, mobility=m_val),
            "per_pawn_cap": m_val / p_cap if p_cap > 0 else float("nan"),
            "queen_frac": m_val / q_mob if q_mob > 0 else float("nan"),
            "knight_3_scale": 3.0 * m_val / n_mob if n_mob > 0 else float("nan"),
            "std4_share_pct": (100.0 * m_val / std_sum) if p in STANDARD_FOUR else float("nan"),
        }
    return rows
