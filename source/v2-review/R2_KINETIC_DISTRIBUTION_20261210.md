# R2 review: leading kinetic-density distribution and local scale dependence

Date: 2026-12-10. Base review `97461664c74be55860f3372ea7349fee7043b8eb`. V1 main `da44eaa385417428ad60583fc41b1d7d5d0f2af1` remains unchanged. This is additive perturbative reference mathematics, not a complete V2 specification or E16 discharge.

## 1. All-direction free coefficient

[FreeCurvatureAllDirections](../../YangMills/V2Review/FreeCurvatureAllDirections.lean) uses the actual mixed derivative tensor of the preceding checkpoint, including all 4^4 ordered index entries. It factors out the common denominator and proves the polynomial identity for the sum of squared curvature numerators by finite expansion, without assuming rotation from a selected axial separation. Writing S(x) = sum_i x_i^2, for every S>0,

    sum_{i,j,k,l} curvatureTensor(x,i,j,k,l)^2 = 24/(pi^4*S^4)
    kineticWick_G(x) = 3 dim(G)/(pi^4*S^4).

The normalization remains (1/4) sum_{i,j,a} F_ij^a F_ij^a with two cross Wick pairings in the canonical free Euclidean convention. The full invariant-label identification, derivative convergence from finite cutoffs and interacting graph assembly remain separate obligations.

## 2. An actual normalized leading distribution

[ContactTaylorRemainder](../../YangMills/V2Review/ContactTaylorRemainder.lean) fixes the degree-four Taylor jet of the actual Schwartz test at coincidence,

    J4 f(x) = sum_{k=0}^4 (1/k!) D^k f(0)[x,...,x].

The ordinary one-dimensional line Taylor theorem, the exact iterated derivative composition rule and the fifth Schwartz seminorm prove

    |f(x)-J4 f(x)| <= p_(0,5)(f) ||x||^5.

The norm in this estimate is the existing product-space norm, not an assumed Euclidean norm; its square is bounded by S(x). The jet is continuous in x, complex-linear in the test, and zero on tests whose topological support avoids coincidence.

[KineticContactExtension](../../YangMills/V2Review/KineticContactExtension.lean) specifies **one radial position-space finite-part convention**, with a positive reference scale mu, B_mu = {x : S(x) <= mu^(-2)}, and w(x)=S(x)^(-4). For every Schwartz test,

    E_mu(f) =
       integral_{B_mu} w(x)[f(x)-J4 f(x)] dx
       + integral_{complement B_mu} w(x) f(x) dx.

The first integrand has an actual majorant p_(0,5)(f) ||x||^(-3), locally integrable in dimension four; the radial ball is compact. The outside kernel is bounded and f is integrable. The two integrands are proved integrable before integration, not assumed finite via totalization. All zero-point conventions are immaterial to the integrable result. The proof constructs a complex-linear functional on the entire Schwartz space and proves its actual agreement with the original separated coefficient, including integrability on separated tests.

[KineticExtensionBounds](../../YangMills/V2Review/KineticExtensionBounds.lean) proves an explicit finite global Schwartz seminorm bound (indices (0,5), (0,0), (volume.integrablePower,0)), constructs a continuous complex-linear map, and identifies the fixed group-weighted distribution `kineticCLM G mu` with the preceding all-direction Wick coefficient on every test avoiding zero. The normalization multiplier is exactly 3 dim(G)/pi^4. No submitted theory enters this definition.

[KineticContactScale](../../YangMills/V2Review/KineticContactScale.lean) proves a local compact-support order-five estimate in the unweighted seminorms p_(0,0) and p_(0,5). For mu <= nu it proves the exact finite scale-change identity

    E_nu(f)-E_mu(f) = integral_{B_mu minus B_nu} w(x) J4 f(x) dx.

Both sides are genuine finite integrals. The difference depends only on the actual degree-four Taylor jet and vanishes for zero jet, hence in particular for separated tests. This proves contact locality of the finite scale conversion; it does not yet compute each angular/radial moment or establish the optimal scaling-degree estimate. The radial subtraction convention is fixed by the scale, not chosen to fit DF.

## 3. Scope and remaining mathematical obligations

This is a constructive nonvacuity result for the first leading physical scalar reference distribution. It is not a proof of interacting Yang-Mills identification, all-order perturbative reference existence, gauge/BRST Ward restoration or the Clay mass gap. It does not settle the original gauge/antighost E16 contradiction. The chosen finite-part convention is a review decision: the radial Taylor subtraction is now a concrete mathematically valid extension of this one leading coefficient, but its normalization conversion to the source FHH prescription or an independently fixed MS-bar convention has not been proved. Do not activate it as a universal admissibility rule without that review. In particular, do not treat its coincidence value or finite parts as established from the original V1 contact system.

Next: transport the continuous distribution into the exact one-relative-coordinate OPE API; compute the local scale-change coefficients (including the logarithmic degree-four row); verify rotation/translation, derivative and action normalization correspondence; derive the actual invariant-label and higher-loop reference with independently fixed beta/gamma, local contact, Ward and CS identities. Keep the negative control for separated-only matching. No V1/DF modifications or admission-count reductions.

## 4. Verification

Runner `colima-ym-runner-2`, private overlay `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`; Lean 4.32.0 aarch64 `8c9756b28d64dab099da31a4c09229a9e6a2ef35`, source-matched V1 and Mathlib caches as in [initial verification](VERIFICATION.md). All five new modules compiled with lean -j1 and warningAsError true. Initial tactic, typeclass and elaboration failures were fixed before publishing. Published blobs fetched back and matched compiled source. [Strict combined audit](../../integrations/v2_review/AuditKineticExtension.lean) exited 0: 100 roots, 48,617 transitive declarations, only propext, Classical.choice, Quot.sound, no sorryAx or DF/native/scaffold imports.

| Module | Git source blob | Compiled object SHA-256 |
|---|---|---|
| FreeCurvatureAllDirections | 58d8d99d5dc8cfa9d6109653f69196e2b3d89109 | 264b95fe4859848ddb9501b4ebf55c3c5448ee8133f09d74da096dc550575e16 |
| ContactTaylorRemainder | 7fc3f4e3a5db0d1d55aaef725321639375661066 | af406c5dd03c39d951dbec6e87a32f11ea1e7de1386682ad802247aadd7eced6 |
| KineticContactExtension | 65395287d63753ab179f20652891985bdd77e163 | b82c184c774ab3890aa2715537f327d79451e16d8587ff19c793c5883075f445 |
| KineticExtensionBounds | cd5b35fe584f554bee6169111f0da0a90553051b | a5d73a605e1cd983f5fadbdeee398aa2c8d3df7b31c97a0e1a6bcd417cf58dfb |
| KineticContactScale | c4ac31a32f767e577ca46d7a16c3dd8aa08456c9 | 475054ad93e96e9b004011e91ad42360091632e140a5d7136949282eafc40e24 |

Audit source blob `25ff70d098df030fc16df7abbf8daa068defa80e`, SHA-256 `6339117b92dc6bc2a9f8b5d2d9897a08bfba671dd521117422c9323ac53197fd`; audit log SHA-256 `814bbaffa5159e619c6ad67874bf3d3eadadfa31036fffc4810ead4755198bcd`. The five targeted builds and audit passed using the verified cache; a cold full-package build and independent semantic review remain outstanding.

