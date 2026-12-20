/-
  FiveDChess.Staircase
  One-sided staircases (Paper Section 6), symmetric two-sided staircases
  (Paper Section 7.4), exact diagonal origin-crossing step limits, universal
  proofs of King/Knight edge-case floors, White/Black Pawn asymmetry vs.
  symmetry (Section 9.1), and exact verification of Tables 6, 7, 9 & Section 11.2.
-/
import FiveDChess.SelfBlocking

namespace FiveDChess

/-! ### Part 1: One-Sided Staircase `s_l = 1 + l * d, e_l = T` (Paper Section 6) -/

/-- Boards of a single timeline `l` running from `s` to `T` inclusive (`s ≤ T`). -/
def timelineBoards (l : Int) (s T : Nat) : List BoardCoord :=
  (List.range (T + 1 - s)).map fun (j : Nat) => (((s + j : Nat) : Int), l)

theorem mem_timelineBoards {l : Int} {s T : Nat} (hs : s ≤ T) {b : BoardCoord} :
    b ∈ timelineBoards l s T ↔ (s : Int) ≤ b.1 ∧ b.1 ≤ (T : Int) ∧ b.2 = l := by
  unfold timelineBoards
  simp only [List.mem_map, List.mem_range]
  constructor
  · rintro ⟨j, hj, rfl⟩
    simp; omega
  · rintro ⟨h1, h2, h3⟩
    refine ⟨(b.1 - (s : Int)).toNat, by omega, ?_⟩
    rcases b with ⟨bt, bl⟩
    simp only [Prod.mk.injEq] at h1 h2 h3 ⊢
    omega

theorem timelineBoards_nodup (l : Int) (s T : Nat) : (timelineBoards l s T).Nodup :=
  nodup_map_of_inj (fun a b h => by simp at h; omega) List.nodup_range

theorem timelineBoards_length (l : Int) (s T : Nat) : (timelineBoards l s T).length = T + 1 - s := by
  simp [timelineBoards]

/-- Boards of the one-sided staircase: timeline `l ∈ 0..L-1` spans `[1 + l*d, T]`. -/
def oneSidedBoards (T L d : Nat) : List BoardCoord :=
  (List.range L).flatMap fun (l : Nat) => timelineBoards (l : Int) (1 + l * d) T

theorem mem_oneSidedBoards {T L d : Nat} (hvalid : 1 + (L - 1) * d ≤ T) {b : BoardCoord} :
    b ∈ oneSidedBoards T L d ↔
    0 ≤ b.2 ∧ b.2 < (L : Int) ∧ (1 : Int) + b.2 * (d : Int) ≤ b.1 ∧ b.1 ≤ (T : Int) := by
  unfold oneSidedBoards
  simp only [List.mem_flatMap, List.mem_range]
  constructor
  · rintro ⟨l, hl, hb⟩
    have hs : 1 + l * d ≤ T := by
      have : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
      omega
    rw [mem_timelineBoards hs] at hb
    rcases hb with ⟨h1, h2, h3⟩
    rw [h3]
    refine ⟨by omega, by omega, ?_, h2⟩
    push_cast at h1; omega
  · rintro ⟨h1, h2, h3, h4⟩
    have hl : b.2.toNat < L := by omega
    have hs : 1 + b.2.toNat * d ≤ T := by
      have : b.2.toNat * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
      omega
    refine ⟨b.2.toNat, hl, ?_⟩
    rw [mem_timelineBoards hs]
    have hbeq : (b.2.toNat : Int) = b.2 := by omega
    refine ⟨?_, h4, hbeq.symm⟩
    have hmul : ((b.2.toNat * d : Nat) : Int) = b.2 * (d : Int) := by
      rw [Int.natCast_mul, hbeq]
    omega

theorem oneSidedBoards_nodup (T L d : Nat) (hvalid : 1 + (L - 1) * d ≤ T) :
    (oneSidedBoards T L d).Nodup := by
  unfold oneSidedBoards
  suffices ∀ (k : Nat), k ≤ L →
      ((List.range k).flatMap fun (l : Nat) => timelineBoards (l : Int) (1 + l * d) T).Nodup from
    this L (Nat.le_refl L)
  intro k hk
  induction k with
  | zero => simp
  | succ m ih =>
    rw [List.range_succ, List.flatMap_append, List.flatMap_cons, List.flatMap_nil, List.append_nil,
        List.nodup_append]
    refine ⟨ih (by omega), timelineBoards_nodup _ _ _, ?_⟩
    intro x hx y hy hxy
    subst hxy
    simp only [List.mem_flatMap, List.mem_range] at hx
    rcases hx with ⟨l, hl, hxl⟩
    have hs1 : 1 + l * d ≤ T := by
      have : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
      omega
    have hs2 : 1 + m * d ≤ T := by
      have : m * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
      omega
    rw [mem_timelineBoards hs1] at hxl
    rw [mem_timelineBoards hs2] at hy
    omega

theorem oneSidedBoards_length_ge (T L d : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T) :
    T ≤ (oneSidedBoards T L d).length ∧ L ≤ (oneSidedBoards T L d).length := by
  unfold oneSidedBoards
  have hsum : ((List.range L).flatMap fun (l : Nat) => timelineBoards (l : Int) (1 + l * d) T).length =
      ((List.range L).map fun (l : Nat) => T + 1 - (1 + l * d)).sum := by
    suffices ∀ k, ((List.range k).flatMap fun (l : Nat) => timelineBoards (l : Int) (1 + l * d) T).length =
        ((List.range k).map fun (l : Nat) => T + 1 - (1 + l * d)).sum from this L
    intro k
    induction k with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.flatMap_append, List.flatMap_cons, List.flatMap_nil,
          List.append_nil, List.length_append, timelineBoards_length, ih,
          List.map_append, List.sum_append]
      simp
  rw [hsum]
  constructor
  · obtain ⟨L', rfl⟩ : ∃ L', L = L' + 1 := ⟨L - 1, by omega⟩
    have h0 : ((List.range (L' + 1)).map fun l => T + 1 - (1 + l * d)).sum =
              (T + 1 - (1 + 0 * d)) + ((List.range L').map fun l => T + 1 - (1 + (l + 1) * d)).sum := by
      rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map]; rfl
    rw [h0]; omega
  · suffices ∀ k, k ≤ L → k ≤ ((List.range k).map fun l => T + 1 - (1 + l * d)).sum from
      this L (Nat.le_refl L)
    intro k hk
    induction k with
    | zero => simp
    | succ m ih =>
      rw [range_succ_sum]
      have hm : 1 + m * d ≤ T := by
        have : m * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
        omega
      have := ih (by omega)
      omega

/-- One-sided staircase polycube (Paper Section 6.1): timeline `l ∈ 0..L-1` spans `[1 + l*d, T]`. -/
def oneSidedStaircase (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T) (hn : 2 ≤ n) :
    Polycube where
  boards := oneSidedBoards T L d
  frontier := hyperboxFrontier T L
  n := n
  boards_nodup := oneSidedBoards_nodup T L d hvalid
  frontier_nodup := hyperboxFrontier_nodup T L
  frontier_nonempty := hyperboxFrontier_nonempty T L hL
  frontier_sub := by
    intro b hb
    unfold hyperboxFrontier at hb
    simp only [List.mem_map, List.mem_range] at hb
    rcases hb with ⟨l, hl, rfl⟩
    rw [mem_oneSidedBoards hvalid]
    have : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
    refine ⟨by omega, by omega, ?_, by omega⟩
    have hmul : ((l * d : Nat) : Int) = (l : Int) * (d : Int) := Int.natCast_mul l d
    dsimp only; omega
  n_ge_two := hn

theorem oneSided_hasBoard (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (b : BoardCoord) :
    (oneSidedStaircase T L d n hL hvalid hn).hasBoard b = true ↔
    0 ≤ b.2 ∧ b.2 < (L : Int) ∧ (1 : Int) + b.2 * (d : Int) ≤ b.1 ∧ b.1 ≤ (T : Int) := by
  unfold Polycube.hasBoard oneSidedStaircase
  simp [mem_oneSidedBoards hvalid]

theorem oneSided_numFrontier (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) :
    (oneSidedStaircase T L d n hL hvalid hn).numFrontier = L := by
  simp [Polycube.numFrontier, oneSidedStaircase, hyperboxFrontier]

/-- **Paper Section 6.2 — Exact Multiverse Ray Lengths on the One-Sided Staircase**:
    - straight back `(-1, 0)`: `n_l - 1 = T - l*d - 1`
    - older diagonal `(-1, -1)`: `k_old(l) = min(l, T - 1)`
    - newer diagonal `(-1, +1)`: `k_new(l) = min(L - 1 - l, (T - l*d - 1) / (d + 1))`
    - pure timeline `(0, +1)` / `(0, -1)`: `L - 1 - l` and `l`
    - any forward-time `dt = +1`: `0`. -/
theorem oneSided_raySteps_back (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (l : Nat) (hl : l < L) :
    (oneSidedStaircase T L d n hL hvalid hn).mvRaySteps ((T : Int), (l : Int)) (-1, 0) =
    T - l * d - 1 := by
  have hbd := oneSidedBoards_length_ge T L d hL hvalid
  unfold Polycube.mvRaySteps
  simp only [show ((-1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
  apply rayStepsFuel_eq_of_iff
  · unfold Polycube.maxRayBound oneSidedStaircase; simp only []; omega
  · intro k hk
    unfold Polycube.mvStepOk
    rw [oneSided_hasBoard]
    have hmul : ((l * d : Nat) : Int) = (l : Int) * (d : Int) := Int.natCast_mul l d
    have hld : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
    simp only [Int.mul_neg, Int.mul_one, Int.mul_zero, Int.add_zero]
    omega

theorem oneSided_raySteps_diag_old (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (l : Nat) (hl : l < L) :
    (oneSidedStaircase T L d n hL hvalid hn).mvRaySteps ((T : Int), (l : Int)) (-1, -1) =
    min l (T - 1) := by
  have hbd := oneSidedBoards_length_ge T L d hL hvalid
  unfold Polycube.mvRaySteps
  simp only [show ((-1 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
  apply rayStepsFuel_eq_of_iff
  · unfold Polycube.maxRayBound oneSidedStaircase; simp only []; omega
  · intro k hk
    unfold Polycube.mvStepOk
    rw [oneSided_hasBoard]
    simp only [Int.mul_neg, Int.mul_one]
    have hld : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
    constructor
    · rintro ⟨h1, _, h3, _⟩
      have hkd : (0 : Int) ≤ ((l : Int) + -(k : Int)) * (d : Int) :=
        Int.mul_nonneg (by omega) (by omega)
      omega
    · intro hle
      have hsub : ((l : Int) + -(k : Int)) * (d : Int) ≤ (l : Int) * (d : Int) - (k : Int) * (d : Int) := by
        grind
      have hmul : ((l * d : Nat) : Int) = (l : Int) * (d : Int) := Int.natCast_mul l d
      have hkd_ge : (0 : Int) ≤ (k : Int) * (d : Int) := Int.mul_nonneg (by omega) (by omega)
      -- Since T - k >= 1 + (l - k) * d iff T - 1 >= l*d + k*(1 - d)
      --Wait: if d >= 1, k*(1 - d) <= 0 and T - 1 >= l*d, so ALWAYS holds! If d = 0, T - k >= 1 holds since k <= T - 1!
      have hstair : (1 : Int) + ((l : Int) + -(k : Int)) * (d : Int) ≤ (T : Int) + -(k : Int) := by
        cases d with
        | zero => simp; omega
        | succ d' =>
          have h1 : (k : Int) ≤ (k : Int) * ((d' + 1 : Nat) : Int) := by
            have : k ≤ k * (d' + 1) := Nat.le_mul_of_pos_right k (by omega)
            exact_mod_cast this
          have h2 : ((l : Int) + -(k : Int)) * ((d' + 1 : Nat) : Int) =
                    (l : Int) * ((d' + 1 : Nat) : Int) - (k : Int) * ((d' + 1 : Nat) : Int) := by grind
          rw [h2]
          omega
      exact ⟨by omega, by omega, hstair, by omega⟩

theorem oneSided_raySteps_diag_new (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (l : Nat) (hl : l < L) :
    (oneSidedStaircase T L d n hL hvalid hn).mvRaySteps ((T : Int), (l : Int)) (-1, 1) =
    min (L - 1 - l) ((T - l * d - 1) / (d + 1)) := by
  have hbd := oneSidedBoards_length_ge T L d hL hvalid
  unfold Polycube.mvRaySteps
  simp only [show ((-1 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
  apply rayStepsFuel_eq_of_iff
  · unfold Polycube.maxRayBound oneSidedStaircase; simp only []; omega
  · intro k hk
    unfold Polycube.mvStepOk
    rw [oneSided_hasBoard]
    simp only [Int.mul_neg, Int.mul_one]
    have hld : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
    have hmul : ((l * d : Nat) : Int) = (l : Int) * (d : Int) := Int.natCast_mul l d
    have hdiv_iff : k ≤ (T - l * d - 1) / (d + 1) ↔ k * (d + 1) ≤ T - l * d - 1 := by
      exact Nat.le_div_iff_mul_le (by omega)
    have hexpand : ((l : Int) + (k : Int)) * (d : Int) = (l : Int) * (d : Int) + (k : Int) * (d : Int) := by
      grind
    have hkmul : ((k * (d + 1) : Nat) : Int) = (k : Int) * (d : Int) + (k : Int) := by
      push_cast; grind
    rw [hexpand]
    constructor
    · rintro ⟨_, h2, h3, _⟩
      have hkd : k * (d + 1) ≤ T - l * d - 1 := by omega
      have hdiv := hdiv_iff.mpr hkd
      omega
    · intro hle
      have hdiv : k ≤ (T - l * d - 1) / (d + 1) := by omega
      have hkd : k * (d + 1) ≤ T - l * d - 1 := hdiv_iff.mp hdiv
      exact ⟨by omega, by omega, by omega, by omega⟩

/-- **Paper Section 6.2 — Exact Rook Mobility on ANY One-Sided Staircase**:
    `M̄(R) = 2(n - 1) + (L - 1) + (T - 1) - (L - 1) * d / 2`. -/
theorem oneSided_rook_mobility (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) :
    (oneSidedStaircase T L d n hL hvalid hn).sliderMobility .rook =
    ((2 * (n - 1) + (L - 1) + (T - 1) : Nat) : Rat) - (((L - 1) * d : Nat) : Rat) / 2 := by
  let P := oneSidedStaircase T L d n hL hvalid hn
  have hbd := oneSidedBoards_length_ge T L d hL hvalid
  have hmax : T - 1 ≤ P.maxRayBound ∧ L - 1 ≤ P.maxRayBound ∧ n ≤ P.maxRayBound := by
    change T - 1 ≤ n + (oneSidedBoards T L d).length ∧
           L - 1 ≤ n + (oneSidedBoards T L d).length ∧
           n ≤ n + (oneSidedBoards T L d).length
    omega
  -- Pure-axis ray lengths match hyperbox for `(0,0)`, `(0,±1)`, `(1,0)`, and equal `T - l*d - 1` for `(-1,0)`
  have htotal_back : P.totalRayLength (-1, 0) * 2 + (L - 1) * L * d = 2 * L * (T - 1) := by
    unfold Polycube.totalRayLength
    change ((hyperboxFrontier T L).map fun b => P.mvRaySteps b (-1, 0)).sum * 2 + _ = _
    unfold hyperboxFrontier
    rw [List.map_map]
    have hcongr :
        ((List.range L).map ((fun b => P.mvRaySteps b (-1, 0)) ∘ fun (l : Nat) => ((T : Int), (l : Int)))).sum =
        ((List.range L).map fun l => T - 1 - l * d).sum := by
      apply sum_map_congr; intro l hl
      simp only [Function.comp]
      rw [oneSided_raySteps_back T L d n hL hvalid hn l (List.mem_range.mp hl)]
      omega
    rw [hcongr]
    have hadd :
        ((List.range L).map fun l => T - 1 - l * d).sum + ((List.range L).map fun l => l * d).sum =
        L * (T - 1) := by
      rw [← sum_map_add]
      have hc : ((List.range L).map fun l => (T - 1 - l * d) + l * d).sum =
                ((List.range L).map fun _ => T - 1).sum := by
        apply sum_map_congr; intro l hl
        have hl' : l < L := List.mem_range.mp hl
        have : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
        omega
      rw [hc, sum_map_const, List.length_range]
    have hld : 2 * ((List.range L).map fun l => l * d).sum = (L - 1) * L * d := by
      rw [sum_map_mul_right]
      have h0 : ((List.range L).map fun l => l).sum = sumK (L - 1) := by
        obtain ⟨L', rfl⟩ : ∃ L', L = L' + 1 := ⟨L - 1, by omega⟩
        simp only [Nat.add_sub_cancel]
        rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, Nat.zero_add, List.map_map]
        rfl
      rw [h0]
      have hsk := two_mul_sumK (L - 1)
      have hL1 : (L - 1) + 1 = L := by omega
      rw [hL1] at hsk
      grind
    grind
  -- Compute Rook total directly from `slider_factorization_total`
  have hsum_dir : P.totalSliderMoves .rook =
      n * n * L * (2 * (n - 1) + (L - 1)) + n * n * P.totalRayLength (-1, 0) := by
    rw [P.slider_factorization_total .rook]
    unfold Polycube.factorizedSliderTotal
    have hdirs : sliderDirs .rook =
        [(-1, 0, 0, 0), (0, -1, 0, 0), (0, 0, -1, 0), (0, 0, 0, -1),
         (0, 0, 0, 1), (0, 0, 1, 0), (0, 1, 0, 0), (1, 0, 0, 0)] := by decide
    rw [hdirs]
    -- Evaluate each of the 8 Rook directions
    have hray_zero : ∀ k, 1 ≤ k → k ≤ P.maxRayBound → P.rayCount (0, 0) k = L := by
      intro k _ hkb
      unfold Polycube.rayCount Polycube.mvRaySteps
      change ((hyperboxFrontier T L).map fun _ => if k ≤ P.maxRayBound then 1 else 0).sum = L
      simp only [hkb, ite_true, sum_map_const, hyperboxFrontier, List.length_map, List.length_range,
        Nat.mul_one]
    have hray_fwd : ∀ k, 1 ≤ k → P.rayCount (1, 0) k = 0 := by
      intro k hk
      unfold Polycube.rayCount
      change ((hyperboxFrontier T L).map fun b => if k ≤ P.mvRaySteps b (1, 0) then 1 else 0).sum = 0
      have hcongr :
          ((hyperboxFrontier T L).map fun b => if k ≤ P.mvRaySteps b (1, 0) then 1 else 0).sum =
          ((hyperboxFrontier T L).map fun _ => 0).sum := by
        apply sum_map_congr; intro b hb
        unfold hyperboxFrontier at hb
        simp only [List.mem_map, List.mem_range] at hb
        rcases hb with ⟨l, hl, rfl⟩
        have h0 : P.mvRaySteps ((T : Int), (l : Int)) (1, 0) = 0 := by
          unfold Polycube.mvRaySteps
          simp only [show ((1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ 0 _ (Nat.zero_le _)
          intro j hj; unfold Polycube.mvStepOk; rw [oneSided_hasBoard]; simp; omega
        rw [h0]; simp [show ¬(k ≤ 0) by omega]
      rw [hcongr, sum_map_const]; simp
    have hray_tl_pos : ∀ k, 1 ≤ k → P.rayCount (0, 1) k = L - k := by
      intro k hk
      unfold Polycube.rayCount
      change ((hyperboxFrontier T L).map fun b => if k ≤ P.mvRaySteps b (0, 1) then 1 else 0).sum = L - k
      unfold hyperboxFrontier; rw [List.map_map]
      have hcongr :
          ((List.range L).map ((fun b => if k ≤ P.mvRaySteps b (0, 1) then 1 else 0) ∘
            fun (l : Nat) => ((T : Int), (l : Int)))).sum =
          ((List.range L).map fun l => if k ≤ L - 1 - l then 1 else 0).sum := by
        apply sum_map_congr; intro l hl
        have hl' : l < L := List.mem_range.mp hl
        simp only [Function.comp]
        have hr : P.mvRaySteps ((T : Int), (l : Int)) (0, 1) = L - 1 - l := by
          unfold Polycube.mvRaySteps
          simp only [show ((0 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ (L - 1 - l) _ (by omega)
          intro j hj; unfold Polycube.mvStepOk; rw [oneSided_hasBoard]
          simp only [Int.mul_zero, Int.add_zero, Int.mul_one]
          constructor
          · rintro ⟨_, h2, _, _⟩; omega
          · intro hle
            have hle' : (l + j) * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
            have hm : (((l + j) * d : Nat) : Int) = ((l : Int) + (j : Int)) * (d : Int) := by
              push_cast; grind
            omega
        rw [hr]
      rw [hcongr, sum_range_rev_ge L k hk]
    have hray_tl_neg : ∀ k, 1 ≤ k → P.rayCount (0, -1) k = L - k := by
      intro k hk
      unfold Polycube.rayCount
      change ((hyperboxFrontier T L).map fun b => if k ≤ P.mvRaySteps b (0, -1) then 1 else 0).sum = L - k
      unfold hyperboxFrontier; rw [List.map_map]
      have hcongr :
          ((List.range L).map ((fun b => if k ≤ P.mvRaySteps b (0, -1) then 1 else 0) ∘
            fun (l : Nat) => ((T : Int), (l : Int)))).sum =
          ((List.range L).map fun l => if k ≤ l then 1 else 0).sum := by
        apply sum_map_congr; intro l hl
        have hl' : l < L := List.mem_range.mp hl
        simp only [Function.comp]
        have hr : P.mvRaySteps ((T : Int), (l : Int)) (0, -1) = l := by
          unfold Polycube.mvRaySteps
          simp only [show ((0 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ l _ (by omega)
          intro j hj; unfold Polycube.mvStepOk; rw [oneSided_hasBoard]
          simp only [Int.mul_zero, Int.add_zero, Int.mul_neg, Int.mul_one]
          constructor
          · rintro ⟨h1, _, _, _⟩; omega
          · intro hle
            have hle' : (l - j) * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
            have hm : (((l - j) * d : Nat) : Int) = ((l : Int) + -(j : Int)) * (d : Int) := by
              rw [Int.natCast_mul]; have : ((l - j : Nat) : Int) = (l : Int) - (j : Int) := by omega
              rw [this]; grind
            omega
        rw [hr]
      rw [hcongr, sum_range_ge L k]
    have hsum_back :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (-1, 0) (j + 1)).sum =
        n * n * P.totalRayLength (-1, 0) := by
      unfold Polycube.rayCount Polycube.totalRayLength
      change ((List.range P.maxRayBound).map fun j =>
        n * n * (P.frontier.map fun b => if j + 1 ≤ P.mvRaySteps b (-1, 0) then 1 else 0).sum).sum = _
      rw [sum_map_mul_left]
      congr 1
      rw [sum_swap]
      apply sum_map_congr; intro b _
      have hmin := Polycube.min_eq_sum_indicators P.maxRayBound (P.mvRaySteps b (-1, 0))
        (P.mvRaySteps b (-1, 0)) (P.mvRaySteps_le_bound b (-1, 0)) (P.mvRaySteps_le_bound b (-1, 0))
      rw [Nat.min_self] at hmin
      refine Eq.trans ?_ hmin.symm
      apply sum_map_congr; intro j _
      by_cases hc : j + 1 ≤ P.mvRaySteps b (-1, 0) <;> simp [hc]
    have hsp1 :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum =
        n * L * sLinear (n - 1) n := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * L).sum := by
        apply sum_map_congr; intro j hj
        rw [hray_zero (j + 1) (by omega) (by have := List.mem_range.mp hj; omega)]
      rw [hc]
      have h := box_sum_a_constL P.maxRayBound L n 1 hmax.2.2 (Or.inl rfl)
      simpa using h
    have htl_pos :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum =
        n * n * sLinear (L - 1) L := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * (L - (j + 1))).sum := by
        apply sum_map_congr; intro j _; rw [hray_tl_pos (j + 1) (by omega)]
      rw [hc]
      exact box_sum_a_linL P.maxRayBound L n 0 hmax.2.1 hmax.2.2 (by omega)
    have htl_neg :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum =
        n * n * sLinear (L - 1) L := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * (L - (j + 1))).sum := by
        apply sum_map_congr; intro j _; rw [hray_tl_neg (j + 1) (by omega)]
      rw [hc]
      exact box_sum_a_linL P.maxRayBound L n 0 hmax.2.1 hmax.2.2 (by omega)
    have hfwd :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum = 0 := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun _ => 0).sum := by
        apply sum_map_congr; intro j _; rw [hray_fwd (j + 1) (by omega)]; simp
      rw [hc, sum_map_const]; simp
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      spatialDegree, mvProj, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg,
      Nat.add_zero, Nat.zero_add]
    change
      ((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (-1, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum + 0))))))) = _
    rw [hsp1, hsum_back, htl_neg, htl_pos, hfwd]
    have hsn : 2 * sLinear (n - 1) n = (n - 1) * n := by
      have h := two_mul_sLinear (n - 1) n (by omega)
      have h1 : (n - 1) + 1 = n := by omega
      rw [h1] at h; grind
    have hsL : 2 * sLinear (L - 1) L = (L - 1) * L := by
      have h := two_mul_sLinear (L - 1) L (by omega)
      have h1 : (L - 1) + 1 = L := by omega
      rw [h1] at h; grind
    grind
  unfold Polycube.sliderMobility
  change (P.totalSliderMoves .rook : Rat) / ((n * n * P.numFrontier : Nat) : Rat) = _
  rw [hsum_dir, oneSided_numFrontier]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hback_rat :
      (P.totalRayLength (-1, 0) : Rat) * 2 + (((L - 1) * L * d : Nat) : Rat) =
      ((2 * L * (T - 1) : Nat) : Rat) := by
    exact_mod_cast htotal_back
  simp only [Rat.natCast_add, Rat.natCast_mul] at hback_rat ⊢
  grind

/-! ### Exact `L2`, `L3`, King, Knight, and Pawn Asymmetry on the One-Sided Staircase -/

/-- Number of timelines with at least `k` boards (`L2` for `k = 2`, `L3` for `k = 3`, Paper Section 6.2). -/
def staircaseCountGe (T L d k : Nat) : Nat :=
  ((List.range L).filter fun l => decide (k ≤ T - l * d)).length

theorem staircaseCountGe_le (T L d k : Nat) : staircaseCountGe T L d k ≤ L := by
  unfold staircaseCountGe
  have := List.length_filter_le (fun l => decide (k ≤ T - l * d)) (List.range L)
  simpa using this

/-- Monotonicity prefix property: `k ≤ T - l * d ↔ l < staircaseCountGe T L d k`. -/
theorem staircaseCountGe_prefix (T L d k : Nat) :
    ∀ l, l < L → (k ≤ T - l * d ↔ l < staircaseCountGe T L d k) := by
  unfold staircaseCountGe
  -- Induction on L: if `k ≤ T - l*d` holds for `l`, it holds for all `l' ≤ l`
  induction L with
  | zero => intro l hl; omega
  | succ m ih =>
    rw [List.range_succ, List.filter_append, List.filter_cons, List.filter_nil, List.length_append]
    by_cases hm : k ≤ T - m * d
    · -- Since it holds at m, it holds for ALL l ≤ m, so the filter keeps all m+1 elements!
      have hall : ∀ l, l < m → k ≤ T - l * d := by
        intro l hl
        have : l * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
        omega
      have hlen : ((List.range m).filter fun l => decide (k ≤ T - l * d)).length = m := by
        have hkeep : (List.range m).filter (fun l => decide (k ≤ T - l * d)) = List.range m := by
          rw [List.filter_eq_self]
          intro l hl
          exact decide_eq_true (hall l (List.mem_range.mp hl))
        rw [hkeep, List.length_range]
      simp only [hm, decide_true, ite_true, List.length_singleton, hlen]
      intro l hl
      by_cases hlm : l < m
      · exact ⟨fun _ => by omega, fun _ => hall l hlm⟩
      · have hEq : l = m := by omega
        subst hEq; exact ⟨fun _ => by omega, fun _ => hm⟩
    · -- At m it fails, so filter length doesn't grow
      simp only [hm, decide_false, Bool.false_eq_true, ite_false, List.length_nil, Nat.add_zero]
      intro l hl
      by_cases hlm : l < m
      · exact ih l hlm
      · have hEq : l = m := by omega
        subst hEq
        have hle : ((List.range l).filter fun j => decide (k ≤ T - j * d)).length ≤ l := by
          have := List.length_filter_le (fun j => decide (k ≤ T - j * d)) (List.range l)
          simpa using this
        exact ⟨fun hc => absurd hc hm, fun hlt => by omega⟩

/-- Exact `jumpHits(dt, dl)` on any one-sided staircase for `dt ∈ {-2, -1, 0}` and `dl ∈ {-2, -1, 0, 1, 2}`:
    automatically yields exact `Nat` saturating-subtraction bounds (proving `REVIEW_2.md` §3.5 universally!). -/
theorem oneSided_jumpHits_back (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (dt_mag : Nat) (dl : Int) :
    let P := oneSidedStaircase T L d n hL hvalid hn
    let Lr := staircaseCountGe T L d (dt_mag + 1)
    P.jumpHits (-(dt_mag : Int), dl) =
    if 0 ≤ dl then Lr - dl.natAbs else min (L - dl.natAbs) Lr := by
  intro P Lr
  unfold Polycube.jumpHits
  change ((hyperboxFrontier T L).map fun b =>
      if P.hasBoard (b.1 + -(dt_mag : Int), b.2 + dl) then 1 else 0).sum = _
  unfold hyperboxFrontier
  rw [List.map_map]
  have hLr_le : Lr ≤ L := staircaseCountGe_le T L d (dt_mag + 1)
  have hcond : ∀ l, l < L →
      (P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl) = true ↔
       (0 ≤ (l : Int) + dl ∧ (l : Int) + dl < (Lr : Int))) := by
    intro l hl
    rw [oneSided_hasBoard]
    dsimp only
    constructor
    · rintro ⟨h1, h2, h3, _⟩
      have hl' : ((l : Int) + dl).toNat < L := by omega
      have hge : dt_mag + 1 ≤ T - ((l : Int) + dl).toNat * d := by
        have hmul : ((((l : Int) + dl).toNat * d : Nat) : Int) = ((l : Int) + dl) * (d : Int) := by
          rw [Int.natCast_mul]; have : (((l : Int) + dl).toNat : Int) = (l : Int) + dl := by omega
          rw [this]
        omega
      have hlt := (staircaseCountGe_prefix T L d (dt_mag + 1) _ hl').mp hge
      change ((l : Int) + dl).toNat < Lr at hlt
      omega
    · rintro ⟨h1, h2⟩
      have hl' : ((l : Int) + dl).toNat < L := by omega
      have hlt : ((l : Int) + dl).toNat < Lr := by omega
      have hge := (staircaseCountGe_prefix T L d (dt_mag + 1) _ hl').mpr hlt
      have hmul : ((((l : Int) + dl).toNat * d : Nat) : Int) = ((l : Int) + dl) * (d : Int) := by
        rw [Int.natCast_mul]; have : (((l : Int) + dl).toNat : Int) = (l : Int) + dl := by omega
        rw [this]
      exact ⟨h1, by omega, by omega, by omega⟩
  by_cases hdl0 : 0 ≤ dl
  · simp only [hdl0, ite_true]
    have hcongr :
        ((List.range L).map ((fun b => if P.hasBoard (b.1 + -(dt_mag : Int), b.2 + dl) then 1 else 0) ∘
          fun (l : Nat) => ((T : Int), (l : Int)))).sum =
        ((List.range L).map fun l => if l < Lr - dl.natAbs then 1 else 0).sum := by
      apply sum_map_congr; intro l hl
      have hl' : l < L := List.mem_range.mp hl
      simp only [Function.comp]
      have hiff : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl) = true ↔ l < Lr - dl.natAbs := by
        rw [hcond l hl']; omega
      by_cases hc : l < Lr - dl.natAbs
      · simp [hiff.mpr hc, hc]
      · have hf : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl) = false := by
          cases hb : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl)
          · rfl
          · exact absurd (hiff.mp hb) hc
        simp [hf, hc]
    rw [hcongr]
    suffices ∀ m c : Nat, c ≤ m → ((List.range m).map fun l => if l < c then 1 else 0).sum = c by
      exact this L (Lr - dl.natAbs) (by omega)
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
        have h1 : ((List.range m').map fun l => if l < m' + 1 then 1 else 0).sum =
            ((List.range m').map fun _ => 1).sum := by
          apply sum_map_congr; intro l hl
          have : l < m' := List.mem_range.mp hl
          simp [show l < m' + 1 by omega]
        rw [h1, sum_map_const]; simp
  · simp only [hdl0, ite_false]
    have hcongr :
        ((List.range L).map ((fun b => if P.hasBoard (b.1 + -(dt_mag : Int), b.2 + dl) then 1 else 0) ∘
          fun (l : Nat) => ((T : Int), (l : Int)))).sum =
        ((List.range L).map fun l => if dl.natAbs ≤ l ∧ l < min L (Lr + dl.natAbs) then 1 else 0).sum := by
      apply sum_map_congr; intro l hl
      have hl' : l < L := List.mem_range.mp hl
      simp only [Function.comp]
      have hiff : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl) = true ↔
                  (dl.natAbs ≤ l ∧ l < min L (Lr + dl.natAbs)) := by
        rw [hcond l hl']; omega
      by_cases hc : dl.natAbs ≤ l ∧ l < min L (Lr + dl.natAbs)
      · simp [hiff.mpr hc, hc]
      · have hf : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl) = false := by
          cases hb : P.hasBoard ((T : Int) + -(dt_mag : Int), (l : Int) + dl)
          · rfl
          · exact absurd (hiff.mp hb) hc
        simp [hf, hc]
    rw [hcongr]
    suffices ∀ m a b : Nat, a ≤ b → b ≤ m →
        ((List.range m).map fun l => if a ≤ l ∧ l < b then 1 else 0).sum = b - a by
      by_cases ha : dl.natAbs ≤ min L (Lr + dl.natAbs)
      · rw [this L dl.natAbs (min L (Lr + dl.natAbs)) ha (Nat.min_le_left _ _)]
        omega
      · have h0 : ((List.range L).map fun l => if dl.natAbs ≤ l ∧ l < min L (Lr + dl.natAbs) then 1 else 0).sum =
                  ((List.range L).map fun _ => 0).sum := by
          apply sum_map_congr; intro l _; simp [show ¬(dl.natAbs ≤ l ∧ l < min L (Lr + dl.natAbs)) by omega]
        rw [h0, sum_map_const]; simp; omega
    intro m
    induction m with
    | zero => intro a b _ _; simp; omega
    | succ m' ih =>
      intro a b hab hbm
      rw [range_succ_sum]
      by_cases hbm' : b ≤ m'
      · rw [ih a b hab hbm']; simp [show ¬(a ≤ m' ∧ m' < b) by omega]
      · have hbe : b = m' + 1 := by omega
        subst hbe
        by_cases ham : a ≤ m'
        · have hcon :
              ((List.range m').map fun l => if a ≤ l ∧ l < m' + 1 then 1 else 0).sum =
              ((List.range m').map fun l => if a ≤ l ∧ l < m' then 1 else 0).sum := by
            apply sum_map_congr; intro l hl
            have : l < m' := List.mem_range.mp hl
            simp [show l < m' + 1 by omega, this]
          rw [hcon, ih a m' ham (Nat.le_refl m')]
          simp only [ham, Nat.lt_succ_self, and_self, ite_true]
          omega
        · have hae : a = m' + 1 := by omega
          subst hae
          have h0 : ((List.range m').map fun l => if m' + 1 ≤ l ∧ l < m' + 1 then 1 else 0).sum =
                    ((List.range m').map fun _ => 0).sum := by
            apply sum_map_congr; intro l _; simp [show ¬(m' + 1 ≤ l ∧ l < m' + 1) by omega]
          rw [h0, sum_map_const]; simp

theorem oneSided_jumpHits_fwd (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) (dt dl : Int) (hdt : 0 < dt) :
    (oneSidedStaircase T L d n hL hvalid hn).jumpHits (dt, dl) = 0 := by
  unfold Polycube.jumpHits
  change ((hyperboxFrontier T L).map fun b =>
      if (oneSidedStaircase T L d n hL hvalid hn).hasBoard (b.1 + dt, b.2 + dl) then 1 else 0).sum = 0
  have hcongr :
      ((hyperboxFrontier T L).map fun b =>
        if (oneSidedStaircase T L d n hL hvalid hn).hasBoard (b.1 + dt, b.2 + dl) then 1 else 0).sum =
      ((hyperboxFrontier T L).map fun _ => 0).sum := by
    apply sum_map_congr; intro b hb
    unfold hyperboxFrontier at hb
    simp only [List.mem_map, List.mem_range] at hb
    rcases hb with ⟨l, _, rfl⟩
    have hf : (oneSidedStaircase T L d n hL hvalid hn).hasBoard ((T : Int) + dt, (l : Int) + dl) = false := by
      cases hc : (oneSidedStaircase T L d n hL hvalid hn).hasBoard ((T : Int) + dt, (l : Int) + dl)
      · rfl
      · rw [oneSided_hasBoard] at hc; simp at hc; omega
    simp [hf]
  rw [hcongr, sum_map_const]; simp

theorem oneSided_L1_eq (T L d : Nat) (hvalid : 1 + (L - 1) * d ≤ T) :
    staircaseCountGe T L d 1 = L := by
  unfold staircaseCountGe
  have hkeep : (List.range L).filter (fun l => decide (1 ≤ T - l * d)) = List.range L := by
    rw [List.filter_eq_self]
    intro l hl
    have hl' : l < L := List.mem_range.mp hl
    have : l * d ≤ (L - 1) * d := Nat.mul_le_mul_right d (by omega)
    exact decide_eq_true (by omega)
  rw [hkeep, List.length_range]

/-- **Paper Section 6.2 — Universal One-Sided Staircase King Mobility**
    (including the edge-case floor `L2 - 1` = `max(0, L2 - 1)` for `T = 1`, `L = 1`!). -/
theorem oneSided_king_mobility (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) :
    let L2 := staircaseCountGe T L d 2
    let c1 := L2 + min (L - 1) L2 + (L2 - 1)
    (oneSidedStaircase T L d n hL hvalid hn).kingMobility =
    (((3 * n - 2) * (3 * n - 2) * (3 * L - 2 + c1) : Nat) : Rat) / ((n * n * L : Nat) : Rat) - 1 := by
  intro L2 c1
  rw [(oneSidedStaircase T L d n hL hvalid hn).king_factorization]
  unfold Polycube.jumpFraction
  have hmv : mvUnitDirs = [(-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1)] := by decide
  rw [hmv]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, oneSided_numFrontier]
  have hf1 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 (-1) (by omega)
  have hf2 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 0 (by omega)
  have hf3 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 1 (by omega)
  have hb1 : (oneSidedStaircase T L d n hL hvalid hn).jumpHits (-1, -1) = min (L - 1) L2 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 1 (-1)
    simpa [L2] using h
  have hb2 : (oneSidedStaircase T L d n hL hvalid hn).jumpHits (-1, 0) = L2 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 1 0
    simpa [L2] using h
  have hb3 : (oneSidedStaircase T L d n hL hvalid hn).jumpHits (-1, 1) = L2 - 1 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 1 1
    simpa [L2] using h
  have h01 : (oneSidedStaircase T L d n hL hvalid hn).jumpHits (0, -1) = L - 1 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 (-1)
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa [show min (L - 1) L = L - 1 by omega] using h
  have h02 : (oneSidedStaircase T L d n hL hvalid hn).jumpHits (0, 1) = L - 1 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 1
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa using h
  rw [hb1, hb2, hb3, h01, h02, hf1, hf2, hf3]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h3L : 3 * L - 2 + c1 = L + (L - 1) + (L - 1) + (L2 + min (L - 1) L2 + (L2 - 1)) := by
    dsimp only [c1]; omega
  rw [h3L]
  change (((3 * n - 2) * (3 * n - 2) : Nat) : Rat) / ((n * n : Nat) : Rat) * _ - 1 = _
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

/-- **Paper Section 6.2 — Universal One-Sided Staircase Knight Mobility**
    (machine-checks the exact `L2, L3` formula including all edge-case floors `REVIEW_2.md` §3.5!). -/
theorem oneSided_knight_mobility (T L d n : Nat) (hL : 1 ≤ L) (hvalid : 1 + (L - 1) * d ≤ T)
    (hn : 2 ≤ n) :
    let L2 := staircaseCountGe T L d 2
    let L3 := staircaseCountGe T L d 3
    let n_tl := min (L - 1) L3 + (L3 - 1) + min (L - 2) L2 + (L2 - 2)
    (oneSidedStaircase T L d n hL hvalid hn).knightMobility =
    N_bidir n n + 2 * N_bidir n L +
    ((4 * (n - 2) * L2 + 4 * (n - 1) * L3 : Nat) : Rat) / ((n * L : Nat) : Rat) +
    (n_tl : Rat) / (L : Rat) := by
  intro L2 L3 n_tl
  rw [(oneSidedStaircase T L d n hL hvalid hn).knight_factorization]
  unfold Polycube.jumpFraction N_bidir
  have ho1 : mvOrtho1 = [(-1, 0), (1, 0), (0, -1), (0, 1)] := rfl
  have ho2 : mvOrtho2 = [(-2, 0), (2, 0), (0, -2), (0, 2)] := rfl
  have hp : mvKnightPure =
      [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)] := by decide
  rw [ho1, ho2, hp]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, oneSided_numFrontier]
  let P := oneSidedStaircase T L d n hL hvalid hn
  have hm10 : P.jumpHits (-1, 0) = L2 := by simpa [P, L2] using oneSided_jumpHits_back T L d n hL hvalid hn 1 0
  have hm20 : P.jumpHits (-2, 0) = L3 := by simpa [P, L3] using oneSided_jumpHits_back T L d n hL hvalid hn 2 0
  have h0m1 : P.jumpHits (0, -1) = L - 1 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 (-1)
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa [P, show min (L - 1) L = L - 1 by omega] using h
  have h0p1 : P.jumpHits (0, 1) = L - 1 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 1
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa [P] using h
  have h0m2 : P.jumpHits (0, -2) = L - 2 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 (-2)
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa [P, show min (L - 2) L = L - 2 by omega] using h
  have h0p2 : P.jumpHits (0, 2) = L - 2 := by
    have h := oneSided_jumpHits_back T L d n hL hvalid hn 0 2
    simp only [Int.ofNat_zero, Int.neg_zero, Nat.zero_add, oneSided_L1_eq T L d hvalid] at h
    simpa [P] using h
  have hm2m1 : P.jumpHits (-2, -1) = min (L - 1) L3 := by
    simpa [P, L3] using oneSided_jumpHits_back T L d n hL hvalid hn 2 (-1)
  have hm2p1 : P.jumpHits (-2, 1) = L3 - 1 := by
    simpa [P, L3] using oneSided_jumpHits_back T L d n hL hvalid hn 2 1
  have hm1m2 : P.jumpHits (-1, -2) = min (L - 2) L2 := by
    simpa [P, L2] using oneSided_jumpHits_back T L d n hL hvalid hn 1 (-2)
  have hm1p2 : P.jumpHits (-1, 2) = L2 - 2 := by
    simpa [P, L2] using oneSided_jumpHits_back T L d n hL hvalid hn 1 2
  have hf10 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 0 (by omega)
  have hf20 := oneSided_jumpHits_fwd T L d n hL hvalid hn 2 0 (by omega)
  have hf1m2 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 (-2) (by omega)
  have hf1p2 := oneSided_jumpHits_fwd T L d n hL hvalid hn 1 2 (by omega)
  have hf2m1 := oneSided_jumpHits_fwd T L d n hL hvalid hn 2 (-1) (by omega)
  have hf2p1 := oneSided_jumpHits_fwd T L d n hL hvalid hn 2 1 (by omega)
  change ((8 * (n - 1) * (n - 2) : Nat) : Rat) / ((n * n : Nat) : Rat) +
         ((4 * (n - 2) : Nat) : Rat) / (n : Rat) *
           ((P.jumpHits (-1, 0) : Rat) / L + ((P.jumpHits (1, 0) : Rat) / L +
           ((P.jumpHits (0, -1) : Rat) / L + ((P.jumpHits (0, 1) : Rat) / L + 0)))) +
         ((4 * (n - 1) : Nat) : Rat) / (n : Rat) *
           ((P.jumpHits (-2, 0) : Rat) / L + ((P.jumpHits (2, 0) : Rat) / L +
           ((P.jumpHits (0, -2) : Rat) / L + ((P.jumpHits (0, 2) : Rat) / L + 0)))) +
         ((P.jumpHits (-2, -1) : Rat) / L + ((P.jumpHits (-2, 1) : Rat) / L +
         ((P.jumpHits (-1, -2) : Rat) / L + ((P.jumpHits (-1, 2) : Rat) / L +
         ((P.jumpHits (1, -2) : Rat) / L + ((P.jumpHits (1, 2) : Rat) / L +
         ((P.jumpHits (2, -1) : Rat) / L + ((P.jumpHits (2, 1) : Rat) / L + 0)))))))) = _
  rw [hm10, hm20, h0m1, h0p1, h0m2, h0p2, hm2m1, hm2p1, hm1m2, hm1p2,
      hf10, hf20, hf1m2, hf1p2, hf2m1, hf2p1]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  dsimp only [n_tl]
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

/-- **Paper Section 9.1 — White vs. Black Pawn Asymmetry on One-Sided Staircases**:
    White Pawns advance toward older (longer) timelines (`fl = -1`), so on EVERY one-sided
    staircase `M̄_cap(P_W) ≥ M̄_cap(P_B)`, with strict inequality `29/12 > 25/12` at `T=7, L=3, d=3`. -/
theorem oneSided_pawnCap_white_ge_black (T L d n : Nat) (hL : 1 ≤ L)
    (hvalid : 1 + (L - 1) * d ≤ T) (hn : 3 ≤ n) :
    (oneSidedStaircase T L d n hL hvalid (by omega)).pawnCapMobility .black ≤
    (oneSidedStaircase T L d n hL hvalid (by omega)).pawnCapMobility .white := by
  let P := oneSidedStaircase T L d n hL hvalid (by omega)
  rw [P.pawnCap_factorization hn .black, P.pawnCap_factorization hn .white]
  unfold Polycube.jumpFraction Color.fl
  have hfw := oneSided_jumpHits_fwd T L d n hL hvalid (by omega) 1 (-1) (by omega)
  have hfb := oneSided_jumpHits_fwd T L d n hL hvalid (by omega) 1 1 (by omega)
  have hbw : P.jumpHits (-1, -1) = min (L - 1) (staircaseCountGe T L d 2) := by
    simpa [P] using oneSided_jumpHits_back T L d n hL hvalid (by omega) 1 (-1)
  have hbb : P.jumpHits (-1, 1) = staircaseCountGe T L d 2 - 1 := by
    simpa [P] using oneSided_jumpHits_back T L d n hL hvalid (by omega) 1 1
  change ((2 * (n - 1) : Nat) : Rat) / (n : Rat) + (P.jumpHits (-1, 1) : Rat) / P.numFrontier +
         (P.jumpHits (1, 1) : Rat) / P.numFrontier ≤
         ((2 * (n - 1) : Nat) : Rat) / (n : Rat) + (P.jumpHits (-1, -1) : Rat) / P.numFrontier +
         (P.jumpHits (1, -1) : Rat) / P.numFrontier
  rw [hfw, hfb, hbw, hbb, oneSided_numFrontier]
  have hL2_le : staircaseCountGe T L d 2 ≤ L := staircaseCountGe_le T L d 2
  have h0 : ((0 : Nat) : Rat) / (L : Rat) = 0 := by grind
  rw [h0, Rat.add_zero, Rat.add_zero]
  rw [Rat.add_le_add_left]
  exact (rat_div_le_div_iff_nat hL hL).mpr (Nat.mul_le_mul_right L (by omega))

/-- **Paper Table 6 & Section 9.1 Worked Examples (`T = 7, L = 3, d = 2, 3, n = 8`)**. -/
theorem table6_d2_knight_overtakes_rook :
    let P := oneSidedStaircase 7 3 2 8 (by omega) (by omega) (by omega)
    P.sliderMobility .rook = 20 ∧ P.knightMobility = 241 / 12 ∧
    P.sliderMobility .rook < P.knightMobility := by
  intro P
  have hR : P.sliderMobility .rook = 20 := by
    dsimp only [P]; rw [oneSided_rook_mobility]; grind
  have hN : P.knightMobility = 241 / 12 := by
    dsimp only [P]; rw [oneSided_knight_mobility]
    have h2 : staircaseCountGe 7 3 2 2 = 3 := by decide
    have h3 : staircaseCountGe 7 3 2 3 = 3 := by decide
    have hm1 : min (3 - 1) 3 = 2 := by decide
    have hm2 : min (3 - 2) 3 = 1 := by decide
    rw [h2, h3, hm1, hm2]; unfold N_bidir; grind
  refine ⟨hR, hN, ?_⟩
  rw [hR, hN, Rat.lt_iff_sub_pos]
  have h : (241 : Rat) / 12 - 20 = (1 : Rat) / 12 := by grind
  rw [h]; exact rat_div_pos (rat_natCast_pos (n := 1) (by omega)) (rat_natCast_pos (n := 12) (by omega))

theorem table6_d3_rook_recovers_and_pawn_asymmetry :
    let P := oneSidedStaircase 7 3 3 8 (by omega) (by omega) (by omega)
    P.sliderMobility .rook = 19 ∧ P.knightMobility = 69 / 4 ∧
    P.knightMobility < P.sliderMobility .rook ∧
    P.pawnCapMobility .white = 29 / 12 ∧ P.pawnCapMobility .black = 25 / 12 := by
  intro P
  have hR : P.sliderMobility .rook = 19 := by
    dsimp only [P]; rw [oneSided_rook_mobility]; grind
  have hN : P.knightMobility = 69 / 4 := by
    dsimp only [P]; rw [oneSided_knight_mobility]
    have h2 : staircaseCountGe 7 3 3 2 = 2 := by decide
    have h3 : staircaseCountGe 7 3 3 3 = 2 := by decide
    have hm1 : min (3 - 1) 2 = 2 := by decide
    have hm2 : min (3 - 2) 2 = 1 := by decide
    rw [h2, h3, hm1, hm2]; unfold N_bidir; grind
  have hPW : P.pawnCapMobility .white = 29 / 12 := by
    dsimp only [P]
    rw [Polycube.pawnCap_factorization (oneSidedStaircase 7 3 3 8 (by omega) (by omega) (by omega)) (by decide) .white]
    unfold Polycube.jumpFraction Color.fl
    have hf := oneSided_jumpHits_fwd 7 3 3 8 (by omega) (by omega) (by omega) 1 (-1) (by omega)
    have hb : (oneSidedStaircase 7 3 3 8 (by omega) (by omega) (by omega)).jumpHits (-1, -1) = 2 := by
      have h := oneSided_jumpHits_back 7 3 3 8 (by omega) (by omega) (by omega) 1 (-1)
      have h2 : staircaseCountGe 7 3 3 2 = 2 := by decide
      simpa [h2] using h
    rw [oneSided_numFrontier]
    change ((2 * (8 - 1) : Nat) : Rat) / (8 : Rat) +
           ((oneSidedStaircase 7 3 3 8 _ _ _).jumpHits (-1, -1) : Rat) / 3 +
           ((oneSidedStaircase 7 3 3 8 _ _ _).jumpHits (1, -1) : Rat) / 3 = _
    rw [hf, hb]; grind
  have hPB : P.pawnCapMobility .black = 25 / 12 := by
    dsimp only [P]
    rw [Polycube.pawnCap_factorization (oneSidedStaircase 7 3 3 8 (by omega) (by omega) (by omega)) (by decide) .black]
    unfold Polycube.jumpFraction Color.fl
    have hf := oneSided_jumpHits_fwd 7 3 3 8 (by omega) (by omega) (by omega) 1 1 (by omega)
    have hb : (oneSidedStaircase 7 3 3 8 (by omega) (by omega) (by omega)).jumpHits (-1, 1) = 1 := by
      have h := oneSided_jumpHits_back 7 3 3 8 (by omega) (by omega) (by omega) 1 1
      have h2 : staircaseCountGe 7 3 3 2 = 2 := by decide
      simpa [h2] using h
    rw [oneSided_numFrontier]
    change ((2 * (8 - 1) : Nat) : Rat) / (8 : Rat) +
           ((oneSidedStaircase 7 3 3 8 _ _ _).jumpHits (-1, 1) : Rat) / 3 +
           ((oneSidedStaircase 7 3 3 8 _ _ _).jumpHits (1, 1) : Rat) / 3 = _
    rw [hf, hb]; grind
  refine ⟨hR, hN, ?_, hPW, hPB⟩
  rw [hR, hN, Rat.lt_iff_sub_pos]
  have h : (19 : Rat) - (69 : Rat) / 4 = (7 : Rat) / 4 := by grind
  rw [h]; exact rat_div_pos (rat_natCast_pos (n := 7) (by omega)) (rat_natCast_pos (n := 4) (by omega))

/-! ### Part 2: Symmetric Two-Sided Staircase `l ∈ {-m..m}, s_l = 1 + |l|*d` (Paper Section 7.4) -/

/-- Timeline indices `{-m, ..., m}` of length `L = 2*m + 1`. -/
def symTimelines (m : Nat) : List Int :=
  (List.range (2 * m + 1)).map fun (i : Nat) => (i : Int) - (m : Int)

theorem mem_symTimelines {m : Nat} {l : Int} :
    l ∈ symTimelines m ↔ -(m : Int) ≤ l ∧ l ≤ (m : Int) := by
  unfold symTimelines
  simp only [List.mem_map, List.mem_range]
  constructor
  · rintro ⟨i, hi, rfl⟩; omega
  · intro ⟨h1, h2⟩
    exact ⟨(l + (m : Int)).toNat, by omega, by omega⟩

theorem symTimelines_nodup (m : Nat) : (symTimelines m).Nodup :=
  nodup_map_of_inj (fun a b h => by omega) List.nodup_range

theorem symTimelines_length (m : Nat) : (symTimelines m).length = 2 * m + 1 := by
  simp [symTimelines]

def twoSidedBoards (T m d : Nat) : List BoardCoord :=
  (symTimelines m).flatMap fun l => timelineBoards l (1 + l.natAbs * d) T

def twoSidedFrontier (T m : Nat) : List BoardCoord :=
  (symTimelines m).map fun l => ((T : Int), l)

theorem mem_twoSidedBoards {T m d : Nat} (hvalid : 1 + m * d ≤ T) {b : BoardCoord} :
    b ∈ twoSidedBoards T m d ↔
    -(m : Int) ≤ b.2 ∧ b.2 ≤ (m : Int) ∧ (1 : Int) + (b.2.natAbs * d : Nat) ≤ b.1 ∧ b.1 ≤ (T : Int) := by
  unfold twoSidedBoards
  simp only [List.mem_flatMap, mem_symTimelines]
  constructor
  · rintro ⟨l, ⟨h1, h2⟩, hb⟩
    have hs : 1 + l.natAbs * d ≤ T := by
      have : l.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
      omega
    rw [mem_timelineBoards hs] at hb
    rcases hb with ⟨hb1, hb2, rfl⟩
    exact ⟨h1, h2, by push_cast at hb1; omega, hb2⟩
  · rintro ⟨h1, h2, h3, h4⟩
    have hs : 1 + b.2.natAbs * d ≤ T := by
      have : b.2.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
      omega
    refine ⟨b.2, ⟨h1, h2⟩, ?_⟩
    rw [mem_timelineBoards hs]
    exact ⟨by omega, h4, rfl⟩

theorem twoSidedBoards_nodup (T m d : Nat) (hvalid : 1 + m * d ≤ T) :
    (twoSidedBoards T m d).Nodup := by
  unfold twoSidedBoards
  suffices ∀ (ls : List Int), ls.Nodup → (∀ l ∈ ls, l.natAbs ≤ m) →
      (ls.flatMap fun l => timelineBoards l (1 + l.natAbs * d) T).Nodup from
    this (symTimelines m) (symTimelines_nodup m) (fun l hl => by
      have := mem_symTimelines.mp hl; omega)
  intro ls hnd hbd
  induction ls with
  | nil => simp
  | cons a as ih =>
    rw [List.nodup_cons] at hnd
    rw [List.flatMap_cons, List.nodup_append]
    refine ⟨timelineBoards_nodup _ _ _, ih hnd.2 (fun l hl => hbd l (by simp [hl])), ?_⟩
    intro x hx y hy hxy
    subst hxy
    simp only [List.mem_flatMap] at hy
    rcases hy with ⟨l, hl, hxl⟩
    have hsa : 1 + a.natAbs * d ≤ T := by
      have : a.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (hbd a (by simp))
      omega
    have hsl : 1 + l.natAbs * d ≤ T := by
      have : l.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (hbd l (by simp [hl]))
      omega
    rw [mem_timelineBoards hsa] at hx
    rw [mem_timelineBoards hsl] at hxl
    exact hnd.1 (hx.2.2 ▸ hxl.2.2 ▸ hl)

theorem twoSidedBoards_length_ge (T m d : Nat) (hvalid : 1 + m * d ≤ T) :
    T ≤ (twoSidedBoards T m d).length ∧ 2 * m + 1 ≤ (twoSidedBoards T m d).length := by
  unfold twoSidedBoards
  have hlen : ∀ (ls : List Int), (ls.flatMap fun l => timelineBoards l (1 + l.natAbs * d) T).length =
      (ls.map fun l => T + 1 - (1 + l.natAbs * d)).sum := by
    intro ls
    induction ls with
    | nil => simp
    | cons a as ih =>
      rw [List.flatMap_cons, List.length_append, timelineBoards_length, ih, List.map_cons, List.sum_cons]
  rw [hlen]
  constructor
  · have h0mem : (0 : Int) ∈ symTimelines m := mem_symTimelines.mpr ⟨by omega, by omega⟩
    suffices ∀ (ls : List Int), (0 : Int) ∈ ls → T ≤ (ls.map fun l => T + 1 - (1 + l.natAbs * d)).sum from
      this (symTimelines m) h0mem
    intro ls hm
    induction ls with
    | nil => cases hm
    | cons a as ih =>
      simp only [List.map_cons, List.sum_cons]
      cases List.mem_cons.mp hm with
      | inl heq => subst heq; simp
      | inr htail => have := ih htail; omega
  · suffices ∀ (ls : List Int), (∀ l ∈ ls, l.natAbs ≤ m) →
        ls.length ≤ (ls.map fun l => T + 1 - (1 + l.natAbs * d)).sum by
      have h := this (symTimelines m) (fun l hl => by have := mem_symTimelines.mp hl; omega)
      rwa [symTimelines_length] at h
    intro ls hbd
    induction ls with
    | nil => simp
    | cons a as ih =>
      simp only [List.length_cons, List.map_cons, List.sum_cons]
      have ha : a.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (hbd a (by simp))
      have := ih (fun l hl => hbd l (by simp [hl]))
      omega

/-- Symmetric two-sided staircase polycube (Paper Section 7.4): `l ∈ {-m..m}`, `s_l = 1 + |l|*d`. -/
def twoSidedStaircase (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) : Polycube where
  boards := twoSidedBoards T m d
  frontier := twoSidedFrontier T m
  n := n
  boards_nodup := twoSidedBoards_nodup T m d hvalid
  frontier_nodup := nodup_map_of_inj (fun a b h => by simp at h; exact h) (symTimelines_nodup m)
  frontier_nonempty := by
    unfold twoSidedFrontier symTimelines
    simp [List.range_succ]
  frontier_sub := by
    intro b hb
    unfold twoSidedFrontier at hb
    simp only [List.mem_map, mem_symTimelines] at hb
    rcases hb with ⟨l, ⟨h1, h2⟩, rfl⟩
    rw [mem_twoSidedBoards hvalid]
    have : l.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
    dsimp only; exact ⟨h1, h2, by omega, by omega⟩
  n_ge_two := hn

theorem twoSided_hasBoard (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) (b : BoardCoord) :
    (twoSidedStaircase T m d n hvalid hn).hasBoard b = true ↔
    -(m : Int) ≤ b.2 ∧ b.2 ≤ (m : Int) ∧ (1 : Int) + (b.2.natAbs * d : Nat) ≤ b.1 ∧ b.1 ≤ (T : Int) := by
  unfold Polycube.hasBoard twoSidedStaircase
  simp [mem_twoSidedBoards hvalid]

theorem twoSided_numFrontier (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) :
    (twoSidedStaircase T m d n hvalid hn).numFrontier = 2 * m + 1 := by
  simp [Polycube.numFrontier, twoSidedStaircase, twoSidedFrontier, symTimelines]

/-- **Subtle Origin-Crossing Theorem (`src/analytics/closed_forms.py:_two_sided_diag_limit`)**:
    On the symmetric two-sided staircase with `d ≥ 1`, crossing the central timeline `l = 0`
    from the inward side NEVER restricts diagonal step count `k`, so the exact diagonal
    ray limit along `(-1, dl)` (`dl ∈ {-1, +1}`) from `(T, l)` is closed-form:
    `min(m - dl*l, T - 1, (T - 1 - dl*l*d) / (d + 1))`! -/
theorem twoSided_diag_raySteps (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hd : 1 ≤ d) (hn : 2 ≤ n)
    (l : Int) (hl : -(m : Int) ≤ l ∧ l ≤ (m : Int)) (dl : Int) (hdl : dl = -1 ∨ dl = 1) :
    let l_eff := dl * l
    let bound_edge := ((m : Int) - l_eff).toNat
    let bound_stair := (((T : Int) - 1 - l_eff * (d : Int)).toNat) / (d + 1)
    (twoSidedStaircase T m d n hvalid hn).mvRaySteps ((T : Int), l) (-1, dl) =
    min (min bound_edge (T - 1)) bound_stair := by
  intro l_eff bound_edge bound_stair
  have hbd := twoSidedBoards_length_ge T m d hvalid
  unfold Polycube.mvRaySteps
  have hne0 : ((-1 : Int), dl) == (0, 0) ↔ False := by rcases hdl with rfl | rfl <;> decide
  simp only [hne0, ite_false]
  apply rayStepsFuel_eq_of_iff
  · unfold Polycube.maxRayBound twoSidedStaircase; simp only []; omega
  · intro k hk
    unfold Polycube.mvStepOk
    rw [twoSided_hasBoard]
    simp only [Int.mul_neg, Int.mul_one]
    have hl_eff_bd : -(m : Int) ≤ l_eff ∧ l_eff ≤ (m : Int) := by
      dsimp only [l_eff]; rcases hdl with rfl | rfl <;> omega
    have hnum_nonneg : (0 : Int) ≤ (T : Int) - 1 - l_eff * (d : Int) := by
      have : l_eff * (d : Int) ≤ (m : Int) * (d : Int) :=
        Int.mul_le_mul_of_nonneg_right hl_eff_bd.2 (by omega)
      have hm : ((m * d : Nat) : Int) = (m : Int) * (d : Int) := Int.natCast_mul m d
      omega
    -- Reflection symmetry: `(l + k * dl).natAbs = (l_eff + k).natAbs`
    have habs_eq : (l + (k : Int) * dl).natAbs = (l_eff + (k : Int)).natAbs := by
      dsimp only [l_eff]
      rcases hdl with rfl | rfl
      · have h1 : l + (k : Int) * (-1) = -((-1) * l + (k : Int)) := by grind
        rw [h1, Int.natAbs_neg]
      · have h1 : l + (k : Int) * 1 = 1 * l + (k : Int) := by grind
        rw [h1]
    have hdiv_iff : k ≤ bound_stair ↔ k * (d + 1) ≤ ((T : Int) - 1 - l_eff * (d : Int)).toNat :=
      Nat.le_div_iff_mul_le (by omega)
    have hkmul : ((k * (d + 1) : Nat) : Int) = (k : Int) * (d : Int) + (k : Int) := by
      push_cast; grind
    have hbd_in : (-(m : Int) ≤ l + (k : Int) * dl ∧ l + (k : Int) * dl ≤ (m : Int)) ↔
                  k ≤ bound_edge := by
      dsimp only [bound_edge, l_eff]
      rcases hdl with rfl | rfl <;> omega
    constructor
    · rintro ⟨h1, h2, h3, _⟩
      have hk_edge : k ≤ bound_edge := hbd_in.mp ⟨h1, h2⟩
      have hk_T : k ≤ T - 1 := by omega
      have hge_eff : (l_eff + (k : Int)) * (d : Int) ≤ (((l + (k : Int) * dl).natAbs * d : Nat) : Int) := by
        rw [habs_eq, Int.natCast_mul]
        have hle_abs : l_eff + (k : Int) ≤ ((l_eff + (k : Int)).natAbs : Int) := Int.le_natAbs
        exact Int.mul_le_mul_of_nonneg_right hle_abs (by omega)
      have hkd : k * (d + 1) ≤ ((T : Int) - 1 - l_eff * (d : Int)).toNat := by
        have hlin : (l_eff + (k : Int)) * (d : Int) = l_eff * (d : Int) + (k : Int) * (d : Int) := by grind
        omega
      have hk_stair := hdiv_iff.mpr hkd
      omega
    · intro hle
      have hk_edge : k ≤ bound_edge := by omega
      have hk_T : k ≤ T - 1 := by omega
      have hk_stair : k ≤ bound_stair := by omega
      have hkd := hdiv_iff.mp hk_stair
      obtain ⟨h1, h2⟩ := hbd_in.mpr hk_edge
      have hstair : (1 : Int) + (((l + (k : Int) * dl).natAbs * d : Nat) : Int) ≤ (T : Int) + -(k : Int) := by
        rw [habs_eq, Int.natCast_mul]
        by_cases hsign : 0 ≤ l_eff + (k : Int)
        · have habs : ((l_eff + (k : Int)).natAbs : Int) = l_eff + (k : Int) := by omega
          rw [habs]
          have hlin : (l_eff + (k : Int)) * (d : Int) = l_eff * (d : Int) + (k : Int) * (d : Int) := by grind
          omega
        · -- Inward side `l_eff + k < 0`: `|l_eff + k| = -(l_eff + k) ≤ m - k`, and `d ≥ 1`!
          have habs : ((l_eff + (k : Int)).natAbs : Int) = -(l_eff + (k : Int)) := by omega
          rw [habs]
          have hlin : -(l_eff + (k : Int)) * (d : Int) = (-l_eff) * (d : Int) - (k : Int) * (d : Int) := by grind
          rw [hlin]
          have hml : (-l_eff) * (d : Int) ≤ (m : Int) * (d : Int) :=
            Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
          have hkd1 : (k : Int) ≤ (k : Int) * (d : Int) := by
            have : k ≤ k * d := Nat.le_mul_of_pos_right k hd
            exact_mod_cast this
          have hm : ((m * d : Nat) : Int) = (m : Int) * (d : Int) := Int.natCast_mul m d
          omega
      exact ⟨h1, h2, hstair, by omega⟩

/-- **Paper Section 7.4 — Exact Rook Mobility on ANY Symmetric Two-Sided Staircase**:
    `M̄(R) = 2(n - 1) + (L - 1) + (T - 1) - (L² - 1) * d / (4 * L)` where `L = 2*m + 1`. -/
theorem twoSided_rook_totalRayLength_back (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) :
    (twoSidedStaircase T m d n hvalid hn).totalRayLength (-1, 0) + m * (m + 1) * d =
    (2 * m + 1) * (T - 1) := by
  let P := twoSidedStaircase T m d n hvalid hn
  have hbd := twoSidedBoards_length_ge T m d hvalid
  unfold Polycube.totalRayLength
  change ((twoSidedFrontier T m).map fun b => P.mvRaySteps b (-1, 0)).sum + _ = _
  unfold twoSidedFrontier
  rw [List.map_map]
  have hray : ∀ l ∈ symTimelines m, P.mvRaySteps ((T : Int), l) (-1, 0) = T - 1 - l.natAbs * d := by
    intro l hl
    have hl' := mem_symTimelines.mp hl
    unfold Polycube.mvRaySteps
    simp only [show ((-1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
    apply rayStepsFuel_eq_of_iff
    · unfold Polycube.maxRayBound P twoSidedStaircase; simp only []; omega
    · intro k hk
      unfold Polycube.mvStepOk
      rw [twoSided_hasBoard]
      have : l.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
      simp only [Int.mul_neg, Int.mul_one, Int.mul_zero, Int.add_zero]
      omega
  have hcongr :
      ((symTimelines m).map ((fun b => P.mvRaySteps b (-1, 0)) ∘ fun l => ((T : Int), l))).sum =
      ((symTimelines m).map fun l => T - 1 - l.natAbs * d).sum := by
    apply sum_map_congr; intro l hl; simp only [Function.comp]; exact hray l hl
  rw [hcongr]
  have hsum_abs : ((symTimelines m).map fun l => l.natAbs).sum = m * (m + 1) := by
    unfold symTimelines
    rw [List.map_map]
    suffices ∀ m : Nat,
        ((List.range (2 * m + 1)).map fun (i : Nat) => ((i : Int) - (m : Int)).natAbs).sum =
        m * (m + 1) from this m
    intro k
    induction k with
    | zero => decide
    | succ k' ih =>
      -- Shift range `0..2k'+2`: element `0` has `|0-(k'+1)| = k'+1`, element `2k'+2` has `|(2k'+2)-(k'+1)| = k'+1`,
      -- and middle `1..2k'+1` has `|j+1 - (k'+1)| = |j - k'|`!
      have hr : 2 * (k' + 1) + 1 = (2 * k' + 1) + 2 := by omega
      rw [hr, range_succ_sum]
      have hfirst :
          ((List.range (2 * k' + 1 + 1)).map fun (i : Nat) => ((i : Int) - ((k' + 1 : Nat) : Int)).natAbs).sum =
          (k' + 1) + ((List.range (2 * k' + 1)).map fun (i : Nat) => ((i : Int) - (k' : Int)).natAbs).sum := by
        rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map]
        have hc0 : (((0 : Nat) : Int) - ((k' + 1 : Nat) : Int)).natAbs = k' + 1 := by omega
        rw [hc0]
        congr 1
        apply sum_map_congr; intro j _
        simp only [Function.comp]
        have : (((j + 1 : Nat) : Int) - ((k' + 1 : Nat) : Int)) = (j : Int) - (k' : Int) := by omega
        rw [this]
      rw [hfirst, ih]
      have hlast : (((2 * k' + 1 + 1 : Nat) : Int) - ((k' + 1 : Nat) : Int)).natAbs = k' + 1 := by omega
      rw [hlast]
      grind
  have hadd :
      ((symTimelines m).map fun l => T - 1 - l.natAbs * d).sum +
      ((symTimelines m).map fun l => l.natAbs * d).sum = (2 * m + 1) * (T - 1) := by
    rw [← sum_map_add]
    have hc : ((symTimelines m).map fun l => (T - 1 - l.natAbs * d) + l.natAbs * d).sum =
              ((symTimelines m).map fun _ => T - 1).sum := by
      apply sum_map_congr; intro l hl
      have hl' := mem_symTimelines.mp hl
      have : l.natAbs * d ≤ m * d := Nat.mul_le_mul_right d (by omega)
      omega
    rw [hc, sum_map_const, symTimelines_length]
  rw [sum_map_mul_right, hsum_abs] at hadd
  exact hadd

/-- **Paper Section 7.4 — Exact Rook Mobility on ANY Symmetric Two-Sided Staircase**:
    `M̄(R) = 2(n - 1) + (L - 1) + (T - 1) - (L² - 1) * d / (4 * L)` where `L = 2*m + 1`. -/
theorem twoSided_rook_mobility (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) :
    let L := 2 * m + 1
    (twoSidedStaircase T m d n hvalid hn).sliderMobility .rook =
    ((2 * (n - 1) + (L - 1) + (T - 1) : Nat) : Rat) -
    (((L * L - 1) * d : Nat) : Rat) / ((4 * L : Nat) : Rat) := by
  intro L
  let P := twoSidedStaircase T m d n hvalid hn
  have hbd := twoSidedBoards_length_ge T m d hvalid
  have hmax : T - 1 ≤ P.maxRayBound ∧ L - 1 ≤ P.maxRayBound ∧ n ≤ P.maxRayBound := by
    change T - 1 ≤ n + (twoSidedBoards T m d).length ∧
           (2 * m + 1) - 1 ≤ n + (twoSidedBoards T m d).length ∧
           n ≤ n + (twoSidedBoards T m d).length
    omega
  have hback := twoSided_rook_totalRayLength_back T m d n hvalid hn
  have hsum_dir : P.totalSliderMoves .rook =
      n * n * L * (2 * (n - 1) + (L - 1)) + n * n * P.totalRayLength (-1, 0) := by
    rw [P.slider_factorization_total .rook]
    unfold Polycube.factorizedSliderTotal
    have hdirs : sliderDirs .rook =
        [(-1, 0, 0, 0), (0, -1, 0, 0), (0, 0, -1, 0), (0, 0, 0, -1),
         (0, 0, 0, 1), (0, 0, 1, 0), (0, 1, 0, 0), (1, 0, 0, 0)] := by decide
    rw [hdirs]
    have hray_zero : ∀ k, 1 ≤ k → k ≤ P.maxRayBound → P.rayCount (0, 0) k = L := by
      intro k _ hkb
      unfold Polycube.rayCount Polycube.mvRaySteps
      change ((twoSidedFrontier T m).map fun _ => if k ≤ P.maxRayBound then 1 else 0).sum = L
      simp only [hkb, ite_true, sum_map_const, twoSidedFrontier, List.length_map,
        symTimelines_length, Nat.mul_one]
      rfl
    have hray_fwd : ∀ k, 1 ≤ k → P.rayCount (1, 0) k = 0 := by
      intro k hk
      unfold Polycube.rayCount
      change ((twoSidedFrontier T m).map fun b => if k ≤ P.mvRaySteps b (1, 0) then 1 else 0).sum = 0
      have hcongr :
          ((twoSidedFrontier T m).map fun b => if k ≤ P.mvRaySteps b (1, 0) then 1 else 0).sum =
          ((twoSidedFrontier T m).map fun _ => 0).sum := by
        apply sum_map_congr; intro b hb
        unfold twoSidedFrontier at hb
        simp only [List.mem_map] at hb
        rcases hb with ⟨l, _, rfl⟩
        have h0 : P.mvRaySteps ((T : Int), l) (1, 0) = 0 := by
          unfold Polycube.mvRaySteps
          simp only [show ((1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ 0 _ (Nat.zero_le _)
          intro j hj; unfold Polycube.mvStepOk; rw [twoSided_hasBoard]; dsimp only; omega
        rw [h0]; simp [show ¬(k ≤ 0) by omega]
      rw [hcongr, sum_map_const]; simp
    have hray_tl_pos : ∀ k, 1 ≤ k → P.rayCount (0, 1) k = L - k := by
      intro k hk
      unfold Polycube.rayCount
      change ((twoSidedFrontier T m).map fun b => if k ≤ P.mvRaySteps b (0, 1) then 1 else 0).sum = L - k
      unfold twoSidedFrontier symTimelines
      rw [List.map_map, List.map_map]
      have hcongr :
          ((List.range L).map (((fun b => if k ≤ P.mvRaySteps b (0, 1) then 1 else 0) ∘
            fun l => ((T : Int), l)) ∘ fun (i : Nat) => (i : Int) - (m : Int))).sum =
          ((List.range L).map fun i => if k ≤ L - 1 - i then 1 else 0).sum := by
        apply sum_map_congr; intro i hi
        have hi' : i < L := List.mem_range.mp hi
        simp only [Function.comp]
        have hr : P.mvRaySteps ((T : Int), (i : Int) - (m : Int)) (0, 1) = L - 1 - i := by
          unfold Polycube.mvRaySteps
          simp only [show ((0 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ (L - 1 - i) _ (by omega)
          intro j hj; unfold Polycube.mvStepOk; rw [twoSided_hasBoard]
          dsimp only; simp only [Int.mul_zero, Int.add_zero, Int.mul_one]
          constructor
          · rintro ⟨_, h2, _, _⟩; omega
          · intro hle
            have hle' : (((i : Int) - (m : Int) + (j : Int)).natAbs) * d ≤ m * d :=
              Nat.mul_le_mul_right d (by omega)
            omega
        rw [hr]
      rw [hcongr, sum_range_rev_ge L k hk]
    have hray_tl_neg : ∀ k, 1 ≤ k → P.rayCount (0, -1) k = L - k := by
      intro k hk
      unfold Polycube.rayCount
      change ((twoSidedFrontier T m).map fun b => if k ≤ P.mvRaySteps b (0, -1) then 1 else 0).sum = L - k
      unfold twoSidedFrontier symTimelines
      rw [List.map_map, List.map_map]
      have hcongr :
          ((List.range L).map (((fun b => if k ≤ P.mvRaySteps b (0, -1) then 1 else 0) ∘
            fun l => ((T : Int), l)) ∘ fun (i : Nat) => (i : Int) - (m : Int))).sum =
          ((List.range L).map fun i => if k ≤ i then 1 else 0).sum := by
        apply sum_map_congr; intro i hi
        have hi' : i < L := List.mem_range.mp hi
        simp only [Function.comp]
        have hr : P.mvRaySteps ((T : Int), (i : Int) - (m : Int)) (0, -1) = i := by
          unfold Polycube.mvRaySteps
          simp only [show ((0 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
          apply rayStepsFuel_eq_of_iff _ i _ (by omega)
          intro j hj; unfold Polycube.mvStepOk; rw [twoSided_hasBoard]
          dsimp only; simp only [Int.mul_zero, Int.add_zero, Int.mul_neg, Int.mul_one]
          constructor
          · rintro ⟨h1, _, _, _⟩; omega
          · intro hle
            have hle' : (((i : Int) - (m : Int) + -(j : Int)).natAbs) * d ≤ m * d :=
              Nat.mul_le_mul_right d (by omega)
            omega
        rw [hr]
      rw [hcongr, sum_range_ge L k]
    have hsum_back :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (-1, 0) (j + 1)).sum =
        n * n * P.totalRayLength (-1, 0) := by
      unfold Polycube.rayCount Polycube.totalRayLength
      change ((List.range P.maxRayBound).map fun j =>
        n * n * (P.frontier.map fun b => if j + 1 ≤ P.mvRaySteps b (-1, 0) then 1 else 0).sum).sum = _
      rw [sum_map_mul_left]
      congr 1
      rw [sum_swap]
      apply sum_map_congr; intro b _
      have hmin := Polycube.min_eq_sum_indicators P.maxRayBound (P.mvRaySteps b (-1, 0))
        (P.mvRaySteps b (-1, 0)) (P.mvRaySteps_le_bound b (-1, 0)) (P.mvRaySteps_le_bound b (-1, 0))
      rw [Nat.min_self] at hmin
      refine Eq.trans ?_ hmin.symm
      apply sum_map_congr; intro j _
      by_cases hc : j + 1 ≤ P.mvRaySteps b (-1, 0) <;> simp [hc]
    have hsp1 :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum =
        n * L * sLinear (n - 1) n := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * L).sum := by
        apply sum_map_congr; intro j hj
        rw [hray_zero (j + 1) (by omega) (by have := List.mem_range.mp hj; omega)]
      rw [hc]
      have h := box_sum_a_constL P.maxRayBound L n 1 hmax.2.2 (Or.inl rfl)
      simpa using h
    have htl_pos :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum =
        n * n * sLinear (L - 1) L := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * (L - (j + 1))).sum := by
        apply sum_map_congr; intro j _; rw [hray_tl_pos (j + 1) (by omega)]
      rw [hc]
      exact box_sum_a_linL P.maxRayBound L n 0 hmax.2.1 hmax.2.2 (by omega)
    have htl_neg :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum =
        n * n * sLinear (L - 1) L := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * (L - (j + 1))).sum := by
        apply sum_map_congr; intro j _; rw [hray_tl_neg (j + 1) (by omega)]
      rw [hc]
      exact box_sum_a_linL P.maxRayBound L n 0 hmax.2.1 hmax.2.2 (by omega)
    have hfwd :
        ((List.range P.maxRayBound).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum = 0 := by
      have hc :
          ((List.range P.maxRayBound).map fun j =>
            Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum =
          ((List.range P.maxRayBound).map fun _ => 0).sum := by
        apply sum_map_congr; intro j _; rw [hray_fwd (j + 1) (by omega)]; simp
      rw [hc, sum_map_const]; simp
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      spatialDegree, mvProj, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg,
      Nat.add_zero, Nat.zero_add]
    change
      ((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (-1, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, -1) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (0, 1) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 0 (j + 1) n * P.rayCount (1, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum +
      (((List.range P.maxRayBound).map fun j => Polycube.spatialFactor 1 (j + 1) n * P.rayCount (0, 0) (j + 1)).sum + 0))))))) = _
    rw [hsp1, hsum_back, htl_neg, htl_pos, hfwd]
    have hsn : 2 * sLinear (n - 1) n = (n - 1) * n := by
      have h := two_mul_sLinear (n - 1) n (by omega)
      have h1 : (n - 1) + 1 = n := by omega
      rw [h1] at h; grind
    have hsL : 2 * sLinear (L - 1) L = (L - 1) * L := by
      have h := two_mul_sLinear (L - 1) L (by omega)
      have h1 : (L - 1) + 1 = L := by omega
      rw [h1] at h; grind
    grind
  unfold Polycube.sliderMobility
  change (P.totalSliderMoves .rook : Rat) / ((n * n * P.numFrontier : Nat) : Rat) = _
  rw [hsum_dir, twoSided_numFrontier]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by dsimp only [L]; omega)
  have hden_ne : ((n * n * L : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by dsimp only [L]; omega)))
  have h4L_ne : ((4 * L : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos (by omega) (by dsimp only [L]; omega)))
  have hL2 : L * L - 1 = 4 * m * (m + 1) := by dsimp only [L]; grind
  rw [hL2]
  have hback_rat :
      (P.totalRayLength (-1, 0) : Rat) + ((m * (m + 1) * d : Nat) : Rat) =
      ((L * (T - 1) : Nat) : Rat) := by
    exact_mod_cast hback
  change ((n * n * L * (2 * (n - 1) + (L - 1)) + n * n * P.totalRayLength (-1, 0) : Nat) : Rat) /
         ((n * n * L : Nat) : Rat) = _
  have hL_eq : (L : Rat) = 2 * (m : Rat) + 1 := by dsimp only [L]; simp only [Rat.natCast_add, Rat.natCast_mul]; grind
  have hback_r : (P.totalRayLength (-1, 0) : Rat) = (L : Rat) * ((T - 1 : Nat) : Rat) - (m : Rat) * ((m : Rat) + 1) * (d : Rat) := by
    simp only [Rat.natCast_add, Rat.natCast_mul] at hback_rat; grind
  have hsplit :
      ((n * n * L * (2 * (n - 1) + (L - 1)) + n * n * P.totalRayLength (-1, 0) : Nat) : Rat) /
      ((n * n * L : Nat) : Rat) =
      ((2 * (n - 1) + (L - 1) : Nat) : Rat) + (P.totalRayLength (-1, 0) : Rat) / (L : Rat) := by
    simp only [Rat.natCast_add, Rat.natCast_mul] at hden_ne ⊢
    grind
  rw [hsplit, hback_r]
  simp only [Rat.natCast_add, Rat.natCast_mul] at h4L_ne ⊢
  grind

/-- **Paper Section 9.1 — Exact White/Black Symmetry on Symmetric Two-Sided Staircases**:
    On EVERY symmetric two-sided staircase, `jumpHits(dt, -dl) = jumpHits(dt, dl)`, hence
    White and Black Pawns (and Brawns) have IDENTICAL capture mobility! -/
theorem twoSided_jumpHits_sym (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 2 ≤ n) (dt dl : Int) :
    (twoSidedStaircase T m d n hvalid hn).jumpHits (dt, -dl) =
    (twoSidedStaircase T m d n hvalid hn).jumpHits (dt, dl) := by
  let P := twoSidedStaircase T m d n hvalid hn
  unfold Polycube.jumpHits
  change ((twoSidedFrontier T m).map fun b => if P.hasBoard (b.1 + dt, b.2 + -dl) then 1 else 0).sum =
         ((twoSidedFrontier T m).map fun b => if P.hasBoard (b.1 + dt, b.2 + dl) then 1 else 0).sum
  unfold twoSidedFrontier
  rw [List.map_map, List.map_map]
  -- Negation `l ↦ -l` is a permutation of `symTimelines m`!
  have hperm : (symTimelines m).Perm ((symTimelines m).map (fun l => -l)) := by
    rw [List.perm_iff_count]
    intro x
    have hnd1 : (symTimelines m).Nodup := symTimelines_nodup m
    have hnd2 : ((symTimelines m).map (fun l => -l)).Nodup :=
      nodup_map_of_inj (fun a b h => by omega) hnd1
    by_cases hx : x ∈ symTimelines m
    · have hx2 : x ∈ (symTimelines m).map (fun l => -l) := by
        rw [List.mem_map]
        have hx' := mem_symTimelines.mp hx
        exact ⟨-x, mem_symTimelines.mpr ⟨by omega, by omega⟩, by omega⟩
      rw [Polycube.count_eq_one_of_nodup hnd1 hx, Polycube.count_eq_one_of_nodup hnd2 hx2]
    · have hx2 : x ∉ (symTimelines m).map (fun l => -l) := by
        intro hm
        rcases List.mem_map.mp hm with ⟨y, hy, rfl⟩
        have hy' := mem_symTimelines.mp hy
        exact hx (mem_symTimelines.mpr ⟨by omega, by omega⟩)
      rw [List.count_eq_zero.mpr hx, List.count_eq_zero.mpr hx2]
  have hsum := Polycube.perm_sum_eq (hperm.map (fun l => if P.hasBoard ((T : Int) + dt, l + -dl) then 1 else 0))
  change ((symTimelines m).map fun l => if P.hasBoard ((T : Int) + dt, l + -dl) then 1 else 0).sum =
         ((symTimelines m).map fun l => if P.hasBoard ((T : Int) + dt, l + dl) then 1 else 0).sum
  rw [hsum, List.map_map]
  apply sum_map_congr; intro l _
  simp only [Function.comp]
  have hiff : P.hasBoard ((T : Int) + dt, -l + -dl) = true ↔ P.hasBoard ((T : Int) + dt, l + dl) = true := by
    rw [twoSided_hasBoard, twoSided_hasBoard]
    dsimp only
    have habs : (-l + -dl).natAbs = (l + dl).natAbs := by
      have h : -l + -dl = -(l + dl) := by omega
      rw [h, Int.natAbs_neg]
    rw [habs]; omega
  cases h1 : P.hasBoard ((T : Int) + dt, -l + -dl) <;>
  cases h2 : P.hasBoard ((T : Int) + dt, l + dl) <;> simp_all

theorem twoSided_pawnCap_symmetry (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 3 ≤ n) :
    (twoSidedStaircase T m d n hvalid (by omega)).pawnCapMobility .white =
    (twoSidedStaircase T m d n hvalid (by omega)).pawnCapMobility .black := by
  let P := twoSidedStaircase T m d n hvalid (by omega)
  rw [P.pawnCap_factorization hn .white, P.pawnCap_factorization hn .black]
  unfold Polycube.jumpFraction Color.fl
  have h1 := twoSided_jumpHits_sym T m d n hvalid (by omega) (-1) 1
  have h2 := twoSided_jumpHits_sym T m d n hvalid (by omega) 1 1
  change ((2 * (n - 1) : Nat) : Rat) / n + (P.jumpHits (-1, -1) : Rat) / P.numFrontier +
         (P.jumpHits (1, -1) : Rat) / P.numFrontier =
         ((2 * (n - 1) : Nat) : Rat) / n + (P.jumpHits (-1, 1) : Rat) / P.numFrontier +
         (P.jumpHits (1, 1) : Rat) / P.numFrontier
  rw [h1, h2]

theorem twoSided_brawnCap_symmetry (T m d n : Nat) (hvalid : 1 + m * d ≤ T) (hn : 3 ≤ n) :
    (twoSidedStaircase T m d n hvalid (by omega)).brawnCapMobility .white =
    (twoSidedStaircase T m d n hvalid (by omega)).brawnCapMobility .black := by
  let P := twoSidedStaircase T m d n hvalid (by omega)
  rw [P.brawnCap_factorization hn .white, P.brawnCap_factorization hn .black]
  unfold Polycube.jumpFraction Color.fl
  have h1 := twoSided_jumpHits_sym T m d n hvalid (by omega) (-1) 1
  have h2 := twoSided_jumpHits_sym T m d n hvalid (by omega) 1 1
  have h3 := twoSided_jumpHits_sym T m d n hvalid (by omega) 0 1
  change ((2 * (n - 1) : Nat) : Rat) / n + (P.jumpHits (-1, -1) : Rat) / P.numFrontier +
         (P.jumpHits (1, -1) : Rat) / P.numFrontier +
         (1 + ((2 * (n - 1) : Nat) : Rat) / n) * ((P.jumpHits (0, -1) : Rat) / P.numFrontier) +
         (P.jumpHits (-1, 0) : Rat) / P.numFrontier =
         ((2 * (n - 1) : Nat) : Rat) / n + (P.jumpHits (-1, 1) : Rat) / P.numFrontier +
         (P.jumpHits (1, 1) : Rat) / P.numFrontier +
         (1 + ((2 * (n - 1) : Nat) : Rat) / n) * ((P.jumpHits (0, 1) : Rat) / P.numFrontier) +
         (P.jumpHits (-1, 0) : Rat) / P.numFrontier
  rw [h1, h2, h3]

/-! ### Paper Section 7.4, 11.2 & Table 9 — Standard Example (`T = 10, m = 2, d = 2, n = 8`) -/

def standardExample : Polycube := twoSidedStaircase 10 2 2 8 (by omega) (by omega)

theorem standardExample_numBoards : standardExample.numBoards = 38 := by decide
theorem standardExample_numFrontier : standardExample.numFrontier = 5 := by decide

theorem standardExample_meanRayBack : standardExample.meanRayLength (-1, 0) = 33 / 5 := by
  have h := twoSided_rook_totalRayLength_back 10 2 2 8 (by omega) (by omega)
  unfold Polycube.meanRayLength standardExample
  rw [twoSided_numFrontier]
  have htot : (twoSidedStaircase 10 2 2 8 (by omega) (by omega)).totalRayLength (-1, 0) = 33 := by
    omega
  rw [htot]; grind

theorem standardExample_rook : standardExample.sliderMobility .rook = 123 / 5 := by
  rw [standardExample.slider_factorization .rook]
  have hnum : standardExample.factorizedSliderTotal .rook = 7872 := by decide
  have hden : standardExample.n * standardExample.n * standardExample.numFrontier = 320 := by decide
  rw [hnum, hden]; grind

theorem standardExample_knight : standardExample.knightMobility = 471 / 20 := by
  have ho1 : (mvOrtho1.map fun μ => standardExample.jumpHits μ).sum = 13 := by decide
  have ho2 : (mvOrtho2.map fun μ => standardExample.jumpHits μ).sum = 11 := by decide
  have hp : (mvKnightPure.map fun μ => standardExample.jumpHits μ).sum = 14 := by decide
  have htot : standardExample.totalKnightMoves = 7536 := by
    rw [standardExample.knight_factorization_total, ho1, ho2, hp]
    decide
  have hden : standardExample.n * standardExample.n * standardExample.numFrontier = 320 := by decide
  unfold Polycube.knightMobility
  rw [htot, hden]; grind

/-- **Paper Section 11.2 — Standard Example Critical Stationarity `q* = 7/44 ≈ 0.159`**
    and stationary Rook `M̄^(1)(R) = 18 < 23.55 = M̄(N)`. -/
theorem standardExample_stationary_rook_and_qStar :
    standardExample.sliderMobility_ownPast .rook = 18 ∧
    standardExample.criticalQ = 7 / 44 ∧
    standardExample.sliderMobility_ownPast .rook < standardExample.knightMobility := by
  have hR1 : standardExample.sliderMobility_ownPast .rook = 18 := by
    rw [standardExample.rook_own_past_loss, standardExample_rook, standardExample_meanRayBack]
    grind
  have hq : standardExample.criticalQ = 7 / 44 := by
    unfold Polycube.criticalQ
    rw [standardExample_rook, standardExample_knight, standardExample_meanRayBack]
    grind
  refine ⟨hR1, hq, ?_⟩
  rw [hR1, standardExample_knight, Rat.lt_iff_sub_pos]
  have h : (471 : Rat) / 20 - 18 = (111 : Rat) / 20 := by grind
  rw [h]; exact rat_div_pos (rat_natCast_pos (n := 111) (by omega)) (rat_natCast_pos (n := 20) (by omega))

end FiveDChess
