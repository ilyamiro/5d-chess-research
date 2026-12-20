/-
  FiveDChess.Parity
  Universal static 4D vs. dynamic 5D Chess parity invariants and reachability
  theorems (Paper Section 10, Table 8; replaces finite 4×4×4×4 BFS checks
  with universal machine-checked proofs for all board sizes and move sequences).
-/
import FiveDChess.Basic

namespace FiveDChess

/-- Piece types considered in the parity and reachability analysis. -/
inductive Piece where
  | rook
  | bishop
  | unicorn
  | dragon
  | princess
  | queen
  | king
  | knight
  deriving DecidableEq, Repr

/-- Apply `k` steps along direction `d` from 4D square `s`. -/
def stepCoord (s : SquareCoord) (d : Dir4D) (k : Nat) : SquareCoord :=
  (s.1 + (k : Int) * d.1,
   s.2.1 + (k : Int) * d.2.1,
   s.2.2.1 + (k : Int) * d.2.2.1,
   s.2.2.2 + (k : Int) * d.2.2.2)

/-- Static 4D lattice single move (all axis signs allowed, matching Table 8 col. 1). -/
def StaticStep (p : Piece) (s s' : SquareCoord) : Prop :=
  match p with
  | .rook => ∃ d ∈ dirsByDegree 1, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .bishop => ∃ d ∈ dirsByDegree 2, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .unicorn => ∃ d ∈ dirsByDegree 3, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .dragon => ∃ d ∈ dirsByDegree 4, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .princess => ∃ d ∈ sliderDirs .princess, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .queen => ∃ d ∈ sliderDirs .queen, ∃ k : Nat, 1 ≤ k ∧ s' = stepCoord s d k
  | .king => ∃ d ∈ allDirs4D, s' = stepCoord s d 1
  | .knight => ∃ d ∈ knightJumps4D, s' = stepCoord s d 1

/-- Legal aligned-tip 5D Chess move: same geometry, restricted to `dt ≤ 0` (no future). -/
def Dynamic5DMove (p : Piece) (s s' : SquareCoord) : Prop :=
  StaticStep p s s' ∧ s'.2.2.1 ≤ s.2.2.1

/-- Automatic turn advancement `t → t + 1` preserving `(x, y, l)`. -/
def TurnPassStep (s s' : SquareCoord) : Prop :=
  s' = (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)

/-- Timeline branching on a backward-time move (`dt < 0`): landing on a historical board
    spawns a copy at a new timeline `l_new` while preserving `(x', y', t')`. -/
def BranchMove (p : Piece) (s s' : SquareCoord) : Prop :=
  ∃ s_land : SquareCoord,
    StaticStep p s s_land ∧
    s_land.2.2.1 < s.2.2.1 ∧
    s'.1 = s_land.1 ∧ s'.2.1 = s_land.2.1 ∧ s'.2.2.1 = s_land.2.2.1

/-- Tier 1: Static 4D reachability (reflexive-transitive closure of `StaticStep`). -/
inductive StaticReach (p : Piece) : SquareCoord → SquareCoord → Prop where
  | refl (s : SquareCoord) : StaticReach p s s
  | step {s₁ s₂ s₃ : SquareCoord} :
      StaticStep p s₁ s₂ → StaticReach p s₂ s₃ → StaticReach p s₁ s₃

/-- Tier 2: Dynamic 5D reachability with turn advancement (no timeline branching). -/
inductive TurnPassReach (p : Piece) : SquareCoord → SquareCoord → Prop where
  | refl (s : SquareCoord) : TurnPassReach p s s
  | move {s₁ s₂ s₃ : SquareCoord} :
      Dynamic5DMove p s₁ s₂ → TurnPassReach p s₂ s₃ → TurnPassReach p s₁ s₃
  | pass {s₁ s₂ s₃ : SquareCoord} :
      TurnPassStep s₁ s₂ → TurnPassReach p s₂ s₃ → TurnPassReach p s₁ s₃

/-- Tier 3: Full dynamic 5D reachability (moves, turn passes, and timeline branching). -/
inductive Dynamic5DReach (p : Piece) : SquareCoord → SquareCoord → Prop where
  | refl (s : SquareCoord) : Dynamic5DReach p s s
  | move {s₁ s₂ s₃ : SquareCoord} :
      Dynamic5DMove p s₁ s₂ → Dynamic5DReach p s₂ s₃ → Dynamic5DReach p s₁ s₃
  | pass {s₁ s₂ s₃ : SquareCoord} :
      TurnPassStep s₁ s₂ → Dynamic5DReach p s₂ s₃ → Dynamic5DReach p s₁ s₃
  | branch {s₁ s₂ s₃ : SquareCoord} :
      BranchMove p s₁ s₂ → Dynamic5DReach p s₂ s₃ → Dynamic5DReach p s₁ s₃

theorem StaticReach.trans {p : Piece} {s₁ s₂ s₃ : SquareCoord}
    (h₁ : StaticReach p s₁ s₂) (h₂ : StaticReach p s₂ s₃) : StaticReach p s₁ s₃ := by
  induction h₁ with
  | refl _ => exact h₂
  | step hs _ ih => exact .step hs (ih h₂)

theorem StaticReach.single {p : Piece} {s₁ s₂ : SquareCoord}
    (h : StaticStep p s₁ s₂) : StaticReach p s₁ s₂ :=
  .step h (.refl _)

theorem TurnPassReach.trans {p : Piece} {s₁ s₂ s₃ : SquareCoord}
    (h₁ : TurnPassReach p s₁ s₂) (h₂ : TurnPassReach p s₂ s₃) : TurnPassReach p s₁ s₃ := by
  induction h₁ with
  | refl _ => exact h₂
  | move hs _ ih => exact .move hs (ih h₂)
  | pass hs _ ih => exact .pass hs (ih h₂)

theorem Dynamic5DReach.trans {p : Piece} {s₁ s₂ s₃ : SquareCoord}
    (h₁ : Dynamic5DReach p s₁ s₂) (h₂ : Dynamic5DReach p s₂ s₃) : Dynamic5DReach p s₁ s₃ := by
  induction h₁ with
  | refl _ => exact h₂
  | move hs _ ih => exact .move hs (ih h₂)
  | pass hs _ ih => exact .pass hs (ih h₂)
  | branch hs _ ih => exact .branch hs (ih h₂)

theorem TurnPassReach.toDynamic5D {p : Piece} {s₁ s₂ : SquareCoord}
    (h : TurnPassReach p s₁ s₂) : Dynamic5DReach p s₁ s₂ := by
  induction h with
  | refl s => exact .refl s
  | move hm _ ih => exact .move hm ih
  | pass hp _ ih => exact .pass hp ih

/-! ### Parity Invariants -/

/-- Standard 2D chessboard square color `(x + y) mod 2`. -/
def color2D (s : SquareCoord) : Int :=
  (s.1 + s.2.1) % 2

/-- Static 4D Bishop parity invariant `(x + y + t + l) mod 2`. -/
def parity4D (s : SquareCoord) : Int :=
  (s.1 + s.2.1 + s.2.2.1 + s.2.2.2) % 2

/-- Static 4D Dragon 3-bit parity signature `((x - y) mod 2, (x - t) mod 2, (x - l) mod 2)`. -/
def dragonSignature (s : SquareCoord) : Int × Int × Int :=
  ((s.1 - s.2.1) % 2, (s.1 - s.2.2.1) % 2, (s.1 - s.2.2.2) % 2)

/-! ### Tier 1–3 Confinement / Impossibility Theorems (Paper Section 10, Table 8) -/

/-- Every Bishop direction has even coordinate sum `dx + dy + dt + dl`. -/
theorem bishop_dir_even_sum (d : Dir4D) (hd : d ∈ dirsByDegree 2) :
    (d.1 + d.2.1 + d.2.2.1 + d.2.2.2) % 2 = 0 := by
  have h : ∀ d ∈ dirsByDegree 2, (d.1 + d.2.1 + d.2.2.1 + d.2.2.2) % 2 = 0 := by decide
  exact h d hd

/-- Every Dragon direction has all four coordinates in `{-1, +1}`, hence all pairwise
    differences `dx - dy`, `dx - dt`, `dx - dl` are even. -/
theorem dragon_dir_all_odd (d : Dir4D) (hd : d ∈ dirsByDegree 4) :
    (d.1 - d.2.1) % 2 = 0 ∧ (d.1 - d.2.2.1) % 2 = 0 ∧
    (d.1 - d.2.2.2) % 2 = 0 ∧ (d.1 + d.2.1) % 2 = 0 := by
  have h : ∀ d ∈ dirsByDegree 4,
      (d.1 - d.2.1) % 2 = 0 ∧ (d.1 - d.2.2.1) % 2 = 0 ∧
      (d.1 - d.2.2.2) % 2 = 0 ∧ (d.1 + d.2.1) % 2 = 0 := by decide
  exact h d hd

theorem int_add_mul_emod_two (a k b : Int) (hb : b % 2 = 0) :
    (a + k * b) % 2 = a % 2 := by
  rw [Int.add_emod, Int.mul_emod, hb]
  simp

theorem staticStep_bishop_parity4D {s s' : SquareCoord} (h : StaticStep .bishop s s') :
    parity4D s' = parity4D s := by
  rcases h with ⟨d, hd, k, _, rfl⟩
  have heven := bishop_dir_even_sum d hd
  unfold parity4D stepCoord
  have hsum :
      s.1 + (k : Int) * d.1 + (s.2.1 + (k : Int) * d.2.1) +
      (s.2.2.1 + (k : Int) * d.2.2.1) + (s.2.2.2 + (k : Int) * d.2.2.2) =
      (s.1 + s.2.1 + s.2.2.1 + s.2.2.2) + (k : Int) * (d.1 + d.2.1 + d.2.2.1 + d.2.2.2) := by
    grind
  rw [hsum]
  exact int_add_mul_emod_two _ _ _ heven

/-- **Paper Section 10 — Static 4D Bishop Confinement Theorem**:
    On a static 4D lattice, a Bishop preserves `π_4(x, y, t, l) = (x + y + t + l) mod 2`
    across arbitrarily many moves, confining it to at most 1/2 of the lattice. -/
theorem static_bishop_preserves_parity4D {s s' : SquareCoord} (h : StaticReach .bishop s s') :
    parity4D s' = parity4D s := by
  induction h with
  | refl _ => rfl
  | step hs _ ih => rw [ih, staticStep_bishop_parity4D hs]

theorem static_bishop_cannot_flip_parity4D {s s' : SquareCoord}
    (hneq : parity4D s' ≠ parity4D s) : ¬ StaticReach .bishop s s' :=
  fun h => hneq (static_bishop_preserves_parity4D h)

theorem staticStep_dragon_signature {s s' : SquareCoord} (h : StaticStep .dragon s s') :
    dragonSignature s' = dragonSignature s := by
  rcases h with ⟨d, hd, k, _, rfl⟩
  obtain ⟨h1, h2, h3, _⟩ := dragon_dir_all_odd d hd
  unfold dragonSignature stepCoord
  have e1 : (s.1 + (k : Int) * d.1) - (s.2.1 + (k : Int) * d.2.1) =
            (s.1 - s.2.1) + (k : Int) * (d.1 - d.2.1) := by grind
  have e2 : (s.1 + (k : Int) * d.1) - (s.2.2.1 + (k : Int) * d.2.2.1) =
            (s.1 - s.2.2.1) + (k : Int) * (d.1 - d.2.2.1) := by grind
  have e3 : (s.1 + (k : Int) * d.1) - (s.2.2.2 + (k : Int) * d.2.2.2) =
            (s.1 - s.2.2.2) + (k : Int) * (d.1 - d.2.2.2) := by grind
  rw [e1, e2, e3]
  refine Prod.ext (int_add_mul_emod_two _ _ _ h1)
    (Prod.ext (int_add_mul_emod_two _ _ _ h2) (int_add_mul_emod_two _ _ _ h3))

/-- **Paper Section 10 (Table 8, Tier 1) — Static 4D Dragon 1/8 Confinement Theorem**:
    On a static 4D lattice, a Dragon preserves all three independent parity invariants
    `(x - y, x - t, x - l) mod 2`, confining it to 1 of 8 disjoint classes. -/
theorem static_dragon_preserves_signature {s s' : SquareCoord} (h : StaticReach .dragon s s') :
    dragonSignature s' = dragonSignature s := by
  induction h with
  | refl _ => rfl
  | step hs _ ih => rw [ih, staticStep_dragon_signature hs]

/-- **Paper Section 10 (Table 8, Tier 2) — Dragon Turn-Pass 1/4 Confinement Theorem**:
    With automatic turn advancement `t → t + 1` (without branching), a Dragon breaks
    `(x - t) mod 2` but STILL preserves BOTH 2D color `(x + y) mod 2` and `(x - l) mod 2`. -/
theorem turnpass_dragon_preserves_xy_and_xl {s s' : SquareCoord}
    (h : TurnPassReach .dragon s s') :
    color2D s' = color2D s ∧ (s'.1 - s'.2.2.2) % 2 = (s.1 - s.2.2.2) % 2 := by
  induction h with
  | refl _ => exact ⟨rfl, rfl⟩
  | @move s₁ s₂ s₃ hm _ ih =>
    have hsig := staticStep_dragon_signature hm.1
    have hxy : (s₂.1 - s₂.2.1) % 2 = (s₁.1 - s₁.2.1) % 2 := congrArg Prod.fst hsig
    have hxl : (s₂.1 - s₂.2.2.2) % 2 = (s₁.1 - s₁.2.2.2) % 2 :=
      congrArg (fun p => p.2.2) hsig
    constructor
    · rw [ih.1]; unfold color2D; omega
    · rw [ih.2, hxl]
  | pass hp _ ih =>
    subst hp
    exact ih

/-- **Paper Section 10 (Table 8, Tier 3) — Dynamic 5D Dragon Permanent Color-Bound Theorem**:
    Under FULL 5D Chess dynamics (arbitrary moves, turn passes, AND arbitrary timeline
    branching of any length), a Dragon ALWAYS preserves 2D square color `(x + y) mod 2`.
    No Dragon can EVER reach the opposite 2D square color on any board in any timeline. -/
theorem dynamic5d_dragon_permanently_colorbound {s s' : SquareCoord}
    (h : Dynamic5DReach .dragon s s') :
    color2D s' = color2D s := by
  induction h with
  | refl _ => rfl
  | @move s₁ s₂ s₃ hm _ ih =>
    have hsig := staticStep_dragon_signature hm.1
    have hxy : (s₂.1 - s₂.2.1) % 2 = (s₁.1 - s₁.2.1) % 2 := congrArg Prod.fst hsig
    rw [ih]; unfold color2D; omega
  | pass hp _ ih =>
    subst hp; exact ih
  | @branch s₁ s₂ s₃ hb _ ih =>
    rcases hb with ⟨s_land, hstep, _, hx, hy, _⟩
    have hsig := staticStep_dragon_signature hstep
    have hxy : (s_land.1 - s_land.2.1) % 2 = (s₁.1 - s₁.2.1) % 2 := congrArg Prod.fst hsig
    rw [ih]; unfold color2D; rw [hx, hy]; omega

theorem dynamic5d_dragon_cannot_switch_color {s s' : SquareCoord}
    (hneq : color2D s' ≠ color2D s) : ¬ Dynamic5DReach .dragon s s' :=
  fun h => hneq (dynamic5d_dragon_permanently_colorbound h)

/-! ### Positive Reachability & Parity-Breaking Theorems (Paper Section 10) -/

/-- Helper: concrete membership proofs for witness directions. -/
theorem dir_bishop_xt_pos : (1, 0, -1, 0) ∈ dirsByDegree 2 := by decide
theorem dir_bishop_xt_neg : (-1, 0, -1, 0) ∈ dirsByDegree 2 := by decide
theorem dir_bishop_yt_pos : (0, 1, -1, 0) ∈ dirsByDegree 2 := by decide
theorem dir_bishop_yt_neg : (0, -1, -1, 0) ∈ dirsByDegree 2 := by decide
theorem dir_bishop_tl_pos : (0, 0, -1, 1) ∈ dirsByDegree 2 := by decide
theorem dir_bishop_tl_neg : (0, 0, -1, -1) ∈ dirsByDegree 2 := by decide

/-- **Paper Section 10 — 5D Bishop Breaks 2D Square Color in One Legal Move**:
    From any square `(x, y, t, l)` on turn `t ≥ 2` (or `t ≥ 1` 0-indexed), the single legal
    backward-time Bishop move `(+1, 0, -1, 0)` lands on the opposite 2D square color. -/
theorem bishop_switches_color_one_move (s : SquareCoord) :
    let s' : SquareCoord := (s.1 + 1, s.2.1, s.2.2.1 - 1, s.2.2.2)
    Dynamic5DMove .bishop s s' ∧ color2D s' ≠ color2D s := by
  refine ⟨⟨⟨(1, 0, -1, 0), dir_bishop_xt_pos, 1, Nat.le_refl 1, ?_⟩, ?_⟩, ?_⟩
  · unfold stepCoord; simp [Int.sub_eq_add_neg]
  · simp; omega
  · unfold color2D; simp; omega

/-- Waiting one turn (`TurnPassStep`) flips the Bishop's 4D parity `π_4(x, y, t, l)`. -/
theorem turn_pass_flips_parity4D (s : SquareCoord) :
    let s' : SquareCoord := (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
    TurnPassStep s s' ∧ parity4D s' ≠ parity4D s := by
  refine ⟨rfl, ?_⟩
  unfold parity4D; simp; omega

/-- Bounded-board version of Bishop color switching: on ANY board of size `n ≥ 2` and turn `t ≥ 1`,
    from ANY square `(x, y)` there exists a single legal in-bounds 5D Bishop move switching 2D color. -/
theorem bishop_switches_color_in_bounds (n : Nat) (hn : 2 ≤ n) (x y t l : Int)
    (hx : 0 ≤ x ∧ x < n) (_ht : 1 ≤ t) :
    ∃ s' : SquareCoord,
      Dynamic5DMove .bishop (x, y, t, l) s' ∧
      (0 ≤ s'.1 ∧ s'.1 < n) ∧ s'.2.1 = y ∧ s'.2.2.1 = t - 1 ∧ s'.2.2.2 = l ∧
      color2D s' ≠ color2D (x, y, t, l) := by
  by_cases hright : x + 1 < n
  · refine ⟨(x + 1, y, t - 1, l), (bishop_switches_color_one_move (x, y, t, l)).1,
      by omega, rfl, rfl, rfl, (bishop_switches_color_one_move (x, y, t, l)).2⟩
  · refine ⟨(x - 1, y, t - 1, l), ?_, by omega, rfl, rfl, rfl, ?_⟩
    · refine ⟨⟨(-1, 0, -1, 0), dir_bishop_xt_neg, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
      unfold stepCoord; simp [Int.sub_eq_add_neg]
    · unfold color2D; simp; omega

/-- With one turn pass + one backward Bishop move, a 5D Bishop achieves ALL 6 spatial/timeline
    unit steps `(±1, 0, 0, 0)`, `(0, ±1, 0, 0)`, `(0, 0, 0, ±1)` at the same turn `t`! -/
theorem bishop_unit_x_pos (s : SquareCoord) :
    TurnPassReach .bishop s (s.1 + 1, s.2.1, s.2.2.1, s.2.2.2) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1 + 1, s.2.1, s.2.2.1, s.2.2.2) := by
    refine ⟨⟨(1, 0, -1, 0), dir_bishop_xt_pos, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp; omega
  exact .pass hp (.move hm (.refl _))

theorem bishop_unit_x_neg (s : SquareCoord) :
    TurnPassReach .bishop s (s.1 - 1, s.2.1, s.2.2.1, s.2.2.2) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1 - 1, s.2.1, s.2.2.1, s.2.2.2) := by
    refine ⟨⟨(-1, 0, -1, 0), dir_bishop_xt_neg, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp [Int.sub_eq_add_neg]; omega
  exact .pass hp (.move hm (.refl _))

theorem bishop_unit_y_pos (s : SquareCoord) :
    TurnPassReach .bishop s (s.1, s.2.1 + 1, s.2.2.1, s.2.2.2) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1, s.2.1 + 1, s.2.2.1, s.2.2.2) := by
    refine ⟨⟨(0, 1, -1, 0), dir_bishop_yt_pos, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp; omega
  exact .pass hp (.move hm (.refl _))

theorem bishop_unit_y_neg (s : SquareCoord) :
    TurnPassReach .bishop s (s.1, s.2.1 - 1, s.2.2.1, s.2.2.2) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1, s.2.1 - 1, s.2.2.1, s.2.2.2) := by
    refine ⟨⟨(0, -1, -1, 0), dir_bishop_yt_neg, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp [Int.sub_eq_add_neg]; omega
  exact .pass hp (.move hm (.refl _))

theorem bishop_unit_l_pos (s : SquareCoord) :
    TurnPassReach .bishop s (s.1, s.2.1, s.2.2.1, s.2.2.2 + 1) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1, s.2.1, s.2.2.1, s.2.2.2 + 1) := by
    refine ⟨⟨(0, 0, -1, 1), dir_bishop_tl_pos, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp; omega
  exact .pass hp (.move hm (.refl _))

theorem bishop_unit_l_neg (s : SquareCoord) :
    TurnPassReach .bishop s (s.1, s.2.1, s.2.2.1, s.2.2.2 - 1) := by
  have hp : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have hm : Dynamic5DMove .bishop (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2)
      (s.1, s.2.1, s.2.2.1, s.2.2.2 - 1) := by
    refine ⟨⟨(0, 0, -1, -1), dir_bishop_tl_neg, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp [Int.sub_eq_add_neg]; omega
  exact .pass hp (.move hm (.refl _))

/-- Helper: iterating a unit step along a single coordinate reaches any integer target. -/
theorem reach_int_axis {R : SquareCoord → SquareCoord → Prop}
    (hrefl : ∀ s, R s s)
    (htrans : ∀ {a b c}, R a b → R b c → R a c)
    (f : Int → SquareCoord)
    (hinc : ∀ z, R (f z) (f (z + 1)))
    (hdec : ∀ z, R (f z) (f (z - 1)))
    (z₁ z₂ : Int) : R (f z₁) (f z₂) := by
  by_cases hle : z₁ ≤ z₂
  · obtain ⟨k, hk⟩ : ∃ k : Nat, z₂ = z₁ + k := ⟨(z₂ - z₁).toNat, by omega⟩
    subst hk; clear hle
    induction k with
    | zero => simpa using hrefl (f z₁)
    | succ m ih =>
      have hstep : R (f (z₁ + m)) (f (z₁ + (m + 1 : Nat))) := by
        have : z₁ + (m + 1 : Nat) = (z₁ + m) + 1 := by omega
        rw [this]; exact hinc (z₁ + m)
      exact htrans ih hstep
  · obtain ⟨k, hk⟩ : ∃ k : Nat, z₂ = z₁ - k := ⟨(z₁ - z₂).toNat, by omega⟩
    subst hk; clear hle
    induction k with
    | zero => simpa using hrefl (f z₁)
    | succ m ih =>
      have hstep : R (f (z₁ - m)) (f (z₁ - (m + 1 : Nat))) := by
        have : z₁ - (m + 1 : Nat) = (z₁ - m) - 1 := by omega
        rw [this]; exact hdec (z₁ - m)
      exact htrans ih hstep

theorem bishop_unit_t_neg (s : SquareCoord) :
    TurnPassReach .bishop s (s.1, s.2.1, s.2.2.1 - 1, s.2.2.2) := by
  have h1 : Dynamic5DMove .bishop s (s.1 - 1, s.2.1, s.2.2.1 - 1, s.2.2.2) := by
    refine ⟨⟨(-1, 0, -1, 0), dir_bishop_xt_neg, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
    unfold stepCoord; simp [Int.sub_eq_add_neg]
  have h2 := bishop_unit_x_pos (s.1 - 1, s.2.1, s.2.2.1 - 1, s.2.2.2)
  have heq : (s.1 - 1 + 1, s.2.1, s.2.2.1 - 1, s.2.2.2) = (s.1, s.2.1, s.2.2.1 - 1, s.2.2.2) := by
    simp
  rw [heq] at h2
  exact .move h1 h2

/-- **Paper Section 10 (Table 8) — Dynamic 5D Bishop Universal Unconfined Reachability**:
    With turn passes, a 5D Bishop can reach EVERY 4D coordinate `(x', y', t', l') ∈ ℤ⁴`
    (100% of squares, both 2D colors, both 4D parities). -/
theorem dynamic5d_bishop_full_reachability (s s' : SquareCoord) :
    TurnPassReach .bishop s s' := by
  have hx : TurnPassReach .bishop (s.1, s.2.1, s.2.2.1, s.2.2.2) (s'.1, s.2.1, s.2.2.1, s.2.2.2) :=
    reach_int_axis (R := TurnPassReach .bishop) .refl TurnPassReach.trans
      (fun z => (z, s.2.1, s.2.2.1, s.2.2.2))
      (fun z => bishop_unit_x_pos _) (fun z => bishop_unit_x_neg _) s.1 s'.1
  have hy : TurnPassReach .bishop (s'.1, s.2.1, s.2.2.1, s.2.2.2) (s'.1, s'.2.1, s.2.2.1, s.2.2.2) :=
    reach_int_axis (R := TurnPassReach .bishop) .refl TurnPassReach.trans
      (fun z => (s'.1, z, s.2.2.1, s.2.2.2))
      (fun z => bishop_unit_y_pos _) (fun z => bishop_unit_y_neg _) s.2.1 s'.2.1
  have ht : TurnPassReach .bishop (s'.1, s'.2.1, s.2.2.1, s.2.2.2) (s'.1, s'.2.1, s'.2.2.1, s.2.2.2) :=
    reach_int_axis (R := TurnPassReach .bishop) .refl TurnPassReach.trans
      (fun z => (s'.1, s'.2.1, z, s.2.2.2))
      (fun _ => .pass rfl (.refl _)) (fun z => bishop_unit_t_neg _) s.2.2.1 s'.2.2.1
  have hl : TurnPassReach .bishop (s'.1, s'.2.1, s'.2.2.1, s.2.2.2) (s'.1, s'.2.1, s'.2.2.1, s'.2.2.2) :=
    reach_int_axis (R := TurnPassReach .bishop) .refl TurnPassReach.trans
      (fun z => (s'.1, s'.2.1, s'.2.2.1, z))
      (fun z => bishop_unit_l_pos _) (fun z => bishop_unit_l_neg _) s.2.2.2 s'.2.2.2
  exact hx.trans (hy.trans (ht.trans hl))

/-! ### Unicorn Unconfined Reachability (Static 4D & Legal Dynamic 5D, Paper Section 10) -/

/-- Exact 3-step witness from Paper Section 10 on the static two-way 4D lattice:
    `(+1, +1, +1, 0) + (+1, -1, 0, +1) + (-1, 0, -1, -1) = (+1, 0, 0, 0)`. -/
theorem static_unicorn_unit_step (s : SquareCoord) (d₁ d₂ d₃ : Dir4D)
    (h1 : d₁ ∈ dirsByDegree 3) (h2 : d₂ ∈ dirsByDegree 3) (h3 : d₃ ∈ dirsByDegree 3) :
    StaticReach .unicorn s
      (s.1 + d₁.1 + d₂.1 + d₃.1,
       s.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
       s.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
       s.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
  have s1 : StaticStep .unicorn s (stepCoord s d₁ 1) := ⟨d₁, h1, 1, Nat.le_refl 1, rfl⟩
  have s2 : StaticStep .unicorn (stepCoord s d₁ 1) (stepCoord (stepCoord s d₁ 1) d₂ 1) :=
    ⟨d₂, h2, 1, Nat.le_refl 1, rfl⟩
  have s3 : StaticStep .unicorn (stepCoord (stepCoord s d₁ 1) d₂ 1)
      (stepCoord (stepCoord (stepCoord s d₁ 1) d₂ 1) d₃ 1) :=
    ⟨d₃, h3, 1, Nat.le_refl 1, rfl⟩
  have heq : stepCoord (stepCoord (stepCoord s d₁ 1) d₂ 1) d₃ 1 =
      (s.1 + d₁.1 + d₂.1 + d₃.1,
       s.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
       s.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
       s.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
    unfold stepCoord; simp [Int.add_assoc]
  rw [← heq]
  exact .step s1 (.step s2 (.step s3 (.refl _)))

/-- Paper Section 10 explicit static Unicorn witness reaching `(x + 1, y, t, l)`. -/
theorem static_unicorn_x_pos (s : SquareCoord) :
    StaticReach .unicorn s (s.1 + 1, s.2.1, s.2.2.1, s.2.2.2) := by
  have h := static_unicorn_unit_step s (1, 1, 1, 0) (1, -1, 0, 1) (-1, 0, -1, -1)
    (by decide) (by decide) (by decide)
  have heq : (s.1 + 1 + 1 + -1, s.2.1 + 1 + -1 + 0, s.2.2.1 + 1 + 0 + -1, s.2.2.2 + 0 + 1 + -1) =
             (s.1 + 1, s.2.1, s.2.2.1, s.2.2.2) := by
    simp only [Prod.mk.injEq]; omega
  rwa [heq] at h

/-- **Paper Section 10 (Table 8) — Legal Dynamic 5D Unicorn Unit Steps**
    (uses ONLY legal `dt ≤ 0` moves + turn passes; NO illegal forward-time step!):
    wait 2 turns `(0, 0, +2, 0)`, then `(+1, +1, -1, 0) + (+1, -1, 0, +1) + (-1, 0, -1, -1)`. -/
theorem dynamic5d_unicorn_3step (s : SquareCoord) (d₁ d₂ d₃ : Dir4D)
    (h1 : d₁ ∈ dirsByDegree 3) (h2 : d₂ ∈ dirsByDegree 3) (h3 : d₃ ∈ dirsByDegree 3)
    (ht1 : d₁.2.2.1 ≤ 0) (ht2 : d₂.2.2.1 ≤ 0) (ht3 : d₃.2.2.1 ≤ 0) :
    TurnPassReach .unicorn s
      (s.1 + d₁.1 + d₂.1 + d₃.1,
       s.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
       s.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
       s.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
  have m1 : Dynamic5DMove .unicorn s (stepCoord s d₁ 1) :=
    ⟨⟨d₁, h1, 1, Nat.le_refl 1, rfl⟩, by unfold stepCoord; simp; omega⟩
  have m2 : Dynamic5DMove .unicorn (stepCoord s d₁ 1) (stepCoord (stepCoord s d₁ 1) d₂ 1) :=
    ⟨⟨d₂, h2, 1, Nat.le_refl 1, rfl⟩, by unfold stepCoord; simp; omega⟩
  have m3 : Dynamic5DMove .unicorn (stepCoord (stepCoord s d₁ 1) d₂ 1)
      (stepCoord (stepCoord (stepCoord s d₁ 1) d₂ 1) d₃ 1) :=
    ⟨⟨d₃, h3, 1, Nat.le_refl 1, rfl⟩, by unfold stepCoord; simp; omega⟩
  have heq : stepCoord (stepCoord (stepCoord s d₁ 1) d₂ 1) d₃ 1 =
      (s.1 + d₁.1 + d₂.1 + d₃.1,
       s.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
       s.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
       s.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
    unfold stepCoord; simp [Int.add_assoc]
  rw [← heq]
  exact .move m1 (.move m2 (.move m3 (.refl _)))

theorem dynamic5d_unicorn_pass2 (s : SquareCoord) :
    TurnPassReach .unicorn s (s.1, s.2.1, s.2.2.1 + 2, s.2.2.2) := by
  have p1 : TurnPassStep s (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) := rfl
  have p2 : TurnPassStep (s.1, s.2.1, s.2.2.1 + 1, s.2.2.2) (s.1, s.2.1, s.2.2.1 + 2, s.2.2.2) := by
    unfold TurnPassStep; simp; omega
  exact .pass p1 (.pass p2 (.refl _))

/-- **Paper Section 10 (Table 8) — Legal Dynamic 5D Unicorn Full Reachability**:
    Every 4D coordinate `(x', y', t', l') ∈ ℤ⁴` is reachable by a 5D Unicorn using only
    legal `dt ≤ 0` moves and turn passes (100% of squares, unconfined). -/
theorem dynamic5d_unicorn_full_reachability (s s' : SquareCoord) :
    TurnPassReach .unicorn s s' := by
  have ux_pos : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1 + 1, p.2.1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (1, 1, -1, 0) (1, -1, 0, 1) (-1, 0, -1, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + 1 + 1 + -1, p.2.1 + 1 + -1 + 0, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + 0 + 1 + -1) =
               (p.1 + 1, p.2.1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have ux_neg : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1 - 1, p.2.1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (-1, 1, -1, 0) (-1, -1, 0, 1) (1, 0, -1, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + -1 + -1 + 1, p.2.1 + 1 + -1 + 0, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + 0 + 1 + -1) =
               (p.1 - 1, p.2.1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have uy_pos : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1, p.2.1 + 1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (1, 1, -1, 0) (-1, 1, 0, 1) (0, -1, -1, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + 1 + -1 + 0, p.2.1 + 1 + 1 + -1, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + 0 + 1 + -1) =
               (p.1, p.2.1 + 1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have uy_neg : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1, p.2.1 - 1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (1, -1, -1, 0) (-1, -1, 0, 1) (0, 1, -1, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + 1 + -1 + 0, p.2.1 + -1 + -1 + 1, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + 0 + 1 + -1) =
               (p.1, p.2.1 - 1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have ul_pos : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1, p.2.1, p.2.2.1, p.2.2.2 + 1) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (1, 0, -1, 1) (-1, 1, 0, 1) (0, -1, -1, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + 1 + -1 + 0, p.2.1 + 0 + 1 + -1, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + 1 + 1 + -1) =
               (p.1, p.2.1, p.2.2.1, p.2.2.2 + 1) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have ul_neg : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1, p.2.1, p.2.2.1, p.2.2.2 - 1) := by
    intro p
    have h := dynamic5d_unicorn_3step (p.1, p.2.1, p.2.2.1 + 2, p.2.2.2)
      (1, 0, -1, -1) (-1, 1, 0, -1) (0, -1, -1, 1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    have heq : (p.1 + 1 + -1 + 0, p.2.1 + 0 + 1 + -1, p.2.2.1 + 2 + -1 + 0 + -1, p.2.2.2 + -1 + -1 + 1) =
               (p.1, p.2.1, p.2.2.1, p.2.2.2 - 1) := by
      simp only [Prod.mk.injEq]; omega
    rw [heq] at h
    exact (dynamic5d_unicorn_pass2 p).trans h
  have ut_neg : ∀ p : SquareCoord, TurnPassReach .unicorn p (p.1, p.2.1, p.2.2.1 - 1, p.2.2.2) := by
    intro p
    have m : Dynamic5DMove .unicorn p (p.1 + 1, p.2.1 + 1, p.2.2.1 - 1, p.2.2.2) := by
      refine ⟨⟨(1, 1, -1, 0), by decide, 1, Nat.le_refl 1, ?_⟩, by simp; omega⟩
      unfold stepCoord; simp [Int.sub_eq_add_neg]
    have h1 := ux_neg (p.1 + 1, p.2.1 + 1, p.2.2.1 - 1, p.2.2.2)
    have h2 := uy_neg (p.1, p.2.1 + 1, p.2.2.1 - 1, p.2.2.2)
    have e1 : (p.1 + 1 - 1, p.2.1 + 1, p.2.2.1 - 1, p.2.2.2) =
              (p.1, p.2.1 + 1, p.2.2.1 - 1, p.2.2.2) := by
      simp
    have e2 : (p.1, p.2.1 + 1 - 1, p.2.2.1 - 1, p.2.2.2) =
              (p.1, p.2.1, p.2.2.1 - 1, p.2.2.2) := by
      simp
    rw [e1] at h1; rw [e2] at h2
    exact .move m (h1.trans h2)
  have hx := reach_int_axis (R := TurnPassReach .unicorn) .refl TurnPassReach.trans
    (fun z => (z, s.2.1, s.2.2.1, s.2.2.2)) (fun z => ux_pos _) (fun z => ux_neg _) s.1 s'.1
  have hy := reach_int_axis (R := TurnPassReach .unicorn) .refl TurnPassReach.trans
    (fun z => (s'.1, z, s.2.2.1, s.2.2.2)) (fun z => uy_pos _) (fun z => uy_neg _) s.2.1 s'.2.1
  have ht := reach_int_axis (R := TurnPassReach .unicorn) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, z, s.2.2.2)) (fun _ => .pass rfl (.refl _)) (fun z => ut_neg _) s.2.2.1 s'.2.2.1
  have hl := reach_int_axis (R := TurnPassReach .unicorn) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, s'.2.2.1, z)) (fun z => ul_pos _) (fun z => ul_neg _) s.2.2.2 s'.2.2.2
  exact hx.trans (hy.trans (ht.trans hl))

/-! ### Rook, Knight, King, Princess, Queen Full Reachability -/

/-- Rook reaches every 4D coordinate on the static lattice (and under dynamic 5D rules). -/
theorem dynamic5d_rook_full_reachability (s s' : SquareCoord) :
    TurnPassReach .rook s s' := by
  have step_dir : ∀ (d : Dir4D), d ∈ dirsByDegree 1 → d.2.2.1 ≤ 0 →
      ∀ p : SquareCoord, TurnPassReach .rook p
        (p.1 + d.1, p.2.1 + d.2.1, p.2.2.1 + d.2.2.1, p.2.2.2 + d.2.2.2) := by
    intro d hd hdt p
    refine .move ⟨⟨d, hd, 1, Nat.le_refl 1, ?_⟩, ?_⟩ (.refl _)
    · unfold stepCoord; simp
    · simp; omega
  have hx := reach_int_axis (R := TurnPassReach .rook) .refl TurnPassReach.trans
    (fun z => (z, s.2.1, s.2.2.1, s.2.2.2))
    (fun z => by simpa using step_dir (1, 0, 0, 0) (by decide) (by decide) (z, s.2.1, s.2.2.1, s.2.2.2))
    (fun z => by
      have h := step_dir (-1, 0, 0, 0) (by decide) (by decide) (z, s.2.1, s.2.2.1, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.1 s'.1
  have hy := reach_int_axis (R := TurnPassReach .rook) .refl TurnPassReach.trans
    (fun z => (s'.1, z, s.2.2.1, s.2.2.2))
    (fun z => by simpa using step_dir (0, 1, 0, 0) (by decide) (by decide) (s'.1, z, s.2.2.1, s.2.2.2))
    (fun z => by
      have h := step_dir (0, -1, 0, 0) (by decide) (by decide) (s'.1, z, s.2.2.1, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.2.1 s'.2.1
  have ht := reach_int_axis (R := TurnPassReach .rook) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, z, s.2.2.2))
    (fun _ => .pass rfl (.refl _))
    (fun z => by
      have h := step_dir (0, 0, -1, 0) (by decide) (by decide) (s'.1, s'.2.1, z, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.2.2.1 s'.2.2.1
  have hl := reach_int_axis (R := TurnPassReach .rook) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, s'.2.2.1, z))
    (fun z => by simpa using step_dir (0, 0, 0, 1) (by decide) (by decide) (s'.1, s'.2.1, s'.2.2.1, z))
    (fun z => by
      have h := step_dir (0, 0, 0, -1) (by decide) (by decide) (s'.1, s'.2.1, s'.2.2.1, z)
      simpa [Int.sub_eq_add_neg] using h) s.2.2.2 s'.2.2.2
  exact hx.trans (hy.trans (ht.trans hl))

/-- Princess, Queen, and King subsume all 1-step Rook moves, so they also reach every 4D square. -/
theorem turnPassReach_of_rook {p : Piece}
    (hsub : ∀ s₁ s₂, Dynamic5DMove .rook s₁ s₂ → Dynamic5DMove p s₁ s₂)
    {s s' : SquareCoord} (h : TurnPassReach .rook s s') : TurnPassReach p s s' := by
  induction h with
  | refl s => exact .refl s
  | move hm _ ih => exact .move (hsub _ _ hm) ih
  | pass hp _ ih => exact .pass hp ih

theorem dynamic5d_princess_full_reachability (s s' : SquareCoord) :
    TurnPassReach .princess s s' := by
  apply turnPassReach_of_rook _ (dynamic5d_rook_full_reachability s s')
  intro s₁ s₂ ⟨⟨d, hd, k, hk, hEq⟩, hdt⟩
  have hmem : d ∈ sliderDirs .princess :=
    (show ∀ x ∈ dirsByDegree 1, x ∈ sliderDirs .princess by decide) d hd
  exact ⟨⟨d, hmem, k, hk, hEq⟩, hdt⟩

theorem dynamic5d_queen_full_reachability (s s' : SquareCoord) :
    TurnPassReach .queen s s' := by
  apply turnPassReach_of_rook _ (dynamic5d_rook_full_reachability s s')
  intro s₁ s₂ ⟨⟨d, hd, k, hk, hEq⟩, hdt⟩
  have hmem : d ∈ sliderDirs .queen :=
    (show ∀ x ∈ dirsByDegree 1, x ∈ sliderDirs .queen by decide) d hd
  exact ⟨⟨d, hmem, k, hk, hEq⟩, hdt⟩

theorem dynamic5d_king_full_reachability (s s' : SquareCoord) :
    TurnPassReach .king s s' := by
  -- King uses all 1-step Rook moves directly
  have step_dir : ∀ (d : Dir4D), d ∈ allDirs4D → d.2.2.1 ≤ 0 →
      ∀ p : SquareCoord, TurnPassReach .king p
        (p.1 + d.1, p.2.1 + d.2.1, p.2.2.1 + d.2.2.1, p.2.2.2 + d.2.2.2) := by
    intro d hd hdt p
    refine .move ⟨⟨d, hd, ?_⟩, ?_⟩ (.refl _)
    · unfold stepCoord; simp
    · simp; omega
  have hx := reach_int_axis (R := TurnPassReach .king) .refl TurnPassReach.trans
    (fun z => (z, s.2.1, s.2.2.1, s.2.2.2))
    (fun z => by simpa using step_dir (1, 0, 0, 0) (by decide) (by decide) (z, s.2.1, s.2.2.1, s.2.2.2))
    (fun z => by
      have h := step_dir (-1, 0, 0, 0) (by decide) (by decide) (z, s.2.1, s.2.2.1, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.1 s'.1
  have hy := reach_int_axis (R := TurnPassReach .king) .refl TurnPassReach.trans
    (fun z => (s'.1, z, s.2.2.1, s.2.2.2))
    (fun z => by simpa using step_dir (0, 1, 0, 0) (by decide) (by decide) (s'.1, z, s.2.2.1, s.2.2.2))
    (fun z => by
      have h := step_dir (0, -1, 0, 0) (by decide) (by decide) (s'.1, z, s.2.2.1, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.2.1 s'.2.1
  have ht := reach_int_axis (R := TurnPassReach .king) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, z, s.2.2.2))
    (fun _ => .pass rfl (.refl _))
    (fun z => by
      have h := step_dir (0, 0, -1, 0) (by decide) (by decide) (s'.1, s'.2.1, z, s.2.2.2)
      simpa [Int.sub_eq_add_neg] using h) s.2.2.1 s'.2.2.1
  have hl := reach_int_axis (R := TurnPassReach .king) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, s'.2.2.1, z))
    (fun z => by simpa using step_dir (0, 0, 0, 1) (by decide) (by decide) (s'.1, s'.2.1, s'.2.2.1, z))
    (fun z => by
      have h := step_dir (0, 0, 0, -1) (by decide) (by decide) (s'.1, s'.2.1, s'.2.2.1, z)
      simpa [Int.sub_eq_add_neg] using h) s.2.2.2 s'.2.2.2
  exact hx.trans (hy.trans (ht.trans hl))

/-- Knight reaches every 4D coordinate using only legal `dt ≤ 0` moves and turn passes
    (3-jump unit step: `(2, 1, 0, 0) + (-2, 1, 0, 0) + (1, -2, 0, 0) = (1, 0, 0, 0)`). -/
theorem dynamic5d_knight_full_reachability (s s' : SquareCoord) :
    TurnPassReach .knight s s' := by
  have k3 : ∀ (d₁ d₂ d₃ : Dir4D),
      d₁ ∈ knightJumps4D → d₂ ∈ knightJumps4D → d₃ ∈ knightJumps4D →
      d₁.2.2.1 ≤ 0 → d₂.2.2.1 ≤ 0 → d₃.2.2.1 ≤ 0 →
      ∀ p : SquareCoord, TurnPassReach .knight p
        (p.1 + d₁.1 + d₂.1 + d₃.1,
         p.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
         p.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
         p.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
    intro d₁ d₂ d₃ h1 h2 h3 ht1 ht2 ht3 p
    have m1 : Dynamic5DMove .knight p (stepCoord p d₁ 1) :=
      ⟨⟨d₁, h1, rfl⟩, by unfold stepCoord; simp; omega⟩
    have m2 : Dynamic5DMove .knight (stepCoord p d₁ 1) (stepCoord (stepCoord p d₁ 1) d₂ 1) :=
      ⟨⟨d₂, h2, rfl⟩, by unfold stepCoord; simp; omega⟩
    have m3 : Dynamic5DMove .knight (stepCoord (stepCoord p d₁ 1) d₂ 1)
        (stepCoord (stepCoord (stepCoord p d₁ 1) d₂ 1) d₃ 1) :=
      ⟨⟨d₃, h3, rfl⟩, by unfold stepCoord; simp; omega⟩
    have heq : stepCoord (stepCoord (stepCoord p d₁ 1) d₂ 1) d₃ 1 =
        (p.1 + d₁.1 + d₂.1 + d₃.1,
         p.2.1 + d₁.2.1 + d₂.2.1 + d₃.2.1,
         p.2.2.1 + d₁.2.2.1 + d₂.2.2.1 + d₃.2.2.1,
         p.2.2.2 + d₁.2.2.2 + d₂.2.2.2 + d₃.2.2.2) := by
      unfold stepCoord; simp [Int.add_assoc]
    rw [← heq]
    exact .move m1 (.move m2 (.move m3 (.refl _)))
  have ux_pos : ∀ p : SquareCoord, TurnPassReach .knight p (p.1 + 1, p.2.1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := k3 (2, 1, 0, 0) (-2, 1, 0, 0) (1, -2, 0, 0)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + 2 + -2 + 1, p.2.1 + 1 + 1 + -2, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + 0 + 0 + 0) =
               (p.1 + 1, p.2.1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have ux_neg : ∀ p : SquareCoord, TurnPassReach .knight p (p.1 - 1, p.2.1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := k3 (-2, 1, 0, 0) (2, 1, 0, 0) (-1, -2, 0, 0)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + -2 + 2 + -1, p.2.1 + 1 + 1 + -2, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + 0 + 0 + 0) =
               (p.1 - 1, p.2.1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have uy_pos : ∀ p : SquareCoord, TurnPassReach .knight p (p.1, p.2.1 + 1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := k3 (1, 2, 0, 0) (1, -2, 0, 0) (-2, 1, 0, 0)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + 1 + 1 + -2, p.2.1 + 2 + -2 + 1, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + 0 + 0 + 0) =
               (p.1, p.2.1 + 1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have uy_neg : ∀ p : SquareCoord, TurnPassReach .knight p (p.1, p.2.1 - 1, p.2.2.1, p.2.2.2) := by
    intro p
    have h := k3 (1, -2, 0, 0) (1, 2, 0, 0) (-2, -1, 0, 0)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + 1 + 1 + -2, p.2.1 + -2 + 2 + -1, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + 0 + 0 + 0) =
               (p.1, p.2.1 - 1, p.2.2.1, p.2.2.2) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have ul_pos : ∀ p : SquareCoord, TurnPassReach .knight p (p.1, p.2.1, p.2.2.1, p.2.2.2 + 1) := by
    intro p
    have h := k3 (1, 0, 0, 2) (1, 0, 0, -2) (-2, 0, 0, 1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + 1 + 1 + -2, p.2.1 + 0 + 0 + 0, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + 2 + -2 + 1) =
               (p.1, p.2.1, p.2.2.1, p.2.2.2 + 1) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have ul_neg : ∀ p : SquareCoord, TurnPassReach .knight p (p.1, p.2.1, p.2.2.1, p.2.2.2 - 1) := by
    intro p
    have h := k3 (1, 0, 0, -2) (1, 0, 0, 2) (-2, 0, 0, -1)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) p
    have heq : (p.1 + 1 + 1 + -2, p.2.1 + 0 + 0 + 0, p.2.2.1 + 0 + 0 + 0, p.2.2.2 + -2 + 2 + -1) =
               (p.1, p.2.1, p.2.2.1, p.2.2.2 - 1) := by
      simp only [Prod.mk.injEq]; omega
    rwa [heq] at h
  have ut_neg : ∀ p : SquareCoord, TurnPassReach .knight p (p.1, p.2.1, p.2.2.1 - 1, p.2.2.2) := by
    intro p
    have m : Dynamic5DMove .knight p (p.1 + 2, p.2.1, p.2.2.1 - 1, p.2.2.2) := by
      refine ⟨⟨(2, 0, -1, 0), by decide, ?_⟩, by simp; omega⟩
      unfold stepCoord; simp [Int.sub_eq_add_neg]
    have h1 := ux_neg (p.1 + 2, p.2.1, p.2.2.1 - 1, p.2.2.2)
    have h2 := ux_neg (p.1 + 1, p.2.1, p.2.2.1 - 1, p.2.2.2)
    have e1 : (p.1 + 2 - 1, p.2.1, p.2.2.1 - 1, p.2.2.2) =
              (p.1 + 1, p.2.1, p.2.2.1 - 1, p.2.2.2) :=
      Prod.ext (by omega) rfl
    have e2 : (p.1 + 1 - 1, p.2.1, p.2.2.1 - 1, p.2.2.2) =
              (p.1, p.2.1, p.2.2.1 - 1, p.2.2.2) := by
      simp
    rw [e1] at h1; rw [e2] at h2
    exact .move m (h1.trans h2)
  have hx := reach_int_axis (R := TurnPassReach .knight) .refl TurnPassReach.trans
    (fun z => (z, s.2.1, s.2.2.1, s.2.2.2)) (fun z => ux_pos _) (fun z => ux_neg _) s.1 s'.1
  have hy := reach_int_axis (R := TurnPassReach .knight) .refl TurnPassReach.trans
    (fun z => (s'.1, z, s.2.2.1, s.2.2.2)) (fun z => uy_pos _) (fun z => uy_neg _) s.2.1 s'.2.1
  have ht := reach_int_axis (R := TurnPassReach .knight) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, z, s.2.2.2)) (fun _ => .pass rfl (.refl _)) (fun z => ut_neg _) s.2.2.1 s'.2.2.1
  have hl := reach_int_axis (R := TurnPassReach .knight) .refl TurnPassReach.trans
    (fun z => (s'.1, s'.2.1, s'.2.2.1, z)) (fun z => ul_pos _) (fun z => ul_neg _) s.2.2.2 s'.2.2.2
  exact hx.trans (hy.trans (ht.trans hl))

end FiveDChess
