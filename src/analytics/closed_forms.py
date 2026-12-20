"""Closed-form Faulhaber polynomial formulas (no summation loops) for:
1. 4D Hyperbox (n x n x T x L)
2. One-sided staircase (s_l = 1 + l*d, l = 0..L-1, e_l = T)
3. Symmetric two-sided staircase (s_l = 1 + |l|*d, l = -m..m, L = 2m+1, e_l = T)
4. Asymptotic limits as T, L -> infinity (fixed n = 8).
"""

from __future__ import annotations

from typing import Dict


# ---------------------------------------------------------------------------
# Faulhaber polynomial primitives (O(1) arithmetic, zero summations)
# ---------------------------------------------------------------------------

def sum_1(m: int) -> int:
    """Sum_{k=1}^m 1."""
    return max(0, m)


def sum_k(m: int) -> int:
    """Sum_{k=1}^m k = m(m+1)/2."""
    if m <= 0:
        return 0
    return m * (m + 1) // 2


def sum_k2(m: int) -> int:
    """Sum_{k=1}^m k^2 = m(m+1)(2m+1)/6."""
    if m <= 0:
        return 0
    return m * (m + 1) * (2 * m + 1) // 6


def sum_k3(m: int) -> int:
    """Sum_{k=1}^m k^3 = (m(m+1)/2)^2."""
    if m <= 0:
        return 0
    s = m * (m + 1) // 2
    return s * s


def S_linear(m: int, a: int) -> int:
    """Sum_{k=1}^m (a - k)."""
    if m <= 0:
        return 0
    return m * a - sum_k(m)


def S_bilinear(m: int, a: int, b: int) -> int:
    """Sum_{k=1}^m (a - k)(b - k)."""
    if m <= 0:
        return 0
    return m * a * b - (a + b) * sum_k(m) + sum_k2(m)


def S_quad(m: int, a: int) -> int:
    """Sum_{k=1}^m (a - k)^2."""
    return S_bilinear(m, a, a)


def S_cubic_n2L(m: int, n: int, L: int) -> int:
    """Sum_{k=1}^m (n - k)^2 (L - k)."""
    if m <= 0:
        return 0
    return (
        m * n * n * L
        - n * (n + 2 * L) * sum_k(m)
        + (2 * n + L) * sum_k2(m)
        - sum_k3(m)
    )


# ---------------------------------------------------------------------------
# Hyperbox closed-form helpers (arbitrary T >= 1, L >= 1, n >= 2)
# ---------------------------------------------------------------------------

def M_bidir_2(a: int, b: int) -> float:
    """M(a, b) = 4/(ab) * Sum_{k=1}^{min(a,b)-1} (a-k)(b-k)."""
    m = min(a, b) - 1
    return 4.0 * S_bilinear(m, a, b) / (a * b)


def M_bidir_3(n: int, L: int) -> float:
    """M(n, n, L) = 8/(n^2 L) * Sum_{k=1}^{min(n,L)-1} (n-k)^2 (L-k)."""
    m = min(n, L) - 1
    return 8.0 * S_cubic_n2L(m, n, L) / (n * n * L)


def M_back_1(T: int, a: int) -> float:
    """M_T(T; a) = 2/a * Sum_{k=1}^{min(T-1, a-1)} (a - k)."""
    m = min(T - 1, a - 1)
    return 2.0 * S_linear(m, a) / a


def M_back_2(T: int, a: int, b: int) -> float:
    """M_T(T; a, b) = 4/(ab) * Sum_{k=1}^{min(T-1, a-1, b-1)} (a - k)(b - k)."""
    m = min(T - 1, a - 1, b - 1)
    return 4.0 * S_bilinear(m, a, b) / (a * b)


def M_back_3(T: int, n: int, L: int) -> float:
    """M_T(T; n, n, L) = 8/(n^2 L) * Sum_{k=1}^{min(T-1, n-1, L-1)} (n-k)^2 (L-k)."""
    m = min(T - 1, n - 1, L - 1)
    return 8.0 * S_cubic_n2L(m, n, L) / (n * n * L)


def N_bidir(a: int, b: int) -> float:
    """Bidirectional Knight pair term N(a, b)."""
    return (
        4.0
        * (max(0, a - 2) * max(0, b - 1) + max(0, a - 1) * max(0, b - 2))
        / (a * b)
    )


def N_back(T: int, a: int) -> float:
    """Backward-turn Knight pair term N_T(T; a), valid for all T >= 1."""
    term_dt2 = (2.0 * max(0, a - 1) / a) if T >= 3 else 0.0
    term_dt1 = (2.0 * max(0, a - 2) / a) if T >= 2 else 0.0
    return term_dt2 + term_dt1


def hyperbox_closed_form(T: int, L: int, n: int = 8) -> Dict[str, float]:
    """Exact Faulhaber closed-form empty-board mobilities on the 4D hyperbox."""
    if T < 1 or L < 1 or n < 2:
        raise ValueError(f"Invalid parameters T={T}, L={L}, n={n}")

    R = 2.0 * (n - 1) + (T - 1) + (L - 1)
    B = M_bidir_2(n, n) + 2.0 * M_bidir_2(n, L) + 2.0 * M_back_1(T, n) + M_back_1(T, L)
    U = M_bidir_3(n, L) + M_back_2(T, n, n) + 2.0 * M_back_2(T, n, L)
    D = M_back_3(T, n, L)
    Pr = R + B
    Q = R + B + U + D

    t_factor = 2 if T >= 2 else 1
    K = (((3 * n - 2) ** 2) * t_factor * (3 * L - 2)) / (n * n * L) - 1.0

    N = N_bidir(n, n) + 2.0 * N_bidir(n, L) + 2.0 * N_back(T, n) + N_back(T, L)

    # Pawn & Brawn (White and Black are identical on the hyperbox)
    j_tl = (L - 1) / L
    j_diag_back = ((L - 1) / L) if T >= 2 else 0.0
    j_back = 1.0 if T >= 2 else 0.0
    spatial_cap = 2.0 * (n - 1) / n

    P_cap = spatial_cap + j_diag_back
    P_step = 1.0 + j_tl
    P_all = P_step + P_cap

    Br_cap = spatial_cap + j_diag_back + (1.0 + spatial_cap) * j_tl + j_back
    Br_all = P_step + Br_cap

    return {
        "P_W_cap": P_cap,
        "P_B_cap": P_cap,
        "P_W_step": P_step,
        "P_W_all": P_all,
        "Br_W_cap": Br_cap,
        "Br_B_cap": Br_cap,
        "Br_W_all": Br_all,
        "R": R,
        "N": N,
        "B": B,
        "U": U,
        "D": D,
        "Pr": Pr,
        "K": K,
        "Q": Q,
    }


# ---------------------------------------------------------------------------
# One-sided staircase closed form (timeline l in 0..L-1, s_l = 1 + l*d, e_l = T)
# ---------------------------------------------------------------------------

def one_sided_staircase_closed_form(T: int, L: int, d: int, n: int = 8) -> Dict[str, float]:
    """Exact closed-form mobilities on the one-sided staircase s_l = 1 + l*d."""
    if T < 1 + (L - 1) * d or L < 1 or d < 0:
        raise ValueError(f"Invalid one-sided staircase parameters T={T}, L={L}, d={d}")

    lengths = [T - l_idx * d for l_idx in range(L)]

    R = 2.0 * (n - 1) + (L - 1) + (T - 1) - (L - 1) * d / 2.0

    # Diagonal (-t, -l) toward older timelines, (-t, +l) toward newer timelines
    k_old = [min(l_idx, T - 1) for l_idx in range(L)]
    k_new = [min(L - 1 - l_idx, (lengths[l_idx] - 1) // (d + 1)) for l_idx in range(L)]

    B = (
        M_bidir_2(n, n)
        + 2.0 * M_bidir_2(n, L)
        + (2.0 / L) * sum(M_back_1(nl, n) for nl in lengths)
        + (1.0 / L) * sum(ko + kn for ko, kn in zip(k_old, k_new))
    )

    U = (
        M_bidir_3(n, L)
        + (1.0 / L) * sum(M_back_2(nl, n, n) for nl in lengths)
        + (4.0 / (n * L)) * sum(
            S_linear(min(n - 1, ko), n) + S_linear(min(n - 1, kn), n)
            for ko, kn in zip(k_old, k_new)
        )
    )

    D = (4.0 / (n * n * L)) * sum(
        S_quad(min(n - 1, ko), n) + S_quad(min(n - 1, kn), n)
        for ko, kn in zip(k_old, k_new)
    )

    Pr = R + B
    Q = R + B + U + D

    # Exact counts of timelines existing at turns T-1 and T-2
    L2 = sum(1 for nl in lengths if nl >= 2)
    L3 = sum(1 for nl in lengths if nl >= 3)

    # King: neighbors at t = T-1 exist on (-1, 0) for L2 timelines,
    # (-1, -1) for l >= 1 with l-1 < L2 => min(L-1, L2),
    # (-1, +1) for l+1 < L2 => max(0, L2 - 1).
    c1 = L2 + min(L - 1, L2) + max(0, L2 - 1)
    K = (((3 * n - 2) ** 2) * ((3 * L - 2) + c1)) / (n * n * L) - 1.0

    # Knight: exact backward-turn contributions
    # Mixed (t, x) and (t, y): dt=-2 needs nl>=3 (L3 timelines), dt=-1 needs nl>=2 (L2 timelines)
    n_tx_ty = (2.0 / L) * (
        (2.0 * (n - 1) / n) * L3 + (2.0 * (n - 2) / n) * L2
    )
    # Pure (t, l): (-2, -1), (-2, +1), (-1, -2), (-1, +2)
    n_tl = (
        min(L - 1, L3)           # (-2, -1): landing l' = l-1 < L3 and l >= 1
        + max(0, L3 - 1)         # (-2, +1): landing l' = l+1 < L3 and l >= 0
        + min(max(0, L - 2), L2) # (-1, -2): landing l' = l-2 < L2 and l >= 2
        + max(0, L2 - 2)         # (-1, +2): landing l' = l+2 < L2 and l >= 0
    ) / L
    N = N_bidir(n, n) + 2.0 * N_bidir(n, L) + n_tx_ty + n_tl

    # Pawns & Brawns: note White (fl = -1) advances toward OLDER timelines (longer),
    # Black (fl = +1) advances toward NEWER timelines (shorter)!
    j_tl_w = (L - 1) / L
    j_tl_b = (L - 1) / L
    j_back_tl_w = min(L - 1, L2) / L        # (-1, -1): lands on older timeline at T-1
    j_back_tl_b = max(0, L2 - 1) / L        # (-1, +1): lands on newer timeline at T-1
    j_back = L2 / L
    spatial_cap = 2.0 * (n - 1) / n

    P_W_cap = spatial_cap + j_back_tl_w
    P_B_cap = spatial_cap + j_back_tl_b
    P_W_step = 1.0 + j_tl_w
    P_W_all = P_W_step + P_W_cap

    Br_W_cap = spatial_cap + j_back_tl_w + (1.0 + spatial_cap) * j_tl_w + j_back
    Br_B_cap = spatial_cap + j_back_tl_b + (1.0 + spatial_cap) * j_tl_b + j_back
    Br_W_all = P_W_step + Br_W_cap

    return {
        "P_W_cap": P_W_cap,
        "P_B_cap": P_B_cap,
        "P_W_step": P_W_step,
        "P_W_all": P_W_all,
        "Br_W_cap": Br_W_cap,
        "Br_B_cap": Br_B_cap,
        "Br_W_all": Br_W_all,
        "R": R,
        "N": N,
        "B": B,
        "U": U,
        "D": D,
        "Pr": Pr,
        "K": K,
        "Q": Q,
    }


# ---------------------------------------------------------------------------
# Symmetric two-sided staircase (l in -m..m, L = 2m+1, s_l = 1 + |l|*d, e_l = T)
# ---------------------------------------------------------------------------

def _two_sided_diag_limit(l_idx: int, dl: int, T: int, m: int, d: int) -> int:
    """Exact closed-form diagonal step limit along (-1, dl) from (T, l_idx)
    on the symmetric two-sided staircase s_l = 1 + |l|*d, l in {-m, ..., m}.

    By reflection symmetry, reduce to dl = +1 via l_eff = dl * l_idx.
    After k steps to (T - k, l_eff + k), existence requires:
      (1) l_eff + k <= m  =>  k <= m - l_eff
      (2) T - k >= 1 + |l_eff + k| * d.
    Since l_eff + k may cross 0 (changing sign of |l_eff + k|):
      - When l_eff + k <= 0 (climbing down toward origin):
        T - k >= 1 - (l_eff + k)*d  <=>  k*(1 - d) <= T - 1 + l_eff*d.
        Because T - 1 >= m*d >= -l_eff*d, when d >= 1 this ALWAYS holds on the
        approaching side! When d = 0, it gives k <= T - 1.
      - When l_eff + k >= 0 (climbing up away from origin):
        T - k >= 1 + (l_eff + k)*d  <=>  k*(d + 1) <= T - 1 - l_eff*d.
    """
    l_eff = dl * l_idx
    bound_edge = m - l_eff
    bound_time = T - 1
    if d == 0:
        return min(bound_edge, bound_time)

    # On the outward side (l_eff + k >= 0), k <= floor((T - 1 - l_eff*d) / (d + 1)).
    # On the inward side (l_eff + k < 0, possible only if l_eff < 0), since d >= 1:
    # (1 - d) <= 0 and T - 1 + l_eff*d >= (m + l_eff)*d >= 0, so the inward side
    # never restricts k before k reaches -l_eff (where l_eff + k = 0)!
    # Once k >= -l_eff, the outward inequality applies and gives:
    # k <= floor((T - 1 - l_eff*d) / (d + 1)), which is ALWAYS >= -l_eff because
    # T - 1 - l_eff*d >= m*d - l_eff*d >= -l_eff*(d + 1) when T - 1 >= m*d and -l_eff <= m?
    # Wait: check carefully! At k = -l_eff, T - k >= 1 requires T + l_eff >= 1,
    # which always holds since T >= 1 + m*d >= 1 + m >= 1 - l_eff (for d >= 1).
    # Therefore k = -l_eff is ALWAYS valid, and for k >= -l_eff the exact bound is
    # floor((T - 1 - l_eff*d) / (d + 1))!
    bound_stair = (T - 1 - l_eff * d) // (d + 1)
    return min(bound_edge, bound_time, bound_stair)


def two_sided_staircase_closed_form(T: int, m: int, d: int, n: int = 8) -> Dict[str, float]:
    """Exact closed-form mobilities on the symmetric two-sided staircase
    l in {-m, ..., m} (L = 2m + 1), s_l = 1 + |l|*d, e_l = T."""
    if T < 1 + m * d or m < 0 or d < 0:
        raise ValueError(f"Invalid two-sided staircase parameters T={T}, m={m}, d={d}")

    L = 2 * m + 1
    ls = list(range(-m, m + 1))
    lengths = [T - abs(l_idx) * d for l_idx in ls]

    # Exact average backward turn steps: (T - 1) - (L^2 - 1)/(4L) * d
    R = 2.0 * (n - 1) + (L - 1) + (T - 1) - ((L * L - 1) / (4.0 * L)) * d

    k_plus = [_two_sided_diag_limit(l_idx, +1, T, m, d) for l_idx in ls]
    k_minus = [_two_sided_diag_limit(l_idx, -1, T, m, d) for l_idx in ls]

    B = (
        M_bidir_2(n, n)
        + 2.0 * M_bidir_2(n, L)
        + (2.0 / L) * sum(M_back_1(nl, n) for nl in lengths)
        + (1.0 / L) * sum(kp + km for kp, km in zip(k_plus, k_minus))
    )

    U = (
        M_bidir_3(n, L)
        + (1.0 / L) * sum(M_back_2(nl, n, n) for nl in lengths)
        + (4.0 / (n * L)) * sum(
            S_linear(min(n - 1, kp), n) + S_linear(min(n - 1, km), n)
            for kp, km in zip(k_plus, k_minus)
        )
    )

    D = (4.0 / (n * n * L)) * sum(
        S_quad(min(n - 1, kp), n) + S_quad(min(n - 1, km), n)
        for kp, km in zip(k_plus, k_minus)
    )

    Pr = R + B
    Q = R + B + U + D

    # Half-width of timelines surviving at T-1 (m2) and T-2 (m3):
    # |l| <= r where T - |l|*d >= 2 (or 3)
    if T < 2:
        m2 = -1
    elif d == 0:
        m2 = m
    else:
        m2 = min(m, (T - 2) // d)

    if T < 3:
        m3 = -1
    elif d == 0:
        m3 = m
    else:
        m3 = min(m, (T - 3) // d)

    L2 = (2 * m2 + 1) if m2 >= 0 else 0
    L3 = (2 * m3 + 1) if m3 >= 0 else 0

    def _shift_hits(radius_target: int, delta: int) -> int:
        """Count l in [-m, m] such that l + delta in [-radius_target, radius_target]."""
        if radius_target < 0:
            return 0
        lo = max(-m, -radius_target - delta)
        hi = min(m, radius_target - delta)
        return max(0, hi - lo + 1)

    # King: (-1, 0), (-1, -1), (-1, +1)
    c1 = L2 + _shift_hits(m2, -1) + _shift_hits(m2, +1)
    K = (((3 * n - 2) ** 2) * ((3 * L - 2) + c1)) / (n * n * L) - 1.0

    # Knight:
    n_tx_ty = (2.0 / L) * (
        (2.0 * (n - 1) / n) * L3 + (2.0 * (n - 2) / n) * L2
    )
    n_tl = (
        _shift_hits(m3, -1)
        + _shift_hits(m3, +1)
        + _shift_hits(m2, -2)
        + _shift_hits(m2, +2)
    ) / L
    N = N_bidir(n, n) + 2.0 * N_bidir(n, L) + n_tx_ty + n_tl

    # Pawns & Brawns (perfect White/Black symmetry!)
    j_tl = (L - 1) / L
    j_back_tl = _shift_hits(m2, -1) / L  # equals _shift_hits(m2, +1) / L by symmetry
    j_back = L2 / L
    spatial_cap = 2.0 * (n - 1) / n

    P_cap = spatial_cap + j_back_tl
    P_step = 1.0 + j_tl
    P_all = P_step + P_cap

    Br_cap = spatial_cap + j_back_tl + (1.0 + spatial_cap) * j_tl + j_back
    Br_all = P_step + Br_cap

    return {
        "P_W_cap": P_cap,
        "P_B_cap": P_cap,
        "P_W_step": P_step,
        "P_W_all": P_all,
        "Br_W_cap": Br_cap,
        "Br_B_cap": Br_cap,
        "Br_W_all": Br_all,
        "R": R,
        "N": N,
        "B": B,
        "U": U,
        "D": D,
        "Pr": Pr,
        "K": K,
        "Q": Q,
    }


# ---------------------------------------------------------------------------
# Exact asymptotic limits on aligned-tip hyperbox as T, L -> infinity (fixed n)
# ---------------------------------------------------------------------------

def asymptotic_limits_aligned(n: int = 8) -> Dict[str, str]:
    """Exact large-(T, L) asymptotic forms (for T >= L >= n) on aligned-tip hyperboxes."""
    s1 = S_linear(n - 1, n)           # n(n-1)/2; 28 for n=8
    s2 = S_quad(n - 1, n)             # n(n-1)(2n-1)/6; 140 for n=8
    # Sum_{k=1}^{n-1} k*(n-k) = n*s1 - s2; 84 for n=8
    c_11 = n * s1 - s2
    # Sum_{k=1}^{n-1} k*(n-k)^2 = n^2*s1 - 2n*s2 + sum_k3(n-1); 336 for n=8
    c_21 = n * n * s1 - 2 * n * s2 + sum_k3(n - 1)

    b_const = (4 * s2) / (n * n) + (8 * s1) / n + (4 * s1) / n - 1.0  # 49.75 for n=8
    u_const = (8 * s2) / (n * n) + (4 * s2) / (n * n) + (8 * s1) / n  # 54.25 for n=8
    d_const = (8 * s2) / (n * n)                                      # 17.50 for n=8
    k_const = (6 * (3 * n - 2) ** 2) / (n * n) - 1.0                  # 44.375 for n=8
    n_const = (
        8 * (n - 1) * (n - 2) / (n * n)
        + 8 * (2 * n - 3) / n
        + 4 * (2 * n - 3) / n
        + 4.0
    )                                                                  # 28.75 for n=8
    p_cap_lim = 2 * (n - 1) / n + 1.0                                  # 2.75 for n=8
    br_cap_lim = 2 * (n - 1) / n + 1.0 + (1.0 + 2 * (n - 1) / n) + 1.0 # 6.50 for n=8

    return {
        "P_cap": f"{p_cap_lim:.4f} (O(1), saturates)",
        "Br_cap": f"{br_cap_lim:.4f} (O(1), saturates)",
        "D": f"{d_const:.4f} - {8 * c_21 / (n * n):.4f}/L (O(1), saturates)",
        "N": f"{n_const:.4f} - {8 * (3 * n - 4) / n + 6:.4f}/L (O(1), saturates)",
        "K": f"{k_const:.4f} - {4 * (3 * n - 2) ** 2 / (n * n):.4f}/L (O(1), saturates)",
        "U": f"{u_const:.4f} - {(8 * c_21 / (n * n) + 8 * c_11 / n):.4f}/L (O(1), saturates)",
        "R": f"T + L + {2 * (n - 1) - 2} (Theta(T + L), unbounded)",
        "B": f"L + {b_const:.4f} - {8 * c_11 / n:.4f}/L for T >= L (Theta(min(T, L)), unbounded)",
        "Pr": f"T + 2L + {2 * (n - 1) - 2 + b_const:.4f} - {8 * c_11 / n:.4f}/L (Theta(T + L), unbounded)",
        "Q": f"T + 2L + {2 * (n - 1) - 2 + b_const + u_const + d_const:.4f} - {(8 * c_11 / n + 16 * c_21 / (n * n) + 8 * c_11 / n):.4f}/L (Theta(T + L), unbounded)",
    }
