import YangMills.V2Review.FreePositionReference

set_option warningAsError true
set_option linter.unusedSimpArgs false
set_option backward.isDefEq.respectTransparency false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.FreeCurvatureReference
open Perturbative FreePositionReference
open scoped BigOperators

/-- Coordinate first and second derivatives of the free Green kernel.
These refer to separated points; no contact extension is chosen. -/
def first (i : Fin 4) (x : Spacetime) : ℝ :=
  -2*x i / (4*Real.pi^2*(euclideanSquare x)^2)

def second (i j : Fin 4) (x : Spacetime) : ℝ :=
  (8*x i*x j - 2*(if i=j then 1 else 0)*euclideanSquare x) /
    (4*Real.pi^2*(euclideanSquare x)^3)

private theorem square_axis (x : Spacetime) (i : Fin 4) (t : ℝ) :
    euclideanSquare (x + t • Pi.single i 1) =
      euclideanSquare x + 2*t*x i + t^2 := by
  classical
  unfold euclideanSquare
  rw [← Finset.sum_erase_add _ _ (Finset.mem_univ i)]
  have hsum : (∑ k ∈ Finset.univ.erase i, ((x + t • Pi.single i 1 : Spacetime) k) ^ 2) =
      ∑ k ∈ Finset.univ.erase i, x k ^ 2 := by
    apply Finset.sum_congr rfl
    intro k hk
    have hn := (Finset.mem_erase.mp hk).1
    simp [Pi.add_apply,Pi.smul_apply,Pi.single_eq_of_ne hn]
  rw [hsum,Pi.add_apply,Pi.smul_apply,Pi.single_eq_same]
  rw [← Finset.sum_erase_add _ (fun k => x k ^ 2) (Finset.mem_univ i)]
  simp only [smul_eq_mul,mul_one]
  ring

/-- The actual coordinate derivative of the fixed leading kernel. -/
theorem first_derivative (x : Spacetime) (i : Fin 4)
    (hx : 0 < euclideanSquare x) :
    HasDerivAt (fun t : ℝ => masslessPosition (x+t • Pi.single i 1)) (first i x) 0 := by
  have h : HasDerivAt (fun t : ℝ => euclideanSquare x + 2*t*x i+t^2) (2*x i) 0 := by
    convert! ((hasDerivAt_const 0 (euclideanSquare x)).add
      (((hasDerivAt_id (0:ℝ)).const_mul 2).mul_const (x i))).add
      ((hasDerivAt_id (0:ℝ)).pow 2) using 1 <;> norm_num
  have hh := (hasDerivAt_const 0 (1:ℝ)).div (h.const_mul (4*Real.pi^2)) (by
    change 4*Real.pi^2*(euclideanSquare x+2*0*x i+0^2) ≠ 0
    simp only [mul_zero,zero_mul,zero_pow (by norm_num : (2:ℕ) ≠ 0),add_zero]
    positivity)
  unfold first
  convert! hh using 1
  · funext t
    unfold masslessPosition
    rw [square_axis]
    rfl
  · simp
    field_simp

/-- The mixed coordinate derivative of the first Green-kernel derivative. -/
theorem second_derivative (x : Spacetime) (i j : Fin 4)
    (hx : 0 < euclideanSquare x) :
    HasDerivAt (fun t : ℝ => first i (x+t • Pi.single j 1)) (second i j x) 0 := by
  let d : ℝ := if i=j then 1 else 0
  have h : HasDerivAt (fun t : ℝ => euclideanSquare x + 2*t*x j+t^2) (2*x j) 0 := by
    convert! ((hasDerivAt_const 0 (euclideanSquare x)).add
      (((hasDerivAt_id (0:ℝ)).const_mul 2).mul_const (x j))).add
      ((hasDerivAt_id (0:ℝ)).pow 2) using 1 <;> norm_num
  have hd : HasDerivAt (fun t : ℝ => -2*(x i+t*d)) (-2*d) 0 := by
    convert! ((hasDerivAt_const 0 (x i)).add ((hasDerivAt_id (0:ℝ)).mul_const d)).const_mul (-2) using 1 <;> norm_num
  have hden : 4*Real.pi^2*(euclideanSquare x+2*0*x j+0^2)^2 ≠ 0 := by
    simp only [mul_zero,zero_mul,zero_pow (by norm_num : (2:ℕ) ≠ 0),add_zero]
    positivity
  have hh := hd.div ((h.pow 2).const_mul (4*Real.pi^2)) hden
  unfold second
  convert! hh using 1
  · funext t
    unfold first
    rw [square_axis]
    simp only [Pi.add_apply,Pi.smul_apply,smul_eq_mul]
    by_cases hij : i=j
    · subst j
      simp [d,Pi.single_eq_same]
    · simp [d,hij,Pi.single_eq_of_ne hij]
  · dsimp [d]
    simp
    split <;> field_simp <;> ring

/-- Tensor obtained by differentiating the free gauge covariance
delta_{nu,sigma} C(x-y) with the two antisymmetric curvature operators.
The minus sign is the derivative at the second point. -/
def curvatureTensor (x : Spacetime) (i j k l : Fin 4) : ℝ :=
  -(if j=l then second i k x else 0) +
    (if j=k then second i l x else 0) +
    (if i=l then second j k x else 0) -
    (if i=k then second j l x else 0)

/-- Two Gaussian cross-pairings of the canonical kinetic density
(1/4) sum_{i,j,a} F_ij^a F_ij^a. This is the fixed separated Wick
coefficient at g=0, not a nonperturbative observable. -/
def kineticWick (G : CompactSimpleGaugeGroup) (x : Spacetime) : ℝ :=
  (1/8 : ℝ) * (∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
    ∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
      ((if a=b then curvatureTensor x i j k l else 0):ℝ)^2)

def axis (r : ℝ) : Spacetime := Pi.single 0 r

theorem axis_square (r : ℝ) : euclideanSquare (axis r) = r^2 := by
  simp [axis,euclideanSquare,Fin.sum_univ_succ]

theorem second_axis (r : ℝ) (hr : r ≠ 0) (i j : Fin 4) :
    second i j (axis r) =
      ((if i=j then (if i=0 then 6 else -2) else 0):ℝ) /
        (4*Real.pi^2*r^4) := by
  unfold second
  rw [axis_square]
  fin_cases i <;> fin_cases j <;> simp [axis,Pi.single_apply] <;> field_simp <;> ring

/-- All 4^4 curvature tensor entries are determined by the same
Hessian. Summation uses the actual spacetime coordinates. -/
theorem curvature_sum_axis (r : ℝ) (hr : r ≠ 0) :
    (∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
      (curvatureTensor (axis r) i j k l)^2) =
      24/(Real.pi^4*r^8) := by
  unfold curvatureTensor
  simp_rw [second_axis r hr]
  simp only [Fin.sum_univ_succ,Fin.sum_univ_zero,Fin.val_zero,Fin.succ_zero_eq_one]
  norm_num [Fin.ext_iff]
  field_simp
  <;> ring

theorem kinetic_wick_axis (G : CompactSimpleGaugeGroup) (r : ℝ) (hr : r ≠ 0) :
    kineticWick G (axis r) = 3*(G.dimension:ℝ)/(Real.pi^4*r^8) := by
  classical
  unfold kineticWick
  have hs (a b : Fin G.dimension) :
      (∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
        ((if a=b then curvatureTensor (axis r) i j k l else 0):ℝ)^2) =
      if a=b then 24/(Real.pi^4*r^8) else 0 := by
    by_cases h : a=b
    · simp [h,curvature_sum_axis r hr]
    · simp [h]
  simp_rw [hs]
  simp
  ring

#print axioms first_derivative
#print axioms second_derivative
#print axioms curvature_sum_axis
#print axioms kinetic_wick_axis

end YangMills.V2Review.FreeCurvatureReference
