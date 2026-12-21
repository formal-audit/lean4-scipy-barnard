module

public import Std

/-! Finite binomial experiments with rational rates and integer weights. -/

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
