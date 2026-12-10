import YangMills.V2Review.KineticJetScaleMoments

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticOPEBridge
open MeasureTheory Set Filter Perturbative KineticContactExtension
open KineticContactScale KineticExtensionBounds
open scoped Topology

/-- The original one-relative-coordinate OPE test space and spacetime
are canonically isometric. No new test coordinates are chosen. -/
def oneRelative : Spacetime ≃ₗᵢ[ℝ] OPE.RelativeSpace 1 where
  toLinearEquiv := (LinearEquiv.funUnique (Fin 1) ℝ Spacetime).symm
  norm_map' x := by
    change ‖(fun _ : Fin 1 => x)‖ = ‖x‖
    apply le_antisymm
    · exact (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2 fun _ => le_rfl
    · exact norm_le_pi_norm (fun _ : Fin 1 => x) 0

@[simp] theorem oneRelative_apply (x : Spacetime) (i : Fin 1) : oneRelative x i = x := rfl

def transportTest : OPE.RelativeTest 1 →L[ℂ] TestFunction :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℂ oneRelative.toContinuousLinearEquiv

@[simp] theorem transportTest_apply (f : OPE.RelativeTest 1) (x : Spacetime) :
    transportTest f x = f (oneRelative x) := rfl

theorem transport_support (f : OPE.RelativeTest 1) :
    tsupport (transportTest f) ⊆ oneRelative ⁻¹' tsupport f := by
  apply closure_minimal
  · intro x hx
    exact subset_closure (show oneRelative x ∈ Function.support f from hx)
  · exact (isClosed_tsupport f).preimage oneRelative.continuous

theorem transport_off_zero (f : OPE.RelativeTest 1) (hf : OPE.MultiOffDiagonal f) :
    (0:Spacetime) ∉ tsupport (transportTest f) := by
  intro hz
  have h := hf.2 _ (transport_support f hz)
  exact h.1 0 (by simp)

theorem transport_seminorm (f : OPE.RelativeTest 1) (k n : ℕ) :
    SchwartzMap.seminorm ℂ k n (transportTest f) ≤ SchwartzMap.seminorm ℂ k n f := by
  apply SchwartzMap.seminorm_le_bound ℂ k n _ (by positivity)
  intro x
  change ‖x‖^k * ‖iteratedFDeriv ℝ n (f ∘ oneRelative) x‖ ≤ _
  rw [oneRelative.norm_iteratedFDeriv_comp_right, ← oneRelative.norm_map x]
  exact SchwartzMap.le_seminorm ℂ k n f (oneRelative x)

/-- Actual fixed continuous coefficient in the verifier's own binary
relative OPE test space. Only this scalar leading row is constructed. -/
def referenceCLM (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) :
    OPE.RelativeTest 1 →L[ℂ] ℂ :=
  (kineticCLM G mu).comp transportTest

def reference (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) :
    OPE.MultiDistribution 1 := (referenceCLM G mu).toLinearMap

theorem scalar_local (mu : RenormalizationScale) :
    OPE.IsLocalMultiDistribution ((extensionCLM mu).comp transportTest).toLinearMap := by
  intro K hK
  let L := oneRelative ⁻¹' K
  have hL : IsCompact L :=
    (oneRelative.toContinuousLinearEquiv.toHomeomorph.isCompact_preimage).2 hK
  let A := nearConstant mu
  let B := ((radius mu)^8)⁻¹ * volume.real L
  have hA : 0 ≤ A := nearConstant_nonneg mu
  have hB : 0 ≤ B := by dsimp [B]; positivity
  refine ⟨5,A+B,by positivity,?_⟩
  intro f hf
  have hs : tsupport (transportTest f) ⊆ L :=
    (transport_support f).trans (preimage_mono hf)
  change ‖extensionCLM mu (transportTest f)‖ ≤ _
  have h0 : SchwartzMap.seminorm ℂ 0 0 f ≤
      ∑ j ∈ Finset.range 6, SchwartzMap.seminorm ℂ 0 j f :=
    Finset.single_le_sum (fun j _ => apply_nonneg _ _) (by decide)
  have h5 : SchwartzMap.seminorm ℂ 0 5 f ≤
      ∑ j ∈ Finset.range 6, SchwartzMap.seminorm ℂ 0 j f :=
    Finset.single_le_sum (fun j _ => apply_nonneg _ _) (by decide)
  calc
    _ ≤ A * SchwartzMap.seminorm ℂ 0 5 (transportTest f) +
        B * SchwartzMap.seminorm ℂ 0 0 (transportTest f) :=
      local_order_bound mu L hL _ hs
    _ ≤ A * (∑ j ∈ Finset.range 6, SchwartzMap.seminorm ℂ 0 j f) +
        B * (∑ j ∈ Finset.range 6, SchwartzMap.seminorm ℂ 0 j f) :=
      add_le_add (mul_le_mul_of_nonneg_left ((transport_seminorm f 0 5).trans h5) hA)
        (mul_le_mul_of_nonneg_left ((transport_seminorm f 0 0).trans h0) hB)
    _ = _ := by ring

theorem reference_local (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) :
    OPE.IsLocalMultiDistribution (reference G mu) := by
  intro K hK
  obtain ⟨N,C,hC,h⟩ := scalar_local mu K hK
  let c : ℂ := (3*(G.dimension:ℝ)/Real.pi^4:ℝ)
  refine ⟨N,‖c‖*C,by positivity,?_⟩
  intro f hf
  change ‖c * extensionCLM mu (transportTest f)‖ ≤ _
  rw [norm_mul,mul_assoc]
  exact mul_le_mul_of_nonneg_left (h f hf) (norm_nonneg _)

theorem reference_separated (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale)
    (f : OPE.RelativeTest 1) (hf : OPE.MultiOffDiagonal f) :
    reference G mu f = ∫ x, FreeCurvatureReference.kineticWick G x • f (oneRelative x) := by
  exact kinetic_separated G mu (transportTest f) (transport_off_zero f hf)

theorem square_smul (s : ℝ) (x : Spacetime) :
    euclideanSquare (s • x) = s^2 * euclideanSquare x := by
  unfold euclideanSquare
  simp only [Pi.smul_apply,smul_eq_mul,mul_pow,Finset.mul_sum]

theorem kernel_smul (s : ℝ) (x : Spacetime) :
    kernel (s • x) = (s^8)⁻¹ * kernel x := by
  unfold kernel
  rw [square_smul,mul_pow,mul_inv,← pow_mul]

theorem dilation_transport_apply (s : ℝ) (hs : s ≠ 0)
    (f : OPE.RelativeTest 1) (x : Spacetime) :
    transportTest (OPE.dilateRelative s f) x =
      (((s^4)⁻¹:ℝ):ℂ) * transportTest f (s⁻¹ • x) := by
  rw [transportTest_apply,OPE.dilateRelative_apply hs,transportTest_apply,← map_smul]
  norm_num [inv_pow]

/-- Dilated separated tests still vanish near the contact point. -/
theorem dilated_off_zero (s : ℝ) (hs : s ≠ 0) (f : OPE.RelativeTest 1)
    (hf : OPE.MultiOffDiagonal f) :
    (0:Spacetime) ∉ tsupport (transportTest (OPE.dilateRelative s f)) := by
  have ht := transport_off_zero f hf
  have hsupp : tsupport (transportTest (OPE.dilateRelative s f)) ⊆
      (fun x : Spacetime => s⁻¹ • x) ⁻¹' tsupport (transportTest f) := by
    apply closure_minimal
    · intro x hx
      apply subset_closure
      intro hz
      exact hx (by rw [dilation_transport_apply s hs f x,hz,mul_zero])
    · exact (isClosed_tsupport (transportTest f)).preimage (by fun_prop : Continuous (fun x : Spacetime => s⁻¹ • x))
  intro h0
  exact ht (by simpa using hsupp h0)

/-- Exact degree-eight scaling on the separated test class, using the
actual Haar change of variables in four dimensions. -/
theorem separated_scaling (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale)
    (s : ℝ) (hs : 0 < s) (f : OPE.RelativeTest 1) (hf : OPE.MultiOffDiagonal f) :
    reference G mu (OPE.dilateRelative s f) =
      (((s^8)⁻¹:ℝ):ℂ) * reference G mu f := by
  let c : ℂ := (3*(G.dimension:ℝ)/Real.pi^4:ℝ)
  let F := fun x => kernel x • transportTest f x
  change c • extensionCLM mu (transportTest (OPE.dilateRelative s f)) =
      _ * (c • extensionCLM mu (transportTest f))
  simp only [extensionCLM_apply]
  rw [separated mu _ (dilated_off_zero s hs.ne' f hf),
    separated mu _ (transport_off_zero f hf)]
  have he : (fun x => kernel x • transportTest (OPE.dilateRelative s f) x) =
      fun x => (((s^12)⁻¹:ℝ):ℂ) * F (s⁻¹ • x) := by
    funext x
    rw [dilation_transport_apply s hs.ne',show kernel x = (s^8)⁻¹ * kernel (s⁻¹ • x) by
      rw [kernel_smul]
      field_simp]
    unfold F
    push_cast
    simp [smul_eq_mul,inv_pow]
    field_simp
  rw [he,integral_const_mul,Measure.integral_comp_inv_smul_of_nonneg volume F hs.le]
  have hd : Module.finrank ℝ Spacetime = 4 := by simp [Spacetime]
  rw [hd]
  simp [F,smul_eq_mul]
  field_simp

#print axioms transport_support
#print axioms transport_seminorm
#print axioms reference_local
#print axioms reference_separated
#print axioms separated_scaling

end YangMills.V2Review.KineticOPEBridge
