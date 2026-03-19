
```mermaid

flowchart LR

%% INTERFACE FILES

subgraph INPUT["I/O"]
  %% direction TB
  EDEPFILE[("edep-sim<br>file")]
  GDML[(GDML)]
end

%% MODULES

subgraph SANDSIM["SAND SIM"]
  %% direction TB
  EDEPREADER[edep-reader]
  TGEOM[ROOT<br>TGeoM]
  GEOINFO[geoinfo]

  TRK_DGTZER[tracker<br>digitizer]
  CALO_DGTZER[calorimeter<br>digitizer]

  OPTSIM[optical<br>simulation]

  LAR_DGTZER[grain<br>digitizer]
end


subgraph OUTPUT["I/O"]
  %% direction TB
  CALO_DGT[("ecal<br>digits")]
  TRK_DGT[("tracker<br>digits")]
  LAR_DGT[("grain<br>digits<br>(images)")]
end


%% LINKS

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
```

________________________________________________________________________________________________

```mermaid

flowchart LR

%% INTERFACE FILES

subgraph INPUT["I/O"]
  %% direction TB
  CALO_DGT[("ecal<br>digits")]
  TRK_DGT[("tracker<br>digits")]
  LAR_DGT[("grain<br>digits<br>(images)")]
end

%% MODULES

subgraph SANDRECO["SAND RECO"]
  %% direction TB
  SPILL_SL1[SPILL<br>SLICER]
  SPILL_SL2[SPILL<br>SLICER]
  SPILL_SL3[SPILL<br>SLICER]
  TRK_RECO[tracker<br>reco]
  CALO_RECO[calorimeter<br>reco]
  LAR_RECO[grain<br>reco]

  MERGE[Combined<br>Analysis]
end

subgraph OUTPUT["I/O"]
  %% direction TB
  SANDOUT[("SANDRECO<br>output files<br>(TBD)")]
end

CALO_DGT --> SPILL_SL1
TRK_DGT --> SPILL_SL2
LAR_DGT --> SPILL_SL3

SPILL_SL1 --> CALO_RECO
SPILL_SL2 --> TRK_RECO
SPILL_SL3 --> LAR_RECO

CALO_RECO --> MERGE
TRK_RECO --> MERGE
LAR_RECO --> MERGE

MERGE --> SANDOUT

CALO_RECO --> SANDOUT
TRK_RECO --> SANDOUT
LAR_RECO --> SANDOUT

%% LINKS


```