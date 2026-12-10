import YangMills.V2Review.OpenAIFormalCoupling
import Mathlib.RingTheory.PowerSeries.Inverse

/-!
# Formal operator mixing, independent of the microscopic construction

Adapted (Apache-2.0) from lean/MSFormalSeries.lean in
yang-mills-group/OpenAI-YM-20261104 at
c1bb5a5566b2bad9d593980d470439f815895317.
The Maxwell-sector parameter is replaced by an arbitrary complex module.
No free-shell basis, Wilson family, native field equivalence, or regulator
is used. The target of an adjustment must be supplied by the *independent*
physical normalization proof: the identities here do not elect it.
-/
set_option autoImplicit false
set_option warningAsError true
noncomputable section

namespace YangMills.V2Review.OpenAIFormalMixing
open PowerSeries
open scoped BigOperators

variable (V : Type*) [AddCommGroup V] [Module ℂ V]

abbrev Frame := ℕ → Module.End ℂ V

/-- Composition is ordered from right to left. -/
def cauchy (A C : Frame V) : Frame V := fun k =>
  ∑ i : Fin (k+1), (A i.val).comp (C (k-i.val))

def inverseFrame (A : Frame V) : Frame V := fun k =>
  coeff k (invOfUnit (PowerSeries.mk A) 1)

def reparametrize (f : ℕ → ℝ) (L : Frame V) : Frame V := fun k =>
  ∑ j : Fin (k+1), (OpenAIFormalCoupling.couplingPower f j.val k : ℂ) • L j.val

theorem coeff_cauchy (A C : Frame V) (k : ℕ) :
    coeff k (PowerSeries.mk A * PowerSeries.mk C) = cauchy V A C k := by
  rw [coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk]
  let term := fun i : ℕ => (A i) * (C (k-i))
  change _ = ∑ i : Fin (k+1), term i.val
  rw [Fin.sum_univ_eq_sum_range]
  simp only [coeff_mk]
  rfl

theorem inverse_series (A : Frame V) :
    PowerSeries.mk (inverseFrame V A) = invOfUnit (PowerSeries.mk A) 1 := by
  ext k
  rw [coeff_mk]
  rfl

theorem cauchy_series (A C : Frame V) :
    PowerSeries.mk (cauchy V A C) = PowerSeries.mk A * PowerSeries.mk C := by
  ext k
  rw [coeff_mk, coeff_cauchy]

attribute [local irreducible] cauchy inverseFrame PowerSeries.invOfUnit

private theorem product_eq_identity (A C : Frame V) (k : ℕ)
    (eq : PowerSeries.mk A * PowerSeries.mk C = 1) :
    cauchy V A C k = if k = 0 then LinearMap.id else 0 := by
  rw [← coeff_cauchy V A C k, eq, coeff_one]
  rfl

/-- Both inverse directions hold on every coefficient of every physical
operator-label module; this does not assert a bijection of intrinsic fields. -/
theorem inverseFrame_products (A : Frame V) (lead : A 0 = LinearMap.id) (k : ℕ) :
    cauchy V (inverseFrame V A) A k = (if k = 0 then LinearMap.id else 0) ∧
    cauchy V A (inverseFrame V A) k = (if k = 0 then LinearMap.id else 0) := by
  have h : constantCoeff (PowerSeries.mk A) = (1 : (Module.End ℂ V)ˣ) := by
    rw [← coeff_zero_eq_constantCoeff_apply, coeff_mk]
    exact lead
  constructor
  · apply product_eq_identity V
    rw [inverse_series V A]
    exact invOfUnit_mul (PowerSeries.mk A) 1 h
  · apply product_eq_identity V
    rw [inverse_series V A]
    exact mul_invOfUnit (PowerSeries.mk A) 1 h

/-- For an independently specified target Z, this computes the adjustment.
It neither defines nor justifies the physical choice of Z. -/
def adjustment (D Z : Frame V) : Frame V :=
  cauchy V (inverseFrame V D) Z

theorem cauchy_adjustment (D Z : Frame V) (lead : D 0 = LinearMap.id) (k : ℕ) :
    cauchy V D (adjustment V D Z) k = Z k := by
  have h : constantCoeff (PowerSeries.mk D) = (1 : (Module.End ℂ V)ˣ) := by
    rw [← coeff_zero_eq_constantCoeff_apply, coeff_mk]
    exact lead
  have cancels := mul_invOfUnit (PowerSeries.mk D) 1 h
  rw [← coeff_cauchy V D (adjustment V D Z) k, adjustment,
    cauchy_series V (inverseFrame V D) Z, inverse_series V D,
    ← mul_assoc, cancels, one_mul, coeff_mk]

theorem reparametrize_zero (f : ℕ → ℝ) (L : Frame V) : reparametrize V f L 0 = L 0 := by
  simp [reparametrize, OpenAIFormalCoupling.couplingPower]

/-- The inverse identity acts on actual label vectors, not on native sources. -/
theorem inverseFrame_apply (A : Frame V) (lead : A 0 = LinearMap.id) (k : ℕ) (v : V) :
    cauchy V (inverseFrame V A) A k v = (if k = 0 then v else 0) ∧
    cauchy V A (inverseFrame V A) k v = (if k = 0 then v else 0) := by
  obtain ⟨hl, hr⟩ := inverseFrame_products V A lead k
  rw [hl, hr]
  split_ifs <;> simp

end YangMills.V2Review.OpenAIFormalMixing
