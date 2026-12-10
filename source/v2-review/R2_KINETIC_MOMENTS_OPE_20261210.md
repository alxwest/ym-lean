# R2 review: exact radial contact moments and binary OPE reference

Date: 2026-12-10. Base review `4d31a4d498881b8e989007cd55245bd6714e8af9`; V1 base `da44eaa385417428ad60583fc41b1d7d5d0f2af1`. Additive review proofs only. No change to the accepted verifier, no E16 discharge and no DF migration.

## Exact radial moments

[KineticRadialMoments](../../YangMills/V2Review/KineticRadialMoments.lean), commit `60c3ce27a3f8781f67fd7af25a6c9b8cdcdc76a7), distinguishes the actual Euclidean radial length rho=sqrt(sum_i x_i^2) from the ambient Pi sup norm. The canonical volume-preserving EuclideanSpace/Pi equivalence and four-dimensional unit-ball volume pi^2/2 yield the exact radial integration formula in the original coordinate Lebesgue measure, with sphere factor 2*pi^2. In the annulus a<rho<=b for 0<a<=b, the three moments of the original w=rho^(-8) are

    M0 = pi^2/2 * (a^(-4)-b^(-4))
    M2 = pi^2 * (a^(-2)-b^(-2))
    M4 = 2*pi^2*log(b/a).

Each formula follows from exact polar integration and the one-dimensional antiderivative, not sampling or a candidate fit. Endpoint conventions are preserved.

[KineticJetScaleMoments](../../YangMills/V2Review/KineticJetScaleMoments.lean), commit `3641f1a6dcc6be3598eadfc06ed5282c26807baf), proves the symmetric annulus cancels the odd first and third homogeneous Taylor-jet terms for every actual Schwartz test, by measure-preserving negation and multilinearity of the true derivatives. Every homogeneous term is integrable on an annulus bounded away from zero. It evaluates the constant jet for every test and splits the entire scale change into degrees 0,2,4. For tests with J4 f(x)=c0+c2*rho^2+c4*rho^4, it evaluates the exact full change with a=1/nu and b=1/mu. In scale notation for mu<=nu this is

    E_nu(f)-E_mu(f) = (pi^2/2)*(nu^4-mu^4)*c0
                       + pi^2*(nu^2-mu^2)*c2
                       + 2*pi^2*log(nu/mu)*c4.

The actual theorem states the equivalent inverse-radius formula. For the group-weighted kinetic distribution multiply by 3 dim(G)/pi^4. The general degree-two and degree-four angular tensor contractions are not yet evaluated; this is a radial-jet theorem plus general odd and zeroth-order results, not a full arbitrary-jet Laplacian-squared formula.

## Exact original binary OPE test interface

[KineticOPEBridge](../../YangMills/V2Review/KineticOPEBridge.lean), commit `6e2615ebeef07695a3f7815ead746c3dc206a5fc`, transports the continuous kinetic reference through the canonical linear isometry between spacetime and the original one-relative-coordinate OPE test space. It proves support transport and derivative seminorm control, the original `OPE.IsLocalMultiDistribution` condition, exact agreement with the all-direction Wick coefficient on every original `OPE.MultiOffDiagonal` test, and exact normalized-dilation degree eight on those tests:

    reference G mu (OPE.dilateRelative s f) = s^(-8) * reference G mu f   (s>0).

This uses the original Haar scaling factor in dimension four. No supplied physical fields, candidate-defined coefficient, or extra spacetime assumption is used. It constructs one leading scalar coefficient in the original type, not a complete OPE coefficient family or proof of interacting Yang–Mills identification. The full-diagonal scaling law, angular tensor coefficients, invariant-label/action normalization bridge, higher-order reference graphs, FHH/MS-bar conversion, and renormalized Ward/CS identities remain open. The radial Taylor prescription is the previously chosen review convention, not a claimed match to the original source.

## Verification

Runner colima-ym-runner-2, private overlay `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`. Lean 4.32.0 aarch64 commit `8c9756b28d64dab099da31a4c09229a9e6a2ef35`; source-matched V1 and Mathlib caches as in [initial receipt](VERIFICATION.md). All three new Lean modules compiled with lean -j1, warningAsError true. Initial elaboration/tactic/linter failures were corrected before publication. All 15 printed theorem audits use only propext, Classical.choice, Quot.sound. [Strict combined audit](../../integrations/v2_review/AuditKineticMoments.lean) exit 0: 80 declaration roots, 53,528 transitive declarations, standard axioms only, no sorryAx, no DF/native-prefix/scaffold imports. All proof and audit blobs fetched back from GitHub match runner source hashes.

| Module | Git blob | Compiled object SHA-256 |
|---|---|---|
| KineticRadialMoments | b0eb195ef02bfc7cf0e113a5a3ed59e63c7b1288 | 0db2e33097419c0b4b0793ee928cff8a6684ecaf34c7fac1df11e195460e6675 |
| KineticJetScaleMoments | 94db73d0f1b553716bfb82981c5739492b5aae33 | 0a8fcc47d38dc86df83d6b553a9c05e49e22b407991e3b8815731eeb8064b9f6 |
| KineticOPEBridge | c15344dd3998aabf58daa8492fffc112f931068a | 7c899267c8c7f4e8bee52813576aadac4e1d088667e4cdd039c29630d12d69b9 |

Audit blob `a57d8f54f0fcbaef181a9bba43be2ffa8d37325f`, source SHA-256 `4b312d6ff77712e687bc1bcc315c18d6674b561ec5103635f23a401720e7feb9`, log SHA-256 `cbf7d046f342633b0f499b67380931a786801ae4de34dae5cd8c71e5af80455a`. Individual logs: radial `9e64571599fc1e6097150eee6956665f26bf3a7628ab263e0e51326cd69abdba`, jet `29a6a6da421b9f07c22ca6cd6bcaed08032676d44549960f8a143923a1803d3e`, OPE `6244a04093af21e9c7c2ba726baf437b597c26b2eea511d62f4ee4ea41fe3254`. Targeted cached builds only; full cold rebuild and independent semantic review outstanding.

Next mathematical gate: derive isotropic second and fourth angular moments on the actual Euclidean annulus, combine them with the verified radial moments into the complete local scale-change formula for arbitrary jets, then prove the invariant-label normalization and extend the fixed reference beyond the leading Gaussian coefficient. E16 remains obstructed in unchanged V1. No new accepted V2 specification, no change to main or DF's verifier pin.
