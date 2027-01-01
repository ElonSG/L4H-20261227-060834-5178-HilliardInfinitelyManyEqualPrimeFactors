import Target
import Mathlib.NumberTheory.Bertrand
import Mathlib.NumberTheory.Fermat
import Mathlib.Tactic

namespace HilliardFactorTwo

private theorem fermat_of_largest_two {p : ℕ} (hp : p.Prime) (p3 : 3 ≤ p)
    (hfactor : (p - 1).primeFactors.sup id = 2) :
    ∃ i, p = Nat.fermatNumber i := by
  have hpone : p - 1 ≠ 0 := by omega
  have powers : p - 1 = 2 ^ (p - 1).primeFactorsList.length := by
    apply Nat.eq_prime_pow_of_unique_prime_dvd hpone
    intro q hq hqdvd
    have hmem := hq.mem_primeFactors hqdvd hpone
    have hle : q ≤ (p - 1).primeFactors.sup id :=
      Finset.le_sup (f := id) hmem
    have htwo := hq.two_le
    omega
  have hpos : (p - 1).primeFactorsList.length ≠ 0 := by
    intro heq
    rw [heq, pow_zero] at powers
    omega
  have hrepr : p = 2 ^ (p - 1).primeFactorsList.length + 1 := by omega
  have hprime : (2 ^ (p - 1).primeFactorsList.length + 1).Prime :=
    hrepr ▸ hp
  obtain ⟨i, hi⟩ := Nat.pow_of_pow_add_prime (by decide : 1 < (2 : ℕ)) hpos hprime
  refine ⟨i, ?_⟩
  unfold Nat.fermatNumber
  exact hrepr.trans (congrArg (fun k : ℕ => 2 ^ k + 1) hi)

private theorem later_fermat_above_double {i j : ℕ} (hi : 1 ≤ i) (hij : i < j) :
    2 * Nat.fermatNumber i < Nat.fermatNumber j := by
  have firstBound : 5 ≤ Nat.fermatNumber i := by
    exact Nat.fermatNumber_mono hi
  have hprod := Nat.mul_le_mul_left (Nat.fermatNumber i - 1)
    (show 3 ≤ Nat.fermatNumber i - 1 by omega)
  have hprevious : Nat.fermatNumber i - 1 + 1 = Nat.fermatNumber i := by omega
  have hgap : 2 * Nat.fermatNumber i < Nat.fermatNumber (i + 1) := by
    rw [Nat.fermatNumber_succ]
    have hleft : 2 * Nat.fermatNumber i = 2 * (Nat.fermatNumber i - 1 + 1) :=
      congrArg (2 * ·) hprevious.symm
    rw [hleft]
    nlinarith
  exact hgap.trans_le (Nat.fermatNumber_mono hij)

theorem factor_two_iff_index_two (n : ℕ) (hn : 2 ≤ n) :
    shiftedLargest n = 2 ∧ shiftedLargest (n + 1) = 2 ↔ n = 2 := by
  constructor
  · rintro ⟨hl, hr⟩
    let k := n - 1
    let p := Nat.nth Nat.Prime k
    let q := Nat.nth Nat.Prime (k + 1)
    have hindex : n + 1 - 1 = k + 1 := by
      dsimp [k]
      omega
    change (p - 1).primeFactors.sup id = 2 at hl
    unfold shiftedLargest at hr
    rw [hindex] at hr
    change (q - 1).primeFactors.sup id = 2 at hr
    have hprimes := Nat.infinite_setOfPred_prime
    have hp : p.Prime := Nat.nth_mem_of_infinite hprimes k
    have hq : q.Prime := Nat.nth_mem_of_infinite hprimes (k + 1)
    have hpq : p < q := (Nat.nth_lt_nth hprimes).mpr (Nat.lt_succ_self k)
    have hp3 : 3 ≤ p := by
      have hmono := (Nat.nth_le_nth hprimes (k := 1) (n := k)).mpr (by dsimp [k]; omega)
      rw [Nat.nth_prime_one_eq_three] at hmono
      exact hmono
    obtain ⟨i, hi⟩ := fermat_of_largest_two hp hp3 hl
    obtain ⟨j, hj⟩ := fermat_of_largest_two hq (by omega) hr
    have hij : i < j := by
      rw [hi, hj] at hpq
      exact Nat.fermatNumber_strictMono.lt_iff_lt.mp hpq
    have hindex_zero : i = 0 := by
      by_contra hne
      have large := later_fermat_above_double (i := i) (j := j) (by omega) hij
      rw [← hi, ← hj] at large
      obtain ⟨r, hprime, hpr, hupper⟩ := Nat.exists_prime_lt_and_le_two_mul p hp.ne_zero
      have hrq : r < q := hupper.trans_lt large
      exact (not_le_of_gt hpr) (Nat.le_nth_of_lt_nth_succ hrq hprime)
    have hp_eq_three : p = 3 := by simpa [hindex_zero, Nat.fermatNumber] using hi
    have hk : k = 1 := Nat.nth_strictMono hprimes |>.injective
      (hp_eq_three.trans Nat.nth_prime_one_eq_three.symm)
    dsimp [k] at hk
    omega
  · rintro rfl
    unfold shiftedLargest
    rw [show 2 - 1 = 1 by decide, show 2 + 1 - 1 = 2 by decide,
      Nat.nth_prime_one_eq_three, Nat.nth_prime_two_eq_five]
    decide +kernel

#print axioms factor_two_iff_index_two

end HilliardFactorTwo
