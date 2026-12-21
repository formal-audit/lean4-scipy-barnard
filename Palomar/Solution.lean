module

public import Barnard

public section

namespace BarnardChallenge

open Barnard

set_option exponentiation.threshold 2048

theorem edge42 (r : Rule) (h : Calibrated 42 10000 r) :
    fisher 42 10000 13 0 = true ∧ r 13 0 = false :=
  ⟨fish13, excludes13 h⟩

theorem cutoff42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    exactPooled 42 10000 x y = true ↔
      9 * ((x + y) * (84 - (x + y))) < 49 * (sep x y) ^ 2 :=
  Barnard.cutoff42 hx hy

theorem disagreements42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    ((fisher 42 10000 x y = true ∧ exactPooled 42 10000 x y = false) ↔
      (x, y) ∈ [(13, 0), (0, 13), (29, 42), (42, 29)]) ∧
    (exactPooled 42 10000 x y = true → fisher 42 10000 x y = false → 3 ≤ y) :=
  Barnard.disagreements42 hx hy

theorem alt_normalized : alt (fun _ _ => true) = base :=
  Barnard.alt_normalized

theorem balanced_power_gap (r : Rule) (h : Calibrated 42 10000 r) :
    100000000 * alt r + 12561124 * base < 100000000 * alt (fisher 42 10000) :=
  Barnard.balanced_power_gap r h

theorem exactGain42 :
    alt (exactPooled 42 10000) + exactGapNum = alt (fisher 42 10000) :=
  Barnard.exactGain42

theorem crossing42 :
    (100000000 * alt (exactPooled 42 10000) + 12561124 * base <
      100000000 * alt (fisher 42 10000)) ∧
    (10000 * secondAlt (fisher 42 10000) + 767 * 100 ^ 84 <
      10000 * secondAlt (exactPooled 42 10000)) :=
  Barnard.crossing42

theorem firstTable50 (r : Rule) (hr : r 1 0 = true) :
    7372 * 250 ^ 250 < 100000 * power 50 200 1 250 1 250 r :=
  Barnard.firstTable50 r hr

theorem sizeFivePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → six x y = true → r x y = true) :
    9183 * 175 ^ 250 < 100000 * power 50 200 1 175 1 175 r :=
  Barnard.sizeFivePercent r hr

theorem firstTable133 (r : Rule) (hr : r 1 0 = true) :
    477 * 1024 ^ 1024 < 10000 * power 133 891 1 1024 1 1024 r :=
  Barnard.firstTable133 r hr

theorem sizeOnePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → five x y = true → r x y = true) :
    5118 * 1024 ^ 1024 < 100000 * power 133 891 1 1024 1 1024 r :=
  Barnard.sizeOnePercent r hr

end BarnardChallenge
