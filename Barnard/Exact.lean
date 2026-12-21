module

public import Barnard.Power

@[expose] public section

namespace Barnard

open scoped Classical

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

end Barnard
