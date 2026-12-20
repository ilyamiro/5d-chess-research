/-
  FiveDChess.Basic
  Core 4D/5D Chess coordinate definitions, piece direction sets,
  exact direction counts (Paper Section 2.4, Table 1), and algebraic
  list-summation & rational-arithmetic lemmas.
-/

namespace FiveDChess

/-- Multiverse board coordinate `(t, l)` where `t` is the full turn and `l` is the timeline index. -/
abbrev BoardCoord := Int × Int

/-- Full 4D square coordinate `(x, y, t, l)` where `(x, y)` is file/rank and `(t, l)` is turn/timeline. -/
abbrev SquareCoord := Int × Int × Int × Int

/-- 4D direction vector `(dx, dy, dt, dl)`. -/
abbrev Dir4D := Int × Int × Int × Int

/-- 2D multiverse offset `(dt, dl)`. -/
abbrev Dir2D := Int × Int

/-- Player color (`white` advances `+y`, `-l`; `black` advances `-y`, `+l`). -/
inductive Color where
  | white
  | black
  deriving DecidableEq, Repr

/-- Forward rank step for a Pawn/Brawn of color `c`. -/
def Color.fy : Color → Int
  | .white => 1
  | .black => -1

/-- Forward timeline step for a Pawn/Brawn of color `c`. -/
def Color.fl : Color → Int
  | .white => -1
  | .black => 1

/-- Sliding piece classes in 5D Chess and its variants. -/
inductive SliderPiece where
  | rook
  | bishop
  | unicorn
  | dragon
  | princess
  | queen
  deriving DecidableEq, Repr

/-- Degrees `m = |dx| + |dy| + |dt| + |dl|` used by each sliding piece. -/
def SliderPiece.degrees : SliderPiece → List Nat
  | .rook => [1]
  | .bishop => [2]
  | .unicorn => [3]
  | .dragon => [4]
  | .princess => [1, 2]
  | .queen => [1, 2, 3, 4]

/-- The L1 norm (number of active axes) of a unit 4D direction. -/
def dirDegree (d : Dir4D) : Nat :=
  d.1.natAbs + d.2.1.natAbs + d.2.2.1.natAbs + d.2.2.2.natAbs

/-- Spatial axis count `a = |dx| + |dy|` of a unit 4D direction. -/
def spatialDegree (d : Dir4D) : Nat :=
  d.1.natAbs + d.2.1.natAbs

/-- Multiverse projection `μ = (dt, dl)` of a 4D direction. -/
def mvProj (d : Dir4D) : Dir2D :=
  (d.2.2.1, d.2.2.2)

/-- Sign values `{-1, 0, 1}`. -/
def signs3 : List Int := [-1, 0, 1]

/-- Knight coordinate offsets `{-2, -1, 0, 1, 2}`. -/
def signs5 : List Int := [-2, -1, 0, 1, 2]

/-- All 80 unit directions in `{-1, 0, 1}^4 \ {0}`. -/
def allDirs4D : List Dir4D :=
  (signs3.flatMap fun dx =>
    signs3.flatMap fun dy =>
      signs3.flatMap fun dt =>
        signs3.map fun dl => (dx, dy, dt, dl)).filter (fun d => d != (0, 0, 0, 0))

/-- Unit 4D directions of exact degree `m` (`m ∈ {1, 2, 3, 4}`). -/
def dirsByDegree (m : Nat) : List Dir4D :=
  allDirs4D.filter (fun d => dirDegree d == m)

/-- All directions for a sliding piece. -/
def sliderDirs (p : SliderPiece) : List Dir4D :=
  p.degrees.flatMap dirsByDegree

/-- Directions that do not move forward in time (`dt ≤ 0`). -/
def noFuture (ds : List Dir4D) : List Dir4D :=
  ds.filter (fun d => decide (d.2.2.1 ≤ 0))

/-- All 48 4D Knight jumps: `±2` along one axis and `±1` along a distinct axis.
    Characterized cleanly by `dx² + dy² + dt² + dl² = 5` in `{-2, -1, 0, 1, 2}^4`. -/
def knightJumps4D : List Dir4D :=
  (signs5.flatMap fun dx =>
    signs5.flatMap fun dy =>
      signs5.flatMap fun dt =>
        signs5.map fun dl => (dx, dy, dt, dl)).filter
    (fun d => d.1 * d.1 + d.2.1 * d.2.1 + d.2.2.1 * d.2.2.1 + d.2.2.2 * d.2.2.2 == 5)

/-- All 8 nonzero unit multiverse offsets in `{-1, 0, 1}^2 \ {0}`. -/
def mvUnitDirs : List Dir2D :=
  (signs3.flatMap fun dt => signs3.map fun dl => (dt, dl)).filter (fun μ => μ != (0, 0))

/-- Orthogonal 1-step multiverse offsets. -/
def mvOrtho1 : List Dir2D := [(-1, 0), (1, 0), (0, -1), (0, 1)]

/-- Orthogonal 2-step multiverse offsets. -/
def mvOrtho2 : List Dir2D := [(-2, 0), (2, 0), (0, -2), (0, 2)]

/-- Pure multiverse Knight offsets `|dt| + |dl| = 3` (`dt² + dl² = 5`). -/
def mvKnightPure : List Dir2D :=
  (signs5.flatMap fun dt => signs5.map fun dl => (dt, dl)).filter
    (fun μ => μ.1 * μ.1 + μ.2 * μ.2 == 5)

/-- Pawn capture directions for color `c` (4 directions: 2 spatial + 2 multiverse). -/
def pawnCapDirs (c : Color) : List Dir4D :=
  [(-1, c.fy, 0, 0), (1, c.fy, 0, 0), (0, 0, -1, c.fl), (0, 0, 1, c.fl)]

/-- Pawn non-capturing single-step directions for color `c` (2 directions). -/
def pawnStepDirs (c : Color) : List Dir4D :=
  [(0, c.fy, 0, 0), (0, 0, 0, c.fl)]

/-- Brawn capture directions for color `c` (8 directions). -/
def brawnCapDirs (c : Color) : List Dir4D :=
  [ (-1, c.fy, 0, 0), (1, c.fy, 0, 0),
    (0, 0, -1, c.fl), (0, 0, 1, c.fl),
    (0, c.fy, 0, c.fl),
    (-1, 0, 0, c.fl), (1, 0, 0, c.fl),
    (0, c.fy, -1, 0) ]

/-! ### Section 2.4 & Table 1: Exact Direction Counts -/

/-- Binomial coefficient `C(n, k)`. -/
def choose : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => choose n k + choose n (k + 1)

theorem card_allDirs4D : allDirs4D.length = 80 := by decide
theorem card_dirs_rook : (dirsByDegree 1).length = 8 := by decide
theorem card_dirs_bishop : (dirsByDegree 2).length = 24 := by decide
theorem card_dirs_unicorn : (dirsByDegree 3).length = 32 := by decide
theorem card_dirs_dragon : (dirsByDegree 4).length = 16 := by decide
theorem card_dirs_princess : (sliderDirs .princess).length = 32 := by decide
theorem card_dirs_queen : (sliderDirs .queen).length = 80 := by decide
theorem card_knightJumps4D : knightJumps4D.length = 48 := by decide
theorem card_mvUnitDirs : mvUnitDirs.length = 8 := by decide
theorem card_mvKnightPure : mvKnightPure.length = 8 := by decide

theorem card_noFuture_rook : (noFuture (dirsByDegree 1)).length = 7 := by decide
theorem card_noFuture_bishop : (noFuture (dirsByDegree 2)).length = 18 := by decide
theorem card_noFuture_unicorn : (noFuture (dirsByDegree 3)).length = 20 := by decide
theorem card_noFuture_dragon : (noFuture (dirsByDegree 4)).length = 8 := by decide
theorem card_noFuture_princess : (noFuture (sliderDirs .princess)).length = 25 := by decide
theorem card_noFuture_queen : (noFuture (sliderDirs .queen)).length = 53 := by decide
theorem card_noFuture_king : (noFuture allDirs4D).length = 53 := by decide
theorem card_noFuture_knight : (noFuture knightJumps4D).length = 36 := by decide

/-- Paper Section 2.4: both-ways direction formula `C(4, m) * 2^m` matches for all `m ∈ {1,2,3,4}`. -/
theorem bothWays_binomial_formula (m : Nat) (hm : 1 ≤ m ∧ m ≤ 4) :
    (dirsByDegree m).length = choose 4 m * 2 ^ m := by
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> decide

/-- Paper Section 2.4: no-future direction formula `C(3, m) * 2^m + C(3, m-1) * 2^(m-1)`. -/
theorem noFuture_binomial_formula (m : Nat) (hm : 1 ≤ m ∧ m ≤ 4) :
    (noFuture (dirsByDegree m)).length = choose 3 m * 2 ^ m + choose 3 (m - 1) * 2 ^ (m - 1) := by
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> decide

theorem allDirs4D_nodup : allDirs4D.Nodup := by decide
theorem knightJumps4D_nodup : knightJumps4D.Nodup := by decide
theorem sliderDirs_nodup (p : SliderPiece) : (sliderDirs p).Nodup := by
  cases p <;> decide

/-! ### List Summation Utilities (for Double-Counting Proofs) -/

theorem sum_map_add {α : Type} (l : List α) (f g : α → Nat) :
    (l.map fun x => f x + g x).sum = (l.map f).sum + (l.map g).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [ih]; omega

theorem sum_map_const {α : Type} (l : List α) (c : Nat) :
    (l.map fun _ => c).sum = l.length * c := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.succ_mul]; omega

theorem sum_map_mul_left {α : Type} (l : List α) (c : Nat) (f : α → Nat) :
    (l.map fun x => c * f x).sum = c * (l.map f).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.mul_add]

theorem sum_map_mul_right {α : Type} (l : List α) (f : α → Nat) (c : Nat) :
    (l.map fun x => f x * c).sum = (l.map f).sum * c := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.add_mul]

theorem sum_map_append {α : Type} (l₁ l₂ : List α) (f : α → Nat) :
    ((l₁ ++ l₂).map f).sum = (l₁.map f).sum + (l₂.map f).sum := by
  simp [List.map_append, List.sum_append]

theorem sum_map_flatMap {α β : Type} (l : List α) (g : α → List β) (f : β → Nat) :
    ((l.flatMap g).map f).sum = (l.map fun a => ((g a).map f).sum).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [List.flatMap_cons, List.map_append, List.sum_append, ih]

/-- Finite Fubini theorem: swapping nested sums over two lists. -/
theorem sum_swap {α β : Type} (la : List α) (lb : List β) (f : α → β → Nat) :
    (la.map fun a => (lb.map fun b => f a b).sum).sum =
    (lb.map fun b => (la.map fun a => f a b).sum).sum := by
  induction la with
  | nil =>
    simp [sum_map_const]
  | cons a as ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    rw [← sum_map_add]

theorem sum_map_congr {α : Type} {l : List α} {f g : α → Nat}
    (h : ∀ x ∈ l, f x = g x) :
    (l.map f).sum = (l.map g).sum := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [h x (by simp), ih (fun y hy => h y (by simp [hy]))]

/-- Counting elements satisfying a predicate equals summing the `{0, 1}` indicator. -/
theorem sum_indicator {α : Type} (l : List α) (p : α → Bool) :
    (l.map fun x => if p x then 1 else 0).sum = (l.filter p).length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, List.filter_cons]
    cases p x <;> simp [ih] <;> omega

theorem range_succ_sum (m : Nat) (f : Nat → Nat) :
    ((List.range (m + 1)).map f).sum = ((List.range m).map f).sum + f m := by
  rw [List.range_succ, List.map_append, List.sum_append]
  simp

theorem sum_range_zero (f : Nat → Nat) : ((List.range 0).map f).sum = 0 := rfl

/-! ### Exact Rational Arithmetic Helpers -/

theorem rat_natCast_ne_zero {n : Nat} (hn : n ≠ 0) : (n : Rat) ≠ 0 := by
  intro h
  have : (n : Int) = 0 := by
    have h1 : ((n : Int) : Rat) = (0 : Rat) := by simpa using h
    exact Rat.intCast_inj.mp h1
  omega

theorem rat_natCast_lt_natCast {a b : Nat} : (a : Rat) < (b : Rat) ↔ a < b := by
  constructor
  · intro h
    have h1 : ((a : Int) : Rat) < ((b : Int) : Rat) := by
      simpa only [Rat.intCast_natCast] using h
    have h2 : (a : Int) < (b : Int) := Rat.intCast_lt_intCast.mp h1
    omega
  · intro h
    have h2 : (a : Int) < (b : Int) := by omega
    have h1 : ((a : Int) : Rat) < ((b : Int) : Rat) := Rat.intCast_lt_intCast.mpr h2
    simpa only [Rat.intCast_natCast] using h1

theorem rat_natCast_pos {n : Nat} (hn : 0 < n) : (0 : Rat) < (n : Rat) :=
  rat_natCast_lt_natCast.mpr hn

theorem rat_intCast_ne_zero {z : Int} (hz : z ≠ 0) : (z : Rat) ≠ 0 := by
  intro h
  exact hz (Rat.intCast_inj.mp (by simpa using h))

/-- Cross-multiplication equality for non-negative rationals `a / b = c / d`. -/
theorem rat_div_eq_div_of_nat {a b c d : Nat} (hb : b ≠ 0) (hd : d ≠ 0)
    (h : a * d = c * b) :
    (a : Rat) / (b : Rat) = (c : Rat) / (d : Rat) := by
  have hb' : (b : Rat) ≠ 0 := rat_natCast_ne_zero hb
  have hd' : (d : Rat) ≠ 0 := rat_natCast_ne_zero hd
  have h' : (a : Rat) * (d : Rat) = (c : Rat) * (b : Rat) := by exact_mod_cast h
  grind

/-- Cross-multiplication strict inequality for positive denominators. -/
theorem rat_div_lt_div_iff_nat {a b c d : Nat} (hb : 0 < b) (hd : 0 < d) :
    (a : Rat) / (b : Rat) < (c : Rat) / (d : Rat) ↔ a * d < c * b := by
  have hb_pos : (0 : Rat) < (b : Rat) := rat_natCast_pos hb
  have hd_pos : (0 : Rat) < (d : Rat) := rat_natCast_pos hd
  have hb_ne : (b : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  have hd_ne : (d : Rat) ≠ 0 := rat_natCast_ne_zero (by omega)
  constructor
  · intro hlt
    have hbd : (0 : Rat) < (b : Rat) * (d : Rat) := Rat.mul_pos hb_pos hd_pos
    have hmul : ((a : Rat) / (b : Rat)) * ((b : Rat) * (d : Rat)) <
                ((c : Rat) / (d : Rat)) * ((b : Rat) * (d : Rat)) :=
      (Rat.mul_lt_mul_right hbd).mpr hlt
    have hlhs : ((a : Rat) / (b : Rat)) * ((b : Rat) * (d : Rat)) = ((a * d : Nat) : Rat) := by
      rw [Rat.natCast_mul]; grind
    have hrhs : ((c : Rat) / (d : Rat)) * ((b : Rat) * (d : Rat)) = ((c * b : Nat) : Rat) := by
      rw [Rat.natCast_mul]; grind
    rw [hlhs, hrhs] at hmul
    exact rat_natCast_lt_natCast.mp hmul
  · intro hlt
    have hmul : ((a * d : Nat) : Rat) < ((c * b : Nat) : Rat) :=
      rat_natCast_lt_natCast.mpr hlt
    have hbd_pos : (0 : Rat) < ((b : Rat) * (d : Rat))⁻¹ :=
      Rat.inv_pos.mpr (Rat.mul_pos hb_pos hd_pos)
    have hstep := (Rat.mul_lt_mul_right hbd_pos).mpr hmul
    have hlhs : ((a * d : Nat) : Rat) * ((b : Rat) * (d : Rat))⁻¹ = (a : Rat) / (b : Rat) := by
      rw [Rat.natCast_mul]; grind
    have hrhs : ((c * b : Nat) : Rat) * ((b : Rat) * (d : Rat))⁻¹ = (c : Rat) / (d : Rat) := by
      rw [Rat.natCast_mul]; grind
    rwa [hlhs, hrhs] at hstep

/-- Cross-multiplication non-strict inequality for positive denominators. -/
theorem rat_div_le_div_iff_nat {a b c d : Nat} (hb : 0 < b) (hd : 0 < d) :
    (a : Rat) / (b : Rat) ≤ (c : Rat) / (d : Rat) ↔ a * d ≤ c * b := by
  constructor
  · intro hle
    exact Classical.byContradiction fun hgt =>
      (Rat.not_lt.mpr hle) ((rat_div_lt_div_iff_nat hd hb).mpr (by omega))
  · intro hle
    exact Classical.byContradiction fun hgt =>
      have hnat := (rat_div_lt_div_iff_nat hd hb).mp (Rat.not_le.mp hgt)
      by omega

theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : 0 < a) (hb : 0 ≤ b) : 0 < a + b := by
  have h : a + 0 ≤ a + b := Rat.add_le_add_left.mpr hb
  rw [Rat.add_zero] at h
  exact Classical.byContradiction fun hnot => by
    have hle : a + b ≤ 0 := Rat.not_lt.mp hnot
    have ha0 : a ≤ 0 := Rat.le_trans h hle
    exact (Rat.not_lt.mpr ha0) ha

theorem rat_add_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a + b :=
  rat_add_pos_of_pos_of_nonneg ha (Rat.le_of_lt hb)

theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by
  rw [Rat.lt_iff_sub_pos] at h1 h2 ⊢
  have h : c - a = (c - b) + (b - a) := by grind
  rw [h]
  exact rat_add_pos_of_pos_of_nonneg h2 (Rat.le_of_lt h1)

theorem nodup_map_of_inj {α β : Type} {f : α → β} {l : List α}
    (hinj : ∀ a b, f a = f b → a = b) (hnd : l.Nodup) : (l.map f).Nodup := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    rw [List.nodup_cons] at hnd
    rw [List.map_cons, List.nodup_cons]
    refine ⟨?_, ih hnd.2⟩
    intro hm
    rcases List.mem_map.mp hm with ⟨y, hy, hfy⟩
    exact hnd.1 (hinj y x hfy ▸ hy)

end FiveDChess
