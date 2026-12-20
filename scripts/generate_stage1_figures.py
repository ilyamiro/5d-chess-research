"""Generate crisp publication-grade pure-math figures for Stage 1 (Section 3)
and print exact analytical tables used in paper_draft.md."""

from __future__ import annotations

import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from src.analytics import (
    analytical_all_pieces,
    dimensionless_table,
    feys_strength,
    hyperbox,
    hyperbox_closed_form,
    one_sided_staircase,
    rook_knight_critical_q,
    self_blocked_mobility,
    staggered_tips,
    two_sided_staircase,
    two_sided_staircase_closed_form,
)

FIG_DIR = ROOT / "figures"
FIG_DIR.mkdir(exist_ok=True)

# Clean academic typography
plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.fontsize": 8.0,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "figure.dpi": 300,
    "savefig.dpi": 300,
    "savefig.bbox": "tight",
})

# Colorblind-safe Okabe-Ito-inspired academic palette
COLORS = {
    "Q": "#1B4F72",
    "Pr": "#2E86C1",
    "B": "#D35400",
    "U": "#8E44AD",
    "K": "#16A085",
    "N": "#27AE60",
    "R": "#C0392B",
    "D": "#7F8C8D",
    "Br": "#B7950B",
    "P": "#566573",
}


def draw_polycube_panel(
    ax: plt.Axes,
    intervals: dict[int, tuple[int, int]],
    active_tips: set[tuple[int, int]],
    inactive_tips: set[tuple[int, int]],
    title: str,
    show_missing_box: tuple[int, int] | None = None,
    forward_arrow: tuple[tuple[int, int], tuple[int, int]] | None = None,
) -> None:
    ls = sorted(intervals.keys())
    t_min = 1
    t_max = max(e for _, e in intervals.values())

    # Optional bounding-box ghost tiles for missing boards
    if show_missing_box is not None:
        t_lo, t_hi = show_missing_box
        for l_idx in ls:
            s_l, e_l = intervals[l_idx]
            for t_idx in range(t_lo, t_hi + 1):
                if not (s_l <= t_idx <= e_l):
                    rect = patches.Rectangle(
                        (t_idx - 0.42, l_idx - 0.36),
                        0.84,
                        0.72,
                        facecolor="#F4F6F7",
                        edgecolor="#BDC3C7",
                        linestyle="--",
                        linewidth=0.8,
                    )
                    ax.add_patch(rect)

    # Existing boards
    for l_idx in ls:
        s_l, e_l = intervals[l_idx]
        for t_idx in range(s_l, e_l + 1):
            coord = (t_idx, l_idx)
            if coord in active_tips:
                fc, ec, lw = "#2E86C1", "#1B4F72", 1.5
            elif coord in inactive_tips:
                fc, ec, lw = "#F5CBA7", "#CA6F1E", 1.3
            else:
                fc, ec, lw = "#D6EAF8", "#5DADE2", 0.9
            rect = patches.Rectangle(
                (t_idx - 0.42, l_idx - 0.36),
                0.84,
                0.72,
                facecolor=fc,
                edgecolor=ec,
                linewidth=lw,
            )
            ax.add_patch(rect)

    if forward_arrow is not None:
        (t0, l0), (t1, l1) = forward_arrow
        ax.annotate(
            "",
            xy=(t1, l1),
            xytext=(t0, l0),
            arrowprops=dict(
                arrowstyle="-|>,head_width=0.28,head_length=0.45",
                color="#C0392B",
                lw=1.9,
                shrinkA=6,
                shrinkB=6,
            ),
            zorder=5,
        )
        ax.text(
            (t0 + t1) / 2 + 0.58,
            (l0 + l1) / 2 + 0.14,
            r"$\Delta t = +1$",
            color="#C0392B",
            fontsize=8.0,
            fontweight="bold",
            ha="left",
            va="center",
            bbox=dict(boxstyle="round,pad=0.14", fc="white", ec="none", alpha=0.85),
        )

    ax.set_xlim(t_min - 0.7, t_max + 0.7)
    ax.set_ylim(min(ls) - 0.75, max(ls) + 0.75)
    ax.set_xticks(range(t_min, t_max + 1))
    ax.set_yticks(ls)
    ax.set_yticklabels([f"{l:+d}" if l != 0 else "0" for l in ls])
    ax.set_xlabel("Full turn $t$")
    ax.set_ylabel("Timeline $l$")
    ax.set_title(title, pad=8)
    ax.set_aspect("equal", adjustable="box")
    ax.grid(False)


def build_fig3_geometries() -> None:
    fig, axes = plt.subplots(3, 1, figsize=(6.4, 6.6), constrained_layout=True)

    # Panel (a): One-sided staircase (T=7, L=3, d=2)
    int_a = {0: (1, 7), 1: (3, 7), 2: (5, 7)}
    draw_polycube_panel(
        axes[0],
        int_a,
        active_tips={(7, 0), (7, 1), (7, 2)},
        inactive_tips=set(),
        title="(a) One-sided staircase\n($T=7,\\; L=3,\\; d=2$)",
        show_missing_box=(1, 7),
    )

    # Panel (b): Symmetric two-sided staircase (T=7, m=2, L=5, d=2)
    int_b = {-2: (5, 7), -1: (3, 7), 0: (1, 7), 1: (3, 7), 2: (5, 7)}
    draw_polycube_panel(
        axes[1],
        int_b,
        active_tips={(7, l) for l in range(-2, 3)},
        inactive_tips=set(),
        title="(b) Symmetric two-sided staircase\n($T=7,\\; m=2,\\; L=5,\\; d=2$)",
        show_missing_box=(1, 7),
    )

    # Panel (c): Ragged unequal-tip polycube with forward time travel & inactive branch
    int_c = {-1: (3, 7), 0: (1, 9), 1: (2, 6), 2: (4, 8), 3: (5, 7)}
    draw_polycube_panel(
        axes[2],
        int_c,
        active_tips={(7, -1), (9, 0), (6, 1), (8, 2)},
        inactive_tips={(7, 3)},
        title="(c) Uneven tips\n(a move forward in time, and inactive $l=+3$)",
        show_missing_box=(1, 9),
        forward_arrow=((6, 1), (7, 0)),
    )

    # Shared legend at bottom
    legend_handles = [
        patches.Patch(facecolor="#D6EAF8", edgecolor="#5DADE2", label="Board in the past"),
        patches.Patch(facecolor="#2E86C1", edgecolor="#1B4F72", label=r"Board to move on ($F_{\mathrm{play}}$)"),
        patches.Patch(facecolor="#F5CBA7", edgecolor="#CA6F1E", label="Inactive timeline"),
        patches.Patch(facecolor="#F4F6F7", edgecolor="#BDC3C7", linestyle="--", label="No board here"),
    ]
    fig.legend(
        handles=legend_handles,
        loc="lower center",
        ncol=4,
        frameon=False,
        bbox_to_anchor=(0.5, -0.04),
        fontsize=8.5,
    )

    out = FIG_DIR / "fig3_timeline_staircase.png"
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved {out}")


def build_fig4_scaling() -> None:
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(7.2, 7.4), constrained_layout=True)

    # Panel (a): Mobility vs timeline count L = 2m + 1 at fixed T = 15
    # Compare hyperbox (dashed) vs symmetric two-sided staircase d = 2 (solid)
    ms = list(range(0, 8))  # L = 1, 3, 5, 7, 9, 11, 13, 15 (need T >= 1 + m*2 -> T=15 works!)
    Ls = [2 * m + 1 for m in ms]
    T_fixed = 15

    pieces_a = [
        ("Q", "Queen ($m=1..4$)"),
        ("Pr", "Princess ($m=1,2$)"),
        ("B", "Bishop ($m=2$)"),
        ("U", "Unicorn ($m=3$)"),
        ("K", "Common King"),
        ("N", "Knight"),
        ("R", "Rook ($m=1$)"),
        ("D", "Dragon ($m=4$)"),
        ("Br_W_cap", "Brawn (cap)"),
        ("P_W_cap", "Pawn (cap)"),
    ]

    for key, label in pieces_a:
        c_key = key.split("_")[0]
        vals_stair = [two_sided_staircase_closed_form(T_fixed, m, d=2)[key] for m in ms]
        vals_box = [hyperbox_closed_form(T_fixed, L)[key] for L in Ls]
        ax1.plot(Ls, vals_stair, marker="o", ms=4.0, lw=1.9, color=COLORS[c_key], label=label)
        if key in ("Q", "B", "U", "R"):
            ax1.plot(Ls, vals_box, linestyle="--", lw=1.1, alpha=0.55, color=COLORS[c_key])

    ax1.set_title("(a) More timelines ($T=15$; solid $d=2$, dashed $d=0$)")
    ax1.set_xlabel("Total timelines $L = 2m + 1$")
    ax1.set_ylabel(r"Average moves on empty boards $\overline{M}$")
    ax1.set_xticks(Ls)
    ax1.set_ylim(0, 178)
    ax1.grid(True, linestyle=":", alpha=0.45)
    ax1.legend(
        loc="upper left",
        ncol=2,
        frameon=True,
        framealpha=0.94,
        fontsize=7.3,
        columnspacing=0.9,
        handlelength=1.6,
    )

    # Panel (b): Mobility vs turn depth T on symmetric 5-timeline staircase (m=2, L=5, d=2)
    Ts = list(range(5, 46, 2))
    pieces_b = [
        ("B", r"Bishop", 1.9),
        ("U", r"Unicorn", 1.9),
        ("K", r"Common King", 1.7),
        ("R", r"Rook, past open ($q=0$)", 2.2),
        ("N", r"Knight", 1.9),
        ("D", r"Dragon", 1.7),
        ("Br_W_cap", r"Brawn captures", 1.5),
        ("P_W_cap", r"Pawn captures", 1.5),
    ]
    for key, label, lw in pieces_b:
        c_key = key.split("_")[0]
        vals = [two_sided_staircase_closed_form(t, m=2, d=2)[key] for t in Ts]
        ax2.plot(Ts, vals, lw=lw, color=COLORS[c_key], label=label)

    # Add q=1 stationary Rook as dashed red curve for stark contrast!
    vals_r_q1 = [
        self_blocked_mobility(two_sided_staircase(t, m=2, d=2), "R", q=1.0)
        for t in Ts
    ]
    ax2.plot(
        Ts,
        vals_r_q1,
        linestyle="--",
        lw=1.9,
        color=COLORS["R"],
        label=r"Rook that stood still ($q=1$)",
    )

    ax2.set_title(r"(b) More turns ($L=5,\; d=2$)")
    ax2.set_xlabel("Present turn depth $T$")
    ax2.set_ylabel(r"Average moves on empty boards $\overline{M}$")
    ax2.set_xlim(5, 45)
    ax2.set_ylim(0, 68)
    ax2.grid(True, linestyle=":", alpha=0.45)
    ax2.legend(
        loc="upper left",
        ncol=2,
        frameon=True,
        framealpha=0.94,
        fontsize=7.0,
        columnspacing=0.8,
        handlelength=1.6,
    )

    out = FIG_DIR / "fig4_4d_mobility_scaling.png"
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved {out}")


def build_fig5_self_blocking() -> None:
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(7.2, 7.0), constrained_layout=True)

    # Panel (a): Mobility vs stationarity q on symmetric two-sided staircase (T=12, m=2, L=5, d=2)
    poly = two_sided_staircase(T=12, m=2, d=2)
    qs = np.linspace(0.0, 1.0, 101)
    for key, label in [
        ("B", "Bishop"),
        ("K", r"Common King ($-q\,J_{(-1,0)}$)"),
        ("U", "Unicorn"),
        ("R", r"Rook ($-q\,\overline{K}_{(-1,0)}$)"),
        ("N", "Knight"),
        ("D", "Dragon"),
    ]:
        vals = [self_blocked_mobility(poly, key, float(q)) for q in qs]
        lw = 2.4 if key in ("R", "N") else 1.7
        ax1.plot(qs, vals, lw=lw, color=COLORS[key], label=label)

    q_star = rook_knight_critical_q(poly)
    m_cross = self_blocked_mobility(poly, "N", q_star)
    ax1.axvline(q_star, color="#7F8C8D", linestyle=":", lw=1.3)
    ax1.scatter([q_star], [m_cross], color="#C0392B", zorder=6, s=42)
    ax1.annotate(
        rf"$q^* = {q_star:.2f}$" + "\n" + r"($R < N$ for $q > q^*$)",
        xy=(q_star, m_cross),
        xytext=(q_star + 0.08, m_cross - 5.2),
        arrowprops=dict(arrowstyle="->", color="#444444", lw=1.0),
        fontsize=8.3,
        bbox=dict(boxstyle="round,pad=0.25", fc="white", ec="#BDC3C7"),
    )

    ax1.set_title(r"(a) Pieces blocked by their own past ($T=12,\; L=5,\; d=2$)")
    ax1.set_xlabel(r"Chance $q$ that the piece stood still last turn")
    ax1.set_ylabel(r"Average moves $\overline{M}^{(q)}$")
    ax1.set_xlim(0, 1)
    ax1.set_ylim(5, 46)
    ax1.grid(True, linestyle=":", alpha=0.45)
    ax1.legend(loc="upper right", ncol=2, frameon=True, framealpha=0.94, fontsize=7.2, columnspacing=0.8)

    # Panel (b): Phase diagram of critical q*(T, L) on the 4D hyperbox
    T_vals = np.arange(3, 31)
    L_vals = np.arange(1, 17)
    Q_grid = np.zeros((len(L_vals), len(T_vals)))
    for i, L in enumerate(L_vals):
        for j, T in enumerate(T_vals):
            q_val = rook_knight_critical_q(hyperbox(int(T), int(L)))
            Q_grid[i, j] = np.clip(q_val, 0.0, 1.05)

    cf = ax2.contourf(
        T_vals,
        L_vals,
        Q_grid,
        levels=[0.0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.06],
        cmap="RdYlBu_r",
        alpha=0.88,
    )
    cs = ax2.contour(
        T_vals,
        L_vals,
        Q_grid,
        levels=[0.001, 0.25, 0.50, 0.75, 0.999],
        colors="black",
        linewidths=0.9,
    )
    ax2.clabel(cs, fmt={0.001: "q*=0", 0.25: "0.25", 0.50: "0.50", 0.75: "0.75", 0.999: "q*=1"}, fontsize=7.8)

    cbar = fig.colorbar(cf, ax=ax2, ticks=[0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
    cbar.set_label(r"Needed chance $q^*(T, L)$", fontsize=8.5)
    ax2.set_title(r"(b) Where the Rook and Knight are equal, $q^*(T, L)$")
    ax2.set_xlabel("Turn depth $T$")
    ax2.set_ylabel("Timeline count $L$")
    ax2.set_yticks([1, 3, 5, 7, 9, 11, 13, 15])
    ax2.text(
        4.4,
        6.1,
        "$N \\geq R$\nat $q=0$",
        fontsize=7.8,
        fontweight="bold",
        color="white",
        ha="center",
    )
    ax2.text(
        23.5,
        15.0,
        "$R > N$ even at $q=1$",
        fontsize=7.6,
        fontweight="bold",
        color="white",
        ha="center",
    )

    out = FIG_DIR / "fig5_temporal_self_blocking.png"
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved {out}")


def print_exact_tables() -> None:
    print("\n=== TABLE A: Two-sided vs One-sided vs Hyperbox vs Staggered (n=8) ===")
    geoms = [
        ("2D baseline (T=1,L=1)", hyperbox(1, 1)),
        ("Hyperbox (T=7,L=5)", hyperbox(7, 5)),
        ("1-sided stair (T=7,L=5,d=1)", one_sided_staircase(7, 5, d=1)),
        ("2-sided stair (T=7,m=2,L=5,d=1)", two_sided_staircase(7, 2, d=1)),
        ("2-sided stair (T=7,m=2,L=5,d=2)", two_sided_staircase(7, 2, d=2)),
        ("Ragged unequal tips (all 5 tips)", staggered_tips({-1: (3, 7), 0: (1, 9), 1: (2, 6), 2: (4, 8), 3: (5, 7)}, active_only=False)),
        ("Ragged unequal tips (active 4)", staggered_tips({-1: (3, 7), 0: (1, 9), 1: (2, 6), 2: (4, 8), 3: (5, 7)}, active_only=True)),
    ]
    pieces = ("P_W_cap", "Br_W_cap", "R", "N", "B", "U", "D", "Pr", "K", "Q")
    header = f"{'Geometry':34s} " + " ".join(f"{p:>8s}" for p in pieces)
    print(header)
    for name, poly in geoms:
        m = analytical_all_pieces(poly)
        row = f"{name:34s} " + " ".join(f"{m[p]:8.2f}" for p in pieces)
        print(row)

    print("\n=== TABLE B: Dimensionless scaling & Feys Strength on 2-sided stair (T=10,m=2,L=5,d=2) ===")
    poly_ref = two_sided_staircase(10, m=2, d=2)
    print(f"Boards |S| = {poly_ref.num_boards}, total squares = {poly_ref.total_squares}, q* = {rook_knight_critical_q(poly_ref):.4f}")
    for q in (0.0, 0.5, 1.0):
        print(f"\n--- q = {q:.1f} ---")
        tbl = dimensionless_table(poly_ref, q=q)
        print(f"{'Piece':10s} {'M^(q)':>8s} {'Str(%)':>8s} {'/P_cap':>8s} {'/Q':>8s} {'N=3':>8s} {'Std4%':>8s}")
        for p, vals in tbl.items():
            s4 = f"{vals['std4_share_pct']:8.1f}" if not np.isnan(vals["std4_share_pct"]) else f"{'—':>8s}"
            print(
                f"{p:10s} {vals['mobility']:8.2f} {vals['feys_str_pct']:8.3f} "
                f"{vals['per_pawn_cap']:8.2f} {vals['queen_frac']:8.3f} "
                f"{vals['knight_3_scale']:8.2f} {s4}"
            )

    print("\n=== TABLE C: 1-sided White vs Black Pawn/Brawn asymmetry (T=7, L=3, d=3) ===")
    asym = one_sided_staircase(7, 3, d=3)
    m_a = analytical_all_pieces(asym)
    for k in ("P_W_cap", "P_B_cap", "Br_W_cap", "Br_B_cap"):
        print(f"  {k}: {m_a[k]:.4f}")


if __name__ == "__main__":
    build_fig3_geometries()
    build_fig4_scaling()
    build_fig5_self_blocking()
    print_exact_tables()
