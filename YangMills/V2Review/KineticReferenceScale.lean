import YangMills.V2Review.KineticGeneralJetScale

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false

noncomputable section
namespace YangMills.V2Review.KineticReferenceScale
open Perturbative KineticContactExtension KineticExtensionBounds KineticGeneralJetScale
open KineticOPEBridge

/-- Exact scale coefficients in the physical positive scale variables,
rather than in inverse radii. The full fourth derivative is kept in its
three ordered contractions, without assuming an analytic test. -/
def localShift (mu nu : RenormalizationScale) (f : TestFunction) : ℂ :=
  (Real.pi^2/2*(nu.val^4-mu.val^4)) • f 0 +
  (Real.pi^2*(nu.val^2-mu.val^2)/8) • traceTwo f +
  (Real.pi^2*Real.log (nu.val/mu.val)/288) • traceFour f

theorem ordered_scale (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    extensionCLM nu f - extensionCLM mu f = localShift mu nu f := by
  rw [exact_scale mu nu h f]
  unfold localShift radius
  have h4 (x : RenormalizationScale) : ((x.val⁻¹)^4)⁻¹ = x.val^4 := by
    rw [inv_pow,inv_inv]
  have h2 (x : RenormalizationScale) : ((x.val⁻¹)^2)⁻¹ = x.val^2 := by
    rw [inv_pow,inv_inv]
  have hdiv : mu.val⁻¹ / nu.val⁻¹ = nu.val/mu.val := by
    field_simp [mu.property.ne',nu.property.ne']
  rw [h4,h4,h2,h2,hdiv]
  congr 1
  congr 1
  ring

theorem localShift_antisymm (mu nu : RenormalizationScale) (f : TestFunction) :
    localShift mu nu f = -localShift nu mu f := by
  unfold localShift
  rw [Real.log_div nu.property.ne' mu.property.ne',Real.log_div mu.property.ne' nu.property.ne']
  simp only [Complex.real_smul]
  push_cast
  ring

/-- Arbitrary ordering of positive renormalization scales. -/
theorem exact_scale_all (mu nu : RenormalizationScale) (f : TestFunction) :
    extensionCLM nu f - extensionCLM mu f = localShift mu nu f := by
  rcases le_total mu.val nu.val with h | h
  · exact ordered_scale mu nu h f
  · calc
      _ = -(extensionCLM mu f - extensionCLM nu f) := by ring
      _ = -localShift nu mu f := by rw [ordered_scale nu mu h f]
      _ = localShift mu nu f := (localShift_antisymm mu nu f).symm

/-- Scale-change identity for the actual group-weighted leading
kinetic density coefficient in the existing binary OPE interface. -/
theorem reference_scale (G : CompactSimpleGaugeGroup) (mu nu : RenormalizationScale)
    (f : OPE.RelativeTest 1) :
    reference G nu f - reference G mu f =
      ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • localShift mu nu (transportTest f) := by
  change ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • extensionCLM nu (transportTest f) -
      ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • extensionCLM mu (transportTest f) = _
  rw [← smul_sub,exact_scale_all]

#print axioms ordered_scale
#print axioms localShift_antisymm
#print axioms exact_scale_all
#print axioms reference_scale

end YangMills.V2Review.KineticReferenceScale
