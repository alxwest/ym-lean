import YangMills.Renormalization
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

set_option warningAsError true
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.ContactScalar
open YangMills.Perturbative MeasureTheory Set Filter
open scoped Interval Topology

/-- Actual exponential covariance scalar, extended at zero momentum.
This is the V1 kernel, not a fitted perturbative reference. -/
def cov (r u : ℝ) (p : Spacetime) : ℝ :=
  if euclideanSquare p = 0 then r⁻¹ ^ 2 - u⁻¹ ^ 2
  else (exponentialRegulator u p - exponentialRegulator r p) / euclideanSquare p

theorem cov_eq_flow (s : CutoffScales) (p : Spacetime) :
    cov s.infrared s.ultraviolet p = flowCovariance s p := rfl

def heat (a : ℝ) (p : Spacetime) : ℝ :=
  Real.exp (-a * euclideanSquare p)

theorem heat_product (a : ℝ) (p : Spacetime) :
    heat a p = ∏ i : Fin 4, Real.exp (-a * (p i)^2) := by
  unfold heat euclideanSquare
  rw [Finset.mul_sum, Real.exp_sum]

theorem heat_integrable (a : ℝ) (ha : 0 < a) : Integrable (heat a) := by
  classical
  rw [show heat a = (fun p : Fin 4 → ℝ => ∏ i : Fin 4, Real.exp (-a * (p i)^2)) from funext (heat_product a)]
  exact Integrable.fintype_prod (μ := fun _ : Fin 4 => volume) (fun _ => integrable_exp_neg_mul_sq ha)

theorem heat_integral (a : ℝ) (ha : 0 < a) :
    (∫ p : Spacetime, heat a p) = Real.pi^2 / a^2 := by
  simp_rw [heat_product]
  change (∫ p : Fin 4 → ℝ, ∏ i : Fin 4, (fun x : ℝ => Real.exp (-a*x^2)) (p i)) = _
  calc
    _ = (∫ x : ℝ, Real.exp (-a*x^2)) ^ Fintype.card (Fin 4) :=
      integral_fintype_prod_volume_eq_pow (ι := Fin 4) (fun x : ℝ => Real.exp (-a*x^2))
    _ = _ := by
      rw [integral_gaussian, Fintype.card_fin]
      rw [show (Real.sqrt (Real.pi/a))^4 = ((Real.sqrt (Real.pi/a))^2)^2 by ring,
        Real.sq_sqrt (by positivity : 0 ≤ Real.pi/a)]
      ring

theorem cov_integral (r u : ℝ) (hr : 0 < r) (hu : 0 < u) (p : Spacetime) :
    cov r u p = ∫ t in u⁻¹^2..r⁻¹^2, heat t p := by
  unfold cov
  by_cases hp : euclideanSquare p = 0
  · simp [hp, heat]
  · rw [if_neg hp]
    let x := euclideanSquare p
    have hd (t : ℝ) : HasDerivAt (fun z : ℝ => -Real.exp (-z*x)/x) (heat t p) t := by
      have h := (((hasDerivAt_id t).neg.mul_const x).exp.neg.div_const x)
      convert! h using 1 <;> try rfl
      unfold heat
      dsimp [x]
      field_simp
    have hc : Continuous (fun t : ℝ => heat t p) := by unfold heat euclideanSquare; fun_prop
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hd t) (hc.intervalIntegrable _ _)]
    unfold exponentialRegulator
    have he (a : ℝ) (ha : a ≠ 0) : -(a⁻¹^2)*x = -x/a^2 := by field_simp
    rw [he r hr.ne', he u hu.ne']
    dsimp [x]
    ring

def density (r u : ℝ) (p : Spacetime) : ℝ :=
  -flowDerivativeKernel r p * cov r u p

def mass (r u : ℝ) : ℝ := ∫ p : Spacetime, density r u p

theorem density_eq (r u : ℝ) (hr : 0 < r) (hu : 0 < u) (p : Spacetime) :
    density r u p = (2/r^3) * ∫ t in u⁻¹^2..r⁻¹^2, heat (t+r⁻¹^2) p := by
  rw [density, cov_integral r u hr hu p]
  unfold flowDerivativeKernel exponentialRegulator
  rw [← intervalIntegral.integral_const_mul]
  have he (t : ℝ) : Real.exp (-euclideanSquare p/r^2) * heat t p = heat (t+r⁻¹^2) p := by
    unfold heat
    rw [← Real.exp_add]
    congr 1
    field_simp
    ring
  rw [show -(-2/r^3 * Real.exp (-euclideanSquare p/r^2)) =
      (2/r^3) * Real.exp (-euclideanSquare p/r^2) by ring]
  rw [← intervalIntegral.integral_const_mul]
  apply intervalIntegral.integral_congr
  intro t _
  dsimp only
  rw [mul_assoc, he]

/-- Exact positive-scale mass integral, using actual Fubini integrability. -/
theorem mass_formula (r u : ℝ) (hr : 0 < r) (hru : r ≤ u) :
    mass r u = Real.pi^2 / r * ((u^2-r^2)/(u^2+r^2)) := by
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
  have hInt : Integrable (fun z : ℝ × Spacetime => heat (z.1+b) z.2) (m.prod volume) := by
    have hdom : Integrable (fun z : ℝ × Spacetime => (1:ℝ) * heat b z.2) (m.prod volume) :=
      (integrable_const (μ := m) (1:ℝ)).mul_prod (heat_integrable b hb)
    apply hdom.mono' (Continuous.aestronglyMeasurable (by unfold heat euclideanSquare; fun_prop))
    have he : ∀ᵐ z : ℝ × Spacetime ∂(m.prod volume), z.1 ∈ Ioc a b :=
      (Measure.ae_prod_iff_ae_ae (measurableSet_Ioc.preimage measurable_fst)).2
        ((ae_restrict_mem (μ := volume) measurableSet_Ioc).mono fun _ hx => ae_of_all _ fun _ => hx)
    filter_upwards [he] with z hz
    unfold heat
    rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), one_mul]
    apply Real.exp_le_exp.mpr
    have hx := euclideanSquare_nonnegative z.2
    nlinarith [mul_nonneg (ha.le.trans hz.1.le) hx]
  unfold mass
  simp_rw [density_eq r u hr hu]
  rw [integral_const_mul]
  change (2/r^3) * (∫ p : Spacetime, ∫ t in a..b, heat (t+b) p) = _
  simp_rw [intervalIntegral.integral_of_le hab]
  rw [integral_integral_swap (μ := volume) (ν := m) (f := fun p t => heat (t+b) p)
      (by exact hInt.swap)]
  have heq : (∫ t : ℝ, ∫ p : Spacetime, heat (t+b) p ∂volume ∂m) =
      ∫ t : ℝ, Real.pi^2/(t+b)^2 ∂m := by
    apply integral_congr_ae
    filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioc] with t ht
    exact heat_integral _ (by linarith [ht.1])
  rw [heq]
  change (2/r^3) * (∫ t in Ioc a b, Real.pi^2/(t+b)^2) = _
  rw [← intervalIntegral.integral_of_le hab]
  have hd (t : ℝ) (ht : t ∈ [[a,b]]) :
      HasDerivAt (fun x : ℝ => -Real.pi^2 / (x+b)) (Real.pi^2/(t+b)^2) t := by
    have ht' : t+b ≠ 0 := by
      rw [uIcc_of_le hab] at ht
      exact ne_of_gt (add_pos (ha.trans_le ht.1) hb)
    convert! ((hasDerivAt_const t (-Real.pi^2)).div ((hasDerivAt_id t).add_const b) ht') using 1 <;> try rfl
    simp only [id_eq]
    ring
  have hcont : ContinuousOn (fun t : ℝ => Real.pi^2/(t+b)^2) [[a,b]] := by
    rw [uIcc_of_le hab]
    apply continuousOn_const.div (by fun_prop)
    intro t ht
    exact pow_ne_zero 2 (ne_of_gt (add_pos (ha.trans_le ht.1) hb))
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hcont.intervalIntegrable]
  dsimp [a,b]
  field_simp
  <;> ring

#print axioms cov_eq_flow
#print axioms heat_integral
#print axioms cov_integral
#print axioms mass_formula


def trace (a u : ℝ) : ℝ := ∫ r in a..u, mass r u

/-- Evaluate the exact scalar UV trace; no asymptotic approximation. -/
theorem trace_formula (a u : ℝ) (ha : 0 < a) (hau : a ≤ u) :
    trace a u = Real.pi^2 * Real.log ((u^2+a^2)/(2*a*u)) := by
  have hu := ha.trans_le hau
  unfold trace
  have hEq : (∫ r in a..u, mass r u) =
      ∫ r in a..u, Real.pi^2/r * ((u^2-r^2)/(u^2+r^2)) := by
    apply intervalIntegral.integral_congr
    intro r hr
    rw [uIcc_of_le hau] at hr
    exact mass_formula r u (ha.trans_le hr.1) hr.2
  rw [hEq]
  let F := fun r : ℝ => Real.pi^2 * (Real.log r - Real.log (u^2+r^2))
  have hd (r : ℝ) (hr : r ∈ [[a,u]]) :
      HasDerivAt F (Real.pi^2/r * ((u^2-r^2)/(u^2+r^2))) r := by
    rw [uIcc_of_le hau] at hr
    have hpos := ha.trans_le hr.1
    have hden : u^2+r^2 ≠ 0 := by positivity
    have h1 := Real.hasDerivAt_log hpos.ne'
    have h2 := ((hasDerivAt_const r (u^2)).add ((hasDerivAt_id r).pow 2)).log hden
    have h3 := (h1.sub h2).const_mul (Real.pi^2)
    convert! h3 using 1 <;> try rfl
    change Real.pi^2/r * ((u^2-r^2)/(u^2+r^2)) =
      Real.pi^2 * (r⁻¹ - (0 + (2:ℝ) * r^(2-1:ℕ) * 1)/(u^2+r^2))
    norm_num
    field_simp
    ring
  have hc : ContinuousOn (fun r : ℝ => Real.pi^2/r * ((u^2-r^2)/(u^2+r^2))) [[a,u]] := by
    rw [uIcc_of_le hau]
    exact (continuousOn_const.div continuousOn_id (fun r hr => (ha.trans_le hr.1).ne')).mul
      ((by fun_prop : ContinuousOn (fun r : ℝ => u^2-r^2) (Icc a u)).div
      (by fun_prop) (fun r _ => by positivity))
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hc.intervalIntegrable]
  dsimp [F]
  rw [show u^2+u^2=2*u^2 by ring,
    Real.log_mul (by norm_num : (2:ℝ) ≠ 0) (pow_ne_zero 2 hu.ne'),
    Real.log_pow, Real.log_div (by positivity : u^2+a^2 ≠ 0) (by positivity : 2*a*u ≠ 0),
    Real.log_mul (by positivity : 2*a ≠ 0) hu.ne',
    Real.log_mul (by norm_num : (2:ℝ) ≠ 0) ha.ne']
  ring

/-- The sole logarithmic subtraction is sufficient for this SCALAR
channel. Its finite constant is fixed once the convention is fixed.
This is not yet a Ward-compatible counterterm construction. -/
theorem trace_subtract_log (a u : ℝ) (ha : 0 < a) (hau : a ≤ u) :
    trace a u - Real.pi^2 * Real.log (u/a) =
      Real.pi^2 * Real.log ((1+(a/u)^2)/2) := by
  have hu := ha.trans_le hau
  rw [trace_formula a u ha hau]
  rw [← mul_sub, ← Real.log_div (by positivity : (u^2+a^2)/(2*a*u) ≠ 0)
    (div_ne_zero hu.ne' ha.ne')]
  congr 2
  field_simp

theorem trace_subtract_log_limit (a : ℝ) (ha : 0 < a) :
    Tendsto (fun u : ℝ => trace a u - Real.pi^2 * Real.log (u/a))
      atTop (nhds (Real.pi^2 * Real.log (1/2))) := by
  have hratio : Tendsto (fun u : ℝ => a/u) atTop (nhds 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  have harg : Tendsto (fun u : ℝ => (1+(a/u)^2)/2) atTop (nhds (1/2)) := by
    have h1 : Tendsto (fun _ : ℝ => (1:ℝ)) atTop (nhds 1) := tendsto_const_nhds
    simpa using (h1.add (hratio.pow 2)).div_const 2
  have hl : Tendsto (fun u : ℝ => Real.pi^2 * Real.log ((1+(a/u)^2)/2))
      atTop (nhds (Real.pi^2 * Real.log (1/2))) :=
    tendsto_const_nhds.mul ((Real.continuousAt_log (by norm_num : (1/2:ℝ) ≠ 0)).tendsto.comp harg)
  refine hl.congr' ?_
  filter_upwards [eventually_ge_atTop a] with u hu
  exact (trace_subtract_log a u ha hu).symm

#print axioms trace_formula
#print axioms trace_subtract_log
#print axioms trace_subtract_log_limit

end YangMills.V2Review.ContactScalar
