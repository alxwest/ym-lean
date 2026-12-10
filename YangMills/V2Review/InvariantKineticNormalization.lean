import YangMills.V2Review.InvariantCurvatureLabel
import YangMills.V2Review.KineticReferenceScale

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
set_option maxHeartbeats 1200000
noncomputable section
namespace YangMills.V2Review.InvariantKineticNormalization
open Perturbative PerturbativeFlow InvariantCurvatureLabel

variable {G : CompactSimpleGaugeGroup}

def baseJet (i j : Fin 4) : CurvatureJet := ⟨i,j,[]⟩

/-- Literal source observable (1/4) times the ordered Euclidean curvature
square. Keep this separate from the Lorentzian trace-anomaly symbol. -/
def sourceKineticLabelPoly (B : InvariantForm G) : CurvatureJetPolynomial G :=
  MvPolynomial.C (1/4:ℝ) * ∑ i : Fin 4, ∑ j : Fin 4, pairPoly B (baseJet i j) (baseJet i j)

theorem sourceKinetic_evaluate_assignment (B : InvariantForm G)
    (v : CurvatureJetAssignment G) :
    (sourceKineticLabelPoly B).evaluate v =
      (1/4:ℝ)*∑ i : Fin 4, ∑ j : Fin 4,
        B.bilinear (v (baseJet i j)) (v (baseJet i j)) := by
  unfold sourceKineticLabelPoly CurvatureJetPolynomial.evaluate
  simp only [map_mul,map_sum,MvPolynomial.eval_C]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  exact pair_evaluate B (baseJet i j) (baseJet i j) v

/-- The existing invariant label type, conditional ONLY on the exact
global adjoint preservation theorem for the same B. -/
def sourceKineticLabel (B : InvariantForm G) (h : AdPreserves B) :
    InvariantInsertionLabel G :=
  ⟨sourceKineticLabelPoly B, by
    intro g v
    rw [sourceKinetic_evaluate_assignment,sourceKinetic_evaluate_assignment]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    exact h g (v (baseJet i j)) (v (baseJet i j))⟩

theorem sourceKinetic_onConnection (B : InvariantForm G) (A : Connection G)
    (x : Spacetime) :
    (sourceKineticLabelPoly B).onConnection A x =
      yangMillsDensity B 1 (connectionJet A x) := by
  unfold sourceKineticLabelPoly CurvatureJetPolynomial.onConnection yangMillsDensity
  simp only [curvature_connectionJet,CurvatureJetPolynomial.evaluate,map_mul,map_sum,MvPolynomial.eval_C]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  exact pair_onConnection B (baseJet i j) (baseJet i j) A x

/-- Same previously recorded factor of two: do not conflate the
independent two-form component density with the canonical ordered sum. -/
theorem sourceKinetic_oldDensity (B : InvariantForm G) (A : Connection G)
    (x : Spacetime) :
    (sourceKineticLabelPoly B).onConnection A x = (1/2:ℝ)*A.actionDensity B x := by
  rw [sourceKinetic_onConnection, canonicalDensity_eq_half_oldDensity]

def canonicalKineticPolynomial {B : InvariantForm G} (e : ColorFrame B) :
    PotentialPolynomial G :=
  MvPolynomial.C (1/4:ℝ) * ∑ i : Fin 4, ∑ j : Fin 4, ∑ a : Fin G.dimension,
    canonicalCurvaturePolynomial e i j a * canonicalCurvaturePolynomial e i j a

/-- Exact source-to-canonical factor in the SAME insertion map. This
polynomial identity remains true at g=0; no inverse of g is used. -/
theorem sourceKinetic_insertion {B : InvariantForm G} (e : ColorFrame B) :
    classicalInsertionPolynomial e (sourceKineticLabelPoly B) =
      couplingPolynomial^2 * canonicalKineticPolynomial e := by
  unfold sourceKineticLabelPoly canonicalKineticPolynomial
  simp only [map_mul,map_sum,classicalInsertionPolynomial_constant,pair_insertion]
  have he (i j : Fin 4) (a : Fin G.dimension) :
      curvatureJetPolynomial e (baseJet i j) a =
        couplingPolynomial * canonicalCurvaturePolynomial e i j a := rfl
  simp_rw [he,show ∀ (P : PotentialPolynomial G),
    (couplingPolynomial * P)*(couplingPolynomial * P) =
      couplingPolynomial^2*(P*P) by intro; ring,← Finset.mul_sum]
  ring

theorem canonicalKinetic_evaluate {B : InvariantForm G} (e : ColorFrame B) (g : ℝ)
    (jets : (Fin 4 → ℕ) → Fin 4 → G.Algebra) (j : FieldJet G)
    (h0 : jets 0 = j.1) (h1 : ∀ i k, jets (Pi.single i 1) k = j.2 i k) :
    evaluatePotential e g jets (canonicalKineticPolynomial e) = yangMillsDensity B g j := by
  have hc (i k : Fin 4) (a : Fin G.dimension) :
      evaluatePotential e g jets (canonicalCurvaturePolynomial e i k a) =
        e.basis.repr (curvature g j i k) a := by
    rw [evaluatePotential_curvature,h1,h1,h0]
    rfl
  unfold canonicalKineticPolynomial yangMillsDensity
  simp only [map_mul,map_sum,hc]
  have hconst : evaluatePotential e g jets (MvPolynomial.C (1/4:ℝ)) = 1/4 := by
    simp [evaluatePotential]
  rw [hconst]
  simp_rw [color_inner_product e]

/-- The regular tree numerator has precisely g² times the canonical
density, in the actual source observable. -/
theorem sourceKinetic_evaluate {B : InvariantForm G} (e : ColorFrame B) (g : ℝ)
    (jets : (Fin 4 → ℕ) → Fin 4 → G.Algebra) (j : FieldJet G)
    (h0 : jets 0 = j.1) (h1 : ∀ i k, jets (Pi.single i 1) k = j.2 i k) :
    evaluatePotential e g jets
      (classicalInsertionPolynomial e (sourceKineticLabelPoly B)) =
      g^2 * yangMillsDensity B g j := by
  rw [sourceKinetic_insertion,map_mul,map_pow,canonicalKinetic_evaluate e g jets j h0 h1]
  simp [evaluatePotential,couplingPolynomial]

/-- The free canonical kinetic symbol is exactly the original quadratic
part of the same action, not a different normalization. -/
theorem freeKinetic_evaluate {B : InvariantForm G} (e : ColorFrame B)
    (jets : (Fin 4 → ℕ) → Fin 4 → G.Algebra) (j : FieldJet G)
    (h0 : jets 0 = j.1) (h1 : ∀ i k, jets (Pi.single i 1) k = j.2 i k) :
    evaluatePotential e 0 jets (canonicalKineticPolynomial e) = quadraticDensity B j := by
  rw [canonicalKinetic_evaluate e 0 jets j h0 h1]
  simp [yangMillsDensity,quadraticDensity,curvature]

/-- If the global adjoint preservation is not available, no new
unconditional physical label is silently admitted by this construction. -/
theorem source_label_tree {B : InvariantForm G} (e : ColorFrame B) (h : AdPreserves B)
    (g : ℝ) :
    normalizedObservableExpansion e (sourceKineticLabel B h).val g =
      normalizedPotentialExpansion (couplingPolynomial^2 * canonicalKineticPolynomial e) g := by
  unfold normalizedObservableExpansion
  change normalizedPotentialExpansion (classicalInsertionPolynomial e (sourceKineticLabelPoly B)) g = _
  rw [sourceKinetic_insertion]

#print axioms sourceKinetic_onConnection
#print axioms sourceKinetic_oldDensity
#print axioms sourceKinetic_insertion
#print axioms canonicalKinetic_evaluate
#print axioms sourceKinetic_evaluate
#print axioms freeKinetic_evaluate
#print axioms source_label_tree

end YangMills.V2Review.InvariantKineticNormalization
