import YangMills.V2Review.FreeCurvatureAllDirections
import YangMills.V2Review.ContactTaylorRemainder
import Mathlib.Analysis.SpecialFunctions.Pow.Integral

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticContactExtension
open Perturbative MeasureTheory Set ContactTaylorRemainder
open scoped Topology

/-- The radial scalar of engineering dimension eight. Its assigned point
value at zero is immaterial to the genuinely integrable subtracted pairing. -/
def kernel (x : Spacetime) : ℝ := ((euclideanSquare x)^4)⁻¹

def radius (mu : RenormalizationScale) : ℝ := mu.val⁻¹

/-- Fixed radial subtraction region, determined solely by the
renormalization scale. This is one specified position-space convention;
no equivalence to MS-bar or full Ward restoration is presumed. -/
def cut (mu : RenormalizationScale) : Set Spacetime :=
  {x | euclideanSquare x ≤ (radius mu)^2}

theorem radius_pos (mu : RenormalizationScale) : 0 < radius mu := inv_pos.mpr mu.property

theorem square_continuous : Continuous (euclideanSquare : Spacetime → ℝ) := by
  unfold euclideanSquare
  fun_prop

theorem norm_square_le (x : Spacetime) : ‖x‖^2 ≤ euclideanSquare x := by
  have hs : 0 ≤ euclideanSquare x := euclideanSquare_nonnegative x
  have h : ‖x‖ ≤ Real.sqrt (euclideanSquare x) := by
    apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).2
    intro i
    have hi : (x i)^2 ≤ euclideanSquare x :=
      Finset.single_le_sum (fun j _ => sq_nonneg (x j)) (Finset.mem_univ i)
    rw [Real.norm_eq_abs]
    apply (sq_le_sq₀ (abs_nonneg _) (Real.sqrt_nonneg _)).mp
    simpa only [sq_abs, Real.sq_sqrt hs] using hi
  rw [← Real.sq_sqrt hs]
  exact (sq_le_sq₀ (norm_nonneg _) (Real.sqrt_nonneg _)).mpr h

theorem cut_closed (mu : RenormalizationScale) : IsClosed (cut mu) :=
  isClosed_le square_continuous continuous_const

theorem cut_compact (mu : RenormalizationScale) : IsCompact (cut mu) := by
  refine (isCompact_closedBall (0:Spacetime) (radius mu)).of_isClosed_subset (cut_closed mu) ?_
  intro x hx
  change euclideanSquare x ≤ (radius mu)^2 at hx
  rw [Metric.mem_closedBall,dist_zero_right]
  nlinarith [norm_square_le x, norm_nonneg x, radius_pos mu]

theorem kernel_nonneg (x : Spacetime) : 0 ≤ kernel x := by
  unfold kernel
  positivity

theorem kernel_measurable : Measurable kernel := by
  exact (square_continuous.measurable.pow_const (4:ℕ)).inv

theorem kernel_bound (x : Spacetime) : kernel x ≤ (‖x‖^8)⁻¹ := by
  by_cases hx : x = 0
  · subst x
    simp [kernel]
  · have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx
    have hS : ‖x‖^8 ≤ (euclideanSquare x)^4 := by
      rw [show ‖x‖^8 = (‖x‖^2)^4 by ring]
      exact pow_le_pow_left₀ (by positivity) (norm_square_le x) 4
    unfold kernel
    exact inv_anti₀ (by positivity) hS

def singularMajorant (x : Spacetime) : ℝ := ‖x‖^(-3:ℝ)

theorem majorant_nonneg (x : Spacetime) : 0 ≤ singularMajorant x :=
  Real.rpow_nonneg (norm_nonneg _) _

theorem majorant_local : LocallyIntegrable singularMajorant volume := by
  have hd : Module.finrank ℝ Spacetime = 4 := by simp [Spacetime]
  refine locallyIntegrable_of_norm_le_rpow (μ := volume) (f := singularMajorant)
    (C := 1) (α := (3:ℝ)) ?_ ?_ ?_ ?_
  · rw [hd]; norm_num
  · rw [hd]; norm_num
  · exact ae_of_all _ (fun x => by rw [Real.norm_eq_abs,abs_of_nonneg (majorant_nonneg x),one_mul]; rfl)
  · have he : singularMajorant = fun x : Spacetime => (‖x‖^3)⁻¹ := by
      funext x
      unfold singularMajorant
      rw [Real.rpow_neg (norm_nonneg _), show (3:ℝ) = (3:ℕ) by norm_num,Real.rpow_natCast]
    rw [he]
    exact (continuous_norm.measurable.pow_const (3:ℕ)).inv.aestronglyMeasurable

theorem weighted_remainder_bound (f : TestFunction) (x : Spacetime) :
    ‖kernel x • remainder f x‖ ≤ SchwartzMap.seminorm ℂ 0 5 f * singularMajorant x := by
  by_cases hx : x = 0
  · subst x
    simp [kernel,singularMajorant]
    positivity
  · have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx
    rw [norm_smul,Real.norm_eq_abs,abs_of_nonneg (kernel_nonneg x)]
    calc
      _ ≤ ((‖x‖^8)⁻¹) * (SchwartzMap.seminorm ℂ 0 5 f * ‖x‖^5) :=
        mul_le_mul (kernel_bound x) (remainder_bound f x) (norm_nonneg _) (by positivity)
      _ = _ := by
        unfold singularMajorant
        rw [Real.rpow_neg hn.le, show (3:ℝ) = (3:ℕ) by norm_num, Real.rpow_natCast]
        field_simp

theorem weighted_remainder_local (f : TestFunction) :
    LocallyIntegrable (fun x => kernel x • remainder f x) volume := by
  have hd : Module.finrank ℝ Spacetime = 4 := by simp [Spacetime]
  refine locallyIntegrable_of_norm_le_rpow (μ := volume) (f := fun x => kernel x • remainder f x)
    (C := SchwartzMap.seminorm ℂ 0 5 f) (α := (3:ℝ)) ?_ ?_ ?_ ?_
  · rw [hd]; norm_num
  · rw [hd]; norm_num
  · exact ae_of_all _ (weighted_remainder_bound f)
  · exact (kernel_measurable.smul (f.continuous.sub (jet_continuous f)).measurable).aestronglyMeasurable

theorem kernel_far_bound (mu : RenormalizationScale) (x : Spacetime) (hx : x ∉ cut mu) :
    kernel x ≤ ((radius mu)^8)⁻¹ := by
  have h : (radius mu)^2 < euclideanSquare x := lt_of_not_ge hx
  unfold kernel
  rw [show (radius mu)^8 = ((radius mu)^2)^4 by ring]
  exact inv_anti₀ (by positivity [radius_pos mu]) (pow_le_pow_left₀ (by positivity) h.le 4)

def nearPart (mu : RenormalizationScale) (f : TestFunction) (x : Spacetime) : ℂ :=
  (cut mu).indicator (fun y => kernel y • remainder f y) x

def farPart (mu : RenormalizationScale) (f : TestFunction) (x : Spacetime) : ℂ :=
  (cut mu)ᶜ.indicator (fun y => kernel y • f y) x

theorem near_integrable (mu : RenormalizationScale) (f : TestFunction) :
    Integrable (nearPart mu f) :=
  ((locallyIntegrable_iff.mp (weighted_remainder_local f)) _ (cut_compact mu)).integrable_indicator
    (cut_closed mu).measurableSet

theorem far_integrable (mu : RenormalizationScale) (f : TestFunction) :
    Integrable (farPart mu f) := by
  unfold farPart
  apply (f.integrable.norm.const_mul ((radius mu)^8)⁻¹).mono'
  · exact ((kernel_measurable.smul f.continuous.measurable).indicator
      (cut_closed mu).measurableSet.compl).aestronglyMeasurable
  · filter_upwards [] with x
    by_cases hx : x ∈ cut mu
    · rw [indicator_of_notMem (by simpa using hx)]
      simp
      positivity
    · rw [indicator_of_mem hx, norm_smul, Real.norm_eq_abs, abs_of_nonneg (kernel_nonneg x)]
      exact mul_le_mul_of_nonneg_right (kernel_far_bound mu x hx) (norm_nonneg _)

def density (mu : RenormalizationScale) (f : TestFunction) (x : Spacetime) : ℂ :=
  nearPart mu f x + farPart mu f x

theorem density_integrable (mu : RenormalizationScale) (f : TestFunction) :
    Integrable (density mu f) := (near_integrable mu f).add (far_integrable mu f)

theorem density_add (mu : RenormalizationScale) (f g : TestFunction) :
    density mu (f+g) = density mu f + density mu g := by
  funext x
  unfold density nearPart farPart
  by_cases hx : x ∈ cut mu
  · simp [hx,remainder,jet_add,smul_add]
    ring
  · simp [hx,smul_add]

theorem density_smul (mu : RenormalizationScale) (c : ℂ) (f : TestFunction) :
    density mu (c • f) = c • density mu f := by
  funext x
  unfold density nearPart farPart
  by_cases hx : x ∈ cut mu
  · simp [hx,remainder,jet_smul,smul_sub,smul_comm]; ring
  · simp [hx,smul_comm]; ring

/-- Actual linear extension on every Schwartz test; the integral is
proved integrable before any linearity claim. -/
def extension (mu : RenormalizationScale) : TestFunction →ₗ[ℂ] ℂ where
  toFun f := ∫ x, density mu f x
  map_add' f g := by
    rw [density_add mu f g]
    exact integral_add (density_integrable mu f) (density_integrable mu g)
  map_smul' c f := by
    rw [density_smul mu c f]
    exact integral_smul c (density mu f)

/-- Genuine equality with the separated kernel, not merely a fit on
a sample set of momentum/position tests. -/
theorem separated (mu : RenormalizationScale) (f : TestFunction)
    (hf : (0:Spacetime) ∉ tsupport f) :
    extension mu f = ∫ x, kernel x • f x := by
  change (∫ x, density mu f x) = _
  apply integral_congr_ae
  filter_upwards [] with x
  have hj := jet_zero_off_origin f hf x
  unfold density nearPart farPart
  by_cases hx : x ∈ cut mu <;> simp [hx,remainder,hj]

theorem separated_integrable (mu : RenormalizationScale) (f : TestFunction)
    (hf : (0:Spacetime) ∉ tsupport f) : Integrable (fun x => kernel x • f x) := by
  convert density_integrable mu f using 1
  funext x
  have hj := jet_zero_off_origin f hf x
  unfold density nearPart farPart
  by_cases hx : x ∈ cut mu <;> simp [hx,remainder,hj]

/-- Fixed leading kinetic-density extension using the exact group
coefficient already proved on all separated positions. -/
def kineticExtension (G : CompactSimpleGaugeGroup) (mu : RenormalizationScale) :
    TestFunction →ₗ[ℂ] ℂ :=
  ((3*(G.dimension:ℝ)/Real.pi^4:ℝ):ℂ) • extension mu

#print axioms norm_square_le
#print axioms weighted_remainder_bound
#print axioms near_integrable
#print axioms far_integrable
#print axioms extension
#print axioms separated
#print axioms separated_integrable
#print axioms kineticExtension

end YangMills.V2Review.KineticContactExtension
