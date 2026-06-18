
# Module: `fake_reco`

<B> type: `ufw::process` </B>

## Overview
The `fake_reco` module acts as a placeholder for the full simulation and event reconstruction pipeline. It processes simulated event data (such as energy deposits and generator-level information) and yields structured Common Analysis Format (CAF) data blocks for physics analysis.

```mermaid
---
config:
  layout: dagre
---
flowchart LR

    fake_reco["sand::fake_reco"]

    subgraph locals["locals (context-scoped)"]
        edepReader["sand::edep_reader<br/>→ uri: file.edep.root"]
        genieReader["sand::genie_reader<br/>→ uri: file.edep.root"]
    end

    subgraph prods["prods"]
        caf_wrapper["sand::caf::caf_wrapper"]
    end

    fake_reco -->|output_caf| caf_wrapper
 
    edepReader -.->fake_reco
    genieReader -.->fake_reco

    classDef globalsNode stroke:#2dd4bf,fill:#f0fdfa
    classDef localsNode stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode stroke:#818cf8,fill:#eef2ff

    class edepReader,genieReader localsNode
    class fake_reco processNode
    class rootTgeoManager globalsNode
    class caf_wrapper prodsNode
```



## JSON Configuration

none

```json
  "run": [
    {
      "sand::fake_reco": {},
      "reqs": {},
      "prods": {
        "output_caf": "produced_caf"
      },
      ...
    } ]
```

## References & Examples
 - test/900_fake_reco_test.json


