# V2 initial review verification receipt — 2026-12-10

## Exact versions

- Review base/current V1: `da44eaa385417428ad60583fc41b1d7d5d0f2af1`; locally clean source checkout.
- Earlier verifier pin: `f904e5662b8908f2bbdde659a16ca95c45120a2c`.
- DF evidence: `c96eb3a7e3a2f14b5b709d498769a19360f6ff7f`.
- Lean 4.32.0 aarch64 commit `8c9756b28d64dab099da31a4c09229a9e6a2ef35`, mathlib `81a5d257c8e410db227a6665ed08f64fea08e997` using the existing source-matched runner caches.
- Only four Lean sources differ between the two local verifier source trees, all changes being comments: LatticeGaugeAction, PeriodicLattice4, FilteredGeneratedCandidate, YangMillsSpecification. No changed mathematical definition.

## Current-V1 obstruction regression: PASS

Rebuilt all four changed current V1 modules and ExistenceOnly on a private overlay. Recompiled the exact frozen DF projection `JWS11OriginalVerifierObstruction.lean` against the rebuilt candidate types and the already verified upstream universal-obstruction chain. Ran the [exact optional regression audit](../../integrations/df_v1_obstruction/Audit.lean). Exit 0:

    INTAKE_SCAFFOLD_IMPORTS [JWNativePrefix]
    INTAKE_AUDIT_PASS 1 modules; 4 root declarations; 55687 total dependencies; standard axioms only; no K01/K06/B04

This confirms both original candidate emptiness results on current ym-lean main, using only the standard three axioms. The incidentally imported native prefix contributes no declarations to the proof closure. The proof is a negation of these formal specifications given a supplied actual group, not a contradiction of the Clay conjecture.

| Current source module | Git blob |
|---|---|
| LatticeGaugeAction | a51f8269b8bc848f7d800ef058b877703b980380 |
| PeriodicLattice4 | 850cd842c6a77a365735bcfb4600adb6b6990275 |
| FilteredGeneratedCandidate | 4c3951ede2efbea2ceeb0cca288265cf9be12b1b |
| YangMillsSpecification | 848ba25812de0b31f9018acc986782fca5924aff |
| ExistenceOnly | e9bcb51ee4f55f7dcec97711ad38bf4d172d6766 |
| DF original obstruction projection | d1263d8519aefa5c0c162539b3e0b12e1569d208 |
| Optional audit | 0e70905afa793fe7817eb436eb6bcaeef7e496f6 |

Replayed projection object SHA-256: `72998a2f1788b09faaaaf0fff6e1c92a2815e1be38e97bc15124b3fec3080542`.
Audit log SHA-256: `c94e290f19a7695efdffe4a0ced981ca48ad868b941efc6460a470c540b4040f`.
Optional audit exact source SHA-256: `ace05cbaa78bcc68bc3a35572fc6c27ede7e17ff53a7a7293f45a54a753b661e`.

## New physical-core fragment: PASS

[PhysicalCore.lean](../../YangMills/V2Review/PhysicalCore.lean) was built both before and after rebuilding the current V1 modules. The exact published source blob is `16a2fd825a0ab2abe1084eb5bf08be1612c01c67`. The source SHA-256 is `ebb1aa868d536575454c9981c60a7495a9a99bcb40f7dcfc412be69af1e327c6`. Both builds produced the same olean SHA-256 `6f36d4989062142599b61cd85e5362bf3e352ca01c9bd157db38b13682a5bad4`. All three named projections/identity results print exactly propext, Classical.choice, Quot.sound. No sorryAx. The initial root-directory and namespace import errors and missing explicit namespace open were corrected in the private draft before publication.

The physical fragment is deliberately insufficient as a Yang–Mills target. No corrected Ward reference, actual physical matching, V2 existence theorem or gap theorem is established by it. No V1 source, verifier or admission flags changed.

## Replay instructions / limitations

The optional audit is intentionally outside the default ym-lean libraries and imports a frozen DF proof; do not add DF as a default dependency (DF itself uses ym-lean). Build the frozen DF obstruction's transitive dependency closure using its pinned Lean/mathlib and original verifier, following its [verification receipt](https://github.com/alxwest/df/blob/c96eb3a7e3a2f14b5b709d498769a19360f6ff7f/YM/streams/checkpoints/S00/2026-12-10-goal27-e16-original-verifier-obstruction.md). With an isolated overlay of the source-matched dependencies, rebuild current V1 in dependency order, then rebuild the exact obstruction projection and execute the optional Audit.lean using the same ordered LEAN_PATH. Do not import admitted DF endpoints. The audit checks actual used constants transitively, rejects nonstandard axioms, and excludes native-prefix/scaffold declarations.

Actual runner: colima-ym-runner-2, `~/df-work/build-cache/streams/S00/ymlean-v2-review.zCFbNu`. Reused read-only source-matched dependencies from S00's original obstruction intake; new objects only in the private review overlay. The clean full-package rebuild remains outstanding; this is targeted exact-source replay, not a new complete dependency rebuild or semantic validation. The runner's private logs include `current-obstruction-audit.log`, `core-current.log` (SHA-256 `b8d8c3f63f342047f4dd4f5ca23d75ec7a5cc754f0d463c9374e7a14a8a8006b`) and the five per-module logs.

Next: resolve R1/R2 in the [review plan](README.md); only then define a concrete complete candidate. Keep the review branch in draft status.
