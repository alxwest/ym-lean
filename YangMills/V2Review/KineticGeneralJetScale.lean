import YangMills.V2Review.KineticAngularTensor

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
set_option maxHeartbeats 1500000

noncomputable section
namespace YangMills.V2Review.KineticGeneralJetScale
open MeasureTheory Set Perturbative KineticContactExtension KineticRadialMoments
open KineticAngularMoments KineticAngularTensor KineticJetScaleMoments
open KineticContactScale KineticExtensionBounds

def coord (i : Fin 4) : Spacetime := Pi.single i 1

theorem coord_expansion (x : Spacetime) :
    (∑ i : Fin 4, x i • coord i) = x := by
  funext j
  simp [coord,Finset.sum_apply,Pi.smul_apply,Pi.single_apply,smul_eq_mul,mul_ite]

/-- Actual ordered derivative coordinates, with the Taylor factorial kept
outside the tensor entries. -/
def jetEntry (f : TestFunction) (n : ℕ) (r : Fin n → Fin 4) : ℂ :=
  iteratedFDeriv ℝ n f 0 (fun t => coord (r t))

def monomial {n : ℕ} (r : Fin n → Fin 4) (x : Spacetime) : ℝ :=
  ∏ t, x (r t)

theorem monomial_cont {n : ℕ} (r : Fin n → Fin 4) : Continuous (monomial r) := by
  unfold monomial
  exact continuous_finsetProd _ (fun t _ => continuous_apply _)

theorem jet_expansion (f : TestFunction) (n : ℕ) (x : Spacetime) :
    homogeneousJet f n x = ((n.factorial:ℝ)⁻¹) •
      ∑ r : Fin n → Fin 4, monomial r x • jetEntry f n r := by
  unfold homogeneousJet
  congr 1
  have h := (iteratedFDeriv ℝ n f 0).map_sum
    (fun (_ : Fin n) (i : Fin 4) => x i • coord i)
  simp_rw [coord_expansion] at h
  rw [h]
  apply Finset.sum_congr rfl
  intro r _
  exact (iteratedFDeriv ℝ n f 0).map_smul_univ
    (fun t => x (r t)) (fun t => coord (r t))

/-- Integrate the full finite multilinear coordinate expansion using
genuine integrability for every monomial. -/
theorem jet_integral (a b : ℝ) (ha : 0 < a) (f : TestFunction) (n : ℕ) :
    (∫ x in annulus a b, kernel x • homogeneousJet f n x) =
      ((n.factorial:ℝ)⁻¹) • ∑ r : Fin n → Fin 4, avg a b (monomial r) • jetEntry f n r := by
  have he : (fun x => kernel x • homogeneousJet f n x) =
      fun x => ((n.factorial:ℝ)⁻¹) • ∑ r : Fin n → Fin 4,
        (kernel x * monomial r x) • jetEntry f n r := by
    funext x
    rw [jet_expansion,smul_comm (kernel x),Finset.smul_sum]
    congr 1
    apply Finset.sum_congr rfl
    intro r _
    rw [smul_smul]
  rw [he,integral_smul,integral_finsetSum]
  · congr 1
    apply Finset.sum_congr rfl
    intro r _
    unfold avg
    simp only [Complex.real_smul]
    rw [integral_mul_const,integral_complex_ofReal]
  · intro r _
    exact (avg_integrable a b ha _ (monomial_cont r)).smul_const _

theorem monomial_two (r : Fin 2 → Fin 4) :
    monomial r = quad (r 0) (r 1) := by
  funext x
  simp [monomial,quad,Fin.prod_univ_succ]

theorem monomial_four (r : Fin 4 → Fin 4) :
    monomial r = quart (r 0) (r 1) (r 2) (r 3) := by
  funext x
  simp [monomial,quart,Fin.prod_univ_succ]
  ring

/-- Explicit trace of the second derivative. -/
def traceTwo (f : TestFunction) : ℂ :=
  ∑ r : Fin 2 → Fin 4, (if r 0=r 1 then (1:ℝ) else 0) • jetEntry f 2 r

/-- The sum of the three fourth derivative trace contractions. -/
def traceFour (f : TestFunction) : ℂ :=
  ∑ r : Fin 4 → Fin 4, pairings (r 0) (r 1) (r 2) (r 3) • jetEntry f 4 r

theorem second_jet_exact (a b : ℝ) (ha : 0 < a) (f : TestFunction) :
    (∫ x in annulus a b, kernel x • homogeneousJet f 2 x) =
      (moment 1 a b / 8) • traceTwo f := by
  rw [jet_integral a b ha f 2]
  unfold traceTwo
  simp_rw [monomial_two,quad_formula a b ha]
  rw [Finset.smul_sum,Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro r _
  rw [smul_smul,smul_smul]
  congr 1
  by_cases h : r 0=r 1 <;> norm_num [h] <;> ring

theorem fourth_jet_exact (a b : ℝ) (ha : 0 < a) (f : TestFunction) :
    (∫ x in annulus a b, kernel x • homogeneousJet f 4 x) =
      (moment 2 a b / 576) • traceFour f := by
  rw [jet_integral a b ha f 4]
  unfold traceFour
  simp_rw [monomial_four,quart_formula a b ha]
  rw [Finset.smul_sum,Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro r _
  rw [smul_smul,smul_smul]
  congr 1
  norm_num
  ring

/-- Full angular contact scale conversion for every actual Schwartz test,
with all tensor coefficients explicitly fixed. -/
theorem exact_scale (mu nu : RenormalizationScale) (h : mu.val ≤ nu.val)
    (f : TestFunction) :
    extensionCLM nu f - extensionCLM mu f =
      ((Real.pi^2/2)*(((radius nu)^4)⁻¹-((radius mu)^4)⁻¹)) • f 0 +
      (Real.pi^2*(((radius nu)^2)⁻¹-((radius mu)^2)⁻¹)/8) • traceTwo f +
      (2*Real.pi^2*Real.log (radius mu/radius nu)/576) • traceFour f := by
  have ha := radius_pos nu
  have hab : radius nu ≤ radius mu := (inv_le_inv₀ nu.property mu.property).2 h
  rw [scale_even_jet mu nu h f,constant_jet_moment _ _ ha hab f,
    second_jet_exact _ _ ha f,fourth_jet_exact _ _ ha f,
    moment_two _ _ ha hab,moment_four _ _ ha hab]
  rfl

#print axioms jet_expansion
#print axioms jet_integral
#print axioms second_jet_exact
#print axioms fourth_jet_exact
#print axioms exact_scale

end YangMills.V2Review.KineticGeneralJetScale
