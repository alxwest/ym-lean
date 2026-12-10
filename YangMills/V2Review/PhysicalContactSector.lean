import YangMills.MultiWardRestoration

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
noncomputable section

namespace YangMills.V2Review.PhysicalContactSector
open Perturbative PerturbativeFlow
variable {G : CompactSimpleGaugeGroup}

/-- Only the original Ward ghost-number support condition, separated
from the inconsistent convergence/transport package. -/
def GhostSupport (coeff : ContactAnomalyCoefficients G) : Prop :=
  ∀ loop U A B w C, 0 < U → coeff loop U A B w C ≠ 0 →
    C.ghostNumber = A.ghostNumber + B.ghostNumber + 1

theorem support_of_original {L : InsertedFlowFamily G}
    {coeff : ContactAnomalyCoefficients G} {F : FullContactAnomaly G}
    {mu : RenormalizationScale} (h : ContactAnomalyTransportConditions L coeff F mu) :
    GhostSupport coeff := by
  intro loop U A B w C hU hn
  exact (h.support loop U A B w C hU hn).2.2.2.2.1

/-- The anomalous contact of two ghost-neutral inputs cannot output a
ghost-neutral field. This is a support theorem, not use of an empty type. -/
theorem neutral_pair_zero {coeff : ContactAnomalyCoefficients G}
    (h : GhostSupport coeff) (loop : ℕ) (U : ℝ) (hU : 0 < U)
    (A B C : LocalMonomial G) (w : ContactDerivativeIndex)
    (hA : A.ghostNumber = 0) (hB : B.ghostNumber = 0)
    (hC : C.ghostNumber = 0) :
    coeff loop U A B w C = 0 := by
  by_contra hn
  have he := h loop U A B w C hU hn
  rw [hA,hB,hC] at he
  norm_num at he

/-- The finite identity-output row is absent from the neutral-neutral
physical sector at every loop, cutoff and derivative index. -/
theorem neutral_pair_unit_zero {coeff : ContactAnomalyCoefficients G}
    (h : GhostSupport coeff) (loop : ℕ) (U : ℝ) (hU : 0 < U)
    (A B : LocalMonomial G) (w : ContactDerivativeIndex)
    (hA : A.ghostNumber = 0) (hB : B.ghostNumber = 0) :
    coeff loop U A B w 0 = 0 := by
  exact neutral_pair_zero h loop U hU A B 0 w hA hB (by simp [LocalMonomial.ghostNumber])

/-- Extend the exact zero to arbitrary finite physical lifts, not just
a single monomial. The two supports remain distinct. -/
theorem neutral_lift_pair_zero {coeff : ContactAnomalyCoefficients G}
    (h : GhostSupport coeff) (loop : ℕ) (U : ℝ) (hU : 0 < U)
    (P Q : LocalMonomial G →₀ ℂ) (C : LocalMonomial G) (w : ContactDerivativeIndex)
    (hP : ∀ A, P A ≠ 0 → A.ghostNumber = 0)
    (hQ : ∀ B, Q B ≠ 0 → B.ghostNumber = 0)
    (hC : C.ghostNumber = 0) :
    P.sum (fun A a => Q.sum (fun B b => a*b*coeff loop U A B w C)) = 0 := by
  classical
  unfold Finsupp.sum
  apply Finset.sum_eq_zero
  intro A hA
  apply Finset.sum_eq_zero
  intro B hB
  dsimp only
  rw [neutral_pair_zero h loop U hU A B C w
    (hP A (Finsupp.mem_support_iff.mp hA))
    (hQ B (Finsupp.mem_support_iff.mp hB)) hC, mul_zero]

/-- In V1's own quantum observable lift interface, the physical support
ensures the premise of neutral_lift_pair_zero without assuming E16. -/
theorem physical_lift_pair_unit_zero
    {form : InvariantForm G} (e : ColorFrame form)
    {anomalyCoeff : ℝ → LocalAnomalyCoefficients G} {Q1 : QuantumWardLimit G}
    {lift : QuantumObservableLift G} (hLift : QuantumObservableLift.Compatible e anomalyCoeff Q1 lift)
    {coeff : ContactAnomalyCoefficients G} (h : GhostSupport coeff)
    (g : ℝ) (p q : InvariantInsertionLabel G) (a b loop : ℕ)
    (U : ℝ) (hU : 0 < U) (w : ContactDerivativeIndex) :
    (lift.physicalCoefficient g p a).sum (fun A x =>
      (lift.physicalCoefficient g q b).sum (fun B y =>
        x*y*coeff loop U A B w 0)) = 0 := by
  apply neutral_lift_pair_zero h loop U hU _ _ 0 w
  · intro A hA
    exact (hLift.physical_support g p a A hA).2.2.1
  · intro B hB
    exact (hLift.physical_support g q b B hB).2.2.1
  · simp [LocalMonomial.ghostNumber]

#print axioms support_of_original
#print axioms neutral_pair_zero
#print axioms neutral_pair_unit_zero
#print axioms neutral_lift_pair_zero
#print axioms physical_lift_pair_unit_zero

end YangMills.V2Review.PhysicalContactSector
