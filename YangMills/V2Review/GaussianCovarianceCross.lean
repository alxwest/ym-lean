import YangMills.V2Review.GradedGaussian

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false

noncomputable section
namespace YangMills.V2Review.GaussianCovarianceCross

open FullBV Perturbative PerturbativeFlow GradedGaussian
variable {G : CompactSimpleGaugeGroup}

/-- Use precisely the original undifferentiated basic field jet. -/
def basicJet (M : BasicField G) : Jet G := ⟨.inl M,0⟩

def weight (r : ℝ) (p : Spacetime) (M N : BasicField G) : ℂ :=
  basicDerivativeCovariance r M N p

/-- Opposite ghost orientations are antisymmetric; even pairs are symmetric.
This is the original covariance, not a proposed change. -/
theorem weight_reverse (r : ℝ) (p : Spacetime) (M N : BasicField G) :
    weight r p N M = if M.fermionic then -weight r p M N else weight r p M N := by
  cases M <;> cases N <;> simp [weight,basicDerivativeCovariance,BasicField.fermionic,eq_comm, and_comm] <;> split <;> simp_all

theorem weight_parity (r : ℝ) (p : Spacetime) (M N : BasicField G)
    (h : weight r p M N ≠ 0) : M.fermionic = N.fermionic := by
  cases M <;> cases N <;> simp_all [weight,basicDerivativeCovariance,BasicField.fermionic]

def basicCross (M N : BasicField G) (P Q : JetAlgebra G) : JetAlgebra G :=
  twice (basicJet M) (basicJet N) (P*Q) -
    twice (basicJet M) (basicJet N) P * Q -
    P * twice (basicJet M) (basicJet N) Q

def orderedCross (M N : BasicField G) (P Q : JetAlgebra G) : JetAlgebra G :=
  leftPartialJet (basicJet N) P * leftPartialJet (basicJet M) Q

/-- For an even background the direct graded Leibniz rule gives the sum
of the two covariance orientations, with no selectable sign. -/
theorem weighted_cross_even (r : ℝ) (p : Spacetime) (M N : BasicField G)
    (P Q : JetAlgebra G) (hP : parity P = P) :
    weight r p M N • basicCross M N P Q =
      weight r p M N • orderedCross M N P Q +
        weight r p N M • orderedCross N M P Q := by
  by_cases hz : weight r p M N = 0
  · have hz' : weight r p N M = 0 := by rw [weight_reverse,hz]; split <;> simp
    simp [hz,hz']
  · have hp : (basicJet M).field.parity = (basicJet N).field.parity :=
      weight_parity r p M N hz
    unfold basicCross
    rw [twice_mul_even (basicJet M) (basicJet N) P Q hP hp, weight_reverse r p M N]
    change weight r p M N •
      ((if M.fermionic then -leftPartialJet (basicJet M) P else leftPartialJet (basicJet M) P) *
        leftPartialJet (basicJet N) Q + orderedCross M N P Q) =
      _
    cases hm : M.fermionic
    · simp only [hm, if_false, Bool.false_eq_true, smul_add, orderedCross]
      abel
    · simp only [hm, if_true, smul_add, orderedCross]
      have hn : (-leftPartialJet (basicJet M) P) * leftPartialJet (basicJet N) Q =
          -(leftPartialJet (basicJet M) P * leftPartialJet (basicJet N) Q) :=
        neg_mul (α := JetAlgebra G) _ _
      rw [hn, smul_neg]
      have hs : (-weight r p M N) •
          (leftPartialJet (basicJet M) P * leftPartialJet (basicJet N) Q) =
          -(weight r p M N • (leftPartialJet (basicJet M) P * leftPartialJet (basicJet N) Q)) :=
        neg_smul (weight r p M N) (leftPartialJet (basicJet M) P * leftPartialJet (basicJet N) Q)
      rw [hs]
      abel

/-- Complete original color/species covariance sum. In particular this
holds for arbitrary odd antifield/ghost insertion Q. -/
theorem total_cross_even (r : ℝ) (p : Spacetime)
    (P Q : JetAlgebra G) (hP : parity P = P) :
    (∑ M : BasicField G, ∑ N : BasicField G, weight r p M N • basicCross M N P Q) =
      2 • (∑ M : BasicField G, ∑ N : BasicField G, weight r p M N • orderedCross M N P Q) := by
  simp_rw [weighted_cross_even r p _ _ P Q hP, Finset.sum_add_distrib]
  rw [show (∑ M : BasicField G, ∑ N : BasicField G, weight r p N M • orderedCross N M P Q) =
      (∑ M : BasicField G, ∑ N : BasicField G, weight r p M N • orderedCross M N P Q) from Finset.sum_comm]
  rw [two_nsmul]

#print axioms weight_reverse
#print axioms weight_parity
#print axioms weighted_cross_even
#print axioms total_cross_even

end YangMills.V2Review.GaussianCovarianceCross
