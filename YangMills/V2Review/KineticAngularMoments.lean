import YangMills.V2Review.KineticAngularInvariance

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.V2Review.KineticAngularMoments
open MeasureTheory Set Perturbative KineticContactExtension KineticRadialMoments
open KineticJetScaleMoments KineticAngularInvariance
open scoped Topology

/-- Weighted scalar integral on the actual contact annulus. -/
def avg (a b : ℝ) (P : Spacetime → ℝ) : ℝ :=
  ∫ x in annulus a b, kernel x * P x

theorem avg_inv (a b : ℝ) (T : Spacetime ≃ₗ[ℝ] Spacetime)
    (hT : ∀ x, euclideanSquare (T x) = euclideanSquare x) (P : Spacetime → ℝ) :
    avg a b (fun x => P (T x)) = avg a b P :=
  annulus_invariant a b T hT P

theorem avg_integrable (a b : ℝ) (ha : 0 < a) (P : Spacetime → ℝ)
    (hp : Continuous P) : IntegrableOn (fun x => kernel x * P x) (annulus a b) := by
  exact (((kernel_continuous_away a b ha).mul hp.continuousOn).integrableOn_compact
    (annulus_closure_compact a b)).mono_set (annulus_subset_compact a b)

theorem avg_add (a b : ℝ) (ha : 0 < a) (P Q : Spacetime → ℝ)
    (hp : Continuous P) (hq : Continuous Q) :
    avg a b (fun x => P x + Q x) = avg a b P + avg a b Q := by
  unfold avg
  simp_rw [mul_add]
  exact integral_add (avg_integrable a b ha P hp) (avg_integrable a b ha Q hq)

theorem avg_mul (a b c : ℝ) (P : Spacetime → ℝ) :
    avg a b (fun x => c * P x) = c * avg a b P := by
  unfold avg
  simp_rw [show ∀ x, kernel x * (c * P x) = c * (kernel x * P x) by intro; ring]
  rw [integral_const_mul]

theorem avg_sum {I : Type*} [Fintype I] (a b : ℝ) (ha : 0 < a)
    (P : I → Spacetime → ℝ) (hP : ∀ i, Continuous (P i)) :
    avg a b (fun x => ∑ i, P i x) = ∑ i, avg a b (P i) := by
  unfold avg
  simp_rw [Finset.mul_sum]
  exact integral_finsetSum _ (fun i _ => avg_integrable a b ha _ (hP i))

theorem avg_odd (a b : ℝ) (i : Fin 4) (P : Spacetime → ℝ)
    (hP : ∀ x, P (KineticAngularInvariance.flip i x) = -P x) :
    avg a b P = 0 := by
  have h := avg_inv a b (KineticAngularInvariance.flip i) (flip_square i) P
  simp_rw [hP] at h
  have hneg : (fun x => -P x) = fun x => (-1:ℝ)*P x := by funext x; ring
  rw [hneg,avg_mul] at h
  linarith

def quad (i j : Fin 4) (x : Spacetime) : ℝ := x i*x j
def quart (i j k l : Fin 4) (x : Spacetime) : ℝ := x i*x j*x k*x l

@[fun_prop] theorem quad_cont (i j : Fin 4) : Continuous (quad i j) := by unfold quad; fun_prop
@[fun_prop] theorem quart_cont (i j k l : Fin 4) : Continuous (quart i j k l) := by unfold quart; fun_prop

theorem quad_perm (a b : ℝ) (p : Equiv.Perm (Fin 4)) (i j : Fin 4) :
    avg a b (quad (p i) (p j)) = avg a b (quad i j) := by
  exact avg_inv a b (permute p) (permute_square p) (quad i j)

theorem quart_perm (a b : ℝ) (p : Equiv.Perm (Fin 4)) (i j k l : Fin 4) :
    avg a b (quart (p i) (p j) (p k) (p l)) = avg a b (quart i j k l) := by
  exact avg_inv a b (permute p) (permute_square p) (quart i j k l)

theorem quad_off (a b : ℝ) (i j : Fin 4) (h : i ≠ j) : avg a b (quad i j) = 0 := by
  apply avg_odd a b i
  intro x
  simp [quad,flip_apply,h.symm]

theorem quad_diag (a b : ℝ) (i : Fin 4) :
    avg a b (quad i i) = avg a b (quad 0 0) := by
  simpa using quad_perm a b (Equiv.swap 0 i) 0 0

theorem quad_trace (a b : ℝ) (ha : 0 < a) :
    moment 1 a b = 4*avg a b (quad 0 0) := by
  have h : (fun x => euclideanSquare x) = fun x => ∑ i : Fin 4, quad i i x := by
    funext x
    unfold euclideanSquare quad
    simp [pow_two]
  change avg a b (fun x => euclideanSquare x^1) = _
  simp only [pow_one]
  rw [h,avg_sum a b ha _ (fun i => quad_cont i i)]
  simp [quad_diag]

theorem quad_formula (a b : ℝ) (ha : 0 < a) (i j : Fin 4) :
    avg a b (quad i j) = (if i=j then moment 1 a b / 4 else 0) := by
  by_cases h : i=j
  · subst j
    rw [if_pos rfl,quad_diag]
    linarith [quad_trace a b ha]
  · rw [if_neg h,quad_off a b i j h]

theorem quart_diag (a b : ℝ) (i : Fin 4) :
    avg a b (quart i i i i) = avg a b (quart 0 0 0 0) := by
  simpa using quart_perm a b (Equiv.swap 0 i) 0 0 0 0

/-- Move any two distinct indices to the first two coordinates. -/
theorem exists_perm_pair (i j : Fin 4) (hij : i ≠ j) :
    ∃ p : Equiv.Perm (Fin 4), p 0 = i ∧ p 1 = j := by
  let s := Equiv.swap 0 i
  let t := Equiv.swap (s 1) j
  have hn : s 1 ≠ i := by
    intro he
    have h0 : s 0 = i := by simp [s]
    exact (by decide : (1:Fin 4) ≠ 0) (s.injective (he.trans h0.symm))
  refine ⟨t*s,?_,?_⟩
  · simp only [Equiv.Perm.mul_apply,s,Equiv.swap_apply_left]
    exact Equiv.swap_apply_of_ne_of_ne hn.symm hij
  · simp [Equiv.Perm.mul_apply,t]

theorem quart_pair (a b : ℝ) (i j : Fin 4) (hij : i ≠ j) :
    avg a b (quart i i j j) = avg a b (quart 0 0 1 1) := by
  obtain ⟨p,h0,h1⟩ := exists_perm_pair i j hij
  simpa only [h0,h1] using quart_perm a b p 0 0 1 1

theorem quart_odd_once (a b : ℝ) (i j k l : Fin 4)
    (hj : j ≠ i) (hk : k ≠ i) (hl : l ≠ i) :
    avg a b (quart i j k l) = 0 := by
  apply avg_odd a b i
  intro x
  simp [quart,flip_apply,hj,hk,hl]

theorem quart_odd_three (a b : ℝ) (i j : Fin 4) (hij : i ≠ j) :
    avg a b (quart i i i j) = 0 := by
  apply avg_odd a b j
  intro x
  simp [quart,flip_apply,hij]

/-- The 45-degree orthogonal mixing fixes the fourth moment ratio A=3B. -/
theorem quart_ratio (a b : ℝ) (ha : 0 < a) :
    avg a b (quart 0 0 0 0) = 3*avg a b (quart 0 0 1 1) := by
  have h := avg_inv a b mix mix_square (quart 0 0 0 0)
  have he : (fun x => quart 0 0 0 0 (mix x)) =
      fun x => (1/4:ℝ)*(quart 0 0 0 0 x + 4*quart 0 0 0 1 x +
        6*quart 0 0 1 1 x + 4*quart 1 1 1 0 x + quart 1 1 1 1 x) := by
    funext x
    have hs : Real.sqrt 2 ^ 2 = (2:ℝ) := Real.sq_sqrt (by norm_num)
    have h4 : Real.sqrt 2 ^ 4 = (4:ℝ) := by
      rw [show Real.sqrt 2 ^ 4 = (Real.sqrt 2 ^ 2)^2 by ring,hs]
      norm_num
    unfold quart
    simp [mix_apply]
    have hn : Real.sqrt 2 ≠ 0 := by positivity
    field_simp
    rw [h4]
    ring
  rw [he,avg_mul] at h
  rw [avg_add a b ha _ _ (by fun_prop) (quart_cont 1 1 1 1),
    avg_add a b ha _ _ (by fun_prop) (by fun_prop),
    avg_add a b ha _ _ (by fun_prop) (by fun_prop),
    avg_add a b ha _ _ (quart_cont 0 0 0 0) (by fun_prop)] at h
  simp only [avg_mul,quart_diag,quart_odd_three a b 0 1 (by decide),
    quart_odd_three a b 1 0 (by decide)] at h
  linarith

theorem quart_trace (a b : ℝ) (ha : 0 < a) :
    moment 2 a b = 24*avg a b (quart 0 0 1 1) := by
  have h : (fun x => euclideanSquare x^2) =
      fun x => ∑ i : Fin 4, ∑ j : Fin 4, quart i i j j x := by
    funext x
    unfold euclideanSquare quart
    simp only [pow_two,Finset.sum_mul,Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    ring
  change avg a b (fun x => euclideanSquare x^2) = _
  rw [h,avg_sum a b ha _ (fun i => by fun_prop)]
  simp_rw [avg_sum a b ha _ (fun j => quart_cont _ _ j j)]
  have he (i j : Fin 4) :
      avg a b (quart i i j j) =
        if i=j then 3*avg a b (quart 0 0 1 1) else avg a b (quart 0 0 1 1) := by
    by_cases hh : i=j
    · subst j
      rw [if_pos rfl,quart_diag,quart_ratio a b ha]
    · rw [if_neg hh,quart_pair a b i j hh]
  have hsum : (∑ i : Fin 4, ∑ j : Fin 4, avg a b (quart i i j j)) =
      ∑ i : Fin 4, ∑ j : Fin 4, if i=j then 3*avg a b (quart 0 0 1 1) else avg a b (quart 0 0 1 1) := by
    apply Finset.sum_congr rfl
    intro i _
    exact Finset.sum_congr rfl (fun j _ => he i j)
  rw [hsum]
  simp only [Fin.sum_univ_succ,Fin.sum_univ_zero,Fin.val_zero,Fin.succ_zero_eq_one]
  norm_num [Fin.ext_iff]
  ring

#print axioms quad_formula
#print axioms quart_pair
#print axioms quart_ratio
#print axioms quart_trace

end YangMills.V2Review.KineticAngularMoments
