module

public import Barnard.Binomial
public import Barnard.Exact
public import Barnard.Size

@[expose] public section

namespace Barnard

open scoped Classical

theorem total_add (f g : Nat → Nat) (n : Nat) :
    total (fun i => f i + g i) n = total f n + total g n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [total, ih]
    ac_rfl

theorem total_flip (f : Nat → Nat → Nat) (m n : Nat) :
    total (fun i => total (f i) n) m = total (fun j => total (fun i => f i j) m) n := by
  induction m with
  | zero =>
    simp only [total]
    induction n with
    | zero => rfl
    | succ n ih => simp only [total, Nat.add_zero, ← ih]
  | succ m ih =>
    change total (fun i => total (f i) n) m + total (f m) n =
      total (fun j => total (fun i => f i j) m + f m j) n
    rw [ih, total_add]

theorem shifted (f : Nat → Nat) (m n : Nat) :
    total (fun j => f (m + j)) n ≤ total f (m + n) := by
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [Nat.add_succ]
    exact Nat.add_le_add_right ih _

def term (s x : Nat) := if x ≤ s ∧ strict42 x (s - x) then
  choose 42 x * choose 42 (s - x) else 0

theorem cell {x y : Nat} (a b : Nat) (hx : x ≤ 42) (hy : y ≤ 42) :
    10000 * (if strict42 x y then bin 42 a b x * bin 42 a b y else 0) =
    10000 * term (x + y) x * geo 84 a (b - a) (x + y) := by
  simp only [term, Nat.le_add_right, Nat.add_sub_cancel_left, true_and]
  split
  · simp only [bin, geo, Nat.pow_add, show 84 - (x + y) = (42 - x) + (42 - y) by omega]
    ac_rfl
  · simp

theorem toDiagonal (a b : Nat) :
    10000 * power 42 42 a b a b strict42 ≤
    dot (fun i => 10000 * cnt i) (geo 84 a (b - a)) 85 := by
  let f := fun x s => 10000 * term s x * geo 84 a (b - a) s
  apply Nat.le_trans (m := total (fun x => total (f x) 85) 43)
  · unfold power weigh rect
    rw [total_scale]
    apply total_mono
    intro x hx
    rw [total_scale]
    refine Nat.le_trans ?_ (Nat.le_trans (shifted (f x) x 43) (longer _ (by omega)))
    apply total_mono
    intro y hy
    exact Nat.le_of_eq (cell a b (by omega) (by omega))
  · rw [total_flip]
    apply total_mono
    intro i hi
    change _ ≤ 10000 * cnt i * geo 84 a (b - a) i
    rw [(coeffs i hi).1, Nat.mul_comm _ (geo _ _ _ _)]
    unfold diag42
    simp only [total_scale]
    apply total_mono
    intro x _
    unfold f term
    exact Nat.le_of_eq (by ac_rfl)

theorem arbitraryBound (a b : Nat) :
    dot (fun i => 10000 * cnt i) (geo 84 a b) 85 ≤ (a + b) ^ 84 := by
  rcases Nat.le_total a b with h|h
  · exact Nat.le_trans (diagBound h) (Nat.le_of_eq (fullMass a b))
  · rw [Nat.add_comm a b]
    refine Nat.le_trans ?_ (Nat.le_trans (diagBound h) (Nat.le_of_eq (fullMass b a)))
    unfold dot
    rw [total_reverse 84]
    apply total_mono
    intro i hi
    simp only [geo, ← (coeffs i hi).2.2.1, show 84 - (84 - i) = i by omega]
    exact Nat.le_of_eq (by ac_rfl)

theorem valid42 {a b : Nat} (hab : a ≤ b) :
    10000 * power 42 42 a b a b strict42 ≤ b ^ 42 * b ^ 42 := by
  have h := Nat.le_trans (toDiagonal a b) (arbitraryBound a (b - a))
  rw [Nat.add_sub_of_le hab] at h
  rw [← Nat.pow_add]
  exact h

theorem region42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    exactPooled 42 10000 x y = true ↔ strict42 x y = true := by
  constructor
  · intro hr
    exact decide_eq_true (exclude (exactCalibrated _ _) (by decide) (by decide)
      nextWitness x y hx hy hr)
  · intro hs
    unfold exactPooled
    apply decide_eq_true
    intro a b _ hab
    apply Nat.le_trans _ (valid42 hab)
    apply Nat.mul_le_mul_left
    apply weigh_mono
    intro i j _ _ hu
    simp only [strict42, tail, decide_eq_true_eq] at hs hu ⊢
    have hd : 0 < den 42 i j := Nat.lt_of_lt_of_le (by decide : 0 < 1) (Nat.le_max_left _ _)
    apply Nat.lt_of_mul_lt_mul_left (a := den 42 x y)
    calc
      _ = num 30 12 * den 42 x y * den 42 i j := by ac_rfl
      _ < num x y * den 42 30 12 * den 42 i j := Nat.mul_lt_mul_of_pos_right hs hd
      _ = num x y * den 42 i j * den 42 30 12 := by ac_rfl
      _ ≤ num i j * den 42 x y * den 42 30 12 := Nat.mul_le_mul_right _ hu
      _ = _ := by ac_rfl

/-- Strict pooled cutoff in terms of the success counts and their sum. -/
theorem cutoff42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    exactPooled 42 10000 x y = true ↔
      9 * ((x + y) * (84 - (x + y))) < 49 * (sep x y) ^ 2 := by
  rw [region42 hx hy, strict42, decide_eq_true_eq]
  change 324 * max 1 ((x + y) * (84 - (x + y))) < (sep x y) ^ 2 * 1764 ↔ _
  generalize (x + y) * (84 - (x + y)) = s
  omega

theorem exactMass42 : alt (exactPooled 42 10000) = alt strict42 := by
  apply Nat.le_antisymm
  · apply weigh_mono
    exact fun _ _ hx hy => (region42 hx hy).mp
  · apply weigh_mono
    exact fun _ _ hx hy => (region42 hx hy).mpr

set_option maxRecDepth 20000
set_option maxHeartbeats 20000000

/-- Exact advantage in units of 10 ^ (-168). -/
theorem exactGain42 :
    alt (exactPooled 42 10000) + exactGapNum = alt (fisher 42 10000) := by
  rw [exactMass42]
  decide +kernel

end Barnard
