import YangMills.V2Review.KineticRadialMoments

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticJetScaleMoments
open MeasureTheory Set Perturbative KineticContactExtension KineticContactScale
open KineticRadialMoments KineticExtensionBounds ContactTaylorRemainder
open scoped Topology

/-- The radial annulus is symmetric under x -> -x. -/
theorem square_neg (x : Spacetime) : euclideanSquare (-x) = euclideanSquare x := by
  unfold euclideanSquare
  simp [Pi.neg_apply, neg_sq]

theorem annulus_neg (a b : ℝ) (x : Spacetime) :
    -x ∈ annulus a b ↔ x ∈ annulus a b := by
  simp [annulus,radialLength,square_neg]

theorem integral_odd_annulus (a b : ℝ) (F : Spacetime → ℂ)
    (hF : ∀ x, F (-x) = -F x) :
    (∫ x in annulus a b, F x) = 0 := by
  rw [← integral_indicator (annulus_measurable a b)]
  let H := (annulus a b).indicator F
  have he := (Measure.measurePreserving_neg (volume : Measure Spacetime)).integral_comp'
    (f := MeasurableEquiv.neg Spacetime) H
  have hn : (fun x : Spacetime => H ((MeasurableEquiv.neg Spacetime) x)) =
      fun x => -H x := by
    funext x
    change H (-x) = -H x
    unfold H
    by_cases hx : x ∈ annulus a b
    · simp [hx,(annulus_neg a b x).2 hx,hF]
    · simp [hx,show -x ∉ annulus a b from fun h => hx ((annulus_neg a b x).1 h)]
  rw [hn,integral_neg] at he
  change (∫ x, H x) = 0
  linear_combination -he/2

def homogeneousJet (f : TestFunction) (k : ℕ) (x : Spacetime) : ℂ :=
  ((k.factorial:ℝ)⁻¹) • (iteratedFDeriv ℝ k f 0) (fun _ => x)

theorem homogeneousJet_neg (f : TestFunction) (k : ℕ) (x : Spacetime) :
    homogeneousJet f k (-x) = ((-1:ℝ)^k) • homogeneousJet f k x := by
  unfold homogeneousJet
  have h := (iteratedFDeriv ℝ k f 0).map_smul_univ (fun _ => (-1:ℝ)) (fun _ => x)
  simp only [neg_one_smul, Finset.prod_const, Finset.card_univ, Fintype.card_fin] at h
  rw [h,smul_comm]

/-- The odd first and third contact jet terms have zero coefficient,
by the actual symmetric Lebesgue annulus, not a choice of finite part. -/
theorem odd_jet_zero (a b : ℝ) (f : TestFunction) (k : ℕ)
    (hk : (-1:ℝ)^k = -1) :
    (∫ x in annulus a b, kernel x • homogeneousJet f k x) = 0 := by
  apply integral_odd_annulus
  intro x
  rw [homogeneousJet_neg f k x,hk,neg_one_smul]
  simp [kernel,square_neg]

theorem jet_continuous_order (f : TestFunction) (k : ℕ) :
    Continuous (homogeneousJet f k) := by
  unfold homogeneousJet
  fun_prop

theorem annulus_subset_compact (a b : ℝ) :
    annulus a b ⊆ {x : Spacetime | a ≤ radialLength x ∧ radialLength x ≤ b} :=
  fun _ h => ⟨h.1.le,h.2⟩

theorem annulus_closure_compact (a b : ℝ) :
    IsCompact {x : Spacetime | a ≤ radialLength x ∧ radialLength x ≤ b} := by
  apply (isCompact_closedBall (0:Spacetime) b).of_isClosed_subset
  · exact (isClosed_le continuous_const radial_continuous).inter
      (isClosed_le radial_continuous continuous_const)
  · intro x hx
    rw [Metric.mem_closedBall,dist_zero_right]
    have h : ‖x‖ ≤ radialLength x := by
      apply (sq_le_sq₀ (norm_nonneg _) (radial_nonneg _)).mp
      rw [radial_sq]
      exact norm_square_le x
    exact h.trans hx.2

theorem kernel_continuous_away (a b : ℝ) (ha : 0 < a) :
    ContinuousOn kernel {x : Spacetime | a ≤ radialLength x ∧ radialLength x ≤ b} := by
  unfold kernel
  apply (square_continuous.pow 4).continuousOn.inv₀
  intro x hx
  have hp : 0 < radialLength x := ha.trans_le hx.1
  have hs : 0 < euclideanSquare x := by rw [← radial_sq]; positivity
  exact pow_ne_zero 4 hs.ne'

theorem jet_integrable (a b : ℝ) (ha : 0 < a) (_hab : a ≤ b)
    (f : TestFunction) (k : ℕ) :
    IntegrableOn (fun x => kernel x • homogeneousJet f k x) (annulus a b) := by
  have hc := (kernel_continuous_away a b ha).smul (jet_continuous_order f k).continuousOn
  exact (hc.integrableOn_compact (annulus_closure_compact a b)).mono_set
    (annulus_subset_compact a b)

/-- Exact even-order jet decomposition for every test, with both odd
terms proved zero. Angular contractions remain explicit. -/
theorem scale_even_jet (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    extensionCLM nu f - extensionCLM mu f =
      (∫ x in annulus (radius nu) (radius mu), kernel x • homogeneousJet f 0 x) +
      (∫ x in annulus (radius nu) (radius mu), kernel x • homogeneousJet f 2 x) +
      (∫ x in annulus (radius nu) (radius mu), kernel x • homogeneousJet f 4 x) := by
  rw [extension_scale_change mu nu h f,cut_diff_eq]
  have ha := radius_pos nu
  have hab : radius nu ≤ radius mu := (inv_le_inv₀ nu.property mu.property).2 h
  have he : (fun x => kernel x • jet f x) =
      fun x => ∑ k ∈ Finset.range 5, kernel x • homogeneousJet f k x := by
    funext x
    unfold jet homogeneousJet
    rw [Finset.smul_sum]
  rw [he,integral_finsetSum _ (fun k _ => jet_integrable _ _ ha hab f k)]
  simp only [Finset.sum_range_succ,Finset.sum_range_zero,zero_add]
  rw [odd_jet_zero _ _ f 1 (by norm_num), odd_jet_zero _ _ f 3 (by norm_num)]
  simp

/-- The zeroth jet contact coefficient is completely evaluated on
arbitrary tests. -/
theorem constant_jet_moment (a b : ℝ) (ha : 0 < a) (hab : a ≤ b)
    (f : TestFunction) :
    (∫ x in annulus a b, kernel x • homogeneousJet f 0 x) =
      (((Real.pi^2/2)*((a^4)⁻¹-(b^4)⁻¹):ℝ):ℂ) * f 0 := by
  have he : (fun x => kernel x • homogeneousJet f 0 x) =
      fun x => (kernel x:ℂ) * f 0 := by
    funext x
    simp [homogeneousJet,iteratedFDeriv_zero_apply]
  rw [he,integral_mul_const,integral_complex_ofReal]
  have hm := moment_zero a b ha hab
  unfold moment at hm
  simp only [pow_zero,mul_one] at hm
  rw [hm]

/-- When a test has a radial Taylor jet, every contact coefficient is
explicit, including the full logarithmic fourth-order moment. -/
theorem radial_jet_scale (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) (c0 c2 c4 : ℂ)
    (hj : ∀ x, jet f x = c0 + c2*(euclideanSquare x:ℂ) +
      c4*(euclideanSquare x:ℂ)^2) :
    extensionCLM nu f - extensionCLM mu f =
      (((Real.pi^2/2)*(((radius nu)^4)⁻¹-((radius mu)^4)⁻¹):ℝ):ℂ)*c0 +
      ((Real.pi^2*(((radius nu)^2)⁻¹-((radius mu)^2)⁻¹):ℝ):ℂ)*c2 +
      ((2*Real.pi^2*Real.log (radius mu/radius nu):ℝ):ℂ)*c4 := by
  let a := radius nu
  let b := radius mu
  have ha := radius_pos nu
  have hab : a ≤ b := (inv_le_inv₀ nu.property mu.property).2 h
  rw [extension_scale_change mu nu h f,cut_diff_eq]
  change (∫ x in annulus a b, kernel x • jet f x) = _
  have hi (k : ℕ) (c : ℂ) : IntegrableOn
      (fun x => ((kernel x * euclideanSquare x^k:ℝ):ℂ)*c) (annulus a b) := by
    have hcont : ContinuousOn (fun x => ((kernel x * euclideanSquare x^k:ℝ):ℂ)*c)
        {x : Spacetime | a ≤ radialLength x ∧ radialLength x ≤ b} := by
      exact ((Complex.continuous_ofReal.comp_continuousOn
        ((kernel_continuous_away a b ha).mul (square_continuous.pow k).continuousOn))).mul continuousOn_const
    exact (hcont.integrableOn_compact (annulus_closure_compact a b)).mono_set
      (annulus_subset_compact a b)
  have he : (fun x => kernel x • jet f x) =
      fun x => ((kernel x * euclideanSquare x^0:ℝ):ℂ)*c0 +
        ((kernel x * euclideanSquare x^1:ℝ):ℂ)*c2 +
        ((kernel x * euclideanSquare x^2:ℝ):ℂ)*c4 := by
    funext x
    rw [hj]
    push_cast
    simp [pow_zero, pow_one]
    ring
  rw [he]
  let F (k : ℕ) (c : ℂ) := fun x => ((kernel x * euclideanSquare x^k:ℝ):ℂ)*c
  change (∫ x, ((F 0 c0 + F 1 c2) + F 2 c4) x ∂volume.restrict (annulus a b)) = _
  have h0 : Integrable (F 0 c0) (volume.restrict (annulus a b)) := hi 0 c0
  have h1 : Integrable (F 1 c2) (volume.restrict (annulus a b)) := hi 1 c2
  have h2 : Integrable (F 2 c4) (volume.restrict (annulus a b)) := hi 2 c4
  have hsum : (∫ x in annulus a b, (F 0 c0 + F 1 c2 + F 2 c4) x) =
      (∫ x in annulus a b, (F 0 c0 + F 1 c2) x) +
      (∫ x in annulus a b, F 2 c4 x) := integral_add (h0.add h1) h2
  have hsum' : (∫ x in annulus a b, (F 0 c0 + F 1 c2) x) =
      (∫ x in annulus a b, F 0 c0 x) +
      (∫ x in annulus a b, F 1 c2 x) := integral_add h0 h1
  rw [hsum, hsum']
  dsimp only [F]
  simp_rw [integral_mul_const,integral_complex_ofReal]
  change (moment 0 a b:ℂ)*c0 + (moment 1 a b:ℂ)*c2 + (moment 2 a b:ℂ)*c4 = _
  rw [moment_zero a b ha hab,moment_two a b ha hab,moment_four a b ha hab]

#print axioms integral_odd_annulus
#print axioms odd_jet_zero
#print axioms scale_even_jet
#print axioms constant_jet_moment
#print axioms radial_jet_scale

end YangMills.V2Review.KineticJetScaleMoments
