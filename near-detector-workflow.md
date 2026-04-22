---
title: Near Detector workflow
---
## System Architecture

SANDRECO is integrated into the **Near Detector Sim/Reco workflow**.

```mermaid
%%{init: {
  "flowchart": {
    "nodeSpacing": 30,
    "rankSpacing": 25,
    "curve": "linear"
  },
  "themeVariables": {
    "fontSize": "25px"
  }
}}%%

%%---
%%config:
%%  layout: elk
%%---

flowchart LR

subgraph NDINPUT[" "]
  direction TB
    DK2NU[("ν fluxes<br><small><i>DK2NU</i>")] 
    CSEC[("cross<br>sections<br><small><i>xml</i>")]
    GDML[(geometry<br><small><i>GDML)] 
end

GENIESTAGE["GENIE<br>STAGE"]
GTRAC[("ν int<br><small><i>GTRAC</i>")] 
EDEPSIM["EDEP-SIM"]  

DK2NU --> GENIESTAGE
CSEC --> GENIESTAGE
GDML --> GENIESTAGE

GENIESTAGE --> 
GTRAC -->EDEPSIM

GDML -->EDEPSIM 
EDEPSIM --> EDEPFILE_BEAM

subgraph SPILLINPUT[" "]
  EDEPFILE_BEAM[("edep file<br><small><i>entry: ν int")]
  EDEPFILE_ROCK[(<small><i>same workflow<br>as for beam ν)]
  EDEPFILE_CR[(" ")]
end

EDEPFILE_BEAM --beam ν--> SPILLBUILDER["SPILL<br>BUILDER"]
EDEPFILE_ROCK --rock ν--> SPILLBUILDER
EDEPFILE_CR[" "]  -.cosmic<br>rays.-> SPILLBUILDER

SPILLBUILDER --> EDEPFILE4

subgraph SPILL_OUT[" "]
  EDEPFILE4[("edep file<br><small><i>entry: spill")] --> SANDRECO["SANDRECO"]

  SANDRECO --> ANA_OBJ[("analysis<br>objects")]
  NDLAR[NDLAr workflow]
  TMS[TMS workflow]
  
end

SPILLBUILDER -..->NDLAR -..->CAFMAKER
  SPILLBUILDER -..->TMS -..->CAFMAKER

ANA_OBJ --> CAFMAKER["ND CAF<br>Maker"]
CAFMAKER --> CAFFILE[("CAF<br>files")]


%% GDML --> SANDRECO

%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:none,stroke:none;
classDef nullObj fill:none,stroke:none,width:1px,height:1px;

class EDEPFILE_ROCK,EDEPFILE_CR,REPO_DUNEANAOBJ,NDLAR,TMS noBox
class NDINPUT,SPILLINPUT,SPILL_OUT, nullObj

%% LINKS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

click GENIESTAGE "genie-stage"

%% HOW TO COMPACT %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% - chain multiple nodes in one line
%% - link nodes with invisible lines: --- or & 
%% - use subgraph
%% - use short text in nodes
%% - try other kernels, theme, ...


```

<!-- You can find a description of the data fields filled at present [here](src/processes/fake_reco/fields.md). -->


## GENIE Stage

```mermaid

flowchart LR

subgraph NDINPUT[" "]
  %%direction TB
    DK2NU[("neutrino<br>fluxes<br><small><i>DK2NU</i>")] 
    CSEC[("cross<br>sections<br><small><i>XML</i>")]
    GDML[(Geometry<br><small><i>GDML)] 
end

subgraph GENIESTAGE[GENIE STAGE]
  %%direction LR
    GENIE["GENIE"] -->
    GHEP[("neutrino<br>interactions<br><small><i>GHEP</i>")] --> 
    GHEP2GTRAC["GHEP<br>2<br>GTRAC"] 
end

GTRAC[("neutrino<br>interactions<br><small><i>GTRAC</i>")]

DK2NU --> GENIE
CSEC --> GENIE
GDML --> GENIE
GHEP2GTRAC --> GTRAC 

%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:none,stroke:none;
classDef nullObj fill:none,stroke:none,width:1px,height:1px;

class EDEPFILE_CR noBox
class NDINPUT nullObj
```

## SPILL BUILDER

```mermaid
flowchart LR

subgraph SPILL_IN[" "]
  EDEPFILE_BEAM[("edep file<br><small><i>entry = nu int")]
  EDEPFILE_ROCK[("edep file<br><small><i>entry = nu int")]
  EDEPFILE_CR[" "]
end

subgraph SPILLBUILDER["SPILL BUILDER"]
  direction LR

  RUNHADD_BEAM["run-hadd"] --> EDEPFILE2_BEAM[("edep<br>file")]
  RUNHADD_ROCK["run-hadd"] --> EDEPFILE2_ROCK[("edep<br>file")]
  RUNHADD_CR[" "]
 
  EDEPFILE2_BEAM --> SPILLBUILD["run-spill-build"]
  EDEPFILE2_ROCK --> SPILLBUILD["run-spill-build"]
  SPILLBUILD --> EDEPFILE3[("edep file<br><small><i>entry = nu int" <br> + map nu int to spill)]
  EDEPFILE3 --> CONVERT["run-convert2edepsim-spill-format"]
end

subgraph SPILL_OUT[" "]
  EDEPFILE4[("edep file<br><small><i>entry = spill")] 
  NDLAR[" "]
  TMS[" "]
end

EDEPFILE_BEAM --beam nu--> RUNHADD_BEAM
EDEPFILE_ROCK --rock nu--> RUNHADD_ROCK
EDEPFILE_CR -.cosmic rays.- RUNHADD_CR -..-> SPILLBUILD

CONVERT --> EDEPFILE4

EDEPFILE3 -.NDLAr workflow.->NDLAR 
EDEPFILE3 -.TMS workflow.->TMS 

%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:none,stroke:none;
classDef nullObj fill:none,stroke:none,width:1px,height:1px;

class EDEPFILE_CR noBox
class SPILL_IN,SPILL_OUT,RUNHADD_CR,NDLAR,TMS nullObj

```
