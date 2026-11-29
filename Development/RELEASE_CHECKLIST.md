# Beta release preparation

This checklist is for the maintainer, not included in the public ZIP. Keep develop and the historical branches unchanged except for reviewed work. Do not publish or merge main until the local acceptance gate passes.

1. Freeze the candidate source and matching PacletInfo.wl, citation and notebook versions.
2. Run the research Workflow, API Examples, label box regression, and relevant mathematical and lifecycle tests with the native printer enabled for notebook acceptance.
3. In Mathematica Desktop, start a fresh kernel. Open xPlorer_Install.nb from the development repository root, inspect existing versions and evaluate its primary Build & Install cell. It rebuilds from the current Paclet directory, force-installs the result and verifies the installed source hash. The equivalent build-only command (for packaging) is:

```wl
build = Get[FileNameJoin[{NotebookDirectory[], "Tools", "BuildPaclet.wl"}]];
build["PacletArchive"]
```

The builder first tries `System`CreatePacletArchive`; if the restricted Java-backed path fails, it falls back to `CreateArchive`. It extracts the result and compares SHA-256 hashes of all six required files against `Paclet/` before reporting success. The fallback has passed a remote archive/install test; still build locally in Desktop for the acceptance below.

4. Remove any internal 14.0.0-beta.* paclets before running Build & Install, and ensure xAct is present. If using the build-only command instead, install that archive explicitly with PacletInstall[build["PacletArchive"], ForceVersionInstall -> True]. Restart and confirm Needs["xPlorer`"] loads the matching version, run Workflow and API Examples; inspect labels on/off, copy/paste and TeX, including different chart coordinates. Check uninstallation and reinstall if practical.
5. Produce a clean local distribution with the following cells, in the same kernel or using a fresh build after restart:

```wl
build = Get[FileNameJoin[{NotebookDirectory[], "Tools", "BuildPaclet.wl"}]];
Get[FileNameJoin[{NotebookDirectory[], "Tools", "PrepareRelease.wl"}]];
If[MatchQ[build, _Success], PrepareXPlorerRelease[build["PacletArchive"]], build]
```

The preparation script compares SHA-256 hashes of all required files within the local paclet to the current Paclet directory, then copies only an explicit whitelist. It refuses an existing staging folder/ZIP or a mismatched archive. If ZIP compression fails after staging, manually compress the reported directory. Do not include an archive from an older candidate.

Public distribution:
- xPlorer.wl (standalone source). Metadata and loaders remain inside the paclet, not duplicated in the ZIP.
- xPlorer-<version>.paclet.
- xPlorer_Install.nb, xPlorer_Workflow.nb and xPlorer_API_Examples.nb.
- README.md (tester guide), LICENSE and CITATION.cff.

No tests, historical Quick Start, consolidated notebook, internal prompts, plans, progress reports, old examples or build scripts in the distribution. A separately attached .paclet asset is useful for users who already have the notebooks. GitHub automatic Source code archives will still contain repository development files if the tag points at develop; direct users to the curated distribution ZIP instead.

6. Verify the actual archive and curated ZIP, record SHA-256 and exact commit, write release notes listing known scope and tested versions. Publish as a GitHub pre-release only with maintainer approval. Do not claim Desktop verification or a public download until the local artifact is inspected and approved for publication.

Status (2026-11-28): corrected scientific source blob `90cef340400e8fbcac7fb5b6a3d3514f97db8daa` was validated at `07090af`; see [PHASE2_VALIDATION.md](PHASE2_VALIDATION.md). The build tool now has a Java-independent fallback. At source revision [77603c1](https://github.com/physedu/xPlorer/commit/77603c1228bae89c7eb9fc2fafe6fc6c3108b13b), a remote Wolfram Language 15.0.1 Linux run built the paclet with `CreateArchive`, verified all six required source hashes, and passed `PacletInstall`, exact-version `PacletFind` and `PacletUninstall`. The curated ZIP contained exactly the eight whitelisted files; its embedded paclet and standalone source hashes matched. `Tests/PacletBuildTests.wl` passed 10/10. The observed remote artifact hashes and details are recorded in [PACLET_BUILD_VALIDATION.md](PACLET_BUILD_VALIDATION.md).

The remote evaluator did not have xAct or a Mathematica front end, and the artifacts were temporary and were not published. Desktop installation with xAct, `Needs["xPlorer`"]`, notebook execution, rendering, copy/paste and TeX acceptance remain pending. Rebuild locally, complete step 4, record the local hashes, and obtain maintainer approval before publication. This file is preparation, not publication.

Status (2026-11-29): at [3c1a6f8](https://github.com/physedu/xPlorer/commit/3c1a6f83ab9f07fb916a69c3ad0e8afdb2ba7842) the official xPlorer_Install.nb primary cell was tested remotely from the actual notebook source. Development build/install and repeated installation both returned SourceVerified -> True; preparation produced the exact eight-file public folder and installation from that folder also returned SourceVerified -> True. FindFile resolved the installed Kernel/init.wl, and uninstallation succeeded. The remote evaluator reported a pre-parser warning for PrepareXPlorerRelease, which subsequently evaluated successfully. NotebookDirectory was substituted with a temporary local directory; no Desktop FrontEnd or xAct load was tested. The scientific source was not modified. The new installer supersedes any separately generated build/install notebooks. Do not reuse an older paclet or an earlier distribution; run the primary cell against the current development checkout. Desktop acceptance and maintainer approval remain required.
