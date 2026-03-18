```mermaid

flowchart LR

%% ---------------------
%% DEFINIZIONE STILI
%% ---------------------

%% Giallo con bordo rosso (come i box GENIE, DIGI, RECO COMB)
classDef yellowRed fill:#fff89a,stroke:#d00000,stroke-width:2px,color:#000;

%% Verde con bordo giallo (digitizers, reco steps)
classDef greenYellow fill:#b7ff9a,stroke:#ffd000,stroke-width:2px,color:#000;

%% Bordo tratteggiato rosso (per il flusso ND SIM/RECO)
classDef dashedRed stroke:#d00000,stroke-width:2px,stroke-dasharray: 5 5;

%% Grigino neutro per input/output
classDef io fill:#e8e8e8,stroke:#888,stroke-width:1px,color:#000;

%% ---------------------
%% GRAFICO
%% ---------------------

subgraph INPUTS[ ]
  direction TB
  MC[MC Truth]
  ED[Energy Deposits]
  GEO["SAND Geometry (GDML)"]
end

subgraph SIM["ND SIM / RECO"]
  direction TB
  GENIE[GENIE Reader]
  EDEP[EDEP Reader]
  ROOT[ROOT TGeoM]
  GEOINFO[Geo Info]
end

subgraph DIGI["Digitizers"]
  direction TB
  TRKDIGI[Tracker Digitizer]
  ECALDIGI[ECAL Digitizer]
  OPTIC[Optical Simulation]
  GRAINDIGI[Grain Digitizer]
end

subgraph SLICERS["Spill Slicers"]
  direction TB
  SPL1[Spill Slicer]
  SPL2[Spill Slicer]
end

subgraph RECO["Reconstruction"]
  direction TB
  TRKRECO[Tracker Reco]
  ECALRECO[ECAL Reco]
  GRAINRECO[Grain Reco]

  TRKINFO[Tracker Full Reco Info]
  ECALINFO[ECAL Full Reco Info]
  GRAININFO[Grain Full Reco Info]
end

subgraph COMBGRP["Combined Reco"]
  direction TB
  COMB[Combined Reco]
  TRKSTREAMER[Tracker Streamer]
  ECALSTREAMER[ECAL Streamer]
  CAFSTREAMER[CAF Streamer]
end

subgraph OUT["Output"]
  direction TB
  SANDOUT[sandreco output]
  CAFMAKER[CAF Maker]
  CAFFILES[CAF files]
end

%% ---------------------
%% CONNESSIONI
%% ---------------------

MC --> GENIE
ED --> EDEP
GEO --> ROOT
GEO --> GEOINFO

GENIE --> TRKDIGI
GENIE --> ECALDIGI

EDEP --> OPTIC
OPTIC --> GRAINDIGI

TRKDIGI --> SPL1
ECALDIGI --> SPL1
GRAINDIGI --> SPL2

SPL1 --> TRKRECO
SPL1 --> ECALRECO
SPL2 --> GRAINRECO

TRKRECO --> TRKINFO
ECALRECO --> ECALINFO
GRAINRECO --> GRAININFO

TRKINFO --> COMB
ECALINFO --> COMB
GRAININFO --> COMB

COMB --> TRKSTREAMER
COMB --> ECALSTREAMER
COMB --> CAFSTREAMER

CAFSTREAMER --> SANDOUT
SANDOUT --> CAFMAKER
CAFMAKER --> CAFFILES

%% ---------------------
%% ASSEGNAZIONE CLASSI COLORATE
%% ---------------------

%% Input/Output
class MC,ED,GEO,CAFFILES,SANDOUT,CAFMAKER io;

%% Giallo con bordo rosso
class GENIE,EDEP,ROOT,GEOINFO,COMB,TRKSTREAMER,ECALSTREAMER,CAFSTREAMER yellowRed;

%% Verde con bordo giallo (digitizers e reco)
class TRKDIGI,ECALDIGI,OPTIC,GRAINDIGI,SPL1,SPL2,TRKRECO,ECALRECO,GRAINRECO,TRKINFO,ECALINFO,GRAININFO greenYellow;

%% Bordi tratteggiati rossi lungo il flusso ND SIM / RECO
class GENIE,EDEP,ROOT,GEOINFO dashedRed;

```
