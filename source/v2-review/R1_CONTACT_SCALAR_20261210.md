# R1 review: exact V1 contact scalar and source-prescription audit

Date: 2026-12-10. Base review commit `b301e7ba4de5b2922121b8b8876e0eba3eb8dbdf`. Current V1 base remains `da44eaa385417428ad60583fc41b1d7d5d0f2af1`. This is an additive mathematical result and a review checkpoint, not activation of a V2 target.

## Source distinction

Consulted the original [Fröb–Holland–Hollands paper, arXiv:1511.09425v2](https://arxiv.org/pdf/1511.09425v2), printed pp. 10, 13, 16–17, 21, 54–56 and 64–68. In particular, eq. (335) uses the regulated antibracket of the counterterm-corrected insertions and subtracts the classical bracket and its corresponding counterterm. Equations (340) and (346) determine local UV boundary channels through Taylor expansion. Equation (333) relates the transported anomaly to the same complete Ward decomposition, including the remainder (347)/(348). The passage following (346) explicitly warns that the UV boundary alone does not establish regulator removal. The paper claims finiteness through the full decomposition and the estimates. Its all-arity distributional Ward identities and consistency conditions are not just separated-point tests.

V1 already distinguishes the full UV flow from the local representative at the normalization scale. The demonstrated failure is a concrete incompatibility of the entire **V1** prescription, not merely a missing distinction between bare and renormalized variables. A scalar subtraction alone cannot establish the source prescription. The source uses a graded covariance, ghost and antifield conventions, allowed relevant/marginal single-insertion data, and a full regulated Ward identity; those conventions and the diagonal extension must be checked together. No assertion is made that the original FHH theorem is false or that the unique repair is a new independent counterterm. The empty external-momentum convention also cannot simply be removed: source p.10 distinguishes the insertion exceptionality convention from the background convention.

## Exact new Lean mathematics

[ContactScalar.lean](../../YangMills/V2Review/ContactScalar.lean), commit `573a57d63f427660ce4ec32c2bad27a70aebb34d`, has no DF imports. The scalar covariance is definitionally the V1 flowCovariance for every positive ordered cutoff record. The proof uses the four-dimensional product Gaussian integral, represents the covariance by a heat parameter integral including its zero-momentum extension, proves the requisite product-measure integrability, applies Fubini, and evaluates both integrations by the fundamental theorem of calculus. The exact results for 0 < mu <= r <= U are

    mass(r,U) = pi^2/r * (U^2-r^2)/(U^2+r^2)
    T(mu,U) = pi^2 log((U^2+mu^2)/(2 mu U))
    T(mu,U) - pi^2 log(U/mu) = pi^2 log((1+(mu/U)^2)/2)
    lim_{U -> infinity} [T(mu,U) - pi^2 log(U/mu)] = -pi^2 log 2.

This turns the previously hand-derived scalar diagnostic into a kernel-checked theorem. The proof does not totalize a divergent finite-cutoff integral to zero.

The optional [ContactScalarBridge.lean](../../integrations/df_v1_obstruction/ContactScalarBridge.lean) imports the frozen DF obstruction chain, not a DF endpoint. It identifies the exact new scalar with the old trace by definitional equality and uses the original normalized pair trace and universal transport comparison to derive, for EVERY original allowed fixed system and pair transport witness, at sufficiently large U,

    c(1,U,A_i^a,A_i^b antighost^d,0,unit)
        = [2 f^{abd} g/(2 pi)^4] T(mu,U).

With W = [2 f^{abd} g/(2 pi)^4] pi^2, the exact logarithmic subtraction of this original coefficient tends to W log(1/2). All data and cutoff normalization are retained. The scale nu of the auxiliary pair transport does not introduce a free subtraction. The bridge is outside the default ym-lean import graph: no circular DF package dependency.

This proves precisely the needed scalar divergence coefficient and the finite remainder of this candidate subtraction. It does not derive a Ward-consistent choice of local finite part, justify changing the original transport equation, establish any other row or all-loop Ward restoration, or construct an independent physical perturbative reference. A finite coefficient in isolation cannot replace the contact/ghost/parity/graph-grading/BRST consistency and all-arity same-theory equations.

## Verification

Exact runner: colima-ym-runner-2, `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`. Lean 4.32.0 aarch64 `8c9756b28d64dab099da31a4c09229a9e6a2ef35`, existing source-matched current V1 overlay and Mathlib pin as in [the initial verification receipt](VERIFICATION.md). Rebuilt each new module with lean -j1. Both exit 0. All eleven printed theorem axioms are exactly propext, Classical.choice, Quot.sound; no sorryAx. The optional bridge reuses the previously verified universal obstruction chain. Intermediate elaboration and linter issues in the scalar calculation were fixed before publication. The only non-default linter setting suppresses unnecessary sequencing-focus warnings, not proof or axiom checks. Exact published Git blob hashes match the compiled sources.

| Item | Git blob | SHA-256 |
|---|---|---|
| ContactScalar.lean | cf5c2b8f97a9f74ee1db19829d219c96c9a8f9ad | 4d5685e663203edb97a5579b820cc21b16a04e3c606c6cf53f7b23883296280a |
| ContactScalar.olean | — | c51b2ab15a4c8a262bea623ee114ff8e4b38678a32fbb1d3181d4f7442ef6f91 |
| ContactScalarBridge.lean | b0fc377829816cc163b9378a97455d9787ece65d | 9f9df930f49313878f4c54ac7ac0f62b5a495e5501e57496e04b69af02a278d5 |
| ContactScalarBridge.olean | — | e2ee02ea91a1c5bfad6b7b70a884c7daa6769a0544b791633ca346a42e932aec |
| Scalar audit log | — | 580a1302443a394f582a60a035e0c26cc85b3eea531e46d5d80c617d5452b2fe |
| Bridge audit log | — | 66102450369ce810dbab7a65d10e40c162f8a267aa60b4b94a5c98f732c387bb |

Targeted exact-source builds only; no new cold full-package build. Main, V1, DF pins, CR and verifier admission settings remain unchanged.

## Next gate

Use the exact row as a regression target for an independently derived, fully graded finite-cutoff Ward identity with the source's normalization and full distributional remainder. Check the source Gaussian/BRST and insertion-contraction dictionary at the explicit gauge–antighost pair, including external-leg ordering, ghost orientations, loop grading and ordinary versus Ward diagonal extensions. Require a reason from the actual renormalized source construction for any proposed local subtraction; prove the corrected full Ward decomposition and independently determined physical reference rather than selecting coefficients to make one divergence disappear. R1 and R2 remain open. No E16 discharge, complete V2 candidate or claim of JW equivalence.
