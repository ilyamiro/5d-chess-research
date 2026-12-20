"""Pure-math 4D mobility and parity analytics for 5D Chess with Multiverse Time Travel."""

from .polycube import (
    MultiversePolycube,
    hyperbox,
    one_sided_staircase,
    two_sided_staircase,
    staggered_tips,
    analytical_mobility,
    analytical_all_pieces,
    brute_force_mobility,
    brute_force_all_pieces,
)
from .closed_forms import (
    hyperbox_closed_form,
    one_sided_staircase_closed_form,
    two_sided_staircase_closed_form,
    asymptotic_limits_aligned,
)
from .parity import (
    static_4d_reachability,
    dynamic_5d_reachability,
    parity_summary,
)
from .strength import (
    feys_strength,
    dimensionless_table,
    self_blocked_mobility,
    rook_knight_critical_q,
)

__all__ = [
    "MultiversePolycube",
    "hyperbox",
    "one_sided_staircase",
    "two_sided_staircase",
    "staggered_tips",
    "analytical_mobility",
    "analytical_all_pieces",
    "brute_force_mobility",
    "brute_force_all_pieces",
    "hyperbox_closed_form",
    "one_sided_staircase_closed_form",
    "two_sided_staircase_closed_form",
    "asymptotic_limits_aligned",
    "static_4d_reachability",
    "dynamic_5d_reachability",
    "parity_summary",
    "feys_strength",
    "dimensionless_table",
    "self_blocked_mobility",
    "rook_knight_critical_q",
]
