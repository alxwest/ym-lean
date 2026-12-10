import YangMills.VacuumWordContinuation

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false

/-!
# Provenance-safe physical comparison (review only)

An intrinsic source is a parameter of its native construction, not a
field of the universal JW target. A comparison uses physical labels and
actual same-domain products and distributions. No inverse map from
physical observables to intrinsic sources is required or justified.
In particular this file introduces neither a microscopic connection nor
a microscopic spacetime, and does not import a Wilson hierarchy.
-/

noncomputable section
open MeasureTheory
open scoped BigOperators

namespace YangMills.V2Review.FieldProvenance

universe u v w
variable {I : Type v} {G : CompactSimpleGaugeGroup.{u}}
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
variable {Q : WightmanData H} {C : RenormalizedCompositeMap Q G}

/-- This is a pullback of the actual physical operator word, not a quotient
of the native source type. Each leg keeps its original native input. -/
def physicalWord (C : RenormalizedCompositeMap Q G)
    (label : I → CurvatureJetPolynomial.invariantAlgebra G)
    (mu : RenormalizationScale) (inputs : List (I × TestFunction)) : Q.domain :=
  C.word mu (inputs.map fun it => (label it.1, it.2))

/-- An actual same-theory matrix element, on the existing common domain. -/
def physicalMoment (C : RenormalizedCompositeMap Q G)
    (label : I → CurvatureJetPolynomial.invariantAlgebra G)
    (mu : RenormalizationScale) (inputs : List (I × TestFunction)) : ℂ :=
  inner ℂ (Q.vacuum : H) (physicalWord C label mu inputs : H)

/-- Actual operator equality permits substitution inside every word, including
mixed words. It gives no equality of the source inputs. -/
theorem actWord_congr {mu : RenormalizationScale}
    {label other : I → CurvatureJetPolynomial.invariantAlgebra G}
    (h : ∀ i, C.field mu (label i) = C.field mu (other i))
    (inputs : List (I × TestFunction)) (state : Q.domain) :
    OPE.actWord C mu (inputs.map fun it => (label it.1, it.2)) state =
      OPE.actWord C mu (inputs.map fun it => (other it.1, it.2)) state := by
  induction inputs with
  | nil => rfl
  | cons head tail ih =>
    rcases head with ⟨i, f⟩
    simp only [List.map_cons, OPE.actWord, h i, ih]

/-- The same operator substitution gives equality on the full Schwartz
distribution, not just separated point values. Tensor density is the
existing physical kernel's density, not a new reference axiom. -/
theorem kernel_congr {mu : RenormalizationScale} (K : OPE.MultiKernels C)
    (n : ℕ) (left right : Fin (n+1) → CurvatureJetPolynomial.invariantAlgebra G)
    (h : ∀ i, C.field mu (left i) = C.field mu (right i))
    (a b : Q.domain) :
    K.kernel n mu (fun i => left i.castSucc) (left (Fin.last n)) a b =
      K.kernel n mu (fun i => right i.castSucc) (right (Fin.last n)) a b := by
  let L := K.kernel n mu (fun i => left i.castSucc) (left (Fin.last n)) a b
  let R := K.kernel n mu (fun i => right i.castSucc) (right (Fin.last n)) a b
  have on_tensors : Set.EqOn L R
      (Set.range fun fsf : (Fin n → TestFunction) × TestFunction =>
        K.tensor n fsf.1 fsf.2) := by
    rintro _ ⟨⟨fs, f⟩, rfl⟩
    dsimp [L, R]
    rw [K.actual_fields, K.actual_fields, h (Fin.last n)]
    have eL : (List.ofFn fun i : Fin n => (left i.castSucc, fs i)) =
        (List.ofFn fun i : Fin n => (i.castSucc, fs i)).map
          (fun it => (left it.1, it.2)) := by
      rw [List.map_ofFn]
      rfl
    have eR : (List.ofFn fun i : Fin n => (right i.castSucc, fs i)) =
        (List.ofFn fun i : Fin n => (i.castSucc, fs i)).map
          (fun it => (right it.1, it.2)) := by
      rw [List.map_ofFn]
      rfl
    rw [eL, eR, actWord_congr h]
  have on_span : Set.EqOn L R
      (Submodule.span ℂ (Set.range fun fsf : (Fin n → TestFunction) × TestFunction =>
        K.tensor n fsf.1 fsf.2)) := LinearMap.eqOn_span' on_tensors
  apply DFunLike.ext
  intro f
  exact L.continuous.ext_on (K.tensor_dense n) R.continuous on_span ▸ rfl

/-- Actual classical identities are still enforced on the physical side.
They identify the operator distribution, not native generating objects. -/
theorem kernel_of_classical_relations {mu : RenormalizationScale}
    (K : OPE.MultiKernels C) (hC : C.Compatible)
    (n : ℕ) (left right : Fin (n+1) → CurvatureJetPolynomial.invariantAlgebra G)
    (h : ∀ i, CurvatureJetPolynomial.sameOnConnections
      (left i : CurvatureJetPolynomial G) (right i : CurvatureJetPolynomial G))
    (a b : Q.domain) :
    K.kernel n mu (fun i => left i.castSucc) (left (Fin.last n)) a b =
      K.kernel n mu (fun i => right i.castSucc) (right (Fin.last n)) a b :=
  kernel_congr K n left right (fun i => hC.relations mu _ _ (h i)) a b

/-- Optional route interface: actual native joint test distributions and
the existing physical continuation. The native law is an input to this
bridge, to be constructed and verified by that route; this is not an
independent YM reference, an existence result, or a new JW requirement.
Every ordered word of native sources is compared at every scale. -/
def EuclideanJointCorrespondence {K : OPE.MultiKernels C}
    (V : PhysicalWords.VacuumWordContinuation K)
    (label : I → CurvatureJetPolynomial.invariantAlgebra G)
    (native : (n : ℕ) → RenormalizationScale → (Fin (n+1) → I) →
      PhysicalWords.WordTest (n+1) → ℂ) : Prop :=
  ∀ n mu inputs test, PhysicalWords.OrderedEuclideanTest test →
    native n mu inputs test =
      V.euclideanObservation n mu (label ∘ inputs) test

/-- The contact-sensitive Minkowski correspondence is separately tested on
the full compact test domain of the actual same-theory distribution. -/
def MinkowskiJointCorrespondence (K : OPE.MultiKernels C)
    (label : I → CurvatureJetPolynomial.invariantAlgebra G)
    (native : (n : ℕ) → RenormalizationScale → (Fin (n+1) → I) →
      PhysicalWords.WordTest (n+1) → ℂ) : Prop :=
  ∀ n mu inputs (test : PhysicalWords.WordTest (n+1)), HasCompactSupport test →
    native n mu inputs test =
      PhysicalWords.vacuumWordDistribution K n mu (label ∘ inputs) test

/-- A concrete same-history product law for routes where joint responses are
given by products of random responses. It is optional; CR may supply its
proved joint laws by limits or other native constructions instead. -/
def sameHistoryProduct {Ω : Type w} [MeasurableSpace Ω]
    (law : Measure Ω) (read : I → Ω → ℂ) (inputs : List I) : ℂ :=
  ∫ ω, (inputs.map fun i => read i ω).prod ∂law

/-- A decoder into intrinsic sources cannot exist after an observable collision,
even if the observable is a full test functional or a whole family of moments. -/
theorem no_source_decoder {A : Type w} (read : I → A) {i j : I}
    (distinct : i ≠ j) (equalReading : read i = read j) :
    ¬ ∃ decode : A → I, ∀ k, decode (read k) = k := by
  rintro ⟨decode, h⟩
  exact distinct ((h i).symm.trans ((congrArg decode equalReading).trans (h j)))

/-- Equality of an arbitrary full family of observed functions cannot make
a value-only map recover a distinction already proved by the native route. -/
theorem no_decoder_of_all_tests {T A : Type*} (read : I → T → A) {i j : I}
    (distinct : i ≠ j) (same : ∀ t, read i t = read j t) :
    ¬ ∃ decode : (T → A) → I, ∀ k, decode (read k) = k :=
  no_source_decoder read distinct (funext same)

end YangMills.V2Review.FieldProvenance
