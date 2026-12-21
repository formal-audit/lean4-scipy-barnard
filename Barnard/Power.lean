import Barnard.Model

namespace Barnard

set_option maxRecDepth 20000
set_option maxHeartbeats 20000000

/-- Denominator for independent rates 3/10 and 1/1000 with 42 trials each. -/
def base := 10^42 * 1000^42
def alt (r : Rule) := power 42 42 3 10 1 1000 r
def envelope : Rule := fun x y =>
  decide (num 13 0 * den 42 x y < num x y * den 42 13 0)

theorem fish13 : fisher 42 10000 13 0 = true := by decide +kernel

theorem halfNull :
    2^42 * 2^42 < 10000 * power 42 42 1 2 1 2 (tail 42 13 0) := by
  decide +kernel

theorem excludes13 {r : Rule} (h : Calibrated 42 10000 r) :
    r 13 0 = false := by
  cases he : r 13 0 with
  | false => rfl
  | true =>
    exact False.elim ((Nat.lt_irrefl _) (exclude h (by decide) (by decide) halfNull
      13 0 (by decide) (by decide) he))

theorem envelopeBound : 100000000 * alt envelope < 36462939 * base := by decide +kernel

theorem fisherBound : 49024063 * base < 100000000 * alt (fisher 42 10000) := by decide +kernel

/-- Power advantage strictly greater than 12.561124 percentage points. -/
theorem balanced_power_gap (r : Rule) (h : Calibrated 42 10000 r) :
    100000000 * alt r + 12561124 * base < 100000000 * alt (fisher 42 10000) := by
  have hs : alt r ≤ alt envelope := by
    apply weigh_mono
    intro x y hx hy hr
    exact decide_eq_true (exclude h (by decide) (by decide) halfNull x y hx hy hr)
  have ht := Nat.lt_of_le_of_lt (Nat.mul_le_mul_left 100000000 hs) envelopeBound
  have hF := fisherBound
  omega

#print axioms balanced_power_gap
end Barnard
