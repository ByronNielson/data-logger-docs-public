# KIP Data Logger — Public Documentation

**Public documentation edition:** 2026-12-23 (revision 3)

KIP Data Logger acquires sensor measurements from a powered Bridge and remote Nodes, retains data during outages, and displays historical measurements in a web browser.

These documents are reviewed public copies of the approved engineering documentation. Each retains its source document version, date and applicable software baseline. Installation-specific information and internal engineering records are not included. Version-specific features and verification limitations remain important: check the actual installed versions before following a procedure. This edition represents the approved Website refactor source baseline (Node 0.1.30, Bridge 0.1.48, Website 0.1.11); some sections describe earlier versions. System Design includes a reviewed scheduled-communications and RTC supplement for Node 0.1.32, Bridge 0.1.50 and Website 0.1.15. The requirements register now includes all 132 requirements with status notes assessed against approved Node 0.1.32, Bridge 0.1.50 and Website 0.1.16 source. System Design, User Guide and the communications plan include static diagrams readable in the hosted viewer. The communications plan supplement covers the current strict schedule and clock exchange; historical source text retains its original version. Physical qualification is not implied.

## User and installation guides

- [User Guide](User-Guide.md) — operate the hosted site, configure sensors and view recordings.
- [Hardware Guide](Hardware-Guide.md) — board wiring, prototype layouts and parts.
- [Bridge Commissioning Guide](Bridge-Commissioning-Guide.md) — configure a Bridge and verify its operation.
- [Node Commissioning Guide](Node-Commissioning-Guide.md) — configure a remote Node and verify sample delivery.

## Technical reference

- [Requirements](Requirements.md) — intended functions, implementation status and remaining work.
- [System Design](System-Design.md) — system architecture, acquisition, communications and timing diagrams, RTC buffering, clock synchronization and storage.
- [Sensor Capability Catalog](Sensor-Capability-Catalog.md) — supported sensors and candidate technologies.
- [Communications Optimization and Time Synchronization](Communications-Optimization-and-Time-Synchronization-Plan.md) — slot timing, session budgets and clock synchronization diagrams.

## Enclosure and drawings

- [Configurable Project Box Design](Data-Logger-Project-Box-Design.md)
- [OpenSCAD model](Data-Logger-Project-Box.scad) and [default geometry](Data-Logger-Project-Box-Default-Geometry.svg)
- [Node protoboard layout](hardware/Node-Protoboard-Layout.webp)
- [Optional microSD protoboard layout](hardware/Optional-MicroSD-Protoboard-Layout.webp)

## Publication

The public repository is a reviewed publication set, not the authoritative engineering development repository. Corrections originate in the engineering documentation and are reviewed before publication. The approved public publication branch is `main`; `updates` contains proposed revisions. Public branch contents, including proposals, are visible to anyone. Website documentation should load only the approved public branch.
