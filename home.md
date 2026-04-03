# SANDRECO

**SANDRECO** performs event simulation and reconstruction for the **SAND detector** within the DUNE Near Detector complex. 
It is built on a modular framework ([`ufw`](https://baltig.infn.it/dune/ufw)) and is designed to be developed and deployed within a containerized environment ([`sand-ci`](https://baltig.infn.it/dune/sand-ci)), using `json`-based configuration files to define processing workflows.

The main output of a production job is an analysis-level `.root` file, consistent with the DUNE [CAF](https://github.com/DUNE/duneanaobj) format and containing only the SAND-specific portion of the full CAF. 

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

SANDRECO features a modular architecture designed for maximum flexibility and scalability. A  **generic workflow**  is illustrated in the figure below.


```mermaid

flowchart LR

subgraph INPUT[" "]
  EDEPFILE[("edep-sim<br>file")]
  GDML[(GDML)]
end

subgraph OUTPUT[" "]
  CALO_DGT[("ecal<br>digits")]
  TRK_DGT[("tracker<br>digits")]
  LAR_DGT[("grain<br>digits<br>(images)")]
end

subgraph SANDSIM["Simulation"]
  %% direction TB
  EDEPREADER[edep-reader]
  TGEOM[ROOT<br>TGeoM]
  GEOINFO[geoinfo]

  TRK_DGTZER[tracker<br>digitizer]
  CALO_DGTZER[calorimeter<br>digitizer]

  OPTSIM[optical<br>simulation]

  LAR_DGTZER[grain<br>digitizer]
end

%% I/O OUTPUT %%%%%%%%%%%%%%%%%%%%%%%%%
  TRK_DGT[("tracker<br>digits")]
  LAR_DGT[("grain<br>digits")]

%% LINKS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

EDEPFILE --> EDEPREADER
EDEPFILE --> TGEOM
GDML --> GEOINFO

GEOINFO --> OPTSIM
EDEPREADER --> OPTSIM
TGEOM --> OPTSIM
OPTSIM --photons--> LAR_DGTZER

EDEPREADER --> TRK_DGTZER
EDEPREADER --> CALO_DGTZER

CALO_DGTZER --> CALO_DGT
TRK_DGTZER --> TRK_DGT
LAR_DGTZER --> LAR_DGT

%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classDef noBox fill:transparent,stroke:transparent;
classDef noBox fill:none,stroke:none,color:black;

class INPUT,OUTPUT noBox

```

________________________________________________________________________________________________

```mermaid

flowchart LR

%% INTERFACE FILES

subgraph INPUT[" "]
  %% direction TB
  CALO_DGT[("ecal<br>digits")]
  TRK_DGT[("tracker<br>digits")]
  LAR_DGT[("grain<br>digits")]
end

subgraph SANDRECO["Reconstruction"]
  %% direction TB
  SPILL_SL1[SPILL<br>SLICER]
  SPILL_SL2[SPILL<br>SLICER]
  SPILL_SL3[SPILL<br>SLICER]
  TRK_RECO[tracker<br>reco]
  CALO_RECO[calorimeter<br>reco]
  LAR_RECO[grain<br>reco]

  COMB_ANA[Combined<br>Analysis]
end

subgraph OUTPUT[" "]
  direction LR
  ANA_OBJ[("analysis<br>objects")]
  %% CAL_OBJ[("calibration<br>objects")]
  ANY_OBJ[("other<br>objects")]
end

subgraph CAF[" "]
  CAFMAKER[ ]
end

%% LINKS

CALO_DGT --> SPILL_SL1
TRK_DGT --> SPILL_SL2
LAR_DGT --> SPILL_SL3

SPILL_SL1 --> CALO_RECO
SPILL_SL2 --> TRK_RECO
SPILL_SL3 --> LAR_RECO

CALO_RECO --> COMB_ANA
TRK_RECO --> COMB_ANA
LAR_RECO --> COMB_ANA

COMB_ANA --> ANA_OBJ

CALO_RECO --> ANA_OBJ
TRK_RECO --> ANY_OBJ
TRK_RECO --> ANA_OBJ
LAR_RECO --> ANA_OBJ

ANA_OBJ --caf--> CAFMAKER

%% STYLES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

style CAFMAKER stroke:none

%% Stile per far sembrare il nodo una linea
%% style LINE fill:none,stroke:#000,width:2px,height:300px

%% classDef noBox fill:transparent,stroke:transparent;
classDef noBox fill:none,stroke:none,color:black;
classDef nullObj fill:none,stroke:none,width:1px,height:1px;

class INPUT,OUTPUT noBox
class CAFMAKER,CAF nullObj


```

For a detailed technical description, please refer to the [SANDRECO Development Plan](development-plan).

## SANDRECO Modules 
- *(Module 1 – description)*
- *(Module 2 – description)*
- *(Add more modules as needed)*


## Quick Start

**Set up the Development Enviroment**
- [Windows + Podman Desktop](Quick-Start-(Windows---Podman-Desktop))
- *(Add other environments here — e.g., Linux, macOS, Docker, etc.)*

