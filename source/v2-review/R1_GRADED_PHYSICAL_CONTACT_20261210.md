# R1/R2 review: graded Gaussian source audit and physical contact sector

Date: 2026-12-10. Base review `4e94d51fc7a5e22f41d4d27c5fbc644740304159`. V1 remains `da44eaa385417428ad60583fc41b1d7d5d0f2af1`. Additive review proofs only; no new verifier target, engine modification, source discharge or independent reference existence theorem.

## Source decision

Rechecked the [FHH paper, arXiv:1511.09425](https://arxiv.org/pdf/1511.09425), revised October 2016: printed p.13 (46)-(49), pp.16-17 (67),(75), pp.19-21 (85),(86),(91),(93), Table II, and pp.65-67 (335),(338),(346)-(348). The source uses a graded Gaussian covariance and a fixed pairing of the two derivatives. It treats vacuum insertion expectations explicitly in (85), so an indiscriminate omission of empty external words is not source justified. Most importantly, the A2 consistency discussion on printed p.70 explains that A2 cannot be removed by further changing the boundary conditions; its consistency determines the quantum bracket's properties. Consequently, the exact scalar subtraction calculated in the previous checkpoint must NOT be installed as an independent freely chosen Ward counterterm. The source-preserving repair requires the complete renormalized transport and Ward decomposition, including the necessary finite local conventions. This remains an open problem of the V1 formalization, not a refutation of FHH's stated theorem.

## New verified mathematics

1. [GradedGaussian](../../YangMills/V2Review/GradedGaussian.lean): derive the two crossed terms of the actual chronological left partials on the existing tensor-product polynomial/exterior algebra. For an even polynomial P and any Q, with two contracted jets of matching parity epsilon,

       D_k D_j(P Q) - D_k D_j(P) Q - P D_k D_j(Q)
         = (-1)^epsilon (D_j P)(D_k Q) + (D_k P)(D_j Q).

   The sign follows from the proved parity reversal of the canonical partial and the graded product rule. The two covariance orientations combine exactly, with opposite coefficients for odd slots. No adjustable ghost sign.

2. [GaussianCovarianceCross](../../YangMills/V2Review/GaussianCovarianceCross.lean): the original derivative covariance is zero between unmatched parity species and transposes with the required graded sign. Summing the crossed product over every actual gauge, ghost, antighost, auxiliary and color index yields exactly twice the original ordered bilinear, for any even P and arbitrary Q.

3. [GaussianSourceProduct](../../YangMills/V2Review/GaussianSourceProduct.lean): use the existing source covariance transpose conversion to identify that sum with the FHH printed bilinear in (75). The exact source matrix orientation and chronological left partials are converted together. The full local Gaussian trace product identity is proved. This rules out changing the local relative ghost sign in the even-background quadratic contraction just to cancel the E16 logarithm while retaining the same Gaussian operator. It does NOT yet verify the full nonlocal momentum-routing, arbitrary external-leg unshuffle, all-loop coefficient extraction, right-derivative BV bracket or odd-first-insertion product dictionary. Those are separate R1 source-comparison tasks.

4. [PhysicalContactSector](../../YangMills/V2Review/PhysicalContactSector.lean): isolate the ghost-number support condition, without assuming the inconsistent full transport/convergence bundle. If both inputs have ghost number zero, every nonzero binary quantum contact coefficient has output ghost number one. In particular an identity or any other ghost-neutral output coefficient is exactly zero at every loop, positive UV cutoff and contact derivative index. Extend the zero by the original finite support of arbitrary two physical lifts, including a theorem using precisely V1's `QuantumObservableLift.Compatible.physical_support`. This proves the problematic identity-output row is not a *direct* contact of two physical ghost-neutral observables. It neither proves all physical contact terms vanish nor excludes indirect effects through auxiliary renormalization, single Ward variations, cohomology, operator mixing or intermediate coefficients. No restriction of the accepted V1 target or arbitrary removal of a Ward identity is implemented.

These results make the regulator-independent physical-reference route more concrete: the invariant-sector reference must still derive and control its needed renormalized distributional/BRST identities. It need not impose an unrelated bare identity-output coefficient for a gauge/antighost pair as a universal physical endpoint. The preceding sentence is a proposed interpretation for review, not a proved sufficiency theorem.

## Exact verification

Runner `colima-ym-runner-2`, private overlay `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`. Lean 4.32.0 aarch64 `8c9756b28d64dab099da31a4c09229a9e6a2ef35`, existing pinned Mathlib/current V1 caches per [verification receipt](VERIFICATION.md). Rebuilt original unchanged SourceCovarianceOrder and all four added modules with lean -j1. Fixed initial namespace, typeclass/elaboration, beta-reduction and algebraic rewriting errors before publishing. Targeted builds exit 0. Fifteen printed theorem axioms contain only propext, Classical.choice, Quot.sound. [Combined strict audit](../../integrations/v2_review/AuditGradedReview.lean) exit 0: 51 defining roots across the four modules; 43,785 transitive declarations; standard axioms only, no sorryAx, no DF/native-prefix/scaffold imports. The proof parameters are actual local algebra or support data; no admitted E16, K01, K06 or B04 is invoked.

| Source | Git blob | Compiled object SHA-256 |
|---|---|---|
| GradedGaussian | 372ff51fb8058e1e230fde5d3fe532684c7576d2 | 4230fc70715e8b5da6399b2c38a960be250a97113a136855e947d5556d5b1d65 |
| GaussianCovarianceCross | d8580d4b189f3605a2d23f467a04f3b0c1db118d | 402d0b834644c1ff98d8291aafe3b436374bba5d9288f31ab0bf40903421ee52 |
| GaussianSourceProduct | abde097accd7f272f05424a0f06d8201f3a7dfae | 89223f71754d4d036c1d75325d6d7a9b5e44a834041eb2e4509b981658008a16 |
| PhysicalContactSector | ad71281357661342453cbd24b4a0834a26c0f683 | 25a45e31f04ba953fbb421b212c8d0639ef08234b8f09996f78afd98b43af651 |
| unchanged SourceCovarianceOrder replay | 0f46444ca28044d7664a0972aa4fd5d75379bda5 | a794da7f1afd514e320802b3788bd69cc7d07560425aa4a78c7e98c4830e4db3 |

Combined audit source Git blob `4458a34b01fef2244392ec8e2c10ebfb8a833b16`; log SHA-256 `e568473ee48fee378dddfb9c63c4d02211cd06840cbcbbfc9712e82951b9db07`. All new proof and audit blobs were fetched back from GitHub and match runner source hashes. Only private review output objects were written. The full clean package build and independent semantic review remain outstanding.

## Next exact work

- Source fidelity: derive the all-arity product/external unshuffle and momentum routing from the actual graded coefficient algebra; cover odd-first insertions and BV right/left derivative conversion. Preserve the original E16 exact coefficient regression.
- Independent physical reference: construct fixed action-derived invariant-sector coefficient data and its local extensions, with a concrete scheme/normalization and explicit same-theory Ward and CS identities. Audit ghost-neutral output constraints and cohomology without assuming full V1 Ward existence. Compare OpenAI November's independently prescribed MS-bar reference only through a proved conversion; do not require its Wilson regulator or choose reference data to fit DF.
- Do not activate V2, change V1, change the DF pin, or treat the proved support separation as closing E16.

