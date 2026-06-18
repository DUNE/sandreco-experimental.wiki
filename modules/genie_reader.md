
# Module: `genie_reader`

<B> type: `ufw::data::complex_tag`, `ufw::data::unique_tag`, `ufw::data::context_tag` </B>

## Overview
The `genie_reader` module reads GENIE neutrino interaction data from a specified source and prepares it for further processing in the simulation and event reconstruction pipeline.

```mermaid
---
config:
  layout: dagre
---
flowchart LR

    genie_reader["sand::genie_reader<br/>→ uri: file.edep.root"]

    classDef localsNode stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode stroke:#818cf8,fill:#eef2ff

    class genie_reader localsNode
    
```

## JSON Configuration
 - `uri`: file path to the input energy deposit data (e.g., `file.edep.root`) which hosts GENIE neutrino interaction information as well.

 ```json
  "contexts": {
    ...
    "locals": {
      "sand::genie_reader": {
        "uri": "file.edep.root"
      },
      ...
    }
  }
```

## References & Examples
 - test/900_fake_reco_test.json

