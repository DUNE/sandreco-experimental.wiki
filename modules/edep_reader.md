
# Module: `edep_reader`

<B> type: `ufw::data::complex_tag`, `ufw::data::unique_tag`, `ufw::data::context_tag` </B>

## Overview
The `edep_reader` module reads energy deposit data from a specified source and prepares it for further processing in the simulation and event reconstruction pipeline.

```mermaid
---
config:
  layout: dagre
---
flowchart LR

    edep_reader["sand::edep_reader<br/>→ uri: file.edep.root"]

    subgraph globals["globals"]
        rootTgeoManager["sand::root_tgeomanager<br/>→ geometry: file.edep.root"]
    end
    
    rootTgeoManager -.->edep_reader 

    classDef localsNode stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode stroke:#818cf8,fill:#eef2ff

    class edepReader localsNode
    class rootTgeoManager globalsNode
    
```

## JSON Configuration
 - `uri`: file path to the input energy deposit data (e.g., `file.edep.root`)

 ```json
  "contexts": {
    ...
    "locals": {
      "sand::edep_reader": {
        "uri": "file.edep.root"
      },
      ...
    }
  }
```

## References & Examples
 - test/900_fake_reco_test.json
 - and many others

