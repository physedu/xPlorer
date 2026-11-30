# xPlorer — API guide

**Version 1.0.0-beta.1 · Wolfram Language · xAct**

This guide explains the public research workflow and the supported API. For a first complete calculation, use [xPlorer_Workflow.nb](https://github.com/physedu/xPlorer/blob/main/xPlorer_Workflow.nb). For more advanced executable examples, use [xPlorer_API_Examples.nb](https://github.com/physedu/xPlorer/blob/main/xPlorer_API_Examples.nb). The [README](https://github.com/physedu/xPlorer#readme) contains a compact two-background example.

## Contents

1. [Start here: the scientific model](#1-start-here-the-scientific-model)
2. [Define and register a theory](#2-define-and-register-a-theory)
3. [Create independent backgrounds](#3-create-independent-backgrounds)
4. [Names, symbols and indices](#4-names-symbols-and-indices)
5. [Abstract calculations and specialization](#5-abstract-calculations-and-specialization)
6. [Charts, metric and field components](#6-charts-metric-and-field-components)
7. [Calculate and inspect components](#7-calculate-and-inspect-components)
8. [Profiles and additional charts](#8-profiles-and-additional-charts)
9. [Metric perturbations](#9-metric-perturbations)
10. [Independent affine connections](#10-independent-affine-connections)
11. [Native xCoba interoperability](#11-native-xcoba-interoperability)
12. [Inspect, modify and recover a study](#12-inspect-modify-and-recover-a-study)
13. [Presentation and export](#13-presentation-and-export)
14. [Supported scope and validation](#14-supported-scope-and-validation)
15. [API by task](#15-api-by-task)

## 1. Start here: the scientific model

xPlorer separates the **abstract theory** from the **geometric backgrounds** on which it is studied. Derive a Lagrangian, field equation or tensor identity using native xAct; register the objects that occur in it; then create independent native xAct manifolds and transport the expressions onto them. Choose coordinates and assign components only when a calculation requires them.

| Stage | What the researcher does | Main tools |
| --- | --- | --- |
| Abstract theory | Define geometry, fields and equations | xTensor, optional xTras |
| Registration | Describe which native objects and formulas to reuse | `RegisterTheory` |
| Independent study | Copy the registered abstract structure | `CreateBackground` |
| Formal specialization | Work with copied tensors, limits and rules | xTensor, `PortExpression`, `UseExpression` |
| Concrete geometry | Define charts, assign metrics and field profiles | `DefineChart`, xCoba |
| Evaluation | Calculate components, curvature and perturbations | xCoba, xPert, `ToComponents`, `PerturbOn` |
| Further exploration | Change inputs, compare studies and manage their lifetime | Profiles, rules, inspection and reconstruction |

**There is no global active background.** Independent backgrounds coexist in the same kernel. Choose a background explicitly when starting from a source expression; otherwise a unique owning background can often be inferred from its copied objects. Shared constants and ordinary scalar functions are not cloned into separate physical parameters. xPlorer manages native objects and declared inputs, not arbitrary Mathematica kernel state.

### Loading the package

Install [xAct](https://www.xact.es/) separately. Download the curated ZIP from [Releases](https://github.com/physedu/xPlorer/releases) and extract it. For an installed paclet, follow section 1 of `xPlorer_Install.nb`, restart the kernel, then use:

```wl
Needs["xPlorer`"];
```

Alternatively, in a notebook beside the extracted source:

```wl
Get[FileNameJoin[{NotebookDirectory[], "xPlorer.wl"}]];
```

Use one method only. Both scientific notebooks contain the corresponding loading cells and a version check. Start the API Examples notebook in a separate fresh kernel after the Workflow. The advanced notebook has shared prerequisites; its sections are not all standalone examples.

## 2. Define and register a theory

### Minimal abstract example

```wl
DefManifold[M, 4, {a,b,c,d,e,f,i,j}];
DefMetric[-1, g[-a,-b], CD];
DefTensor[phi[], M, PrintAs -> "\[Phi]"];
DefConstantSymbol[m];

L = -CD[-a][phi[]] CD[a][phi[]]/2 - m^2 phi[]^2/2;
kg = VarD[phi[], CD][L] // ContractMetric // ToCanonical;

RegisterTheory["Metric", g];
RegisterTheory["CovD", CD];
RegisterTheory["Indices", {a,b,c,d,e,f,i,j}];
RegisterTheory["Field", phi];
RegisterTheory["Parameter", m];
RegisterTheory["Lagrangian", "Matter" -> L];
RegisterTheory["Expression", "KG" -> kg];
ShowTheory[]
```

The native definitions precede registration. A metric, its Levi-Civita derivative and abstract indices are required for background creation. The manifold is inferred from the source metric. Registration stores existing native objects and evaluated formulas; it does not derive equations, solve them or redefine the source theory. No legacy positional field-type argument is needed: rank, variance and supported symmetry are inferred from the native field.

### Register one item or a collection

These are syntax alternatives and extensions to use with the corresponding source definitions, not a second set of declarations to append blindly to the minimal example.

| Purpose | Syntax |
| --- | --- |
| One field | `RegisterTheory["Field", phi]` |
| Multiple fields | `RegisterTheory["Fields", {A,F}]` |
| Parameters | `RegisterTheory["Parameters", {m,kap}]` |
| Lagrangian | `RegisterTheory["Lagrangian", "Gravity" -> Lgrav]` |
| Multiple Lagrangians | `RegisterTheory["Lagrangians", {"Gravity" -> Lgrav, "Total" -> Ltotal}]` |
| Expressions | `RegisterTheory["Expressions", {"KG" -> kg, "Stress" -> stress}]` |
| Independent derivative | `RegisterTheory["Connection", "Affine", DD]` |

Define all source heads and formulas first. There is no implicit sum of Lagrangians. A formula registered as `"KG" -> kg` has the lookup key `"KG"` and source alias base `kg`. An anonymous formula requires an explicit `Head -> "base"` option.

Sectors group related items without imposing additional mathematics:

```wl
RegisterTheory["Fields", {{A, Sector -> "EM"}, {F, Sector -> "EM"}}];
RegisterTheory["Lagrangian", "Gravity" -> Lgrav, Sector -> "Gravity"];
ShowTheory["Sectors"]
TheorySector["EM"]
```

Optional theory metadata:

```wl
RegisterTheory["Title", "Massive scalar field"];
RegisterTheory["Description", "A real scalar on curved spacetime."];
RegisterTheory["Assumptions", Element[m, Reals] && m >= 0];
RegisterTheory["Conditions", "Fixed metric variation."];
```

Recorded assumptions and conditions are descriptive; they are not automatically enforced. Supply mathematical assumptions to the operation that needs them.

| Inspect | Returns |
| --- | --- |
| `ShowTheory[]`, `ShowTheory["Fields"]` | Readable scientific overview |
| `ShowTheoryKeys[]` | Logical sections |
| `TheoryValue["Lagrangians","Matter"]` | Registered item |
| `TheorySector["EM"]` | Records in a sector |
| `TheorySnapshot[]` | Raw restorable registry |

## 3. Create independent backgrounds

Continue the minimal abstract example:

```wl
CreateBackground["Minkowski", SymbolSuffix -> "M"];
CreateBackground["Schwarzschild", SymbolSuffix -> "Schw"];
CreateBackground["FLRW"];

ShowBackground[]
kgM
kgSchw
kgFLRW
```

No chart or metric components are required yet. Each study has its own native manifold, metric, covariant derivative, indices, registered fields and transported formulas. For instance, `gM`, `CDM` and `phiM` are separate from `gSchw`, `CDSchw` and `phiSchw`.

Each background captures a snapshot of the current registered theory. Later changes to the registry do not silently modify existing studies. Reusing an existing tag does not create a fresh copy; use a different tag or explicitly delete and recreate the study.

Native xAct remains available: `CovDOfMetric[gSchw]`, `RicciScalar[CDSchw][]` and `gSchw[-aSchw,-bSchw]` use the real copied objects. For programmatic access use `BackgroundObject["Schwarzschild","Metric"]`, `BackgroundObject["Schwarzschild","Manifold"]`, or the field's registered key.

## 4. Names, symbols and indices

Distinguish the original xAct symbol, its registry key, the readable symbol used in a background, and its displayed mathematical notation. The background tag identifies the study, while its optional suffix controls readable copied names. In the ordinary workflow you only need the source symbol and a background tag.

### Default naming

For `RegisterTheory["Field", phi]` followed by `CreateBackground["Schwarzschild", SymbolSuffix -> "Schw"]`:

| Concept | Example | Meaning |
| --- | --- | --- |
| Source tensor head | `phi` | Original abstract xAct definition |
| Registry key | `"phi"` | String used in lookups |
| Background tag | `"Schwarzschild"` | Identifies the independent study |
| Symbol base | `"phi"` | Base for the copied field's readable name |
| Symbol suffix | `"Schw"` | Appended to copied names |
| Public copied symbol | `phiSchw` | What you type to use the copied tensor |
| Mathematical print label | $\Phi$ | Inherited from the source `PrintAs`; display only |

The public alias resolves to a distinct native xAct object in an internal context. Do not construct or depend on the internal generated symbol name: use the alias or `BackgroundObject`. The same suffix convention applies to the copied metric, derivative, indices and named formulas. By default the suffix is derived from the background tag; an explicit suffix makes typed names shorter. Choose unused names.

### Optional naming choices

Each row below is an **alternative** field registration, before creating the background with suffix `"Schw"`. Do not register the same source field multiple times under different keys.

| Registration | Registry key | Public symbol |
| --- | --- | --- |
| `RegisterTheory["Field", phi]` | `"phi"` | `phiSchw` |
| `RegisterTheory["Field", phi, Name -> "matter"]` | `"matter"` | `matterSchw` |
| `RegisterTheory["Field", phi, Name -> "matter", SymbolBase -> "phi"]` | `"matter"` | `phiSchw` |

`Name` selects the key and, by default, the symbol base. Use `SymbolBase` only if you deliberately want them to differ. `PrintAs` changes the mathematical label, not the key or typed symbol.

For the third alternative, `BackgroundObject["Schwarzschild","matter"]` retrieves the same native field as `phiSchw`. Presentation settings can be changed later without renaming it; see section 13.

### Abstract indices versus coordinate scalars

```wl
gSchw[-aSchw,-bSchw]
CDSchw[-aSchw][phiSchw[]]
BackgroundIndices["Schwarzschild", 2]
```

The abstract indices belong to the copied tangent bundle; never combine indices from different backgrounds directly. Optional `Indices -> {...}` at background creation selects a new list of display/index bases of the same length as the source list. Greek symbols are supported. `BackgroundIndices` can retrieve the actual indices for convenient local aliases. Chart coordinates are a separate concept: `rSchw[]` is a scalar coordinate introduced by `DefineChart`, not an abstract index.

## 5. Abstract calculations and specialization

Use the copied tensors in ordinary xTensor expressions before assigning components:

```wl
CDSchw[-aSchw][phiSchw[]]
kgSchw == 0
BackgroundExpression["Schwarzschild", "KG"]
kg // PortExpression["Schwarzschild"]
```

| Operation | Meaning |
| --- | --- |
| `PortExpression[tag, expr]` | Transport an arbitrary source expression to a background |
| `BackgroundExpression[tag, "KG"]` | Retrieve the copied formula without specialization |
| `UseExpression[tag, "KG"]` | Retrieve it with active background rules |
| `ApplyRules[tag, expr]` | Apply rules without transporting |
| `expr // ApplyRules` | Infer the unique owning background |

Use `BackgroundExpression[tag, section, key]` or the qualified key form `{section,key}` when the same lookup key occurs in different collections. Native xTensor operations remain the mathematical engine.

### Physical limits local to one study

```wl
AddRules["Schwarzschild", {m -> 0}];
UseExpression["Schwarzschild", "KG"]
ShowRules["Schwarzschild"]
ClearRules["Schwarzschild"];
```

This does not assign a global value to `m` or change the Minkowski equation. Named rule groups let you switch specializations:

```wl
SetRuleGroup["Schwarzschild", "Massless", {m -> 0}];
ActivateRuleGroups["Schwarzschild", {"Massless"}];
ShowRuleGroups["Schwarzschild", "Status"]
DeactivateRuleGroups["Schwarzschild", {"Massless"}];
```

Rules use Mathematica's first-match replacement semantics. Active groups appear in the requested order, followed by independent rules. Editing/removing a group refreshes the effective rules; `ReplaceRules` and `ClearRules` reset active selection. `RemoveRules` uses one-based positions. `SetFlatRules[tag]` is an explicit abstract flat-curvature specialization, not a calculation or verification of a metric.

Do not transport an expression already owned by a different background as if it were the source. Start with the original abstract formula instead. Calculations involving mixed managed owners are rejected; an explicit tag does not override foreign ownership. If simplification removes all owned symbols, use an explicit tag.

## 6. Charts, metric and field components

### Primary chart and metric

```wl
DefineChart["Minkowski", {t[],x[],y[],z[]}];
MetricInBasis[gM, DiagonalMatrix[{-1,1,1,1]]];
```

`DefineChart` creates actual coordinate scalar heads, a native chart and readable aliases such as `tM[]` and `chartM`. `CoordinatesOf[tag]` returns scalar heads; `Through[CoordinatesOf[tag][]]` returns the scalar expressions.

For Schwarzschild, specify the exterior domain explicitly:

```wl
DefineChart["Schwarzschild", {t[],r[],theta[],varphi[]}];
DefConstantSymbol[Mbh];
fSchw = 1 - 2 Mbh/rSchw[];

MetricInBasis[gSchw,
  DiagonalMatrix[{-fSchw,1/fSchw,rSchw[]^2,rSchw[]^2 Sin[thetaSchw[]]^2}],
  Assumptions -> Mbh > 0 && rSchw[] > 2 Mbh && 0 < thetaSchw[] < Pi
];
```

The short native `MetricInBasis` form infers the primary chart. The managed alternative is `SetCMetricSystem[tag, matrix, opts]`. The explicit native signed-primary-basis form is also supported within the captured input contract (section 11). The authoritative managed matrix is covariant; contravariant input is inverted. Use `BackgroundValue[tag,"MetricMatrix"]` or `MetricMatrixOf[tag]` to retrieve it.

Supply explicit coordinate expressions and parameters, not unresolved tensor heads. Evaluate a scalar profile first if it is to enter the metric; that value is a snapshot, not a live metric-field dependency. Geometry uses the stated assumption domain, not silently changing ambient `$Assumptions`.

### Scalar, vector and tensor inputs

```wl
DefScalarFunction[v];
ComponentValue[phiM[], v[tM[],xM[],yM[],zM[]]];
kgM // ToComponents
```

For a previously registered and copied covector `AM`:

```wl
AllComponentValues[AM[-aM], {1,2,3,4}];
AM[aM] // ToComponents
```

The input array follows chart order and the variance of the supplied indices. Raising and lowering use the metric via xCoba. Fixed-rank tensors use arrays with one axis per slot, and native symmetries apply.

For programmatic assignment, the equivalent managed forms include:

```wl
SetFieldComponents["Minkowski", phi,
  Function[{tt,xx,yy,zz}, v[tt,xx,yy,zz]]];
SetFieldComponents["Minkowski", A, {1,2,3,4}, IndexPositions -> {-1}];
```

`IndexPositions` uses +1 for upper and -1 for lower indices; the default follows the source declaration. A pure Function receives the primary coordinate scalars. The owned-expression overload infers variance and perturbation order. One authoritative input configuration is maintained per field/order. Unknown sparse components remain symbolic, not zero.

## 7. Calculate and inspect components

```wl
kgM // ToComponents
ToComponents["Minkowski", kg]
RicciScalar[CDSchw][] // ToComponents
Kretschmann[CDSchw][] // ToComponents
```

The first two calls illustrate implicit and explicit selection of a background. `ToComponents` ports source expressions when necessary, applies active specialization rules by default, and uses native xCoba to evaluate components. It does not impose field equations or automatically solve for profiles.

| Option | Purpose |
| --- | --- |
| `FreeIndices -> {a,-b,...}` | Specify ordered array axes (use the actual relevant indices) |
| `Components -> {{0,0},...}` | Select zero-based coordinate tuples |
| `Output -> "Array"` | Default scalar/array result |
| `Output -> "CTensor"` | Native xCoba tensor snapshot; complete resolved positive-rank zero-weight tensor only |
| `OutputChart -> "Cylindrical"` | Express components in a registered output chart |
| `StrictComponents -> True` | Fail when unresolved tensor components or derivatives remain |
| `ApplySpecialization -> False` | Do not apply active background rules |
| `Assumptions -> domain` | Explicit managed calculation domain |
| `Simplification`, `CVSimplify` | Result and native geometry simplification controls |

For a copied rank-two expression `EabSchw` from the full Workflow:

```wl
EabSchw // ToComponents // MatrixForm
EabSchw // ToComponents[FreeIndices -> {-aSchw,-bSchw},
                        Components -> {{0,0}}]
EabSchw // ToComponents[Output -> "CTensor"]
```

The selected result is a list of requested components. A CTensor is a snapshot, not a live link to the original field. Native unary `ToCTensor` is also available for uniquely owned managed expressions within this scope.

### Curvature and checks

Use native `MetricCompute[gSchw, {"Ricci", "Einstein"}]` or `ComputeGeometry["Schwarzschild", {"Ricci","Einstein"}]` to prepare selected geometry. Compatible native geometry is reused; there is no universal speedup claim. `ForceCompute -> True` requests fresh managed geometry computation. `ComputeOnSet` in `SetCMetricSystem` selects the geometry targets to prepare at metric assignment; the default is `{"Metric"}` (including the inverse and determinant). `CheckBackground[tag]` checks structure, metric properties and assigned inputs; optional `Checks` include metric compatibility and contracted Bianchi tests. Passed, Failed and Inconclusive are diagnostics, not proofs that the model solves its physical equations.

The managed geometry domain is established at metric assignment. An explicit different `Assumptions` domain in `ComputeGeometry` or `ToComponents` invalidates affected derived values; Automatic uses the declared domain. Native captured primary-chart geometry computations bind the active domain locally. Unknowns, mutable custom simplifiers and arbitrary external cache edits remain outside the guarantee.

## 8. Profiles and additional charts

A different physical ansatz on the same geometry does not require a new background. Save and switch managed field inputs:

```wl
RegisterProfile["Minkowski", "General"];
RegisterProfile["Minkowski", "Radial", phi,
  Function[{tt,xx,yy,zz}, xx^2 + yy^2]];
ActivateProfile["Minkowski", "Radial"];
phiM[] // ToComponents
kgM // ToComponents
ShowProfiles["Minkowski"]
ActivateProfile["Minkowski", "General"];
```

A profile captures or overlays field inputs; unspecified fields/orders and the metric remain unchanged. Repeated explicit registrations under one profile add or replace the selected entries. Removing a stored profile does not remove current field values. Managed saved results are invalidated when mathematical inputs change.

### Same geometry, different coordinates

```wl
DefineChart["Minkowski", "Cylindrical", {t[],r[],theta[],z[]},
  Function[{tt,rr,th,zz}, {tt,rr Cos[th],rr Sin[th],zz}]
];
gM[-aM,-bM] // ToComponents[OutputChart -> "Cylindrical"] // MatrixForm
```

The map gives **primary coordinates as functions of secondary coordinates**. xPlorer registers a native basis change, transforms tensor slots and substitutes the coordinate map. Arbitrary native CTensor basis changes do not necessarily perform scalar-coordinate substitution. The researcher is responsible for a locally invertible chart domain. An identically singular Jacobian is rejected.

An additional chart is not another physical background. Managed inputs remain in the primary chart; secondary charts are output choices. Primary promotion, independent secondary deletion and managed secondary input synchronization are not supported. Use a new background or recreate the chart family when appropriate.

## 9. Metric perturbations

Before creating the background, define and register the native xPert metric perturbation:

```wl
DefMetricPerturbation[g,h,eps];
RegisterTheory["Field", h];
```

Create a new background from that registry, or use `AddField[tag,h]` for a supported existing-background extension. The ordinary Workflow contains a complete example with the copied perturbations `hM` and `hFLRW`.

```wl
(* From the Workflow, after assigning the geometry and perturbation inputs: *)
dGM = Einstein[CDM][aM,-bM] // PerturbOn[1];
dGM // ToComponents[FreeIndices -> {aM,-bM}]
gM[aM,bM] // PerturbOn[2, PerturbationForm -> "TaylorCoefficient"]
```

Use native `AllComponentValues[hM[LI[1],-aM,-bM], matrix]` with the supplied perturbation matrix, or `SetFieldComponents` with `PerturbationOrderLabel -> n`. The default `PerturbOn[n]` gives the nth variation, not the Taylor coefficient; `PerturbationForm -> "TaylorCoefficient"` divides by n!. The operation delegates to xPert and supports abstract or component output. To request a named output chart directly, use `PerturbOn[n, Output -> "Components", OutputChart -> name]`. Unknown higher-order inputs are not automatically zero.

## 10. Independent affine connections

The primary derivative is the metric's Levi-Civita derivative. An independent native tangent-bundle connection can also be registered before background creation:

```wl
DefCovD[DD[-a], {}, Torsion -> True, SymbolOfCovD -> {"|","D"}];
RegisterTheory["Connection", "Affine", DD];
CreateBackground["AffineStudy", SymbolSuffix -> "Aff"];
AffineAff[-aAff][phiAff[]]
Riemann[AffineAff][-aAff,-bAff,-cAff,dAff]
```

For an existing background, `AddConnection[tag,"Affine",DD]` copies the registered source derivative. One representation of a source connection per background avoids ambiguous transport.

After defining the primary chart and metric, give the connection independent coefficients, or a difference tensor relative to the primary derivative:

```wl
SetConnectionComponents["AffineStudy", "Affine", coefficients];
(* Alternative input representation: *)
SetConnectionComponents["AffineStudy", "Affine", difference,
  ReferenceConnection -> "Primary"];
ConnectionMatrixOf["AffineStudy", "Affine"]
CheckConnection["AffineStudy", "Affine"]
```

Here the supplied arrays are in order {upper output, lower derivative, lower input}. `ReferenceConnection -> "Coordinates"` is the default. `ConnectionMatrixOf` with `OutputChart` transforms affine coefficients including the inhomogeneous term, not as an ordinary rank-three tensor. A pure Function can supply coefficient arrays.

Prefer native expressions such as `Christoffel[AffineAff,CDAff]` or `Riemann[AffineAff]`. `ConnectionOf`, `ConnectionsOf`, `ConnectionDifference` and `BackgroundObject[tag,key,connection]` provide managed lookups. Nonmetric derivatives do not automatically have metric-contracted Ricci scalar, Einstein or Weyl tensors. Declared zero torsion, flatness or metric compatibility must be verifiable before assignment; unsupported or undecidable candidates fail rather than silently accepting inconsistent data. `CheckConnection` reports residuals without assuming Levi-Civita identities. See API Examples section 12 for a full worked input.

## 11. Native xCoba interoperability

The managed layer works with native objects, not a duplicate tensor algebra or numerical tensor cache. Prefer ordinary xAct operations and use xPlorer for background ownership, transport, supported component inputs and lifecycle.

| Native operation | Managed scope |
| --- | --- |
| `MetricInBasis` | Short managed form or supported literal signed primary-basis matrices/lists, with native replacement enabled; covariant or contravariant |
| `MetricCompute` | Managed shorthand and supported native primary-chart requests |
| `ComponentValue` | Scalar, recorded primary-chart component assignments; sparse positive-rank inputs in a single declared variance per field/order |
| `AllComponentValues` | Supported complete primary-chart arrays, including LI orders |
| `ToValues`, component queries | Supported lazy field variance and primary geometry reads |
| `HeldComponentValue` | Supported literal owned primary-chart field/metric writes and field/geometry reads in Rule state |
| `DeleteTensorValues` | Supported full field removal or exact authoritative group deletion |
| `SetBasisChange` | Native pairs outside managed primary/secondary pair ownership; use `DefineChart` for managed pairs |

Use actual owned heads and basis indices. For held operations, use `With` to insert resolved symbols before native HoldFirst evaluation if needed. Native sparse assignments and component removal retain unknown slots symbolically; a complete array replacement can change the authoritative variance. Direct raw cache edits, unsupported secondary or external-basis assignments, arbitrary nonliteral held input and derivative-only edits are not guaranteed to be recorded. Managed replay restores declared inputs and may discard untracked native edits.

Native `RuleToSet` / `SetToRule` remain available for native workflows. Restore Rule state before managed computation, input editing, reconstruction or deletion. Read-only round trips have bounded validation; no automatic conversion or general Set-state synchronization is promised.

External native charts, bases and custom objects are allowed where xAct supports them, but are not automatically part of the managed recipe. Direct `UndefChart` / `UndefBasis` on managed charts and replacement of a registered managed basis pair are guarded. Use managed lifecycle commands. Native external dependents can block deletion.

## 12. Inspect, modify and recover a study

### Inspection is read-only

```wl
ShowBackground[]
ShowBackground["Schwarzschild"]
ShowBackground["Schwarzschild", "Fields"]
ShowBackground["Schwarzschild", "Geometry"]
BackgroundValue["Schwarzschild", "MetricMatrix"]
BackgroundObject["Schwarzschild", "phi"]
```

`ShowBackground` and `ShowTheory` display scientific summaries. They do not compute tensors or specialize equations. Use `BackgroundValue` and `TheoryValue` for programmatic data; use `BackgroundObject` for actual native heads. Inspection distinguishes declared, sparse and missing inputs, and summarizes large arrays. Tracked computed geometry is metadata, not a fresh validation of all native caches.

### Modifying a study

| Task | API |
| --- | --- |
| Add one registered field | `AddField[tag,A]` |
| Add a connection | `AddConnection[tag,key,DD]` |
| Change metric or field inputs | `MetricInBasis`, `ComponentValue`, `AllComponentValues` or managed setters |
| Clear one field's values | `ClearFieldComponents[tag,field]` |
| Discard derived geometry and restore declared inputs | `ClearComputedValues[tag]` |
| Save/retrieve optional managed work | `SaveResult[tag,key,value]`, `ResultOf[tag,key]` |

Adding a field preserves the existing study and does not import new formulas. Managed changes invalidate affected derived geometry/field values; managed saved results are conservatively invalidated for mathematical changes to their background. Ordinary Mathematica variables are not automatically updated. Presentation-only changes preserve managed mathematical results. Compatible native values may be reused; this is not a general kernel dependency tracker.

### Delete and reconstruct

```wl
recipe = ReconstructionData["Minkowski"];
DeletionPlan["Minkowski"]
(* Proceed only if there are no external blockers: *)
DeleteBackground["Minkowski"];
RecreateBackground["Minkowski", recipe];
```

A reconstruction recipe captures managed declarations, inputs, rules and presentation, not caches, arbitrary user definitions or notebook variables. The source xAct definitions must still exist. Recreated objects have fresh identities; refresh manually stored aliases. Reconstruction is not general kernel undo.

| Operation | Effect |
| --- | --- |
| `UnregisterTheory[section,key]` | Remove registration, not native source object |
| `ClearTheory[]` | Reset current registry; existing snapshots survive |
| `DeletionPlan[tag,key]` | Preview blockers and order |
| `DeleteBackgroundObject[tag,key]` | Undefine a selected owned object or family |
| `DeleteBackground[tag]` | Undefine the entire owned background |
| `ClearBackgrounds[]` | Attempt to remove all owned backgrounds |

`Cascade -> True` permits tracked dependents **within** the selected study; it does not authorize removal of external objects. Deleting the chart family clears chart-dependent inputs; deleting the metric family may leave an abstract study without metric geometry. Partial failures require inspection; no arbitrary transactional rollback is promised.

Save and restore the current source registry separately:

```wl
savedRegistry = TheorySnapshot[];
ClearTheory[];
RegisterTheory[savedRegistry];
```

This restores registrations while source definitions remain alive; it is not reconstruction of undefined source tensors.

## 13. Presentation and export

Presentation is optional and never replaces mathematical identity. By default output uses native xAct notation and background object labels are disabled.

```wl
SetXPlorerPreferences[ShowObjectLabels -> True, PartialStyle -> "Fraction"];
SetPresentation["Schwarzschild", "phi" -> "\[Psi]", "Metric" -> "q",
  "CovD" -> {"|", "D"}];
SetNotation["Schwarzschild", CovariantStyle -> "Prefix"];
kgSchw // PrettyExp
```

The connection marker pair is {postfix separator, prefix symbol}. `SetPresentation[tag,key,PrintAs -> label]` changes one inherited object label; several keys can be supplied as rules. Automatic restores the inherited label. At background creation, `Presentation -> <|key -> label|>` overrides inherited labels, and `PrintAs` selects the metric label. The source and other backgrounds remain unchanged.

| Setting | Meaning |
| --- | --- |
| `SymbolSuffix` | Typed symbol suffix; choose during creation |
| `BackgroundLabel` | Short visual ownership label; defaults to suffix |
| `ShowObjectLabels` | Toggle ownership marks on tensors, derivatives and coordinates |
| `ShowBackgroundLabel` | Separate whole-expression caption |
| `PartialStyle` | Native, MultiIndex, Fraction, Partial, Comma or Prime (one argument) |
| `CovariantStyle` | Native, Prefix or Postfix |

Session preferences supply defaults; background, chart, individual object and explicit view settings override them as applicable. `SetXPlorerPreferences` replaces its previous preference association, so include all settings you want to retain; `SetXPlorerPreferences[]` clears session defaults. Automatic removes a local override. Shared constants, abstract indices and numbers do not get invented ownership labels.

```wl
SetNotation["Schwarzschild", ShowObjectLabels -> False];
SetNotation["Schwarzschild", ShowObjectLabels -> Automatic];
kgSchw // PrettyExp[CovariantStyle -> "Postfix"]
ExpressionText[kgSchw, "TeX"]
ExpressionText["Schwarzschild", "KG", "TeX"]
```

`PrettyExp` is an interpreted view; `Normal` returns the original expression and the interpreted boxes preserve it. Previously stored views can retain resolved display settings. `ExpressionText` supports mathematical views and documented text formats (InputForm replay code, TeX, TexAct). Use TexAct for specialist tensor typesetting; native TeX may retain Mathematica-style arguments or array-like indices. A pure number has no inferred background identity; use `PrettyExp[tag, expr, ShowBackgroundLabel -> True]` for an explicit caption.

Automatic notebook presentation uses `$PrePrint`. When xPlorer installs its hook, it preserves the current session printer. xPlorer's mathematical views (including explicit `PrettyExp` views) take precedence; if no xPlorer view is needed, the preserved printer handles the original output. Association values, including theory-sector records, are rendered independently without changing their keys or stored expressions. Assigning a new `$PrePrint` after loading xPlorer replaces its automatic hook, as usual in Wolfram Language. A subsequent `SetXPlorerPreferences` or `SetNotation` call reinstalls xPlorer's hook and preserves the new printer as its fallback.

## 14. Supported scope and validation

| Area | Public beta scope |
| --- | --- |
| Geometry | One real zero-weight metric and its Levi-Civita derivative per registered source, integer dimension at least 2 |
| Bundles | One real tangent bundle; scalar, vector and fixed-rank tensors with supported native symmetry/metadata |
| Coordinates | Primary managed chart and registered additional output charts |
| Perturbations | Native metric perturbation, LI orders and xPert |
| Connections | Supported independent tangent-bundle derivatives with/without torsion and curvature |
| External data | Native xAct remains available, but arbitrary external basis/cache changes and custom definitions are not cloned or replayed |
| Outside scope | General spinors, arbitrary extra bundles, density fields, graded/projected/orthogonal definitions, extended derivatives, automatic equation solvers |

The researcher is responsible for physical assumptions, domains, regularity, boundary conditions and checking that solutions satisfy the intended equations. Managed unknown components are not set to zero. A background is not a complete serialized Mathematica session. Native xAct can support mathematical objects and operations outside this managed scope.

The frozen scientific source was validated on Wolfram Language 15.0.1 Linux with xAct 1.3.0 / xCoba 0.8.6 and a portable permutation backend in the harness: 182/182 focused checks, 153/153 selected Workflow input cells (37/37 checks), and 419/419 selected API Examples input cells (109/109 checks, 33/33 stages). Some interoperability uses version-specific native internals. Mathematica 13.0+ is the declared paclet minimum, not a claim of exhaustive version compatibility. Desktop rendering, copy/paste and TeX are not certified by headless checks. The compact examples in this guide are adapted from the validated notebooks; they are not a separate regression suite.

## 15. API by task

This index groups the public entry points by research task. Use Mathematica's `?FunctionName` for the installed usage message and `Options[FunctionName]` for the available options.

| Task | Entry points |
| --- | --- |
| Register and inspect | `RegisterTheory`, `ShowTheory`, `ShowTheoryKeys`, `TheoryValue`, `TheorySector`, `TheorySnapshot`, `UnregisterTheory`, `ClearTheory` |
| Background creation and extension | `CreateBackground`, `AddField`, `AddConnection`, `BackgroundObject`, `BackgroundIndices` |
| Transport and formal specialization | `PortExpression`, `BackgroundExpression`, `UseExpression`, `ApplyRules`, `AddRules`, `ReplaceRules`, `RemoveRules`, `ClearRules`, `ShowRules`, `SetFlatRules` |
| Named rule groups | `SetRuleGroup`, `ShowRuleGroups`, `ActivateRuleGroups`, `DeactivateRuleGroups`, `RemoveRuleGroup` |
| Charts and component input | `DefineChart`, `ChartOf`, `CoordinatesOf`, `BasisOf`, `SetCMetricSystem`, `MetricMatrixOf`, `SetFieldComponents` |
| Components and geometry | `ToComponents`, `ToBasisOf`, `ToValuesOf`, `ComputeGeometry`, `CheckBackground` |
| Geometry lookup helpers | `RicciOf`, `RicciScalarOf`, `EinsteinOf`, `RiemannOf`, `WeylOf`, `ChristoffelOf` |
| Field profiles and perturbations | `RegisterProfile`, `ActivateProfile`, `ShowProfiles`, `RemoveProfile`, `PerturbOn` |
| Independent connections | `ConnectionOf`, `ConnectionsOf`, `ConnectionDifference`, `TorsionOf`, `SetConnectionComponents`, `ConnectionMatrixOf`, `CheckConnection` |
| Inspection and managed results | `ShowBackground`, `BackgroundValue`, `SaveResult`, `ResultOf` |
| Lifecycle | `ClearFieldComponents`, `ClearComputedValues`, `DeletionPlan`, `DeleteBackgroundObject`, `DeleteBackground`, `ClearBackgrounds`, `ReconstructionData`, `RecreateBackground` |
| Presentation | `SetXPlorerPreferences`, `SetPresentation`, `PresentationOf`, `SetNotation`, `PrettyExp`, `ExpressionText` |
| Version information | `AboutXPlorer[]`, `$XPlorerVersion` |

For reproducible feedback, see [GitHub Issues](https://github.com/physedu/xPlorer/issues). Include package versions, operating system, a minimal example in a fresh kernel and expected versus actual output.
