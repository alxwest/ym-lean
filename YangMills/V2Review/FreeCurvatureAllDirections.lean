import YangMills.V2Review.FreeCurvatureReference

set_option warningAsError true
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.V2Review.FreeCurvatureAllDirections
open Perturbative FreeCurvatureReference
open scoped BigOperators

/-- Numerator of the exact mixed second derivative. -/
def hessianNumerator (x : Spacetime) (i j : Fin 4) : ℝ :=
  8*x i*x j - 2*(if i=j then 1 else 0)*euclideanSquare x

def curvatureNumerator (x : Spacetime) (i j k l : Fin 4) : ℝ :=
  -(if j=l then hessianNumerator x i k else 0) +
    (if j=k then hessianNumerator x i l else 0) +
    (if i=l then hessianNumerator x j k else 0) -
    (if i=k then hessianNumerator x j l else 0)

theorem tensor_eq_div (x : Spacetime) (i j k l : Fin 4) :
    curvatureTensor x i j k l =
      curvatureNumerator x i j k l / (4*Real.pi^2*(euclideanSquare x)^3) := by
  let D := 4*Real.pi^2*(euclideanSquare x)^3
  have he (a b : Fin 4) : second a b x = hessianNumerator x a b / D := rfl
  have hi (P : Prop) [Decidable P] (z : ℝ) :
      (if P then z / D else 0) = (if P then z else 0) / D := by
    split <;> simp_all
  unfold curvatureTensor curvatureNumerator
  simp_rw [he,hi]
  change _ = _ / D
  ring

/-- Exact Euclidean angular cancellation: summing the squared tensor
numerators yields a radial expression, without rotating a chosen axis. -/
theorem numerator_sum (x : Spacetime) :
    (∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
      (curvatureNumerator x i j k l)^2) =
      384*(euclideanSquare x)^2 := by
  unfold curvatureNumerator hessianNumerator euclideanSquare
  simp only [Fin.sum_univ_succ,Fin.sum_univ_zero,Fin.val_zero,Fin.succ_zero_eq_one]
  norm_num [Fin.ext_iff]
  ring

theorem curvature_sum (x : Spacetime) (hx : 0 < euclideanSquare x) :
    (∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
      (curvatureTensor x i j k l)^2) =
      24/(Real.pi^4*(euclideanSquare x)^4) := by
  simp_rw [tensor_eq_div, div_pow, ← Finset.sum_div]
  rw [numerator_sum]
  field_simp
  <;> ring

/-- The previously axial free kinetic-density coefficient holds in every
separated Euclidean direction, with the original canonical normalization. -/
theorem kinetic_wick (G : CompactSimpleGaugeGroup) (x : Spacetime)
    (hx : 0 < euclideanSquare x) :
    kineticWick G x = 3*(G.dimension:ℝ)/(Real.pi^4*(euclideanSquare x)^4) := by
  classical
  unfold kineticWick
  have hs (a b : Fin G.dimension) :
      (∑ i : Fin 4, ∑ j : Fin 4, ∑ k : Fin 4, ∑ l : Fin 4,
        ((if a=b then curvatureTensor x i j k l else 0):ℝ)^2) =
      if a=b then 24/(Real.pi^4*(euclideanSquare x)^4) else 0 := by
    by_cases h : a=b
    · simp [h,curvature_sum x hx]
    · simp [h]
  simp_rw [hs]
  simp
  ring

#print axioms tensor_eq_div
#print axioms numerator_sum
#print axioms curvature_sum
#print axioms kinetic_wick

end YangMills.V2Review.FreeCurvatureAllDirections
