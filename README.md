<h1 align="center">xPlorer</h1>

<p align="center">
  <strong>Explore one abstract theory across independent geometries.</strong><br>
  A Wolfram Language research package for theoretical physics and general relativity, built on xAct.
</p>

<p align="center">
  <img src="assets/xplorer-banner.svg" alt="Abstract coordinate grids and curved geometric surfaces representing independent spacetime backgrounds" width="100%">
</p>

<p align="center">
  <a href="https://github.com/physedu/xPlorer/releases"><img src="https://img.shields.io/badge/version-1.0.0--beta.1-orange" alt="Version 1.0.0-beta.1"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue" alt="GPL-3.0-or-later"></a>
  <img src="https://img.shields.io/badge/Wolfram%20Language-13.0%2B-purple" alt="Wolfram Language 13.0 or later">
  <img src="https://img.shields.io/badge/status-experimental%20beta-orange" alt="Experimental beta">
</p>

<p align="center">
  <a href="https://github.com/physedu/xPlorer/releases">Download beta</a> ·
  <a href="API_GUIDE.md">API guide</a> ·
  <a href="https://github.com/physedu/xPlorer/issues">Report an issue</a>
</p>

---

## The idea

In a symbolic calculation, the abstract theory and the spacetime on which you evaluate it are different things. xPlorer helps keep them separate.

Register your xAct theory once, then create independent backgrounds with their own copied tensor objects, metric and field-component inputs. You can study the same equations on Minkowski, Schwarzschild, FLRW or other user-defined geometries in one Mathematica session, without rebuilding the abstract theory for every case.

**One theory. Independent backgrounds. Native xAct mathematics.**

xPlorer is a workflow and ownership layer around xAct, not a replacement tensor-algebra engine. Mathematica and xAct continue to perform the symbolic mathematics; xPlorer connects registered abstract objects to managed geometric backgrounds and component calculations.

## What you can do

- **Reuse abstract theories.** Register fields, parameters, connections, Lagrangians and expressions, then create background-specific snapshots.
- **Compare geometries.** Work with independent metrics, coordinate charts and field configurations in the same kernel. There is no global active background.
- **Calculate components.** Transport expressions to a selected background and use xCoba to obtain tensor components and native component objects.
- **Study perturbations.** Use xPert for metric perturbations, including inverse-metric variations and their components.
- **Work with connections.** Register supported independent affine connections and calculate their associated geometric quantities.
- **Keep control of a study.** Inspect inputs, change profiles and notation, clear derived values, reconstruct a background or remove owned objects through explicit lifecycle operations.

## Where xPlorer fits

| Tool | Main responsibility |
|---|---|
| Mathematica / Wolfram Language | Symbolic evaluation, differentiation, simplification and notebooks |
| xTensor | Abstract manifolds, tensor definitions and tensor algebra |
| xPert | Perturbative expansions |
| xCoba | Bases and tensor components |
| **xPlorer** | Theory registration, independent background copies, managed inputs and the workflow between abstract expressions and components |

The copied objects are native xAct objects. You can continue to use supported native xAct operations on them.

## Get started

### 1. Download the beta

Go to [GitHub Releases](https://github.com/physedu/xPlorer/releases) and download **xPlorer-1.0.0-beta.1.zip**. The complete distribution contains:

- `xPlorer-1.0.0-beta.1.paclet` — the installable paclet;
- `xPlorer.wl` — the package source;
- `xPlorer_Install.nb` — installation, verification and removal;
- `xPlorer_Workflow.nb` — the main scientific walkthrough;
- `xPlorer_API_Examples.nb` — advanced API examples;
- `README.md`, `LICENSE` and `CITATION.cff`;
- `assets/xplorer-banner.svg` — the project artwork used on this page.

### 2. Install the dependencies

Install [xAct](https://www.xact.es/) separately. It is not bundled with xPlorer and is not downloaded automatically.

The paclet declares **Wolfram Language 13.0 or later**. The current automated validation environment is Wolfram Language 15.0.1 with xAct 1.3.0; earlier kernel versions have not all been tested.

### 3. Install and open the walkthrough

1. Extract the complete ZIP.
2. Open `xPlorer_Install.nb` in Mathematica and follow its installation section.
3. Restart the kernel after installation.
4. Load the package with:

```wl
Needs["xPlorer`"]
```

5. Open `xPlorer_Workflow.nb` and follow the worked examples.

If you prefer to work directly from source, evaluate `Get` on the included `xPlorer.wl`; this does not require paclet installation. Do not load two copies of xPlorer in the same kernel.

## A first look

Register existing xAct definitions and inspect the theory registry:

```wl
RegisterTheory["Field", phi, Name -> "matter"];
RegisterTheory["Lagrangians", {
  "Gravity" -> Lgrav,
  "Matter" -> Lmatter
}];

ShowTheory[]
```

The registry stores references to definitions that you have already created; it does not derive field equations or impose boundary conditions for you. Create backgrounds from the registered theory and use their copied objects for background-specific calculations.

To inspect the studies in the current kernel:

```wl
ShowBackground[]
```

After creating a background named `"Schwarzschild"`, for example, you can inspect its geometry and managed inputs with:

```wl
ShowBackground["Schwarzschild"]
ShowBackground["Schwarzschild", "Fields"]
BackgroundValue["Schwarzschild", "MetricMatrix"]
```

For the complete sequence—from abstract theory registration through components, perturbations and background lifecycle—use the Workflow notebook.

## The notebooks

| Notebook | Purpose |
|---|---|
| **xPlorer_Install.nb** | Install, verify or uninstall the supplied paclet |
| **xPlorer_Workflow.nb** | The principal tutorial: an Einstein–scalar theory, test fields, gravitational waves on Minkowski and FLRW, and a quadratic wave-energy example |
| **xPlorer_API_Examples.nb** | Advanced examples and a practical API reference |

The longer-form [API guide](https://github.com/physedu/xPlorer/blob/main/API_GUIDE.md) documents the current interface, supported options and important boundaries.

## Supported scope and boundaries

The beta focuses on a real metric and its tangent bundle: scalar, vector and fixed-rank tensor fields, a metric perturbation, the managed primary chart, additional registered output charts, and supported independent affine connections.

A few important boundaries are deliberate:

- xPlorer does **not** replace xAct's tensor algebra and does not solve field equations or boundary-value problems automatically.
- General spinors, arbitrary extra bundles, density fields and unrestricted external-basis synchronization are outside the current supported scope.
- Supply metric components as explicit expressions of coordinates and parameters. Evaluate tensor profiles before assigning them when necessary; metric inputs are not live links to tensor component rules.
- State the intended `Assumptions` domain for managed geometry. Ambient session assumptions do not silently specialize cached background results.
- Unknown components are not assumed to vanish.
- Arbitrary direct edits to native caches are not part of the managed workflow. Native xAct remains available, but managed operations only track the documented mutation paths.

See [API_GUIDE.md](API_GUIDE.md) for the detailed contract and limitations.

## Feedback and contributions

xPlorer is experimental research software, and concrete feedback from people using it in real calculations is especially valuable.

Please [open an issue](https://github.com/physedu/xPlorer/issues) with:

- xPlorer, Mathematica and xAct versions;
- operating system;
- the smallest reproducible input;
- expected and actual output;
- a screenshot if the problem concerns notebook presentation.

A fresh kernel makes reproductions much easier. Please do not attach private research files unless they are necessary to reproduce the issue.

## Citation and license

If xPlorer contributes to your research, cite the exact version using the included [CITATION.cff](CITATION.cff). Please cite [xAct](https://www.xact.es/) independently as well.

**Author:** Eduardo Sanz-Romero · PhysEdu  
**License:** [GPL-3.0-or-later](LICENSE)

xPlorer is distributed without warranty. This is the first public beta; APIs and supported workflows may change in later releases.
