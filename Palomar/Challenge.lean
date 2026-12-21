module

public import Std

/-!
# Power reversals for Fisher's exact test and pooled Barnard testing

For independent binomial counts x and y, a rule returns true on rejection.
The balanced comparisons use 42 trials per group and level 1/10000.
Fisher conditions on x + y and includes outcomes of equal or smaller mass.
The pooled rule includes all ties in the absolute score tail. Its score is
zero at the all-failure and all-success tables. Calibration checks the
whole tail at every rational common rate, including both endpoints.
Continuity of the null polynomial extends the interpretation to real rates.

Power is an integer numerator. The denominators at the crossing are
10^168 for (0.30, 0.001) and 100^84 for (0.71, 0.29). The size bounds
hold for any rule containing the specified outcomes. The behavior of
a numerical implementation is an empirical premise.
-/

@[expose] public section

namespace Barnard

open scoped Classical

def fact : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fact n

/-- Binomial coefficient via the factorial quotient, zero off its support. -/
def choose (n k : Nat) : Nat :=
  if k ≤ n then fact n / (fact k * fact (n - k)) else 0

/-- Indexed sum over 0, ..., n - 1. -/
def total (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => total f n + f n

def rect (m n : Nat) (f : Nat → Nat → Nat) :=
  total (fun x => total (f x) (n + 1)) (m + 1)

abbrev Rule := Nat → Nat → Bool

def weigh (m n : Nat) (w : Nat → Nat → Nat) (r : Rule) : Nat :=
  rect m n (fun x y => if r x y then w x y else 0)

/-- Success probability a/b. The implicit denominator is b ^ n. -/
def bin (n a b x : Nat) := choose n x * a ^ x * (b - a) ^ (n - x)

/-- Rejection probability times the denominator b ^ m d ^ n at rates a/b and c/d. -/
def power (m n a b c d : Nat) (r : Rule) :=
  weigh m n (fun x y => bin m a b x * bin n c d y) r

def sep (x y : Nat) := (x - y) + (y - x)

/-- Equal sample sizes. The squared pooled score is 2n times num/den. -/
def num (x y : Nat) := (sep x y) ^ 2

/-- A denominator of one gives score zero at the degenerate totals. -/
def den (n x y : Nat) := max 1 ((x + y) * (2 * n - (x + y)))

def tail (n x y : Nat) : Rule := fun i j =>
  decide (num x y * den n i j ≤ num i j * den n x y)

/-- Conditional tail in probability order at total s in the balanced model. -/
def conditional (n x y : Nat) :=
  let s := x + y
  let key := choose n x * choose n y
  total (fun i =>
    let mass := choose n i * choose n (s - i)
    if i ≤ s ∧ mass ≤ key then mass else 0) (n + 1)

def fisher (n k : Nat) : Rule := fun x y =>
  decide (k * conditional n x y ≤ choose (2 * n) (x + y))

/-- At level 1/k, exact pooled Barnard rejection requires this bound at
every rational common success rate a/b. Polynomials are continuous, so
rational rates suffice. -/
def Calibrated (n k : Nat) (r : Rule) : Prop :=
  ∀ x y, x ≤ n → y ≤ n → r x y = true →
    ∀ a b : Nat, 0 < b → a ≤ b →
      k * power n n a b a b (tail n x y) ≤ b ^ n * b ^ n

/-- Denominator for independent rates 3/10 and 1/1000 with 42 trials each. -/
def base := 10 ^ 42 * 1000 ^ 42

def alt (r : Rule) := power 42 42 3 10 1 1000 r

/-- Maximal calibrated decision rule using all rational nulls. -/
noncomputable def exactPooled (n k : Nat) : Rule := fun x y =>
  decide (∀ a b : Nat, 0 < b → a ≤ b →
    k * power n n a b a b (tail n x y) ≤ b ^ n * b ^ n)

/-- Restricted to x ≤ 3 and y ≤ 2 in the size bounds. -/
def six : Rule := fun x y => decide (y < x)

/-- The same event excluding (2,1). -/
def five : Rule := fun x y => decide (y < x ∧ (x ≠ 2 ∨ y ≠ 1))

def secondAlt (r : Rule) := power 42 42 71 100 29 100 r

/-- Numerator of the power advantage with denominator 10 ^ 168. -/
def exactGapNum : Nat :=
  125611243056016612493176448909150226852385798483577323767709619777476551509069680657570809578770032882783277064751684900173327774451589243123620641376356628136258289592

end Barnard

namespace BarnardChallenge

open Barnard

set_option exponentiation.threshold 2048

/-- Fisher rejects (13,0). Every calibrated rule accepts it. -/
theorem edge42 (r : Rule) (h : Calibrated 42 10000 r) :
    fisher 42 10000 13 0 = true ∧ r 13 0 = false := by sorry

/-- The ideal pooled rule rejects exactly above the strict quadratic cutoff. -/
theorem cutoff42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    exactPooled 42 10000 x y = true ↔
      9 * ((x + y) * (84 - (x + y))) < 49 * (sep x y) ^ 2 := by sorry

/-- Fisher-only outcomes and a lower bound on the second count for a pooled-only rejection. -/
theorem disagreements42 {x y : Nat} (hx : x ≤ 42) (hy : y ≤ 42) :
    ((fisher 42 10000 x y = true ∧ exactPooled 42 10000 x y = false) ↔
      (x, y) ∈ [(13, 0), (0, 13), (29, 42), (42, 29)]) ∧
    (exactPooled 42 10000 x y = true → fisher 42 10000 x y = false → 3 ≤ y) := by sorry

/-- The total weight at (0.30, 0.001) is the denominator. -/
theorem alt_normalized : alt (fun _ _ => true) = base := by sorry

/-- Fisher gains over 12.561124 percentage points against every calibrated rule. -/
theorem balanced_power_gap (r : Rule) (h : Calibrated 42 10000 r) :
    100000000 * alt r + 12561124 * base < 100000000 * alt (fisher 42 10000) := by sorry

/-- Exact gain numerator at (0.30, 0.001). -/
theorem exactGain42 :
    alt (exactPooled 42 10000) + exactGapNum = alt (fisher 42 10000) := by sorry

/-- At (0.71, 0.29) the pooled rule leads by over 7.67 points at the same level. -/
theorem crossing42 :
    (100000000 * alt (exactPooled 42 10000) + 12561124 * base <
      100000000 * alt (fisher 42 10000)) ∧
    (10000 * secondAlt (fisher 42 10000) + 767 * 100 ^ 84 <
      10000 * secondAlt (exactPooled 42 10000)) := by sorry

/-- Rejecting (1,0) implies size above 7.372% at common rate 1/250. -/
theorem firstTable50 (r : Rule) (hr : r 1 0 = true) :
    7372 * 250 ^ 250 < 100000 * power 50 200 1 250 1 250 r := by sorry

/-- The specified rejections imply size above 9.183% at rate 1/175. -/
theorem sizeFivePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → six x y = true → r x y = true) :
    9183 * 175 ^ 250 < 100000 * power 50 200 1 175 1 175 r := by sorry

/-- Rejecting (1,0) implies size above 4.77% at common rate 1/1024. -/
theorem firstTable133 (r : Rule) (hr : r 1 0 = true) :
    477 * 1024 ^ 1024 < 10000 * power 133 891 1 1024 1 1024 r := by sorry

/-- The specified rejections imply size above 5.118% at rate 1/1024. -/
theorem sizeOnePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → five x y = true → r x y = true) :
    5118 * 1024 ^ 1024 < 100000 * power 133 891 1 1024 1 1024 r := by sorry

end BarnardChallenge
