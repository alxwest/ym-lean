import YangMills.SourceCovarianceOrder
import YangMills.V2Review.GaussianCovarianceCross

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
noncomputable section

namespace YangMills.V2Review.GaussianSourceProduct

open FullBV Perturbative PerturbativeFlow GradedGaussian GaussianCovarianceCross
variable {G : CompactSimpleGaugeGroup}

/-- The printed FHH covariance in the same ordered left-derivative
product, as in the quadratic term of equation (75). -/
def printedBilinear (r : ℝ) (p : Spacetime) (P Q : JetAlgebra G) : JetAlgebra G :=
  ∑ M : BasicField G, ∑ N : BasicField G,
    (printedSourceDerivativeCovariance r M N p : ℂ) •
      (leftPartialJet (basicJet M) P * leftPartialJet (basicJet N) Q)

theorem printed_bilinear_eq (r : ℝ) (p : Spacetime) (P Q : JetAlgebra G) :
    printedBilinear r p P Q =
      ∑ M : BasicField G, ∑ N : BasicField G,
        weight r p M N • orderedCross M N P Q := by
  unfold printedBilinear weight orderedCross
  simp_rw [printedSourceDerivativeCovariance_eq_transpose]
  exact Finset.sum_comm

/-- At the undifferentiated superjet level, the full covariance-weighted
crossed term is exactly twice the source bilinear. This does not by
itself establish the nonlocal momentum-routing/product dictionary. -/
theorem full_cross_printed (r : ℝ) (p : Spacetime)
    (P Q : JetAlgebra G) (hP : parity P = P) :
    (∑ M : BasicField G, ∑ N : BasicField G, weight r p M N • basicCross M N P Q) =
      2 • printedBilinear r p P Q := by
  rw [printed_bilinear_eq, total_cross_even r p P Q hP]

def traceD (r : ℝ) (p : Spacetime) (P : JetAlgebra G) : JetAlgebra G :=
  ∑ M : BasicField G, ∑ N : BasicField G,
    weight r p M N • twice (basicJet M) (basicJet N) P

/-- Exact local Gaussian product identity for every even background and
every insertion. The source quadratic term is obtained from the linear
operator, not separately chosen to cancel a particular contact row. -/
theorem trace_product_even (r : ℝ) (p : Spacetime)
    (P Q : JetAlgebra G) (hP : parity P = P) :
    traceD r p (P*Q) - traceD r p P * Q - P * traceD r p Q =
      2 • printedBilinear r p P Q := by
  rw [← full_cross_printed r p P Q hP]
  unfold traceD basicCross
  simp_rw [smul_sub, Finset.sum_sub_distrib, Finset.sum_mul, Finset.mul_sum,
    smul_mul_assoc, mul_smul_comm]

#print axioms printed_bilinear_eq
#print axioms full_cross_printed
#print axioms trace_product_even

end YangMills.V2Review.GaussianSourceProduct
