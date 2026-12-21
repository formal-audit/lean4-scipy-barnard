module

public import Barnard.Defs

@[expose] public section

namespace Barnard

theorem total_mono {n : Nat} {f g : Nat → Nat}
    (h : ∀ i, i < n → f i ≤ g i) : total f n ≤ total g n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    exact Nat.add_le_add (ih (fun i hi => h i (Nat.lt_succ_of_lt hi))) (h n (Nat.lt_succ_self _))

theorem rect_mono {m n : Nat} {f g : Nat → Nat → Nat}
    (h : ∀ x y, x ≤ m → y ≤ n → f x y ≤ g x y) : rect m n f ≤ rect m n g :=
  total_mono (fun x hx => total_mono (fun y hy =>
    h x y (Nat.le_of_lt_succ hx) (Nat.le_of_lt_succ hy)))

theorem weigh_mono {m n : Nat} {r s : Rule} (w : Nat → Nat → Nat)
    (h : ∀ x y, x ≤ m → y ≤ n → r x y = true → s x y = true) :
    weigh m n w r ≤ weigh m n w s := by
  apply rect_mono
  intro x y hx hy
  cases e : r x y with
  | false => simp
  | true => simp [h x y hx hy e]

/-- Pointwise threshold exclusion by a single rational null witness. -/
theorem exclude {n k a b i j : Nat} {r : Rule} (hc : Calibrated n k r)
    (hb : 0 < b) (ha : a ≤ b)
    (hw : b ^ n * b ^ n < k * power n n a b a b (tail n i j))
    (x y : Nat) (hx : x ≤ n) (hy : y ≤ n) (hr : r x y = true) :
    num i j * den n x y < num x y * den n i j := by
  apply Nat.lt_of_not_ge
  intro h
  have hsub : power n n a b a b (tail n i j) ≤ power n n a b a b (tail n x y) := by
    apply weigh_mono
    intro u v _ _ hh
    simp only [tail, decide_eq_true_eq] at hh ⊢
    have hpos : 0 < den n i j := Nat.lt_of_lt_of_le (by decide : 0 < 1) (Nat.le_max_left _ _)
    apply Nat.le_of_mul_le_mul_left _ hpos
    calc
      _ = num x y * den n i j * den n u v := by ac_rfl
      _ ≤ num i j * den n x y * den n u v := Nat.mul_le_mul_right _ h
      _ = num i j * den n u v * den n x y := by ac_rfl
      _ ≤ num u v * den n i j * den n x y := Nat.mul_le_mul_right _ hh
      _ = _ := by ac_rfl
  exact Nat.not_le_of_gt hw (Nat.le_trans (Nat.mul_le_mul_left k hsub) (hc x y hx hy hr a b hb ha))

end Barnard
