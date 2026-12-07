assert["texact-not-loaded-on-startup",MemberQ[$Packages,"xAct`TexAct`"],False];
CreateBackground["ViewCase"];
scalarFunctionHeads=DefineScalarFunctions[{testScalarA,testScalarB}];
assert["scalar-function-batch-result",scalarFunctionHeads,{testScalarA,testScalarB}];
assert["scalar-function-batch-defined",xAct`xTensor`ScalarFunctionQ /@ scalarFunctionHeads,{True,True}];
assert["scalar-function-batch-idempotent",DefineScalarFunctions[testScalarA,testScalarB],{testScalarA,testScalarB}];
scalarFunctionExpression=testScalarA[u,v];
assert["scalar-function-arguments-roundtrip",
  ToExpression[MakeBoxes[scalarFunctionExpression,StandardForm],StandardForm],scalarFunctionExpression];
assert["scalar-function-arguments-visible",
  StringContainsQ[ToString[scalarFunctionExpression,StandardForm],"u"] &&
  StringContainsQ[ToString[scalarFunctionExpression,StandardForm],"v"],True];
assert["scalar-function-empty-list",FailureQ[DefineScalarFunctions[{}]],True];
DefScalarFunction[psi];
viewEx=Derivative[1,2][psi][u,v]+Derivative[2][Sin][u];
(* Sin evaluates; the multivariable derivative still exercises the formatter. *)
viewEx=Derivative[1,2][psi][u,v];
Do[
 view=PrettyExp["ViewCase",viewEx,PartialStyle->style];
 assert["view-original-"<>style,Normal[view],viewEx];
 assert["view-copy-"<>style,With[{vv=view},ToExpression[MakeBoxes[vv,StandardForm],StandardForm,HoldComplete]],With[{ee=viewEx},HoldComplete[ee]]];
,{style,{"Native","MultiIndex","Fraction","Partial","Prime"}}];
viewCD=PortExpression["ViewCase",CD[-a][A[-b]]];
Do[
 view=PrettyExp["ViewCase",viewCD,CovariantStyle->style];
 assert["covariant-view-"<>style,Normal[view],viewCD];
 assert["covariant-copy-"<>style,With[{vv=view},ToExpression[MakeBoxes[vv,StandardForm],StandardForm,HoldComplete]],With[{ee=viewCD},HoldComplete[ee]]];
 assert["covariant-boxes-"<>style,With[{vv=view},MatchQ[MakeBoxes[vv,StandardForm],_InterpretationBox]],True];
,{style,{"Prefix","Postfix"}}];
assert["notation-invalid",FailureQ[SetNotation["ViewCase",<|"PartialStyle"->"bad"|>]],True];
SetNotation["ViewCase",<|"PartialStyle"->"Fraction"|>];
assert["notation-call-override",Normal[PrettyExp["ViewCase",viewEx,PartialStyle->"Native"]],viewEx];
assert["pretty-postfix",Normal[viewCD // PrettyExp],viewCD];
assert["pretty-tag-postfix",Normal[viewCD // PrettyExp["ViewCase"]],viewCD];
assert["pretty-options-postfix",Normal[viewEx // PrettyExp[PartialStyle->"Comma"]],viewEx];
assert["pretty-options-direct",Normal[PrettyExp[viewEx,PartialStyle->"Fraction"]],viewEx];
assert["pretty-invalid-tag",FailureQ[viewCD // PrettyExp["UnknownViewCase"]],True];
assert["pretty-invalid-option",FailureQ[viewCD // PrettyExp[PartialStyle->"Bad"]],True];
assert["pretty-auto-owner",With[{vv=viewCD // PrettyExp[ShowBackgroundLabel->True]},!FreeQ[MakeBoxes[vv,StandardForm],"ViewCase"]],True];
assert["pretty-no-owner-label",With[{vv=viewEx // PrettyExp[ShowBackgroundLabel->True]},FreeQ[MakeBoxes[vv,StandardForm],"None"]],True];
assert["basis-missing-guard",FailureQ[ToBasisOf["ViewCase",viewCD]],True];
viewMath=-3 Derivative[1,0][psi][u,v]^2/(u (u-2 v))+2 Derivative[0,1][psi][u,v]-v^2 psi[u,v];
Do[
 view=viewMath // PrettyExp[PartialStyle->style];
 assert["arithmetic-normal-"<>style,Normal[view],viewMath];
 assert["arithmetic-copy-"<>style,With[{vv=view},ToExpression[MakeBoxes[vv,StandardForm],StandardForm,HoldComplete]],With[{ee=viewMath},HoldComplete[ee]]];
 ,{style,{"Fraction","Partial","Comma","MultiIndex","Prime"}}];
viewTeX=ExpressionText[viewMath==0 // PrettyExp[PartialStyle->"Fraction"],"TeX"];
assert["arithmetic-tex-clean",StringQ[viewTeX] && StringFreeQ[viewTeX,"xPlorer"|"notationAtom"|"=="] && StringContainsQ[viewTeX,"\\frac"],True];
assert["tex-failure",FailureQ[ExpressionText[Failure["Test",<||>],"TeX"]],True];
texExpression=texA+texB+texC+texD+texE+texF;
texPlain=ExpressionText[texExpression,"TexAct"];
If[StringQ[texPlain],
  assert["texact-lazy-load",MemberQ[$Packages,"xAct`TexAct`"],True];
  assert["texact-direct-expression",StringQ[texPlain],True];
  assert["texact-default-remains-unwrapped",StringFreeQ[texPlain,"\\begin{align}"],True];
  texBroken=ExpressionText[texExpression,"TexAct",
    TexBreakEvery->2,TexBreakCountBy->"Term",TexEquationLabel->"eq:xplorer"];
  assert["texact-linebreak-align",StringContainsQ[texBroken,"\\begin{align}"],True];
  assert["texact-linebreak-nonumber",StringContainsQ[texBroken,"\\nonumber"],True];
  assert["texact-linebreak-label",StringContainsQ[texBroken,"\\label{eq:xplorer}"],True];
  texTensorExpression=CD[-a][A[-b]]-CD[-b][A[-a]]+S[-a,-b]-g[-a,-b] phi[];
  texTensorBroken=ExpressionText[texTensorExpression==0,"TexAct",
    TexBreakEvery->2,TexBreakCountBy->"Term",TexEquationLabel->"eq:tensor"];
  assert["texact-indexed-equation-string",StringQ[texTensorBroken],True];
  assert["texact-indexed-equation-align",StringContainsQ[texTensorBroken,"\\begin{align}"],True];
  assert["texact-indexed-equation-label",StringContainsQ[texTensorBroken,"\\label{eq:tensor}"],True];
  assert["texact-indexed-equation-signs",
    StringContainsQ[texTensorBroken,"-"] && StringContainsQ[texTensorBroken,"+"],True];
  texCharacter=ExpressionText[texTensorExpression==0,"TexAct",
    TexBreakEvery->35,TexBreakCountBy->"Character"];
  assert["texact-character-breaking",StringQ[texCharacter] &&
    StringContainsQ[texCharacter,"\\begin{align}"],True];
  texLabeled=ExpressionText[texExpression,"TexAct",TexEquationLabel->"eq:plain"];
  assert["texact-label-only-equation",StringContainsQ[texLabeled,"\\begin{equation}"] &&
    StringContainsQ[texLabeled,"\\label{eq:plain}"],True];
  texBackground=ExpressionText["ViewCase","KG","TexAct",
    TexBreakEvery->2,TexBreakCountBy->"Term",TexEquationLabel->"eq:background"];
  assert["texact-background-expression",StringQ[texBackground],True];
  assert["texact-background-label",StringContainsQ[texBackground,"\\label{eq:background}"],True];
  assert["texact-invalid-frequency",FailureQ[ExpressionText[texExpression,"TexAct",TexBreakEvery->0]],True];
  assert["texact-invalid-count",FailureQ[ExpressionText[texExpression,"TexAct",
    TexBreakEvery->2,TexBreakCountBy->"Other"]],True];
  assert["texact-count-without-frequency",FailureQ[ExpressionText[texExpression,"TexAct",
    TexBreakCountBy->"Term"]],True];
  assert["texact-invalid-label",FailureQ[ExpressionText[texExpression,"TexAct",
    TexEquationLabel->"bad label"]],True];
  assert["texact-options-rejected-for-standard-tex",FailureQ[ExpressionText[texExpression,"TeX",
    TexBreakEvery->2]],True];
,
  assert["texact-optional-missing-failure",FailureQ[texPlain],True]
];

DeleteBackground["ViewCase"];

UndefScalarFunction[psi];
UndefScalarFunction[testScalarA];UndefScalarFunction[testScalarB];
