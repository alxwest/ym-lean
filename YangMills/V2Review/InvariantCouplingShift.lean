import YangMills.V2Review.InvariantKineticNormalization

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false

noncomputable section
namespace YangMills.V2Review.InvariantCouplingShift
open Perturbative PerturbativeFlow InvariantCurvatureLabel InvariantKineticNormalization
variable {G : CompactSimpleGaugeGroup}

/-- The local monomial projection discards only the separate coupling
variable. All actual elementary jet multiplicities are preserved. -/
theorem local_add (m n : PotentialVariable G →₀ ℕ) :
    potentialMonomialToLocal (m+n) =
      potentialMonomialToLocal m + potentialMonomialToLocal n := by
  unfold potentialMonomialToLocal
  apply Finsupp.sum_add_index'
  · intro v; cases v <;> simp
  · intro v a b
    cases v with
    | inl u => simp
    | inr t => simp [Finsupp.single_add]

theorem local_coupling (n : ℕ) :
    potentialMonomialToLocal (G := G) (Finsupp.single (.inl ()) n) = 0 := by
  unfold potentialMonomialToLocal
  rw [Finsupp.sum_single_index]
  · rfl

theorem expansion_add (P Q : PotentialPolynomial G) (g : ℝ) :
    normalizedPotentialExpansion (P+Q) g =
      normalizedPotentialExpansion P g + normalizedPotentialExpansion Q g := by
  unfold normalizedPotentialExpansion
  rw [AddMonoidAlgebra.coeff_add]
  apply Finsupp.sum_add_index'
  · intro m; simp
  · intro m a b
    push_cast
    rw [add_mul,add_mul,Finsupp.single_add]

theorem expansion_monomial (m : PotentialVariable G →₀ ℕ) (a g : ℝ) :
    normalizedPotentialExpansion (MvPolynomial.monomial m a) g =
      Finsupp.single (potentialMonomialToLocal m)
        ((a:ℂ)*(g:ℂ)^m (.inl ()) *
          ((potentialMonomialToLocal m).multiplicityFactorial:ℂ)) := by
  unfold normalizedPotentialExpansion
  exact MvPolynomial.sum_monomial_eq (by simp)

/-- Multiplying by the formal coupling variable to any natural power
shifts the actual normalized vector by exactly the same scalar. In
particular the multiplicity factorials do not change. -/
theorem expansion_coupling_pow (P : PotentialPolynomial G) (g : ℝ) (n : ℕ) :
    normalizedPotentialExpansion (couplingPolynomial^n*P) g =
      (g:ℂ)^n • normalizedPotentialExpansion P g := by
  induction P using MvPolynomial.induction_on' with
  | monomial m a =>
    unfold couplingPolynomial
    rw [MvPolynomial.X_pow_eq_monomial, MvPolynomial.monomial_mul,one_mul,
      expansion_monomial, expansion_monomial,local_add,local_coupling,zero_add,
      Finsupp.smul_single,Finsupp.add_apply,Finsupp.single_eq_same,pow_add]
    congr 1
    rw [smul_eq_mul]
    ring
  | add P Q hP hQ =>
    rw [mul_add,expansion_add,expansion_add,hP,hQ,smul_add]

/-- Exact g² shift for the original source label and its actual normalized
tree vector, before any nonperturbative field matching. -/
theorem source_tree_shift {B : InvariantForm G} (e : ColorFrame B) (h : AdPreserves B)
    (g : ℝ) :
    normalizedObservableExpansion e (sourceKineticLabel B h).val g =
      (g:ℂ)^2 • normalizedPotentialExpansion (canonicalKineticPolynomial e) g := by
  rw [source_label_tree e h g,expansion_coupling_pow]

theorem source_tree_zero {B : InvariantForm G} (e : ColorFrame B) (h : AdPreserves B) :
    normalizedObservableExpansion e (sourceKineticLabel B h).val 0 = 0 := by
  rw [source_tree_shift e h]
  simp

#print axioms local_add
#print axioms expansion_add
#print axioms expansion_monomial
#print axioms expansion_coupling_pow
#print axioms source_tree_shift
#print axioms source_tree_zero

end YangMills.V2Review.InvariantCouplingShift
