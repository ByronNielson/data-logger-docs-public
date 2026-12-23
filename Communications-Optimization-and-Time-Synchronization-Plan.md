# Data Logger — Communications Optimization and Time Synchronization Plan

**Document version:** 1.5.1  
**Date:** 2026-12-21 (CST)  
**Scope:** Current roadmap, implementation boundaries and acceptance order.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy, revision 3 (2026-12-23), with reviewed static illustrations and current scheduling supplement where applicable. Original source version/date and baseline above are retained for the earlier text. See the [public index](README.md).

**Current scheduled operation:** See the reviewed [System Design](System-Design.md) supplement for Node 0.1.32 / Bridge 0.1.50. Its slot-only radio behavior supersedes earlier awake/opt-in statements in this historical optimization plan.

## Timing diagrams — current approved scheduled radio and UTC synchronization

These illustrations describe the Node 0.1.32 / Bridge 0.1.50 / Website 0.1.16 design. They supersede historical awake-control and lead/tail slot examples. They are design and planning diagrams, not instrument captures.

![Scheduled communication timing: 60-second update interval, two 30-second slots and two-second guards](Scheduled-Communication-Timing.png)

The update interval is the complete repeating transmission window. An assigned Node's nominal slot is its share of that window; the two-second edge guards bound normal transmission. Independent samples are taken when due, including outside that slot, without routine radio traffic. In ordinary operation a 30-minute update and five-minute sampling yield about six readings per enabled channel per cycle. With the default 30 s minimum and at most 32 equal slots, 30 minutes gives 56.25 s nominal and 52.25 s guarded capacity per slot. A 60-minute interval gives 112.5 s nominal and 108.5 s guarded. Assigned slots need not all be occupied.

![Guarded communication budget and logical session exchange, 30-record planning example](Scheduled-Session-Exchange.png)

The website estimates full-session capacity using preparation, inventory/transfer (including provisional retry allowance) and completion reserves. The diagram uses the 30-record stress-test-derived estimate, not measured strict-session timing. At 60 records the estimated 30.2 s session exceeds the 26 s guarded budget by 4.2 s. Compare reported actual preparation, data elapsed, total radio-awake time, maximum observed duration and last-ACK margin with the estimate; a positive estimate is not physical qualification. The matching end-of-configuration marker precedes clock/grant exchange; only matching durable ACKs retire retained records.

![Clock request and reply, turnaround subtraction and network round trip correction](Clock-Synchronization-Timing.png)

The Bridge supplies UTC from its disciplined clock; the Node measures monotonic elapsed time around its matched request/reply. Subtract Bridge turnaround and use half the remaining network round-trip delay to estimate UTC at receipt. Reject invalid or stale reference, nonce or unacceptable delay. The symmetric-delay approximation and integer-second RTC limit accuracy; measure actual offset, RTT distributions, boundary adherence, retries and radio current on target hardware.

## Updated optimization and synchronization plan

The earlier awake scheduled architecture (historical; superseded as described above), application ACK retirement and retained-node RTC buffering remain in force. Node 0 durable SD transfer reduces volatile retention risk and removes full retention allocation from PSRAM; bounded local staging still risks loss on total power interruption. Maintain UTC sample identity, existing storage format, matching ACK semantics and radio grants while recovering connectivity.

Bridge ordinary recovery now coordinates HTTPS worker with Wi-Fi events/scans, bounded STA-only cycling and AP/HTTP/ESP-NOW lifecycle. Reconnect attempts use last successful configured profile then alternate; fresh NTP callback is required after connection. No automatic processor restart or watchdog modification. Hostname telemetry is carried in existing authenticated website jobs and does not add a new radio wake or changing scheduled Node contact behavior. Source: bridge COMM_RECOVERY.md, SAMPLING.md, LOCAL_WEB.md. See Bridge local access qualification (internal engineering reference).

The new populated Node's RTC ground trace fault was repaired; subsequent user-reported website samples demonstrate a working awake path. Avoid attributing its earlier synchronization failure to RF scheduling or I2C software. Exact clock offset/round-trip distributions, multi-node slot guards, stale leases after reconnect, 24–48 h recovery, power-loss and autonomous sleep/current measurements remain gates. Prior measured communication benchmarks are not results for the newly merged baseline.

Next work in order: collect current node and bridge i/s/t baselines with multiple enabled streams; compare schedule/timestamps, buffer accounting and storage retries across planned upload and network outages; exercise primary/secondary/direct AP and real client HTTP/mDNS; validate browser graph/installer separately; qualify autonomous sleep and battery draw; only then reassess deferred mesh and last-resort recovery changes under separate authorization.

## Architecture and design decisions

Use integrated ESP-NOW for Node/Bridge and authenticated HTTPS for Bridge/website. Implemented coordinated improvements: reuse TLS connection when available, combined polls and bounded multi-stream blocks with independent per-block durable ACK, incremental graph retrieval, grouped storage/radio operations, RTC primary storage and coarse clock synchronization. Preserve actual sample identity across gaps/retries; clock reference and schedule grants are different from durable ACK. Default 30 min upload independent of sensor sample rate. Historically the Node operated awake unless serial opt-in sleep eligibility was met; the current strict scheduler instead defaults to autonomous CPU sleep when eligible and enforces guarded radio activity. No routine extra radio wake for clock sync.

## Deferred engineering choices

Requirements retain scheduled forwarding and alternate configured paths/selective windows, concurrently supported Continuous Mode, direct-only asynchronous alarm (no relay), 30–40 node test cluster and optional higher-energy relays. No claim of demonstrated mesh routing/40-node performance or multi-hop asynchronous control. Evaluate energy, missing slots, delivery, retry recovery, configuration effort and relay bottleneck before selecting alternatives. Automatic processor restart is deferred pending separate approval; no watchdog changes. Prior measured throughput and proposals are versioned in predecessor; do not use them as baseline claims for current deployment.

## Verification references

[System Design](System-Design.md) contains scheduled communication timing, RTC synchronization and buffer design. Grade physical and clock reliability separately from source and operator-reported sample delivery.

## Revision and evidence

This revision consolidates current procedures and source-confirmed information. Historical results remain in the internal version history with their original versions and evidence; no new functional test was executed.
