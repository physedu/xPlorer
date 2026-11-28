(* Prefer the system paclet archiver, but retain a Java-independent fallback.
   The Paclet directory is already the complete distributable tree. *)
Module[{build},
 build[] := Module[
  {root=DirectoryName[DirectoryName[$InputFileName]],source,out,archive,archiveMethod,
   required,missing,metadata,fallbackName,temp,verification,extracted,infoFiles,
   pacletRoot,mismatch,finalArchive},
  source=FileNameJoin[{root,"Paclet"}];
  out=FileNameJoin[{root,"build"}];
  required={"PacletInfo.wl","xPlorer.wl","Kernel/init.m","Kernel/init.wl","LICENSE","CITATION.cff"};
  missing=Select[required,FileType[FileNameJoin[{source,#}]]=!=File&];
  If[missing=!={},
   Return[Failure["MissingPacletFiles",<|"Path"->source,"MissingFiles"->missing,
    "MessageTemplate"->"The Paclet source directory is incomplete."|>]]];
  If[FileExistsQ[out]&&!DirectoryQ[out],Return[Failure["PacletOutput",<|"Path"->out|>]]];
  If[!DirectoryQ[out],CreateDirectory[out]];
  If[!DirectoryQ[out],Return[Failure["PacletOutput",<|"Path"->out|>]]];

  archive=Quiet@Check[System`CreatePacletArchive[source,out],$Failed];
  archiveMethod="System`CreatePacletArchive";
  temp=None;
  If[!StringQ[archive]||FileType[archive]=!=File,
   metadata=Quiet@Check[Get[FileNameJoin[{source,"PacletInfo.wl"}]],$Failed];
   If[!MatchQ[metadata,_PacletObject],
    Return[Failure["PacletMetadata",<|"Path"->FileNameJoin[{source,"PacletInfo.wl"}],
     "MessageTemplate"->"Could not read paclet metadata for the fallback archive."|>]]];
   fallbackName=metadata["Name"]<>"-"<>metadata["Version"]<>".paclet";
   temp=CreateDirectory[];
   archive=Quiet@Check[CreateArchive[source,FileNameJoin[{temp,fallbackName}]],$Failed];
   archiveMethod="CreateArchive";
  ];

  If[!StringQ[archive]||FileType[archive]=!=File,
   If[DirectoryQ[temp],DeleteDirectory[temp,DeleteContents->True]];
   Return[Failure["PacletArchive",<|"MessageTemplate"->
    "Neither the system paclet archiver nor CreateArchive produced an archive.",
    "ArchiveResult"->archive,"ArchiveMethod"->archiveMethod|>]]];

  verification=CreateDirectory[];
  extracted=Quiet@Check[ExtractArchive[archive,verification],$Failed];
  If[extracted===$Failed,
   DeleteDirectory[verification,DeleteContents->True];
   If[DirectoryQ[temp],DeleteDirectory[temp,DeleteContents->True]];
   Return[Failure["PacletArchiveVerification",<|"Archive"->archive,
    "MessageTemplate"->"The generated paclet archive could not be extracted."|>]]];
  infoFiles=FileNames["PacletInfo.wl",verification,Infinity];
  If[Length[infoFiles]=!=1,
   DeleteDirectory[verification,DeleteContents->True];
   If[DirectoryQ[temp],DeleteDirectory[temp,DeleteContents->True]];
   Return[Failure["PacletArchiveLayout",<|"Archive"->archive,
    "MessageTemplate"->"Expected exactly one PacletInfo.wl in the archive."|>]]];
  pacletRoot=DirectoryName[First[infoFiles]];
  mismatch=Select[required,Function[file,
    !FileExistsQ[FileNameJoin[{pacletRoot,file}]]||
     FileHash[FileNameJoin[{pacletRoot,file}],"SHA256"]=!=
      FileHash[FileNameJoin[{source,file}],"SHA256"]]];
  DeleteDirectory[verification,DeleteContents->True];
  If[mismatch=!={},
   If[DirectoryQ[temp],DeleteDirectory[temp,DeleteContents->True]];
   Return[Failure["PacletArchiveMismatch",<|"Files"->mismatch,
    "MessageTemplate"->"The archive does not match the current Paclet source tree."|>]]];

  If[archiveMethod==="CreateArchive",
   finalArchive=FileNameJoin[{out,fallbackName}];
   If[FileExistsQ[finalArchive],DeleteFile[finalArchive]];
   archive=Quiet@Check[CopyFile[archive,finalArchive],$Failed];
   DeleteDirectory[temp,DeleteContents->True];
  ];
  If[!StringQ[archive]||FileType[archive]=!=File,
   Return[Failure["PacletArchiveCopy",<|"MessageTemplate"->
    "The verified archive could not be copied to the build directory."|>]]];
  Success["PacletBuild",<|"PacletArchive"->archive,"Method"->archiveMethod,
   "VerifiedFiles"->required|>]
 ];
 build[]
]