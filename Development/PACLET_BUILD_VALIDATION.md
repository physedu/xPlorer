# Paclet build validation — public beta 1

Date: 2026-11-28  
Source revision: [77603c1](https://github.com/physedu/xPlorer/commit/77603c1228bae89c7eb9fc2fafe6fc6c3108b13b)  
Environment: Wolfram Language 15.0.1, Linux x86-64.

## Build path

The standard `System`CreatePacletArchive` call still fails in the restricted remote evaluator because of its Java security environment. `Tools/BuildPaclet.wl` now tries that standard path first and falls back to Wolfram Language `CreateArchive` when no archive is produced.

The fallback archive was extracted and checked against the six required files in `Paclet/`. Their SHA-256 hashes matched the source tree. The resulting `.paclet` was accepted by `PacletInstall`; `PacletFind` returned version `1.0.0-beta.1`, and `PacletUninstall` completed cleanly.

## Observed artifacts

| Artifact | SHA-256 |
| --- | --- |
| `xPlorer-1.0.0-beta.1.paclet` | `fcc95d1d3009c9d9ece76f2aad1c9a2f8054f9c9c1aab0255df738daa5f29047` |
| `xPlorer-1.0.0-beta.1.zip` | `01e3659355af83ca535c50358e7b7b2a30cfb9e46a0604e73048a8300c0484a9` |

The curated ZIP contains one top-level directory, `xPlorer-1.0.0-beta.1/`, with exactly these eight files:

- `xPlorer.wl`
- `xPlorer-1.0.0-beta.1.paclet`
- `xPlorer_Install.nb`
- `xPlorer_Workflow.nb`
- `xPlorer_API_Examples.nb`
- `README.md`
- `LICENSE`
- `CITATION.cff`

The embedded paclet hash matched the separately built archive, and the standalone source hash matched `Paclet/xPlorer.wl`. No development tests, plans, build scripts or historical notebooks entered the distribution.

The hashes above identify this particular remote build. A second build from the same source revision produced different archive hashes while passing the same source-content checks; they should not be interpreted as a bit-for-bit reproducibility guarantee. Record the hashes of the local Desktop artifacts that are actually distributed.

## Regression test

`Tests/PacletBuildTests.wl`: **10/10 passed**. This includes missing/incomplete source diagnostics, invalid build-output handling, archive creation, installation, discovery and uninstallation.

## Remaining acceptance boundary

The remote evaluator did not have xAct installed (`FindFile["xAct\x60xTensor\x60"]` returned `$Failed`) and had no Mathematica front end. Therefore this run does **not** certify:

- loading xPlorer with `Needs["xPlorer\x60"]` in a fresh Desktop kernel with xAct installed;
- running the Workflow and API Examples notebooks from the installed paclet;
- front-end rendering, label appearance, manual copy/paste or TeX presentation.

At the time of this earlier evaluator run, the artifacts were temporary and no main update or release had been made. This historical status is superseded by the GitHub Actions draft build below.


## Submitted paclet and GitHub draft release — 2026-11-29

The maintainer-supplied `xPlorer-1.0.0-beta.1.paclet` was inspected and all six internal files (PacletInfo.wl, xPlorer.wl, Kernel/init.m, Kernel/init.wl, LICENSE and CITATION.cff) matched the current `develop/Paclet/` files byte-for-byte.

The public README was redesigned as a project landing page with an original vector banner. The README and `assets/xplorer-banner.svg` are synchronized between `develop` and `main`. The public release workflow includes the banner in the ZIP so the README renders when viewed from the extracted distribution.

The current public tree is at [6a2831a](https://github.com/physedu/xPlorer/commit/6a2831aa67375e2f05291418af5c50dbdc1c4019). GitHub Actions run [46425628432](https://github.com/physedu/xPlorer/actions/runs/46425628432) completed successfully. It built the paclet from the six-file Paclet source directory, generated the curated ZIP, checked ZIP integrity and the exact nine-file distribution whitelist, generated SHA256SUMS, and refreshed the draft pre-release. The actual Git tag `v1.0.0-beta.1` points to the current `main` commit.

| Draft asset | Size | SHA-256 |
| --- | ---: | --- |
| `xPlorer-1.0.0-beta.1.paclet` | 60,666 bytes | `8fdcd2e82aed5d4806ab1ca14f9c90f4b9b6da209a7bdcddc54df56621442c15` |
| `xPlorer-1.0.0-beta.1.zip` | 176,289 bytes | `05f8a94dfc5f87d961672a664a94ff038f9dfccfc00728a764ba5cb5bed80703` |
| `SHA256SUMS.txt` | 185 bytes | `feccc4527fc7d88e04b019b0d0599b820f90dd78b5313e9be0dbe8fc9d78eb8e` |

The GitHub release remains a draft pre-release; no public publication has occurred. Desktop acceptance with xAct and the Mathematica front end remains outstanding. The draft build is a distribution candidate, not a claim that those Desktop checks have passed.

Update (2026-11-30): release notes now provide the download choices, paclet and direct-source installation paths, and the recommended notebook sequence with prerequisites. Public release notes and develop/Release/RELEASE_NOTES.md are synchronized. The draft and its three assets were refreshed successfully; scientific source and notebooks were not changed. Desktop acceptance and publication remain pending.
