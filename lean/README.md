# Machine-checked proofs for 5D Chess geometry (Lean 4)

Self-contained Lean 4 formalization of the analytical theorems in *How much is a piece worth when it can travel in time?* (`paper_draft.md`, Sections 2.4 and 4–12; `paper_lncs/paper_lncs.tex`, Section 3 and Appendix A).

This package has **zero external dependencies** (pure Lean 4 core, no Mathlib download required), uses **no `sorry`**, **no `native_decide`**, and **no custom axioms**. Every headline theorem depends only on Lean's three standard kernel axioms (`propext`, `Classical.choice`, `Quot.sound`).

## Building and auditing

With Lean 4 (`v4.35.0`) installed or via Nix:

```bash
cd lean
nix-shell -p lean4 --run "lake build"
```

Every `.lean` module compiles in a few seconds from scratch with zero warnings.

## Module and theorem map

| Module | Paper section(s) | Main theorems proved |
|:---|:---|:---|
| `FiveDChess/Basic.lean` | §2.4, Table 1 | Exact 4D direction counts (both ways and no-future) and binomial identities `bothWays_binomial_formula` ($\binom{4}{m} 2^m$) and `noFuture_binomial_formula` ($\binom{3}{m} 2^m + \binom{3}{m-1} 2^{m-1}$) for $m \in \{1, 2, 3, 4\}$. |
| `FiveDChess/Polycube.lean` | §7.2–7.3, §9 | Universal spatial-multiverse separation theorems for **arbitrary** finite 4D polycubes $(S, F)$ (including holes, staggered tips, forward time travel, and inactive timelines) and arbitrary board size $n \ge 2$: `slider_factorization`, `queen_mobility_additivity` ($Q = R + B + U + D$), `princess_mobility_additivity` ($Pr = R + B$), `king_factorization`, `knight_factorization`, `pawnCap_factorization`, and `brawnCap_factorization`. |
| `FiveDChess/Box.lean` | §4.2, §5, §8.1–8.2, Tables 3–4 | Faulhaber identities (`two_mul_sumK`, `six_mul_sumK2`, `four_mul_sumK3`); exact 4D hyperbox closed forms for all pieces for all $T \ge 1, L \ge 1, n \ge 2$; exact 2D baselines (`box2D`) and worked Table 4 values (`box5x3`); exact large-multiverse rational closed forms for $n = 8$ (`hyperbox8_*_closed`); uniform $O(1)$ ceilings (`hyperbox8_dragon_bounded`, `hyperbox8_unicorn_bounded`, `hyperbox8_knight_bounded`, `hyperbox8_king_bounded`) and unboundedness (`hyperbox8_rook_unbounded`, `hyperbox8_bishop_unbounded`). |
| `FiveDChess/SelfBlocking.lean` | §11.1–11.3, LNCS §3 & App. A | Ground-truth own-past blocking on arbitrary polycubes: zero loss for Bishop, Unicorn, Dragon, and Knight (`*_unblocked_by_own_past`); exact loss `meanRayLength (-1, 0)` for Rook, Princess, and Queen; exact loss `J_{(-1,0)}` for King; parametric $(1 - q)$ crossover equivalence `selfBlockedRook_lt_knight_iff`; turn-cancellation theorem `hyperbox8_stationary_rook` ($\overline{M}^{(1)}(R) = L + 13$ independent of $T$); and the headline characterization `stationary_rook_lt_knight_iff`: for all $T \ge 3$ and $L \ge 1$, $\overline{M}^{(1)}(R) < \overline{M}(N) \iff 2 \le L \le 13$, with explicit corollaries `stationary_rook_gt_knight_L1` ($14 > 11.75$) and `stationary_rook_gt_knight_ge_14`. |
| `FiveDChess/Staircase.lean` | §6, §7.4, §9.1, §11.2, Tables 6 & 9 | One-sided staircase ($s_l = 1 + ld$) exact diagonal limits (`oneSided_raySteps_diag_old`, `oneSided_raySteps_diag_new`), exact Rook (`oneSided_rook_mobility`), exact King and Knight with edge-case saturating floors for all $T, L, d$ (`oneSided_king_mobility`, `oneSided_knight_mobility`), and universal White $\ge$ Black Pawn asymmetry (`oneSided_pawnCap_white_ge_black`); symmetric two-sided staircase ($s_l = 1 + |l|d$) exact origin-crossing diagonal step limit (`twoSided_diag_raySteps`), exact Rook (`twoSided_rook_mobility`), exact White/Black Pawn and Brawn symmetry (`twoSided_pawnCap_symmetry`, `twoSided_brawnCap_symmetry`); exact Table 6 and standard-example ($T=10, m=2, d=2$, $q^* = 7/44$) verifications. |
| `FiveDChess/Parity.lean` | §10, Table 8 | Universal parity confinement and reachability theorems over arbitrary move sequences of any length (replacing finite $4^4$ BFS checks): static 4D Bishop invariance (`static_bishop_preserves_parity4D`), static 4D Dragon 3-invariant $1/8$ confinement (`static_dragon_preserves_signature`), turn-pass Dragon $1/4$ confinement (`turnpass_dragon_preserves_xy_and_xl`), full dynamic 5D Dragon permanent 2D color confinement (`dynamic5d_dragon_permanently_colorbound`), single-move Bishop 2D color switch (`bishop_switches_color_one_move`, `bishop_switches_color_in_bounds`), and full unconfined dynamic 5D reachability for Bishop, Unicorn (using only legal $dt \le 0$ moves and turn passes), Rook, Knight, Princess, Queen, and King. |
| `FiveDChess/Audit.lean` | §12 | Exact Feys (2026) 2D anchor probabilities (`2/9`, `5/36`, `1/12`, `5/48`, `13/36`) and non-convex holey-polycube verification (`holey_rook_strictly_drops`). |
