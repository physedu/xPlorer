# xPlorer 1.0.0-beta.1

First public beta candidate of xPlorer, a Wolfram Language research package built on xAct for reusing abstract theories on independent metric backgrounds and calculating tensor components.

## Included

- Abstract theory registration and reusable background snapshots.
- Independent metric backgrounds and coordinate charts.
- Scalar, vector and tensor component workflows within the documented tangent-bundle scope.
- Managed metric/field component inputs and selective cache invalidation.
- Metric perturbations through xPert.
- Named affine connections and supported curvature calculations.
- Installation notebook, scientific Workflow tutorial and advanced API examples.

## Validation evidence

The corrected source snapshot was validated with Wolfram Language 15.0.1 on Linux and xAct 1.3.0 (xCoba 0.8.6):

- Focused mathematical, geometry, cache, connection and lifecycle regression groups: **182/182**.
- Research Workflow notebook: **153/153** selected input cells and **37/37** checks.
- API Examples notebook: **419/419** selected input cells, **109/109** checks and **33/33** stages.
- The paclet supplied for this release was inspected before preparation. All six required internal files (PacletInfo.wl, xPlorer.wl, Kernel/init.m, Kernel/init.wl, LICENSE and CITATION.cff) match the current `develop` source byte-for-byte.
- The release workflow packages the six-file checked-in Paclet source directory into the `.paclet`, then verifies the curated ZIP contains exactly the nine intended distribution files, including the project banner used by the README. The submitted paclet was separately inspected and all six required internal files matched the current `develop` source byte-for-byte. SHA256SUMS records the generated release artifacts.

## Requirements

- Wolfram Language / Mathematica 13.0 or later.
- xAct 1.3.0 is a separate dependency and must be installed independently.

## Scope and known limitations

This is experimental research software, not a replacement for xAct's tensor algebra. The package manages the workflows documented in API_GUIDE.md; it does not promise universal synchronization of arbitrary external xCoba mutations.

- Supply metric components as explicit coordinate expressions; evaluate tensor profiles before assigning them as metric inputs.
- Specify the intended `Assumptions` domain for managed geometry. Ambient session assumptions do not silently specialize cached background results.
- Unknown components are not assumed to vanish.
- General spinors, arbitrary extra bundles, primary-chart promotion and arbitrary external basis/cache replay are outside this beta's supported scope.
- No automatic boundary-value or field-equation solver is included.

## Acceptance status

This GitHub release is a **draft pre-release**. Automated source, archive and ZIP checks have passed. Final Mathematica Desktop acceptance (fresh-kernel installation with xAct, notebook execution, front-end rendering, copy/paste and TeX review) remains a maintainer check before publishing the draft.
