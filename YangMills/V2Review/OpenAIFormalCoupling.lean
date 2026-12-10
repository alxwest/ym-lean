import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.Tactic

/-!
# Scalar formal scheme reversion, extracted from OpenAI's reference

Adapted (Apache-2.0) from the original Yang–Mills project,
yang-mills-group/OpenAI-YM-20261104 at
c1bb5a5566b2bad9d593980d470439f815895317:
lean/FormalConversion.lean (couplingPower), lean/MSScalarInverse.lean,
lean/MSScalarReverse.lean. See NOTICE and source/v2-review for attribution.

Modifications: isolate the scalar definitions and proofs under a new
namespace, remove all gauge/Maxwell/hierarchy imports, expose the
coefficient/substitution bridge, retain the low-order check, and combine
the two inverse directions in one theorem.
These are formal algebra facts, not a prescription for the physical
detector or for arbitrary reference coefficients.
-/
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 350000
noncomputable section

namespace YangMills.V2Review.OpenAIFormalCoupling
open scoped BigOperators
/-- Coefficient k of the j-th power of a single coupling series. -/
def couplingPower (f : ℕ → ℝ) : ℕ → ℕ → ℝ
  | 0, k => if k = 0 then 1 else 0
  | j+1, k => ∑ i : Fin (k+1), f i.val * couplingPower f j (k-i.val)


/-- The constant and linear coefficients fix the origin and the tangent.
Each higher coefficient uses only the already computed coefficients. -/
def inverseCoupling (χ : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | 1 => 1
  | n+2 =>
    -∑ j ∈ Finset.range (n+1), χ (j+2) *
      couplingPower (fun i => if _ : i < n+2 then inverseCoupling χ i else 0) (j+2) (n+2)
termination_by n => n

@[simp] theorem inverseCoupling_zero (χ : ℕ → ℝ) : inverseCoupling χ 0 = 0 := by
  rw [inverseCoupling]

@[simp] theorem inverseCoupling_one (χ : ℕ → ℝ) : inverseCoupling χ 1 = 1 := by
  rw [inverseCoupling]

private theorem power_one (f : ℕ → ℝ) (n : ℕ) : couplingPower f 1 n = f n := by
  classical
  change (∑ i : Fin (n+1), f i.val * (if n-i.val = 0 then 1 else 0)) = f n
  rw [Finset.sum_eq_single (⟨n, by omega⟩ : Fin (n+1))]
  · simp
  · intro i _ hi
    have : i.val ≠ n := fun h => hi (Fin.ext h)
    have hlt : i.val < n+1 := i.isLt
    simp [show n-i.val ≠ 0 by omega]
  · simp

private theorem positive_power_at_zero {f : ℕ → ℝ} (hf : f 0 = 0) (j : ℕ) :
    couplingPower f (j+1) 0 = 0 := by
  simp [couplingPower, hf]

private theorem power_congr {f g : ℕ → ℝ} (j n : ℕ) (h : ∀ i ≤ n, f i = g i) :
    couplingPower f j n = couplingPower g j n := by
  induction j generalizing n with
  | zero => rfl
  | succ j ih =>
    apply Finset.sum_congr rfl
    intro i _
    rw [h i.val (Nat.le_of_lt_succ i.isLt), ih (n-i.val) (fun l hl =>
      h l (le_trans hl (Nat.sub_le n i.val)))]

/-- If at least two factors vanish at the origin, a coefficient of their
power is unchanged by dropping the input coefficients at and above that order. -/
private theorem cutoff_power {f : ℕ → ℝ} (hf : f 0 = 0) (j n : ℕ) :
    couplingPower (fun i => if i < n then f i else 0) (j+2) n =
      couplingPower f (j+2) n := by
  let cut (i : ℕ) := if i < n then f i else 0
  have h0 : cut 0 = 0 := by simp [cut, hf]
  change (∑ i : Fin (n+1), cut i.val * couplingPower cut (j+1) (n-i.val)) =
    ∑ i : Fin (n+1), f i.val * couplingPower f (j+1) (n-i.val)
  apply Finset.sum_congr rfl
  intro i _
  by_cases hi : i.val = 0
  · simp only [hi, h0, hf, zero_mul]
  by_cases hn : i.val = n
  · simp only [hn, Nat.sub_self, positive_power_at_zero h0, positive_power_at_zero hf, mul_zero]
  have hle : i.val < n := lt_of_le_of_ne (Nat.le_of_lt_succ i.isLt) hn
  rw [show cut i.val = f i.val by simp [cut, hle]]
  rw [power_congr (f := cut) (g := f) (j+1) (n-i.val) (fun l hl => by
    have : l < n := by omega
    simp [cut, this])]

/-- The independent detector composed with its triangular inverse equals
the identity series coefficient by coefficient. -/
theorem coupling_after_inverse (χ : ℕ → ℝ) (h₀ : χ 0 = 0) (h₁ : χ 1 = 1) (k : ℕ) :
    (∑ j ∈ Finset.range (k+1), χ j * couplingPower (inverseCoupling χ) j k) =
      if k = 1 then 1 else 0 := by
  classical
  match k with
  | 0 => simp [h₀]
  | 1 => simp [Finset.sum_range_succ, h₀, h₁, power_one]
  | n+2 =>
    rw [Finset.sum_range_succ', Finset.sum_range_succ']
    simp only [h₀, zero_mul, add_zero, h₁, one_mul, power_one, Nat.reduceAdd]
    rw [show inverseCoupling χ (n+2) = _ from inverseCoupling.eq_3 χ n]
    simp only [dite_eq_ite]
    simp_rw [cutoff_power (inverseCoupling_zero χ)]
    simp

@[simp] theorem inverseCoupling_two (χ : ℕ → ℝ) : inverseCoupling χ 2 = -χ 2 := by
  rw [inverseCoupling.eq_3 χ 0]
  simp only [Finset.sum_range_one, zero_add, dite_eq_ite]
  rw [cutoff_power (inverseCoupling_zero χ) 0 2]
  change -(χ 2 * ∑ i : Fin 3, inverseCoupling χ i.val *
    couplingPower (inverseCoupling χ) 1 (2-i.val)) = -χ 2
  simp [Fin.sum_univ_succ, power_one]


open PowerSeries
theorem power_coeff (a : ℕ → ℝ) (j k : ℕ) :
    coeff k (mk a ^ j) = couplingPower a j k := by
  induction j generalizing k with
  | zero => simp only [pow_zero, coeff_one, couplingPower]
  | succ j ih =>
    rw [pow_succ', coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ
      (fun l r => coeff l (mk a) * coeff r (mk a ^ j)), couplingPower]
    simp only [coeff_mk, ih]
    exact (Fin.sum_univ_eq_sum_range (fun i => a i * couplingPower a j (k-i)) (k+1)).symm

theorem subst_coeff (a b : ℕ → ℝ) (hb : b 0 = 0) (k : ℕ) :
    coeff k ((mk a).subst (mk b)) = ∑ j ∈ Finset.range (k+1), a j * couplingPower b j k := by
  have hb' : constantCoeff (mk b) = 0 := by simpa [← coeff_zero_eq_constantCoeff_apply] using hb
  rw [coeff_subst' (HasSubst.of_constantCoeff_zero' hb')]
  rw [finsum_eq_sum_of_support_subset _ (s := Finset.range (k+1))]
  · simp only [coeff_mk, smul_eq_mul, power_coeff]
  · intro j hj
    by_contra h
    have hkj : k < j := by simpa using h
    have hz := coeff_of_lt_order k ((Nat.cast_lt.mpr hkj).trans_le
      (le_order_pow_of_constantCoeff_eq_zero j hb'))
    exact hj (by simp [hz])

private theorem reverse_subst (P F : PowerSeries ℝ) (hP : constantCoeff P = 0)
    (hF : constantCoeff F = 0) (hu : IsUnit (coeff 1 P)) (hPF : P.subst F = X) :
    F.subst P = X := by
  have hp : HasSubst P := HasSubst.of_constantCoeff_zero' hP
  have hf : HasSubst F := HasSubst.of_constantCoeff_zero' hF
  let Q := P.substInvOfIsUnit hu
  have hQP : Q.subst P = X := P.subst_substInvOfIsUnit_left hP hu
  have hFQ : F = Q := calc
    F = PowerSeries.subst F (Q.subst P) := by rw [hQP, subst_X hf]
    _ = Q.subst (P.subst F) := subst_comp_subst_apply hp hf Q
    _ = Q := by rw [hPF, X_subst]
  exact (congrArg (fun R : PowerSeries ℝ => R.subst P) hFQ).trans hQP

/-- The triangular inverse composed with the original detector equals the identity series. -/
theorem inverse_after_coupling (χ : ℕ → ℝ) (h₀ : χ 0 = 0) (h₁ : χ 1 = 1) (k : ℕ) :
    (∑ j ∈ Finset.range (k+1), inverseCoupling χ j * couplingPower χ j k) =
      if k = 1 then 1 else 0 := by
  let f := inverseCoupling χ
  have hf : f 0 = 0 := inverseCoupling_zero χ
  have hP : constantCoeff (mk χ) = 0 := by simpa [← coeff_zero_eq_constantCoeff_apply] using h₀
  have hF : constantCoeff (mk f) = 0 := by simpa [← coeff_zero_eq_constantCoeff_apply] using hf
  have hu : IsUnit (coeff 1 (mk χ)) := by simp [h₁]
  have hPF : (mk χ).subst (mk f) = X := PowerSeries.ext fun n =>
    (subst_coeff χ f hf n).trans ((coupling_after_inverse χ h₀ h₁ n).trans (coeff_X n).symm)
  exact (subst_coeff f χ h₀ k).symm.trans
    ((congrArg (coeff k) (reverse_subst _ _ hP hF hu hPF)).trans (coeff_X k))


/-- The two-sided coefficient identities hold for the same prescribed
detector, not a second independently chosen coupling. -/
theorem inverse_two_sided (χ : ℕ → ℝ) (h₀ : χ 0 = 0) (h₁ : χ 1 = 1) (k : ℕ) :
    (∑ j ∈ Finset.range (k+1), χ j * couplingPower (inverseCoupling χ) j k) =
      (if k = 1 then 1 else 0) ∧
    (∑ j ∈ Finset.range (k+1), inverseCoupling χ j * couplingPower χ j k) =
      (if k = 1 then 1 else 0) :=
  ⟨coupling_after_inverse χ h₀ h₁ k, inverse_after_coupling χ h₀ h₁ k⟩

end YangMills.V2Review.OpenAIFormalCoupling
