import JWS00FieldProvenance

/-!
Optional cross-project regression. Compile ONLY against the DF-native build
environment containing JWS00FieldProvenance and its own pinned dependency
chain. Not an import of the ym-lean specification, and no DF pin change.

This tests the original native assembler with the two distinct response
polynomials. Neither of the original kernels is replaced by a tagged value.
-/
set_option autoImplicit false
noncomputable section
namespace DFYM.JWScaffold.S00Provenance
open YangMills NativeInfiniteHistory

theorem native_assembler_not_injective (L : ℕ) (j : RegionalOwner L)
    (a b : ℝ) (P : PhysicalTestKernel) (hP : P ≠ 0) :
    ¬ Function.Injective
      (k06NativeAssembly L [] [] a b :
        (RegionalMeanAtom L →₀ PhysicalTestKernel) → TestFunction →L[ℂ] ℂ) := by
  intro hinj
  obtain ⟨equalReads, distinctSources⟩ :=
    equal_entire_read_distinct_origins L j a b P hP
  exact distinctSources (congrArg (assembled L [] [] a b) (hinj equalReads))

#print axioms native_assembler_not_injective
end DFYM.JWScaffold.S00Provenance
