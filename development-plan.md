---
title: Development Plan
---
This section shows how the system architecture evolves from a minimal
prototype to the full SANDRECO system, adding modules, and data flows. 

# V1.0 - Functional Prototype (fake-reco) 

This is the first tagged version of sandreco-experimental ([v1.0.0](https://baltig.infn.it/dune/sandreco-experimental/-/tree/v1.0.0?ref_type=tags)). The `fake_reco` module copies MC truth into a CAF `StandardRecord` reco object, filling just the SAND variables.

![Screenshot_2026-04-01_alle_09.19.08](/dune/sandreco-experimental/-/wikis/uploads/2882aeba65f03f7d2f5d252d2af3c8ca/Screenshot_2026-04-01_alle_09.19.08.png){width="900" height="507"}

# V1.0.x - Functional Prototype (fake-reco + copy-truth) 

Here, the `fake_reco` module is split into two different modules: one for copying MC truth and one for the reco, which is still a "fake" reconstruction. In this way, only the reco module will be updated following the development of the reconstruction algorithms.

![Screenshot_2026-04-01_alle_09.21.49](/dune/sandreco-experimental/-/wikis/uploads/069a54802c84f4e699f0e427e0f36672/Screenshot_2026-04-01_alle_09.21.49.png){width="900" height="507"}

# V1.1 - Fast Reconstruction - full detector

In this version, the `fast_reco` module is implemented, where a smearing is applied to the reconstructed common quantities (i.e. `SRInteraction`, `SRRecoParticle`).

![Screenshot_2026-04-01_alle_09.25.07](/dune/sandreco-experimental/-/wikis/uploads/b343015032f80d73b6aa2e4c1326eca5/Screenshot_2026-04-01_alle_09.25.07.png){width="900" height="507"}

# V1.2 (2026 Q3) - Fast Reconstruction - Separated workflow for each subdetector

The reconstruction module is split into three separate modules, one per subdetector.

![Screenshot_2026-04-01_alle_09.26.23](/dune/sandreco-experimental/-/wikis/uploads/v1.2/v1.2.png){width="900" height="507"}

# V1.x (2026 Q4) - Fast Reconstruction - Combined analysis

The reconstruction module is split into three separate modules, one per subdetector.

![Screenshot_2026-04-01_alle_09.26.23](/dune/sandreco-experimental/-/wikis/uploads/9747f310f6834efe68c7d4f33b253733/Screenshot_2026-04-01_alle_09.26.23.png){width="900" height="507"}

# V2 (TBD) - Full Implementation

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