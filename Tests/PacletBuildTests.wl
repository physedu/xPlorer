(* Run with Get[.../Tests/PacletBuildTests.wl]. No xAct or installed paclet required.
   Exercise error paths and a real archive/install round trip. *)
Module[{builder=FileNameJoin[{DirectoryName[DirectoryName[$InputFileName]],"Tools","BuildPaclet.wl"}],
 temp,source,tools,copy,required,missingSource,incompleteSource,blockedOutput,validBuild,
 archive,archiveExists,install,found,uninstall,checks},
 temp=CreateDirectory[];
 tools=CreateDirectory[FileNameJoin[{temp,"Tools"}]];
 copy=CopyFile[builder,FileNameJoin[{tools,"BuildPaclet.wl"}]];
 missingSource=Get[copy];
 source=CreateDirectory[FileNameJoin[{temp,"Paclet"}]];
 Export[FileNameJoin[{source,"PacletInfo.wl"}],"(* Test fixture *)","Text"];
 incompleteSource=Get[copy];
 required={"xPlorer.wl","Kernel/init.m","Kernel/init.wl","LICENSE","CITATION.cff"};
 CreateDirectory[FileNameJoin[{source,"Kernel"}]];
 Scan[Export[FileNameJoin[{source,#}],"(* Test fixture *)","Text"]&,required];
 Export[FileNameJoin[{temp,"build"}],"Not a directory","Text"];
 blockedOutput=Get[copy];
 DeleteFile[FileNameJoin[{temp,"build"}]];
 Export[FileNameJoin[{source,"PacletInfo.wl"}],
  "PacletObject[<|\"Name\"->\"xPlorerBuildTest\",\"Version\"->\"0.0.1\",
  \"WolframVersion\"->\"13.0+\",\"Extensions\"->{{\"Kernel\",\"Root\"->\"Kernel\",
  \"Context\"->{\"xPlorerBuildTest`\"}}}|>]","Text"];
 validBuild=Get[copy];
 archive=If[MatchQ[validBuild,Success["PacletBuild",_Association]],validBuild["PacletArchive"],$Failed];
 archiveExists=StringQ[archive]&&FileType[archive]===File;
 install=If[archiveExists,Quiet@Check[PacletInstall[archive],$Failed],$Failed];
 found=Quiet@Check[PacletFind["xPlorerBuildTest"],{}];
 uninstall=If[MatchQ[install,_PacletObject],Quiet@Check[PacletUninstall["xPlorerBuildTest"],$Failed],$Failed];
 checks=<|
  "Missing source returns Failure"->MatchQ[missingSource,Failure["MissingPacletFiles",_Association]],
  "Incomplete source returns Failure"->MatchQ[incompleteSource,Failure["MissingPacletFiles",_Association]],
  "Missing file list"->(FailureQ[incompleteSource]&&Sort[incompleteSource["MissingFiles"]]===Sort[required]),
  "Output file is not a directory"->MatchQ[blockedOutput,Failure["PacletOutput",_Association]],
  "Valid source builds a paclet"->MatchQ[validBuild,Success["PacletBuild",_Association]],
  "Build method is reported"->MemberQ[{"System`CreatePacletArchive","CreateArchive"},If[FailureQ[validBuild],None,validBuild["Method"]]],
  "Archive exists"->archiveExists,
  "PacletInstall accepts archive"->MatchQ[install,_PacletObject],
  "Installed paclet is discoverable"->AnyTrue[found,Function[p,p["Name"]==="xPlorerBuildTest"]],
  "Paclet uninstalls cleanly"->(uninstall===Null)
 |>;
 If[StringQ[archive]&&FileExistsQ[archive],Quiet@DeleteFile[archive]];
 DeleteDirectory[temp,DeleteContents->True];
 <|"Total"->Length[checks],"Passed"->Count[Values[checks],True],
  "Failures"->Keys@Select[checks,#=!=True&],"Checks"->checks|>
]