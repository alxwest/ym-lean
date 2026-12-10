import YangMills.V2Review.KineticContactScale
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false

noncomputable section
namespace YangMills.V2Review.KineticRadialMoments
open MeasureTheory Set Metric Perturbative KineticContactExtension KineticContactScale
open scoped Topology

abbrev E4 := EuclideanSpace ℝ (Fin 4)

/-- Use the genuine Euclidean radial length, not the ambient Pi sup norm. -/
def radialLength (x : Spacetime) : ℝ := Real.sqrt (euclideanSquare x)

theorem radial_ofLp (x : E4) : radialLength x.ofLp = ‖x‖ := by
  unfold radialLength euclideanSquare
  rw [← EuclideanSpace.real_norm_sq_eq, Real.sqrt_sq (norm_nonneg _)]

theorem radial_sq (x : Spacetime) : radialLength x ^ 2 = euclideanSquare x :=
  Real.sq_sqrt (euclideanSquare_nonnegative x)

theorem radial_nonneg (x : Spacetime) : 0 ≤ radialLength x := Real.sqrt_nonneg _

theorem radial_continuous : Continuous radialLength :=
  Real.continuous_sqrt.comp square_continuous

theorem radial_pos_of_ne_zero (x : Spacetime) (hx : x ≠ 0) : 0 < radialLength x :=
  Real.sqrt_pos.2 ((pow_pos (norm_pos_iff.mpr hx) 2).trans_le (norm_square_le x))

theorem ball_volume_real :
    (volume : Measure E4).real (ball 0 1) = Real.pi^2/2 := by
  have he := InnerProductSpace.volume_ball_of_dim_even (E := E4)
    (k := 2) (by simp) (0:E4) 1
  simp only [measureReal_def, he, ENNReal.ofReal_one, one_pow, one_mul]
  rw [ENNReal.toReal_ofReal (by positivity)]
  norm_num

/-- Exact polar integration in the original coordinate Lebesgue measure.
The factor 2*pi^2 comes from the four-dimensional unit sphere. -/
theorem radial_integral (f : ℝ → ℝ) :
    (∫ x : Spacetime, f (radialLength x)) =
      2*Real.pi^2 * ∫ r in Ioi (0:ℝ), r^3 * f r := by
  have he := (PiLp.volume_preserving_ofLp (Fin 4)).integral_comp'
    (f := (MeasurableEquiv.toLp 2 Spacetime).symm)
    (fun x : Spacetime => f (radialLength x))
  rw [← he]
  change (∫ x : E4, f (radialLength x.ofLp)) = _
  simp_rw [radial_ofLp]
  rw [integral_fun_norm_addHaar volume f,ball_volume_real]
  norm_num
  ring

def annulus (a b : ℝ) : Set Spacetime := {x | radialLength x ∈ Ioc a b}

theorem annulus_measurable (a b : ℝ) : MeasurableSet (annulus a b) :=
  measurableSet_Ioc.preimage radial_continuous.measurable

theorem cut_mem_iff (mu : RenormalizationScale) (x : Spacetime) :
    x ∈ cut mu ↔ radialLength x ≤ radius mu := by
  change euclideanSquare x ≤ radius mu ^ 2 ↔ _
  rw [← radial_sq]
  exact sq_le_sq₀ (radial_nonneg _) (radius_pos mu).le

theorem cut_diff_eq (mu nu : RenormalizationScale) :
    cut mu \ cut nu = annulus (radius nu) (radius mu) := by
  ext x
  simp [annulus,cut_mem_iff,not_le, and_comm]

/-- Exact radial integration on an annulus, including its chosen endpoint
conventions. This is independent of all field and Ward witnesses. -/
theorem radial_annulus (a b : ℝ) (ha : 0 < a) (hab : a ≤ b) (f : ℝ → ℝ) :
    (∫ x in annulus a b, f (radialLength x)) =
      2*Real.pi^2 * ∫ r in a..b, r^3 * f r := by
  rw [← integral_indicator (annulus_measurable a b)]
  have he : (annulus a b).indicator (fun x => f (radialLength x)) =
      fun x => (Ioc a b).indicator f (radialLength x) := rfl
  rw [he,radial_integral,intervalIntegral.integral_of_le hab]
  congr 1
  have hset : Ioc a b ⊆ Ioi (0:ℝ) := fun r hr => ha.trans hr.1
  calc
    _ = ∫ r in Ioi (0:ℝ), (Ioc a b).indicator (fun r => r^3*f r) r := by
      apply setIntegral_congr_fun measurableSet_Ioi
      intro r _
      by_cases hr : r ∈ Ioc a b <;> simp [hr]
    _ = _ := by rw [integral_indicator measurableSet_Ioc, Measure.restrict_restrict_of_subset hset]

/-- The three radial moments of degrees zero, two and four in the
fourth-order contact jet. -/
def moment (k : ℕ) (a b : ℝ) : ℝ :=
  ∫ x in annulus a b, kernel x * euclideanSquare x ^ k

theorem moment_eq (k : ℕ) (a b : ℝ) (ha : 0 < a) (hab : a ≤ b) :
    moment k a b = 2*Real.pi^2 * ∫ r in a..b, r^3 * ((r^2)^4)⁻¹ * (r^2)^k := by
  unfold moment
  have he : (fun x => kernel x * euclideanSquare x^k) =
      fun x => (((radialLength x)^2)^4)⁻¹ * ((radialLength x)^2)^k := by
    funext x
    rw [radial_sq]
    rfl
  rw [he,radial_annulus a b ha hab (fun r => ((r^2)^4)⁻¹ * (r^2)^k)]
  congr 1
  apply intervalIntegral.integral_congr
  intro r _
  ring

theorem moment_zero (a b : ℝ) (ha : 0 < a) (hab : a ≤ b) :
    moment 0 a b = (Real.pi^2/2)*((a^4)⁻¹-(b^4)⁻¹) := by
  rw [moment_eq 0 a b ha hab]
  have he : (∫ r in a..b, r^3*((r^2)^4)⁻¹*(r^2)^0) =
      ∫ r in a..b, r^(-5:ℤ) := by
    apply intervalIntegral.integral_congr
    intro r hr
    rw [uIcc_of_le hab] at hr
    have hp : 0 < r := ha.trans_le hr.1
    simp [zpow_neg]
    field_simp
  rw [he, integral_zpow (Or.inr ⟨by norm_num, by
    rw [uIcc_of_le hab]
    simp [ha.not_ge]⟩)]
  norm_num [zpow_neg]
  field_simp [ha.ne', (ha.trans_le hab).ne']
  <;> ring

theorem moment_two (a b : ℝ) (ha : 0 < a) (hab : a ≤ b) :
    moment 1 a b = Real.pi^2*((a^2)⁻¹-(b^2)⁻¹) := by
  rw [moment_eq 1 a b ha hab]
  have he : (∫ r in a..b, r^3*((r^2)^4)⁻¹*(r^2)^1) =
      ∫ r in a..b, r^(-3:ℤ) := by
    apply intervalIntegral.integral_congr
    intro r hr
    rw [uIcc_of_le hab] at hr
    have hp : 0 < r := ha.trans_le hr.1
    simp [zpow_neg]
    field_simp
  rw [he, integral_zpow (Or.inr ⟨by norm_num, by
    rw [uIcc_of_le hab]
    simp [ha.not_ge]⟩)]
  norm_num [zpow_neg]
  field_simp [ha.ne', (ha.trans_le hab).ne']
  <;> ring

theorem moment_four (a b : ℝ) (ha : 0 < a) (hab : a ≤ b) :
    moment 2 a b = 2*Real.pi^2*Real.log (b/a) := by
  rw [moment_eq 2 a b ha hab]
  have he : (∫ r in a..b, r^3*((r^2)^4)⁻¹*(r^2)^2) =
      ∫ r in a..b, 1/r := by
    apply intervalIntegral.integral_congr
    intro r hr
    rw [uIcc_of_le hab] at hr
    have hp : 0 < r := ha.trans_le hr.1
    field_simp
  rw [he,integral_one_div_of_pos ha (ha.trans_le hab)]

#print axioms radial_integral
#print axioms radial_annulus
#print axioms moment_zero
#print axioms moment_two
#print axioms moment_four

end YangMills.V2Review.KineticRadialMoments
