# Active development plan — public beta 1

Approved by the maintainer on 2026-11-28. This is the active implementation roadmap on develop. It supersedes the mandatory work sequence in sections 14, 16 and 17 of [COMPATIBILITY_AUDIT_EXTENDED.md](COMPATIBILITY_AUDIT_EXTENDED.md), without invalidating the experimental findings or deleting the historical record.

## 1. Purpose and scope

xPlorer helps researchers formulate a theory once with native xAct, copy it to independent geometric backgrounds, particularize it, and obtain components in one Mathematica kernel. xTensor, xCoba, xPert and optional xTras remain the mathematical engines. Keep the native-first syntax, readable aliases, optional presentation and simple startup established in [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md), [DECISIONS.md](DECISIONS.md) and [WORKFLOW_STYLE.md](WORKFLOW_STYLE.md).

Different geometries normally belong to different backgrounds. Correcting a metric assignment or changing an ansatz within a study is a secondary convenience, not the architecture's governing use case. Keep existing working capabilities; do not broaden them merely to handle arbitrary kernel modifications.

A clearly documented unsupported operation is an acceptable boundary. Explain how the researcher can proceed using another background, explicit coordinate expressions, a redefined connection, or native xAct where appropriate. Prefer a concise diagnostic where managed code can detect an otherwise misleading operation; do not attempt to intercept every arbitrary native expression. Never silently return incorrect mathematical results for accepted managed inputs. Physical equations, domains and hypotheses remain the researcher's responsibility.

## 2. Current evidence

Reviewed exact develop revision [930ff2c](https://github.com/physedu/xPlorer/commit/930ff2c4b39944f05d7d20698b5bb771e4ace782), Wolfram Language 15.0.1 Linux, xAct 1.3.0, portable permutation backend. Fresh checks on 2026-11-28:

| Check | Result |
| --- | --- |
| Research Workflow | 153/153 selected input cells; 37/37 checks |
| API Examples | 419/419 input cells; 109/109 checks; 33/33 stages |
| ForeignInputIsolation | 39/39 |
| ConnectionMetricPreflight | 10/10 |
| MetricEdits | 13/13 |
| Consolidation | 30/30 |

Both notebook runners reported no unexpected failures or warnings. An initial harness used global symbols d and f which collided with notebook abstract indices; rerunning with isolated harness symbols resolved those artificial failures. The full historical suite and Desktop visual acceptance were not performed. Historical evidence includes 854/854 grouped checks in dev.31 (overlapping groups) and optional xTras examples. The earlier actual public paclet installation/uninstallation and distribution verification are recorded in [main/VALIDATION.md](https://github.com/physedu/xPlorer/blob/main/VALIDATION.md); that archive is not the updated develop source.

## 3. Finite implementation sequence

### Phase 1 — Core consolidation: completed within tested scope

Preserve registration, copying, expression transport, independent backgrounds, managed native component input, specialization, profiles, secondary charts, perturbations and bounded cleanup. Isolation is repaired and tested. Keep the current native-first API and working convenience functions; no wholesale API removal before beta.

### Phase 2 — Correct remaining demonstrated mathematical defects

- [x] **Assumption-aware geometry cache (finding C).** Corrected on develop; the managed and captured native geometry paths use a scoped explicit assumption domain, not ambient $Assumptions. Explicit domain changes invalidate derived values; identical policy reuses the cache. Native inverse assignment was also found to poison the cache and corrected. See [Phase 2 evidence](PHASE2_VALIDATION.md). Arbitrary mutable user simplifiers remain outside the guarantee.
- [x] **Unresolved tensors in metric components (finding B).** Managed metric input now rejects unresolved xTensor heads other than the primary coordinate scalars, with a diagnostic recommending explicit coordinate expressions or an evaluated snapshot. The demonstrated profile t^3 yields 90/t^2 when supplied in coordinates. Rejection is tested for managed shorthand, native primary matrix and native component edits. Dynamic geometry remains out of scope. See [Phase 2 evidence](PHASE2_VALIDATION.md).
- [x] **Cross-background input contamination (finding A).** Retain existing validated guards and regressions.
- [x] **Incompatible metric edit with existing independent connection (finding D, reproduced path).** Retain the tested preflight correction for now. It is not a requirement to support every complex metric/connection modification. A clear restriction or diagnostic explaining alternative usage is sufficient; prefer a simpler documented contract over duplicating xCoba geometry. Do not make exhaustive flatness, multiple-connection replay or general rollback development a release gate. If an accepted supported path demonstrably returns inconsistent mathematics, correct it or restrict it explicitly. Current preflight coverage beyond the reproduced metric-compatibility case is not certified.

Keep changes localized. Preserve native mathematics, no new public API unless necessary. Add focused regressions for the two open defects and ensure the ordinary workflows remain correct.

### Phase 3 — Scientific validation

- [x] Compare representative scientific workflows: Einstein-scalar/Klein-Gordon on independent backgrounds, Proca on Schwarzschild, metric perturbations and the supported metric-affine example in the notebooks. See [Phase 2 and scientific evidence](PHASE2_VALIDATION.md).
- [x] Prioritize interoperability with optional xTras: [EinsteinScalarVarL.wl](../Examples/EinsteinScalarVarL.wl) passes 6/6 native VarL/VarD and component checks across two backgrounds. No new variation engine. An additional f(R) example is optional future coverage.
- [x] **Bounded Rule/Set interoperability and performance experiment.** See [RULE_SET_RESEARCH.md](RULE_SET_RESEARCH.md). Full-workflow experiments showed mixed timing benefits, higher allocation peaks and exact tested arithmetic results. Broader read-only restoration changed metric and LI[2] fingerprints even though values matched. Do not enable either prototype for this beta; preserve the explicit native transition workflow and safe managed diagnostic. Future targeted optimization/semantic verification is optional and not a release blocker.
- [x] Rerun both actual public notebooks and relevant regression groups on corrected source: 572/572 cells, 146/146 notebook checks, 33/33 stages and 182/182 focused executions at 07090af. See [PHASE2_VALIDATION.md](PHASE2_VALIDATION.md). Full historical suite and Desktop acceptance are not claimed. Rerun relevant checks if the scientific source changes during release preparation.

### Phase 4 — Public beta preparation

- [x] Freeze the corrected scientific scope at source blob 90cef340400e8fbcac7fb5b6a3d3514f97db8daa. Document the metric input and assumption policy and Rule/Set boundary in README, API_GUIDE and tester-facing Release/README. No new public functions.
- [x] Preserve WORKFLOW_STYLE.md and the validated scientific notebooks unchanged; native syntax, English prose, separate installation notebook. Desktop visual acceptance remains pending.
- [x] Redesign the public README as the project landing page, add original vector artwork, and include the banner in the curated ZIP so the image renders both on GitHub and from the extracted distribution.
- [x] Verify the maintainer-supplied paclet against the frozen source: all six internal files match `Paclet/` byte-for-byte. GitHub Actions generated the release `.paclet`, curated nine-file ZIP (including `assets/xplorer-banner.svg`) and SHA256SUMS from the reviewed public tree. The build and release job passed at [run 46427446026](https://github.com/physedu/xPlorer/actions/runs/46280406802); the draft release is tagged `v1.0.0-beta.1`. See [PACLET_BUILD_VALIDATION.md](PACLET_BUILD_VALIDATION.md).
- [ ] Complete Desktop acceptance: rebuild locally with xAct present, verify `Needs["xPlorer`"]`, run Workflow and API Examples, inspect rendering, copy/paste and TeX, and record the local artifact hashes. See [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).
- [x] Project reviewed public files from develop into the clean public `main` tree. The README and original SVG artwork are now polished and synchronized to both branches; the current public head is [50caa2a](https://github.com/physedu/xPlorer/commit/50caa2af5a4f0261ccf42bc5b351458eafe2a073). Tests, build tools and internal progress material remain excluded from the public tree.
- [x] Create the GitHub draft pre-release `v1.0.0-beta.1`, with the actual Git tag pointing to the reviewed `main` commit, and attach the ZIP, paclet and SHA256SUMS assets. This describes the earlier draft preparation; the pre-release is now published (see Phase 5 release baseline).
- [x] Publish the pre-release (confirmed on GitHub, 2026-11-30). Desktop acceptance evidence still needs to be recorded if not already available; publication alone does not establish that the gate passed. See RELEASE_CHECKLIST.md.

### Phase 5 — Researcher feedback

Prioritize concrete scientific use cases and reproducible reports from beta testers. Do not defer the beta indefinitely to implement hypothetical extensions.

#### Feedback F001 — Karim Dad, 2026-11-30 (public beta 1)

Source: reply to the xAct Google Groups announcement, [discussion HG1HowslMeQ](https://groups.google.com/g/xAct/c/HG1HowslMeQ). Karim Dad identifies himself as a PhD scholar in Mathematics at Ghazi University, D.G. Khan, Pakistan. He reports running all commands, finding xPlorer a time saver, and particularly appreciates ToComponents and AddRules. This is external self-reported feedback, not an independently reproduced test suite.

Status: received; proposals pending evaluation for a future beta. No API additions or implementation commitments have been approved.

- [ ] **F001a — Scalar-function declaration and compact display.** The researcher uses a helper to declare multiple scalar functions with native DefScalarFunction and suppress displayed arguments (e.g. A instead of A[t,r]). His supplied definition is:

  ```wl
  SetFunctions[fs__] := Scan[(DefScalarFunction[#]; Format[#[__]] = #) &, Flatten[{fs}]];
  ```

  Evaluate whether this need is already adequately covered by native xAct and scoped xPlorer presentation. Do not adopt global Format definitions without checking evaluation, copy/paste, derivative display, TeX export, independence between backgrounds, and unchanged mathematical arguments. Prefer a scoped/reversible presentation option or a documented native recipe over a redundant public helper.

- [ ] **F001b — Batch printed names.** The supplied native helper sets PrintAs for functions, tensors or constants:

  ```wl
  SetPrint = (Scan[(PrintAs[#1] ^= #2) & @@ # &, Partition[Flatten[{##}], 2]]; Null) &;
  SetFunctions[A, B]; SetPrint[ref, "\[Rho]", pef, "p"]
  ```

  The published source already supports multiple owned-object labels in SetPresentation[tag, key1 -> label1, key2 -> label2] (also an association). Compare that contract with the requested generic native-object use case, including scalar functions and constants. Determine whether documentation, native PrintAs usage, or a genuine missing scoped capability is the simplest answer. Preserve symbol identity and existing background labels.

- [ ] **F001c — Multiline LaTeX export.** The researcher uses TexAct's TexExpression[eq, n, "eq:label", Eqnbreak -> True] to split long equations after every n terms and requests a line-break option in ExpressionText. Verify the native TexAct interface and version, compare with the current TexPrint-based TexAct export, and assess a minimal interoperable option. Test long sums, signs, labels, free/dummy indices, and valid LaTeX. Preserve default single-expression output and avoid a parallel TeX engine.

- [ ] **F001d — TexAct availability and documentation.** The researcher says TexAct was needed and not bundled; installing it alongside his other xAct packages in ExtraPackages worked. The published ExpressionText implementation loads xAct`TexAct` on demand for the "TexAct" export format and reports a diagnostic if it is absent. Treat the suggestion as a dependency/discoverability report, not proof that TexAct is mandatory for core xPlorer. Check startup and other formats without TexAct, confirm install guidance and optional export behavior, and document supported setup. Do not bundle third-party code without reviewing its license and distribution requirements.

Triage: investigate documentation and existing functionality first (F001b/F001d), then evaluate native export integration (F001c) and compact scalar-function display (F001a). This is a suggested investigation order, not an approved implementation plan. Record reproducible examples and evidence before deciding on API changes.

#### Release baseline for feedback

GitHub confirms that v1.0.0-beta.1 was published as a pre-release on 2026-11-30 at 13:54:39 UTC, tag commit 00f92a104dea13d6228577ea5b621819d5e06586. The public source blob is 52f89baead489c25fce16094fe5e024e97e558b5, whereas develop at intake (00b555885f3fa72f41a9eab11328703362dfbabc) still has source blob 90cef340400e8fbcac7fb5b6a3d3514f97db8daa. Static comparison shows a presentation change (association rendering and notebookPrint handling) on the published branch. Before implementing future feedback, reconcile and review the published changes on develop; do not overwrite the published tag or assets. Desktop acceptance evidence was not independently checked during this feedback intake. Earlier draft-status entries below are historical.


## 4. Explicit non-goals for this beta

- Universal transactions, arbitrary undo, general rollback or dependency tracking for the Mathematica kernel.
- Dynamic metric-field dependency graphs, automatic backreaction or equation solvers.
- Synchronizing every native mutation, arbitrary cache edit, general cycle detection or general external basis replay.
- Full support for native xCoba Rule/Set storage transitions or arbitrary Set-state mutations. RuleToSet changes stored component rules into direct assignments; SetToRule restores rule storage. Preserve native behavior and explicit managed mutation boundaries. The bounded read-only and optional performance experiment in Phase 3 is the sole exception; no permanent automatic state conversion or requirement to learn these commands.
- General extra bundles, spinors, tetrads/Clifford algebra, complete xPand integration, exhaustive cross-version compatibility, or a broad rewrite of private adapters.
- Mass removal of public convenience functions or speculative performance optimization. The API redundancy audit remains a future design reference.

These are not missing mandatory features. Reconsider them only with concrete researcher demand or a reproducible defect in the supported workflow. Keep the historical compatibility audit as a technical evidence and risk register rather than an implementation checklist.

Update (2026-11-30): release notes now provide the download choices, paclet and direct-source installation paths, and the recommended notebook sequence with prerequisites. Public release notes and develop/Release/RELEASE_NOTES.md are synchronized. The draft and its three assets were refreshed successfully; scientific source and notebooks were not changed. Desktop acceptance and publication remain pending.

Update (2026-11-30): the README now includes a compact Klein–Gordon example from abstract xAct definitions through registration, CreateBackground, Minkowski and FLRW chart/metric/profile inputs, and ToComponents. This adapted README sequence has not been run separately. Packaging correction: prior GitHub-generated paclets contained four files, not six; Paclet/LICENSE and Paclet/CITATION.cff had been omitted from the public tree despite earlier documentation. Both are now restored from the matching develop blobs. Run [46427446026](https://github.com/physedu/xPlorer/actions/runs/46427446026) checks all six exact archive entries and their bytes against source, ZIP integrity, the nine-file distribution manifest, and embedded paclet/source byte identity; all passed. This supersedes previous draft archive claims. The scientific source and notebooks remain unchanged. The draft is still unpublished and Desktop acceptance is pending.
