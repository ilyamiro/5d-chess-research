/-
  FiveDChess.Polycube
  Arbitrary ragged 4D multiverse polycubes (including holes, unequal tips,
  forward time travel, and inactive timelines) and universal machine-checked
  proofs of the spatial-multiverse separation formulas (Paper Sections 7 & 9).
-/
import FiveDChess.Basic

namespace FiveDChess

/-- An arbitrary finite 4D multiverse polycube: a finite set `boards` of `(t, l)` boards
    (each an `n × n` grid) together with a nonempty playable frontier `frontier ⊆ boards`. -/
structure Polycube where
  boards : List BoardCoord
  frontier : List BoardCoord
  n : Nat
  boards_nodup : boards.Nodup
  frontier_nodup : frontier.Nodup
  frontier_nonempty : frontier ≠ []
  frontier_sub : ∀ b ∈ frontier, b ∈ boards
  n_ge_two : 2 ≤ n

namespace Polycube

/-- Decidable board membership test. -/
def hasBoard (P : Polycube) (b : BoardCoord) : Bool :=
  decide (b ∈ P.boards)

/-- Number of boards in the multiverse `|S|`. -/
def numBoards (P : Polycube) : Nat := P.boards.length

/-- Number of playable frontier boards `|F|`. -/
def numFrontier (P : Polycube) : Nat := P.frontier.length

theorem numFrontier_pos (P : Polycube) : 0 < P.numFrontier := by
  unfold numFrontier
  cases h : P.frontier with
  | nil => exact absurd h P.frontier_nonempty
  | cons _ _ => simp

theorem n_pos (P : Polycube) : 0 < P.n := by
  have := P.n_ge_two; omega

theorem frontierSquares_pos (P : Polycube) : 0 < P.n * P.n * P.numFrontier := by
  have h1 := P.n_pos
  have h2 := P.numFrontier_pos
  exact Nat.mul_pos (Nat.mul_pos h1 h1) h2

/-- Safe upper bound on the length of any unobstructed ray in `P`. -/
def maxRayBound (P : Polycube) : Nat := P.n + P.boards.length

/-- Count consecutive valid steps starting from step `k`, bounded by `fuel`. -/
def rayStepsFuel : Nat → (Nat → Bool) → Nat → Nat
  | 0, _, _ => 0
  | fuel + 1, ok, k => if ok k then 1 + rayStepsFuel fuel ok (k + 1) else 0

/-- 1D coordinate validity `0 ≤ c < n`. -/
def inRange (n : Nat) (c : Int) : Bool :=
  decide (0 ≤ c ∧ c < (n : Int))

/-- Unobstructed step check for a single 1D coordinate `(x0, dx)` at step `k`. -/
def axisStepOk (n x0 : Nat) (dx : Int) (k : Nat) : Bool :=
  inRange n ((x0 : Int) + (k : Int) * dx)

/-- Unobstructed step check for the spatial board `(x0, y0, dx, dy)` at step `k`. -/
def spatialStepOk (n x0 y0 : Nat) (dx dy : Int) (k : Nat) : Bool :=
  axisStepOk n x0 dx k && axisStepOk n y0 dy k

/-- Unobstructed step check for the multiverse `(b, μ)` at step `k`. -/
def mvStepOk (P : Polycube) (b : BoardCoord) (μ : Dir2D) (k : Nat) : Bool :=
  P.hasBoard (b.1 + (k : Int) * μ.1, b.2 + (k : Int) * μ.2)

/-- Full 4D step check for `(x0, y0, b, d)` at step `k`. -/
def stepOk4D (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) (k : Nat) : Bool :=
  spatialStepOk P.n x0 y0 d.1 d.2.1 k && P.mvStepOk b (mvProj d) k

/-- Exact unobstructed multiverse ray length `K_μ(b)` along `μ = (dt, dl)`. -/
def mvRaySteps (P : Polycube) (b : BoardCoord) (μ : Dir2D) : Nat :=
  if μ == (0, 0) then P.maxRayBound
  else rayStepsFuel P.maxRayBound (P.mvStepOk b μ) 1

/-- Exact unobstructed 1D spatial ray length from `x0` along `dx ∈ {-1, 0, 1}`. -/
def axisRaySteps (fuel n x0 : Nat) (dx : Int) : Nat :=
  rayStepsFuel fuel (axisStepOk n x0 dx) 1

/-- Exact unobstructed 2D spatial ray length from `(x0, y0)` along `(dx, dy)`. -/
def spatialRaySteps (fuel n x0 y0 : Nat) (dx dy : Int) : Nat :=
  rayStepsFuel fuel (spatialStepOk n x0 y0 dx dy) 1

/-- Exact unobstructed 4D ray length from `(x0, y0, b)` along `d` (ground truth). -/
def raySteps4D (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) : Nat :=
  rayStepsFuel P.maxRayBound (P.stepOk4D x0 y0 b d) 1

/-! ### Core Combinatorial Lemmas for `rayStepsFuel` -/

theorem rayStepsFuel_le (fuel : Nat) (ok : Nat → Bool) (k : Nat) :
    rayStepsFuel fuel ok k ≤ fuel := by
  induction fuel generalizing k with
  | zero => simp [rayStepsFuel]
  | succ f ih =>
    simp only [rayStepsFuel]
    split
    · have := ih (k + 1); omega
    · omega

/-- Conjunction of ray predicates equals minimum of individual ray lengths. -/
theorem rayStepsFuel_and (fuel : Nat) (p q : Nat → Bool) (k : Nat) :
    rayStepsFuel fuel (fun i => p i && q i) k =
    min (rayStepsFuel fuel p k) (rayStepsFuel fuel q k) := by
  induction fuel generalizing k with
  | zero => simp [rayStepsFuel]
  | succ f ih =>
    simp only [rayStepsFuel]
    by_cases hp : p k = true <;> by_cases hq : q k = true <;> simp [hp, hq, ih] <;> omega

/-- If a predicate always holds, `rayStepsFuel` returns the full fuel. -/
theorem rayStepsFuel_const_true (fuel k : Nat) (ok : Nat → Bool)
    (h : ∀ i, k ≤ i → i < k + fuel → ok i = true) :
    rayStepsFuel fuel ok k = fuel := by
  induction fuel generalizing k with
  | zero => rfl
  | succ f ih =>
    simp only [rayStepsFuel]
    have hk : ok k = true := h k (Nat.le_refl k) (by omega)
    rw [hk]
    simp only [ite_true]
    have := ih (k + 1) (fun i hi1 hi2 => h i (by omega) (by omega))
    omega

/-- Layer-cake identity: for any `a, b ≤ M`, `min a b = ∑_{j=0}^{M-1} [j+1 ≤ a] * [j+1 ≤ b]`. -/
theorem min_eq_sum_indicators (M a b : Nat) (ha : a ≤ M) (hb : b ≤ M) :
    min a b = ((List.range M).map fun j =>
      (if j + 1 ≤ a then 1 else 0) * (if j + 1 ≤ b then 1 else 0)).sum := by
  induction M generalizing a b with
  | zero => simp; omega
  | succ m ih =>
    rw [range_succ_sum]
    by_cases h1 : m + 1 ≤ a
    · by_cases h2 : m + 1 ≤ b
      · have ha' : a = m + 1 := by omega
        have hb' : b = m + 1 := by omega
        subst ha'; subst hb'
        have hstep : min m m = ((List.range m).map fun j =>
            (if j + 1 ≤ m then 1 else 0) * (if j + 1 ≤ m then 1 else 0)).sum :=
          ih m m (Nat.le_refl m) (Nat.le_refl m)
        have hcongr :
            ((List.range m).map fun j =>
              (if j + 1 ≤ m + 1 then 1 else 0) * (if j + 1 ≤ m + 1 then 1 else 0)).sum =
            ((List.range m).map fun j =>
              (if j + 1 ≤ m then 1 else 0) * (if j + 1 ≤ m then 1 else 0)).sum := by
          apply sum_map_congr
          intro j hj
          have hj' : j < m := List.mem_range.mp hj
          simp [show j + 1 ≤ m + 1 by omega, show j + 1 ≤ m by omega]
        rw [hcongr, ← hstep]
        simp
      · have hb' : b ≤ m := by omega
        have hstep : min m b = ((List.range m).map fun j =>
            (if j + 1 ≤ m then 1 else 0) * (if j + 1 ≤ b then 1 else 0)).sum :=
          ih m b (Nat.le_refl m) hb'
        have hcongr :
            ((List.range m).map fun j =>
              (if j + 1 ≤ a then 1 else 0) * (if j + 1 ≤ b then 1 else 0)).sum =
            ((List.range m).map fun j =>
              (if j + 1 ≤ m then 1 else 0) * (if j + 1 ≤ b then 1 else 0)).sum := by
          apply sum_map_congr
          intro j hj
          have hj' : j < m := List.mem_range.mp hj
          simp [show j + 1 ≤ a by omega, show j + 1 ≤ m by omega]
        rw [hcongr, ← hstep]
        simp [h2]
        omega
    · have ha' : a ≤ m := by omega
      by_cases h2 : m + 1 ≤ b
      · have hstep : min a m = ((List.range m).map fun j =>
            (if j + 1 ≤ a then 1 else 0) * (if j + 1 ≤ m then 1 else 0)).sum :=
          ih a m ha' (Nat.le_refl m)
        have hcongr :
            ((List.range m).map fun j =>
              (if j + 1 ≤ a then 1 else 0) * (if j + 1 ≤ b then 1 else 0)).sum =
            ((List.range m).map fun j =>
              (if j + 1 ≤ a then 1 else 0) * (if j + 1 ≤ m then 1 else 0)).sum := by
          apply sum_map_congr
          intro j hj
          have hj' : j < m := List.mem_range.mp hj
          simp [show j + 1 ≤ b by omega, show j + 1 ≤ m by omega]
        rw [hcongr, ← hstep]
        simp [h1]
        omega
      · have hb' : b ≤ m := by omega
        rw [← ih a b ha' hb']
        simp [h1, h2]

/-! ### Exact 1D & 2D Spatial Ray Step Counts (`B_a(k, n)`) -/

/-- Closed-form 1D spatial ray length for `dx ∈ {-1, 0, 1}` and `x0 < n ≤ fuel`. -/
theorem axisRaySteps_eq_zero (fuel n x0 : Nat) (hx : x0 < n) :
    axisRaySteps fuel n x0 0 = fuel := by
  unfold axisRaySteps
  apply rayStepsFuel_const_true
  intro i _ _
  simp [axisStepOk, inRange]
  omega

theorem axisRaySteps_eq_pos (fuel n x0 : Nat) (hx : x0 < n) (hf : n ≤ fuel) :
    axisRaySteps fuel n x0 1 = n - 1 - x0 := by
  unfold axisRaySteps
  suffices ∀ (f k : Nat), n ≤ k + f →
      rayStepsFuel f (axisStepOk n x0 1) k = if x0 + k < n then n - (x0 + k) else 0 by
    have h := this fuel 1 (by omega)
    rw [h]
    split <;> omega
  intro f
  induction f with
  | zero =>
    intro k hk
    simp only [rayStepsFuel]
    have : ¬(x0 + k < n) := by omega
    simp [this]
  | succ f' ih =>
    intro k hk
    simp only [rayStepsFuel, axisStepOk, inRange]
    have hcond : (0 ≤ (x0 : Int) + (k : Int) * 1 ∧ (x0 : Int) + (k : Int) * 1 < (n : Int)) ↔ x0 + k < n := by omega
    by_cases h : x0 + k < n
    · have htrue : decide (0 ≤ (x0 : Int) + (k : Int) * 1 ∧ (x0 : Int) + (k : Int) * 1 < (n : Int)) = true :=
        decide_eq_true (hcond.mpr h)
      simp only [htrue, ite_true, h, ih (k + 1) (by omega)]
      split <;> omega
    · have hfalse : decide (0 ≤ (x0 : Int) + (k : Int) * 1 ∧ (x0 : Int) + (k : Int) * 1 < (n : Int)) = false :=
        decide_eq_false (fun hc => h (hcond.mp hc))
      simp only [hfalse, Bool.false_eq_true, ite_false, h]

theorem axisRaySteps_eq_neg (fuel n x0 : Nat) (hx : x0 < n) (hf : n ≤ fuel) :
    axisRaySteps fuel n x0 (-1) = x0 := by
  unfold axisRaySteps
  suffices ∀ (f k : Nat), x0 + 1 ≤ k + f → k ≥ 1 →
      rayStepsFuel f (axisStepOk n x0 (-1)) k = if k ≤ x0 then x0 + 1 - k else 0 by
    have h := this fuel 1 (by omega) (by omega)
    rw [h]
    split <;> omega
  intro f
  induction f with
  | zero =>
    intro k hk _
    simp only [rayStepsFuel]
    have : ¬(k ≤ x0) := by omega
    simp [this]
  | succ f' ih =>
    intro k hk hk1
    simp only [rayStepsFuel, axisStepOk, inRange]
    have hcond : (0 ≤ (x0 : Int) + (k : Int) * (-1) ∧ (x0 : Int) + (k : Int) * (-1) < (n : Int)) ↔ k ≤ x0 := by omega
    by_cases h : k ≤ x0
    · have htrue : decide (0 ≤ (x0 : Int) + (k : Int) * (-1) ∧ (x0 : Int) + (k : Int) * (-1) < (n : Int)) = true :=
        decide_eq_true (hcond.mpr h)
      simp only [htrue, ite_true, h, ih (k + 1) (by omega) (by omega)]
      split <;> omega
    · have hfalse : decide (0 ≤ (x0 : Int) + (k : Int) * (-1) ∧ (x0 : Int) + (k : Int) * (-1) < (n : Int)) = false :=
        decide_eq_false (fun hc => h (hcond.mp hc))
      simp only [hfalse, Bool.false_eq_true, ite_false, h]

/-- Count of starting positions `x0 < n` from which `k` steps along `dx ∈ {-1, 0, 1}` fit. -/
def axisFitCount (n : Nat) (dx : Int) (k : Nat) : Nat :=
  if dx == 0 then n else n - k

theorem sum_axisRay_indicator (fuel n k : Nat) (dx : Int)
    (hdx : dx = -1 ∨ dx = 0 ∨ dx = 1) (_hk1 : 1 ≤ k) (hkf : k ≤ fuel) (hfn : n ≤ fuel) :
    ((List.range n).map fun x0 => if k ≤ axisRaySteps fuel n x0 dx then 1 else 0).sum =
    axisFitCount n dx k := by
  rcases hdx with rfl | rfl | rfl
  · -- dx = -1: k ≤ x0 for x0 ∈ [0, n) -> exactly n - k values
    have hcongr :
        ((List.range n).map fun x0 => if k ≤ axisRaySteps fuel n x0 (-1) then 1 else 0).sum =
        ((List.range n).map fun x0 => if k ≤ x0 then 1 else 0).sum := by
      apply sum_map_congr
      intro x0 hx0
      rw [axisRaySteps_eq_neg fuel n x0 (List.mem_range.mp hx0) hfn]
    rw [hcongr]
    simp only [axisFitCount, show ((-1 : Int) == 0) = false by decide]
    clear hcongr hfn hkf _hk1
    induction n with
    | zero => simp
    | succ m ih =>
      rw [range_succ_sum, ih]
      by_cases hkm : k ≤ m
      · simp [hkm]; omega
      · simp [hkm]; omega
  · -- dx = 0: always fits since k ≤ fuel
    have hcongr :
        ((List.range n).map fun x0 => if k ≤ axisRaySteps fuel n x0 0 then 1 else 0).sum =
        ((List.range n).map fun _ => 1).sum := by
      apply sum_map_congr
      intro x0 hx0
      rw [axisRaySteps_eq_zero fuel n x0 (List.mem_range.mp hx0)]
      simp [hkf]
    rw [hcongr, sum_map_const]
    simp [axisFitCount]
  · -- dx = 1: k ≤ n - 1 - x0 iff x0 + k < n -> exactly n - k values
    have hcongr :
        ((List.range n).map fun x0 => if k ≤ axisRaySteps fuel n x0 1 then 1 else 0).sum =
        ((List.range n).map fun x0 => if x0 < n - k then 1 else 0).sum := by
      apply sum_map_congr
      intro x0 hx0
      have hx : x0 < n := List.mem_range.mp hx0
      rw [axisRaySteps_eq_pos fuel n x0 hx hfn]
      have : k ≤ n - 1 - x0 ↔ x0 < n - k := by omega
      simp [this]
    rw [hcongr]
    simp only [axisFitCount, show ((1 : Int) == 0) = false by decide]
    suffices ∀ m c : Nat, c ≤ m → ((List.range m).map fun x => if x < c then 1 else 0).sum = c by
      exact this n (n - k) (Nat.sub_le n k)
    intro m
    induction m with
    | zero => intro c hc; simp; omega
    | succ m' ih =>
      intro c hc
      rw [range_succ_sum]
      by_cases hcm : c ≤ m'
      · rw [ih c hcm]; simp [show ¬(m' < c) by omega]
      · have hce : c = m' + 1 := by omega
        subst hce
        have h1 : ((List.range m').map fun x => if x < m' + 1 then 1 else 0).sum =
            ((List.range m').map fun _ => 1).sum := by
          apply sum_map_congr
          intro x hx
          have : x < m' := List.mem_range.mp hx
          simp [show x < m' + 1 by omega]
        rw [h1, sum_map_const]; simp

/-- Spatial factor `B_a(k, n)` from Paper Section 7.2:
    `B_0(k, n) = n²`, `B_1(k, n) = n(n - k)`, `B_2(k, n) = (n - k)²`. -/
def spatialFactor (a k n : Nat) : Nat :=
  match a with
  | 0 => n * n
  | 1 => n * (n - k)
  | _ => (n - k) * (n - k)

theorem spatialFactor_eq_axisFit_mul (n k : Nat) (dx dy : Int)
    (hdx : dx = -1 ∨ dx = 0 ∨ dx = 1) (hdy : dy = -1 ∨ dy = 0 ∨ dy = 1) :
    axisFitCount n dx k * axisFitCount n dy k =
    spatialFactor (dx.natAbs + dy.natAbs) k n := by
  rcases hdx with rfl | rfl | rfl <;> rcases hdy with rfl | rfl | rfl <;>
    simp [axisFitCount, spatialFactor, Nat.mul_comm]

/-- Sum of spatial ray indicators over all `n²` squares equals `B_a(k, n)`. -/
theorem sum_spatialRay_indicator (fuel n k : Nat) (dx dy : Int)
    (hdx : dx = -1 ∨ dx = 0 ∨ dx = 1) (hdy : dy = -1 ∨ dy = 0 ∨ dy = 1)
    (hk1 : 1 ≤ k) (hkf : k ≤ fuel) (hfn : n ≤ fuel) :
    ((List.range n).map fun x0 =>
      ((List.range n).map fun y0 =>
        if k ≤ spatialRaySteps fuel n x0 y0 dx dy then 1 else 0).sum).sum =
    spatialFactor (dx.natAbs + dy.natAbs) k n := by
  have hsplit : ∀ x0 y0,
      (if k ≤ spatialRaySteps fuel n x0 y0 dx dy then 1 else 0) =
      (if k ≤ axisRaySteps fuel n x0 dx then 1 else 0) *
      (if k ≤ axisRaySteps fuel n y0 dy then 1 else 0) := by
    intro x0 y0
    unfold spatialRaySteps spatialStepOk
    rw [rayStepsFuel_and]
    change (if k ≤ min (axisRaySteps fuel n x0 dx) (axisRaySteps fuel n y0 dy) then 1 else 0) = _
    by_cases h1 : k ≤ axisRaySteps fuel n x0 dx <;>
    by_cases h2 : k ≤ axisRaySteps fuel n y0 dy <;>
    simp [h1, h2, Nat.le_min]
  have hstep1 :
      ((List.range n).map fun x0 =>
        ((List.range n).map fun y0 =>
          if k ≤ spatialRaySteps fuel n x0 y0 dx dy then 1 else 0).sum).sum =
      ((List.range n).map fun x0 =>
        (if k ≤ axisRaySteps fuel n x0 dx then 1 else 0) *
        ((List.range n).map fun y0 =>
          if k ≤ axisRaySteps fuel n y0 dy then 1 else 0).sum).sum := by
    apply sum_map_congr
    intro x0 _
    rw [← sum_map_mul_left]
    apply sum_map_congr
    intro y0 _
    exact hsplit x0 y0
  rw [hstep1, sum_map_mul_right]
  rw [sum_axisRay_indicator fuel n k dx hdx hk1 hkf hfn]
  rw [sum_axisRay_indicator fuel n k dy hdy hk1 hkf hfn]
  exact spatialFactor_eq_axisFit_mul n k dx dy hdx hdy

/-! ### Multiverse Ray Counts `W_μ(k)` and Jump Hits `J_μ * |F|` -/

/-- `W_μ(k; F, S)`: number of frontier boards in `P` from which at least `k` unobstructed
    steps along `μ` stay in `S`. -/
def rayCount (P : Polycube) (μ : Dir2D) (k : Nat) : Nat :=
  (P.frontier.map fun b => if k ≤ P.mvRaySteps b μ then 1 else 0).sum

/-- Number of frontier boards `b ∈ F` such that `b + μ ∈ S` (equals `|F| * J_μ`). -/
def jumpHits (P : Polycube) (μ : Dir2D) : Nat :=
  (P.frontier.map fun b => if P.hasBoard (b.1 + μ.1, b.2 + μ.2) then 1 else 0).sum

/-- Exact rational jump fraction `J_μ = jumpHits(μ) / |F|`. -/
def jumpFraction (P : Polycube) (μ : Dir2D) : Rat :=
  (P.jumpHits μ : Rat) / (P.numFrontier : Rat)

/-- Total unobstructed multiverse ray lengths across the frontier `∑_{b ∈ F} K_μ(b)`. -/
def totalRayLength (P : Polycube) (μ : Dir2D) : Nat :=
  (P.frontier.map fun b => P.mvRaySteps b μ).sum

/-- Mean unobstructed multiverse ray length along `μ` across `F`. -/
def meanRayLength (P : Polycube) (μ : Dir2D) : Rat :=
  (P.totalRayLength μ : Rat) / (P.numFrontier : Rat)

theorem mvRaySteps_eq_fuel (P : Polycube) (b : BoardCoord) (hb : b ∈ P.frontier) (μ : Dir2D) :
    P.mvRaySteps b μ = rayStepsFuel P.maxRayBound (P.mvStepOk b μ) 1 := by
  unfold mvRaySteps
  by_cases hμ : μ = (0, 0)
  · subst hμ
    simp only [beq_self_eq_true, ite_true]
    symm
    apply rayStepsFuel_const_true
    intro i _ _
    simp [mvStepOk, hasBoard, P.frontier_sub b hb]
  · simp [hμ]

theorem mvRaySteps_le_bound (P : Polycube) (b : BoardCoord) (μ : Dir2D) :
    P.mvRaySteps b μ ≤ P.maxRayBound := by
  unfold mvRaySteps
  split
  · exact Nat.le_refl _
  · exact rayStepsFuel_le _ _ _

/-! ### Ground-Truth Empty-Board Move Totals & Universal Separation Theorems (Section 7) -/

/-- Ground-truth total empty-board moves across all `n² |F|` frontier squares for a slider. -/
def totalSliderMoves (P : Polycube) (p : SliderPiece) : Nat :=
  (P.frontier.map fun b =>
    ((List.range P.n).map fun x0 =>
      ((List.range P.n).map fun y0 =>
        ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum).sum

/-- Exact rational average empty-board mobility `M̄(p; F, S)` for a sliding piece. -/
def sliderMobility (P : Polycube) (p : SliderPiece) : Rat :=
  (P.totalSliderMoves p : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

/-- Factorized formula numerator from Paper Section 7.2:
    `∑_{d ∈ dirs(p)} ∑_{k=1}^{maxRayBound} B_{a(d)}(k, n) * W_{μ(d)}(k; F, S)`. -/
def factorizedSliderTotal (P : Polycube) (p : SliderPiece) : Nat :=
  ((sliderDirs p).map fun d =>
    ((List.range P.maxRayBound).map fun j =>
      spatialFactor (spatialDegree d) (j + 1) P.n * P.rayCount (mvProj d) (j + 1)).sum).sum

/-- Every direction in `allDirs4D` has coordinates in `{-1, 0, 1}`. -/
theorem allDirs4D_coords (d : Dir4D) (hd : d ∈ allDirs4D) :
    (d.1 = -1 ∨ d.1 = 0 ∨ d.1 = 1) ∧
    (d.2.1 = -1 ∨ d.2.1 = 0 ∨ d.2.1 = 1) ∧
    (d.2.2.1 = -1 ∨ d.2.2.1 = 0 ∨ d.2.2.1 = 1) ∧
    (d.2.2.2 = -1 ∨ d.2.2.2 = 0 ∨ d.2.2.2 = 1) := by
  have h : ∀ d ∈ allDirs4D,
      (d.1 = -1 ∨ d.1 = 0 ∨ d.1 = 1) ∧
      (d.2.1 = -1 ∨ d.2.1 = 0 ∨ d.2.1 = 1) ∧
      (d.2.2.1 = -1 ∨ d.2.2.1 = 0 ∨ d.2.2.1 = 1) ∧
      (d.2.2.2 = -1 ∨ d.2.2.2 = 0 ∨ d.2.2.2 = 1) := by decide
  exact h d hd

theorem sliderDirs_mem_allDirs4D (p : SliderPiece) (d : Dir4D) (hd : d ∈ sliderDirs p) :
    d ∈ allDirs4D := by
  have h : ∀ d ∈ sliderDirs p, d ∈ allDirs4D := by
    cases p <;> decide
  exact h d hd

/-- **Paper Section 7.2 — Universal Spatial-Multiverse Factorization Theorem (exact in `ℕ`)**.
    For ANY finite multiverse polycube `(S, F)` (including holes, staggered tips, forward time
    travel, and inactive timelines) and ANY board dimension `n ≥ 2`, the ground-truth
    square-by-square move total equals the exact separated formula
    `∑_d ∑_k B_{a(d)}(k, n) * W_{μ(d)}(k)`. -/
theorem slider_factorization_total (P : Polycube) (p : SliderPiece) :
    P.totalSliderMoves p = P.factorizedSliderTotal p := by
  unfold totalSliderMoves factorizedSliderTotal
  -- Pull `d` to the outermost sum via Fubini (`sum_swap`)
  have hswap1 : ∀ b,
      ((List.range P.n).map fun x0 =>
        ((List.range P.n).map fun y0 =>
          ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum =
      ((sliderDirs p).map fun d =>
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum := by
    intro b
    calc ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum
        = ((List.range P.n).map fun x0 =>
            ((sliderDirs p).map fun d =>
              ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum := by
          apply sum_map_congr; intro x0 _; exact sum_swap _ _ _
      _ = ((sliderDirs p).map fun d =>
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum :=
          sum_swap _ _ _
  calc (P.frontier.map fun b =>
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              ((sliderDirs p).map fun d => P.raySteps4D x0 y0 b d).sum).sum).sum).sum
      = (P.frontier.map fun b =>
          ((sliderDirs p).map fun d =>
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum).sum := by
        apply sum_map_congr; intro b _; exact hswap1 b
    _ = ((sliderDirs p).map fun d =>
          (P.frontier.map fun b =>
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum).sum :=
        sum_swap _ _ _
    _ = ((sliderDirs p).map fun d =>
          ((List.range P.maxRayBound).map fun j =>
            spatialFactor (spatialDegree d) (j + 1) P.n * P.rayCount (mvProj d) (j + 1)).sum).sum := by
        apply sum_map_congr
        intro d hd
        have hcoords := allDirs4D_coords d (sliderDirs_mem_allDirs4D p d hd)
        have hdx := hcoords.1
        have hdy := hcoords.2.1
        -- Rewrite each `raySteps4D` using layer-cake sum over `j ∈ range maxRayBound`
        have hray : ∀ b ∈ P.frontier, ∀ x0 y0,
            P.raySteps4D x0 y0 b d =
            ((List.range P.maxRayBound).map fun j =>
              (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
              (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum := by
          intro b hb x0 y0
          unfold raySteps4D stepOk4D
          rw [rayStepsFuel_and]
          change min (spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1)
                     (rayStepsFuel P.maxRayBound (P.mvStepOk b (mvProj d)) 1) = _
          rw [← P.mvRaySteps_eq_fuel b hb (mvProj d)]
          exact min_eq_sum_indicators P.maxRayBound _ _
            (rayStepsFuel_le _ _ _) (P.mvRaySteps_le_bound b (mvProj d))
        -- Pull `j` outside `b`, `x0`, `y0`
        calc (P.frontier.map fun b =>
                ((List.range P.n).map fun x0 =>
                  ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum).sum
            = (P.frontier.map fun b =>
                ((List.range P.maxRayBound).map fun j =>
                  ((List.range P.n).map fun x0 =>
                    ((List.range P.n).map fun y0 =>
                      (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum).sum).sum := by
              apply sum_map_congr; intro b hb
              calc ((List.range P.n).map fun x0 =>
                      ((List.range P.n).map fun y0 => P.raySteps4D x0 y0 b d).sum).sum
                  = ((List.range P.n).map fun x0 =>
                      ((List.range P.n).map fun y0 =>
                        ((List.range P.maxRayBound).map fun j =>
                          (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                          (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum).sum := by
                    apply sum_map_congr; intro x0 _
                    apply sum_map_congr; intro y0 _
                    exact hray b hb x0 y0
                _ = ((List.range P.n).map fun x0 =>
                      ((List.range P.maxRayBound).map fun j =>
                        ((List.range P.n).map fun y0 =>
                          (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                          (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum).sum := by
                    apply sum_map_congr; intro x0 _; exact sum_swap _ _ _
                _ = _ := sum_swap _ _ _
          _ = ((List.range P.maxRayBound).map fun j =>
                (P.frontier.map fun b =>
                  ((List.range P.n).map fun x0 =>
                    ((List.range P.n).map fun y0 =>
                      (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum).sum).sum :=
              sum_swap _ _ _
          _ = ((List.range P.maxRayBound).map fun j =>
                spatialFactor (spatialDegree d) (j + 1) P.n * P.rayCount (mvProj d) (j + 1)).sum := by
              apply sum_map_congr; intro j hj
              have hj' : j < P.maxRayBound := List.mem_range.mp hj
              have hfn : P.n ≤ P.maxRayBound := by unfold maxRayBound; omega
              have hsp := sum_spatialRay_indicator P.maxRayBound P.n (j + 1) d.1 d.2.1
                hdx hdy (by omega) (by omega) hfn
              have hinner : ∀ b,
                  ((List.range P.n).map fun x0 =>
                    ((List.range P.n).map fun y0 =>
                      (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum =
                  spatialFactor (spatialDegree d) (j + 1) P.n *
                  (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0) := by
                intro b
                calc ((List.range P.n).map fun x0 =>
                        ((List.range P.n).map fun y0 =>
                          (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                          (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum
                    = ((List.range P.n).map fun x0 =>
                        ((List.range P.n).map fun y0 =>
                          if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0).sum *
                        (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum := by
                      apply sum_map_congr; intro x0 _
                      rw [sum_map_mul_right]
                  _ = ((List.range P.n).map fun x0 =>
                        ((List.range P.n).map fun y0 =>
                          if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0).sum).sum *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0) :=
                      sum_map_mul_right _ _ _
                  _ = spatialFactor (spatialDegree d) (j + 1) P.n *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0) := by
                      rw [hsp]; rfl
              calc (P.frontier.map fun b =>
                      ((List.range P.n).map fun x0 =>
                        ((List.range P.n).map fun y0 =>
                          (if j + 1 ≤ spatialRaySteps P.maxRayBound P.n x0 y0 d.1 d.2.1 then 1 else 0) *
                          (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum).sum).sum
                  = (P.frontier.map fun b =>
                      spatialFactor (spatialDegree d) (j + 1) P.n *
                      (if j + 1 ≤ P.mvRaySteps b (mvProj d) then 1 else 0)).sum := by
                    apply sum_map_congr; intro b _; exact hinner b
                _ = spatialFactor (spatialDegree d) (j + 1) P.n * P.rayCount (mvProj d) (j + 1) := by
                    rw [sum_map_mul_left]; rfl

/-- Exact rational form of Paper Section 7.2:
    `M̄(p; F, S) = (1 / (n² |F|)) * ∑_d ∑_k B_{a(d)}(k, n) * W_{μ(d)}(k)`. -/
theorem slider_factorization (P : Polycube) (p : SliderPiece) :
    P.sliderMobility p =
    (P.factorizedSliderTotal p : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat) := by
  unfold sliderMobility
  rw [P.slider_factorization_total p]

/-- Exact additivity of Queen mobility (`Q = R + B + U + D`) on EVERY polycube. -/
theorem queen_total_additivity (P : Polycube) :
    P.totalSliderMoves .queen =
    P.totalSliderMoves .rook + P.totalSliderMoves .bishop +
    P.totalSliderMoves .unicorn + P.totalSliderMoves .dragon := by
  simp only [totalSliderMoves, sliderDirs, SliderPiece.degrees, List.flatMap_cons, List.flatMap_nil,
    List.append_nil, sum_map_append, sum_map_add]
  omega

theorem queen_mobility_additivity (P : Polycube) :
    P.sliderMobility .queen =
    P.sliderMobility .rook + P.sliderMobility .bishop +
    P.sliderMobility .unicorn + P.sliderMobility .dragon := by
  unfold sliderMobility
  rw [P.queen_total_additivity]
  have hd : ((P.n * P.n * P.numFrontier : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt P.frontierSquares_pos)
  simp only [Rat.natCast_add]
  grind

/-- Exact additivity of Princess mobility (`Pr = R + B`) on EVERY polycube. -/
theorem princess_total_additivity (P : Polycube) :
    P.totalSliderMoves .princess =
    P.totalSliderMoves .rook + P.totalSliderMoves .bishop := by
  simp only [totalSliderMoves, sliderDirs, SliderPiece.degrees, List.flatMap_cons, List.flatMap_nil,
    List.append_nil, sum_map_append, sum_map_add]

theorem princess_mobility_additivity (P : Polycube) :
    P.sliderMobility .princess =
    P.sliderMobility .rook + P.sliderMobility .bishop := by
  unfold sliderMobility
  rw [P.princess_total_additivity]
  have hd : ((P.n * P.n * P.numFrontier : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt P.frontierSquares_pos)
  simp only [Rat.natCast_add]
  grind

/-! ### Exact King, Knight, Pawn, and Brawn Factorization Theorems (Sections 7.3 & 9) -/

/-- Single-step move validity from `(x0, y0, b)` by offset `d`. -/
def singleStepOk (P : Polycube) (x0 y0 : Nat) (b : BoardCoord) (d : Dir4D) : Bool :=
  inRange P.n ((x0 : Int) + d.1) &&
  inRange P.n ((y0 : Int) + d.2.1) &&
  P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2)

/-- Generic total single-step/jump moves over all `n² |F|` frontier squares for a direction list. -/
def totalJumpMoves (P : Polycube) (dirs : List Dir4D) : Nat :=
  (P.frontier.map fun b =>
    ((List.range P.n).map fun x0 =>
      ((List.range P.n).map fun y0 =>
        (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum

/-- Count of `x ∈ [0, n)` with `0 ≤ x + dx < n` equals `n - |dx|` for any `dx : Int`. -/
theorem sum_inRange_shift (n : Nat) (dx : Int) :
    ((List.range n).map fun (x : Nat) => if inRange n ((x : Int) + dx) then 1 else 0).sum =
    n - dx.natAbs := by
  by_cases h0 : 0 ≤ dx
  · -- dx ≥ 0: 0 ≤ x + dx < n iff x < n - dx.natAbs
    have hcongr :
        ((List.range n).map fun (x : Nat) => if inRange n ((x : Int) + dx) then 1 else 0).sum =
        ((List.range n).map fun (x : Nat) => if x < n - dx.natAbs then 1 else 0).sum := by
      apply sum_map_congr; intro x hx
      have hx' : x < n := List.mem_range.mp hx
      unfold inRange
      have : (0 ≤ (x : Int) + dx ∧ (x : Int) + dx < (n : Int)) ↔ x < n - dx.natAbs := by omega
      by_cases hc : x < n - dx.natAbs
      · simp [decide_eq_true (this.mpr hc), hc]
      · simp [decide_eq_false (fun h => hc (this.mp h)), hc]
    rw [hcongr]
    suffices ∀ m c : Nat, c ≤ m → ((List.range m).map fun x => if x < c then 1 else 0).sum = c by
      exact this n (n - dx.natAbs) (Nat.sub_le n _)
    intro m
    induction m with
    | zero => intro c hc; simp; omega
    | succ m' ih =>
      intro c hc
      rw [range_succ_sum]
      by_cases hcm : c ≤ m'
      · rw [ih c hcm]; simp [show ¬(m' < c) by omega]
      · have hce : c = m' + 1 := by omega
        subst hce
        have h1 : ((List.range m').map fun x => if x < m' + 1 then 1 else 0).sum =
            ((List.range m').map fun _ => 1).sum := by
          apply sum_map_congr; intro x hx
          have : x < m' := List.mem_range.mp hx
          simp [show x < m' + 1 by omega]
        rw [h1, sum_map_const]; simp
  · -- dx < 0: 0 ≤ x + dx < n iff dx.natAbs ≤ x (since x < n)
    have hcongr :
        ((List.range n).map fun (x : Nat) => if inRange n ((x : Int) + dx) then 1 else 0).sum =
        ((List.range n).map fun (x : Nat) => if dx.natAbs ≤ x then 1 else 0).sum := by
      apply sum_map_congr; intro x hx
      have hx' : x < n := List.mem_range.mp hx
      unfold inRange
      have : (0 ≤ (x : Int) + dx ∧ (x : Int) + dx < (n : Int)) ↔ dx.natAbs ≤ x := by omega
      by_cases hc : dx.natAbs ≤ x
      · simp [decide_eq_true (this.mpr hc), hc]
      · simp [decide_eq_false (fun h => hc (this.mp h)), hc]
    rw [hcongr]
    clear hcongr h0
    generalize dx.natAbs = k
    induction n with
    | zero => simp
    | succ m ih =>
      rw [range_succ_sum, ih]
      by_cases hkm : k ≤ m
      · simp [hkm]; omega
      · simp [hkm]; omega

/-- Universal single-step / jump factorization for ANY list of 4D offsets `dirs`:
    `totalJumpMoves P dirs = ∑_{d ∈ dirs} (n - |dx|) * (n - |dy|) * jumpHits(dt, dl)`. -/
theorem totalJumpMoves_factorization (P : Polycube) (dirs : List Dir4D) :
    P.totalJumpMoves dirs =
    (dirs.map fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum := by
  unfold totalJumpMoves
  have hswap1 : ∀ b,
      ((List.range P.n).map fun x0 =>
        ((List.range P.n).map fun y0 =>
          (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum =
      (dirs.map fun d =>
        ((List.range P.n).map fun x0 =>
          ((List.range P.n).map fun y0 =>
            if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum := by
    intro b
    calc ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum
        = ((List.range P.n).map fun x0 =>
            (dirs.map fun d =>
              ((List.range P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum := by
          apply sum_map_congr; intro x0 _; exact sum_swap _ _ _
      _ = _ := sum_swap _ _ _
  calc (P.frontier.map fun b =>
          ((List.range P.n).map fun x0 =>
            ((List.range P.n).map fun y0 =>
              (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum
      = (P.frontier.map fun b =>
          (dirs.map fun d =>
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum := by
        apply sum_map_congr; intro b _; exact hswap1 b
    _ = (dirs.map fun d =>
          (P.frontier.map fun b =>
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum :=
        sum_swap _ _ _
    _ = (dirs.map fun d =>
          (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum := by
        apply sum_map_congr; intro d _
        have hboard : ∀ b,
            ((List.range P.n).map fun x0 =>
              ((List.range P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum =
            (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) *
            (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0) := by
          intro b
          have hfact : ∀ x0 y0,
              (if P.singleStepOk x0 y0 b d then 1 else 0) =
              (if inRange P.n ((x0 : Int) + d.1) then 1 else 0) *
              ((if inRange P.n ((y0 : Int) + d.2.1) then 1 else 0) *
               (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) := by
            intro x0 y0
            unfold singleStepOk
            cases inRange P.n ((x0 : Int) + d.1) <;>
            cases inRange P.n ((y0 : Int) + d.2.1) <;>
            cases P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) <;> rfl
          calc ((List.range P.n).map fun x0 =>
                  ((List.range P.n).map fun y0 =>
                    if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum
              = ((List.range P.n).map fun (x0 : Nat) =>
                  (if inRange P.n ((x0 : Int) + d.1) then 1 else 0) *
                  (((List.range P.n).map fun (y0 : Nat) =>
                    if inRange P.n ((y0 : Int) + d.2.1) then 1 else 0).sum *
                   (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0))).sum := by
                apply sum_map_congr; intro x0 _
                rw [← sum_map_mul_right, ← sum_map_mul_left]
                apply sum_map_congr; intro y0 _; exact hfact x0 y0
            _ = ((List.range P.n).map fun (x0 : Nat) =>
                  if inRange P.n ((x0 : Int) + d.1) then 1 else 0).sum *
                (((List.range P.n).map fun (y0 : Nat) =>
                  if inRange P.n ((y0 : Int) + d.2.1) then 1 else 0).sum *
                 (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) :=
                sum_map_mul_right _ _ _
            _ = (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) *
                (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0) := by
                rw [sum_inRange_shift, sum_inRange_shift, Nat.mul_assoc]
        calc (P.frontier.map fun b =>
                ((List.range P.n).map fun x0 =>
                  ((List.range P.n).map fun y0 =>
                    if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum
            = (P.frontier.map fun b =>
                (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) *
                (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)).sum := by
              apply sum_map_congr; intro b _; exact hboard b
          _ = (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d) := by
              rw [sum_map_mul_left]; rfl

theorem jumpHits_zero (P : Polycube) : P.jumpHits (0, 0) = P.numFrontier := by
  unfold jumpHits numFrontier
  have h : (P.frontier.map fun b => if P.hasBoard (b.1 + 0, b.2 + 0) then 1 else 0).sum =
           (P.frontier.map fun _ => 1).sum := by
    apply sum_map_congr; intro b hb
    simp [hasBoard, P.frontier_sub b hb]
  rw [h, sum_map_const]; simp

/-- Ground-truth total King moves across all `n² |F|` frontier squares. -/
def totalKingMoves (P : Polycube) : Nat := P.totalJumpMoves allDirs4D

/-- Exact rational King mobility `M̄(K; F, S)`. -/
def kingMobility (P : Polycube) : Rat :=
  (P.totalKingMoves : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

/-- Helper: exact sum of `(n - |dx|) * (n - |dy|) * f(dt, dl)` over all 81 tuples in `{-1, 0, 1}^4`. -/
theorem sum_signs3_4d (n : Nat) (hn : 2 ≤ n) (f : Dir2D → Nat) :
    ((signs3.flatMap fun dx =>
       signs3.flatMap fun dy =>
         signs3.flatMap fun dt =>
           signs3.map fun dl => (dx, dy, dt, dl)).map
      fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum =
    (3 * n - 2) * (3 * n - 2) *
      (f (0, 0) + (mvUnitDirs.map f).sum) := by
  have h1d : (signs3.map fun c => n - c.natAbs).sum = 3 * n - 2 := by
    simp only [signs3, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg, Nat.sub_zero]
    omega
  have hmv : ((signs3.flatMap fun dt => signs3.map fun dl => (dt, dl)).map f).sum =
      f (0, 0) + (mvUnitDirs.map f).sum := by
    have hmveq : mvUnitDirs = [(-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1)] := by decide
    have halleq : (signs3.flatMap fun dt => signs3.map fun dl => (dt, dl)) =
        [(-1,-1), (-1,0), (-1,1), (0,-1), (0,0), (0,1), (1,-1), (1,0), (1,1)] := by decide
    rw [hmveq, halleq]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    omega
  rw [sum_map_flatMap]
  have hdx : ∀ dx,
      ((signs3.flatMap fun dy =>
          signs3.flatMap fun dt =>
            signs3.map fun dl => (dx, dy, dt, dl)).map
        fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum =
      (n - dx.natAbs) * ((3 * n - 2) * (f (0, 0) + (mvUnitDirs.map f).sum)) := by
    intro dx
    rw [sum_map_flatMap]
    have hdy : ∀ dy,
        ((signs3.flatMap fun dt => signs3.map fun dl => (dx, dy, dt, dl)).map
          fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum =
        (n - dy.natAbs) * ((n - dx.natAbs) * (f (0, 0) + (mvUnitDirs.map f).sum)) := by
      intro dy
      have hinner :
          ((signs3.flatMap fun dt => signs3.map fun dl => (dx, dy, dt, dl)).map
            fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum =
          (n - dx.natAbs) * (n - dy.natAbs) *
            ((signs3.flatMap fun dt => signs3.map fun dl => (dt, dl)).map f).sum := by
        rw [sum_map_flatMap, sum_map_flatMap, ← sum_map_mul_left]
        apply sum_map_congr; intro dt _
        rw [List.map_map, List.map_map, ← sum_map_mul_left]
        rfl
      rw [hinner, hmv]
      grind
    calc (signs3.map fun dy =>
            ((signs3.flatMap fun dt => signs3.map fun dl => (dx, dy, dt, dl)).map
              fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum).sum
        = (signs3.map fun dy =>
            (n - dy.natAbs) * ((n - dx.natAbs) * (f (0, 0) + (mvUnitDirs.map f).sum))).sum := by
          apply sum_map_congr; intro dy _; exact hdy dy
      _ = (signs3.map fun dy => n - dy.natAbs).sum *
            ((n - dx.natAbs) * (f (0, 0) + (mvUnitDirs.map f).sum)) :=
          sum_map_mul_right _ _ _
      _ = (n - dx.natAbs) * ((3 * n - 2) * (f (0, 0) + (mvUnitDirs.map f).sum)) := by
          rw [h1d, Nat.mul_left_comm]
  calc (signs3.map fun dx =>
          ((signs3.flatMap fun dy =>
              signs3.flatMap fun dt =>
                signs3.map fun dl => (dx, dy, dt, dl)).map
            fun d => (n - d.1.natAbs) * (n - d.2.1.natAbs) * f (mvProj d)).sum).sum
      = (signs3.map fun dx =>
          (n - dx.natAbs) * ((3 * n - 2) * (f (0, 0) + (mvUnitDirs.map f).sum))).sum := by
        apply sum_map_congr; intro dx _; exact hdx dx
    _ = (signs3.map fun dx => n - dx.natAbs).sum *
          ((3 * n - 2) * (f (0, 0) + (mvUnitDirs.map f).sum)) :=
        sum_map_mul_right _ _ _
    _ = (3 * n - 2) * (3 * n - 2) * (f (0, 0) + (mvUnitDirs.map f).sum) := by
        rw [h1d, Nat.mul_assoc]

/-- Helper: filtering out the single zero tuple `(0, 0, 0, 0)` from `{-1,0,1}^4`
    reduces any sum by `g (0, 0, 0, 0)`. -/
theorem sum_allDirs4D_add_zero (g : Dir4D → Nat) :
    (allDirs4D.map g).sum + g (0, 0, 0, 0) =
    ((signs3.flatMap fun dx =>
        signs3.flatMap fun dy =>
          signs3.flatMap fun dt =>
            signs3.map fun dl => (dx, dy, dt, dl)).map g).sum := by
  unfold allDirs4D
  generalize hL : (signs3.flatMap fun dx =>
      signs3.flatMap fun dy =>
        signs3.flatMap fun dt =>
          signs3.map fun dl => (dx, dy, dt, dl)) = L
  have hcount : (L.filter fun d => d == (0, 0, 0, 0)).length = 1 := by
    subst hL; decide
  clear hL
  suffices ∀ (xs : List Dir4D),
      ((xs.filter fun d => d != (0, 0, 0, 0)).map g).sum +
      (xs.filter fun d => d == (0, 0, 0, 0)).length * g (0, 0, 0, 0) =
      (xs.map g).sum by
    have h := this L
    rw [hcount, Nat.one_mul] at h
    exact h
  intro xs
  induction xs with
  | nil => simp
  | cons x xs ih =>
    by_cases hx : x = (0, 0, 0, 0)
    · subst hx
      simp [Nat.succ_mul] at *
      omega
    · have hne : (x != (0, 0, 0, 0)) = true := bne_iff_ne.mpr hx
      have heq : (x == (0, 0, 0, 0)) = false := beq_false_of_ne hx
      simp only [List.filter_cons, hne, heq, Bool.false_eq_true, ite_true, ite_false,
        List.map_cons, List.sum_cons]
      omega

/-- **Paper Section 7.3 — Universal King Factorization Theorem (exact in `ℕ`)**.
    `totalKingMoves(P) + n² |F| = (3n - 2)² * (|F| + ∑_{μ ∈ mvUnitDirs} jumpHits(μ))`. -/
theorem king_factorization_total (P : Polycube) :
    P.totalKingMoves + P.n * P.n * P.numFrontier =
    (3 * P.n - 2) * (3 * P.n - 2) *
      (P.numFrontier + (mvUnitDirs.map fun μ => P.jumpHits μ).sum) := by
  unfold totalKingMoves
  rw [P.totalJumpMoves_factorization allDirs4D]
  have hadd := sum_allDirs4D_add_zero
    (fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d))
  have hzero : (P.n - (0 : Int).natAbs) * (P.n - (0 : Int).natAbs) * P.jumpHits (mvProj (0, 0, 0, 0)) =
      P.n * P.n * P.numFrontier := by
    simp [mvProj, P.jumpHits_zero]
  rw [hzero] at hadd
  rw [hadd, sum_signs3_4d P.n P.n_ge_two P.jumpHits, P.jumpHits_zero]

/-- Exact rational King formula (Paper Section 7.3):
    `M̄(K) = ((3n - 2)² / n²) * (1 + ∑_{μ ≠ 0} J_μ) - 1`. -/
theorem king_factorization (P : Polycube) :
    P.kingMobility =
    (((3 * P.n - 2) * (3 * P.n - 2) : Nat) : Rat) / ((P.n * P.n : Nat) : Rat) *
      (1 + (mvUnitDirs.map fun μ => P.jumpFraction μ).sum) - 1 := by
  unfold kingMobility jumpFraction
  have htot := P.king_factorization_total
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  have hn2_ne : ((P.n * P.n : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos P.n_pos P.n_pos))
  have hdenom_ne : ((P.n * P.n * P.numFrontier : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt P.frontierSquares_pos)
  have hsum_div :
      (mvUnitDirs.map fun μ => (P.jumpHits μ : Rat) / (P.numFrontier : Rat)).sum =
      ((mvUnitDirs.map fun μ => P.jumpHits μ).sum : Rat) / (P.numFrontier : Rat) := by
    have hgen : ∀ (l : List Dir2D),
        (l.map fun μ => (P.jumpHits μ : Rat) / (P.numFrontier : Rat)).sum =
        ((l.map fun μ => P.jumpHits μ).sum : Rat) / (P.numFrontier : Rat) := by
      intro l
      induction l with
      | nil => simp; grind
      | cons μ μs ih =>
        simp only [List.map_cons, List.sum_cons, ih, Rat.natCast_add]
        grind
    exact hgen mvUnitDirs
  rw [hsum_div]
  have htot_rat :
      (P.totalKingMoves : Rat) + ((P.n * P.n * P.numFrontier : Nat) : Rat) =
      (((3 * P.n - 2) * (3 * P.n - 2) : Nat) : Rat) *
        ((P.numFrontier : Rat) + ((mvUnitDirs.map fun μ => P.jumpHits μ).sum : Rat)) := by
    exact_mod_cast htot
  have hmul_den : ((P.n * P.n * P.numFrontier : Nat) : Rat) =
      ((P.n * P.n : Nat) : Rat) * (P.numFrontier : Rat) := by
    rw [Rat.natCast_mul]
  grind

/-- Ground-truth total 4D Knight moves across all `n² |F|` frontier squares. -/
def totalKnightMoves (P : Polycube) : Nat := P.totalJumpMoves knightJumps4D

/-- Exact rational 4D Knight mobility `M̄(N; F, S)`. -/
def knightMobility (P : Polycube) : Rat :=
  (P.totalKnightMoves : Rat) / ((P.n * P.n * P.numFrontier : Nat) : Rat)

/-- Explicit 4-way partition of the 48 Knight jumps by multiverse offset class. -/
def knightSpatial2D : List Dir2D :=
  [(2, 1), (2, -1), (-2, 1), (-2, -1), (1, 2), (1, -2), (-1, 2), (-1, -2)]

def knightSpatialOrtho2 : List Dir2D := [(2, 0), (-2, 0), (0, 2), (0, -2)]
def knightSpatialOrtho1 : List Dir2D := [(1, 0), (-1, 0), (0, 1), (0, -1)]

def knightJumpsPartitioned : List Dir4D :=
  (knightSpatial2D.map fun s => (s.1, s.2, 0, 0)) ++
  (mvOrtho1.flatMap fun μ => knightSpatialOrtho2.map fun s => (s.1, s.2, μ.1, μ.2)) ++
  (mvOrtho2.flatMap fun μ => knightSpatialOrtho1.map fun s => (s.1, s.2, μ.1, μ.2)) ++
  (mvKnightPure.map fun μ => (0, 0, μ.1, μ.2))

theorem perm_sum_eq {l₁ l₂ : List Nat} (h : l₁.Perm l₂) : l₁.sum = l₂.sum := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap x y l => simp; omega
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

theorem count_eq_one_of_nodup {α : Type} [DecidableEq α] {l : List α} {x : α}
    (hnd : l.Nodup) (hm : x ∈ l) : l.count x = 1 := by
  induction l with
  | nil => cases hm
  | cons a as ih =>
    rw [List.nodup_cons] at hnd
    cases List.mem_cons.mp hm with
    | inl heq =>
      subst heq
      rw [List.count_cons_self, List.count_eq_zero.mpr hnd.1]
    | inr hmem =>
      have hne : a ≠ x := fun h => hnd.1 (h ▸ hmem)
      rw [List.count_cons_of_ne hne, ih hnd.2 hmem]

theorem sum_knightJumps_eq_partitioned (g : Dir4D → Nat) :
    (knightJumps4D.map g).sum = (knightJumpsPartitioned.map g).sum := by
  have hperm : ∀ d : Dir4D, knightJumps4D.count d = knightJumpsPartitioned.count d := by
    intro d
    by_cases h1 : d ∈ knightJumps4D
    · have h2 : d ∈ knightJumpsPartitioned := by
        have hsub : ∀ x ∈ knightJumps4D, x ∈ knightJumpsPartitioned := by decide
        exact hsub d h1
      have hnd2 : knightJumpsPartitioned.Nodup := by decide
      rw [count_eq_one_of_nodup knightJumps4D_nodup h1, count_eq_one_of_nodup hnd2 h2]
    · have h2 : d ∉ knightJumpsPartitioned := by
        intro hm
        have hsub : ∀ x ∈ knightJumpsPartitioned, x ∈ knightJumps4D := by decide
        exact h1 (hsub d hm)
      rw [List.count_eq_zero.mpr h1, List.count_eq_zero.mpr h2]
  have hp : knightJumps4D.Perm knightJumpsPartitioned := List.perm_iff_count.mpr hperm
  exact perm_sum_eq (hp.map g)

/-- **Paper Section 7.3 — Universal 4D Knight Factorization Theorem (exact in `ℕ`)**. -/
theorem knight_factorization_total (P : Polycube) :
    P.totalKnightMoves =
    8 * (P.n - 1) * (P.n - 2) * P.numFrontier +
    4 * P.n * (P.n - 2) * (mvOrtho1.map fun μ => P.jumpHits μ).sum +
    4 * P.n * (P.n - 1) * (mvOrtho2.map fun μ => P.jumpHits μ).sum +
    P.n * P.n * (mvKnightPure.map fun μ => P.jumpHits μ).sum := by
  unfold totalKnightMoves
  rw [P.totalJumpMoves_factorization knightJumps4D, sum_knightJumps_eq_partitioned]
  unfold knightJumpsPartitioned
  simp only [sum_map_append]
  have h1 : ((knightSpatial2D.map fun s => (s.1, s.2, (0 : Int), (0 : Int))).map
      fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum =
      8 * (P.n - 1) * (P.n - 2) * P.numFrontier := by
    simp only [knightSpatial2D, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      mvProj, P.jumpHits_zero]
    change (P.n - 2) * (P.n - 1) * P.numFrontier +
      ((P.n - 2) * (P.n - 1) * P.numFrontier +
      ((P.n - 2) * (P.n - 1) * P.numFrontier +
      ((P.n - 2) * (P.n - 1) * P.numFrontier +
      ((P.n - 1) * (P.n - 2) * P.numFrontier +
      ((P.n - 1) * (P.n - 2) * P.numFrontier +
      ((P.n - 1) * (P.n - 2) * P.numFrontier +
      ((P.n - 1) * (P.n - 2) * P.numFrontier + 0))))))) = _
    grind
  have h2 : ((mvOrtho1.flatMap fun μ => knightSpatialOrtho2.map fun s => (s.1, s.2, μ.1, μ.2)).map
      fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum =
      4 * P.n * (P.n - 2) * (mvOrtho1.map fun μ => P.jumpHits μ).sum := by
    rw [sum_map_flatMap, ← sum_map_mul_left]
    apply sum_map_congr; intro μ _
    simp only [knightSpatialOrtho2, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, mvProj]
    change (P.n - 2) * (P.n - 0) * P.jumpHits μ +
      ((P.n - 2) * (P.n - 0) * P.jumpHits μ +
      ((P.n - 0) * (P.n - 2) * P.jumpHits μ +
      ((P.n - 0) * (P.n - 2) * P.jumpHits μ + 0))) = _
    grind
  have h3 : ((mvOrtho2.flatMap fun μ => knightSpatialOrtho1.map fun s => (s.1, s.2, μ.1, μ.2)).map
      fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum =
      4 * P.n * (P.n - 1) * (mvOrtho2.map fun μ => P.jumpHits μ).sum := by
    rw [sum_map_flatMap, ← sum_map_mul_left]
    apply sum_map_congr; intro μ _
    simp only [knightSpatialOrtho1, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, mvProj]
    change (P.n - 1) * (P.n - 0) * P.jumpHits μ +
      ((P.n - 1) * (P.n - 0) * P.jumpHits μ +
      ((P.n - 0) * (P.n - 1) * P.jumpHits μ +
      ((P.n - 0) * (P.n - 1) * P.jumpHits μ + 0))) = _
    grind
  have h4 : ((mvKnightPure.map fun μ => ((0 : Int), (0 : Int), μ.1, μ.2)).map
      fun d => (P.n - d.1.natAbs) * (P.n - d.2.1.natAbs) * P.jumpHits (mvProj d)).sum =
      P.n * P.n * (mvKnightPure.map fun μ => P.jumpHits μ).sum := by
    rw [List.map_map, ← sum_map_mul_left]
    apply sum_map_congr; intro μ _
    simp [Function.comp, mvProj]
  rw [h1, h2, h3, h4]

/-- Exact rational 4D Knight formula (Paper Section 7.3):
    `M̄(N) = 8(n-1)(n-2)/n² + 4(n-2)/n * ∑_{ortho1} J_μ + 4(n-1)/n * ∑_{ortho2} J_μ + ∑_{pure} J_μ`. -/
theorem knight_factorization (P : Polycube) :
    P.knightMobility =
    ((8 * (P.n - 1) * (P.n - 2) : Nat) : Rat) / ((P.n * P.n : Nat) : Rat) +
    ((4 * (P.n - 2) : Nat) : Rat) / (P.n : Rat) *
      (mvOrtho1.map fun μ => P.jumpFraction μ).sum +
    ((4 * (P.n - 1) : Nat) : Rat) / (P.n : Rat) *
      (mvOrtho2.map fun μ => P.jumpFraction μ).sum +
    (mvKnightPure.map fun μ => P.jumpFraction μ).sum := by
  unfold knightMobility jumpFraction
  rw [P.knight_factorization_total]
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  have hn_ne : (P.n : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.n_pos)
  have hn2_ne : ((P.n * P.n : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos P.n_pos P.n_pos))
  have hdenom_ne : ((P.n * P.n * P.numFrontier : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt P.frontierSquares_pos)
  have hsum_div : ∀ (l : List Dir2D),
      (l.map fun μ => (P.jumpHits μ : Rat) / (P.numFrontier : Rat)).sum =
      ((l.map fun μ => P.jumpHits μ).sum : Rat) / (P.numFrontier : Rat) := by
    intro l
    induction l with
    | nil => simp; grind
    | cons μ μs ih =>
      simp only [List.map_cons, List.sum_cons, ih, Rat.natCast_add]
      grind
  rw [hsum_div mvOrtho1, hsum_div mvOrtho2, hsum_div mvKnightPure]
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

/-! ### Pawn and Brawn Factorization on Playable Ranks (Section 9) -/

/-- Playable non-promotion pawn ranks `{1, ..., n - 2}` (matching 2D Pawn capture baseline `1.75` on `n = 8`). -/
def playableRanks (n : Nat) : List Nat :=
  (List.range (n - 2)).map (· + 1)

theorem playableRanks_length (n : Nat) : (playableRanks n).length = n - 2 := by
  simp [playableRanks]

/-- Ground-truth total moves for a Pawn/Brawn direction set over playable ranks `{1, ..., n-2}`. -/
def totalPawnLikeMoves (P : Polycube) (dirs : List Dir4D) : Nat :=
  (P.frontier.map fun b =>
    ((List.range P.n).map fun x0 =>
      ((playableRanks P.n).map fun y0 =>
        (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum

/-- On playable ranks `1 ≤ y0 ≤ n - 2`, any single rank step `dy ∈ {-1, 0, 1}` always stays in `[0, n)`. -/
theorem sum_playableRanks_inRange (n : Nat) (dy : Int) (hdy : dy = -1 ∨ dy = 0 ∨ dy = 1) :
    ((playableRanks n).map fun (y0 : Nat) => if inRange n ((y0 : Int) + dy) then 1 else 0).sum = n - 2 := by
  unfold playableRanks
  have hcongr :
      (((List.range (n - 2)).map (· + 1)).map fun (y0 : Nat) =>
        if inRange n ((y0 : Int) + dy) then 1 else 0).sum =
      ((List.range (n - 2)).map fun _ => 1).sum := by
    rw [List.map_map]
    apply sum_map_congr; intro y hy
    have hy' : y < n - 2 := List.mem_range.mp hy
    unfold inRange
    have : 0 ≤ (y : Int) + 1 + dy ∧ (y : Int) + 1 + dy < (n : Int) := by
      rcases hdy with rfl | rfl | rfl <;> omega
    simp [Function.comp, this]
  rw [hcongr, sum_map_const]; simp

/-- Factorization of `totalPawnLikeMoves` whenever every direction has `dy ∈ {-1, 0, 1}`. -/
theorem totalPawnLikeMoves_factorization (P : Polycube) (dirs : List Dir4D)
    (hdy : ∀ d ∈ dirs, d.2.1 = -1 ∨ d.2.1 = 0 ∨ d.2.1 = 1) :
    P.totalPawnLikeMoves dirs =
    (P.n - 2) * (dirs.map fun d => (P.n - d.1.natAbs) * P.jumpHits (mvProj d)).sum := by
  unfold totalPawnLikeMoves
  have hswap1 : ∀ b,
      ((List.range P.n).map fun x0 =>
        ((playableRanks P.n).map fun y0 =>
          (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum =
      (dirs.map fun d =>
        ((List.range P.n).map fun x0 =>
          ((playableRanks P.n).map fun y0 =>
            if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum := by
    intro b
    calc ((List.range P.n).map fun x0 =>
            ((playableRanks P.n).map fun y0 =>
              (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum
        = ((List.range P.n).map fun x0 =>
            (dirs.map fun d =>
              ((playableRanks P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum := by
          apply sum_map_congr; intro x0 _; exact sum_swap _ _ _
      _ = _ := sum_swap _ _ _
  calc (P.frontier.map fun b =>
          ((List.range P.n).map fun x0 =>
            ((playableRanks P.n).map fun y0 =>
              (dirs.map fun d => if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum
      = (P.frontier.map fun b =>
          (dirs.map fun d =>
            ((List.range P.n).map fun x0 =>
              ((playableRanks P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum := by
        apply sum_map_congr; intro b _; exact hswap1 b
    _ = (dirs.map fun d =>
          (P.frontier.map fun b =>
            ((List.range P.n).map fun x0 =>
              ((playableRanks P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum).sum :=
        sum_swap _ _ _
    _ = (dirs.map fun d => (P.n - 2) * ((P.n - d.1.natAbs) * P.jumpHits (mvProj d))).sum := by
        apply sum_map_congr; intro d hd
        have hboard : ∀ b,
            ((List.range P.n).map fun x0 =>
              ((playableRanks P.n).map fun y0 =>
                if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum =
            (P.n - 2) * ((P.n - d.1.natAbs) *
              (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) := by
          intro b
          have hfact : ∀ x0 y0,
              (if P.singleStepOk x0 y0 b d then 1 else 0) =
              (if inRange P.n ((x0 : Int) + d.1) then 1 else 0) *
              ((if inRange P.n ((y0 : Int) + d.2.1) then 1 else 0) *
               (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) := by
            intro x0 y0
            unfold singleStepOk
            cases inRange P.n ((x0 : Int) + d.1) <;>
            cases inRange P.n ((y0 : Int) + d.2.1) <;>
            cases P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) <;> rfl
          calc ((List.range P.n).map fun x0 =>
                  ((playableRanks P.n).map fun y0 =>
                    if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum
              = ((List.range P.n).map fun (x0 : Nat) =>
                  (if inRange P.n ((x0 : Int) + d.1) then 1 else 0) *
                  (((playableRanks P.n).map fun (y0 : Nat) =>
                    if inRange P.n ((y0 : Int) + d.2.1) then 1 else 0).sum *
                   (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0))).sum := by
                apply sum_map_congr; intro x0 _
                rw [← sum_map_mul_right, ← sum_map_mul_left]
                apply sum_map_congr; intro y0 _; exact hfact x0 y0
            _ = (P.n - d.1.natAbs) * ((P.n - 2) *
                  (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) := by
                rw [sum_map_mul_right, sum_inRange_shift,
                    sum_playableRanks_inRange P.n d.2.1 (hdy d hd)]
            _ = (P.n - 2) * ((P.n - d.1.natAbs) *
                  (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0)) := by
                grind
        calc (P.frontier.map fun b =>
                ((List.range P.n).map fun x0 =>
                  ((playableRanks P.n).map fun y0 =>
                    if P.singleStepOk x0 y0 b d then 1 else 0).sum).sum).sum
            = (P.frontier.map fun b =>
                (P.n - 2) * ((P.n - d.1.natAbs) *
                  (if P.hasBoard (b.1 + d.2.2.1, b.2 + d.2.2.2) then 1 else 0))).sum := by
              apply sum_map_congr; intro b _; exact hboard b
          _ = (P.n - 2) * ((P.n - d.1.natAbs) * P.jumpHits (mvProj d)) := by
              rw [sum_map_mul_left, sum_map_mul_left]; rfl
    _ = (P.n - 2) * (dirs.map fun d => (P.n - d.1.natAbs) * P.jumpHits (mvProj d)).sum := by
        rw [sum_map_mul_left]

/-- Exact rational Pawn capture mobility on playable ranks (Paper Section 9.1). -/
def pawnCapMobility (P : Polycube) (c : Color) : Rat :=
  (P.totalPawnLikeMoves (pawnCapDirs c) : Rat) / ((P.n * (P.n - 2) * P.numFrontier : Nat) : Rat)

/-- Exact rational Brawn capture mobility on playable ranks (Paper Section 9.2). -/
def brawnCapMobility (P : Polycube) (c : Color) : Rat :=
  (P.totalPawnLikeMoves (brawnCapDirs c) : Rat) / ((P.n * (P.n - 2) * P.numFrontier : Nat) : Rat)

/-- **Paper Section 9.1 — Universal Pawn Capture Factorization**:
    `M̄_cap(P_c) = 2(n-1)/n + J_{(-1, fl)} + J_{(+1, fl)}` for every polycube with `n ≥ 3`. -/
theorem pawnCap_factorization (P : Polycube) (hn3 : 3 ≤ P.n) (c : Color) :
    P.pawnCapMobility c =
    ((2 * (P.n - 1) : Nat) : Rat) / (P.n : Rat) +
    P.jumpFraction (-1, c.fl) + P.jumpFraction (1, c.fl) := by
  unfold pawnCapMobility jumpFraction
  have hdy : ∀ d ∈ pawnCapDirs c, d.2.1 = -1 ∨ d.2.1 = 0 ∨ d.2.1 = 1 := by
    cases c <;> decide
  rw [P.totalPawnLikeMoves_factorization (pawnCapDirs c) hdy]
  have hzero := P.jumpHits_zero
  simp only [pawnCapDirs, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    mvProj, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg, Nat.sub_zero]
  rw [hzero]
  have hn_ne : (P.n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hn2_ne : ((P.n - 2 : Nat) : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

/-- **Paper Section 9.2 — Universal Brawn Capture Factorization**:
    `M̄_cap(Br_c) = 2(n-1)/n + J_{(-1, fl)} + J_{(+1, fl)} + (1 + 2(n-1)/n) J_{(0, fl)} + J_{(-1, 0)}`. -/
theorem brawnCap_factorization (P : Polycube) (hn3 : 3 ≤ P.n) (c : Color) :
    P.brawnCapMobility c =
    ((2 * (P.n - 1) : Nat) : Rat) / (P.n : Rat) +
    P.jumpFraction (-1, c.fl) + P.jumpFraction (1, c.fl) +
    (1 + ((2 * (P.n - 1) : Nat) : Rat) / (P.n : Rat)) * P.jumpFraction (0, c.fl) +
    P.jumpFraction (-1, 0) := by
  unfold brawnCapMobility jumpFraction
  have hdy : ∀ d ∈ brawnCapDirs c, d.2.1 = -1 ∨ d.2.1 = 0 ∨ d.2.1 = 1 := by
    cases c <;> decide
  rw [P.totalPawnLikeMoves_factorization (brawnCapDirs c) hdy]
  have hzero := P.jumpHits_zero
  simp only [brawnCapDirs, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    mvProj, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg, Nat.sub_zero]
  rw [hzero]
  have hn_ne : (P.n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hn2_ne : ((P.n - 2 : Nat) : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hF_ne : (P.numFrontier : Rat) ≠ 0 := rat_natCast_ne_zero (Nat.ne_of_gt P.numFrontier_pos)
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

end Polycube
end FiveDChess
