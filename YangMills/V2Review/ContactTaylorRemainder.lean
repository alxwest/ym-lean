import YangMills.V2Review.ContactTestSeparation
import Mathlib.Analysis.Calculus.Taylor

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.ContactTaylorRemainder
open Set

/-- The genuine degree-four jet of a Schwartz test at coincidence. -/
def jet (f : TestFunction) (x : Spacetime) : ℂ :=
  ∑ k ∈ Finset.range 5,
    ((k.factorial : ℝ)⁻¹) • (iteratedFDeriv ℝ k f 0) (fun _ => x)

def remainder (f : TestFunction) (x : Spacetime) : ℂ := f x - jet f x

def line (x : Spacetime) : ℝ →L[ℝ] Spacetime :=
  (ContinuousLinearMap.id ℝ ℝ).smulRight x

theorem line_apply (x : Spacetime) (t : ℝ) : line x t = t • x := rfl

theorem line_iterated (f : TestFunction) (x : Spacetime) (k : ℕ) (t : ℝ) :
    iteratedDeriv k (fun s : ℝ => f (line x s)) t =
      (iteratedFDeriv ℝ k f (line x t)) (fun _ => x) := by
  unfold iteratedDeriv
  change (iteratedFDeriv ℝ k (f ∘ line x) t) (fun _ => 1) = _
  rw [(line x).iteratedFDeriv_comp_right (f.smooth k) t (by norm_cast)]
  simp [ContinuousMultilinearMap.compContinuousLinearMap_apply,line_apply]

/-- A global bound on the remainder by the fifth Schwartz seminorm.
The denominator 4! in Mathlib's mean-value estimate is sufficient for
integrability; no artificial hard cutoff is used in the estimate. -/
theorem remainder_bound (f : TestFunction) (x : Spacetime) :
    ‖remainder f x‖ ≤ SchwartzMap.seminorm ℂ 0 5 f * ‖x‖^5 := by
  let F : ℝ → ℂ := fun t => f (line x t)
  have hF (k : ℕ) : ContDiff ℝ k F :=
    (f.smooth k).comp (line x).contDiff
  have hwithin (k : ℕ) (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) :
      iteratedDerivWithin k F (Icc 0 1) t =
        (iteratedFDeriv ℝ k f (line x t)) (fun _ => x) := by
    rw [iteratedDerivWithin_eq_iteratedDeriv (uniqueDiffOn_Icc (by norm_num)) (hF k).contDiffAt ht]
    exact line_iterated f x k t
  have hT : taylorWithinEval F 4 (Icc 0 1) 0 1 = jet f x := by
    rw [taylor_within_apply, jet]
    apply Finset.sum_congr rfl
    intro k hk
    rw [hwithin k 0 (by norm_num), map_zero, sub_zero, one_pow, mul_one]
  have hC (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) :
      ‖iteratedDerivWithin 5 F (Icc 0 1) t‖ ≤
        SchwartzMap.seminorm ℂ 0 5 f * ‖x‖^5 := by
    rw [hwithin 5 t ht]
    calc
      _ ≤ ‖iteratedFDeriv ℝ 5 f (line x t)‖ * ∏ _i : Fin 5, ‖x‖ :=
        ContinuousMultilinearMap.le_opNorm _ _
      _ ≤ _ := by
        simp only [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
        gcongr
        exact SchwartzMap.norm_iteratedFDeriv_le_seminorm ℂ f 5 _
  have h := taylor_mean_remainder_bound (n := 4) (a := 0) (b := 1) (x := 1)
    (C := SchwartzMap.seminorm ℂ 0 5 f * ‖x‖^5)
    (by norm_num) (hF 5).contDiffOn (by norm_num) hC
  rw [hT] at h
  change ‖F 1 - jet f x‖ ≤ _ at h
  have h1 : F 1 = f x := by simp [F,line_apply]
  rw [h1] at h
  unfold remainder
  refine h.trans ?_
  norm_num
  have hn : 0 ≤ SchwartzMap.seminorm ℂ 0 5 f * ‖x‖^5 := by positivity
  linarith

theorem jet_continuous (f : TestFunction) : Continuous (jet f) := by
  unfold jet
  apply continuous_finsetSum
  intro k _
  fun_prop

theorem jet_add (f g : TestFunction) (x : Spacetime) :
    jet (f+g) x = jet f x + jet g x := by
  unfold jet
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  change _ • (iteratedFDeriv ℝ k ((f:Spacetime → ℂ) + (g:Spacetime → ℂ)) 0) _ = _
  rw [iteratedFDeriv_add_apply (f.smooth k).contDiffAt (g.smooth k).contDiffAt]
  simp [smul_add]

theorem jet_smul (a : ℂ) (f : TestFunction) (x : Spacetime) :
    jet (a • f) x = a • jet f x := by
  unfold jet
  rw [Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro k _
  change _ • (iteratedFDeriv ℝ k (a • (f:Spacetime → ℂ)) 0) _ = _
  rw [iteratedFDeriv_const_smul_apply (f.smooth k).contDiffAt]
  simp [smul_comm (M := ℂ) ((k.factorial:ℝ)⁻¹) a]
  ring

theorem jet_zero_off_origin (f : TestFunction) (h : (0:Spacetime) ∉ tsupport f) (x : Spacetime) :
    jet f x = 0 := by
  unfold jet
  apply Finset.sum_eq_zero
  intro k _
  have hh : (0:Spacetime) ∉ tsupport (iteratedFDeriv ℝ k f) :=
    fun hk => h (tsupport_iteratedFDeriv_subset k hk)
  have hz : iteratedFDeriv ℝ k f 0 = 0 := image_eq_zero_of_notMem_tsupport hh
  rw [hz]
  simp

#print axioms line_iterated
#print axioms remainder_bound
#print axioms jet_continuous
#print axioms jet_add
#print axioms jet_smul
#print axioms jet_zero_off_origin

end YangMills.V2Review.ContactTaylorRemainder
