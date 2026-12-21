import Barnard.Region
namespace Barnard

set_option maxRecDepth 20000
set_option maxHeartbeats 20000000

def secondAlt (r : Rule) := power 42 42 71 100 29 100 r

/-- Same two tests at the same level, different rates. The power ordering
now favors the exact pooled rule by more than 7.67 percentage points. -/
theorem otherDirection :
    10000 * secondAlt (fisher 42 10000) + 767 * 100^84 <
    10000 * secondAlt (exactPooled 42 10000) := by
  have h : secondAlt strict42 ≤ secondAlt (exactPooled 42 10000) := by
    apply weigh_mono
    exact fun _ _ hx hy => (region42 hx hy).mpr
  refine Nat.lt_of_lt_of_le ?_ (Nat.mul_le_mul_left 10000 h)
  decide +kernel

theorem crossing42 :
    (100000000 * alt (exactPooled 42 10000) + 12561124 * base <
      100000000 * alt (fisher 42 10000)) ∧
    (10000 * secondAlt (fisher 42 10000) + 767 * 100^84 <
      10000 * secondAlt (exactPooled 42 10000)) :=
  ⟨reversal, otherDirection⟩

#print axioms crossing42
end Barnard
