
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
  TGEOM[ROOT TGeoM]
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