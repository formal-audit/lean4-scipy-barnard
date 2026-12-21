module

public import Barnard.Cutoff

@[expose] public section

namespace Barnard

theorem total_congr {f g : Nat → Nat} {n : Nat} (h : ∀ i, i < n → f i = g i) :
    total f n = total g n :=
  Nat.le_antisymm (total_mono (fun i hi => Nat.le_of_eq (h i hi)))
    (total_mono (fun i hi => Nat.le_of_eq (h i hi).symm))

theorem total_scale (a n : Nat) (f : Nat → Nat) :
    a * total f n = total (fun i => a * f i) n := by
  induction n with
  | zero => simp [total]
  | succ n ih => rw [total, Nat.mul_add, ih]; rfl

theorem total_peel (n : Nat) (f : Nat → Nat) :
    total f (n + 1) = f 0 + total (fun i => f (i + 1)) n := by
  induction n with
  | zero => simp [total]
  | succ n ih => rw [total, ih, Nat.add_assoc]; rfl

theorem total_reverse (n : Nat) (f : Nat → Nat) :
    total f (n + 1) = total (fun i => f (n - i)) (n + 1) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [total, ih, total_peel (n + 1), Nat.add_comm, Nat.sub_zero]
    simp only [Nat.succ_sub_succ_eq_sub]

def bern (x y : Nat) : List Nat → Nat
  | [] => 0
  | u :: us => u * y ^ us.length + x * bern x y us

theorem bern_aux (x y n : Nat) (l : List Nat) (hl : l.length = n) :
    bern x y l = dot (fun i => l.getD i 0) (geo (n - 1) x y) n := by
  induction n generalizing l with
  | zero => simp [List.eq_nil_of_length_eq_zero hl, bern, dot, total]
  | succ n ih =>
    cases l with
    | nil => simp at hl
    | cons u us =>
      simp only [List.length_cons, Nat.succ.injEq] at hl
      rw [bern, ih us hl, hl]
      unfold dot
      rw [total_peel n, total_scale, Nat.succ_sub_one]
      congr 1
      · simp [List.getD, geo]
      · apply total_congr
        intro i _
        simp [List.getD, geo, Nat.pow_succ, show n - (i + 1) = n - 1 - i by omega]
        <;> ac_rfl

theorem bern_right (x y : Nat) (l : List Nat) :
    bern x y (l ++ [0]) = bern x y l * y := by
  induction l with
  | nil => simp [bern]
  | cons u us ih =>
    simp only [List.cons_append, bern, List.length_append, List.length_cons, List.length_nil,
      Nat.zero_add, Nat.pow_succ, ih, Nat.add_mul, Nat.mul_assoc]

theorem bern_add (x y : Nat) (l k : List Nat) (h : l.length = k.length) :
    bern x y (List.zipWith (· + ·) l k) = bern x y l + bern x y k := by
  induction l generalizing k with
  | nil => simp [List.eq_nil_of_length_eq_zero h.symm, bern]
  | cons u us ih =>
    cases k with
    | nil => simp at h
    | cons v vs =>
      simp only [List.length_cons, Nat.succ.injEq] at h
      simp only [List.zipWith_cons_cons, bern, List.length_zipWith, h, Nat.min_self, ih vs h,
        Nat.add_mul, Nat.mul_add]
      ac_rfl

def pascal : Nat → List Nat
  | 0 => [1]
  | n + 1 =>
    let row := pascal n
    List.zipWith (· + ·) (row ++ [0]) (0 :: row)

theorem binomial (x y n : Nat) : bern x y (pascal n) = (x + y) ^ n := by
  induction n with
  | zero => simp [pascal, bern]
  | succ n ih =>
    simp only [pascal]
    rw [bern_add _ _ _ _ (by simp), bern_right, bern, Nat.zero_mul, Nat.zero_add, ih,
      Nat.pow_succ, Nat.mul_add, Nat.add_comm, Nat.mul_comm x]

set_option maxRecDepth 40000
set_option maxHeartbeats 50000000

theorem pascal84 : full42 = pascal 84 := by decide +kernel

theorem fullMass (x y : Nat) :
    dot cntAll (geo 84 x y) 85 = (x + y) ^ 84 := by
  rw [← binomial, ← pascal84, bern_aux x y 85 _ (by decide +kernel)]
  rfl

end Barnard
