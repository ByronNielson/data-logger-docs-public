# Data Logger — Communications Optimization and Time Synchronization Plan

**Document version:** 1.5.1  
**Date:** 2026-12-21 (CST)  
**Scope:** Current roadmap, implementation boundaries and acceptance order.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy, revision 2 (2026-12-23); source history and internal qualification records are maintained separately. See the [public index](README.md).

**Current scheduled operation:** See the reviewed [System Design](System-Design.md) supplement for Node 0.1.32 / Bridge 0.1.50. Its slot-only radio behavior supersedes earlier awake/opt-in statements in this historical optimization plan.

## Updated optimization and synchronization plan

The accepted awake scheduled architecture, application ACK retirement and retained-node RTC buffering remain in force. Node 0 durable SD transfer reduces volatile retention risk and removes full retention allocation from PSRAM; bounded local staging still risks loss on total power interruption. Maintain UTC sample identity, existing storage format, matching ACK semantics and radio grants while recovering connectivity.

Bridge ordinary recovery now coordinates HTTPS worker with Wi-Fi events/scans, bounded STA-only cycling and AP/HTTP/ESP-NOW lifecycle. Reconnect attempts use last successful configured profile then alternate; fresh NTP callback is required after connection. No automatic processor restart or watchdog modification. Hostname telemetry is carried in existing authenticated website jobs and does not add a new radio wake or changing scheduled Node contact behavior. Source: bridge COMM_RECOVERY.md, SAMPLING.md, LOCAL_WEB.md. See Bridge local access qualification (internal engineering reference).

The new populated Node's RTC ground trace fault was repaired; subsequent user-reported website samples demonstrate a working awake path. Avoid attributing its earlier synchronization failure to RF scheduling or I2C software. Exact clock offset/round-trip distributions, multi-node slot guards, stale leases after reconnect, 24–48 h recovery, power-loss and autonomous sleep/current measurements remain gates. Prior measured communication benchmarks are not results for the newly merged baseline.

Next work in order: collect current node and bridge i/s/t baselines with multiple enabled streams; compare schedule/timestamps, buffer accounting and storage retries across planned upload and network outages; exercise primary/secondary/direct AP and real client HTTP/mDNS; validate browser graph/installer separately; qualify autonomous sleep and battery draw; only then reassess deferred mesh and last-resort recovery changes under separate authorization.

## Architecture and design decisions

Use integrated ESP-NOW for Node/Bridge and authenticated HTTPS for Bridge/website. Implemented coordinated improvements: reuse TLS connection when available, combined polls and bounded multi-stream blocks with independent per-block durable ACK, incremental graph retrieval, grouped storage/radio operations, RTC primary storage and coarse clock synchronization. Preserve actual sample identity across gaps/retries; clock reference and schedule grants are different from durable ACK. Default 30 min upload independent of sensor sample rate. The Node operates awake unless serial opt-in sleep eligibility is met. No routine extra radio wake for clock sync.

## Deferred engineering choices

Requirements retain scheduled forwarding and alternate configured paths/selective windows, concurrently supported Continuous Mode, direct-only asynchronous alarm (no relay), 30–40 node test cluster and optional higher-energy relays. No claim of demonstrated mesh routing/40-node performance or multi-hop asynchronous control. Evaluate energy, missing slots, delivery, retry recovery, configuration effort and relay bottleneck before selecting alternatives. Automatic processor restart is deferred pending separate approval; no watchdog changes. Prior measured throughput and proposals are versioned in predecessor; do not use them as baseline claims for current deployment.

## Verification references

[System Design](System-Design.md) contains scheduled communication timing, RTC synchronization and buffer design. Grade physical and clock reliability separately from source and operator-reported sample delivery.

## Revision and evidence

This revision consolidates current procedures and source-confirmed information. Historical results remain in the internal version history with their original versions and evidence; no new functional test was executed.
