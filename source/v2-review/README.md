# JW V2: regulator-independent physical identification review

Date: 2026-12-10. **Review proposal only; not an activated specification or proof admission.**

- V1 review base: `da44eaa385417428ad60583fc41b1d7d5d0f2af1`.
- V1 pinned in DF: `f904e5662b8908f2bbdde659a16ca95c45120a2c`.
- Frozen DF evidence: `c96eb3a7e3a2f14b5b709d498769a19360f6ff7f`.
- No changes to V1, its exact targets, checker, requirement registry, axiom allowlist, or admission policy. No claim of a new Yang–Mills existence theorem. Do not promote V2 before source fidelity, mathematical consistency and explicit review.

## 1. Exact defect, and its scope

The original `FilteredGeneratedCandidate` and `FilteredExistenceCandidate` require `engine : FixedFlowSystem colorFrame` and `wardFamily : LocalWardFlowFamily engine`. In `MultiWardRestoration.lean`, `FullMultiWardRestoration.same_contact` requires `FullQuantumContactCompatible`. This requires both coupled contact transport and `same_limit`, which invokes `ContactAnomalyLimit.Compatible` for all admissible input/output monomials and each coupling.

The [DF universal obstruction](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/DFYM/JWS11SchemeIndependentPairObstruction.lean) proves that all allowed schemes force the same one-loop, zero-contact-derivative, unit-output coefficient for inputs A_i^a and A_i^b antighost^d, at sufficiently large UV cutoff. The coupled transport, full bare UV channel, flow and normalization already fix that coefficient. An actual compact simple group has a nonzero structure constant; the coupling requirement includes g=1. The coefficient therefore has no finite limit. The [projection](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/DFYM/JWS11OriginalVerifierObstruction.lean) derives emptiness of both original candidate types for every supplied actual group, without an admitted native field or recurrence premise. See the [S00 verification receipt](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/streams/checkpoints/S00/2026-12-10-goal27-e16-original-verifier-obstruction.md).

The ordinary contact extension is also rigid for this channel: dimensions 1+2=3 fall below the two-insertion dimension-four threshold. [Proof](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/DFYM/JWS11PairContactCountertermObstruction.lean). The Ward support bound allows only the identity output and derivative zero. This is not a numerical observation, not only a failed choice of engine, and not a refutation of CR, the original Clay problem or perturbative Yang–Mills.

### Independent scalar diagnostic

The [Lean scalar trace](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/DFYM/JWS11PairWardLogTrace.lean) uses the four-dimensional integrand

    D(r,U,p) = (2/r^3) exp(-|p|²/r²)
               [exp(-|p|²/U²)-exp(-|p|²/r²)]/|p|².

The removable value at p=0 uses the continuous extension. For 0<mu<=r<=U, radial integration with sphere area 2*pi² gives

    M(r,U) = pi²/r * (U²-r²)/(U²+r²)
    T(mu,U) = integral_mu^U M(r,U) dr
            = pi² log((U²+mu²)/(2 mu U)).

Indeed integral_R4 exp(-a|p|²)/|p|² dp = pi²/a for a>0. The coefficient read from the exact linear-integrand and half-integral normalization in [JWS11GaugeAntighostPairTrace](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/DFYM/JWS11GaugeAntighostPairTrace.lean) is 2*g*f^{abd}/(2*pi)^4 times T. Thus its scalar log divergence is nonzero when g*f^{abd} != 0. This closed form is a hand-derived diagnostic, not a newly kernel-checked equality; the existing Lean lower-bound theorem already suffices.

A subtraction proportional to log(U/mu) has a finite scalar remainder, but that observation is NOT a justified Ward prescription. One may not use arbitrary cutoff-dependent numbers to fit a target, drop the identity row, or declare a finite limit without deriving the appropriate source identity and transport.

## 2. Source fidelity review

Normative source: Jaffe–Witten, [Quantum Yang–Mills Theory, §4, printed p.6](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf#page=6), including footnote 1. It demands a nontrivial all-compact-simple-group QFT on R^4 with axioms at least as strong as the cited Wightman/OS frameworks, actual gauge-invariant curvature-jet operators, correct short-distance perturbative predictions, stress and OPE, and a strictly positive finite physical spectral mass. It does not prescribe a specific microscopic regulator or this gauge-fixed contact construction. Keep the existing convention for actual compact connected Lie groups with simple nonabelian Lie algebra, subject to the existing source interpretation review.

The source of the current auxiliary Ward construction is Fröb–Holland–Hollands, [arXiv:1511.09425v2](https://arxiv.org/pdf/1511.09425), §VI D, printed pp.64–68, equations (330)–(353), and §VI E consistency conditions. The source uses counterterm-corrected single insertions in (335), Taylor extraction in (340)/(346), a same-theory Ward decomposition (333), and a regulated remainder (347)/(348). On printed p.66 it explicitly separates UV boundary data from the proof of the unregularized limit via the remainder. V1 already models a full transported channel and a remainder, so merely relabeling the same channel as renormalized cannot fix the theorem. Audit, rather than presume, the mismatch between the formalization and the source: field/antifield signs, shifted-B and ghost covariance, loop conventions, single-insertion counterterms, normalizations at mu and at nonexceptional momenta, treatment of vacuum/unit rows, full contact decomposition and remainder, distributional diagonal extension, and consistency of the quantum bracket. Determine which condition the paper actually warrants. Do not assert that FHH is contradicted by V1 or that a new arbitrary Ward counterterm is allowed.

Complementary source: Fröb–Holland, [All-order existence of and recursion relations for the OPE in Yang–Mills theory](https://arxiv.org/abs/1603.08012), for independently determined perturbative OPE and quantum BRST/antibracket recursion. These papers concern perturbative renormalization, not the nonperturbative existence/gap theorem.

## 3. Proposed V2 architecture (not yet an admission target)

A. **Physical core.** Retain a single `QuantumTheory`, full Wightman axioms, non-vacuum field excitation, its actual tempered vacuum kernels, group form/color frame, invariant curvature-jet composite map and its identities, derivatives, covariance, Hermiticity, unit and composite-only cyclicity, weak physical OPE and singularity bounds, exact physical vacuum continuation and actual compatible stress tensor. The [additive Lean physical core](../../YangMills/V2Review/PhysicalCore.lean) projects these existing physical obligations without a microscopic construction or auxiliary engine field. Its gap extension uses the same physical Hamiltonian. It is a necessary fragment, NOT a sufficient Yang–Mills definition. V1-to-core projections do not prove that V1 has witnesses.

B. **Fixed physical perturbative reference.** Construct separately, from the actual group Lie bracket, invariant form and classical Yang–Mills action, a mathematically defined renormalized reference for the invariant operators and their derivatives. Give a fixed renormalization convention (or prove equivalence of fixed conventions), operator mixing, actual beta/gamma coefficients, Ward identities including needed contact extensions, and physical stress/trace predictions. Establish reference construction, independence from the submitted candidate, normalization determinacy or explicitly justified scheme conversions, and all-group/color-frame scope. Do not use a candidate-selected arbitrary series, arbitrary correctness predicate, or an axiom asserting existence of a valid reference. The reference's perturbative existence is a separate mathematical theorem, not the nonperturbative conclusion. An FHH-derived corrected flow or a separately constructed MS-bar reference can serve if rigorously linked to the fixed action.

C. **Same-theory identification.** On the physical core, require actual all-arity and all-order weak short-distance matching on the original fields, with independently prescribed reference coefficients, running coupling tending to zero, coherent filtered field transport, and actual OPE coefficients/output through every finite dimension. Specify shape derivative and remainder estimates as appropriate; distinguish separated-point estimates from distributional extension. Keep the stress generated by that same correspondence and matching, with exact trace normalization and physical charges. Keep physical Ward/CS and admissible local contact identities on the same fields. No convergence of the entire infinite formal power series is needed. Avoid independent auxiliary theories with unrelated spectra, arbitrary fields, missing partial-diagonal identities, or fitting a reference from the physical candidate.

D. **Separate existence and gap endpoints.** A future universe-polymorphic all-group target must quantify a *complete* physical core plus fixed same-theory identification; the gap target additionally requires the finite positive physical mass of exactly that theory. No accepted endpoint definitions until B/C have reviewed concrete types, independent source justification and a meaningful nonvacuity/obstruction audit. The core alone must not be accepted by either checker.

OpenAI comparator: [Reference](https://github.com/yang-mills-group/OpenAI-YM-20261104/blob/c1bb5a5566b2bad9d593980d470439f815895317/lean/YangMills/PerturbativeMatching/Reference.lean), [correlations](https://github.com/yang-mills-group/OpenAI-YM-20261104/blob/c1bb5a5566b2bad9d593980d470439f815895317/lean/YangMills/PerturbativeMatching/Correlations.lean) and [OPE](https://github.com/yang-mills-group/OpenAI-YM-20261104/blob/c1bb5a5566b2bad9d593980d470439f815895317/lean/YangMills/PerturbativeMatching/OperatorProducts.lean). Review the fixed graph reference, exterior characterization, same measured frame and all-order remainder bounds; do not copy the Wilson-specific `MatchedRun` as the universal target. Its compact estimates concern separated configurations. Confirm the separate smeared and contact semantics, actual group coverage, reference calibration and physical stress normalization. No claim of formal equivalence or gap proof by OpenAI.

## 4. Clause preservation

| Existing registry ID | V2 disposition |
|---|---|
| group | Keep actual compact simple group, universe-polymorphic quantifier, actual Lie bracket/form/Ad; prove matrix-presentation transport if needed by an optional reference route. |
| spacetime | Keep physical R^4 and full relativistic theory; no imposed regulator geometry. |
| qft-axioms | Keep full Wightman conditions, tempered vacuum kernels, locality/covariance/positivity/spectrum/unique vacuum, or prove OS reconstruction of that same structure. |
| ym-identification | Replace the impossible mandatory auxiliary witness only after B/C are concrete and justified. |
| gauge-observables | Keep actual invariant curvature and covariant derivative algebra, operator relations, descendants, Hermiticity, unit, covariance and cyclicity. |
| renormalized-filtration | Preserve footnote guidance and coherent finite mixing; do not require an unjustified bijection. |
| ultraviolet | Preserve fixed, all-order physical correlation and asymptotic freedom matching, same running coupling and operator transport. |
| stress-tensor | Preserve same physical tensor, conservation/covariance/symmetry, graph-core charge recovery and justified trace normalization. |
| ope | Preserve arbitrary-arity physical weak expansion and singularity bounds, independently prescribed coefficients, continuation, and appropriate distributional/contact matching. |
| nontrivial | Preserve explicit physical excitation, not only a nonzero auxiliary field. |
| physical-gap | Preserve strictly positive finite mass of actual self-adjoint time-translation Hamiltonian, not a finite regulator gap. |
| universal-existence | Preserve unconditional theorem for every actual allowed group, with no extra hypotheses/axioms. |

## 5. Work packages and release gates

- R0 (coordinator): freeze V1, replay the exact no-go against current main; preserve it as negative control. No proof using the inconsistent Ward family is evidence of candidate existence. Keep V1 source fingerprints and recorded conditional proofs.
- R1 (Ward/source review): reconstruct FHH (335)/(346)/(347)/(348) for the explicit gauge–antighost row, with correct source conventions. State a corrected finite contact equation and prove the obstructed row passes it *for source-derived reasons*. Check every admissible row, all-loop identities, extension and consistency; a finite scalar diagnostic alone is not a full reference.
- R2 (reference/normalization): specify independent action-derived reference (FHH and/or independently fixed MS-bar), prove beta/gamma, fixed normalization/conversion, all-order physical UV/OPE, contact and stress links. Retain the original reference evidence until replacement bridge proofs exist.
- R3 (physical matching): implement concrete regulator-independent records and prove same-field identification, stress and RG transport. Audit existing E/F/G/H work for exact reusable statements; no automatic promotion or new admission counts.
- R4 (adversarial audit): reject arbitrary coefficients, self-selected reference, free/generalized-free claims absent genuine YM matching, identity-only composites, spectator-sector gap, separated-only contact bypass, trivial or zero stress, vacuous empty-group quantification, auxiliary Hamiltonian and extra axioms. Derive exact negative controls where possible; report tests that remain open. A positive perturbative reference witness is not a proof of nonperturbative existence.
- R5 (release): source-clause crosswalk, explicit changed-assumption audit, targeted and full clean build, kernel/transitive axiom audit, source/semantic review by experts, and user review before activating any new verifier flag. Never claim Clay certification merely from a local verifier.

DF coordination: keep K01/K06, B04, covariance, reflection positivity, reconstruction, physical excitation and same-Hamiltonian gap work on the native route. Preserve original CR, occupied-node conservation, fractional clock, distinct field provenance and all already verified mathematics. E16 is not a solvable source goal of the unchanged V1; prioritize source review and reusable independent reference results. A V2 migration requires explicit per-obligation bridges and review; do not silently replace the DF pin, change the original scaffold, or mark old obligations closed. The user authorized initiating review, not accepting an unvalidated new target.
