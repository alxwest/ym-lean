import YangMills.V2Review.KineticExtensionBounds

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticContactScale
open MeasureTheory Set Perturbative KineticContactExtension ContactTaylorRemainder KineticExtensionBounds
open scoped Topology

theorem cut_antitone (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val) :
    cut nu ⊆ cut mu := by
  intro x hx
  change euclideanSquare x ≤ (radius nu)^2 at hx
  change euclideanSquare x ≤ (radius mu)^2
  apply hx.trans
  exact pow_le_pow_left₀ (radius_pos nu).le ((inv_le_inv₀ nu.property mu.property).2 h) 2

/-- The change in subtraction convention at two positive scales is a
literal annulus term involving the SAME fourth-order jet. No independent
contact coefficient is introduced. -/
theorem density_change (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    (fun x => density nu f x - density mu f x) =
      (cut mu \ cut nu).indicator (fun x => kernel x • jet f x) := by
  funext x
  have hc := cut_antitone mu nu h
  unfold density nearPart farPart
  by_cases hnu : x ∈ cut nu
  · have hmu := hc hnu
    simp [hnu,hmu]
  · by_cases hmu : x ∈ cut mu
    · simp [hnu,hmu,remainder,smul_sub]
    · simp [hnu,hmu]

theorem scale_annulus_integrable (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    IntegrableOn (fun x => kernel x • jet f x) (cut mu \ cut nu) := by
  apply (integrable_indicator_iff ((cut_closed mu).measurableSet.diff
    (cut_closed nu).measurableSet)).mp
  rw [← density_change mu nu h f]
  exact (density_integrable nu f).sub (density_integrable mu f)

/-- Exact scale dependence, with a genuinely finite local contribution.
The sign is fixed by the smaller subtraction ball at the larger scale. -/
theorem extension_scale_change (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    extensionCLM nu f - extensionCLM mu f =
      ∫ x in cut mu \ cut nu, kernel x • jet f x := by
  simp only [extensionCLM_apply]
  change (∫ x, density nu f x) - (∫ x, density mu f x) = _
  rw [← integral_sub (density_integrable nu f) (density_integrable mu f),
    density_change mu nu h f, integral_indicator ((cut_closed mu).measurableSet.diff
      (cut_closed nu).measurableSet)]

/-- Scale dependence is exactly local of jet order at most four, not an
uncontrolled change of separated coefficient. -/
theorem scale_change_depends_only_on_jet (mu nu : RenormalizationScale)
    (f g : TestFunction) (same : jet f = jet g) :
    extensionCLM nu f - extensionCLM mu f =
      extensionCLM nu g - extensionCLM mu g := by
  rcases le_total mu.val nu.val with h | h
  · rw [extension_scale_change mu nu h f, extension_scale_change mu nu h g, same]
  · have he : extensionCLM mu f - extensionCLM nu f =
        extensionCLM mu g - extensionCLM nu g := by
      rw [extension_scale_change nu mu h f, extension_scale_change nu mu h g, same]
    linear_combination -he

theorem scale_agreement_zero_jet (mu nu : RenormalizationScale) (f : TestFunction)
    (hz : jet f = 0) : extensionCLM nu f = extensionCLM mu f := by
  have hzero : jet (0 : TestFunction) = 0 := by
    funext x
    have h := jet_add (0:TestFunction) 0 x
    rw [zero_add] at h
    change jet (0:TestFunction) x = (0:ℂ)
    linear_combination -h
  have he := scale_change_depends_only_on_jet mu nu f 0 (hz.trans hzero.symm)
  simpa [sub_eq_zero] using he

/-- Local order bound directly in the unweighted Schwartz seminorms on
a prescribed compact support. This is stronger than mere pointwise finiteness. -/
theorem local_order_bound (mu : RenormalizationScale) (K : Set Spacetime)
    (hK : IsCompact K) (f : TestFunction) (hf : tsupport f ⊆ K) :
    ‖extensionCLM mu f‖ ≤ nearConstant mu * SchwartzMap.seminorm ℂ 0 5 f +
      (((radius mu)^8)⁻¹ * volume.real K) * SchwartzMap.seminorm ℂ 0 0 f := by
  have hfar : ‖∫ x, farPart mu f x‖ ≤
      (((radius mu)^8)⁻¹ * volume.real K) * SchwartzMap.seminorm ℂ 0 0 f := by
    have hs : (fun x => farPart mu f x) = K.indicator (fun x => farPart mu f x) := by
      funext x
      by_cases hx : x ∈ K
      · rw [indicator_of_mem hx]
      · rw [indicator_of_notMem hx]
        have hz : f x = 0 := image_eq_zero_of_notMem_tsupport (fun h => hx (hf h))
        unfold farPart
        by_cases hc : x ∈ cut mu <;> simp [hc,hz]
    rw [hs, integral_indicator hK.isClosed.measurableSet]
    have hb : ∀ x ∈ K, ‖farPart mu f x‖ ≤ ((radius mu)^8)⁻¹ *
        SchwartzMap.seminorm ℂ 0 0 f := by
      intro x _
      unfold farPart
      by_cases hx : x ∈ cut mu
      · simp [hx]
        positivity
      · rw [indicator_of_mem (show x ∈ (cut mu)ᶜ from hx),norm_smul,Real.norm_eq_abs,
          abs_of_nonneg (kernel_nonneg x)]
        exact mul_le_mul (kernel_far_bound mu x hx) (SchwartzMap.norm_le_seminorm ℂ f x)
          (norm_nonneg _) (by positivity)
    refine (norm_setIntegral_le_of_norm_le_const hK.measure_lt_top hb).trans_eq ?_
    ring
  rw [extensionCLM_apply]
  change ‖∫ x, density mu f x‖ ≤ _
  unfold density
  rw [integral_add (near_integrable mu f) (far_integrable mu f)]
  exact (norm_add_le _ _).trans (add_le_add (near_bound mu f) hfar)

#print axioms cut_antitone
#print axioms density_change
#print axioms scale_annulus_integrable
#print axioms extension_scale_change
#print axioms scale_change_depends_only_on_jet
#print axioms scale_agreement_zero_jet
#print axioms local_order_bound

end YangMills.V2Review.KineticContactScale
