import YangMills.ExistenceOnly

set_option warningAsError true

/-!
# V2 review: physical witness fragment

This is a projection of retained V1 physical obligations, not a Yang--Mills
identification predicate or an accepted verifier target. In particular the
independently prescribed UV, OPE, RG and stress matching conditions must still
be supplied by the reviewed V2 identification layer. No V1 definition changes.
-/
noncomputable section

namespace YangMills.V2Review
open Perturbative PerturbativeFlow

universe u

/-- Same-theory physical data retained from the original existence candidate.
No microscopic regulator or auxiliary gauge-fixed engine is a field here.
Physical Yang--Mills identification is deliberately not claimed by this record. -/
structure PhysicalCore (G : CompactSimpleGaugeGroup.{u}) where
  theory : QuantumTheory
  qft_axioms : WightmanAxioms theory.State theory.fields
  fieldExcitation : theory.fields.HasFieldExcitation
  vacuumKernels : WightmanVacuumKernels theory.fields
  form : InvariantForm G
  colorFrame : ColorFrame form
  referenceScale : RenormalizationScale
  basis : OPE.FilteredBasis G
  composites : RenormalizedCompositeMap theory.fields G
  correspondence : composites.Compatible
  kernels : OPE.MultiKernels composites
  coefficients : OPE.MultiCoefficients basis
  physical_ope : OPE.WeakMultiExpansion kernels basis referenceScale coefficients
  vacuumContinuation : PhysicalWords.VacuumWordContinuation kernels
  stress : StressTensorData theory.fields G composites
  stress_compatible : stress.Compatible
  stress_form : stress.traceForm = form
  stress_scale : stress.scale = referenceScale

/-- The spectral clause refers to the Hamiltonian of this exact physical core.
It is not a new free spectrum or a regulator gap. -/
structure PhysicalCoreWithGap (G : CompactSimpleGaugeGroup.{u}) where
  physical : PhysicalCore G
  qft_and_gap : GappedWightmanTheory physical.theory.State physical.theory.fields

/-- Preserve these exact original physical fields and proofs. This projection
does not assert existence of a V1 candidate, nor equivalence of the core to JW. -/
def fromV1Existence {G : CompactSimpleGaugeGroup.{u}}
    (c : FilteredExistenceCandidate G) : PhysicalCore G where
  theory := c.theory
  qft_axioms := c.qft_axioms
  fieldExcitation := c.fieldExcitation
  vacuumKernels := c.vacuumKernels
  form := c.form
  colorFrame := c.colorFrame
  referenceScale := c.engine.referenceScale
  basis := c.basis
  composites := c.composites
  correspondence := c.sector.correspondence
  kernels := c.kernels
  coefficients := c.coefficients
  physical_ope := c.sector.physical_ope
  vacuumContinuation := c.sector.vacuumContinuation
  stress := c.stress
  stress_compatible := c.sector.same_stress.1
  stress_form := c.sector.same_stress.2.1
  stress_scale := c.sector.same_stress.2.2.1

def fromV1MassGap {G : CompactSimpleGaugeGroup.{u}}
    (c : FilteredGeneratedCandidate G) : PhysicalCoreWithGap G where
  physical := fromV1Existence c.toExistenceOnly
  qft_and_gap := c.qft_and_gap

/-- The projected gap is a property of the identical original physical QFT. -/
theorem fromV1MassGap_same_theory {G : CompactSimpleGaugeGroup.{u}}
    (c : FilteredGeneratedCandidate G) :
    (fromV1MassGap c).physical.theory = c.theory := rfl

#print axioms fromV1Existence
#print axioms fromV1MassGap
#print axioms fromV1MassGap_same_theory

end YangMills.V2Review
