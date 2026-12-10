import YangMills.V2Review.ContactScalar
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.FreePositionReference
open Perturbative MeasureTheory Set Filter
open scoped Topology Interval
open ContactScalar

/-- The Fourier phase in the existing action convention. -/
def phase (x p : Spacetime) : ℂ :=
  Complex.exp (-Complex.I * (euclideanPair x p : ℂ))

def positionHeat (t : ℝ) (x : Spacetime) : ℝ :=
  Real.exp (-euclideanSquare x / (4*t)) / (16*Real.pi^2*t^2)

/-- A one-dimensional Gaussian with the original unscaled Fourier phase. -/
theorem gaussian_one (t y : ℝ) (ht : 0 < t) :
    (∫ p : ℝ, Complex.exp (-Complex.I * (y:ℂ)*(p:ℂ)) *
      Complex.exp (-(t:ℂ)*(p:ℂ)^2)) =
      ((Real.sqrt (Real.pi/t) * Real.exp (-y^2/(4*t)) : ℝ) : ℂ) := by
  have h := fourierIntegral_gaussian (b := (t:ℂ)) (by simpa using ht) (-(y:ℂ))
  have he : (fun p : ℝ => Complex.exp (-Complex.I * (y:ℂ)*(p:ℂ)) *
      Complex.exp (-(t:ℂ)*(p:ℂ)^2)) =
      (fun p : ℝ => Complex.exp (Complex.I * (-(y:ℂ))*(p:ℂ)) *
      Complex.exp (-(t:ℂ)*(p:ℂ)^2)) := by
    funext p
    congr 2
    ring
  rw [he,h]
  have hs : ((Real.pi : ℂ)/(t:ℂ))^(1/2:ℂ) = (Real.sqrt (Real.pi/t):ℂ) := by
    rw [Real.sqrt_eq_rpow, Complex.ofReal_cpow (by positivity : 0 ≤ Real.pi/t)]
    push_cast
    rfl
  rw [hs, Complex.ofReal_mul, Complex.ofReal_exp]
  congr 2
  push_cast
  ring

theorem phase_norm (x p : Spacetime) : ‖phase x p‖ = 1 := by
  simp [phase, Complex.norm_exp, Complex.mul_re]

theorem gaussian_integrable (t : ℝ) (x : Spacetime) (ht : 0 < t) :
    Integrable (fun p => phase x p * (heat t p : ℂ)) := by
  refine (heat_integrable t ht).mono' ?_ ?_
  · unfold phase heat euclideanPair euclideanSquare
    exact Continuous.aestronglyMeasurable (by fun_prop)
  · filter_upwards [] with p
    rw [norm_mul, phase_norm, one_mul, Complex.norm_real, Real.norm_eq_abs]
    exact (abs_of_nonneg (Real.exp_pos _).le).le

/-- The actual four-dimensional inverse Fourier integral of the V1
Gaussian. No nonperturbative or candidate-dependent data. -/
theorem gaussian_fourier (t : ℝ) (x : Spacetime) (ht : 0 < t) :
    (∫ p : Spacetime, phase x p * (heat t p : ℂ)) /
      (2*Real.pi : ℂ)^4 = (positionHeat t x : ℂ) := by
  have hp (p : Spacetime) :
      phase x p * (heat t p : ℂ) =
        ∏ i : Fin 4, (Complex.exp (-Complex.I * (x i : ℂ)*(p i : ℂ)) *
          Complex.exp (-(t:ℂ)*(p i : ℂ)^2)) := by
    unfold phase heat euclideanPair euclideanSquare
    rw [Complex.ofReal_exp, Finset.prod_mul_distrib, ← Complex.exp_sum, ← Complex.exp_sum]
    push_cast
    rw [Finset.mul_sum, Finset.mul_sum]
    congr 2 <;> apply Finset.sum_congr rfl <;> intro i _ <;> ring
  simp_rw [hp]
  have hi := integral_fintype_prod_volume_eq_prod (ι := Fin 4)
    (E := fun _ : Fin 4 => ℝ)
    (fun i p => Complex.exp (-Complex.I * (x i : ℂ)*(p:ℂ)) *
      Complex.exp (-(t:ℂ)*(p:ℂ)^2))
  rw [hi]
  simp_rw [gaussian_one t _ ht]
  rw [← Complex.ofReal_prod, Finset.prod_mul_distrib, Finset.prod_const,
    Finset.card_univ, Fintype.card_fin, ← Real.exp_sum]
  rw [show (Real.sqrt (Real.pi/t))^4 = ((Real.sqrt (Real.pi/t))^2)^2 by ring,
    Real.sq_sqrt (by positivity : 0 ≤ Real.pi/t)]
  have he : (∑ i : Fin 4, -(x i)^2/(4*t)) = -euclideanSquare x/(4*t) := by
    unfold euclideanSquare
    rw [← Finset.sum_div, Finset.sum_neg_distrib]
  rw [he]
  unfold positionHeat
  push_cast
  field_simp
  <;> ring

#print axioms gaussian_one
#print axioms gaussian_integrable
#print axioms gaussian_fourier



/-- Inverse Fourier transform of the actual V1 covariance with both
positive cutoff scales. -/
def positionCov (r u : ℝ) (x : Spacetime) : ℂ :=
  (∫ p : Spacetime, phase x p * (cov r u p : ℂ)) / (2*Real.pi : ℂ)^4

theorem covariance_heat (r u : ℝ) (hr : 0 < r) (hru : r ≤ u) (x : Spacetime) :
    positionCov r u x = ((∫ t in u⁻¹^2..r⁻¹^2, positionHeat t x) : ℝ) := by
  have hu := hr.trans_le hru
  let a := u⁻¹^2
  let b := r⁻¹^2
  have ha : 0 < a := by dsimp [a]; positivity
  have hb : 0 < b := by dsimp [b]; positivity
  have hab : a ≤ b := by
    dsimp [a,b]
    exact pow_le_pow_left₀ (by positivity) ((inv_le_inv₀ hu hr).2 hru) 2
  let m := volume.restrict (Ioc a b)
  haveI : IsFiniteMeasure m := by dsimp [m]; infer_instance
  have hInt : Integrable (fun z : ℝ × Spacetime => phase x z.2 * (heat z.1 z.2 : ℂ))
      (m.prod volume) := by
    have hdom : Integrable (fun z : ℝ × Spacetime => (1:ℝ) * heat a z.2) (m.prod volume) :=
      (integrable_const (μ := m) (1:ℝ)).mul_prod (heat_integrable a ha)
    apply hdom.mono' (Continuous.aestronglyMeasurable (by unfold phase heat euclideanPair euclideanSquare; fun_prop))
    have he : ∀ᵐ z : ℝ × Spacetime ∂(m.prod volume), z.1 ∈ Ioc a b :=
      (Measure.ae_prod_iff_ae_ae (measurableSet_Ioc.preimage measurable_fst)).2
        ((ae_restrict_mem (μ := volume) measurableSet_Ioc).mono fun _ hx => ae_of_all _ fun _ => hx)
    filter_upwards [he] with z hz
    rw [norm_mul, phase_norm, one_mul, Complex.norm_real, Real.norm_eq_abs]
    unfold heat
    rw [abs_of_pos (Real.exp_pos _), one_mul]
    apply Real.exp_le_exp.mpr
    have hx := euclideanSquare_nonnegative z.2
    nlinarith [mul_nonneg (sub_nonneg.mpr hz.1.le) hx]
  unfold positionCov
  simp_rw [cov_integral r u hr hu, ← intervalIntegral.integral_ofReal,
    ← intervalIntegral.integral_const_mul]
  change (∫ p : Spacetime, ∫ t in a..b, phase x p * (heat t p : ℂ)) /
    (2*Real.pi : ℂ)^4 = ∫ t in a..b, (positionHeat t x : ℂ)
  simp_rw [intervalIntegral.integral_of_le hab]
  rw [integral_integral_swap (μ := volume) (ν := m)
    (f := fun p t => phase x p * (heat t p : ℂ)) (by exact hInt.swap)]
  rw [← integral_div]
  apply integral_congr_ae
  filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioc] with t ht
  exact gaussian_fourier t x (ha.trans ht.1)

/-- Closed-form separated position covariance for the exact two-cutoff
exponential prescription. No gauge-invariant continuum existence inferred. -/
theorem covariance_formula (r u : ℝ) (hr : 0 < r) (hru : r ≤ u)
    (x : Spacetime) (hx : 0 < euclideanSquare x) :
    positionCov r u x =
      (((Real.exp (-euclideanSquare x*r^2/4) -
          Real.exp (-euclideanSquare x*u^2/4)) /
        (4*Real.pi^2*euclideanSquare x) : ℝ) : ℂ) := by
  have hu := hr.trans_le hru
  rw [covariance_heat r u hr hru x]
  congr 1
  let S := euclideanSquare x
  let a := u⁻¹^2
  let b := r⁻¹^2
  have ha : 0 < a := by dsimp [a]; positivity
  have hab : a ≤ b := by dsimp [a,b]; exact pow_le_pow_left₀ (by positivity) ((inv_le_inv₀ hu hr).2 hru) 2
  let F := fun t : ℝ => Real.exp (-S/(4*t)) / (4*Real.pi^2*S)
  have hd (t : ℝ) (ht : t ∈ [[a,b]]) :
      HasDerivAt F (positionHeat t x) t := by
    rw [uIcc_of_le hab] at ht
    have hpos := ha.trans_le ht.1
    have hden : 4*t ≠ 0 := by positivity
    have h1 := (hasDerivAt_const t (-S)).div ((hasDerivAt_id t).const_mul 4) hden
    have h2 := h1.exp.div_const (4*Real.pi^2*S)
    convert! h2 using 1 <;> try rfl
    change Real.exp (-S/(4*t))/(16*Real.pi^2*t^2) =
      Real.exp (-S/(4*t)) * ((0*(4*t)-(-S)*(4*1))/(4*t)^2) / (4*Real.pi^2*S)
    have hS : S ≠ 0 := hx.ne'
    field_simp
    <;> ring
  have hc : ContinuousOn (fun t : ℝ => positionHeat t x) [[a,b]] := by
    rw [uIcc_of_le hab]
    unfold positionHeat
    apply ContinuousOn.div
    · exact Real.continuous_exp.comp_continuousOn
        (continuousOn_const.div (by fun_prop) (fun t ht => by
          have := ha.trans_le ht.1
          positivity))
    · fun_prop
    · intro t ht
      have := ha.trans_le ht.1
      positivity
  change (∫ t in a..b, positionHeat t x) = _
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hc.intervalIntegrable]
  dsimp [F,a,b,S]
  rw [show -euclideanSquare x / (4*(r⁻¹^2)) =
      -euclideanSquare x*r^2/4 by field_simp,
    show -euclideanSquare x / (4*(u⁻¹^2)) =
      -euclideanSquare x*u^2/4 by field_simp]
  ring

#print axioms covariance_heat
#print axioms covariance_formula



/-- The fixed massless free-position kernel at the UV shore. -/
def uvPosition (r : ℝ) (x : Spacetime) : ℝ :=
  Real.exp (-euclideanSquare x*r^2/4) / (4*Real.pi^2*euclideanSquare x)

/-- Fixed leading free Green kernel, not a candidate supplied reference. -/
def masslessPosition (x : Spacetime) : ℝ :=
  1 / (4*Real.pi^2*euclideanSquare x)

theorem covariance_uv_limit (r : ℝ) (hr : 0 < r)
    (x : Spacetime) (hx : 0 < euclideanSquare x) :
    Tendsto (fun u : ℝ => positionCov r u x) atTop (nhds (uvPosition r x : ℂ)) := by
  have hpow : Tendsto (fun u : ℝ => u^2) atTop atTop :=
    tendsto_pow_atTop (by norm_num)
  have hneg : -(euclideanSquare x)/4 < 0 := by linarith
  have he : Tendsto (fun u : ℝ => Real.exp (-euclideanSquare x*u^2/4)) atTop (nhds 0) := by
    have h := Real.tendsto_exp_atBot.comp ((tendsto_const_mul_atBot_of_neg hneg).2 hpow)
    apply h.congr'
    filter_upwards [] with u
    change Real.exp (-(euclideanSquare x)/4*u^2) = Real.exp (-euclideanSquare x*u^2/4)
    congr 1
    ring
  have hmain : Tendsto (fun u : ℝ =>
      (Real.exp (-euclideanSquare x*r^2/4) - Real.exp (-euclideanSquare x*u^2/4)) /
        (4*Real.pi^2*euclideanSquare x)) atTop (nhds (uvPosition r x)) := by
    have hconst : Tendsto (fun _ : ℝ => Real.exp (-euclideanSquare x*r^2/4))
      atTop (nhds (Real.exp (-euclideanSquare x*r^2/4))) := tendsto_const_nhds
    simpa [uvPosition] using (hconst.sub he).div_const (4*Real.pi^2*euclideanSquare x)
  apply (Complex.continuous_ofReal.continuousAt.tendsto.comp hmain).congr'
  filter_upwards [eventually_ge_atTop r] with u hu
  exact (covariance_formula r u hr hu x hx).symm

theorem uv_ir_limit (x : Spacetime) :
    Tendsto (fun r : ℝ => uvPosition r x) (nhdsWithin 0 (Ioi 0))
      (nhds (masslessPosition x)) := by
  have hc : Continuous (fun r : ℝ => uvPosition r x) := by
    unfold uvPosition
    fun_prop
  have h0 : uvPosition 0 x = masslessPosition x := by simp [uvPosition,masslessPosition]
  rw [← h0]
  exact hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds

theorem massless_pos (x : Spacetime) (hx : 0 < euclideanSquare x) :
    0 < masslessPosition x := by unfold masslessPosition; positivity

#print axioms covariance_uv_limit
#print axioms uv_ir_limit
#print axioms massless_pos

end YangMills.V2Review.FreePositionReference
