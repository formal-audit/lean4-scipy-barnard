import Std

/-!
Finite two-sample experiments. All probabilities are natural-number weights
over a specified common denominator. No floating point computations.
-/
namespace Barnard

def fact : Nat → Nat
  | 0 => 1
  | n+1 => (n+1) * fact n

/-- Binomial coefficient via the factorial quotient, zero off its support. -/
def choose (n k : Nat) : Nat :=
  if k ≤ n then fact n / (fact k * fact (n-k)) else 0

/-- Indexed sum over 0, ..., n-1. -/
def total (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => total f n + f n

theorem total_mono {n : Nat} {f g : Nat → Nat}
    (h : ∀ i, i < n → f i ≤ g i) : total f n ≤ total g n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    exact Nat.add_le_add (ih (fun i hi => h i (Nat.lt_succ_of_lt hi))) (h n (Nat.lt_succ_self _))

def rect (m n : Nat) (f : Nat → Nat → Nat) :=
  total (fun x => total (f x) (n+1)) (m+1)

theorem rect_mono {m n : Nat} {f g : Nat → Nat → Nat}
    (h : ∀ x y, x ≤ m → y ≤ n → f x y ≤ g x y) : rect m n f ≤ rect m n g :=
  total_mono (fun x hx => total_mono (fun y hy =>
    h x y (Nat.le_of_lt_succ hx) (Nat.le_of_lt_succ hy)))

abbrev Rule := Nat → Nat → Bool

def weigh (m n : Nat) (w : Nat → Nat → Nat) (r : Rule) : Nat :=
  rect m n (fun x y => if r x y then w x y else 0)

theorem weigh_mono {m n : Nat} {r s : Rule} (w : Nat → Nat → Nat)
    (h : ∀ x y, x ≤ m → y ≤ n → r x y = true → s x y = true) :
    weigh m n w r ≤ weigh m n w s := by
  apply rect_mono
  intro x y hx hy
  cases e : r x y with
  | false => simp
  | true => simp [h x y hx hy e]

/-- Success probability a/b. The implicit denominator is b^n. -/
def bin (n a b x : Nat) := choose n x * a^x * (b-a)^(n-x)

def power (m n a b c d : Nat) (r : Rule) :=
  weigh m n (fun x y => bin m a b x * bin n c d y) r

def sep (x y : Nat) := (x-y) + (y-x)

/-- Equal sample sizes. The squared pooled score is 2n times num/den. -/
def num (x y : Nat) := (sep x y)^2
def den (n x y : Nat) := max 1 ((x+y)*(2*n-(x+y)))

def tail (n x y : Nat) : Rule := fun i j =>
  decide (num x y * den n i j ≤ num i j * den n x y)

/-- Probability-ordering conditional tail at total s in the balanced model. -/
def conditional (n x y : Nat) :=
  let s := x+y
  let key := choose n x * choose n y
  total (fun i =>
    let mass := choose n i * choose n (s-i)
    if i ≤ s ∧ mass ≤ key then mass else 0) (n+1)

def fisher (n k : Nat) : Rule := fun x y =>
  decide (k * conditional n x y ≤ choose (2*n) (x+y))

/-- At level 1/k, exact pooled Barnard rejection requires this bound at
every rational common success rate a/b. Polynomials are continuous, so
rational rates suffice. The finite proof only needs the rate 1/2. -/
def Calibrated (n k : Nat) (r : Rule) : Prop :=
  ∀ x y, x ≤ n → y ≤ n → r x y = true →
    ∀ a b : Nat, 0 < b → a ≤ b →
      k * power n n a b a b (tail n x y) ≤ b^n * b^n

/-- Pointwise threshold exclusion by a single rational null witness. -/
theorem exclude {n k a b i j : Nat} {r : Rule} (hc : Calibrated n k r)
    (hb : 0 < b) (ha : a ≤ b)
    (hw : b^n * b^n < k * power n n a b a b (tail n i j))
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
