# SANDRECO Experimental

## Development Enviroment

**Quick Start**
- [Windows + Podman Desktop](Quick-Start-(Windows---Podman-Desktop))
- *(Add other environments here — e.g., Linux, macOS, Docker, etc.)*

## SANDRECO Modules 
- *(Module 1 – description)*
- *(Module 2 – description)*
- *(Add more modules as needed)*

## SANDRECO Development plan

This section shows how the system architecture evolves from a minimal
prototype to the full SANDRECO system, adding modules, and data flows. 

### SANDRECO v1.0 - tagged version

This is the first tagged version of sandreco-experimental ([v1.0.0](https://baltig.infn.it/dune/sandreco-experimental/-/tree/v1.0.0?ref_type=tags)). The `fake_reco` module copies MC truth into a CAF `StandardRecord` reco object, filling just the SAND variables.

![Screenshot_2026-04-01_alle_09.19.08](uploads/2882aeba65f03f7d2f5d252d2af3c8ca/Screenshot_2026-04-01_alle_09.19.08.png){width=900 height=507}

### SANDRECO v1.1

Here, the `fake_reco` module is split into two different modules: one for copying MC truth and one for the reco, which is still a "fake" reconstruction. In this way, only the reco module will be updated following the development of the reconstruction algorithms.

![Screenshot_2026-04-01_alle_09.21.49](uploads/069a54802c84f4e699f0e427e0f36672/Screenshot_2026-04-01_alle_09.21.49.png){width=900 height=507}

### SANDRECO v1.2

In this version, the `fast_reco` module is implemented, where a smearing is applied to the reconstructed common quantities (i.e. `SRInteraction`, `SRRecoParticle`).

![Screenshot_2026-04-01_alle_09.25.07](uploads/b343015032f80d73b6aa2e4c1326eca5/Screenshot_2026-04-01_alle_09.25.07.png){width=900 height=507}

### SANDRECO v2.0

The reconstruction module is split into three separate modules, one per subdetector.

![Screenshot_2026-04-01_alle_09.26.23](uploads/9747f310f6834efe68c7d4f33b253733/Screenshot_2026-04-01_alle_09.26.23.png){width=900 height=507} 

**Block Diagrams**

- Minimal System
- [Full Architecture](Diagram-Block-%E2%80%90-Full-Architecture)
