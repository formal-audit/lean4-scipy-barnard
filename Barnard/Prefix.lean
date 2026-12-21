module

public import Barnard.Model

@[expose] public section

namespace Barnard

def pre (f : Nat → Nat) (k : Nat) := total f (k + 1)
def dropW (w : Nat → Nat) (i : Nat) := w i - w (i + 1)
def dot (f w : Nat → Nat) (n : Nat) := total (fun i => f i * w i) n

theorem parts (f w : Nat → Nat) (N : Nat)
    (h : ∀ i, i < N → w (i + 1) ≤ w i) :
    dot f w (N + 1) = dot (pre f) (dropW w) N + pre f N * w N := by
  induction N with
  | zero => simp [pre, dot, total]
  | succ n ih =>
    have hd : dropW w n + w (n + 1) = w n := Nat.sub_add_cancel (h n (Nat.lt_succ_self _))
    have hp : pre f (n + 1) = pre f n + f (n + 1) := rfl
    change dot f w (n + 1) + _ = dot (pre f) (dropW w) n + pre f n * dropW w n + _
    have he := congrArg (fun x => pre f n * x) hd
    change pre f n * (dropW w n + w (n + 1)) = pre f n * w n at he
    rw [Nat.mul_add] at he
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), hp, Nat.add_mul]
    rw [← he]
    simp only [Nat.add_assoc]

/-- An extra endpoint condition on the first prefix is required for
arbitrary convex weights with nonzero final weight. -/
theorem twice {f g w : Nat → Nat} {N : Nat}
    (first : pre f N ≤ pre g N)
    (second : ∀ i, i < N → pre (pre f) i ≤ pre (pre g) i)
    (dec : ∀ i, i < N → w (i + 1) ≤ w i)
    (conv : ∀ i, i + 1 < N → dropW w (i + 1) ≤ dropW w i) :
    dot f w (N + 1) ≤ dot g w (N + 1) := by
  rw [parts f w N dec, parts g w N dec]
  apply Nat.add_le_add _ (Nat.mul_le_mul_right _ first)
  cases N with
  | zero => exact Nat.le_refl 0
  | succ n =>
    have hh : ∀ i, i < n → dropW w (i + 1) ≤ dropW w i :=
      fun i hi => conv i (Nat.succ_lt_succ hi)
    rw [parts (pre f) (dropW w) n hh, parts (pre g) (dropW w) n hh]
    exact Nat.add_le_add
      (total_mono (fun i hi => Nat.mul_le_mul_right _ (second i (Nat.lt_succ_of_lt hi))))
      (Nat.mul_le_mul_right _ (second _ (Nat.lt_succ_self _)))

def geo (N a b i : Nat) := a ^ i * b ^ (N - i)

theorem geo_step {N i : Nat} (a b : Nat) (hi : i < N) :
    geo N a b i = geo (N - 1) a b i * b ∧
    geo N a b (i + 1) = geo (N - 1) a b i * a := by
  unfold geo
  constructor
  · rw [show N - i = N - 1 - i + 1 by omega, Nat.pow_succ, Nat.mul_assoc]
  · rw [show N - (i + 1) = N - 1 - i by omega, Nat.pow_succ]
    ac_rfl

theorem geo_dec {a b N i : Nat} (hab : a ≤ b) (hi : i < N) :
    geo N a b (i + 1) ≤ geo N a b i := by
  rw [(geo_step a b hi).2, (geo_step a b hi).1]
  exact Nat.mul_le_mul_left _ hab

theorem geo_drop {a b N i : Nat} (hi : i < N) :
    dropW (geo N a b) i = geo (N - 1) a b i * (b - a) := by
  unfold dropW
  rw [(geo_step a b hi).2, (geo_step a b hi).1, Nat.mul_sub]

theorem geo_conv {a b N i : Nat} (hab : a ≤ b) (hi : i + 1 < N) :
    dropW (geo N a b) (i + 1) ≤ dropW (geo N a b) i := by
  rw [geo_drop hi, geo_drop (Nat.lt_of_succ_lt hi)]
  exact Nat.mul_le_mul_right _ (geo_dec hab (by omega))

end Barnard
