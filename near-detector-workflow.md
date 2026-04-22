---
title: Near Detector workflow
---
## System Architecture

SANDRECO is integrated into the **Near Detector Sim/Reco workflow**.


```mermaid

flowchart LR


EDEPSIM["edep-sim"] --> EDEPFILE[("edep-sim<br>file")]
GDML[(GDML)]
EDEPFILE --> SANDRECO["SANDRECO"]
GDML --> SANDRECO
GDML[(GDML)] --> EDEPSIM 
SANDRECO --> ANA_OBJ[("analysis<br>objects")]
ANA_OBJ --> CAFMAKER["ND CAF Maker"]
CAFMAKER --> CAFFILE[("CAF<br>files")]

REP_DUNEANAOBJ["<a href=https://github.com/DUNE/duneanaobj>duneanaobj<br>data model</a>"]
REP_DUNEANAOBJ --> SANDRECO
REP_DUNEANAOBJ --> CAFMAKER
%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:transparent,stroke:transparent;
classDef noBox fill:none,stroke:none,color:black;

class REP_DUNEANAOBJ noBox

```

You can find a description of the data fields filled at present [here](src/processes/fake_reco/fields.md).
