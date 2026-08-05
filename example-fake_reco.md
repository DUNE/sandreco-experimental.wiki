---
title: example fake_reco
---
```mermaid
---
config:
  layout: dagre
---

flowchart LR

    fake_reco["sand::fake_reco"]
    caf_streamer["sand::caf::caf_streamer<br/>→ tree: caftree<br/>→ uri: output.caf.root"]

    subgraph globals["globals"]
        rootTgeoManager["sand::root_tgeomanager<br/>→ geometry: file.edep.root"]
    end

    subgraph locals["locals (context-scoped)"]
        edepReader["sand::edep_reader<br/>→ uri: file.edep.root"]
        genieReader["sand::genie_reader<br/>→ uri: file.edep.root"]
    end

    subgraph prods["prods"]
        caf_wrapper["sand::caf::caf_wrapper"]
    end

    caf_wrapper --> caf_streamer
    fake_reco -->|output_caf| caf_wrapper
 
    edepReader -.-> fake_reco
    genieReader -.-> fake_reco
    rootTgeoManager -.-> edepReader

    classDef globalsNode stroke:#2dd4bf,fill:#f0fdfa
    classDef localsNode stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode stroke:#818cf8,fill:#eef2ff

    class rootTgeoManager globalsNode
    class edepReader,genieReader localsNode
    class fake_reco,caf_streamer processNode
    class caf_wrapper prodsNode
```

