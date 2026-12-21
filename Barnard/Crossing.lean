module

public import Barnard.Region

@[expose] public section

namespace Barnard

set_option maxRecDepth 20000
set_option maxHeartbeats 20000000

/-- At rates 0.71 and 0.29 the pooled rule gains over 7.67 percentage points. -/
theorem otherDirection :
    10000 * secondAlt (fisher 42 10000) + 767 * 100 ^ 84 <
    10000 * secondAlt (exactPooled 42 10000) := by
  have h : secondAlt strict42 ≤ secondAlt (exactPooled 42 10000) := by
    apply weigh_mono
    exact fun _ _ hx hy => (region42 hx hy).mpr
  refine Nat.lt_of_lt_of_le ?_ (Nat.mul_le_mul_left 10000 h)
  decide +kernel

theorem crossing42 :
    (100000000 * alt (exactPooled 42 10000) + 12561124 * base <
      100000000 * alt (fisher 42 10000)) ∧
    (10000 * secondAlt (fisher 42 10000) + 767 * 100 ^ 84 <
      10000 * secondAlt (exactPooled 42 10000)) :=
  ⟨reversal, otherDirection⟩

/-- The Fisher-only tables and the lower edge of the pooled-only region. -/
theorem disagreements42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    ((fisher 42 10000 x y = true ∧ exactPooled 42 10000 x y = false) ↔
      (x, y) ∈ [(13, 0), (0, 13), (29, 42), (42, 29)]) ∧
    (exactPooled 42 10000 x y = true → fisher 42 10000 x y = false → 3 ≤ y) := by
  have h : checkBelow (fun i => checkBelow (fun j =>
      decide (((fisher 42 10000 i j = true ∧ strict42 i j = false) ↔
        (i, j) ∈ [(13, 0), (0, 13), (29, 42), (42, 29)]) ∧
        (strict42 i j = true → fisher 42 10000 i j = false → 3 ≤ j))) 43) 43 = true := by
    decide +kernel
  have eq : exactPooled 42 10000 x y = strict42 x y := by
    exact Bool.eq_iff_iff.mpr (region42 hx hy)
  rw [eq]
  exact of_decide_eq_true (checked (checked h x (Nat.lt_succ_of_le hx)) y (Nat.lt_succ_of_le hy))

end Barnard
