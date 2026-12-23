# Data Logger — Phase 5 Communications Diagnostics

**Document version:** 1.4.2  
**Date:** 2026-12-22 (CST)  
**Scope:** Diagnostic semantics and repeatable throughput procedure.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy; source history and internal qualification records are maintained separately. See the [public index](README.md).

## Current diagnostic semantics and procedures

| Board | Current commands | Meaning |
|---|---|---|
| Both | m / i / s / t / d / y | Menu, information, sampling/buffer summary, diagnostics, continuous debug toggle, time sync. |
| Bridge | h, v, a, n, w1/p1 (w/p aliases), w2/p2, x | Website pause/resume, list/assign nodes, name, two saved networks, SD test. |
| Bridge | u, k, j, o, r | Website API URL, local admin password recovery, protected AP password, hostname, Wi-Fi scan. |
| Node | r, z, f, b, q, l0/l1 | Radio channel, clear assignment, flush RTC to flash, warm restart, manual 5 s sleep, awake/opt-in autonomous mode. |

Bridge legacy sampling g, 0–9 and e controls have been retired. Do not use old menu listings as current instructions. Sensor configuration is through the website or available local controls; actual configured sensor intervals are distinct from bridge/node upload windows.

For Bridge Node 0, interpret local physical acquisition/PSRAM staging, SD append/retry/pending and website-ACK counters separately; remote SD records share durable journal prepare/acknowledgment. Do not add a staged record to both durable and volatile pending counts. Main-loop local commit is independent of HTTPS/radio. Capture i/s/t for both local and remote accounting.

From Bridge 0.1.42–0.1.44 log: per-network scan RSSI/channel/security, connection attempt/association/IP/disconnect event counts and reasons; event timestamps, queue drops and unmatched events; timeout streak/cycle errors, AP config and client count, listener start/stop/requests/response attempts; reset reason, uptime, internal heap/PSRAM free/minimum/largest and HTTPS worker stack low-water. UTC zero indicates unknown event time. Reason codes and listener counters alone don't prove failure cause or reachable HTTP. Track i/t before, during and after recovery and independently test IP/mDNS from connected clients. Hostname in authenticated website telemetry is independent of display name.

Use [Bridge commissioning](Bridge-Commissioning-Guide.md) and [Node commissioning](Node-Commissioning-Guide.md). The new RTC hardware ground-fault incident produced invalid clock/I2C access despite apparent AHT/BMP operation; after repair samples reached the website. Diagnose physical continuity/clock before treating missing samples as communications backlog. Earlier diagnostic benchmarks remain historical; no current target stress tests executed in this revision.

## Measurement definitions

Node: samples selected for physical recording (after acquisition and trigger filtering), successful RTC appends and flash spill/appends, failed appends, physical send attempts, enqueues, enqueue failures, retries of the same channel/timestamp, successful application ACK retirements, first attempt to retirement elapsed time, legacy Test send attempts/enqueues (removed in Node v0.1.27), ACK queue drops, rejected sensor configurations, radio setup time and flash append latency. Pending count and oldest pending UTC per stream. Enqueue success is not evidence of delivery. The application ACK timing includes retries, main-loop delays, bridge storage and node retirement, not just airtime. Boot radio setup is not deep-sleep wake time.

Bridge: physical receive/accepted/duplicate/rejected counts, application ACK enqueue outcomes, receive queue drops, legacy Test sequence gaps (removed in Bridge v0.1.45), SD append duration and results, per-stream pending counts/oldest timestamp, local staging and durable SD outcomes and website transaction counts. HTTPS timing is measured on the existing virtual connect path (DNS/TCP/TLS together), request-to-response-header time excluding measured connect, response body read and entire transaction. Poll and sample-batch durations are tracked separately. Batch sample counts include attempted retries; acknowledged counts are protocol ACK counts, not independently verified file persistence. Mean, latest and maximum timings in milliseconds. The latest completed 60-second ACK window is reported in samples per minute; boot/setup cumulative rates include idle time.

## Bench procedure

1. Build and flash both boards. Open serial monitors, verify i and s report the baseline versions, and ensure normal physical sampling and ACK remain functional. New firmware shall not transmit the retired Test stream.
2. Verify m/M, s/S, i/I, t/T, d/D, and bridge h/H, node r/R where safe. Confirm d enables logging, d disables it, and reset defaults to off. Do not reset node assignment unnecessarily. Check no password is printed.
3. With only node AHT temperature enabled, compare both boards' s and t snapshots 60-120 seconds apart. Verify humidity pending/last measurement does not grow from new acquisitions while disabled; allow pre-existing samples to drain. Capture oldest timestamps, physical send/ACK deltas, SD append success/failure, HTTPS connection and request timing, batch size, website ACK delta and backlog delta. Compare node production rate with bridge acceptance and website ACK rate. Verify the separate hosted Communications Test independently.
4. Close browser graph tabs, repeat same interval and configuration, and compare rates and transaction timings. Reopen graph and repeat. Observe whether the backlog drains, stays steady or grows.
5. With bridge disconnected, verify node backlog grows and subsequently drains; with website communications paused via h, verify bridge SD backlog grows and subsequently drains on resume. Capture data before/after; check actual website CSVs for omissions and duplicates.
6. Repeat with multiple channels and intended mixed production rates. Establish margin between production and acknowledged throughput before increasing rates or changing batching.

## Additional measures

Both boards expose i/s/t for clock, retention and accounting. Bridge: TLS connect/reuse, request/response bytes, combined poll/block attempts, rejection/defer, ACKed local and remote, last 60 s rates, PHP total/lock/CSV timing, SD operations and append latency, oldest per-stream time. Node: radio/batch/sample attempts, payload, ACK counts, MAC completion, retries, 60 s stored/retired rates, flash cursor/read/write operations and latency, RTC integrity/restore/occupancy/spill/direct retire, scheduled window first/last offsets, sleep software elapsed estimates. Browser diagnostics: history/delta points, bytes, retrieval/render timings. Do not equate enqueue with durable delivery, software elapsed time with measured battery energy, or two different observed timestamps with RF airtime.

## Revision and evidence

This revision consolidates current procedures and source-confirmed information. Historical results remain in the internal version history with their original versions and evidence; no new functional test was executed.
