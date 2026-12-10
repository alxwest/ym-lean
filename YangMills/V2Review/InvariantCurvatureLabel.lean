import YangMills.StressSymbols
import YangMills.QuantumObservableLift

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
set_option maxHeartbeats 1200000
noncomputable section
namespace YangMills.V2Review.InvariantCurvatureLabel
open Perturbative PerturbativeFlow

variable {G : CompactSimpleGaugeGroup}

/-- Actual tangent-coordinate unit vectors, not an auxiliary color frame. -/
def coord (a : Fin G.dimension) : G.Algebra := Pi.single a 1

theorem coord_expand (X : G.Algebra) : (∑ a : Fin G.dimension, X a • coord a) = X := by
  funext b
  change (∑ a : Fin G.dimension, (fun k : Fin G.dimension => X a * (Pi.single (M := fun _ : Fin G.dimension => ℝ) a 1) k)) b = X b
  rw [Finset.sum_apply]
  simp [Pi.single_apply,mul_ite,eq_comm]

/-- A bilinear curvature label in the fixed tangent-model variables. -/
def pairPoly (B : InvariantForm G) (j k : CurvatureJet) : CurvatureJetPolynomial G :=
  ∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
    MvPolynomial.C (B.bilinear (coord a) (coord b)) *
      MvPolynomial.X (j,a) * MvPolynomial.X (k,b)

theorem bilinear_coordinates (B : InvariantForm G) (X Y : G.Algebra) :
    (∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
      B.bilinear (coord a) (coord b) * X a * Y b) = B.bilinear X Y := by
  conv_rhs => rw [← coord_expand X, ← coord_expand Y]
  simp only [map_sum, map_smul, LinearMap.sum_apply, LinearMap.smul_apply, smul_eq_mul,
    Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  ring

theorem pair_evaluate (B : InvariantForm G) (j k : CurvatureJet)
    (v : CurvatureJetAssignment G) :
    (pairPoly B j k).evaluate v = B.bilinear (v j) (v k) := by
  unfold pairPoly CurvatureJetPolynomial.evaluate
  simp only [map_sum,map_mul,MvPolynomial.eval_C,MvPolynomial.eval_X]
  exact bilinear_coordinates B (v j) (v k)

/-- Expose the precise global adjoint-form preservation obligation, rather
than treating infinitesimal bracket invariance as an already proved global
group theorem. -/
def AdPreserves (B : InvariantForm G) : Prop :=
  ∀ g (X Y : G.Algebra), B.bilinear (G.adjoint g X) (G.adjoint g Y) = B.bilinear X Y

theorem pair_invariant (B : InvariantForm G) (h : AdPreserves B) (j k : CurvatureJet) :
    (pairPoly B j k).IsInvariant := by
  intro g v
  rw [pair_evaluate,pair_evaluate]
  exact h g (v j) (v k)

def pairLabel (B : InvariantForm G) (h : AdPreserves B) (j k : CurvatureJet) :
    InvariantInsertionLabel G :=
  ⟨pairPoly B j k,pair_invariant B h j k⟩

theorem pair_onConnection (B : InvariantForm G) (j k : CurvatureJet)
    (A : Connection G) (x : Spacetime) :
    (pairPoly B j k).onConnection A x = B.bilinear (j.evaluate A x) (k.evaluate A x) :=
  pair_evaluate B j k _

/-- The coordinate coefficients of the actual chosen orthonormal frame
contract to the Kronecker delta in the same invariant form. -/
theorem frame_contract {B : InvariantForm G} (e : ColorFrame B)
    (c d : Fin G.dimension) :
    (∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
      B.bilinear (coord a) (coord b) * e.basis c a * e.basis d b) =
      if c=d then 1 else 0 := by
  rw [bilinear_coordinates,e.orthonormal]

private theorem sum_exchange {R : Type*} [AddCommMonoid R]
    {A B C D : Type*} [Fintype A] [Fintype B] [Fintype C] [Fintype D]
    (f : A → B → C → D → R) :
    (∑ a, ∑ b, ∑ c, ∑ d, f a b c d) =
      ∑ c, ∑ d, ∑ a, ∑ b, f a b c d := by
  calc
    _ = ∑ a, ∑ c, ∑ b, ∑ d, f a b c d := by
      apply Finset.sum_congr rfl; intro a _; exact Finset.sum_comm
    _ = ∑ c, ∑ a, ∑ b, ∑ d, f a b c d := Finset.sum_comm
    _ = ∑ c, ∑ a, ∑ d, ∑ b, f a b c d := by
      apply Finset.sum_congr rfl; intro c _
      apply Finset.sum_congr rfl; intro a _
      exact Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl; intro c _; exact Finset.sum_comm

/-- Exact insertion substitution through the original fixed algebra map.
This holds for every pair of ordered curvature jets, including descendants. -/
theorem pair_insertion {B : InvariantForm G} (e : ColorFrame B)
    (j k : CurvatureJet) :
    classicalInsertionPolynomial e (pairPoly B j k) =
      ∑ c : Fin G.dimension, curvatureJetPolynomial e j c * curvatureJetPolynomial e k c := by
  classical
  unfold pairPoly
  simp only [map_sum,map_mul,classicalInsertionPolynomial_constant,classicalInsertionPolynomial_variable,
    classicalJetCoordinatePolynomial,Finset.mul_sum,Finset.sum_mul]
  rw [sum_exchange]
  have he (c d : Fin G.dimension) :
      (∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
        MvPolynomial.C (B.bilinear (coord a) (coord b)) *
          (MvPolynomial.C (e.basis c a) * curvatureJetPolynomial e j c) *
          (MvPolynomial.C (e.basis d b) * curvatureJetPolynomial e k d)) =
      MvPolynomial.C (if c=d then (1:ℝ) else 0) *
        (curvatureJetPolynomial e j c * curvatureJetPolynomial e k d) := by
    calc
      _ = ∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
        MvPolynomial.C (B.bilinear (coord a) (coord b) * e.basis c a * e.basis d b) *
          (curvatureJetPolynomial e j c * curvatureJetPolynomial e k d) := by
        apply Finset.sum_congr rfl; intro a _
        apply Finset.sum_congr rfl; intro b _
        rw [map_mul,map_mul]
        ring
      _ = _ := by
        simp_rw [← Finset.sum_mul, ← map_sum]
        rw [frame_contract e]
  -- Normalize the product order before applying the color contraction.
  have hs : (∑ c : Fin G.dimension, ∑ d : Fin G.dimension,
      ∑ a : Fin G.dimension, ∑ b : Fin G.dimension,
      (MvPolynomial.C (B.bilinear (coord a) (coord b)) *
        (MvPolynomial.C (e.basis c a) * curvatureJetPolynomial e j c)) *
        (MvPolynomial.C (e.basis d b) * curvatureJetPolynomial e k d)) =
      ∑ c : Fin G.dimension, ∑ d : Fin G.dimension,
        MvPolynomial.C (if c=d then (1:ℝ) else 0) *
          (curvatureJetPolynomial e j c * curvatureJetPolynomial e k d) := by
    apply Finset.sum_congr rfl; intro c _
    exact Finset.sum_congr rfl (fun d _ => he c d)
  rw [Finset.sum_comm,hs]
  simp [MvPolynomial.C_1, MvPolynomial.C_0, Finset.sum_ite_eq, eq_comm]

#print axioms pair_evaluate
#print axioms pair_invariant
#print axioms frame_contract
#print axioms pair_insertion

end YangMills.V2Review.InvariantCurvatureLabel
