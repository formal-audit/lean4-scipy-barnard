import Barnard.Power

namespace Barnard
open scoped Classical

/-- Maximal calibrated decision rule using all rational nulls. -/
noncomputable def exactPooled (n k : Nat) : Rule := fun x y =>
  decide (∀ a b : Nat, 0 < b → a ≤ b →
    k * power n n a b a b (tail n x y) ≤ b^n * b^n)

theorem exactCalibrated (n k : Nat) : Calibrated n k (exactPooled n k) := by
  intro x y _ _ hr
  unfold exactPooled at hr
  exact of_decide_eq_true hr

theorem reversal :
    100000000 * alt (exactPooled 42 10000) + 12561124 * base < 100000000 * alt (fisher 42 10000) :=
  balanced_power_gap _ (exactCalibrated _ _)

set_option maxRecDepth 20000
set_option maxHeartbeats 20000000

theorem alt_normalized : alt (fun _ _ => true) = base := by decide +kernel

#print axioms reversal
#print axioms alt_normalized
end Barnard
