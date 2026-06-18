
# Module: `root_tgeomanager`

<B> type: `ufw::data::complex_tag`, `ufw::data::unique_tag`, `ufw::data::global_tag` </B>

## Overview
The `root_tgeomanager` module manages the ROOT geometry data.

```mermaid
---
config:
  layout: dagre
---
flowchart LR

    rootTgeoManager["sand::root_tgeomanager<br/>→ geometry: file.edep.root"]

    classDef localsNode stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode stroke:#818cf8,fill:#eef2ff

    class rootTgeoManager globalsNode
    
```

## JSON Configuration
 - `uri`: file path to the input energy deposit data (e.g., `file.edep.root`) which hosts geometry information as well.

 ```json
  "globals": {
    "sand::root_tgeomanager": {
      "geometry": "file.edep.root"
    }
  }
```

## References & Examples
 - test/900_fake_reco_test.json
 - and many others
