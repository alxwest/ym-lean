# R2 review: fixed leading free reference and contact nonuniqueness

Date: 2026-12-10. Base review commit `02d3cb702e7e8cdaf0b8cc0599ee5d973004fe43`. V1 base remains `da44eaa385417428ad60583fc41b1d7d5d0f2af1`. Additive review mathematics only; no new accepted target, Ward-family construction, or changes to DF.

## 1. Contact-extension negative control

[ContactTestSeparation.lean](../../YangMills/V2Review/ContactTestSeparation.lean), commit `812d86d7839ece2531bef79e763e29fa839b65f5), derives support containment for every iterated position derivative of the actual joint Schwartz tests. Consequently the original first-centered Ward contact map vanishes on every separated insertion test, at arbitrary arity, derivative order and external momentum list. No restriction to a zero-momentum slice is made.

The same module constructs the total relative diagonal delta as an actual linear local distribution, bounded by the zeroth Schwartz seminorm. It has exact scaling degree 4n under the original normalized dilation on n relative four-dimensional coordinates. A smooth compactly supported bump with value one at the origin certifies nonzero. For every n>0, every distribution T, scalar c and separated relative test f, the distributions T+c delta and T give identical values on every nonzero dilation of f; they are distinct if c is nonzero. This is a precise negative control for any proposed V2 matching specification relying only on separated tests. It is not a counterexample to a complete contact-normalized specification, nor a claim that all delta additions respect every Ward identity or power-counting rule. Local extensions and their admissible finite parts require independent normalization.

## 2. Free separated position reference

[FreePositionReference.lean](../../YangMills/V2Review/FreePositionReference.lean), commit `f08c07376f27b20f85729b4d5c2af3b1571bb6e5`, uses the original V1 exponential covariance and Fourier normalization. With S = sum_i x_i^2, r>0, U>=r, it proves the actual four-dimensional Gaussian inverse Fourier integral with phase exp(-i x.p), including the (2*pi)^-4 factor. It then uses the previously verified heat-parameter representation of the original scalar covariance, a genuine integrable product-measure majorant and Fubini, and evaluates the heat integral. For S>0 the exact result is

    C_(r,U)(x) = [exp(-S*r^2/4) - exp(-S*U^2/4)]/(4*pi^2*S).

The proved successive limits are U to infinity at fixed positive r, followed by r to zero from above:

    C(x) = 1/(4*pi^2*S).

The resulting separated free Green function is fixed by the original prescription, not chosen from a physical candidate's correlations. The IR-limit theorem for the totalized scalar expression is formally valid even at S=0, but the covariance formula and UV-limit theorems require S>0. No coincident-point extension follows from totalization. No interacting or all-order reference is claimed.

## 3. Leading curvature-square coefficient

[FreeCurvatureReference.lean](../../YangMills/V2Review/FreeCurvatureReference.lean), commit `2a46eae5e50fc098d97f5c53a47688ee80a8a164`, proves the actual first and mixed second coordinate derivatives of the separated massless Green function using HasDerivAt. Antisymmetric differentiation at the two endpoints of the free gauge covariance gives the prescribed tensor expression with the second-point derivative sign. For x=(s,0,0,0), s!=0, the sum of squared curvature tensor entries over the four ordered spacetime indices is 24/(pi^4*s^8). The two cross Wick pairings of the canonical free kinetic density (1/4) sum_(i,j,a) F_ij^a F_ij^a then give the exact axial coefficient

    kineticWick_G(s,0,0,0) = 3 dim(G)/(pi^4*s^8).

The scalar coefficient uses the orthonormal color covariance (delta_ab), the actual group dimension and a fixed canonical Euclidean kinetic normalization. This is the defined leading Gaussian Wick contraction, not a claim of a full gauge-invariant renormalized operator correspondence or a proof of matching to the original all-loop generated words. The literal invariant-label bridge, all-direction and differentiated cutoff convergence, general Wick/graph assembly, normalization and local distributional extension remain open. The canonical coupling convention here is the free kinetic field normalization, not the separate g-dependent normalization of the physical stress/trace-anomaly label.

## 4. Exact verification

Runner `colima-ym-runner-2`, private overlay `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`; Lean 4.32.0 aarch64 commit `8c9756b28d64dab099da31a4c09229a9e6a2ef35`; existing source-matched current V1 and Mathlib caches per [initial receipt](VERIFICATION.md). All three new Lean modules were built with lean -j1 and exited 0. Intermediate elaboration, analytic rewrite, linter and typeclass problems were corrected before publication. Nineteen named theorem audits list only propext, Classical.choice and Quot.sound. The [strict combined audit](../../integrations/v2_review/AuditFreeReference.lean) passed on 73 declaration roots and 54,798 transitive declarations, no sorryAx and no DF/native-prefix/scaffold imports. All published proof and audit source blobs were fetched back and matched runner hashes.

| Source | Git blob | Compiled object SHA-256 |
|---|---|---|
| ContactTestSeparation | 16c6718cfb9e2aa521ec0c0c2466718d23bcbdae | 7a422593eb968944d4bc6103339348e90e80fbfa8452ed82f0fc69108c474f04 |
| FreePositionReference | 7ac1c3c02fcf47783b052d772f2a1e1df5c2e17c | 8d05adc5b19c3cc58842c2f301f19dae348472b89ec3da01808427a0008c2693 |
| FreeCurvatureReference | 1db4a2205a6e6f00c87fa25f779f2e75440d9b0f | 58842bee9a62a2beeb0bc65970a51072840248f6f01fe0d5799a511e641f0bd4 |

Audit source blob `e670eb431495c05334481054de435ec67152987f`; audit source SHA-256 `a215aca1fa1739fcec5937e531f02deb5597dcf1e00803a710664410989037ea`; audit log SHA-256 `fe47b8003ba3140bcb70c61aaade6ac1872290f280b3b447b1d13bb61b10000a`. Individual logs: contact `ced58b9ef061ebe5bc5beac67ac632eba5d2e01b192d4948c0164e4bbe82cfc2`, position `8e56cc25082f6df0cb309663a36db0f2d6c35037b7e6f4cc01be2292c2b57df4`, curvature `ff0a93b772a074de0a9489092e9b1c295b89f7b9be1a3bdee5f5d6ff9c00b38a`. Builds were targeted, not a cold full-package rebuild.

## 5. Next gates

- Fix the leading invariant-label/kinetic normalization bridge and derive the complete position tensor and its scaling on every separated configuration; prove derivative convergence from the original finite cutoffs, not merely differentiation of the limit.
- Construct a justified, independently normalized distributional extension for the invariant kinetic two-point coefficient (engineering dimension eight), including the required local Taylor jets and scale dependence. The diagonal ambiguity proof must remain a negative control.
- Extend to the actual higher-order graph coefficients, beta/gamma and BRST/CS and OPE consistency before identifying an all-order physical reference. A leading free Gaussian comparison alone cannot identify an interacting Yang–Mills theory.
- Continue the R1 source audit of full nonlocal graded flow/BV Ward identities. The V1 E16 obstruction is unchanged. Do not activate V2 or alter V1, DF's pin, CR or the original admission ledger. R1/R2/R3 remain open; no JW existence or mass-gap proof.

