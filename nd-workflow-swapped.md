```mermaid

%%{init: {
  "flowchart": {
    "nodeSpacing": 30,
    "rankSpacing": 25,
    "curve": "linear"
  },
  "themeVariables": {
    "fontSize": "20px"
  }
}}%%

%%---
%%config:
%%  layout: elk
%%---

flowchart LR

subgraph NDINPUT[" "]
  direction TB
    DK2NU[("neutrino<br>fluxes<br><small><i>DK2NU</i>")] 
    CSEC[("cross<br>sections<br><small><i>xml</i>")]
    GDML[(Geometry<br><small><i>GDML)] 
end

DK2NU --> GENIESTAGE["GENIE<br>STAGE"]
CSEC --> GENIESTAGE
GDML --> GENIESTAGE

GENIESTAGE --> 
GTRAC[("neutrino<br>interactions<br><small><i>GTRAC</i>")] 

SPILLBUILDER --> MAP[("Geant<br>primaries")] -->EDEPSIM["EDEP-SIM"]  
 
GDML -->EDEPSIM 
EDEPFILE4 --> DECOMPOSE --> EDEPFILE_BEAM

EDEPFILE_BEAM[("edep file<br><small><i>entry = nu int<br> + map")]

GTRAC --beam nu--> SPILLBUILDER["SPILL<br>BUILDER"]

ROCKFLOW[<small><i>same as<br>for beam ν] --rock nu--> SPILLBUILDER

EDEPFILE_CR[" "]  -.cosmic<br>rays.-> SPILLBUILDER

EDEPSIM --> EDEPFILE4
EDEPFILE4[("edep file<br><small><i>entry = spill")] --> SANDRECO["SANDRECO"]

SANDRECO --> ANA_OBJ[("analysis<br>objects")]

ANA_OBJ --> CAFMAKER["ND CAF<br>Maker"]
CAFMAKER --> CAFFILE[("CAF<br>files")]


EDEPFILE_BEAM -.[NDLAr workflow]...->CAFMAKER
EDEPFILE_BEAM -.[TMS workflow]...->CAFMAKER

%% GDML --> SANDRECO





%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:none,stroke:none;
classDef nullObj fill:none,stroke:none,width:1px,height:1px;

class ROCKFLOW,EDEPFILE_CR,REPO_DUNEANAOBJ,NDLAR,TMS noBox
class NDINPUT,SPILLINPUT nullObj

%% LINKS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

click GENIESTAGE "genie-stage"

%% HOW TO COMPACT %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% - chain multiple nodes in one line
%% - link nodes with invisible lines: --- or & 
%% - use subgraph
%% - use short text in nodes
%% - try other kernels, theme, ...

```
