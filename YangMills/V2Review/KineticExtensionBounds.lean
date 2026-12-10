import YangMills.V2Review.KineticContactExtension

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticExtensionBounds
open MeasureTheory Set Perturbative KineticContactExtension ContactTaylorRemainder
open scoped Topology

def nearConstant (mu : RenormalizationScale) : ℝ :=
  ∫ x in cut mu, singularMajorant x

theorem nearConstant_nonneg (mu : RenormalizationScale) :
    0 ≤ nearConstant mu := integral_nonneg (majorant_nonneg)

theorem near_bound (mu : RenormalizationScale) (f : TestFunction) :
    ‖∫ x, nearPart mu f x‖ ≤
      nearConstant mu * SchwartzMap.seminorm ℂ 0 5 f := by
  unfold nearPart
  rw [integral_indicator (cut_closed mu).measurableSet]
  refine (norm_integral_le_integral_norm _).trans ?_
  have h1 := (locallyIntegrable_iff.mp (weighted_remainder_local f)) _ (cut_compact mu)
  have h2 := (locallyIntegrable_iff.mp majorant_local) _ (cut_compact mu)
  have h := integral_mono h1.norm (h2.const_mul (SchwartzMap.seminorm ℂ 0 5 f))
    (weighted_remainder_bound f)
  rw [integral_const_mul] at h
  rw [mul_comm]
  exact h

/-- Absolute integrability at infinity follows from a bounded kernel
and the original Schwartz integrability theorem. -/
theorem far_bound (mu : RenormalizationScale) (f : TestFunction) :
    ‖∫ x, farPart mu f x‖ ≤ ((radius mu)^8)⁻¹ * ∫ x, ‖f x‖ := by
  refine (norm_integral_le_integral_norm _).trans ?_
  rw [← integral_const_mul]
  apply integral_mono (far_integrable mu f).norm (f.integrable.norm.const_mul _)
  intro x
  unfold farPart
  dsimp only
  by_cases hx : x ∈ cut mu
  · simp [hx]
    positivity
  · rw [indicator_of_mem (show x ∈ (cut mu)ᶜ from hx), norm_smul,Real.norm_eq_abs,abs_of_nonneg (kernel_nonneg x)]
    exact mul_le_mul_of_nonneg_right (kernel_far_bound mu x hx) (norm_nonneg _)

def tailPower : ℕ := (volume : Measure Spacetime).integrablePower

def tailConstant : ℝ := 2^tailPower *
  ∫ x : Spacetime, (1+‖x‖)^(-(tailPower:ℝ))

theorem tailConstant_nonneg : 0 ≤ tailConstant := by
  unfold tailConstant
  positivity

theorem schwartz_L1_bound (f : TestFunction) :
    (∫ x, ‖f x‖) ≤ tailConstant *
      (SchwartzMap.seminorm ℂ 0 0 f + SchwartzMap.seminorm ℂ tailPower 0 f) := by
  simpa [tailConstant,tailPower] using
    SchwartzMap.integral_pow_mul_iteratedFDeriv_le ℂ volume f 0 0

theorem extension_bound (mu : RenormalizationScale) (f : TestFunction) :
    ‖extension mu f‖ ≤ nearConstant mu * SchwartzMap.seminorm ℂ 0 5 f +
      (((radius mu)^8)⁻¹ * tailConstant) *
        (SchwartzMap.seminorm ℂ 0 0 f + SchwartzMap.seminorm ℂ tailPower 0 f) := by
  change ‖∫ x, density mu f x‖ ≤ _
  unfold density
  rw [integral_add (near_integrable mu f) (far_integrable mu f)]
  apply (norm_add_le _ _).trans
  apply add_le_add (near_bound mu f)
  exact (far_bound mu f).trans (by
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left (schwartz_L1_bound f) (by positivity))

/-- The subtracted extension is an actual tempered distribution, not
merely a linear assignment. The continuity estimate is global. -/
def extensionCLM (mu : RenormalizationScale) : TestFunction →L[ℂ] ℂ := by
  refine SchwartzMap.mkCLMtoNormedSpace (extension mu)
    (fun f g => map_add _ _ _) (fun a f => map_smul _ _ _) ?_
  let s : Finset (ℕ × ℕ) := {(0,5),(0,0),(tailPower,0)}
  let A := nearConstant mu
  let B := ((radius mu)^8)⁻¹ * tailConstant
  have hA : 0 ≤ A := nearConstant_nonneg mu
  have hB : 0 ≤ B := mul_nonneg (by positivity) tailConstant_nonneg
  refine ⟨s,A+2*B,by positivity,?_⟩
  intro f
  let p := s.sup (schwartzSeminormFamily ℂ Spacetime ℂ) f
  have h5 : SchwartzMap.seminorm ℂ 0 5 f ≤ p := by
    change schwartzSeminormFamily ℂ Spacetime ℂ (0,5) f ≤ _
    have hm : (0,5) ∈ s := by simp [s]
    exact (Finset.le_sup (f := schwartzSeminormFamily ℂ Spacetime ℂ) hm) f
  have h0 : SchwartzMap.seminorm ℂ 0 0 f ≤ p := by
    change schwartzSeminormFamily ℂ Spacetime ℂ (0,0) f ≤ _
    have hm : (0,0) ∈ s := by simp [s]
    exact (Finset.le_sup (f := schwartzSeminormFamily ℂ Spacetime ℂ) hm) f
  have ht : SchwartzMap.seminorm ℂ tailPower 0 f ≤ p := by
    change schwartzSeminormFamily ℂ Spacetime ℂ (tailPower,0) f ≤ _
    have hm : (tailPower,0) ∈ s := by simp [s]
    exact (Finset.le_sup (f := schwartzSeminormFamily ℂ Spacetime ℂ) hm) f
  change ‖extension mu f‖ ≤ (A+2*B)*p
  calc
    _ ≤ A*SchwartzMap.seminorm ℂ 0 5 f +
        B*(SchwartzMap.seminorm ℂ 0 0 f + SchwartzMap.seminorm ℂ tailPower 0 f) :=
      extension_bound mu f
    _ ≤ A*p + B*(p+p) :=
      add_le_add (mul_le_mul_of_nonneg_left h5 hA)
        (mul_le_mul_of_nonneg_left (add_le_add h0 ht) hB)
    _ = _ := by ring

@[simp] theorem extensionCLM_apply (mu : RenormalizationScale) (f : TestFunction) :
    extensionCLM mu f = extension mu f := rfl

def kineticCLM (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) :
    TestFunction →L[ℂ] ℂ :=
  ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • extensionCLM mu

theorem kineticCLM_apply (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) (f : TestFunction) :
    kineticCLM G mu f = kineticExtension G mu f := rfl

/-- The actual extended free kinetic coefficient is tied to the earlier
tensor calculation on every separated test. -/
theorem kinetic_separated (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale)
    (f : TestFunction) (hf : (0:Spacetime) ∉ tsupport f) :
    kineticCLM G mu f = ∫ x, FreeCurvatureReference.kineticWick G x • f x := by
  rw [kineticCLM_apply]
  change ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • extension mu f = _
  rw [separated mu f hf, ← integral_smul]
  apply integral_congr_ae
  filter_upwards [] with x
  by_cases hx : x=0
  · subst x
    have hz : f 0 = 0 := image_eq_zero_of_notMem_tsupport hf
    rw [hz]
    simp
  · have hS : 0 < euclideanSquare x :=
      (pow_pos (norm_pos_iff.mpr hx) 2).trans_le (norm_square_le x)
    rw [FreeCurvatureAllDirections.kinetic_wick G x hS]
    unfold kernel
    simp [div_eq_mul_inv,smul_smul]
    ring

#print axioms near_bound
#print axioms far_bound
#print axioms extension_bound
#print axioms extensionCLM
#print axioms kineticCLM
#print axioms kinetic_separated

end YangMills.V2Review.KineticExtensionBounds
