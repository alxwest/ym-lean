import YangMills.V2Review.ContactScalar
import DFYM.JWS11SchemeIndependentPairObstruction

set_option warningAsError true
set_option linter.unnecessarySeqFocus false
noncomputable section

namespace YangMills.V2Review.ContactScalarBridge
open YangMills.Perturbative YangMills.PerturbativeFlow
open DFYM.JWS11PairWardFlowConditions DFYM.JWS11ElementarySeedSource DFYM.JWS11GaugeAntighostSeed
open DFYM.JWS11GaugeAntighostPairTrace DFYM.JWS11PairWardQuadraticOneLoop
open DFYM.JWS11SchemeIndependentPairObstruction
open MeasureTheory Set Filter
open scoped Interval Topology

variable {G : CompactSimpleGaugeGroup} {I : InvariantForm G}

theorem trace_eq (a u : ℝ) :
    DFYM.JWS11PairWardLogTrace.trace a u = ContactScalar.trace a u := rfl

/-- The exact originally normalized one-loop coefficient, with the
same cutoff, colour frame, coupling, label order and identity output.
No replacement of the old engine or reference normalization. -/
theorem repaired_pair_trace (e : ColorFrame I) (ref mu : RenormalizationScale)
    (g u : ℝ) (hmu : mu.val < u) (i : Fin 4) (a b d : Fin G.dimension) :
    coefficients e ref mu g 1 u (fieldMonomial (.inl (.gauge i a)))
        (gaugeAntighost i b d) 0 0 =
      (2 * (structureConstant e a b d : ℂ) * (g : ℂ) / (2 * Real.pi : ℂ)^4) *
        (ContactScalar.trace mu.val u : ℂ) := by
  have hdeg : (BasicField.gauge i a).dimension + (gaugeAntighost i b d).dimension=3 := by
    rw [gaugeAntighost_dimension]
    rfl
  have hsign : rightDerivativeSign (fieldMonomial (.inl (.gauge i a))).parity (.inl (.gauge i a))=1 := by
    cases (fieldMonomial (.inl (.gauge i a))).parity <;> simp [rightDerivativeSign,ExternalLeg.parity,BasicField.fermionic]
  rw [minimal_first_loop_quadratic_pair_trace e ref mu g u hmu (.gauge i a) _
    (gaugeAntighost_admissible i b d) (gaugeAntighost_arity i b d) hdeg
    (gaugeAntighost_no_antifield i b d _), hsign, one_mul]
  let k : ℂ := -4*(structureConstant e a b d : ℂ)*(g:ℂ)/(2*Real.pi : ℂ)^4
  have he : (∫ r in mu.val..u, linearFlowRHS (L e ref mu g [⟨gaugeAntighost i b d,0⟩]) 1 r u [.inr (.gauge i a)] 0) =
      ∫ r in mu.val..u, k * ((∫ p : Spacetime, flowDerivativeKernel r p *
          DFYM.TreeIntegratedCovariance.delta r u (euclideanSquare p) : ℝ) : ℂ) := by
    apply intervalIntegral.integral_congr
    intro r hr
    rw [uIcc_of_le hmu.le] at hr
    unfold linearFlowRHS
    simp_rw [exact_linear_integrand e ref mu g r u i a b d _ hr.1 hr.2]
    change (∫ p : Spacetime, k * ((flowDerivativeKernel r p *
        DFYM.TreeIntegratedCovariance.delta r u (euclideanSquare p) : ℝ) : ℂ)) = _
    rw [integral_const_mul, integral_complex_ofReal]
  rw [he, intervalIntegral.integral_const_mul, intervalIntegral.integral_ofReal,
    DFYM.JWS11PairWardLogTrace.signed_integral_eq_neg_trace, trace_eq]
  dsimp [k]
  push_cast
  ring

/-- Every V1 admissible pair transport has the same exact coefficient
at sufficiently large cutoff, not just the canonical repaired engine. -/
theorem original_witness_exact (S : FixedFlowSystem e) (mu nu : RenormalizationScale)
    (g u : ℝ) (hmu : mu.val < u) (hnu : nu.val < u)
    (c : ContactAnomalyCoefficients G) (F : FullContactAnomaly G)
    (h : ContactAnomalyTransportConditions (S.insertions mu.val g) c F nu)
    (i : Fin 4) (a b d : Fin G.dimension) :
    c 1 u (fieldMonomial (.inl (.gauge i a))) (gaugeAntighost i b d) 0 0 =
      (2 * (structureConstant e a b d : ℂ) * (g : ℂ) / (2 * Real.pi : ℂ)^4) *
        (Real.pi^2 * Real.log ((u^2+mu.val^2)/(2*mu.val*u)) : ℂ) := by
  rw [original_witness_coefficient_eq_repaired S mu nu g u hmu hnu c F h i a b d,
    repaired_pair_trace e S.referenceScale mu g u hmu,
    ContactScalar.trace_formula mu.val u mu.property hmu.le]
  push_cast
  rfl

#print axioms trace_eq
#print axioms repaired_pair_trace
#print axioms original_witness_exact

end YangMills.V2Review.ContactScalarBridge
