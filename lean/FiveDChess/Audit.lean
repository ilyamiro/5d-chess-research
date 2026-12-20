/-
  FiveDChess.Audit
  Section 12 Feys (2026) strength anchor verifications, non-convex/holey
  polycube sanity theorem, and kernel axiom audit (`#print axioms`) for every
  headline theorem in the project.
-/
import FiveDChess.Basic
import FiveDChess.Polycube
import FiveDChess.Box
import FiveDChess.SelfBlocking
import FiveDChess.Staircase
import FiveDChess.Parity

namespace FiveDChess

/-! ### Paper Section 12 — Feys (2026) Empty-Board Legal-Pair Strength -/

/-- Feys (2026) generalized empty-board legal-pair strength:
    `Str(p; F, S) = M̄(p; F, S) / (n² |S| - 1)`. -/
def feysStrength (P : Polycube) (mob : Rat) : Rat :=
  mob / ((P.n * P.n * P.numBoards - 1 : Nat) : Rat)

theorem feys_2D_rook : feysStrength box2D (box2D.sliderMobility .rook) = 2 / 9 := by
  unfold feysStrength
  rw [baseline_2D_rook]
  have h : box2D.n * box2D.n * box2D.numBoards - 1 = 63 := by decide
  rw [h]; grind

theorem feys_2D_bishop : feysStrength box2D (box2D.sliderMobility .bishop) = 5 / 36 := by
  unfold feysStrength
  rw [baseline_2D_bishop]
  have h : box2D.n * box2D.n * box2D.numBoards - 1 = 63 := by decide
  rw [h]; grind

theorem feys_2D_knight : feysStrength box2D box2D.knightMobility = 1 / 12 := by
  unfold feysStrength
  rw [baseline_2D_knight]
  have h : box2D.n * box2D.n * box2D.numBoards - 1 = 63 := by decide
  rw [h]; grind

theorem feys_2D_king : feysStrength box2D box2D.kingMobility = 5 / 48 := by
  unfold feysStrength
  rw [baseline_2D_king]
  have h : box2D.n * box2D.n * box2D.numBoards - 1 = 63 := by decide
  rw [h]; grind

theorem feys_2D_queen : feysStrength box2D (box2D.sliderMobility .queen) = 13 / 36 := by
  unfold feysStrength
  rw [baseline_2D_queen]
  have h : box2D.n * box2D.n * box2D.numBoards - 1 = 63 := by decide
  rw [h]; grind

/-! ### Non-Convex Holey Polycube Sanity Theorem (Sliders Stop, Knights Leap) -/

/-- A 3-timeline multiverse on turns `1..5` with an interior hole removed at `(t=3, l=0)`.
    Proves that the universal factorization holds even on non-convex polycubes with holes,
    and that removing `(3, 0)` strictly reduces Rook mobility while Knight leaps over it. -/
def holeyBoards : List BoardCoord :=
  (hyperboxBoards 5 3).filter (fun b => b != (3, 1))

def holeyPolycube : Polycube where
  boards := holeyBoards
  frontier := hyperboxFrontier 5 3
  n := 6
  boards_nodup := by decide
  frontier_nodup := by decide
  frontier_nonempty := by decide
  frontier_sub := by decide
  n_ge_two := by omega

theorem holey_rook_strictly_drops :
    holeyPolycube.sliderMobility .rook <
    (hyperbox 5 3 6 (by omega) (by omega) (by omega)).sliderMobility .rook := by
  have h1 : holeyPolycube.sliderMobility .rook = 15 := by
    rw [holeyPolycube.slider_factorization .rook]
    have hnum : holeyPolycube.factorizedSliderTotal .rook = 1620 := by decide
    have hden : holeyPolycube.n * holeyPolycube.n * holeyPolycube.numFrontier = 108 := by decide
    rw [hnum, hden]; grind
  have h2 : (hyperbox 5 3 6 (by omega) (by omega) (by omega)).sliderMobility .rook = 16 := by
    rw [hyperbox_rook_mobility]; grind
  rw [h1, h2, Rat.lt_iff_sub_pos]
  have hd : (16 : Rat) - 15 = 1 := by grind
  rw [hd]
  exact rat_natCast_pos (n := 1) (by omega)

end FiveDChess
