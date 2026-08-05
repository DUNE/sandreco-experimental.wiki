
# Module: `caf_streamer`

<B> type: `ufw::streamer` </B>

## Overview
Streamer for CAF (Common Analysis Format) ROOT files.


```mermaid
---
config:
  layout: dagre
---
flowchart LR

    caf_streamer["sand::caf::caf_streamer<br/>→ tree: caftree<br/>→ uri: output.caf.root"]

    subgraph write["write"]
        caf_wrapper["sand::caf::caf_wrapper"]
    end

    caf_wrapper --> caf_streamer
 
    classDef globalsNode stroke:#2dd4bf,fill:#f0fdfa
    classDef localsNode  stroke:#a78bfa,fill:#f5f3ff
    classDef processNode stroke:#fb923c,fill:#fff7ed
    classDef prodsNode   stroke:#4ade80,fill:#f0fdf4
    classDef reqsNode    stroke:#818cf8,fill:#eef2ff
 
    class caf_wrapper prodsNode
    class caf_streamer processNode
```



## JSON Configuration
 - `tree`: "cafTree"
 - `uri`: "output.caf.root",

```json
  "run": [
    {
      "sand::caf::caf_streamer": {
        "uri": "test/output.caf.root",
        "tree": "cafTree"
      },
      "write": ["produced_caf"]
    },
    ...
  ]
```

## References & Examples
 - test/900_fake_reco_test.json


