import YangMills.RenormalizationGroup
import YangMills.V2Review.OpenAIFormalMixing

/-!
# V1 coordinate scheme transport and the extracted formal frame algebra

This is an exact bridge on the physical label module, not an assertion
that OpenAI's free-shell sectors are already equivalent to V1 labels.
The formula holds on the full test domain, including contact tests.
-/
set_option autoImplicit false
set_option warningAsError true
noncomputable section

namespace YangMills.V2Review.OpenAISchemeBridge
open scoped BigOperators

variable {n : ℕ}

/-- A tested old OPE coefficient, with arbitrary incoming label vectors
and the outgoing vector written in the old physical coordinates. -/
def oldOutput (coeff : Fin n → Fin n → Fin n → RG.Distribution)
    (u v : Fin n → ℂ) (test : TestFunction) : Fin n → ℂ :=
  ∑ i : Fin n, ∑ j : Fin n, ∑ k : Fin n,
    (u i * v j * coeff i j k test) • Pi.single k 1

/-- The V1 scheme change is exactly forward transport on BOTH input
legs and inverse transport on the output leg, with no transpose or
identification of native sources. This holds for every test, not just
separated configurations. -/
theorem schemeTransform_apply
    (M : (Fin n → ℂ) ≃ₗ[ℂ] (Fin n → ℂ))
    (coeff : Fin n → Fin n → Fin n → RG.Distribution)
    (a b c : Fin n) (test : TestFunction) :
    RG.schemeTransform M coeff a b c test =
      M.symm (oldOutput coeff (M (Pi.single a 1)) (M (Pi.single b 1)) test) c := by
  classical
  unfold RG.schemeTransform oldOutput
  simp only [LinearMap.sum_apply, LinearMap.smul_apply, map_sum, map_smul,
    Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro k _
  ring

variable {G : CompactSimpleGaugeGroup}
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
variable {Q : WightmanData H}

/-- Actual linear combinations of the existing same-theory operators.
Neither this map nor the formal frame inverse requires it to be injective. -/
def physicalLabelField (C : RenormalizedCompositeMap Q G)
    (mu : RenormalizationScale)
    (labels : Fin n → CurvatureJetPolynomial.invariantAlgebra G)
    (v : Fin n → ℂ) : TestFunction →ₗ[ℂ] Q.domain →ₗ[ℂ] Q.domain :=
  ∑ j : Fin n, v j • C.field mu (labels j)

/-- Specialize the extracted two-sided formal inverse to the actual V1
label space, then apply the same physical operator map. The identity
holds independently of any redundancy in the operator labels. -/
theorem formal_inverse_actual_fields
    (C : RenormalizedCompositeMap Q G) (mu : RenormalizationScale)
    (labels : Fin n → CurvatureJetPolynomial.invariantAlgebra G)
    (A : OpenAIFormalMixing.Frame (Fin n → ℂ))
    (lead : A 0 = LinearMap.id) (k : ℕ) (v : Fin n → ℂ) :
    physicalLabelField C mu labels
      (OpenAIFormalMixing.cauchy _ (OpenAIFormalMixing.inverseFrame _ A) A k v) =
      (if k = 0 then physicalLabelField C mu labels v else 0) ∧
    physicalLabelField C mu labels
      (OpenAIFormalMixing.cauchy _ A (OpenAIFormalMixing.inverseFrame _ A) k v) =
      (if k = 0 then physicalLabelField C mu labels v else 0) := by
  obtain ⟨h₁,h₂⟩ := OpenAIFormalMixing.inverseFrame_apply _ A lead k v
  rw [h₁,h₂]
  split_ifs <;> simp [physicalLabelField]

end YangMills.V2Review.OpenAISchemeBridge
