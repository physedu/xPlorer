# xPlorer — First public beta

**One abstract theory. Independent geometries. Native xAct mathematics.**

xPlorer is a Wolfram Language research package for theoretical physics and general relativity. It connects abstract xAct calculations with concrete geometric studies: register a theory once, create independent spacetime backgrounds, assign metric and field components, and evaluate the same expressions in a single Mathematica kernel.

## Download

For a first installation, download **`xPlorer-1.0.0-beta.1.zip`** from the Assets section below. Use this distribution rather than GitHub's automatically generated Source code archives.

| Asset | Purpose |
| --- | --- |
| `xPlorer-1.0.0-beta.1.zip` | Complete distribution: source, paclet, three notebooks, README, license, citation and artwork. Recommended for new users. |
| `xPlorer-1.0.0-beta.1.paclet` | Standalone installable package, for users who already have the notebooks or want to use their own. |
| `SHA256SUMS.txt` | Optional integrity verification of the downloads. |

## Requirements

- Mathematica / Wolfram Language 13.0 or later (declared minimum).
- [xAct](https://www.xact.es/), installed separately. xAct is not bundled or installed automatically.

The automated scientific validation was performed with Wolfram Language 15.0.1 on Linux and xAct 1.3.0 (xCoba 0.8.6). Earlier kernel versions have not all been tested.

## Getting started

### Option A — Install the paclet (recommended)

1. Extract the complete ZIP, keeping the files together.
2. Open **`xPlorer_Install.nb`** in Mathematica.
3. In section 1, check existing versions and evaluate the primary installation cell. It installs the supplied paclet and checks that its source matches the standalone source. Expect `XPlorerInstalled` with `SourceVerified -> True`.
4. Restart the kernel. In section 2, verify the package loads and reports version `1.0.0-beta.1`.
5. Start a fresh kernel, open **`xPlorer_Workflow.nb`**, and evaluate only the installed-paclet loading cell:

```wl
Needs["xPlorer`"];
```

Open the numbered sections in order and evaluate the inputs as you read.

If you previously used an internal 14.x test paclet or an old Applications copy, remove the conflicting installation before loading this beta.

### Option B — Use the source without installation

With xAct installed, keep `xPlorer.wl` beside the notebooks in the extracted ZIP. Open **`xPlorer_Workflow.nb`** in a fresh kernel and evaluate its alternative **Direct source** loading cell (`Get`), instead of the `Needs` cell. Then follow the same numbered sections.

Do not evaluate both loading methods or load different copies of xPlorer in the same kernel.

## Which notebook should I open?

| Notebook | What you will learn |
| --- | --- |
| **xPlorer_Install.nb** | Install, verify and uninstall xPlorer. Start here if you want to use the paclet. |
| **xPlorer_Workflow.nb** | The main step-by-step scientific tutorial. Begin with Einstein gravity coupled to a real massive scalar field, define vector and two-form test fields and metric perturbations, register the theory, and explore concrete backgrounds, components, profiles, charts and gravitational waves on Minkowski and FLRW. |
| **xPlorer_API_Examples.nb** | Advanced executable reference. A massive scalar on Minkowski, Schwarzschild and FLRW, extended tensor studies, additional charts, independent affine connections, notation and background lifecycle. |

**Recommended order:** Install (if desired) → Workflow → API Examples. Restart the kernel before opening the API Examples notebook. Its examples share definitions, so evaluate the earlier setup and prerequisite sections before jumping to a later example.

See the [README](https://github.com/physedu/xPlorer#readme) for an overview and the [API guide](https://github.com/physedu/xPlorer/blob/main/API_GUIDE.md) for the documented interface and supported scope.

## What is included in this beta?

- Native xAct theory registration and reusable background snapshots.
- Independent metrics, coordinate charts and field configurations in one kernel.
- Tensor-expression transport and component calculations through xCoba.
- Scalar, vector and fixed-rank tensor workflows within the documented tangent-bundle scope.
- Metric perturbations using xPert, supported independent affine connections, named profiles, managed inputs and background lifecycle operations.
- Optional mathematical notation and object labels.

## Validation

| Automated check | Result |
| --- | --- |
| Focused mathematical, geometry, cache, connection and lifecycle regression executions | 182/182 |
| Workflow notebook | 153/153 selected input cells; 37/37 checks |
| API Examples notebook | 419/419 selected input cells; 109/109 checks; 33/33 stages |

The scientific validation uses the frozen source snapshot and the portable permutation backend. Archive construction and installation/discovery/uninstallation were also exercised remotely. These checks do not certify every Mathematica version or front-end layout; Desktop rendering, copy/paste and TeX presentation are not covered by the automated validation.

## Scope and known limitations

This is experimental research software, not a replacement for xAct's tensor algebra. Supply metric components as explicit coordinate expressions, evaluate tensor profiles before assigning metric inputs, and specify the intended `Assumptions` domain for managed geometry. Unknown components are not assumed to vanish.

General spinors, arbitrary extra bundles, primary-chart promotion, unrestricted native cache/basis synchronization and automatic boundary-value or field-equation solvers are outside the current supported scope.

## Feedback and citation

This is the first public beta in the 1.x release series. Feedback from researchers using xPlorer in real calculations is especially welcome. Please [report issues](https://github.com/physedu/xPlorer/issues) with your Mathematica, xAct and xPlorer versions, operating system, a minimal reproducible example, expected and actual output.

If you use xPlorer in your research, please cite the exact version using [CITATION.cff](https://github.com/physedu/xPlorer/blob/main/CITATION.cff), and cite xAct independently.

**Eduardo Sanz-Romero (PhysEdu)** · GPL-3.0-or-later
