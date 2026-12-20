/-
  FiveDChess.SelfBlocking
  Universal temporal self-blocking theorems on arbitrary 4D polycubes
  (Paper Section 11.1–11.2) and the exact Stationary Rook vs. Knight
  characterization `2 ≤ L ≤ 13` for all `T ≥ 3` on the 8×8 box
  (Paper Section 11.3 & LNCS Section 3 / Appendix A).
-/
import FiveDChess.Box

namespace FiveDChess

namespace Polycube

/-! ### Ground-Truth Own-Past Blocked Move Definitions (Paper Section 11.1) -/

/-- Step validity along `d` at step `k` when the piece's own historical copy occupies
    the same square one full turn earlier `(x0, y0, t0 - 1, l0)`. -/
def stepOk4D_ownPast (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) (k : Nat) : Bool :=
  P.stepOk4D x0 y0 b d k &&
  decide (¬((x0 : Int) + (k : Int) * d.1 = (x0 : Int) ∧
            (y0 : Int) + (k : Int) * d.2.1 = (y0 : Int) ∧
            b.1 + (k : Int) * d.2.2.1 = b.1 - 1 ∧
            b.2 + (k : Int) * d.2.2.2 = b.2))

/-- Ground-truth unobstructed ray steps from `(x0, y0, b)` along `d` when own past blocks. -/
def raySteps4D_ownPast (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) : Nat :=
  rayStepsFuel P.maxRayBound (P.stepOk4D_ownPast x0 y0 b d) 1

/-- Ground-truth total slider moves when every piece stood on its square one turn earlier (`q = 1`). -/
def totalSliderMoves_ownPast (P : Polycube) (p : SliderPiece) : Nat :=
  (P.frontier.map fun b =>
    ((List.range P.n).map fun x0 =>
      ((List.range P.n).map fun y0 =>
        ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum).sum).sum).sum

/-- Exact rational mobility of a stationary slider (`q = 1`, own past blocks `(x0, y0, t0 - 1, l0)`). -/
def sliderMobility_ownPast (P : Polycube) (p : SliderPiece) : Rat :=
  (P.totalSliderMoves_ownPast p : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

/-- Single-step validity when `(x0, y0, t0 - 1, l0)` is occupied by the piece's own copy. -/
def singleStepOk_ownPast (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) : Bool :=
  P.singleStepOk x0 y0 b d && decide (d ≠ (0, 0, -1, 0))

/-- Ground-truth total jump/single-step moves when own past blocks `(x0, y0, t0 - 1, l0)`. -/
def totalJumpMoves_ownPast (P : Polycube) (dirs : List Dir4D) : Nat :=
  (P.frontier.map fun b =>
    ((List.range P.n).map fun x0 =>
      ((List.range P.n).map fun y0 =>
        (dirs.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum).sum).sum).sum

def totalKingMoves_ownPast (P : Polycube) : Nat := P.totalJumpMoves_ownPast allDirs4D
def kingMobility_ownPast (P : Polycube) : Rat :=
  (P.totalKingMoves_ownPast : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

def totalKnightMoves_ownPast (P : Polycube) : Nat := P.totalJumpMoves_ownPast knightJumps4D
def knightMobility_ownPast (P : Polycube) : Rat :=
  (P.totalKnightMoves_ownPast : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

/-! ### Key Geometric Occlusion Lemma (Paper Section 11.1) -/

/-- For any unit direction `d ∈ allDirs4D` with `d ≠ (0, 0, -1, 0)`, no step `k ≥ 1`
    ever lands on `(x0, y0, t0 - 1, l0)`, so own-past occlusion removes ZERO moves. -/
theorem raySteps4D_ownPast_eq_of_ne (P : Polycube) (x0 y0 : Nat) (b : BoardCoord)
    (d : Dir4D) (hd : d ∈ allDirs4D) (hne : d ≠ (0, 0, -1, 0)) :
    P.raySteps4D_ownPast x0 y0 b d = P.raySteps4D x0 y0 b d := by
  unfold raySteps4D_ownPast raySteps4D
  have hcoords := allDirs4D_coords d hd
  have hok : ∀ k, 1 ≤ k → P.stepOk4D_ownPast x0 y0 b d k = P.stepOk4D x0 y0 b d k := by
    intro k hk
    unfold stepOk4D_ownPast
    have hnot : ¬((x0 : Int) + (k : Int) * d.1 = (x0 : Int) ∧
                  (y0 : Int) + (k : Int) * d.2.1 = (y0 : Int) ∧
                  b.1 + (k : Int) * d.2.2.1 = b.1 - 1 ∧
                  b.2 + (k : Int) * d.2.2.2 = b.2) := by
      rintro ⟨h1, h2, h3, h4⟩
      apply hne
      rcases d with ⟨dx, dy, dt, dl⟩
      simp only [] at hcoords h1 h2 h3 h4
      rcases hcoords.1 with rfl | rfl | rfl <;>
      rcases hcoords.2.1 with rfl | rfl | rfl <;>
      rcases hcoords.2.2.1 with rfl | rfl | rfl <;>
      rcases hcoords.2.2.2 with rfl | rfl | rfl <;>
      try omega
      rfl
    simp [hnot]
  suffices ∀ (f k : Nat), 1 ≤ k →
      rayStepsFuel f (P.stepOk4D_ownPast x0 y0 b d) k = rayStepsFuel f (P.stepOk4D x0 y0 b d) k from
    this P.maxRayBound 1 (Nat.le_refl 1)
  intro f
  induction f with
  | zero => intro _ _; rfl
  | succ f' ih =>
    intro k hk
    simp only [rayStepsFuel, hok k hk, ih (k + 1) (by omega)]

/-- Along the straight-back ray `d = (0, 0, -1, 0)`, step `k = 1` hits the piece's own copy,
    so the ENTIRE straight-back ray is closed (`raySteps4D_ownPast = 0`). -/
theorem raySteps4D_ownPast_straight_back (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) :
    P.raySteps4D_ownPast x0 y0 b (0, 0, -1, 0) = 0 := by
  unfold raySteps4D_ownPast
  have hpos : 0 < P.maxRayBound := by
    have := P.n_pos; unfold maxRayBound; omega
  obtain ⟨f, hf⟩ : ∃ f, P.maxRayBound = f + 1 := ⟨P.maxRayBound - 1, by omega⟩
  rw [hf]
  simp only [rayStepsFuel, stepOk4D_ownPast]
  have hhit : b.1 + -1 = b.1 - 1 := by omega
  simp [hhit]

/-- Along `d = (0, 0, -1, 0)`, unobstructed 4D ray length equals `P.mvRaySteps b (-1, 0)`. -/
theorem raySteps4D_straight_back (P : Polycube) (x0 y0 : Nat) (hx : x0 < P.n) (hy : y0 < P.n)
    (b : BoardCoord) (hb : b ∈ P.frontier) :
    P.raySteps4D x0 y0 b (0, 0, -1, 0) = P.mvRaySteps b (-1, 0) := by
  unfold raySteps4D stepOk4D
  rw [rayStepsFuel_and]
  have hsp : rayStepsFuel P.maxRayBound (spatialStepOk P.n x0 y0 0 0) 1 = P.maxRayBound := by
    apply rayStepsFuel_const_true
    intro i _ _
    simp [spatialStepOk, axisStepOk, inRange]; omega
  change min (rayStepsFuel P.maxRayBound (spatialStepOk P.n x0 y0 0 0) 1)
             (rayStepsFuel P.maxRayBound (P.mvStepOk b (-1, 0)) 1) = P.mvRaySteps b (-1, 0)
  rw [hsp, ← P.mvRaySteps_eq_fuel b hb (-1, 0)]
  exact Nat.min_eq_right (P.mvRaySteps_le_bound b (-1, 0))

/-! ### Universal Self-Blocking Theorems for EVERY Polycube (Paper Section 11.1–11.2) -/

/-- Any slider whose directions do not include `(0, 0, -1, 0)` suffers ZERO own-past occlusion. -/
theorem slider_unblocked_of_not_mem (P : Polycube) (p : SliderPiece)
    (hnot : (0, 0, -1, 0) ∉ sliderDirs p) :
    P.totalSliderMoves_ownPast p = P.totalSliderMoves p := by
  unfold totalSliderMoves_ownPast totalSliderMoves
  apply sum_map_congr; intro b _
  apply sum_map_congr; intro x0 _
  apply sum_map_congr; intro y0 _
  apply sum_map_congr; intro d hd
  have hne : d ≠ (0, 0, -1, 0) := fun h => hnot (h ▸ hd)
  exact P.raySteps4D_ownPast_eq_of_ne x0 y0 b d (sliderDirs_mem_allDirs4D p d hd) hne

theorem bishop_unblocked_by_own_past (P : Polycube) :
    P.sliderMobility_ownPast .bishop = P.sliderMobility .bishop := by
  unfold sliderMobility_ownPast sliderMobility
  rw [P.slider_unblocked_of_not_mem .bishop (by decide)]

theorem unicorn_unblocked_by_own_past (P : Polycube) :
    P.sliderMobility_ownPast .unicorn = P.sliderMobility .unicorn := by
  unfold sliderMobility_ownPast sliderMobility
  rw [P.slider_unblocked_of_not_mem .unicorn (by decide)]

theorem dragon_unblocked_by_own_past (P : Polycube) :
    P.sliderMobility_ownPast .dragon = P.sliderMobility .dragon := by
  unfold sliderMobility_ownPast sliderMobility
  rw [P.slider_unblocked_of_not_mem .dragon (by decide)]

theorem knight_unblocked_by_own_past (P : Polycube) :
    P.knightMobility_ownPast = P.knightMobility := by
  have htot : P.totalKnightMoves_ownPast = P.totalKnightMoves := by
    unfold totalKnightMoves_ownPast totalKnightMoves totalJumpMoves_ownPast totalJumpMoves
    apply sum_map_congr; intro b _
    apply sum_map_congr; intro x0 _
    apply sum_map_congr; intro y0 _
    apply sum_map_congr; intro d hd
    have hne : d ≠ (0, 0, -1, 0) := by
      have hnot : (0, 0, -1, 0) ∉ knightJumps4D := by decide
      exact fun h => hnot (h ▸ hd)
    simp [singleStepOk_ownPast, hne]
  unfold knightMobility_ownPast knightMobility
  rw [htot]

/-- Helper: if `(0, 0, -1, 0)` appears exactly once in `sliderDirs p`, own-past blocking
    reduces total moves by exactly `n² * ∑_{b ∈ F} K_{(-1, 0)}(b)`. -/
theorem slider_own_past_loss_total (P : Polycube) (p : SliderPiece)
    (hmem : (0, 0, -1, 0) ∈ sliderDirs p) :
    P.totalSliderMoves_ownPast p + P.n * P.n * P.totalRayLength (-1, 0) =
    P.totalSliderMoves p := by
  -- For any fixed `(b, x0, y0)`, subtracting `(0,0,-1,0)` drops sum by `P.mvRaySteps b (-1, 0)`
  have hsq : ∀ b ∈ P.frontier, ∀ x0 ∈ List.range P.n, ∀ y0 ∈ List.range P.n,
      ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum + P.mvRaySteps b (-1, 0) =
      ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum := by
    intro b hb x0 hx0 y0 hy0
    have hnd := sliderDirs_nodup p
    have hcnt : ((sliderDirs p).filter fun d => d == (0, 0, -1, 0)).length = 1 := by
      cases p <;> first | decide | exact absurd hmem (by decide)
    -- Induction on arbitrary nodup list containing `(0, 0, -1, 0)` once
    suffices ∀ (ds : List Dir4D), (∀ d ∈ ds, d ∈ allDirs4D) →
        (ds.map fun d => P.raySteps4D_ownPast x0 y0 b d).sum +
        (ds.filter fun d => d == (0, 0, -1, 0)).length * P.mvRaySteps b (-1, 0) =
        (ds.map fun d => P.raySteps4D x0 y0 b d).sum by
      have h := this (sliderDirs p) (fun d hd => sliderDirs_mem_allDirs4D p d hd)
      rw [hcnt, Nat.one_mul] at h
      exact h
    intro ds hds
    induction ds with
    | nil => simp
    | cons d rest ih =>
      have ih' := ih (fun x hx => hds x (by simp [hx]))
      by_cases heq : d = (0, 0, -1, 0)
      · subst heq
        simp only [List.map_cons, List.sum_cons, List.filter_cons, beq_self_eq_true, ite_true,
          List.length_cons, Nat.succ_mul]
        rw [P.raySteps4D_ownPast_straight_back,
            P.raySteps4D_straight_back x0 y0 (List.mem_range.mp hx0) (List.mem_range.mp hy0) b hb]
        omega
      · have hne : (d == (0, 0, -1, 0)) = false := beq_false_of_ne heq
        simp only [List.map_cons, List.sum_cons, List.filter_cons, hne, Bool.false_eq_true, ite_false]
        rw [P.raySteps4D_ownPast_eq_of_ne x0 y0 b d (hds d (by simp)) heq]
        omega
  -- Sum `hsq` over `y0`, `x0`, and `b ∈ P.frontier`
  unfold totalSliderMoves_ownPast totalSliderMoves totalRayLength
  have hboard : ∀ b ∈ P.frontier,
      ((List.range P.n).map fun x0 =>
        ((List.range P.n).map fun y0 =>
          ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum).sum).sum +
      P.n * P.n * P.mvRaySteps b (-1, 0) =
      ((List.range P.n).map fun x0 =>
        ((List.range P.n).map fun y0 =>
          ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum := by
    intro b hb
    have h1 :
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum).sum +
          P.n * P.mvRaySteps b (-1, 0)).sum =
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum := by
      apply sum_map_congr; intro x0 hx0
      have h2 :
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum +
            P.mvRaySteps b (-1, 0)).sum =
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum :=
        sum_map_congr (fun y0 hy0 => hsq b hb x0 hx0 y0 hy0)
      rw [sum_map_add, sum_map_const, List.length_range] at h2
      exact h2
    rw [sum_map_add, sum_map_const, List.length_range, ← Nat.mul_assoc] at h1
    exact h1
  have hall :
      (P.frontier.map fun b =>
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D_ownPast x0 y0 b d).sum).sum).sum +
        P.n * P.n * P.mvRaySteps b (-1, 0)).sum =
      (P.frontier.map fun b =>
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 =>
            ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum).sum :=
    sum_map_congr hboard
  rw [sum_map_add, sum_map_mul_left] at hall
  exact hall

/-- **Paper Section 11.2 — Exact Stationary Slider Formula (Rook, Princess, Queen)** on ANY polycube:
    `M̄^(1)(p) = M̄(p) - meanRayLength(-1, 0)`. -/
theorem slider_own_past_loss (P : Polycube) (p : SliderPiece)
    (hmem : (0, 0, -1, 0) ∈ sliderDirs p) :
    P.sliderMobility_ownPast p = P.sliderMobility p - P.meanRayLength (-1, 0) := by
  unfold sliderMobility_ownPast sliderMobility meanRayLength
  have htot := P.slider_own_past_loss_total p hmem
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  have hn2_ne : ((P.n * P.n : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos P.n_pos P.n_pos))
  have htot_rat :
      (P.totalSliderMoves_ownPast p : Rat) +
      (P.n : Rat) * (P.n : Rat) * (P.totalRayLength (-1, 0) : Rat) =
      (P.totalSliderMoves p : Rat) := by
    have h' : ((P.totalSliderMoves_ownPast p + P.n * P.n * P.totalRayLength (-1, 0) : Nat) : Rat) =
              (P.totalSliderMoves p : Rat) := by exact_mod_cast htot
    simp only [Rat.natCast_add, Rat.natCast_mul] at h'
    exact h'
  have hden : ((P.n * P.n * P.numFrontier : Nat) : Rat) =
      (P.n : Rat) * (P.n : Rat) * (P.numFrontier : Rat) := by
    simp only [Rat.natCast_mul]
  have hn_ne : (P.n : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.n_pos)
  rw [hden]
  grind

theorem rook_own_past_loss (P : Polycube) :
    P.sliderMobility_ownPast .rook = P.sliderMobility .rook - P.meanRayLength (-1, 0) :=
  P.slider_own_past_loss .rook (by decide)

theorem princess_own_past_loss (P : Polycube) :
    P.sliderMobility_ownPast .princess = P.sliderMobility .princess - P.meanRayLength (-1, 0) :=
  P.slider_own_past_loss .princess (by decide)

theorem queen_own_past_loss (P : Polycube) :
    P.sliderMobility_ownPast .queen = P.sliderMobility .queen - P.meanRayLength (-1, 0) :=
  P.slider_own_past_loss .queen (by decide)

/-- **Paper Section 11.2 — Exact Stationary King Formula** on ANY polycube:
    `M̄^(1)(K) = M̄(K) - J_{(-1, 0)}`. -/
theorem king_own_past_loss (P : Polycube) :
    P.kingMobility_ownPast = P.kingMobility - P.jumpFraction (-1, 0) := by
  have htot : P.totalKingMoves_ownPast + P.n * P.n * P.jumpHits (-1, 0) = P.totalKingMoves := by
    unfold totalKingMoves_ownPast totalKingMoves totalJumpMoves_ownPast totalJumpMoves jumpHits
    have hcnt : (allDirs4D.filter fun d => d == (0, 0, -1, 0)).length = 1 := by decide
    have hsq : ∀ b x0 y0, x0 < P.n → y0 < P.n →
        (allDirs4D.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum +
        (if P.hasBoard (b.1 + (-1), b.2 + 0) then 1 else 0) =
        (allDirs4D.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum := by
      intro b x0 y0 hx0 hy0
      suffices ∀ (ds : List Dir4D),
          (ds.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum +
          (ds.filter fun d => d == (0, 0, -1, 0)).length *
            (if P.hasBoard (b.1 + (-1), b.2 + 0) then 1 else 0) =
          (ds.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum by
        have h := this allDirs4D
        rw [hcnt, Nat.one_mul] at h
        exact h
      intro ds
      induction ds with
      | nil => simp
      | cons d rest ih =>
        by_cases heq : d = (0, 0, -1, 0)
        · subst heq
          simp only [List.map_cons, List.sum_cons, List.filter_cons, beq_self_eq_true, ite_true,
            List.length_cons, Nat.succ_mul]
          have hfalse : P.singleStepOk_ownPast x0 y0 b (0, 0, -1, 0) = false := by
            simp [singleStepOk_ownPast]
          have hok : P.singleStepOk x0 y0 b (0, 0, -1, 0) = P.hasBoard (b.1 + (-1), b.2 + 0) := by
            unfold singleStepOk inRange
            simp [hx0, hy0]
          rw [hfalse, hok]
          simp only [Bool.false_eq_true, ite_false, Nat.zero_add]
          omega
        · have hne : (d == (0, 0, -1, 0)) = false := beq_false_of_ne heq
          have hsame : P.singleStepOk_ownPast x0 y0 b d = P.singleStepOk x0 y0 b d := by
            simp [singleStepOk_ownPast, heq]
          simp only [List.map_cons, List.sum_cons, List.filter_cons, hne, Bool.false_eq_true,
            ite_false, hsame]
          omega
    have hall :
        (P.frontier.map fun b =>
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum).sum).sum +
          P.n * P.n * (if P.hasBoard (b.1 + (-1), b.2 + 0) then 1 else 0)).sum =
        (P.frontier.map fun b =>
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum := by
      apply sum_map_congr; intro b _
      have h1 :
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum).sum +
            P.n * (if P.hasBoard (b.1 + (-1), b.2 + 0) then 1 else 0)).sum =
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum := by
        apply sum_map_congr; intro x0 hx0
        have h2 :
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk_ownPast x0 y0 b d then 1 else 0).sum +
              (if P.hasBoard (b.1 + (-1), b.2 + 0) then 1 else 0)).sum =
            ((List.range P.n).map fun y0 =>
              (allDirs4D.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum :=
          sum_map_congr (fun y0 hy0 => hsq b x0 y0 (List.mem_range.mp hx0) (List.mem_range.mp hy0))
        rw [sum_map_add, sum_map_const, List.length_range] at h2
        exact h2
      rw [sum_map_add, sum_map_const, List.length_range, ← Nat.mul_assoc] at h1
      exact h1
    rw [sum_map_add, sum_map_mul_left] at hall
    exact hall
  unfold kingMobility_ownPast kingMobility jumpFraction
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  have hn2_ne : ((P.n * P.n : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos P.n_pos P.n_pos))
  have htot_rat :
      (P.totalKingMoves_ownPast : Rat) +
      (P.n : Rat) * (P.n : Rat) * (P.jumpHits (-1, 0) : Rat) =
      (P.totalKingMoves : Rat) := by
    have h' : ((P.totalKingMoves_ownPast + P.n * P.n * P.jumpHits (-1, 0) : Nat) : Rat) =
              (P.totalKingMoves : Rat) := by exact_mod_cast htot
    simp only [Rat.natCast_add, Rat.natCast_mul] at h'
    exact h'
  have hden : ((P.n * P.n * P.numFrontier : Nat) : Rat) =
      (P.n : Rat) * (P.n : Rat) * (P.numFrontier : Rat) := by
    simp only [Rat.natCast_mul]
  have hn_ne : (P.n : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.n_pos)
  rw [hden]
  grind

/-! ### Parametric `(1 - q)` Stationarity Model & Critical Threshold `q*` (Section 11.2) -/

/-- Parametric self-blocked Rook mobility `M̄^(q)(R) = M̄(R) - q * K̄_{(-1,0)}`. -/
def selfBlockedRook (P : Polycube) (q : Rat) : Rat :=
  P.sliderMobility .rook - q * P.meanRayLength (-1, 0)

/-- Critical stationarity threshold `q* = (M̄(R) - M̄(N)) / K̄_{(-1,0)}`. -/
def criticalQ (P : Polycube) : Rat :=
  (P.sliderMobility .rook - P.knightMobility) / P.meanRayLength (-1, 0)

theorem selfBlockedRook_zero (P : Polycube) : P.selfBlockedRook 0 = P.sliderMobility .rook := by
  unfold selfBlockedRook; grind

theorem selfBlockedRook_one (P : Polycube) : P.selfBlockedRook 1 = P.sliderMobility_ownPast .rook := by
  unfold selfBlockedRook; rw [P.rook_own_past_loss]; grind

/-- **Paper Section 11.2**: Whenever `K̄_{(-1,0)} > 0`, `M̄^(q)(R) < M̄(N) ↔ q* < q`. -/
theorem selfBlockedRook_lt_knight_iff (P : Polycube) (hK : 0 < P.meanRayLength (-1, 0)) (q : Rat) :
    P.selfBlockedRook q < P.knightMobility ↔ P.criticalQ < q := by
  unfold selfBlockedRook criticalQ
  have hKne : P.meanRayLength (-1, 0) ≠ 0 := by
    intro h0; rw [h0] at hK; exact Rat.lt_irrefl hK
  have hdiff :
      P.knightMobility - (P.sliderMobility .rook - q * P.meanRayLength (-1, 0)) =
      (q - (P.sliderMobility .rook - P.knightMobility) / P.meanRayLength (-1, 0)) *
      P.meanRayLength (-1, 0) := by
    grind
  constructor
  · intro hmul
    rw [Rat.lt_iff_sub_pos] at hmul ⊢
    rw [hdiff] at hmul
    have hinv : (0 : Rat) < (P.meanRayLength (-1, 0))⁻¹ := Rat.inv_pos.mpr hK
    have hstep := Rat.mul_pos hmul hinv
    have hsimp :
        (q - (P.sliderMobility .rook - P.knightMobility) / P.meanRayLength (-1, 0)) *
          P.meanRayLength (-1, 0) * (P.meanRayLength (-1, 0))⁻¹ =
        q - (P.sliderMobility .rook - P.knightMobility) / P.meanRayLength (-1, 0) := by
      grind
    rwa [hsimp] at hstep
  · intro hq
    rw [Rat.lt_iff_sub_pos] at hq ⊢
    rw [hdiff]
    exact Rat.mul_pos hq hK

end Polycube

/-! ### Paper Section 11.3 — The Headline Stationary Rook vs. Knight Theorem (`2 ≤ L ≤ 13`) -/

theorem hyperbox_meanRayLength_back (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).meanRayLength (-1, 0) = ((T - 1 : Nat) : Rat) := by
  unfold Polycube.meanRayLength Polycube.totalRayLength
  rw [hyperbox_numFrontier]
  change (((hyperboxFrontier T L).map fun b =>
      (hyperbox T L n hT hL hn).mvRaySteps b (-1, 0)).sum : Rat) / (L : Rat) = _
  unfold hyperboxFrontier
  rw [List.map_map]
  have hcongr :
      ((List.range L).map ((fun b => (hyperbox T L n hT hL hn).mvRaySteps b (-1, 0)) ∘
        fun (l : Nat) => ((T : Int), (l : Int)))).sum =
      ((List.range L).map fun _ => T - 1).sum := by
    apply sum_map_congr; intro l hl
    simp only [Function.comp]
    rw [hyperbox_mvRaySteps T L n hT hL hn l (List.mem_range.mp hl) (-1, 0) (by omega) (by omega)]
    simp
  rw [hcongr, sum_map_const, List.length_range, Rat.natCast_mul]
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  grind

/-- **Paper Section 11.3 — Turn-Cancellation Theorem**:
    On an `8 × 8` hyperbox of ANY `T ≥ 1` and `L ≥ 1`, a stationary Rook (`q = 1`) has
    exact mobility `L + 13` — completely independent of the number of turns `T`. -/
theorem hyperbox8_stationary_rook (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).sliderMobility_ownPast .rook = (L : Rat) + 13 := by
  rw [(hyperbox T L 8 hT hL (by omega)).rook_own_past_loss,
      hyperbox8_rook_closed T L hT hL,
      hyperbox_meanRayLength_back T L 8 hT hL (by omega)]
  have hT1 : ((T - 1 : Nat) : Rat) = (T : Rat) - 1 := by
    have : (T - 1 : Nat) + 1 = T := by omega
    have h' : ((T - 1 : Nat) : Rat) + 1 = (T : Rat) := by exact_mod_cast this
    grind
  rw [hT1]
  grind

/-- Exact single-timeline (`L = 1`) Knight mobility on the `8 × 8` box for all `T ≥ 3`:
    `M̄(N) = 47/4 = 11.75` (Paper Section 11.3). -/
theorem hyperbox8_knight_L1 (T : Nat) (hT : 3 ≤ T) :
    (hyperbox T 1 8 (by omega) (by omega) (by omega)).knightMobility = (47 : Rat) / 4 := by
  rw [hyperbox_knight_mobility]
  unfold N_bidir N_back
  have hT2 : 2 ≤ T := by omega
  simp only [hT, hT2, ite_true]
  grind

/-- **Paper Section 11.3 & LNCS Section 3 — Headline Stationary Rook vs. Knight Theorem**:
    On an `8 × 8` hyperbox with `T ≥ 3` turns and `L ≥ 1` timelines, a stationary Rook
    has strictly fewer empty-board moves than a Knight IF AND ONLY IF `2 ≤ L ≤ 13`.
    This holds for ALL `T ≥ 3`, no matter how long the game runs. -/
theorem stationary_rook_lt_knight_iff (T L : Nat) (hT : 3 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 (by omega) hL (by omega)).sliderMobility_ownPast .rook <
    (hyperbox T L 8 (by omega) hL (by omega)).knightMobility ↔
    2 ≤ L ∧ L ≤ 13 := by
  rw [hyperbox8_stationary_rook T L (by omega) hL]
  by_cases hL1 : L = 1
  · subst hL1
    rw [hyperbox8_knight_L1 T hT]
    constructor
    · intro hlt
      exfalso
      have hgt : (47 : Rat) / 4 < (1 : Rat) + 13 := by
        rw [Rat.lt_iff_sub_pos]
        have h : ((1 : Rat) + 13) - (47 : Rat) / 4 = (9 : Rat) / 4 := by grind
        rw [h]; exact rat_div_pos (rat_natCast_pos (n := 9) (by omega)) (rat_natCast_pos (n := 4) (by omega))
      have : (47 : Rat) / 4 < (47 : Rat) / 4 := rat_lt_trans hgt hlt
      exact Rat.lt_irrefl this
    · intro h; omega
  · have hL2 : 2 ≤ L := by omega
    rw [hyperbox8_knight_closed T L hT hL2]
    have hL_pos : (0 : Rat) < (L : Rat) := rat_natCast_pos hL
    have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
    have hiff_quad :
        ((L : Rat) + 13 < (115 : Rat) / 4 - (26 : Rat) / (L : Rat)) ↔
        4 * L * L + 104 < 63 * L := by
      have h4L_pos : (0 : Rat) < 4 * (L : Rat) := Rat.mul_pos (rat_natCast_pos (n := 4) (by omega)) hL_pos
      have hlhs : ((L : Rat) + 13) * (4 * (L : Rat)) = ((4 * L * L + 52 * L : Nat) : Rat) := by
        simp only [Rat.natCast_add, Rat.natCast_mul]; grind
      have hrhs : ((115 : Rat) / 4 - (26 : Rat) / (L : Rat)) * (4 * (L : Rat)) =
                  ((115 * L - 104 : Nat) : Rat) := by
        have hsub : ((115 * L - 104 : Nat) : Rat) = 115 * (L : Rat) - 104 := by
          have : (115 * L - 104 : Nat) + 104 = 115 * L := by omega
          have h' : ((115 * L - 104 : Nat) : Rat) + 104 = 115 * (L : Rat) := by exact_mod_cast this
          grind
        rw [hsub]; grind
      constructor
      · intro hlt
        have hmul := (Rat.mul_lt_mul_right h4L_pos).mpr hlt
        rw [hlhs, hrhs] at hmul
        have hnat := rat_natCast_lt_natCast.mp hmul
        omega
      · intro hnat
        have hmul : ((4 * L * L + 52 * L : Nat) : Rat) < ((115 * L - 104 : Nat) : Rat) :=
          rat_natCast_lt_natCast.mpr (by omega)
        rw [← hlhs, ← hrhs] at hmul
        exact (Rat.mul_lt_mul_right h4L_pos).mp hmul
    rw [hiff_quad]
    constructor
    · intro hquad
      refine ⟨hL2, ?_⟩
      exact Classical.byContradiction fun hgt => by
        have h14 : 14 ≤ L := by omega
        obtain ⟨k, rfl⟩ : ∃ k, L = 14 + k := ⟨L - 14, by omega⟩
        have : 4 * (14 + k) * (14 + k) + 104 = 63 * (14 + k) + (4 * k * k + 49 * k + 6) := by
          grind
        omega
    · intro ⟨_, hL13⟩
      have hcases : L = 2 ∨ L = 3 ∨ L = 4 ∨ L = 5 ∨ L = 6 ∨ L = 7 ∨
                    L = 8 ∨ L = 9 ∨ L = 10 ∨ L = 11 ∨ L = 12 ∨ L = 13 := by omega
      rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl |
                         rfl | rfl | rfl | rfl | rfl | rfl <;> omega

/-- **Single-timeline exception (Paper Section 11.3)**: for `L = 1` and all `T ≥ 3`,
    the stationary Rook strictly exceeds the Knight (`14 > 11.75`). -/
theorem stationary_rook_gt_knight_L1 (T : Nat) (hT : 3 ≤ T) :
    (hyperbox T 1 8 (by omega) (by omega) (by omega)).knightMobility <
    (hyperbox T 1 8 (by omega) (by omega) (by omega)).sliderMobility_ownPast .rook := by
  rw [hyperbox8_stationary_rook T 1 (by omega) (by omega), hyperbox8_knight_L1 T hT,
      Rat.lt_iff_sub_pos]
  have h : (((1 : Nat) : Rat) + 13) - (47 : Rat) / 4 = (9 : Rat) / 4 := by grind
  rw [h]
  exact rat_div_pos (rat_natCast_pos (n := 9) (by omega)) (rat_natCast_pos (n := 4) (by omega))

/-- **Large-timeline crossover (Paper Section 11.3)**: for all `L ≥ 14` and `T ≥ 3`,
    the stationary Rook strictly exceeds the Knight again (`L + 13 > 28.75 - 26/L`). -/
theorem stationary_rook_gt_knight_ge_14 (T L : Nat) (hT : 3 ≤ T) (hL : 14 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).knightMobility <
    (hyperbox T L 8 (by omega) (by omega) (by omega)).sliderMobility_ownPast .rook := by
  rw [hyperbox8_stationary_rook T L (by omega) (by omega),
      hyperbox8_knight_closed T L hT (by omega)]
  have hL_pos : (0 : Rat) < (L : Rat) := rat_natCast_pos (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h4L_pos : (0 : Rat) < 4 * (L : Rat) := Rat.mul_pos (rat_natCast_pos (n := 4) (by omega)) hL_pos
  have hlhs : ((115 : Rat) / 4 - (26 : Rat) / (L : Rat)) * (4 * (L : Rat)) =
              ((115 * L - 104 : Nat) : Rat) := by
    have hsub : ((115 * L - 104 : Nat) : Rat) = 115 * (L : Rat) - 104 := by
      have : (115 * L - 104 : Nat) + 104 = 115 * L := by omega
      have h' : ((115 * L - 104 : Nat) : Rat) + 104 = 115 * (L : Rat) := by exact_mod_cast this
      grind
    rw [hsub]; grind
  have hrhs : ((L : Rat) + 13) * (4 * (L : Rat)) = ((4 * L * L + 52 * L : Nat) : Rat) := by
    simp only [Rat.natCast_add, Rat.natCast_mul]; grind
  apply (Rat.mul_lt_mul_right h4L_pos).mp
  rw [hlhs, hrhs]
  apply rat_natCast_lt_natCast.mpr
  obtain ⟨k, rfl⟩ : ∃ k, L = 14 + k := ⟨L - 14, by omega⟩
  have h1 : 4 * (14 + k) * (14 + k) + 52 * (14 + k) + 104 =
            115 * (14 + k) + (4 * k * k + 49 * k + 6) := by grind
  omega

end FiveDChess
