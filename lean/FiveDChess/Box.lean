/-
  FiveDChess.Box
  Faulhaber summation identities, the 4D Hyperbox polycube (`T × L` boards of
  size `n × n`), exact closed-form empty-board mobilities for every piece for all
  `T ≥ 1, L ≥ 1, n ≥ 2` (Paper Sections 4, 5, 8, 9), exact 2D baselines, Section 8.1
  asymptotic rational formulas, and Section 8.2 bounded vs. unbounded theorems.
-/
import FiveDChess.Polycube

namespace FiveDChess

/-! ### Reusable Prefix-Ray Lemma (powers Box and Staircase ray proofs) -/

theorem rayStepsFuel_eq_of_iff_aux (ok : Nat → Bool) (K : Nat) :
    ∀ (f k₀ : Nat), K + 1 ≤ k₀ + f → (∀ i, k₀ ≤ i → (ok i = true ↔ i ≤ K)) →
      Polycube.rayStepsFuel f ok k₀ = if k₀ ≤ K then K + 1 - k₀ else 0 := by
  intro f
  induction f with
  | zero =>
    intro k₀ hk _
    simp only [Polycube.rayStepsFuel]
    have : ¬(k₀ ≤ K) := by omega
    simp [this]
  | succ f' ih =>
    intro k₀ hk hok
    simp only [Polycube.rayStepsFuel]
    by_cases hle : k₀ ≤ K
    · have htrue : ok k₀ = true := (hok k₀ (Nat.le_refl k₀)).mpr hle
      simp only [htrue, ite_true, hle]
      rw [ih (k₀ + 1) (by omega) (fun i hi => hok i (by omega))]
      split <;> omega
    · have hfalse : ok k₀ = false := by
        cases hc : ok k₀
        · rfl
        · exact absurd ((hok k₀ (Nat.le_refl k₀)).mp hc) hle
      simp only [hfalse, Bool.false_eq_true, ite_false, hle]

/-- If `ok k = true ↔ k ≤ K` for all `k ≥ 1` and `K ≤ fuel`, then `rayStepsFuel fuel ok 1 = K`. -/
theorem rayStepsFuel_eq_of_iff (fuel K : Nat) (ok : Nat → Bool)
    (hK : K ≤ fuel) (hok : ∀ k, 1 ≤ k → (ok k = true ↔ k ≤ K)) :
    Polycube.rayStepsFuel fuel ok 1 = K := by
  have h := rayStepsFuel_eq_of_iff_aux ok K fuel 1 (by omega) hok
  rw [h]
  split <;> omega

/-! ### Faulhaber Summation Primitives (Paper Section 8.1) -/

/-- `∑_{k=1}^m k` -/
def sumK (m : Nat) : Nat := ((List.range m).map fun j => j + 1).sum

/-- `∑_{k=1}^m k²` -/
def sumK2 (m : Nat) : Nat := ((List.range m).map fun j => (j + 1) * (j + 1)).sum

/-- `∑_{k=1}^m k³` -/
def sumK3 (m : Nat) : Nat := ((List.range m).map fun j => (j + 1) * (j + 1) * (j + 1)).sum

theorem two_mul_sumK (m : Nat) : 2 * sumK m = m * (m + 1) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    unfold sumK at ih ⊢
    rw [range_succ_sum]
    grind

theorem six_mul_sumK2 (m : Nat) : 6 * sumK2 m = m * (m + 1) * (2 * m + 1) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    unfold sumK2 at ih ⊢
    rw [range_succ_sum]
    grind

theorem four_mul_sumK3 (m : Nat) : 4 * sumK3 m = m * m * (m + 1) * (m + 1) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    unfold sumK3 at ih ⊢
    rw [range_succ_sum]
    grind

/-- `S_linear(m, a) = ∑_{k=1}^m (a - k)` -/
def sLinear (m a : Nat) : Nat :=
  ((List.range m).map fun j => a - (j + 1)).sum

/-- `S_bilinear(m, a, b) = ∑_{k=1}^m (a - k)(b - k)` -/
def sBilinear (m a b : Nat) : Nat :=
  ((List.range m).map fun j => (a - (j + 1)) * (b - (j + 1))).sum

/-- `S_cubic(m, n, L) = ∑_{k=1}^m (n - k)²(L - k)` -/
def sCubic (m n L : Nat) : Nat :=
  ((List.range m).map fun j => (n - (j + 1)) * (n - (j + 1)) * (L - (j + 1))).sum

theorem two_mul_sLinear (m a : Nat) (hm : m ≤ a) :
    2 * sLinear m a + m * (m + 1) = 2 * m * a := by
  induction m with
  | zero => simp [sLinear]
  | succ m ih =>
    unfold sLinear at ih ⊢
    rw [range_succ_sum]
    have hih := ih (by omega)
    obtain ⟨a', ha'⟩ : ∃ a', a = a' + (m + 1) := ⟨a - (m + 1), by omega⟩
    subst ha'
    have hsub : a' + (m + 1) - (m + 1) = a' := by omega
    rw [hsub]
    grind

/-- Exact polynomial identity for `S_bilinear` (cleared of denominators). -/
theorem six_mul_sBilinear (m a b : Nat) (ha : m ≤ a) (hb : m ≤ b) :
    6 * sBilinear m a b + 3 * (a + b) * (m * (m + 1)) =
    6 * m * a * b + m * (m + 1) * (2 * m + 1) := by
  induction m with
  | zero => simp [sBilinear]
  | succ m ih =>
    unfold sBilinear at ih ⊢
    rw [range_succ_sum]
    have hih := ih (by omega) (by omega)
    obtain ⟨a', ha'⟩ : ∃ a', a = a' + (m + 1) := ⟨a - (m + 1), by omega⟩
    obtain ⟨b', hb'⟩ : ∃ b', b = b' + (m + 1) := ⟨b - (m + 1), by omega⟩
    subst ha'; subst hb'
    have h1 : a' + (m + 1) - (m + 1) = a' := by omega
    have h2 : b' + (m + 1) - (m + 1) = b' := by omega
    rw [h1, h2]
    grind

/-- Exact polynomial identity for `S_cubic` (cleared of denominators). -/
theorem twelve_mul_sCubic (m n L : Nat) (hn : m ≤ n) (hL : m ≤ L) :
    12 * sCubic m n L + 6 * n * (n + 2 * L) * (m * (m + 1)) + 3 * m * m * (m + 1) * (m + 1) =
    12 * m * n * n * L + 2 * (2 * n + L) * (m * (m + 1) * (2 * m + 1)) := by
  induction m with
  | zero => simp [sCubic]
  | succ m ih =>
    unfold sCubic at ih ⊢
    rw [range_succ_sum]
    have hih := ih (by omega) (by omega)
    obtain ⟨n', hn'⟩ : ∃ n', n = n' + (m + 1) := ⟨n - (m + 1), by omega⟩
    obtain ⟨L', hL'⟩ : ∃ L', L = L' + (m + 1) := ⟨L - (m + 1), by omega⟩
    subst hn'; subst hL'
    have h1 : n' + (m + 1) - (m + 1) = n' := by omega
    have h2 : L' + (m + 1) - (m + 1) = L' := by omega
    rw [h1, h2]
    grind

/-! ### Exact Closed-Form Building Blocks (Paper Section 5.2 & 5.4) -/

/-- `M(a, b) = 4/(ab) * ∑_{k=1}^{min(a,b)-1} (a-k)(b-k)`. -/
def M_bidir2 (a b : Nat) : Rat :=
  ((4 * sBilinear (min a b - 1) a b : Nat) : Rat) / ((a * b : Nat) : Rat)

/-- `M(n, n, L) = 8/(n² L) * ∑_{k=1}^{min(n,L)-1} (n-k)²(L-k)`. -/
def M_bidir3 (n L : Nat) : Rat :=
  ((8 * sCubic (min n L - 1) n L : Nat) : Rat) / ((n * n * L : Nat) : Rat)

/-- `M_T(T; a) = 2/a * ∑_{k=1}^{min(T,a)-1} (a-k)`. -/
def M_back1 (T a : Nat) : Rat :=
  ((2 * sLinear (min T a - 1) a : Nat) : Rat) / (a : Rat)

/-- `M_T(T; a, b) = 4/(ab) * ∑_{k=1}^{min(T,a,b)-1} (a-k)(b-k)`. -/
def M_back2 (T a b : Nat) : Rat :=
  ((4 * sBilinear (min (min T a) b - 1) a b : Nat) : Rat) / ((a * b : Nat) : Rat)

/-- `M_T(T; n, n, L) = 8/(n² L) * ∑_{k=1}^{min(T,n,L)-1} (n-k)²(L-k)`. -/
def M_back3 (T n L : Nat) : Rat :=
  ((8 * sCubic (min (min T n) L - 1) n L : Nat) : Rat) / ((n * n * L : Nat) : Rat)

/-- Bidirectional Knight pair term `N(a, b) = 4/(ab) * ((a-2)(b-1) + (a-1)(b-2))`. -/
def N_bidir (a b : Nat) : Rat :=
  ((4 * ((a - 2) * (b - 1) + (a - 1) * (b - 2)) : Nat) : Rat) / ((a * b : Nat) : Rat)

/-- Backward-turn Knight pair term `N_T(T; a)`. -/
def N_back (T a : Nat) : Rat :=
  ((2 * ((if 3 ≤ T then a - 1 else 0) + (if 2 ≤ T then a - 2 else 0)) : Nat) : Rat) / (a : Rat)

/-! ### The 4D Hyperbox Polycube `hyperbox T L n` (Paper Section 5.1) -/

def hyperboxBoards (T L : Nat) : List BoardCoord :=
  (List.range T).flatMap fun (t : Nat) =>
    (List.range L).map fun (l : Nat) => (((t + 1 : Nat) : Int), (l : Int))

def hyperboxFrontier (T L : Nat) : List BoardCoord :=
  (List.range L).map fun (l : Nat) => ((T : Int), (l : Int))

theorem mem_hyperboxBoards {T L : Nat} {b : BoardCoord} :
    b ∈ hyperboxBoards T L ↔ 1 ≤ b.1 ∧ b.1 ≤ (T : Int) ∧ 0 ≤ b.2 ∧ b.2 < (L : Int) := by
  unfold hyperboxBoards
  simp only [List.mem_flatMap, List.mem_map, List.mem_range]
  constructor
  · rintro ⟨t, ht, l, hl, rfl⟩
    simp; omega
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨(b.1 - 1).toNat, by omega, b.2.toNat, by omega, ?_⟩
    rcases b with ⟨bt, bl⟩
    simp only [Prod.mk.injEq] at h1 h2 h3 h4 ⊢
    omega

theorem hyperboxBoards_nodup (T L : Nat) : (hyperboxBoards T L).Nodup := by
  unfold hyperboxBoards
  induction T with
  | zero => simp
  | succ t ih =>
    rw [List.range_succ, List.flatMap_append, List.flatMap_cons, List.flatMap_nil, List.append_nil]
    rw [List.nodup_append]
    refine ⟨ih, ?_, ?_⟩
    · exact nodup_map_of_inj (fun a b h => by simp at h; omega) List.nodup_range
    · intro x hx y hy hxy
      subst hxy
      simp only [List.mem_flatMap, List.mem_map, List.mem_range] at hx hy
      rcases hx with ⟨t1, ht1, l1, _, rfl⟩
      rcases hy with ⟨l2, _, heq⟩
      simp at heq; omega

theorem hyperboxFrontier_nodup (T L : Nat) : (hyperboxFrontier T L).Nodup :=
  nodup_map_of_inj (fun a b h => by simp at h; omega) List.nodup_range

theorem hyperboxFrontier_nonempty (T L : Nat) (hL : 1 ≤ L) : hyperboxFrontier T L ≠ [] := by
  unfold hyperboxFrontier
  cases L with
  | zero => omega
  | succ l => simp [List.range_succ]

theorem hyperboxFrontier_sub (T L : Nat) (hT : 1 ≤ T) :
    ∀ b ∈ hyperboxFrontier T L, b ∈ hyperboxBoards T L := by
  intro b hb
  unfold hyperboxFrontier at hb
  simp only [List.mem_map, List.mem_range] at hb
  rcases hb with ⟨l, hl, rfl⟩
  rw [mem_hyperboxBoards]
  simp; omega

/-- Complete 4D hyperbox polycube: `L` timelines `0..L-1`, each running turns `1..T`, frontier at `t = T`. -/
def hyperbox (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) : Polycube where
  boards := hyperboxBoards T L
  frontier := hyperboxFrontier T L
  n := n
  boards_nodup := hyperboxBoards_nodup T L
  frontier_nodup := hyperboxFrontier_nodup T L
  frontier_nonempty := hyperboxFrontier_nonempty T L hL
  frontier_sub := hyperboxFrontier_sub T L hT
  n_ge_two := hn

theorem hyperbox_numFrontier (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).numFrontier = L := by
  simp [Polycube.numFrontier, hyperbox, hyperboxFrontier]

theorem hyperboxBoards_length (T L : Nat) : (hyperboxBoards T L).length = T * L := by
  unfold hyperboxBoards
  induction T with
  | zero => simp
  | succ t ih =>
    rw [List.range_succ, List.flatMap_append, List.flatMap_cons, List.flatMap_nil,
        List.append_nil, List.length_append, List.length_map, List.length_range, ih,
        Nat.succ_mul]

theorem hyperbox_numBoards (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).numBoards = T * L :=
  hyperboxBoards_length T L

theorem hyperbox_bound_ge (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    T - 1 ≤ (hyperbox T L n hT hL hn).maxRayBound ∧
    L - 1 ≤ (hyperbox T L n hT hL hn).maxRayBound ∧
    n ≤ (hyperbox T L n hT hL hn).maxRayBound := by
  have hb : (hyperbox T L n hT hL hn).boards.length = T * L :=
    hyperboxBoards_length T L
  unfold Polycube.maxRayBound
  rw [hb]
  have hTL1 : T ≤ T * L := Nat.le_mul_of_pos_right T hL
  have hTL2 : L ≤ T * L := Nat.le_mul_of_pos_left L hT
  change T - 1 ≤ n + T * L ∧ L - 1 ≤ n + T * L ∧ n ≤ n + T * L
  omega

/-! ### Exact `rayCount W_μ(k)` and `jumpHits(μ)` on the 4D Hyperbox -/

theorem hyperbox_hasBoard (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) (b : BoardCoord) :
    (hyperbox T L n hT hL hn).hasBoard b = true ↔
    1 ≤ b.1 ∧ b.1 ≤ (T : Int) ∧ 0 ≤ b.2 ∧ b.2 < (L : Int) := by
  unfold Polycube.hasBoard hyperbox
  simp [mem_hyperboxBoards]

/-- Exact `mvRaySteps` on the hyperbox for every unit direction `μ ∈ {-1, 0, 1}^2`. -/
theorem hyperbox_mvRaySteps (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n)
    (l : Nat) (hl : l < L) (μ : Dir2D)
    (hμ1 : μ.1 = -1 ∨ μ.1 = 0 ∨ μ.1 = 1) (hμ2 : μ.2 = -1 ∨ μ.2 = 0 ∨ μ.2 = 1) :
    (hyperbox T L n hT hL hn).mvRaySteps ((T : Int), (l : Int)) μ =
    if μ == (0, 0) then (hyperbox T L n hT hL hn).maxRayBound
    else if μ.1 = 1 then 0
    else if μ.1 = 0 then (if μ.2 = 1 then L - 1 - l else l)
    else if μ.2 = 0 then T - 1
    else if μ.2 = 1 then min (T - 1) (L - 1 - l)
    else min (T - 1) l := by
  have hbd := hyperbox_bound_ge T L n hT hL hn
  have hok_eval : ∀ (dt dl : Int) (k : Nat),
      (hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (dt, dl) k = true ↔
      1 ≤ (T : Int) + (k : Int) * dt ∧ (T : Int) + (k : Int) * dt ≤ (T : Int) ∧
      0 ≤ (l : Int) + (k : Int) * dl ∧ (l : Int) + (k : Int) * dl < (L : Int) := by
    intro dt dl k; unfold Polycube.mvStepOk; exact hyperbox_hasBoard T L n hT hL hn _
  rcases μ with ⟨dt, dl⟩
  rcases hμ1 with rfl | rfl | rfl <;> rcases hμ2 with rfl | rfl | rfl
  · unfold Polycube.mvRaySteps
    simp only [show ((-1 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have hK : min (T - 1) l ≤ (hyperbox T L n hT hL hn).maxRayBound := by omega
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound (min (T - 1) l)
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (-1, -1)) hK
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_neg, Int.mul_one]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((-1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound (T - 1)
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (-1, 0)) hbd.1
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_neg, Int.mul_one, Int.mul_zero, Int.add_zero]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((-1 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have hK : min (T - 1) (L - 1 - l) ≤ (hyperbox T L n hT hL hn).maxRayBound := by omega
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound (min (T - 1) (L - 1 - l))
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (-1, 1)) hK
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_neg, Int.mul_one]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((0 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have hK : l ≤ (hyperbox T L n hT hL hn).maxRayBound := by omega
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound l
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (0, -1)) hK
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_neg, Int.mul_one, Int.mul_zero, Int.add_zero]; omega)
    simpa using h
  · simp [Polycube.mvRaySteps]
  · unfold Polycube.mvRaySteps
    simp only [show ((0 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have hK : L - 1 - l ≤ (hyperbox T L n hT hL hn).maxRayBound := by omega
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound (L - 1 - l)
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (0, 1)) hK
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_one, Int.mul_zero, Int.add_zero]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((1 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound 0
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (1, -1)) (Nat.zero_le _)
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_neg, Int.mul_one]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound 0
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (1, 0)) (Nat.zero_le _)
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_one, Int.mul_zero, Int.add_zero]; omega)
    simpa using h
  · unfold Polycube.mvRaySteps
    simp only [show ((1 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false]
    have h := rayStepsFuel_eq_of_iff (hyperbox T L n hT hL hn).maxRayBound 0
      ((hyperbox T L n hT hL hn).mvStepOk ((T : Int), (l : Int)) (1, 1)) (Nat.zero_le _)
      (fun k hk => by rw [hok_eval]; simp only [Int.mul_one]; omega)
    simpa using h

/-- Auxiliary counts over `l ∈ [0, L)`. -/
theorem sum_range_ge (L k : Nat) :
    ((List.range L).map fun l => if k ≤ l then 1 else 0).sum = L - k := by
  induction L with
  | zero => simp
  | succ m ih =>
    rw [range_succ_sum, ih]
    by_cases h : k ≤ m <;> simp [h] <;> omega

theorem sum_range_rev_ge (L k : Nat) (_hk : 1 ≤ k) :
    ((List.range L).map fun l => if k ≤ L - 1 - l then 1 else 0).sum = L - k := by
  have hcongr :
      ((List.range L).map fun l => if k ≤ L - 1 - l then 1 else 0).sum =
      ((List.range L).map fun l => if l < L - k then 1 else 0).sum := by
    apply sum_map_congr; intro l hl
    have hl' : l < L := List.mem_range.mp hl
    have : k ≤ L - 1 - l ↔ l < L - k := by omega
    simp [this]
  rw [hcongr]
  suffices ∀ m c : Nat, c ≤ m → ((List.range m).map fun l => if l < c then 1 else 0).sum = c by
    exact this L (L - k) (Nat.sub_le L k)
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

/-- Exact `rayCount W_μ(k)` on the hyperbox for every unit `μ` and `1 ≤ k ≤ maxRayBound`. -/
theorem hyperbox_rayCount (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n)
    (μ : Dir2D) (hμ1 : μ.1 = -1 ∨ μ.1 = 0 ∨ μ.1 = 1) (hμ2 : μ.2 = -1 ∨ μ.2 = 0 ∨ μ.2 = 1)
    (k : Nat) (hk1 : 1 ≤ k) (hkb : k ≤ (hyperbox T L n hT hL hn).maxRayBound) :
    (hyperbox T L n hT hL hn).rayCount μ k =
    if μ == (0, 0) then L
    else if μ.1 = 1 then 0
    else if μ.1 = 0 then L - k
    else if μ.2 = 0 then (if k ≤ T - 1 then L else 0)
    else (if k ≤ T - 1 then L - k else 0) := by
  unfold Polycube.rayCount
  change ((hyperboxFrontier T L).map fun b =>
      if k ≤ (hyperbox T L n hT hL hn).mvRaySteps b μ then 1 else 0).sum = _
  unfold hyperboxFrontier
  rw [List.map_map]
  have hstep :
      ((List.range L).map ((fun b => if k ≤ (hyperbox T L n hT hL hn).mvRaySteps b μ then 1 else 0) ∘
        fun (l : Nat) => ((T : Int), (l : Int)))).sum =
      ((List.range L).map fun (l : Nat) =>
        if k ≤ (if μ == (0, 0) then (hyperbox T L n hT hL hn).maxRayBound
          else if μ.1 = 1 then 0
          else if μ.1 = 0 then (if μ.2 = 1 then L - 1 - l else l)
          else if μ.2 = 0 then T - 1
          else if μ.2 = 1 then min (T - 1) (L - 1 - l)
          else min (T - 1) l) then 1 else 0).sum := by
    apply sum_map_congr; intro l hl
    simp only [Function.comp]
    rw [hyperbox_mvRaySteps T L n hT hL hn l (List.mem_range.mp hl) μ hμ1 hμ2]
  rw [hstep]
  rcases μ with ⟨dt, dl⟩
  rcases hμ1 with rfl | rfl | rfl <;> rcases hμ2 with rfl | rfl | rfl
  · simp only [show ((-1 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false,
      show (-1 : Int) = 1 ↔ False by decide, show (-1 : Int) = 0 ↔ False by decide]
    by_cases hkt : k ≤ T - 1
    · have hcongr :
          ((List.range L).map fun l => if k ≤ min (T - 1) l then 1 else 0).sum =
          ((List.range L).map fun l => if k ≤ l then 1 else 0).sum := by
        apply sum_map_congr; intro l _; simp [Nat.le_min, hkt]
      rw [hcongr, sum_range_ge]; simp [hkt]
    · have hcongr :
          ((List.range L).map fun l => if k ≤ min (T - 1) l then 1 else 0).sum =
          ((List.range L).map fun _ => 0).sum := by
        apply sum_map_congr; intro l _; simp [Nat.le_min, hkt]
      rw [hcongr, sum_map_const]; simp [hkt]
  · simp only [show ((-1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false,
      show (-1 : Int) = 1 ↔ False by decide, show (-1 : Int) = 0 ↔ False by decide, ite_true]
    rw [sum_map_const, List.length_range]
    split <;> simp
  · simp only [show ((-1 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false,
      show (-1 : Int) = 1 ↔ False by decide, show (-1 : Int) = 0 ↔ False by decide,
      show (1 : Int) = 0 ↔ False by decide, ite_true]
    by_cases hkt : k ≤ T - 1
    · have hcongr :
          ((List.range L).map fun l => if k ≤ min (T - 1) (L - 1 - l) then 1 else 0).sum =
          ((List.range L).map fun l => if k ≤ L - 1 - l then 1 else 0).sum := by
        apply sum_map_congr; intro l _; simp [Nat.le_min, hkt]
      rw [hcongr, sum_range_rev_ge L k hk1]; simp [hkt]
    · have hcongr :
          ((List.range L).map fun l => if k ≤ min (T - 1) (L - 1 - l) then 1 else 0).sum =
          ((List.range L).map fun _ => 0).sum := by
        apply sum_map_congr; intro l _; simp [Nat.le_min, hkt]
      rw [hcongr, sum_map_const]; simp [hkt]
  · simp only [show ((0 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false,
      show (0 : Int) = 1 ↔ False by decide, show (-1 : Int) = 1 ↔ False by decide, ite_true]
    exact sum_range_ge L k
  · simp [hkb, sum_map_const]
  · simp only [show ((0 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false,
      show (0 : Int) = 1 ↔ False by decide, ite_true]
    exact sum_range_rev_ge L k hk1
  · simp only [show ((1 : Int), (-1 : Int)) == (0, 0) ↔ False by decide, ite_false, ite_true]
    have hcongr : ((List.range L).map fun _ => if k ≤ 0 then 1 else 0).sum =
        ((List.range L).map fun _ => 0).sum := by
      apply sum_map_congr; intro _ _; simp [show ¬(k ≤ 0) by omega]
    rw [hcongr, sum_map_const]; simp
  · simp only [show ((1 : Int), (0 : Int)) == (0, 0) ↔ False by decide, ite_false, ite_true]
    have hcongr : ((List.range L).map fun _ => if k ≤ 0 then 1 else 0).sum =
        ((List.range L).map fun _ => 0).sum := by
      apply sum_map_congr; intro _ _; simp [show ¬(k ≤ 0) by omega]
    rw [hcongr, sum_map_const]; simp
  · simp only [show ((1 : Int), (1 : Int)) == (0, 0) ↔ False by decide, ite_false, ite_true]
    have hcongr : ((List.range L).map fun _ => if k ≤ 0 then 1 else 0).sum =
        ((List.range L).map fun _ => 0).sum := by
      apply sum_map_congr; intro _ _; simp [show ¬(k ≤ 0) by omega]
    rw [hcongr, sum_map_const]; simp

/-- Exact `jumpHits(dt, dl)` on the hyperbox for any offset `(dt, dl)`. -/
theorem hyperbox_jumpHits (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) (dt dl : Int) :
    (hyperbox T L n hT hL hn).jumpHits (dt, dl) =
    if dt ≤ 0 ∧ (1 : Int) ≤ (T : Int) + dt then L - dl.natAbs else 0 := by
  unfold Polycube.jumpHits
  change ((hyperboxFrontier T L).map fun b =>
      if (hyperbox T L n hT hL hn).hasBoard (b.1 + dt, b.2 + dl) then 1 else 0).sum = _
  unfold hyperboxFrontier
  rw [List.map_map]
  by_cases hdt : dt ≤ 0 ∧ (1 : Int) ≤ (T : Int) + dt
  · simp only [hdt, true_and, ite_true]
    have hcongr :
        ((List.range L).map ((fun b => if (hyperbox T L n hT hL hn).hasBoard (b.1 + dt, b.2 + dl) then 1 else 0) ∘
          fun (l : Nat) => ((T : Int), (l : Int)))).sum =
        ((List.range L).map fun (l : Nat) => if Polycube.inRange L ((l : Int) + dl) then 1 else 0).sum := by
      apply sum_map_congr; intro l _
      simp only [Function.comp]
      have hiff : (hyperbox T L n hT hL hn).hasBoard ((T : Int) + dt, (l : Int) + dl) = true ↔
          Polycube.inRange L ((l : Int) + dl) = true := by
        rw [hyperbox_hasBoard]; unfold Polycube.inRange; simp; omega
      cases hb : (hyperbox T L n hT hL hn).hasBoard ((T : Int) + dt, (l : Int) + dl) <;>
      cases hr : Polycube.inRange L ((l : Int) + dl) <;> simp_all
    rw [hcongr, Polycube.sum_inRange_shift]
  · simp only [hdt, ite_false]
    have hcongr :
        ((List.range L).map ((fun b => if (hyperbox T L n hT hL hn).hasBoard (b.1 + dt, b.2 + dl) then 1 else 0) ∘
          fun (l : Nat) => ((T : Int), (l : Int)))).sum =
        ((List.range L).map fun _ => 0).sum := by
      apply sum_map_congr; intro l _
      simp only [Function.comp]
      have hf : (hyperbox T L n hT hL hn).hasBoard ((T : Int) + dt, (l : Int) + dl) = false := by
        cases hb : (hyperbox T L n hT hL hn).hasBoard ((T : Int) + dt, (l : Int) + dl)
        · rfl
        · rw [hyperbox_hasBoard] at hb; simp at hb; omega
      simp [hf]
    rw [hcongr, sum_map_const]; simp

/-! ### Helper Lemma: Truncating Sums & Modular Box Direction Sums -/

theorem sum_range_truncate (M m : Nat) (hm : m ≤ M) (f : Nat → Nat)
    (hzero : ∀ j, m ≤ j → j < M → f j = 0) :
    ((List.range M).map f).sum = ((List.range m).map f).sum := by
  induction M with
  | zero =>
    have : m = 0 := by omega
    subst this; rfl
  | succ M' ih =>
    by_cases hEq : m = M' + 1
    · subst hEq; rfl
    · have hle : m ≤ M' := by omega
      rw [range_succ_sum, hzero M' hle (by omega), Nat.add_zero]
      exact ih hle (fun j hj1 hj2 => hzero j hj1 (by omega))

theorem box_sum_a_constL (M L n a : Nat) (hM : n ≤ M) (ha : a = 1 ∨ a = 2) :
    ((List.range M).map fun j => Polycube.spatialFactor a (j + 1) n * L).sum =
    if a = 1 then n * L * sLinear (n - 1) n else L * sBilinear (n - 1) n n := by
  rcases ha with rfl | rfl
  · simp only [ite_true]
    rw [sum_range_truncate M (n - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      have h0 : n - (j + 1) = 0 := by omega
      rw [h0]; simp)]
    unfold Polycube.spatialFactor sLinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j _; grind
  · simp only [show (2 : Nat) = 1 ↔ False by decide, ite_false]
    rw [sum_range_truncate M (n - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      have h0 : n - (j + 1) = 0 := by omega
      rw [h0]; simp)]
    unfold Polycube.spatialFactor sBilinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j _; grind

theorem box_sum_a_backL (M T L n a : Nat) (hMT : T - 1 ≤ M) (hMn : n ≤ M) (ha : a ≤ 2) :
    ((List.range M).map fun j =>
      Polycube.spatialFactor a (j + 1) n * (if j + 1 ≤ T - 1 then L else 0)).sum =
    match a with
    | 0 => n * n * L * (T - 1)
    | 1 => n * L * sLinear (min T n - 1) n
    | _ => L * sBilinear (min T n - 1) n n := by
  have ha_cases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
  rcases ha_cases with rfl | rfl | rfl
  · rw [sum_range_truncate M (T - 1) hMT _ (fun j hj _ => by
      simp [show ¬(j + 1 ≤ T - 1) by omega])]
    have hcongr :
        ((List.range (T - 1)).map fun j =>
          Polycube.spatialFactor 0 (j + 1) n * (if j + 1 ≤ T - 1 then L else 0)).sum =
        ((List.range (T - 1)).map fun _ => n * n * L).sum := by
      apply sum_map_congr; intro j hj
      have hj' : j < T - 1 := List.mem_range.mp hj
      simp [Polycube.spatialFactor, show j + 1 ≤ T - 1 by omega]
    rw [hcongr, sum_map_const, List.length_range, Nat.mul_comm]
    rfl
  · rw [sum_range_truncate M (min T n - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 ≤ T - 1
      · have h0 : n - (j + 1) = 0 := by omega
        rw [h0]; simp
      · simp [h1])]
    unfold Polycube.spatialFactor sLinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j hj
    have hj' : j < min T n - 1 := List.mem_range.mp hj
    simp [show j + 1 ≤ T - 1 by omega]; grind
  · rw [sum_range_truncate M (min T n - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 ≤ T - 1
      · have h0 : n - (j + 1) = 0 := by omega
        rw [h0]; simp
      · simp [h1])]
    unfold Polycube.spatialFactor sBilinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j hj
    have hj' : j < min T n - 1 := List.mem_range.mp hj
    simp [show j + 1 ≤ T - 1 by omega]; grind

theorem box_sum_a_linL (M L n a : Nat) (hML : L - 1 ≤ M) (hMn : n ≤ M) (ha : a ≤ 2) :
    ((List.range M).map fun j =>
      Polycube.spatialFactor a (j + 1) n * (L - (j + 1))).sum =
    match a with
    | 0 => n * n * sLinear (L - 1) L
    | 1 => n * sBilinear (min n L - 1) n L
    | _ => sCubic (min n L - 1) n L := by
  have ha_cases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
  rcases ha_cases with rfl | rfl | rfl
  · rw [sum_range_truncate M (L - 1) hML _ (fun j hj _ => by
      have h0 : L - (j + 1) = 0 := by omega
      rw [h0]; simp)]
    unfold Polycube.spatialFactor sLinear
    rw [← sum_map_mul_left]
    rfl
  · rw [sum_range_truncate M (min n L - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 < n
      · have h0 : L - (j + 1) = 0 := by omega
        rw [h0]; simp
      · have h0 : n - (j + 1) = 0 := by omega
        rw [h0]; simp)]
    unfold Polycube.spatialFactor sBilinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j _; simp [Nat.mul_assoc]
  · rw [sum_range_truncate M (min n L - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 < n
      · have h0 : L - (j + 1) = 0 := by omega
        rw [h0]; simp
      · have h0 : n - (j + 1) = 0 := by omega
        rw [h0]; simp)]
    rfl

theorem box_sum_a_backLinL (M T L n a : Nat) (hMT : T - 1 ≤ M) (hML : L - 1 ≤ M) (hMn : n ≤ M)
    (ha : a ≤ 2) :
    ((List.range M).map fun j =>
      Polycube.spatialFactor a (j + 1) n * (if j + 1 ≤ T - 1 then L - (j + 1) else 0)).sum =
    match a with
    | 0 => n * n * sLinear (min T L - 1) L
    | 1 => n * sBilinear (min (min T n) L - 1) n L
    | _ => sCubic (min (min T n) L - 1) n L := by
  have ha_cases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
  rcases ha_cases with rfl | rfl | rfl
  · rw [sum_range_truncate M (min T L - 1) (by omega) _ (fun j hj _ => by
      by_cases h1 : j + 1 ≤ T - 1
      · have h0 : L - (j + 1) = 0 := by omega
        rw [h0]; simp
      · simp [h1])]
    unfold Polycube.spatialFactor sLinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j hj
    have hj' : j < min T L - 1 := List.mem_range.mp hj
    simp [show j + 1 ≤ T - 1 by omega]
  · rw [sum_range_truncate M (min (min T n) L - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 ≤ T - 1
      · by_cases h2 : j + 1 < n
        · have h0 : L - (j + 1) = 0 := by omega
          rw [h0]; simp
        · have h0 : n - (j + 1) = 0 := by omega
          rw [h0]; simp
      · simp [h1])]
    unfold Polycube.spatialFactor sBilinear
    rw [← sum_map_mul_left]
    apply sum_map_congr; intro j hj
    have hj' : j < min (min T n) L - 1 := List.mem_range.mp hj
    simp [show j + 1 ≤ T - 1 by omega, Nat.mul_assoc]
  · rw [sum_range_truncate M (min (min T n) L - 1) (by omega) _ (fun j hj _ => by
      unfold Polycube.spatialFactor
      by_cases h1 : j + 1 ≤ T - 1
      · by_cases h2 : j + 1 < n
        · have h0 : L - (j + 1) = 0 := by omega
          rw [h0]; simp
        · have h0 : n - (j + 1) = 0 := by omega
          rw [h0]; simp
      · simp [h1])]
    unfold Polycube.spatialFactor sCubic
    apply sum_map_congr; intro j hj
    have hj' : j < min (min T n) L - 1 := List.mem_range.mp hj
    simp [show j + 1 ≤ T - 1 by omega]

/-- Closed-form contribution of a single 4D unit direction `d` on `hyperbox T L n`. -/
def boxDirContrib (T L n : Nat) (d : Dir4D) : Nat :=
  if d.2.2.1 = 1 then 0
  else match spatialDegree d, d.2.2.1, d.2.2.2 with
  | 0, -1, 0 => n * n * L * (T - 1)
  | 0, 0, 1 => n * n * sLinear (L - 1) L
  | 0, 0, -1 => n * n * sLinear (L - 1) L
  | 0, -1, 1 => n * n * sLinear (min T L - 1) L
  | 0, -1, -1 => n * n * sLinear (min T L - 1) L
  | 1, 0, 0 => n * L * sLinear (n - 1) n
  | 1, -1, 0 => n * L * sLinear (min T n - 1) n
  | 1, 0, 1 => n * sBilinear (min n L - 1) n L
  | 1, 0, -1 => n * sBilinear (min n L - 1) n L
  | 1, -1, 1 => n * sBilinear (min (min T n) L - 1) n L
  | 1, -1, -1 => n * sBilinear (min (min T n) L - 1) n L
  | 2, 0, 0 => L * sBilinear (n - 1) n n
  | 2, -1, 0 => L * sBilinear (min T n - 1) n n
  | 2, 0, 1 => sCubic (min n L - 1) n L
  | 2, 0, -1 => sCubic (min n L - 1) n L
  | 2, -1, 1 => sCubic (min (min T n) L - 1) n L
  | 2, -1, -1 => sCubic (min (min T n) L - 1) n L
  | _, _, _ => 0

/-- Single direction contribution on `hyperbox T L n`. -/
theorem hyperbox_dir_sum (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n)
    (d : Dir4D) (hd : d ∈ allDirs4D) :
    let P := hyperbox T L n hT hL hn
    ((List.range P.maxRayBound).map fun j =>
      Polycube.spatialFactor (spatialDegree d) (j + 1) n * P.rayCount (mvProj d) (j + 1)).sum =
    boxDirContrib T L n d := by
  intro P
  have hc := Polycube.allDirs4D_coords d hd
  have hbd := hyperbox_bound_ge T L n hT hL hn
  have hsp_le : spatialDegree d ≤ 2 := by
    unfold spatialDegree
    rcases hc.1 with h | h | h <;> rcases hc.2.1 with h' | h' | h' <;> simp [h, h']
  have hnot0 : ¬(spatialDegree d = 0 ∧ d.2.2.1 = 0 ∧ d.2.2.2 = 0) := by
    intro ⟨h0, h1, h2⟩
    have hne : d ≠ (0, 0, 0, 0) := (show ∀ x ∈ allDirs4D, x ≠ (0, 0, 0, 0) by decide) d hd
    apply hne
    unfold spatialDegree at h0
    rcases d with ⟨x, y, t, l⟩
    simp at h0 h1 h2
    have h : x = 0 := by omega
    have h' : y = 0 := by omega
    subst h; subst h'; subst h1; subst h2; rfl
  have hdt := hc.2.2.1
  have hdl := hc.2.2.2
  have hrew :
      ((List.range P.maxRayBound).map fun j =>
        Polycube.spatialFactor (spatialDegree d) (j + 1) n * P.rayCount (mvProj d) (j + 1)).sum =
      ((List.range P.maxRayBound).map fun j =>
        Polycube.spatialFactor (spatialDegree d) (j + 1) n *
        (if (d.2.2.1, d.2.2.2) == (0, 0) then L
         else if d.2.2.1 = 1 then 0
         else if d.2.2.1 = 0 then L - (j + 1)
         else if d.2.2.2 = 0 then (if j + 1 ≤ T - 1 then L else 0)
         else (if j + 1 ≤ T - 1 then L - (j + 1) else 0))).sum := by
    apply sum_map_congr; intro j hj
    have hj' : j < (hyperbox T L n hT hL hn).maxRayBound := List.mem_range.mp hj
    rw [hyperbox_rayCount T L n hT hL hn (mvProj d) hdt hdl (j + 1) (by omega) (by omega)]
    rfl
  rw [hrew]
  rcases d with ⟨dx, dy, dt, dl⟩
  simp only [] at hdt hdl hsp_le hnot0 ⊢
  generalize ha_eq : spatialDegree (dx, dy, dt, dl) = a at hsp_le hnot0 ⊢
  unfold boxDirContrib
  rw [ha_eq]
  rcases hdt with rfl | rfl | rfl
  · -- dt = -1
    rcases hdl with rfl | rfl | rfl
    · have h := box_sum_a_backLinL P.maxRayBound T L n a hbd.1 hbd.2.1 hbd.2.2 hsp_le
      have hcases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
      rcases hcases with rfl | rfl | rfl <;> simpa using h
    · have h := box_sum_a_backL P.maxRayBound T L n a hbd.1 hbd.2.2 hsp_le
      have hcases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
      rcases hcases with rfl | rfl | rfl <;> simpa using h
    · have h := box_sum_a_backLinL P.maxRayBound T L n a hbd.1 hbd.2.1 hbd.2.2 hsp_le
      have hcases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
      rcases hcases with rfl | rfl | rfl <;> simpa using h
  · -- dt = 0
    rcases hdl with rfl | rfl | rfl
    · have h := box_sum_a_linL P.maxRayBound L n a hbd.2.1 hbd.2.2 hsp_le
      have hcases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
      rcases hcases with rfl | rfl | rfl <;> simpa using h
    · have ha12 : a = 1 ∨ a = 2 := by omega
      have h := box_sum_a_constL P.maxRayBound L n a hbd.2.2 ha12
      rcases ha12 with rfl | rfl <;> simpa using h
    · have h := box_sum_a_linL P.maxRayBound L n a hbd.2.1 hbd.2.2 hsp_le
      have hcases : a = 0 ∨ a = 1 ∨ a = 2 := by omega
      rcases hcases with rfl | rfl | rfl <;> simpa using h
  · -- dt = 1
    rcases hdl with rfl | rfl | rfl <;> simp [sum_map_const]

theorem hyperbox_slider_total_eq_contrib (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n)
    (p : SliderPiece) :
    (hyperbox T L n hT hL hn).totalSliderMoves p =
    ((sliderDirs p).map (boxDirContrib T L n)).sum := by
  rw [(hyperbox T L n hT hL hn).slider_factorization_total p]
  unfold Polycube.factorizedSliderTotal
  apply sum_map_congr; intro d hd
  exact hyperbox_dir_sum T L n hT hL hn d (Polycube.sliderDirs_mem_allDirs4D p d hd)

/-! ### Paper Section 5 — Exact Box Closed-Form Theorems for ALL Pieces -/

/-- **Paper Section 5.3 — Exact Rook Total & Mobility on any 4D Hyperbox**:
    `M̄(R) = 2(n - 1) + (T - 1) + (L - 1)` for all `T ≥ 1, L ≥ 1, n ≥ 2`. -/
theorem hyperbox_rook_total (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).totalSliderMoves .rook =
    n * n * L * (2 * (n - 1) + (T - 1) + (L - 1)) := by
  rw [hyperbox_slider_total_eq_contrib]
  have hdirs : sliderDirs .rook =
      [(-1, 0, 0, 0), (0, -1, 0, 0), (0, 0, -1, 0), (0, 0, 0, -1),
       (0, 0, 0, 1), (0, 0, 1, 0), (0, 1, 0, 0), (1, 0, 0, 0)] := by decide
  rw [hdirs]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    boxDirContrib, spatialDegree, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg,
    show (-1 : Int) = 1 ↔ False by decide, show (0 : Int) = 1 ↔ False by decide,
    ite_true, ite_false]
  have hsn : 2 * sLinear (n - 1) n = (n - 1) * n := by
    have h := two_mul_sLinear (n - 1) n (by omega)
    have h1 : (n - 1) + 1 = n := by omega
    rw [h1] at h; grind
  have hsL : 2 * sLinear (L - 1) L = (L - 1) * L := by
    have h := two_mul_sLinear (L - 1) L (by omega)
    have h1 : (L - 1) + 1 = L := by omega
    rw [h1] at h; grind
  grind

theorem hyperbox_rook_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).sliderMobility .rook =
    ((2 * (n - 1) + (T - 1) + (L - 1) : Nat) : Rat) := by
  unfold Polycube.sliderMobility
  rw [hyperbox_rook_total, hyperbox_numFrontier]
  have hd : ((n * n * L : Nat) : Rat) ≠ 0 :=
    rat_natCast_ne_zero (Nat.ne_of_gt (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) hL))
  change ((n * n * L * (2 * (n - 1) + (T - 1) + (L - 1)) : Nat) : Rat) / ((n * n * L : Nat) : Rat) = _
  rw [Rat.natCast_mul]
  grind

theorem hyperbox_bishop_total (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).totalSliderMoves .bishop =
    4 * L * sBilinear (n - 1) n n +
    8 * n * sBilinear (min n L - 1) n L +
    4 * n * L * sLinear (min T n - 1) n +
    2 * n * n * sLinear (min T L - 1) L := by
  rw [hyperbox_slider_total_eq_contrib]
  have hdirs : sliderDirs .bishop =
      [(-1, -1, 0, 0), (-1, 0, -1, 0), (-1, 0, 0, -1), (-1, 0, 0, 1),
       (-1, 0, 1, 0), (-1, 1, 0, 0), (0, -1, -1, 0), (0, -1, 0, -1),
       (0, -1, 0, 1), (0, -1, 1, 0), (0, 0, -1, -1), (0, 0, -1, 1),
       (0, 0, 1, -1), (0, 0, 1, 1), (0, 1, -1, 0), (0, 1, 0, -1),
       (0, 1, 0, 1), (0, 1, 1, 0), (1, -1, 0, 0), (1, 0, -1, 0),
       (1, 0, 0, -1), (1, 0, 0, 1), (1, 0, 1, 0), (1, 1, 0, 0)] := by decide
  rw [hdirs]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    boxDirContrib, spatialDegree, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg,
    show (-1 : Int) = 1 ↔ False by decide, show (0 : Int) = 1 ↔ False by decide,
    ite_true, ite_false]
  grind

/-- **Paper Section 5.3 — Exact Bishop Mobility on any 4D Hyperbox**. -/
theorem hyperbox_bishop_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).sliderMobility .bishop =
    M_bidir2 n n + 2 * M_bidir2 n L + 2 * M_back1 T n + M_back1 T L := by
  unfold Polycube.sliderMobility M_bidir2 M_back1
  rw [hyperbox_bishop_total, hyperbox_numFrontier]
  change ((4 * L * sBilinear (n - 1) n n +
           8 * n * sBilinear (min n L - 1) n L +
           4 * n * L * sLinear (min T n - 1) n +
           2 * n * n * sLinear (min T L - 1) L : Nat) : Rat) / ((n * n * L : Nat) : Rat) = _
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hmin_nn : min n n = n := Nat.min_self n
  rw [hmin_nn]
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

theorem hyperbox_unicorn_total (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).totalSliderMoves .unicorn =
    8 * sCubic (min n L - 1) n L +
    4 * L * sBilinear (min T n - 1) n n +
    8 * n * sBilinear (min (min T n) L - 1) n L := by
  rw [hyperbox_slider_total_eq_contrib]
  have hdirs : sliderDirs .unicorn =
      [(-1, -1, -1, 0), (-1, -1, 0, -1), (-1, -1, 0, 1), (-1, -1, 1, 0),
       (-1, 0, -1, -1), (-1, 0, -1, 1), (-1, 0, 1, -1), (-1, 0, 1, 1),
       (-1, 1, -1, 0), (-1, 1, 0, -1), (-1, 1, 0, 1), (-1, 1, 1, 0),
       (0, -1, -1, -1), (0, -1, -1, 1), (0, -1, 1, -1), (0, -1, 1, 1),
       (0, 1, -1, -1), (0, 1, -1, 1), (0, 1, 1, -1), (0, 1, 1, 1),
       (1, -1, -1, 0), (1, -1, 0, -1), (1, -1, 0, 1), (1, -1, 1, 0),
       (1, 0, -1, -1), (1, 0, -1, 1), (1, 0, 1, -1), (1, 0, 1, 1),
       (1, 1, -1, 0), (1, 1, 0, -1), (1, 1, 0, 1), (1, 1, 1, 0)] := by decide
  rw [hdirs]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    boxDirContrib, spatialDegree, Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg,
    show (-1 : Int) = 1 ↔ False by decide, show (0 : Int) = 1 ↔ False by decide,
    ite_true, ite_false]
  grind

/-- **Paper Section 5.3 — Exact Unicorn Mobility on any 4D Hyperbox**. -/
theorem hyperbox_unicorn_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).sliderMobility .unicorn =
    M_bidir3 n L + M_back2 T n n + 2 * M_back2 T n L := by
  unfold Polycube.sliderMobility M_bidir3 M_back2
  rw [hyperbox_unicorn_total, hyperbox_numFrontier]
  change ((8 * sCubic (min n L - 1) n L +
           4 * L * sBilinear (min T n - 1) n n +
           8 * n * sBilinear (min (min T n) L - 1) n L : Nat) : Rat) / ((n * n * L : Nat) : Rat) = _
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hmin : min (min T n) n = min T n := by omega
  rw [hmin]
  simp only [Rat.natCast_add, Rat.natCast_mul]
  grind

theorem hyperbox_dragon_total (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).totalSliderMoves .dragon =
    8 * sCubic (min (min T n) L - 1) n L := by
  rw [hyperbox_slider_total_eq_contrib]
  have hdirs : sliderDirs .dragon =
      [(-1, -1, -1, -1), (-1, -1, -1, 1), (-1, -1, 1, -1), (-1, -1, 1, 1),
       (-1, 1, -1, -1), (-1, 1, -1, 1), (-1, 1, 1, -1), (-1, 1, 1, 1),
       (1, -1, -1, -1), (1, -1, -1, 1), (1, -1, 1, -1), (1, -1, 1, 1),
       (1, 1, -1, -1), (1, 1, -1, 1), (1, 1, 1, -1), (1, 1, 1, 1)] := by decide
  rw [hdirs]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    boxDirContrib, spatialDegree, Int.natAbs_one, Int.natAbs_neg,
    show (-1 : Int) = 1 ↔ False by decide, ite_true, ite_false]
  grind

/-- **Paper Section 5.3 — Exact Dragon Mobility on any 4D Hyperbox**. -/
theorem hyperbox_dragon_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).sliderMobility .dragon = M_back3 T n L := by
  unfold Polycube.sliderMobility M_back3
  rw [hyperbox_dragon_total, hyperbox_numFrontier]
  rfl

/-- **Paper Section 5.4 — Exact King Mobility on any 4D Hyperbox**. -/
theorem hyperbox_king_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).kingMobility =
    (((3 * n - 2) * (3 * n - 2) * (if 2 ≤ T then 2 else 1) * (3 * L - 2) : Nat) : Rat) /
      ((n * n * L : Nat) : Rat) - 1 := by
  rw [(hyperbox T L n hT hL hn).king_factorization]
  unfold Polycube.jumpFraction
  have hmv : mvUnitDirs = [(-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1)] := by decide
  rw [hmv]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    hyperbox_jumpHits, hyperbox_numFrontier]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h3L : (3 * L - 2 : Nat) = L + (L - 1) + (L - 1) := by omega
  by_cases hT2 : 2 ≤ T
  · have hcond1 : (-1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-1) := by omega
    have hcond0 : (0 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 0 := by omega
    have hcondp : ¬((1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 1) := by omega
    simp only [hT2, hcond1, hcond0, hcondp, ite_false,
      Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg, Nat.sub_zero]
    rw [h3L]
    change (((3 * n - 2) * (3 * n - 2) : Nat) : Rat) / ((n * n : Nat) : Rat) * _ - 1 = _
    simp only [Rat.natCast_add, Rat.natCast_mul]
    grind
  · have hcond1 : ¬((-1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-1)) := by omega
    have hcond0 : (0 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 0 := by omega
    have hcondp : ¬((1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 1) := by omega
    simp only [hT2, hcond1, hcond0, hcondp, ite_false,
      Int.natAbs_zero, Int.natAbs_one, Int.natAbs_neg, Nat.sub_zero]
    rw [h3L]
    change (((3 * n - 2) * (3 * n - 2) : Nat) : Rat) / ((n * n : Nat) : Rat) * _ - 1 = _
    simp only [Rat.natCast_add, Rat.natCast_mul]
    grind

/-- **Paper Section 5.4 — Exact 4D Knight Mobility on any 4D Hyperbox**. -/
theorem hyperbox_knight_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 2 ≤ n) :
    (hyperbox T L n hT hL hn).knightMobility =
    N_bidir n n + 2 * N_bidir n L + 2 * N_back T n + N_back T L := by
  rw [(hyperbox T L n hT hL hn).knight_factorization]
  unfold Polycube.jumpFraction N_bidir N_back
  have ho1 : mvOrtho1 = [(-1, 0), (1, 0), (0, -1), (0, 1)] := rfl
  have ho2 : mvOrtho2 = [(-2, 0), (2, 0), (0, -2), (0, 2)] := rfl
  have hp : mvKnightPure =
      [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)] := by decide
  rw [ho1, ho2, hp]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    hyperbox_jumpHits, hyperbox_numFrontier]
  have hn_ne : (n : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have ha0 : (0 : Int).natAbs = 0 := rfl
  have ha1 : (1 : Int).natAbs = 1 := rfl
  have ha1n : (-1 : Int).natAbs = 1 := rfl
  have ha2 : (2 : Int).natAbs = 2 := rfl
  have ha2n : (-2 : Int).natAbs = 2 := rfl
  have h0 : (0 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 0 := by omega
  have hp1 : ¬((1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 1) := by omega
  have hp2 : ¬((2 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 2) := by omega
  have hm1_iff : ((-1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-1)) ↔ 2 ≤ T := by omega
  have hm2_iff : ((-2 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-2)) ↔ 3 ≤ T := by omega
  simp only [h0, hp1, hp2, hm1_iff, hm2_iff, ite_false,
    ha0, ha1, ha1n, ha2, ha2n, Nat.sub_zero]
  change ((8 * (n - 1) * (n - 2) : Nat) : Rat) / ((n * n : Nat) : Rat) +
         ((4 * (n - 2) : Nat) : Rat) / (n : Rat) * _ +
         ((4 * (n - 1) : Nat) : Rat) / (n : Rat) * _ + _ = _
  by_cases hT2 : 2 ≤ T <;> by_cases hT3 : 3 ≤ T
  · simp only [hT2, hT3, ite_true, Rat.natCast_add, Rat.natCast_mul]
    grind
  · simp only [hT2, hT3, ite_true, ite_false, Rat.natCast_add, Rat.natCast_mul]
    grind
  · omega
  · simp only [hT2, hT3, ite_false, Rat.natCast_add, Rat.natCast_mul]
    grind

/-- **Paper Section 9.1 — Exact Pawn Capture Mobility on the Hyperbox** (White = Black). -/
theorem hyperbox_pawnCap_mobility (T L n : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) (hn : 3 ≤ n) (c : Color) :
    (hyperbox T L n hT hL (by omega)).pawnCapMobility c =
    ((2 * (n - 1) : Nat) : Rat) / (n : Rat) +
    (if 2 ≤ T then ((L - 1 : Nat) : Rat) / (L : Rat) else 0) := by
  rw [(hyperbox T L n hT hL (by omega)).pawnCap_factorization hn c]
  unfold Polycube.jumpFraction
  rw [hyperbox_jumpHits, hyperbox_jumpHits, hyperbox_numFrontier]
  have hfl : c.fl.natAbs = 1 := by cases c <;> rfl
  have hp1 : ¬((1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 1) := by omega
  have hm1_iff : ((-1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-1)) ↔ 2 ≤ T := by omega
  simp only [hp1, hm1_iff, hfl, ite_false]
  change ((2 * (n - 1) : Nat) : Rat) / (n : Rat) + _ + ((0 : Nat) : Rat) / (L : Rat) = _
  have h0 : ((0 : Nat) : Rat) / (L : Rat) = 0 := by grind
  rw [h0, Rat.add_zero]
  by_cases hT2 : 2 ≤ T <;> simp [hT2]
  grind

/-! ### Paper Section 4.2 (Table 3) — Exact 2D Baseline Verification (`T = 1, L = 1, n = 8`) -/

def box2D : Polycube := hyperbox 1 1 8 (by omega) (by omega) (by omega)

theorem baseline_2D_rook : box2D.sliderMobility .rook = 14 := by
  unfold box2D; rw [hyperbox_rook_mobility]; grind

theorem baseline_2D_bishop : box2D.sliderMobility .bishop = 35 / 4 := by
  unfold box2D; rw [hyperbox_bishop_mobility]; unfold M_bidir2 M_back1
  have h1 : sBilinear (min 8 8 - 1) 8 8 = 140 := by decide
  have h2 : sBilinear (min 8 1 - 1) 8 1 = 0 := by decide
  have h3 : sLinear (min 1 8 - 1) 8 = 0 := by decide
  have h4 : sLinear (min 1 1 - 1) 1 = 0 := by decide
  rw [h1, h2, h3, h4]; grind

theorem baseline_2D_unicorn : box2D.sliderMobility .unicorn = 0 := by
  unfold box2D; rw [hyperbox_unicorn_mobility]; unfold M_bidir3 M_back2
  have h1 : sCubic (min 8 1 - 1) 8 1 = 0 := by decide
  have h2 : sBilinear (min (min 1 8) 8 - 1) 8 8 = 0 := by decide
  have h3 : sBilinear (min (min 1 8) 1 - 1) 8 1 = 0 := by decide
  rw [h1, h2, h3]; grind

theorem baseline_2D_dragon : box2D.sliderMobility .dragon = 0 := by
  unfold box2D; rw [hyperbox_dragon_mobility]; unfold M_back3
  have h1 : sCubic (min (min 1 8) 1 - 1) 8 1 = 0 := by decide
  rw [h1]; grind

theorem baseline_2D_queen : box2D.sliderMobility .queen = 91 / 4 := by
  rw [box2D.queen_mobility_additivity, baseline_2D_rook, baseline_2D_bishop,
      baseline_2D_unicorn, baseline_2D_dragon]
  grind

theorem baseline_2D_king : box2D.kingMobility = 105 / 16 := by
  unfold box2D; rw [hyperbox_king_mobility]; grind

theorem baseline_2D_knight : box2D.knightMobility = 21 / 4 := by
  unfold box2D; rw [hyperbox_knight_mobility]; unfold N_bidir N_back; grind

theorem baseline_2D_pawnCap (c : Color) : box2D.pawnCapMobility c = 7 / 4 := by
  unfold box2D; rw [hyperbox_pawnCap_mobility 1 1 8 _ _ (by omega) c]; grind

/-! ### Paper Section 5.5 (Table 4) — Worked Box Example (`T = 5, L = 3, n = 8`) -/

def box5x3 : Polycube := hyperbox 5 3 8 (by omega) (by omega) (by omega)

theorem table4_box5x3_rook : box5x3.sliderMobility .rook = 20 := by
  unfold box5x3; rw [hyperbox_rook_mobility]; grind

theorem table4_box5x3_knight : box5x3.knightMobility = 241 / 12 := by
  unfold box5x3; rw [hyperbox_knight_mobility]; unfold N_bidir N_back; grind

theorem table4_box5x3_bishop : box5x3.sliderMobility .bishop = 341 / 12 := by
  unfold box5x3; rw [hyperbox_bishop_mobility]; unfold M_bidir2 M_back1
  have h1 : sBilinear (min 8 8 - 1) 8 8 = 140 := by decide
  have h2 : sBilinear (min 8 3 - 1) 8 3 = 20 := by decide
  have h3 : sLinear (min 5 8 - 1) 8 = 22 := by decide
  have h4 : sLinear (min 5 3 - 1) 3 = 3 := by decide
  rw [h1, h2, h3, h4]; grind

theorem table4_box5x3_king : box5x3.kingMobility = 823 / 24 := by
  unfold box5x3; rw [hyperbox_king_mobility]; grind

theorem table4_box5x3_unicorn : box5x3.sliderMobility .unicorn = 161 / 8 := by
  unfold box5x3; rw [hyperbox_unicorn_mobility]; unfold M_bidir3 M_back2
  have h1 : sCubic (min 8 3 - 1) 8 3 = 134 := by decide
  have h2 : sBilinear (min (min 5 8) 8 - 1) 8 8 = 126 := by decide
  have h3 : sBilinear (min (min 5 8) 3 - 1) 8 3 = 20 := by decide
  rw [h1, h2, h3]; grind

theorem table4_box5x3_dragon : box5x3.sliderMobility .dragon = 67 / 12 := by
  unfold box5x3; rw [hyperbox_dragon_mobility]; unfold M_back3
  have h1 : sCubic (min (min 5 8) 3 - 1) 8 3 = 134 := by decide
  rw [h1]; grind

theorem table4_box5x3_queen : box5x3.sliderMobility .queen = 593 / 8 := by
  rw [box5x3.queen_mobility_additivity, table4_box5x3_rook, table4_box5x3_bishop,
      table4_box5x3_unicorn, table4_box5x3_dragon]
  grind

/-! ### Paper Section 8.1 — Exact Large-Multiverse Rational Closed Forms (`n = 8`) -/

theorem sLinear_7_8 : sLinear 7 8 = 28 := by decide
theorem sBilinear_7_8_8 : sBilinear 7 8 8 = 140 := by decide

theorem sBilinear_7_8_L (L : Nat) (hL : 8 ≤ L) :
    sBilinear 7 8 L = 28 * L - 84 := by
  have h := six_mul_sBilinear 7 8 L (by omega) (by omega)
  omega

theorem sCubic_7_8_L (L : Nat) (hL : 8 ≤ L) :
    sCubic 7 8 L = 140 * L - 336 := by
  have h := twelve_mul_sCubic 7 8 L (by omega) (by omega)
  omega

/-- **Section 8.1 — Rook**: `M̄(R) = T + L + 12` for ALL `T ≥ 1, L ≥ 1`. -/
theorem hyperbox8_rook_closed (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).sliderMobility .rook = (T : Rat) + (L : Rat) + 12 := by
  rw [hyperbox_rook_mobility]
  have h : 2 * (8 - 1) + (T - 1) + (L - 1) = T + L + 12 := by omega
  rw [h]; simp only [Rat.natCast_add]; grind

/-- **Section 8.1 & 11.3 — Knight**: `M̄(N) = 115/4 - 26/L` (`28.75 - 26/L`) for ALL `T ≥ 3, L ≥ 2`. -/
theorem hyperbox8_knight_closed (T L : Nat) (hT : 3 ≤ T) (hL : 2 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).knightMobility =
    (115 : Rat) / 4 - (26 : Rat) / (L : Rat) := by
  rw [hyperbox_knight_mobility]
  unfold N_bidir N_back
  have hT2 : 2 ≤ T := by omega
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hL1 : ((L - 1 : Nat) : Rat) = (L : Rat) - 1 := by
    have : (L - 1 : Nat) + 1 = L := by omega
    have h' : ((L - 1 : Nat) : Rat) + 1 = (L : Rat) := by exact_mod_cast this
    grind
  have hL2 : ((L - 2 : Nat) : Rat) = (L : Rat) - 2 := by
    have : (L - 2 : Nat) + 2 = L := by omega
    have h' : ((L - 2 : Nat) : Rat) + 2 = (L : Rat) := by exact_mod_cast this
    grind
  simp only [hT, hT2, ite_true, Rat.natCast_add, Rat.natCast_mul]
  rw [hL1, hL2]
  grind

/-- **Section 8.1 — King**: `M̄(K) = 355/8 - 121/(4*L)` (`44.375 - 30.25/L`) for ALL `T ≥ 2, L ≥ 1`. -/
theorem hyperbox8_king_closed (T L : Nat) (hT : 2 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 (by omega) hL (by omega)).kingMobility =
    (355 : Rat) / 8 - (121 : Rat) / (4 * (L : Rat)) := by
  rw [hyperbox_king_mobility]
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h3L : ((3 * L - 2 : Nat) : Rat) = 3 * (L : Rat) - 2 := by
    have : (3 * L - 2 : Nat) + 2 = 3 * L := by omega
    have h' : ((3 * L - 2 : Nat) : Rat) + 2 = 3 * (L : Rat) := by exact_mod_cast this
    grind
  simp only [hT, ite_true, Rat.natCast_mul]
  rw [h3L]
  grind

/-- **Section 8.1 — Bishop**: `M̄(B) = L + 199/4 - 84/L` (`L + 49.75 - 84/L`) for ALL `T ≥ L ≥ 8`. -/
theorem hyperbox8_bishop_closed (T L : Nat) (hTL : L ≤ T) (hL : 8 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).sliderMobility .bishop =
    (L : Rat) + (199 : Rat) / 4 - (84 : Rat) / (L : Rat) := by
  rw [hyperbox_bishop_mobility]
  unfold M_bidir2 M_back1
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hmin1 : min 8 L - 1 = 7 := by omega
  have hmin2 : min T 8 - 1 = 7 := by omega
  have hmin3 : min T L - 1 = L - 1 := by omega
  have hmin4 : min 8 8 - 1 = 7 := rfl
  rw [hmin1, hmin2, hmin3, hmin4, sBilinear_7_8_8, sBilinear_7_8_L L hL, sLinear_7_8]
  have hsL : 2 * sLinear (L - 1) L = L * (L - 1) := by
    have h := two_mul_sLinear (L - 1) L (by omega)
    have h1 : (L - 1) + 1 = L := by omega
    rw [h1] at h; grind
  rw [hsL]
  have hsub1 : ((28 * L - 84 : Nat) : Rat) = 28 * (L : Rat) - 84 := by
    have : (28 * L - 84 : Nat) + 84 = 28 * L := by omega
    have h' : ((28 * L - 84 : Nat) : Rat) + 84 = 28 * (L : Rat) := by exact_mod_cast this
    grind
  have hsub2 : ((L - 1 : Nat) : Rat) = (L : Rat) - 1 := by
    have : (L - 1 : Nat) + 1 = L := by omega
    have h' : ((L - 1 : Nat) : Rat) + 1 = (L : Rat) := by exact_mod_cast this
    grind
  simp only [Rat.natCast_mul]
  rw [hsub1, hsub2]
  grind

/-- **Section 8.1 — Unicorn**: `M̄(U) = 217/4 - 126/L` (`54.25 - 126/L`) for ALL `T ≥ L ≥ 8`. -/
theorem hyperbox8_unicorn_closed (T L : Nat) (hTL : L ≤ T) (hL : 8 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).sliderMobility .unicorn =
    (217 : Rat) / 4 - (126 : Rat) / (L : Rat) := by
  rw [hyperbox_unicorn_mobility]
  unfold M_bidir3 M_back2
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h1 : min 8 L - 1 = 7 := by omega
  have h2 : min (min T 8) 8 - 1 = 7 := by omega
  have h3 : min (min T 8) L - 1 = 7 := by omega
  rw [h1, h2, h3, sCubic_7_8_L L hL, sBilinear_7_8_8, sBilinear_7_8_L L hL]
  have hsub1 : ((140 * L - 336 : Nat) : Rat) = 140 * (L : Rat) - 336 := by
    have : (140 * L - 336 : Nat) + 336 = 140 * L := by omega
    have h' : ((140 * L - 336 : Nat) : Rat) + 336 = 140 * (L : Rat) := by exact_mod_cast this
    grind
  have hsub2 : ((28 * L - 84 : Nat) : Rat) = 28 * (L : Rat) - 84 := by
    have : (28 * L - 84 : Nat) + 84 = 28 * L := by omega
    have h' : ((28 * L - 84 : Nat) : Rat) + 84 = 28 * (L : Rat) := by exact_mod_cast this
    grind
  simp only [Rat.natCast_mul]
  rw [hsub1, hsub2]
  grind

/-- **Section 8.1 — Dragon**: `M̄(D) = 35/2 - 42/L` (`17.5 - 42/L`) for ALL `T ≥ L ≥ 8`. -/
theorem hyperbox8_dragon_closed (T L : Nat) (hTL : L ≤ T) (hL : 8 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).sliderMobility .dragon =
    (35 : Rat) / 2 - (42 : Rat) / (L : Rat) := by
  rw [hyperbox_dragon_mobility]
  unfold M_back3
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h1 : min (min T 8) L - 1 = 7 := by omega
  rw [h1, sCubic_7_8_L L hL]
  have hsub1 : ((140 * L - 336 : Nat) : Rat) = 140 * (L : Rat) - 336 := by
    have : (140 * L - 336 : Nat) + 336 = 140 * L := by omega
    have h' : ((140 * L - 336 : Nat) : Rat) + 336 = 140 * (L : Rat) := by exact_mod_cast this
    grind
  simp only [Rat.natCast_mul]
  rw [hsub1]
  grind

/-- **Section 8.1 — Queen**: `M̄(Q) = T + 2L + 267/2 - 252/L` (`T + 2L + 133.5 - 252/L`) for ALL `T ≥ L ≥ 8`. -/
theorem hyperbox8_queen_closed (T L : Nat) (hTL : L ≤ T) (hL : 8 ≤ L) :
    (hyperbox T L 8 (by omega) (by omega) (by omega)).sliderMobility .queen =
    (T : Rat) + 2 * (L : Rat) + (267 : Rat) / 2 - (252 : Rat) / (L : Rat) := by
  rw [(hyperbox T L 8 (by omega) (by omega) (by omega)).queen_mobility_additivity,
      hyperbox8_rook_closed T L (by omega) (by omega),
      hyperbox8_bishop_closed T L hTL hL,
      hyperbox8_unicorn_closed T L hTL hL,
      hyperbox8_dragon_closed T L hTL hL]
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  grind

/-! ### Paper Section 8.2 — Bounded vs. Unbounded Piece Classification (for ALL `T, L ≥ 1`) -/

theorem sLinear_mono (a b n : Nat) (hab : a ≤ b) : sLinear a n ≤ sLinear b n := by
  induction b with
  | zero =>
    have ha0 : a = 0 := by omega
    subst ha0; exact Nat.le_refl _
  | succ b' ih =>
    by_cases h : a = b' + 1
    · subst h; exact Nat.le_refl _
    · unfold sLinear
      rw [range_succ_sum]
      have := ih (by omega)
      unfold sLinear at this
      omega

theorem sBilinear_mono (a b n m : Nat) (hab : a ≤ b) : sBilinear a n m ≤ sBilinear b n m := by
  induction b with
  | zero =>
    have ha0 : a = 0 := by omega
    subst ha0; exact Nat.le_refl _
  | succ b' ih =>
    by_cases h : a = b' + 1
    · subst h; exact Nat.le_refl _
    · unfold sBilinear
      rw [range_succ_sum]
      have := ih (by omega)
      unfold sBilinear at this
      omega

theorem sBilinear_le_28L (m L : Nat) (hm : m ≤ 7) : sBilinear m 8 L ≤ 28 * L := by
  have hle : sBilinear m 8 L ≤ sLinear m 8 * L := by
    unfold sBilinear sLinear
    rw [← sum_map_mul_right]
    induction m with
    | zero => simp
    | succ k ih =>
      rw [range_succ_sum, range_succ_sum]
      have h1 : (8 - (k + 1)) * (L - (k + 1)) ≤ (8 - (k + 1)) * L :=
        Nat.mul_le_mul_left _ (Nat.sub_le L _)
      omega
  have hs := sLinear_mono m 7 8 hm
  rw [sLinear_7_8] at hs
  exact Nat.le_trans hle (Nat.mul_le_mul_right L hs)

theorem sCubic_le_140L (m L : Nat) (hm : m ≤ 7) : sCubic m 8 L ≤ 140 * L := by
  have hle : sCubic m 8 L ≤ sBilinear m 8 8 * L := by
    unfold sCubic sBilinear
    rw [← sum_map_mul_right]
    induction m with
    | zero => simp
    | succ k ih =>
      rw [range_succ_sum, range_succ_sum]
      have h1 : (8 - (k + 1)) * (8 - (k + 1)) * (L - (k + 1)) ≤
                (8 - (k + 1)) * (8 - (k + 1)) * L :=
        Nat.mul_le_mul_left _ (Nat.sub_le L _)
      omega
  have hs := sBilinear_mono m 7 8 8 hm
  rw [sBilinear_7_8_8] at hs
  exact Nat.le_trans hle (Nat.mul_le_mul_right L hs)

/-- **Section 8.2 — Dragon is uniformly bounded (`M̄(D) ≤ 17.5`) for ALL `T, L ≥ 1`**. -/
theorem hyperbox8_dragon_bounded (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).sliderMobility .dragon ≤ (35 : Rat) / 2 := by
  unfold Polycube.sliderMobility
  rw [hyperbox_dragon_total, hyperbox_numFrontier]
  change ((8 * sCubic (min (min T 8) L - 1) 8 L : Nat) : Rat) / ((8 * 8 * L : Nat) : Rat) ≤
         ((35 : Nat) : Rat) / ((2 : Nat) : Rat)
  rw [rat_div_le_div_iff_nat (by omega) (by omega)]
  have hsc := sCubic_le_140L (min (min T 8) L - 1) L (by omega)
  omega

/-- **Section 8.2 — Unicorn is uniformly bounded (`M̄(U) ≤ 54.25`) for ALL `T, L ≥ 1`**. -/
theorem hyperbox8_unicorn_bounded (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).sliderMobility .unicorn ≤ (217 : Rat) / 4 := by
  unfold Polycube.sliderMobility
  rw [hyperbox_unicorn_total, hyperbox_numFrontier]
  change ((8 * sCubic (min 8 L - 1) 8 L +
           4 * L * sBilinear (min T 8 - 1) 8 8 +
           8 * 8 * sBilinear (min (min T 8) L - 1) 8 L : Nat) : Rat) / ((8 * 8 * L : Nat) : Rat) ≤
         ((217 : Nat) : Rat) / ((4 : Nat) : Rat)
  rw [rat_div_le_div_iff_nat (by omega) (by omega)]
  have h1 := sCubic_le_140L (min 8 L - 1) L (by omega)
  have h2 : sBilinear (min T 8 - 1) 8 8 ≤ 140 := by
    have hs := sBilinear_mono (min T 8 - 1) 7 8 8 (by omega)
    rwa [sBilinear_7_8_8] at hs
  have h3 := sBilinear_le_28L (min (min T 8) L - 1) L (by omega)
  have h2L : 4 * L * sBilinear (min T 8 - 1) 8 8 ≤ 4 * L * 140 := Nat.mul_le_mul_left _ h2
  omega

/-- **Section 8.2 — Knight is uniformly bounded (`M̄(N) < 28.75`) for ALL `T, L ≥ 1`**. -/
theorem hyperbox8_knight_bounded (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).knightMobility < (115 : Rat) / 4 := by
  unfold Polycube.knightMobility
  rw [(hyperbox T L 8 hT hL (by omega)).knight_factorization_total, hyperbox_numFrontier]
  change ((8 * (8 - 1) * (8 - 2) * L +
           4 * 8 * (8 - 2) * (mvOrtho1.map fun μ => (hyperbox T L 8 hT hL (by omega)).jumpHits μ).sum +
           4 * 8 * (8 - 1) * (mvOrtho2.map fun μ => (hyperbox T L 8 hT hL (by omega)).jumpHits μ).sum +
           8 * 8 * (mvKnightPure.map fun μ => (hyperbox T L 8 hT hL (by omega)).jumpHits μ).sum : Nat) : Rat) /
         ((8 * 8 * L : Nat) : Rat) < ((115 : Nat) : Rat) / ((4 : Nat) : Rat)
  rw [rat_div_lt_div_iff_nat (by omega) (by omega)]
  have ho1 : mvOrtho1 = [(-1, 0), (1, 0), (0, -1), (0, 1)] := rfl
  have ho2 : mvOrtho2 = [(-2, 0), (2, 0), (0, -2), (0, 2)] := rfl
  have hp : mvKnightPure =
      [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)] := by decide
  rw [ho1, ho2, hp]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, hyperbox_jumpHits]
  have h0 : (0 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 0 := by omega
  have hp1 : ¬((1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 1) := by omega
  have hp2 : ¬((2 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + 2) := by omega
  simp only [h0, hp1, hp2, ite_false]
  have ha0 : (0 : Int).natAbs = 0 := rfl
  have ha1 : (1 : Int).natAbs = 1 := rfl
  have ha1n : (-1 : Int).natAbs = 1 := rfl
  have ha2 : (2 : Int).natAbs = 2 := rfl
  have ha2n : (-2 : Int).natAbs = 2 := rfl
  simp only [ha0, ha1, ha1n, ha2, ha2n, Nat.sub_zero]
  by_cases h1 : (-1 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-1) <;>
  by_cases h2 : (-2 : Int) ≤ 0 ∧ (1 : Int) ≤ (T : Int) + (-2) <;>
  simp only [h1, h2, and_true, ite_true, ite_false] <;> omega

/-- **Section 8.2 — King is uniformly bounded (`M̄(K) < 44.375`) for ALL `T, L ≥ 1`**. -/
theorem hyperbox8_king_bounded (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L) :
    (hyperbox T L 8 hT hL (by omega)).kingMobility < (355 : Rat) / 8 := by
  rw [hyperbox_king_mobility]
  have hL_pos : (0 : Rat) < (L : Rat) := rat_natCast_pos hL
  have hL_ne : (L : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have h3L : ((3 * L - 2 : Nat) : Rat) = 3 * (L : Rat) - 2 := by
    have : (3 * L - 2 : Nat) + 2 = 3 * L := by omega
    have h' : ((3 * L - 2 : Nat) : Rat) + 2 = 3 * (L : Rat) := by exact_mod_cast this
    grind
  by_cases hT2 : 2 ≤ T
  · simp only [hT2, ite_true]
    rw [Rat.lt_iff_sub_pos]
    have hrew : (355 : Rat) / 8 -
        ((((3 * 8 - 2) * (3 * 8 - 2) * 2 * (3 * L - 2) : Nat) : Rat) / ((8 * 8 * L : Nat) : Rat) - 1) =
        (121 : Rat) / (4 * (L : Rat)) := by
      simp only [Rat.natCast_mul]; rw [h3L]; grind
    rw [hrew]
    exact rat_div_pos (rat_natCast_pos (n := 121) (by omega))
      (Rat.mul_pos (rat_natCast_pos (n := 4) (by omega)) hL_pos)
  · simp only [hT2, ite_false]
    rw [Rat.lt_iff_sub_pos]
    have hrew : (355 : Rat) / 8 -
        ((((3 * 8 - 2) * (3 * 8 - 2) * 1 * (3 * L - 2) : Nat) : Rat) / ((8 * 8 * L : Nat) : Rat) - 1) =
        ((363 : Rat) * (L : Rat) + 242) / (16 * (L : Rat)) := by
      simp only [Rat.natCast_mul]; rw [h3L]; grind
    rw [hrew]
    have hnum : (0 : Rat) < (363 : Rat) * (L : Rat) + 242 :=
      rat_add_pos (Rat.mul_pos (rat_natCast_pos (n := 363) (by omega)) hL_pos)
        (rat_natCast_pos (n := 242) (by omega))
    exact rat_div_pos hnum (Rat.mul_pos (rat_natCast_pos (n := 16) (by omega)) hL_pos)

/-- **Section 8.2 — Rook and Bishop are unbounded** as `T, L → ∞`. -/
theorem hyperbox8_rook_unbounded (M : Nat) :
    ∃ (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L),
      (M : Rat) < (hyperbox T L 8 hT hL (by omega)).sliderMobility .rook := by
  refine ⟨M + 1, 1, by omega, by omega, ?_⟩
  rw [hyperbox8_rook_closed]
  have h1 : (M : Rat) < ((M + 1 + 1 + 12 : Nat) : Rat) := rat_natCast_lt_natCast.mpr (by omega)
  simp only [Rat.natCast_add] at h1
  simpa using h1

theorem hyperbox8_bishop_unbounded (M : Nat) :
    ∃ (T L : Nat) (hT : 1 ≤ T) (hL : 1 ≤ L),
      (M : Rat) < (hyperbox T L 8 hT hL (by omega)).sliderMobility .bishop := by
  refine ⟨M + 8, M + 8, by omega, by omega, ?_⟩
  rw [hyperbox8_bishop_closed (M + 8) (M + 8) (Nat.le_refl _) (by omega)]
  have h84 : (84 : Rat) / ((M + 8 : Nat) : Rat) ≤ (84 : Rat) / 8 := by
    have h1 : ((84 : Nat) : Rat) / ((M + 8 : Nat) : Rat) ≤ ((84 : Nat) : Rat) / ((8 : Nat) : Rat) :=
      (rat_div_le_div_iff_nat (by omega) (by omega)).mpr (by omega)
    simpa using h1
  have hgt : (M : Rat) < ((M + 8 : Nat) : Rat) + (199 : Rat) / 4 - (84 : Rat) / 8 := by
    have hdiff : (((M + 8 : Nat) : Rat) + (199 : Rat) / 4 - (84 : Rat) / 8) - (M : Rat) =
                 (378 : Rat) / 8 := by
      simp only [Rat.natCast_add]; grind
    rw [Rat.lt_iff_sub_pos, hdiff]
    exact rat_div_pos (rat_natCast_pos (n := 378) (by omega)) (rat_natCast_pos (n := 8) (by omega))
  rw [Rat.lt_iff_sub_pos] at hgt ⊢
  rw [Rat.le_iff_sub_nonneg] at h84
  have hcombine :
      (((M + 8 : Nat) : Rat) + (199 : Rat) / 4 - (84 : Rat) / ((M + 8 : Nat) : Rat) - (M : Rat)) =
      (((M + 8 : Nat) : Rat) + (199 : Rat) / 4 - (84 : Rat) / 8 - (M : Rat)) +
      ((84 : Rat) / 8 - (84 : Rat) / ((M + 8 : Nat) : Rat)) := by grind
  rw [hcombine]
  exact rat_add_pos_of_pos_of_nonneg hgt h84

end FiveDChess
