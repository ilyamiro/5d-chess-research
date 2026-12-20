"""General ragged 4D polycube representation, exact spatial-multiverse
separation formulas, and deterministic brute-force enumeration oracles.

Coordinate convention (matching Kairos / 5D Chess notation):
- Spatial coordinates: x in {0, ..., n-1} (file), y in {0, ..., n-1} (rank).
  White advances along +y; Black advances along -y.
- Multiverse coordinates: full turn t in Z, timeline l in Z.
  l = 0 is the origin timeline; l > 0 are White-created branches; l < 0 are
  Black-created branches.
  White Pawns/Brawns advance toward Black's timelines (fl = -1);
  Black Pawns/Brawns advance toward White's timelines (fl = +1).
"""

from __future__ import annotations

from dataclasses import dataclass
from itertools import product
from typing import Dict, FrozenSet, Iterable, Mapping, Sequence, Set, Tuple

BoardCoord = Tuple[int, int]          # (t, l)
SquareCoord = Tuple[int, int, int, int]  # (x, y, t, l)
Offset2D = Tuple[int, int]
Offset4D = Tuple[int, int, int, int]

# All 80 unit directions in {-1, 0, 1}^4 \ {0}, partitioned by degree m = ||d||_1
ALL_DIRS_4D: Tuple[Offset4D, ...] = tuple(
    d for d in product((-1, 0, 1), repeat=4) if d != (0, 0, 0, 0)
)
DIRS_BY_DEGREE: Dict[int, Tuple[Offset4D, ...]] = {
    m: tuple(d for d in ALL_DIRS_4D if sum(abs(c) for c in d) == m)
    for m in (1, 2, 3, 4)
}

# All 48 4D Knight jumps: +-2 on one axis, +-1 on a distinct axis
KNIGHT_JUMPS_4D: Tuple[Offset4D, ...] = tuple(
    d
    for d in product((-2, -1, 0, 1, 2), repeat=4)
    if sorted(abs(c) for c in d) == [0, 0, 1, 2]
)

# Sliding piece direction sets
SLIDER_DEGREES: Dict[str, Tuple[int, ...]] = {
    "R": (1,),
    "B": (2,),
    "U": (3,),
    "D": (4,),
    "Pr": (1, 2),
    "Q": (1, 2, 3, 4),
}

# Multiverse unit offsets
MV_UNIT_DIRS: Tuple[Offset2D, ...] = tuple(
    d for d in product((-1, 0, 1), repeat=2) if d != (0, 0)
)
MV_ORTHO_1: Tuple[Offset2D, ...] = ((-1, 0), (1, 0), (0, -1), (0, 1))
MV_ORTHO_2: Tuple[Offset2D, ...] = ((-2, 0), (2, 0), (0, -2), (0, 2))
MV_KNIGHT_PURE: Tuple[Offset2D, ...] = tuple(
    (dt, dl)
    for dt, dl in product((-2, -1, 1, 2), repeat=2)
    if abs(dt) + abs(dl) == 3
)


@dataclass(frozen=True)
class MultiversePolycube:
    """Arbitrary ragged 4D polycube S of n x n boards with playable frontier F_play."""

    boards: FrozenSet[BoardCoord]
    frontier: FrozenSet[BoardCoord]
    n: int = 8

    def __post_init__(self) -> None:
        if self.n < 2:
            raise ValueError(f"Board dimension n must be >= 2, got {self.n}")
        if not self.boards:
            raise ValueError("Polycube must contain at least one board")
        if not self.frontier:
            raise ValueError("Playable frontier must contain at least one board")
        if not self.frontier.issubset(self.boards):
            missing = self.frontier - self.boards
            raise ValueError(f"Frontier contains boards not in S: {missing}")

    @classmethod
    def from_intervals(
        cls,
        intervals: Mapping[int, Tuple[int, int]],
        frontier: Iterable[BoardCoord] | None = None,
        active_only: bool = False,
        n: int = 8,
    ) -> "MultiversePolycube":
        """Construct a polycube from {l: (s_l, e_l)} inclusive full-turn intervals.

        If `frontier` is omitted:
          - when `active_only=False`, uses all tip boards {(e_l, l)}.
          - when `active_only=True`, applies the 5D Chess active-timeline rule:
            given L_W = max(0, max_l) White-created timelines and
            L_B = max(0, -min_l) Black-created timelines, active timelines satisfy
            -(L_W + 1) <= l <= L_B + 1.
        """
        boards: Set[BoardCoord] = set()
        tips: Dict[int, BoardCoord] = {}
        for l_idx, (s_l, e_l) in intervals.items():
            if e_l < s_l:
                raise ValueError(f"Invalid interval [{s_l}, {e_l}] for timeline {l_idx}")
            for t_idx in range(s_l, e_l + 1):
                boards.add((t_idx, l_idx))
            tips[l_idx] = (e_l, l_idx)

        if frontier is not None:
            f_set = frozenset(frontier)
        elif active_only:
            l_w = max((l for l in intervals if l > 0), default=0)
            l_b = max((-l for l in intervals if l < 0), default=0)
            lo = -(l_w + 1)
            hi = l_b + 1
            f_set = frozenset(b for l_idx, b in tips.items() if lo <= l_idx <= hi)
        else:
            f_set = frozenset(tips.values())

        return cls(boards=frozenset(boards), frontier=f_set, n=n)

    @property
    def num_boards(self) -> int:
        return len(self.boards)

    @property
    def num_frontier(self) -> int:
        return len(self.frontier)

    @property
    def total_squares(self) -> int:
        return self.n * self.n * self.num_boards

    def ray_steps(self, origin: BoardCoord, mu: Offset2D) -> int:
        """Maximum unobstructed multiverse steps K_mu(t_0, l_0) along mu = (dt, dl)."""
        dt, dl = mu
        if dt == 0 and dl == 0:
            return 0
        t, l = origin
        k = 0
        while (t + (k + 1) * dt, l + (k + 1) * dl) in self.boards:
            k += 1
        return k

    def ray_counts(self, mu: Offset2D) -> Dict[int, int]:
        """Return {k: W_mu(k; F_play, S)} for all k >= 1 with W_mu(k) > 0."""
        counts: Dict[int, int] = {}
        for b in self.frontier:
            k_max = self.ray_steps(b, mu)
            for k in range(1, k_max + 1):
                counts[k] = counts.get(k, 0) + 1
        return counts

    def jump_fraction(self, mu: Offset2D) -> float:
        """Fraction J_mu of frontier boards (t_0, l_0) with (t_0 + dt, l_0 + dl) in S."""
        dt, dl = mu
        hits = sum(1 for (t, l) in self.frontier if (t + dt, l + dl) in self.boards)
        return hits / self.num_frontier

    def mean_ray_length(self, mu: Offset2D) -> float:
        """Average unobstructed multiverse ray length along mu across F_play."""
        return sum(self.ray_steps(b, mu) for b in self.frontier) / self.num_frontier

    def double_step_fraction(self, mu: Offset2D) -> float:
        """Fraction of frontier boards where BOTH 1*mu and 2*mu lie in S (unmoved Pawn/Brawn)."""
        dt, dl = mu
        hits = sum(
            1
            for (t, l) in self.frontier
            if (t + dt, l + dl) in self.boards and (t + 2 * dt, l + 2 * dl) in self.boards
        )
        return hits / self.num_frontier


# ---------------------------------------------------------------------------
# Standard parameterized geometry constructors
# ---------------------------------------------------------------------------

def hyperbox(T: int, L: int, n: int = 8) -> MultiversePolycube:
    """Complete 4D hyperbox of L timelines running from turn 1 to T, frontier at t = T."""
    if T < 1 or L < 1:
        raise ValueError(f"Hyperbox requires T >= 1, L >= 1; got T={T}, L={L}")
    intervals = {l_idx: (1, T) for l_idx in range(L)}
    return MultiversePolycube.from_intervals(intervals, n=n)


def one_sided_staircase(T: int, L: int, d: int, n: int = 8) -> MultiversePolycube:
    """One-sided staircase: timeline l in {0, ..., L-1} spans [1 + l*d, T]."""
    if T < 1 or L < 1 or d < 0:
        raise ValueError(f"Invalid staircase parameters T={T}, L={L}, d={d}")
    if T < 1 + (L - 1) * d:
        raise ValueError(f"Need T >= 1 + (L-1)*d = {1 + (L - 1) * d}, got T={T}")
    intervals = {l_idx: (1 + l_idx * d, T) for l_idx in range(L)}
    return MultiversePolycube.from_intervals(intervals, n=n)


def two_sided_staircase(T: int, m: int, d: int, n: int = 8) -> MultiversePolycube:
    """Symmetric two-sided staircase: l in {-m, ..., m} (L = 2m+1), s_l = 1 + |l|*d, e_l = T."""
    if T < 1 or m < 0 or d < 0:
        raise ValueError(f"Invalid two-sided staircase parameters T={T}, m={m}, d={d}")
    if T < 1 + m * d:
        raise ValueError(f"Need T >= 1 + m*d = {1 + m * d}, got T={T}")
    intervals = {l_idx: (1 + abs(l_idx) * d, T) for l_idx in range(-m, m + 1)}
    return MultiversePolycube.from_intervals(intervals, n=n)


def staggered_tips(
    intervals: Mapping[int, Tuple[int, int]],
    active_only: bool = False,
    n: int = 8,
) -> MultiversePolycube:
    """Arbitrary ragged polycube with unequal tips (enabling forward time travel dt = +1)."""
    return MultiversePolycube.from_intervals(intervals, active_only=active_only, n=n)


# ---------------------------------------------------------------------------
# Exact spatial-multiverse separation formulas (zero board-level square loops)
# ---------------------------------------------------------------------------

def _spatial_factor(a: int, k: int, n: int) -> int:
    """B_a(k): valid starting squares on an n x n board for step k along a spatial axes."""
    if a == 0:
        return n * n
    if k >= n:
        return 0
    return ((n - k) ** a) * (n ** (2 - a))


def slider_mobility(poly: MultiversePolycube, degrees: Sequence[int]) -> float:
    """Exact spatial-multiverse separation formula M(D; F_play, S) for any sliding piece."""
    n = poly.n
    denom = n * n * poly.num_frontier
    total = 0

    for deg in degrees:
        for dx, dy, dt, dl in DIRS_BY_DEGREE[deg]:
            a = abs(dx) + abs(dy)
            mu = (dt, dl)
            if mu == (0, 0):
                # Purely spatial ray: exists on every frontier board
                for k in range(1, n):
                    total += _spatial_factor(a, k, n) * poly.num_frontier
            else:
                for k, w_k in poly.ray_counts(mu).items():
                    b_val = _spatial_factor(a, k, n)
                    if b_val == 0:
                        break
                    total += b_val * w_k

    return total / denom


def king_mobility(poly: MultiversePolycube) -> float:
    """Exact mobility for King / Common King on any ragged polycube."""
    n = poly.n
    per_board = ((3 * n - 2) ** 2) / (n * n)
    neighbor_sum = sum(poly.jump_fraction(mu) for mu in MV_UNIT_DIRS)
    return per_board * (1.0 + neighbor_sum) - 1.0


def knight_mobility(poly: MultiversePolycube) -> float:
    """Exact mobility for 4D Knight (leaps over missing boards) on any ragged polycube."""
    n = poly.n
    spatial_2d = 8.0 * (n - 1) * (n - 2) / (n * n)
    mixed_step1 = (4.0 * (n - 2) / n) * sum(poly.jump_fraction(mu) for mu in MV_ORTHO_1)
    mixed_step2 = (4.0 * (n - 1) / n) * sum(poly.jump_fraction(mu) for mu in MV_ORTHO_2)
    pure_mv = sum(poly.jump_fraction(mu) for mu in MV_KNIGHT_PURE)
    return spatial_2d + mixed_step1 + mixed_step2 + pure_mv


def pawn_mobility(
    poly: MultiversePolycube,
    color: str = "W",
    mode: str = "capture",
    playable_ranks_only: bool = True,
) -> float:
    """Exact 5D Pawn empty-board mobility on any ragged polycube.

    Parameters
    ----------
    color : "W" (fy = +1, fl = -1) or "B" (fy = -1, fl = +1)
    mode :
        - "capture": 4 attack/capture squares (2 spatial + 2 multiverse).
        - "step": 2 non-capturing single steps (1 spatial + 1 multiverse).
        - "all": union of single non-capturing steps and capture squares (6 directions).
        - "step_unmoved": non-capturing steps including initial 2-step bonus (averaged over
          home rank / unmoved state: spatial +1, multiverse +double_step_fraction).
    playable_ranks_only :
        - True (default): average over non-promotion ranks (y in {1, ..., n-2} for standard
          playable pawn ranks; identical to y in {0, ..., n-2}), matching the classic 2D
          value 1.75 for Pawn captures on an 8x8 board.
        - False: average over all n^2 squares including promotion rank (scales spatial
          terms by (n-1)/n, giving 1.53125 in 2D).
    """
    if color not in ("W", "B"):
        raise ValueError(f"color must be 'W' or 'B', got {color!r}")
    fl = -1 if color == "W" else 1
    n = poly.n
    rank_factor = 1.0 if playable_ranks_only else (n - 1) / n

    spatial_step = 1.0 * rank_factor
    spatial_cap = (2.0 * (n - 1) / n) * rank_factor
    mv_step = poly.jump_fraction((0, fl))
    mv_cap = poly.jump_fraction((-1, fl)) + poly.jump_fraction((1, fl))

    if mode == "capture":
        return spatial_cap + mv_cap
    if mode == "step":
        return spatial_step + mv_step
    if mode == "all":
        return spatial_step + spatial_cap + mv_step + mv_cap
    if mode == "step_unmoved":
        # From home rank y=1 (White) or y=n-2 (Black), spatial double-step is always valid for n>=4
        spatial_double = 1.0 if (playable_ranks_only and n >= 4) else (max(0, n - 2) / n)
        mv_double = poly.double_step_fraction((0, fl))
        return spatial_step + spatial_double + mv_step + mv_double
    raise ValueError(f"Unknown pawn mode: {mode!r}")


def brawn_mobility(
    poly: MultiversePolycube,
    color: str = "W",
    mode: str = "capture",
    playable_ranks_only: bool = True,
) -> float:
    """Exact 5D Brawn empty-board mobility (verified against Kairos & ftxi).

    Non-capturing (2 directions): (0, fy, 0, 0), (0, 0, 0, fl).
    Captures (8 directions):
      - Spatial diagonals (2): (+-1, fy, 0, 0)
      - Multiverse diagonals (2): (0, 0, +-1, fl)
      - Forward rank + forward timeline (1): (0, fy, 0, fl)
      - Sideways file + forward timeline (2): (+-1, 0, 0, fl)
      - Forward rank + backward turn (1): (0, fy, -1, 0)
    """
    if color not in ("W", "B"):
        raise ValueError(f"color must be 'W' or 'B', got {color!r}")
    fl = -1 if color == "W" else 1
    n = poly.n
    rank_factor = 1.0 if playable_ranks_only else (n - 1) / n

    spatial_step = 1.0 * rank_factor
    mv_step = poly.jump_fraction((0, fl))

    spatial_cap = (2.0 * (n - 1) / n) * rank_factor
    mv_cap = poly.jump_fraction((-1, fl)) + poly.jump_fraction((1, fl))
    mixed_rank_tl = rank_factor * poly.jump_fraction((0, fl))
    mixed_file_tl = (2.0 * (n - 1) / n) * poly.jump_fraction((0, fl))
    mixed_rank_back = rank_factor * poly.jump_fraction((-1, 0))

    total_cap = spatial_cap + mv_cap + mixed_rank_tl + mixed_file_tl + mixed_rank_back

    if mode == "capture":
        return total_cap
    if mode == "step":
        return spatial_step + mv_step
    if mode == "all":
        return spatial_step + mv_step + total_cap
    raise ValueError(f"Unknown brawn mode: {mode!r}")


def analytical_mobility(poly: MultiversePolycube, piece: str) -> float:
    """Exact analytical empty-board average mobility for any standard or variant 5D piece."""
    if piece in SLIDER_DEGREES:
        return slider_mobility(poly, SLIDER_DEGREES[piece])
    if piece in ("K", "CK"):
        return king_mobility(poly)
    if piece == "N":
        return knight_mobility(poly)
    if piece == "P_W_cap":
        return pawn_mobility(poly, color="W", mode="capture")
    if piece == "P_B_cap":
        return pawn_mobility(poly, color="B", mode="capture")
    if piece == "P_W_step":
        return pawn_mobility(poly, color="W", mode="step")
    if piece == "P_B_step":
        return pawn_mobility(poly, color="B", mode="step")
    if piece == "P_W_all":
        return pawn_mobility(poly, color="W", mode="all")
    if piece == "P_B_all":
        return pawn_mobility(poly, color="B", mode="all")
    if piece == "Br_W_cap":
        return brawn_mobility(poly, color="W", mode="capture")
    if piece == "Br_B_cap":
        return brawn_mobility(poly, color="B", mode="capture")
    if piece == "Br_W_all":
        return brawn_mobility(poly, color="W", mode="all")
    if piece == "Br_B_all":
        return brawn_mobility(poly, color="B", mode="all")
    raise ValueError(f"Unknown piece identifier: {piece!r}")


ALL_PIECE_KEYS: Tuple[str, ...] = (
    "P_W_cap",
    "P_B_cap",
    "P_W_step",
    "P_W_all",
    "Br_W_cap",
    "Br_B_cap",
    "Br_W_all",
    "R",
    "N",
    "B",
    "U",
    "D",
    "Pr",
    "K",
    "Q",
)


def analytical_all_pieces(poly: MultiversePolycube) -> Dict[str, float]:
    """Compute exact analytical empty-board mobility for every tracked piece."""
    return {p: analytical_mobility(poly, p) for p in ALL_PIECE_KEYS}


# ---------------------------------------------------------------------------
# Independent brute-force square-by-square oracle for pytest verification
# ---------------------------------------------------------------------------

def brute_force_mobility(
    poly: MultiversePolycube,
    piece: str,
    playable_ranks_only: bool = True,
) -> float:
    """Explicitly enumerate every starting square (x, y, t, l) in F_play and count
    every reachable empty-board destination square in S."""
    n = poly.n
    boards = poly.boards
    frontier = poly.frontier

    if piece in SLIDER_DEGREES:
        dirs = tuple(d for deg in SLIDER_DEGREES[piece] for d in DIRS_BY_DEGREE[deg])
        total = 0
        count = 0
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in range(n):
                    count += 1
                    for dx, dy, dt, dl in dirs:
                        k = 1
                        while True:
                            x, y, t, l = x0 + k * dx, y0 + k * dy, t0 + k * dt, l0 + k * dl
                            if 0 <= x < n and 0 <= y < n and (t, l) in boards:
                                total += 1
                                k += 1
                            else:
                                break
        return total / count

    if piece in ("K", "CK"):
        total = 0
        count = 0
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in range(n):
                    count += 1
                    for dx, dy, dt, dl in ALL_DIRS_4D:
                        x, y, t, l = x0 + dx, y0 + dy, t0 + dt, l0 + dl
                        if 0 <= x < n and 0 <= y < n and (t, l) in boards:
                            total += 1
        return total / count

    if piece == "N":
        total = 0
        count = 0
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in range(n):
                    count += 1
                    for dx, dy, dt, dl in KNIGHT_JUMPS_4D:
                        x, y, t, l = x0 + dx, y0 + dy, t0 + dt, l0 + dl
                        if 0 <= x < n and 0 <= y < n and (t, l) in boards:
                            total += 1
        return total / count

    if piece.startswith("P_") or piece.startswith("Br_"):
        kind, color, mode = piece.split("_")
        fy = 1 if color == "W" else -1
        fl = -1 if color == "W" else 1
        if playable_ranks_only:
            # Playable non-promotion, non-home-back ranks (ranks 1..n-2)
            ranks = range(1, n - 1) if n >= 3 else range(0, n - 1)
        else:
            ranks = range(n)

        step_dirs: Tuple[Offset4D, ...] = ((0, fy, 0, 0), (0, 0, 0, fl))
        if kind == "P":
            cap_dirs: Tuple[Offset4D, ...] = (
                (-1, fy, 0, 0),
                (1, fy, 0, 0),
                (0, 0, -1, fl),
                (0, 0, 1, fl),
            )
        else:
            cap_dirs = (
                (-1, fy, 0, 0),
                (1, fy, 0, 0),
                (0, 0, -1, fl),
                (0, 0, 1, fl),
                (0, fy, 0, fl),
                (-1, 0, 0, fl),
                (1, 0, 0, fl),
                (0, fy, -1, 0),
            )

        if mode == "step":
            dirs = step_dirs
        elif mode == "capture" or mode == "cap":
            dirs = cap_dirs
        elif mode == "all":
            dirs = step_dirs + cap_dirs
        else:
            raise ValueError(f"Unsupported brute-force pawn/brawn mode: {mode}")

        total = 0
        count = 0
        for t0, l0 in frontier:
            for x0 in range(n):
                for y0 in ranks:
                    count += 1
                    dests = set()
                    for dx, dy, dt, dl in dirs:
                        x, y, t, l = x0 + dx, y0 + dy, t0 + dt, l0 + dl
                        if 0 <= x < n and 0 <= y < n and (t, l) in boards:
                            dests.add((x, y, t, l))
                    total += len(dests)
        return total / count

    raise ValueError(f"Unknown piece identifier: {piece!r}")


def brute_force_all_pieces(poly: MultiversePolycube) -> Dict[str, float]:
    return {p: brute_force_mobility(poly, p) for p in ALL_PIECE_KEYS}
