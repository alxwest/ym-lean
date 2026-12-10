import YangMills.FullBVPartialParity
import YangMills.FullBVBridge

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false
noncomputable section

namespace YangMills.V2Review.GradedGaussian
open FullBV Perturbative PerturbativeFlow
variable {G : CompactSimpleGaugeGroup}

/-- Two chronological left partials, in the original superjet convention. -/
def twice (j k : Jet G) (P : JetAlgebra G) : JetAlgebra G :=
  leftPartialJet k (leftPartialJet j P)

/-- A canonical partial reverses parity precisely for an odd leg. -/
theorem partial_parity_of_even (j : Jet G) (P : JetAlgebra G)
    (hP : parity P = P) :
    parity (leftPartialJet j P) =
      if j.field.parity then -leftPartialJet j P else leftPartialJet j P := by
  have h := leftPartialJet_parity j P
  rw [hP] at h
  cases hj : j.field.parity
  · simpa [hj] using h.symm
  · simp [hj] at h ⊢
    exact (neg_eq_iff_eq_neg.mp h.symm)

/-- Exact crossed terms in the chronological Gaussian derivative of an
even background times ANY insertion (even or odd). No unshuffle or
ghost-sign premise is imposed. -/
theorem twice_mul_even (j k : Jet G) (P Q : JetAlgebra G)
    (hP : parity P = P) (hp : j.field.parity = k.field.parity) :
    twice j k (P*Q) - twice j k P * Q - P * twice j k Q =
      (if j.field.parity then -leftPartialJet j P else leftPartialJet j P) *
        leftPartialJet k Q + leftPartialJet k P * leftPartialJet j Q := by
  have hj := partial_parity_of_even j P hP
  unfold twice
  rw [leftPartialJet_mul]
  cases h : j.field.parity
  · have hk : k.field.parity = false := hp.symm.trans h
    simp only [h, hk, if_false, if_true, hP, map_add, leftPartialJet_mul]
    abel_nf
    simp
  · have hk : k.field.parity = true := hp.symm.trans h
    simp only [h, hk, if_false, if_true, hP, map_add, leftPartialJet_mul] at hj ⊢
    rw [hj]
    abel

/-- In a ghost pair the reverse coefficient has the opposite sign.
Combining both orientations recovers exactly the original bilinear
order (d_N L)(d_M F), rather than a freely adjustable sign. -/
theorem paired_cross_even (j k : Jet G) (P Q : JetAlgebra G)
    (hP : parity P = P) (hp : j.field.parity = k.field.parity) (c : ℂ) :
    c • (twice j k (P*Q) - twice j k P * Q - P * twice j k Q) +
      (if j.field.parity then -c else c) •
        (twice k j (P*Q) - twice k j P * Q - P * twice k j Q) =
      (2*c) • (leftPartialJet k P * leftPartialJet j Q +
        (if j.field.parity then -leftPartialJet j P * leftPartialJet k Q
          else leftPartialJet j P * leftPartialJet k Q)) := by
  rw [twice_mul_even j k P Q hP hp, twice_mul_even k j P Q hP hp.symm]
  let X := leftPartialJet j P * leftPartialJet k Q
  let Y := leftPartialJet k P * leftPartialJet j Q
  cases hj : j.field.parity
  · have hk : k.field.parity = false := hp.symm.trans hj
    simp only [hj,hk,if_false,if_true]
    change c • (X+Y) + c • (Y+X) = (2*c) • (Y+X)
    rw [add_comm X Y, ← add_smul, two_mul]
  · have hk : k.field.parity = true := hp.symm.trans hj
    simp only [hj,hk,if_false,if_true,neg_mul]
    have hX : (-leftPartialJet j P) * leftPartialJet k Q = -X := by exact neg_mul (α := JetAlgebra G) _ _
    have hY : (-leftPartialJet k P) * leftPartialJet j Q = -Y := by exact neg_mul (α := JetAlgebra G) _ _
    rw [hX, hY]
    change c • (-X+Y) + (-c) • (-Y+X) = (2*c) • (Y + -X)
    rw [show -X+Y = Y + -X by abel,
      show -Y+X = -(Y + -X) by abel, neg_smul_neg,
      ← add_smul, two_mul]

#print axioms partial_parity_of_even
#print axioms twice_mul_even
#print axioms paired_cross_even

end YangMills.V2Review.GradedGaussian
