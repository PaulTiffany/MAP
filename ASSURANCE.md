# Independent assurance of MAP

## Consolidated checkpoint

The mathematical source is frozen at **e74be5c913da64ea75e93e4f33e4b52edc855683**. This report and its manifest accompany the same mathematical source. Earlier checkpoints remain identifiable in the historical record below.

The 22 versioned Lean audit files contain 188 `#print axioms` entries. The ten Recovery targets appear in both `Audit.lean` and `RecoveryAudit.lean`. The [consolidated manifest](lean/AssuranceTargets.txt) lists the **178 distinct theorem targets**. This run checked all 178 in one export, including the 104 previously independently checked targets and the 74 outstanding targets. Independent coverage is the manifest and its exported dependency closure. Native fresh replay covers the integrated `MAP` environment.

### Build and trust boundary

- Lean **4.31.0** at `68218e876d2a38b1985b8590fff244a83c321783`. Mathlib at `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`. All dependency revisions come from the [Lake manifest](lean/lake-manifest.json), Git blob `47477e96f081b239615a3a30b3480e366bf3dbea`.
- The native Windows compiler rebuilt the project modules using clean pinned dependency checkouts and compatible cached dependencies. The integrated build exited 0. The consolidated ordinary axiom audit exited 0 and printed an axiom result for every manifest name, including 36 with no axiom dependencies. Native `leanchecker --fresh MAP` exited 0.
- The exporter ran with `--export-unsafe` so the scan could detect unsafe dependencies instead of relying on the exporter's default filter. The selected targets were all theorem records with bodies. Every exported constant reference resolved inside the stream. The closure had no unsafe or non-safe declarations and no `sorryAx` or unexpected axiom. Its only axioms were `propext`, `Classical.choice`, and `Quot.sound`. The ordinary per-target axiom lists stayed within the same allowlist.
- The independent checkers consumed identical portable NDJSON in WSL. Nanoda enforced the allowlist with hard failure on any other axiom. Lean4lean remains outside this run because the available builds target different Lean versions.

### Exporter control and independent checks

Native lean4export at `8554815c2dc6b7abe99ec1f08849c9759ba77947` emitted format **3.1.0**. The native control `ForcingKernel.Sieve.ext` exited 0 with empty stderr and reproduced the established SHA-256. Both verified comparators accepted its source-authored challenge and rejected its altered challenge with exit 1 and a type mismatch. Nanoda accepted the control with zero typechecker errors. A preliminary ordinary audit against an older artifact directory encountered missing declarations before verification. The audit below used the fresh build.

| Instrument | Pinned revision | Consolidated result |
|---|---|---|
| con-ron | `365241b8ac6ad82d676d0ea84ae0ed1f6ae216d6` | 18,004 declarations accepted in verified mode. All 178 targets matched. Altered type rejected with exit 1. |
| con-leche | `f619b39396be03e2a51ee96aa9ff20f9df6f3b78` | 18,004 declarations accepted in verified mode. All 178 targets matched. Altered type rejected with exit 1. |
| nanoda | `7aa17cf6d5aca6a298db935f5a317076db2d1e25` | 19,319 declarations checked, exit 0. Zero typechecker errors. Its axiom pretty-printer reported one diagnostic. |

The matching challenge copied each selected theorem's name, universe parameters, and elaborated type into a placeholder axiom. The solution retained the original theorem and body. Both comparators justified exactly the manifest names. The altered challenge replaced the type of `MAP.ReciprocalExample.completedReceipt` with that of `MAP.ReciprocalExample.reciprocalMAP`. Both comparators rejected this changed type. The matching stream was generated from the frozen elaborated proof stream. The source-authored control exercises comparison against an independently prepared statement.

### Run record

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Manifest, LF | 6,287 | `b6778e422745a9884e944283bf0c2923f5166663be14c9b352a9d382fec89cbd` |
| Control | 104,105 | `f4cb3fc9ca546d27ab53c58b754ae0dea7e79a79bc8dd0c65e0995e7037b0b0a` |
| Proof | 86,773,366 | `a0aab087ec9b119cf147352f4dab89782433eebce49228307f52c3065d673ef2` |
| Matching challenge | 86,771,276 | `655f18897a65d56b65298f9b0933aca0946f9a9ebfca5e0281d4093f2e6c9f3f` |
| Altered challenge | 86,771,275 | `f211496157ccf233d50df6bc485829a8c5867c90ccc43b539e26d6aed1b0f978` |

The control has 2,000 lines. The consolidated proof has 1,622,301 lines, including 12,449 theorems, 4,925 definitions, 16 opaque declarations, 607 inductive groups, 4 quotient records, 3 axioms. The independent checker counts use their own declaration accounting. The proof and two consolidated challenges together used 248.3 MiB on disk.

The 45-module build and its initial audit took approximately 1168 s. The native control took 9.85 s, 1,456.5 MiB peak working set. The ordinary audit took 36.96 s, 3,137.7 MiB peak working set. Fresh replay took 2548.37 s, 6,217.4 MiB peak working set. Export took 48.74 s, 4,844.6 MiB peak working set. The final control, ordinary audit, native replay and export had empty stderr. The build reported `This simp argument is unused:`. WSL had 9,945 MiB of RAM and 4,096 MiB of swap. The Windows volume had about 50 GiB available at the start. The checker measurements are from GNU time.

| Checker invocation | Exit | Elapsed (m:ss) | Peak resident KiB |
|---|---:|---:|---:|
| con-ron-proof | 0 | 0:03.49 | 149,100 |
| con-ron-compare | 0 | 0:06.20 | 160,088 |
| con-ron-altered | 1 | 0:04.87 | 161,900 |
| con-leche-proof | 0 | 0:03.04 | 198,824 |
| con-leche-compare | 0 | 0:07.63 | 234,756 |
| con-leche-altered | 1 | 0:06.69 | 240,876 |
| nanoda-proof | 0 | 0:04.73 | 100,484 |

### Reproduction and scope

1. Use the pinned dependency revisions and build the project with Lean 4.31.0. Run `leanchecker --fresh MAP` and check an audit file containing `import MAP` followed by one `#print axioms` per manifest line.
2. Put the pinned export library and project and dependency artifacts on the native Lean search path. Reproduce the control with `lean --run Main.lean ForcingKernel.Site -- ForcingKernel.Sieve.ext`. Export with `lean --run Main.lean MAP --export-unsafe --` followed by `MAP.ReciprocalExample.reciprocalMAP` and the rest of the manifest in file order. Capture raw stdout and separate stderr. Check coverage, declarations, constant references, and the axiom and safety fields, including the nested inductive records.
3. Run con-ron and con-leche with `--verified --jobs=2 -- proof.ndjson` and with `--verified --jobs=2 --compare -- challenge.ndjson proof.ndjson`. Reconcile the justified names against the manifest. Run the altered control separately. Run nanoda with two threads, a 256 MiB thread stack setting, natural-number and string extensions, and the strict three-axiom allowlist.
4. Publish the manifest, checkpoint, and report. Bulk streams and diagnostic logs remain local.

This establishes independent kernel acceptance and elaborated statement fidelity for the selected mathematics. The [correspondence review](FORMAL.md) records transport premises and limitations. The [research overview](RESEARCH.md) distinguishes checked results from proposed interpretations and empirical questions. Sustained reciprocal constitutive development, spectral and energetic correspondence, and the bridge from dyadic MAP to evolutionary stability remain research obligations.

---

## Historical record

The entries below describe the scope at the time of each sprint. The consolidated checkpoint above supersedes their coverage boundaries.

### Independent assurance of the first MAP core

The mathematical checkpoint is **e0af07005280238bc66dc563fd7bd3251ad04bf5**. The target manifest is the 80 distinct names in [lean/Audit.lean](lean/Audit.lean) at that checkpoint. Assurance covers those declarations and their exported transitive dependencies. The pre-Recovery checkpoint is d2ff2a4.

## Export diagnosis

The earlier WSL invocations pointed at Windows build artifacts and returned exit 1 with zero bytes of NDJSON. Their tool sessions emitted no diagnostic text and did not retain a separate stderr file or the inner process status. These failures occurred before an independent kernel received an export. The available evidence does not isolate an artifact header error, resource limit, or other internal cause for those particular invocations.

The existing Linux-native control, ForcingKernel.Sieve.ext, exported successfully on Lean 4.31.0 with empty stderr. Its 2,000 lines matched the previously recorded SHA-256 f4cb3fc9ca546d27ab53c58b754ae0dea7e79a79bc8dd0c65e0995e7037b0b0a. Verified con-ron and con-leche each accepted the proof and its matching source-authored challenge. Both rejected the deliberately altered challenge with exit 1 and a different-type diagnostic. Nanoda accepted the control with the strict allowlist. The Linux environment reported 9.7 GiB RAM, 8.9 GiB available at inspection, and 4 GiB swap. The Windows volume had 48 GiB available.

The economical fix was to build only the pinned exporter library natively for Windows and run its Main.lean with Lean 4.31.0 against the existing Windows artifacts. The Windows control reproduced the same hash. The full selection exported in about 77 seconds with exit 0 and empty stderr. Its NDJSON is portable and the WSL checkers consumed it directly. The native Windows replay of MAP via leanchecker --fresh MAP returned exit 0 with no output. Replay and export are separate results.

## Toolchain and coverage

| Instrument | Revision or runtime | Result |
|---|---|---|
| Lean and native leanchecker | 4.31.0, 68218e876d2a38b1985b8590fff244a83c321783 | Integrated build at the checkpoint, native fresh replay exit 0, ordinary axiom audit of 80 targets |
| lean4export | 8554815c2dc6b7abe99ec1f08849c9759ba77947, export format 3.1.0 | All 80 targets present as theorem entries in the proof export |
| con-ron | 365241b8ac6ad82d676d0ea84ae0ed1f6ae216d6 | Verified proof acceptance, 17,089 declarations, exit 0. Statement comparison justified the exact 80 target names. Altered type rejected, exit 1. |
| con-leche | f619b39396be03e2a51ee96aa9ff20f9df6f3b78 | Verified proof acceptance, 17,089 declarations, exit 0. Statement comparison justified the exact 80 target names. Altered type rejected, exit 1. |
| nanoda | 7aa17cf6d5aca6a298db935f5a317076db2d1e25 | 18,323 declarations, no typechecker errors, exit 0 under a strict axiom allowlist. Its axiom pretty-printer emitted a diagnostic. |
| lean4lean | Installed replay builds for Lean 4.34.1 and 4.36.0 | Outside this 4.31.0 replay because the available builds require version-compatible artifacts. |

Checker counts reflect their respective declaration accounting. The proof export contains 1,498,570 NDJSON lines, including 11,853 theorem entries and expression and name tables. Independent checker peak resident memory for successful proof and comparison runs ranged from 92,736 to 243,392 KiB. Each successful check took under eight seconds. The exporter and checker artifacts belong to the verification environment.

## Axioms and statement fidelity

The ordinary audit and proof-export inspection found only propext, Classical.choice, and Quot.sound. Nanoda used exactly that allowlist with hard failure on any other axiom. Con-ron and con-leche checked the proof export in verified mode. Both also compared a separate challenge stream against that proof stream. For each manifest name the challenge retains the exact exported name, universe parameters and elaborated type, and replaces the theorem entry with a placeholder axiom. The proof stream retains the theorem body. The comparison matched all 80 names. Both comparators rejected the full challenge after the type of MAP.ReciprocalExample.completedReceipt was replaced with the type of MAP.ReciprocalExample.reciprocalMAP.

The full challenge is derived from the frozen elaborated environment. This tests statement identity through the export and independent comparison paths. Faithfulness to Principia remains the separate mathematical correspondence review in [FORMAL.md](FORMAL.md).

| Stream | SHA-256 |
|---|---|
| Proof | ae45635719ed3bc91e7cb4b4ed2923af342dcf99d51035445eff0b3dc72eb093 |
| Matching challenge | 074f7e316915cbc7a489ccb6fddaec12bfcd9b528e970843a1689822233ba696 |
| Altered challenge | 59932acc64c0e20dd0d045ac257776bf99c4114db616f091a73109c4bc5b88a3 |

## Reproduction outline

Use the checkpoint's Lean 4.31.0 artifacts and pinned Mathlib dependencies. Rebuild the pinned Export library on the same platform as the module artifacts. Add its library directory and the checkpoint's artifact directories to LEAN_PATH. Run lean --run Main.lean MAP -- followed by the ordered names from Audit.lean. Capture stdout as raw bytes and stderr separately. Verify the proof hash and the exact target and axiom sets. To form the challenge, resolve exported name indices and replace only the manifest theorem records with axiom records containing the existing name, levelParams and type fields and isUnsafe set to false. Run the altered-type control separately.

Run each of con-ron and con-leche with --verified --jobs=2 -- proof.ndjson, then with --verified --jobs=2 --compare -- challenge.ndjson proof.ndjson. Check the individual justified names and the exit status. For nanoda, use two threads, natural-number and string extensions, a strict allowlist of the three axioms, and a 256 MiB per-thread stack setting. Run leanchecker --fresh MAP and lean Audit.lean under the pinned toolchain. Release records include the report and registry; generated proof streams and diagnostic logs remain local.

## Increment for consequential development and retention

The additional selection comprises all seven theorems in [DevelopmentAudit.lean](lean/DevelopmentAudit.lean) followed by all seven in [RetentionAudit.lean](lean/RetentionAudit.lean). The source Git blobs are b141395ca46e3d09a293e8d4b06ab5656154d3f1 for Development and b976c6f99c317dc52eb870da213ced1845531449 for Retention. These are independent checks of the 14 named theorems and their dependency closures. The first 80 retain their original checkpoint and report.

Lean 4.31.0 compiled the integrated entry point. The ordinary audit reported no axioms for interruptionLoss, declineRetains and controlledRevision. The aggregate proof export contained only propext, Classical.choice and Quot.sound. The pinned native exporter reproduced the fixture hash above. The proof stream used 35,511,391 bytes.

Both con-ron and con-leche accepted 8,184 declarations in verified mode and justified the exact 14 target types in the challenge. Each rejected the altered type of pointwiseExitInsufficient (replaced by the type of declineRetains) with exit 1 and a type-mismatch diagnostic. Nanoda accepted 8,910 declarations under the strict three-axiom allowlist, with zero typechecker errors and one axiom pretty-printer diagnostic. The distinct counts follow each kernel's accounting.

| Stream | SHA-256 |
|---|---|
| Proof | 7aaa896f95ac591105f7fdcf6a63b5202e849110cadb9404f18725cccf902b04 |
| Matching challenge | 0752c5e5f480445b0288f9c92543688f393663523e5c8e708e92aaf904fd0b7e |
| Altered challenge | 6f797e71722324e4548423c7ae94da4df57b670c82015f95962039de51a40bd3 |

## Reserve increment

All seven declarations in [ReserveAudit.lean](lean/ReserveAudit.lean) passed the ordinary audit and independent checking with the pinned instruments above. Verified con-ron and con-leche each accepted 6,927 declarations, matched the seven selected types, and rejected the altered expectedChargeAndPower type. Nanoda accepted 7,601 declarations with zero typechecker errors and one axiom pretty-printer diagnostic. The export used only propext, Classical.choice and Quot.sound.

SHA-256 digests for the proof, matching challenge and altered challenge are respectively ad71976a709b99d05f7998797d3fd0cbf04bdd1de9baff80f727060a0fe5cad7, 55a68401f808ec621ab1bc784f8c3ae6e14698631d5c5e22eb83382595d12b1d and f76ca3119e530adcb83751f14952f0df5960c9e8b42c8cadc8f5e85557c657f4.

## Noisy reserve and continuation increment

Lean 4.31.0 compiled the integrated entry point. The original three declarations in [ContinuationAudit.lean](lean/ContinuationAudit.lean) passed the ordinary audit and independent checking. The proof export contained propext, Classical.choice and Quot.sound. Both verified comparators accepted 7,923 declarations, justified all three target types, and rejected the altered supportThreshold type. Nanoda accepted 8,638 declarations with zero typechecker errors and one axiom pretty-printer diagnostic.

SHA-256 digests for the proof, matching challenge and altered challenge are respectively ade67d5f7cd3605d26cd709ea23ac6a5ff0abf2b9109b196c205acc01dd72db1, 2ed070b541fb7ec5f58d9802aafcf598a3232eab5e78c6fb55ebf72d8652ae8c and dfc4d4d1ee260097500e0babde3ab42b863ba5cdbcc5ccbf5d643da04ece0a0d.

## Deferred commitment increment

Lean 4.31.0 compiled the updated Continuation module. Its ordinary axiom audit includes receiptDefersCommitment alongside the three earlier targets. The deferred-commitment theorem is outside the recorded independent export.

## Discretion complex increment

The new module and integrated entry point compile on Lean 4.31.0 using the pinned Mathlib simplicial-complex API. The three declarations in [DiscretionAudit.lean](lean/DiscretionAudit.lean) have an ordinary axiom audit. They are outside the independent export. The module produces a harmless unused-simp-argument warning in the finite face count.

## Renewal increment

The seven targets in [RenewalAudit.lean](lean/RenewalAudit.lean) have an ordinary Lean 4.31.0 axiom audit. They are outside the recorded independent exports. The renewal module uses the existing Mathlib fixed-point API.

## Framing increment

Lean 4.31.0 compiled the framing module and integrated entry point. The ten targets in [FramingAudit.lean](lean/FramingAudit.lean) passed the ordinary axiom audit. The only reported axioms were propext, Classical.choice and Quot.sound. These declarations are outside the recorded independent exports.

## Enactment increment

Lean 4.31.0 compiled Enactment and the integrated entry point. The four targets in [EnactmentAudit.lean](lean/EnactmentAudit.lean) passed the ordinary audit. The only reported axioms were propext and Quot.sound, and guardedReform depends on no axioms. This increment remains outside the recorded independent exports.

## Nested-viability increment

Lean 4.31.0 compiled Scale and the integrated entry point. The four targets in [ScaleAudit.lean](lean/ScaleAudit.lean) passed the ordinary axiom audit, which reported only propext, Classical.choice and Quot.sound. This increment is outside the recorded independent exports.

## Integration increment

Lean 4.31.0 compiled Integration and the integrated entry point. The four targets in [IntegrationAudit.lean](lean/IntegrationAudit.lean) passed the ordinary axiom audit, reporting only propext. This increment is outside the recorded independent exports.

## Consequential reachability increment

Lean 4.31.0 compiled ConsequentialReach and the integrated entry point. The seven targets in [ConsequentialReachAudit.lean](lean/ConsequentialReachAudit.lean) passed the ordinary axiom audit, which reported only propext, Classical.choice and Quot.sound. This increment is outside the recorded independent exports.

### Reportability and authority follow-up

The updated ConsequentialReach module compiled on Lean 4.31.0. The ordinary audit now covers eight targets, including reportWithoutAuthority, which reports propext, Classical.choice and Quot.sound. This new target is outside the independent exports.

## Operative significance increment

Lean 4.31.0 compiled Operative and the integrated entry point. Both targets in [OperativeAudit.lean](lean/OperativeAudit.lean) passed the ordinary audit with no axiom dependencies. This increment is outside the recorded independent exports.

## Revision increment

Lean 4.31.0 compiled Revision and the integrated entry point. The three targets in [RevisionAudit.lean](lean/RevisionAudit.lean) passed the ordinary audit. Only incumbentVeto reports axiom dependencies, namely propext, Classical.choice and Quot.sound. This increment is outside the recorded independent exports.

## Reconstitution increment

Lean 4.31.0 compiled Reconstitution and the integrated entry point. All four targets in [ReconstitutionAudit.lean](lean/ReconstitutionAudit.lean) passed the ordinary audit with no axiom dependencies. This increment is outside the recorded independent exports.

## Commitment increment

Lean 4.31.0 compiled Commitment and the integrated entry point. The three targets in [CommitmentAudit.lean](lean/CommitmentAudit.lean) passed the ordinary audit with no axiom dependencies. This increment is outside the recorded independent exports.

## Solidarity increment

Lean 4.31.0 compiled Solidarity and the integrated entry point. The three targets in [SolidarityAudit.lean](lean/SolidarityAudit.lean) passed the ordinary audit with no axiom dependencies. This increment is outside the recorded independent exports.

## Developmental comparison increment

Lean 4.31.0 compiled Developmental and the integrated entry point. The four targets in [DevelopmentalAudit.lean](lean/DevelopmentalAudit.lean) passed the ordinary audit. Classical.choice was the only reported axiom. This increment is outside the recorded independent exports.

## Betrayal-cost increment

Lean 4.31.0 compiled Betrayal and the integrated entry point. The six targets in [BetrayalAudit.lean](lean/BetrayalAudit.lean) passed the ordinary audit, reporting only propext, Classical.choice and Quot.sound. This increment is outside the recorded independent exports.

## Matched offer increment

Lean 4.31.0 compiled OfferedGrace and the integrated entry point. The three targets in [OfferedGraceAudit.lean](lean/OfferedGraceAudit.lean) passed the ordinary audit, reporting only propext, Classical.choice and Quot.sound. This increment is outside the recorded independent exports.

## Mutual uplift increment

Lean 4.31.0 compiled Uplift and the integrated entry point. The four targets in [UpliftAudit.lean](lean/UpliftAudit.lean) passed the ordinary audit, reporting only propext, Classical.choice and Quot.sound. The extraction countermodel depends on no axioms. This increment is outside the recorded independent exports.

### Incumbent-scope follow-up

Lean 4.31.0 compiled the updated Uplift module. The ordinary audit of its five targets reports only propext, Classical.choice and Quot.sound. The new scope theorem is outside the independent exports.
