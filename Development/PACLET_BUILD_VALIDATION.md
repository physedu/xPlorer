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

The artifacts were created in the evaluator's temporary filesystem and were not committed or published. Rebuild and complete the Desktop acceptance steps in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) before distributing the beta. No change to `main` and no public release were made.


## Submitted paclet and GitHub draft release — 2026-11-29

The maintainer-supplied `xPlorer-1.0.0-beta.1.paclet` was inspected locally. Its six internal files (PacletInfo.wl, xPlorer.wl, Kernel/init.m, Kernel/init.wl, LICENSE and CITATION.cff) have the same Git blob hashes as the current `develop/Paclet/` files. No rebuild of the submitted paclet was needed for that compatibility decision.

The reviewed public tree was committed to `main` at [050ba04](https://github.com/physedu/xPlorer/commit/050ba04bd602316ca8e729bc42f8545ac69bda1f). GitHub Actions run [46267854737](https://github.com/physedu/xPlorer/actions/runs/46267854737) completed successfully. It packaged the six-file Paclet source directory into a `.paclet`, built the curated ZIP and checked ZIP integrity and the exact eight-file distribution whitelist. It also generated SHA256SUMS and uploaded all three assets to the draft pre-release `v1.0.0-beta.1`.

| Draft asset | Size | SHA-256 |
| --- | ---: | --- |
| `xPlorer-1.0.0-beta.1.paclet` | 60,666 bytes | `8865718d1d9c2342db7295d986d906c83e443b22d6a00879fd2cd34744628134` |
| `xPlorer-1.0.0-beta.1.zip` | 173,974 bytes | `a21628f4fa9da020c7a3575397710d6f39753460718da3131f9e7d7062290e17` |
| `SHA256SUMS.txt` | 185 bytes | `5b12eeb58f2a0f288d041ab97525e1ae2a63c93fca0ca1ea5068e7af37b1b2e1` |

The Git tag `v1.0.0-beta.1` points to the reviewed public `main` commit. The release remains a draft; no public publication has occurred. Desktop acceptance with xAct and the Mathematica front end remains outstanding. The draft build is a distribution candidate, not a claim that those Desktop checks have passed.
