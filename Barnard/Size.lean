import Barnard.Model

namespace Barnard

theorem longer (f : Nat → Nat) {n m : Nat} (h : n ≤ m) :
    total f n ≤ total f m := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (Nat.le_add_right _ _)

theorem extend (w : Nat → Nat → Nat) (r : Rule)
    {m n i j : Nat} (hi : i ≤ m) (hj : j ≤ n) :
    weigh i j w r ≤ weigh m n w r := by
  unfold weigh rect
  refine Nat.le_trans ?_ (longer _ (Nat.succ_le_succ hi))
  exact total_mono (fun _ _ => longer _ (Nat.succ_le_succ hj))

def six : Rule := fun x y => decide (y < x)
def five : Rule := fun x y => decide (y < x ∧ (x ≠ 2 ∨ y ≠ 1))
def nullWeight (m n b x y : Nat) := bin m 1 b x * bin n 1 b y

/-- Any implementation rejecting at least these outcomes pays their mass. -/
theorem subsetSize {m n b k d : Nat} {r event : Rule}
    (hm : 3 ≤ m) (hn : 2 ≤ n)
    (hw : k * b^(m+n) < d * weigh 3 2 (nullWeight m n b) event)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → event x y = true → r x y = true) :
    k * b^(m+n) < d * power m n 1 b 1 b r :=
  Nat.lt_of_lt_of_le hw (Nat.mul_le_mul_left _ (Nat.le_trans
    (weigh_mono _ hr) (extend _ _ hm hn)))

set_option maxRecDepth 20000
set_option exponentiation.threshold 2048
set_option maxHeartbeats 20000000

theorem sizeFivePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → six x y = true → r x y = true) :
    9183 * 175^250 < 100000 * power 50 200 1 175 1 175 r := by
  apply subsetSize (m := 50) (n := 200) (b := 175) (by decide) (by decide) _ hr
  decide +kernel

theorem sizeOnePercent (r : Rule)
    (hr : ∀ x y, x ≤ 3 → y ≤ 2 → five x y = true → r x y = true) :
    5118 * 1024^1024 < 100000 * power 133 891 1 1024 1 1024 r := by
  apply subsetSize (m := 133) (n := 891) (b := 1024) (by decide) (by decide) _ hr
  decide +kernel

theorem singleTable {m n b k d : Nat} {r : Rule}
    (hm : 1 ≤ m) (hr : r 1 0 = true)
    (hw : k * b^(m+n) < d * nullWeight m n b 1 0) :
    k * b^(m+n) < d * power m n 1 b 1 b r := by
  refine Nat.lt_of_lt_of_le hw (Nat.mul_le_mul_left _ (Nat.le_trans ?_
    (extend (nullWeight m n b) r hm (Nat.zero_le n))))
  simp only [weigh, rect, total, hr, if_true, Nat.zero_add]
  exact Nat.le_add_left _ _

theorem firstTable50 (r : Rule) (hr : r 1 0 = true) :
    7372 * 250^250 < 100000 * power 50 200 1 250 1 250 r := by
  apply singleTable (m := 50) (n := 200) (b := 250) (by decide) hr
  decide +kernel

theorem firstTable133 (r : Rule) (hr : r 1 0 = true) :
    477 * 1024^1024 < 10000 * power 133 891 1 1024 1 1024 r := by
  apply singleTable (m := 133) (n := 891) (b := 1024) (by decide) hr
  decide +kernel

#print axioms firstTable50
#print axioms firstTable133
#print axioms sizeFivePercent
#print axioms sizeOnePercent
end Barnard
