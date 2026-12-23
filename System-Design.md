# Data Logger and Control Node Mesh — System Design

**Document version:** 1.29.8  
**Date:** 2026-12-22 (CST)  
**Scope:** Current architecture, interfaces, implementation and design boundaries.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy, revision 2 (2026-12-23), including the reviewed current scheduled/RTC design supplement; source history and internal qualification records are maintained separately. See the [public index](README.md).

## Current scheduled communications and RTC design supplement

This reviewed public supplement covers Node 0.1.32 and Bridge 0.1.50,
with website v0.1.15. It supersedes earlier awake-control and fixed-record
descriptions below. The rest of this document retains the original reviewed
source revision; the supplement is derived from the approved system design
and consolidated clock/storage design. No field qualification is implied.

## Scheduled communication and sleep design

The following strict-session design supersedes prior awake control traffic, 15 s
minimum slot, pre-slot preparation and post-slot completion diagrams/acceptance
statements in this document. Older descriptions remain as historical context.
Normal assigned Nodes use independent RTC sample deadlines and Bridge-driven
radio session deadlines. The radio is shut down for sample-only wakes even if
the CPU must remain up for fast sampling (<5 s) or a saved bench sleep-disable
setting. Commissioning (unassigned or zero interval) stays explicitly awake; normal field settings are delivered only in the
assigned slot. No unscheduled hello, time requests, capability refresh, data or
commands. Bridge beacons remain broadcast continuously; an assigned Node with
a missing/stale schedule or invalid RTC can perform bounded receive-only
discovery to recover the schedule. Transmission requires a fresh current
guarded slot and physical data also needs clock and nonce-matched grant.
A short early receive-only wake may accommodate RTC rounding. A missed or
failed session retains unacknowledged records for the next scheduled contact.
No continuously awake radio fallback. Receiver power and actual RF boundaries
remain subject to target qualification. A commanded sleep-disable changes CPU
sleep only, not radio restrictions. Asynchronous alarms and scheduled relay
operation are not implemented by this change.

```text
Example: update interval = transmission window = 60 s; 2 equal slots
Bridge UTC offset  0       2                     28  30  32                    58  60
                   | guard |<-- guarded session -->| G | G |<-- guarded session -->| G |
                   |             Node 1               |             Node 2              |
Node 1 radio       | prep + sync/config/inventory + samples/ACK + OFF ...             |
Node 2 radio       | OFF..............................| prep + exchange + OFF ...    |
                   |<------------ slot 30 s -------->|<------------ slot 30 s ------>|
Each Node: sample-only wake(s) wherever independently due; radio stays OFF.
           Radio wakes at assigned nominal start; transmit/receive control and data
           in the guarded interval; shutdown as soon as initial backlog and
           command exchange finish, or at the guarded cutoff. No periodic hello.
```

At 30 min update, up to 32 equal slots of 56.25 s; at 60 min, 112.5 s each.
For period P seconds and minimum nominal slot M seconds, N = min(32, floor(P/M)),
with exact offsets floor(P*1000*(n-1)/N) and floor(P*1000*n/N) ms. Guard = 2 s per edge.
Nominal slot minimum defaults to 30 s (adjustable 30–3600 s, no greater than P).
All existing Node reservations must remain valid. A 30 s nominal slot supplies 26 s
guarded communication capacity. No separate transmission-window length or variable
slot widths in this release.

When the Node opens a session with hello, the Bridge attempts queued power
and sensor configurations, then sends a generation- and slot-matched end
marker. The Node synchronizes clock, obtains an explicit fresh grant, sends
capability/storage/inventory and readback, and drains its entry backlog.
A matching durable sample ACK alone retires records. Lost commands remain
pending on the website until authoritative readback; commands arriving after
the marker wait until a later session. Bridge command queues are volatile,
website desired-state persists and is retried. At slot cutoff, radio shuts
down even if incomplete; timing persists in RTC memory and appears at the next
contact. No hardware timing or power compliance is claimed until measured.

Full-session planning: guarded slot capacity minus estimated preparation,
transfer/inventory/retries and completion. Radio prep and completion planning
reserves are 10 s and 3 s. Transfer estimate is max of existing protocol-based
budget and (for nonzero sample count) 9 s and ceil(samples * 8600/30) ms, a
provisional conservative heuristic from a 30-record/8.6 s development stress
test, not measured strict-session throughput. 30 records: 9 s transfer, 22 s
full estimate, 4 s guarded margin in 30 s; 60 records: 17.2 s transfer, 30.2 s
full estimate, -4.2 s guarded margin; enlarge the minimum width or interval.
Actual previous session prep, data elapsed, radio-on total including shutdown,
max, last ACK to guarded end and nominal width minus actual radio duration
are displayed; the latter is not actual time remaining at shutdown.
Pending at last contact is a retained snapshot, not a live count. Before/after
and retired/retries describe prior completed session. Missing/stale telemetry
is not proof of fit. Variable-width scheduling remains deferred.

## RTC sample retention and clock synchronization

This section describes the current clock and retention design, including compact storage and strict session behavior, superseding the original fixed-record and awake-control design.
The RTC allocation remains 4060 bytes; the current compact arena is 3840
bytes (variable sample count), not a fixed 192-sample capacity. The original
192 × 20-byte capacity applies only to legacy retained records. Group sample
runs by channel, first UTC and interval; retain raw words (and the exact paired
BMP temperature word for pressure), split at gaps and timing/config changes.
Retained state is pointer-free, checked on reset; reject invalid integrity
and initialize after cold/brownout/power-on resets. RTC-only samples can be
lost on complete power removal. Flash is independently recovered; do not
claim atomic in-place RTC mutation or a tested flash endurance guarantee.

Spill pending RTC runs to LittleFS grouped by channel when full or explicitly
requested; flush, verify and retire only matching records. Preserve
flash-before-RTC chronological order, recover exact overlap after interruption
and fault uncertain overlap/corrupt journals rather than silently discard
data. A matching durable Bridge ACK retires corresponding samples; a grant,
clock sync or transmission alone does not. Apply ring/stop and configured
capacity per stream; unsuccessful spill must not overwrite unacknowledged
records outside that policy. The Bridge commits local and remote data in SD
journals and retires matching records only after durable hosted ACK. Bridge
volatile staging is not protected against full power loss. Legacy journals
drain before compact journals; see the compact sample chain design for frame
layout and storage capacity. Keep old recordings and do not downgrade with
undrained compact data.

Bridge UTC is disciplined by NTP; a fresh reference (last callback <24 h)
checks the DS3231 and corrects invalid clocks or integer-second offsets above
one second near a second boundary, verifying the write (retry on failure).
The RTC is a coarse fallback when NTP is stale/unavailable. A Node negotiates
clock capability with its assigned Bridge, checks the matching nonce and
uses a 12-byte request / 32-byte response. Receipt and response timing are
captured against monotonic clocks. Network RTT is the elapsed local time
minus Bridge turnaround; estimate UTC at Node receipt as Bridge response
UTC plus half that RTT. Reject stale/invalid responses, elapsed >5 s,
turnaround greater than elapsed, or network RTT >1 s. Correct an invalid
DS3231 or observed integer-second offset at least 2 s for NTP/system
reference or at least 3 s for coarse RTC reference near the estimated second
boundary, and verify readback. These decision thresholds do not establish
absolute accuracy; asymmetric delay and calendar quantization remain.
Normal assigned Nodes synchronize during scheduled contact only; no
dedicated transmit wake outside the slot. On failure retain samples and
retry in a later scheduled contact; explicit commissioning differs.

All record/protocol timestamps are UTC; localized display is a presentation
operation. Persist a conservative high-water UTC floor before any backward
correction or setting to an already sampled second; include the latest known
retained and persisted samples. Suppress acquisition timestamps until valid
UTC exceeds that floor. If required persistence fails, abort correction.
Existing records can drain. Never fabricate time, rewrite historical gaps,
or emit a duplicate timestamp to hide a clock correction. The CSV
TimelineSlotsV1 format keeps isolated missing slots empty and optional sparse
absolute UTC anchors for minor off-grid shifts; rate changes or larger gaps
start a new file. Physical clock precision, retention across reset, fault
recovery, actual power and field reliability remain subject to qualification.

## Compact sample chain — v0.1.30 Node, v0.1.48 Bridge, v0.1.10 Website

The per-stream file name is the identity; compact block header is 12 bytes (UTC, packed interval/count, CRC32). Up to 256 consecutive samples share this header. Ordinary raw values are 32-bit words; BMP pressure carries its exact contemporaneous raw-temperature word because independent buffer policies/ACKs can remove the temperature stream. Split blocks at a gap, rate change, or timestamp discontinuity. Node uses a compact 3840-byte arena with per-run channel identity in the existing 4060-byte RTC allocation, retaining the prior magic/checksum layout for surviving legacy warm state. Node LittleFS uses p6-*.blk beside legacy p5-*.bin; Bridge SD uses node*-channel*.blk beside legacy .bin. Old journals retain original cursors and drain before new data. Verify new frame CRC after flush and before release/ACK. A malformed compact journal fails closed; preserve bytes for recovery. Do not downgrade with compact data pending. Flash does not guarantee retention of volatile RTC state.

A Bridge beacon opts into radio v3. Node capability packets (inventory including coefficients/intervals) and a 124-byte node inventory (node, available mask, total/free sample-space bytes, first UTC per channel) precede sample transmission in a scheduled window; metadata is repeated and enqueue is checked, but there is no new separate metadata ACK. Data frames have a 20-byte identity/timing header, raw words and a 4-byte CRC; up to 28 samples, 136 bytes ordinary / 248 pressure versus the prior 244-byte full batch. Old Bridge capability uses existing v2/single packet fallback. Existing ACK identities and window schedule are unchanged. The Bridge combined HTTPS poll includes metadata for all participating nodes plus local sensors, raw-value arrays and start/rate/count; legacy server protocol remains valid. An advertised web response capability permits pressure to reference a temperature block only after comparing every paired word and exact node/start/rate/count. Server validates and expands the reference before digest and CSV write; full pair remains fallback. Graph/CSV format is unchanged.

Sizing assumes up to 28 regular samples per frame based on upload period, with 12-byte per-frame overhead; triggered/requested and singleton worst-case estimates are shown. 2,880 ordinary samples at 60 s and 30 min upload estimate 12,756 B vs 57,600 B on old Node; pressure 24,276 B. Actual filesystem use may exceed logical allocation due to gaps, small/partial transfers, filesystem metadata, existing legacy records and unreclaimed retired prefixes (journals are currently reclaimed when fully drained). A corrupt/partial frame is not automatically discarded. These are limitations requiring target qualification, not a guarantee of a fully physically bounded ring. Sensor sampling configuration is not silently altered to share pressure temperature; exact equality gates reference use. No raw history migration.

## Sensor configuration and long intervals — development candidates

Website v0.1.8 reuses the Views tab treatment, positions Sensor Configuration before Sampling and replaces device/channel button lists with Bridge Node, Sensor Node and Sensor dropdowns, Node Name dialog and Apply Configuration action. Node 0 has an independent recording display name, not a changed bridge hostname. Sensor names use shared catalog metadata. Existing settings are never reset; new firmware starts disabled at 60 s, 48 h, overwrite, zero pre-trigger; website prefers At Interval and precision 0 for new channels. The UI preserves cadence on unit selection, converts to whole seconds and hours at the API, and displays floor(buffer seconds / sample interval seconds) alongside the interval. This is a configured count, not a guarantee of physical storage availability.

Bridge v0.1.46 and Node v0.1.28 raise the interval bound to 864000 s and buffer bound to 240 h, with at least one sample. Monotonic periods fit signed wrap-safe comparison (< 2^31 ms); existing UTC-based sleep cadence, packet/Csv and journal layouts are retained. An unused capability bit advertises long intervals on the unchanged capability packet; the Bridge exposes a per-sensor limit and the website validates against that report (legacy 3600 s /168 h). Update website before requesting new intervals and both firmware endpoints before remote long settings. Longer intervals accepted by legacy-compatible ingestion, journal recovery and RTC state validation. Do not downgrade with pending long-interval records. BMP temperature prerequisites must hold at least one sample. Remote on-request and pre-trigger remain unsupported. Source verified; actual firmware/PHP/browser and hardware tests outstanding.

## Channel 100 retirement development candidates

Node v0.1.27 removes the synthetic counter transmitter and corresponding sequence diagnostics. Bridge v0.1.45 has only its four physical channels and up to sixteen Dallas probes; it ignores its legacy sensor NVS key, rejects the old counter packet before node discovery, and sends schedule flags zero. Both endpoints preserve the existing 32-byte schedule format and accept the legacy test flag so older bridges and newer nodes remain interoperable; new Nodes do not act on this bit. Enrollment/heartbeat, physical sensor packets, time synchronization, grant/slot, sleep, and durable ACK are unchanged.

An existing Channel 100 SD journal is discovered by the normal scan and recovered using its original cursor key; no empty test journal is created. Website v0.1.7 ignores test inventory, rejects test configuration/read commands, removes virtual Node 1, hides an empty test-recording catalog entry, and retains historical graphs, CSVs and saved views. The server still accepts Channel 100 legacy/combined buffered uploads to avoid blocking normal records during staggered upgrades. No automatic erase, NVS migration, or physical identifier reuse. Independent hosted Communications Test and physical diagnostics remain.

## Website v0.1.6 development candidate

The Views label replaces Channels while preserving the internal tab ID and URL. The shared header keeps the bridge name below the title and a single DST-aware Central date/time on the right of that line. Session username and login/logout move to the right of main navigation. The named-view action row selects, renames, adds or deletes a view; the separate control row holds time window, X/Y zoom in/out/reset, Add Trace (node/channel checked membership menu), Delete Trace (confirmation), Cursor and Delta. Unavailable controls remain visible and greyed. Shared mutations require authentication.

Persisted view membership is unchanged by legend visibility; temporary hidden keys are per-view page memory. Legend names are node name plus sensor name, color matched and ordered by membership. The unused legacy deviceFilter is retained in storage for compatibility but no longer filters legend labels. Fetch all saved members to maintain history extent; plot only visible members. Delta is available for exactly two visible same-type traces, preserving the preference through temporary visibility changes. Permanent membership changes reset Delta. Historical local recordings remain selectable if sensors are disconnected. Empty in-window measurement groups display their units plus No data rather than fabricated numerical scales. The data, API, view schema, zoom/history and recording behavior otherwise remain unchanged.

Source v0.1.6 is a development candidate; W8 desktop/phone, PHP and production acceptance pending. See current status and qualification. v1.29.2 is retained in Git history.

## Website v0.1.5 development candidate

One full-width header holds the application title, selected bridge name, name-only bridge selector, live DST-aware US Central date/time and session controls. A flat tab strip directly below the header retains the existing destinations and permission boundaries. On small screens it wraps, forms reflow and controls enlarge; chart viewport scrolls independently to preserve labels, with cursor readout and full-history control outside the viewport.

The immutable 12-digit bridge ID remains the selection value and request identity. Recordings uses the header selection rather than a second dropdown. Selection reloads the requested tab; no API, persistence or firmware changes. Authenticated Bridge Settings renders canonical factory MAC by reversing bytes of the little-endian ESP.getEfuseMac() identifier; legacy devices show unknown. Missing selected registrations hide the bridge panels independently of site maintenance.

Source candidate v0.1.5 is separate from the deployed v0.1.4 baseline. See qualification W7 (internal engineering reference). v1.29.1 is the preceding stable-filename revision in Git history.

## System at a glance

```mermaid
flowchart LR
  Sensor[Node sensors] --> Node[Remote Node: acquisition / RTC RAM / LittleFS]
  Node -->|ESP-NOW scheduled data| Bridge[Bridge: Node 0 / RTC / microSD]
  Local[Bridge-local sensors] --> Bridge
  Bridge -->|Durable application ACK| Node
  Bridge <-->|Authenticated HTTPS poll, configuration, batches| Web[Hosted KIP Data Logger]
  Web --> Store[Private CSV recordings and indexes]
  Browser[Operator browser] <-->|HTTPS| Web
  LocalBrowser[Local browser / USB] <-->|LAN or protected AP / USB| Bridge
```

The hosted site provides history and configuration, while the Bridge coordinates radio sessions and durable intermediate storage; remote Nodes acquire independently of network availability. Node 0 means the Bridge's own sensors, not a remote radio address. See [User Guide](User-Guide.md) for workflows and [Hardware Guide](Hardware-Guide.md) for actual wiring.

## Current implemented system architecture

- Node v0.1.26 uses XIAO ESP32-S3, retained RTC memory (192 records in the established allocation) as the primary volatile acquisition buffer, grouped LittleFS spill, durable application ACK retirement, DS3231-compatible UTC clock and scheduled ESP-NOW. The only code-repository change after the 0.1.26 functional checkpoint is PlatformIO build/serial-port configuration; source functions are unchanged. Awake commissioning precedes low-power validation. AHT/BMP share 3.3 V I2C on GPIO5/6 at 100 kHz; optional externally powered DS18B20 uses GPIO43, pull-up to 3.3 V. The protoboard Node leaves microSD unpopulated; optional SD breakout is not part of normal Node storage.
- Bridge v0.1.44 (Node 0) is the radio coordinator, RTC/NTP reference and HTTPS gateway. Remote records arriving via granted slots are stored in per-node/channel SD journals; local acquisition now uses that same durable queue, not a large per-channel RAM-only retention buffer. Network or website outages do not prevent eligible local acquisition and SD commit. Bridge local and remote queues share prepare/ACK processing with matching surviving timestamps; no premature retirement. The bridge upload interval does not set sample cadence.
- Website v0.1.4 is the separate KIP Data Logger application, using HTTPS with authenticated device poll/upload and browser sessions for configuration; private per-bridge recording/index/view data, user credentials and configuration remain outside the application replacement tree.

### Bridge local acquisition and storage

From v0.1.33, each enabled local physical channel stages up to 4096 records in bounded PSRAM, flushing batches of up to 28 to the existing microSD stream journals at the persisted bridge upload interval or earlier at 75% staging occupancy. The main loop owns this transfer independently of ESP-NOW, Wi-Fi and HTTPS. Configured retention capacity and ring/stop are properties of the durable queue. Failed appends retain uncommitted staging for retry; report staging overflow separately. Node 0 journals are recovered at boot. Website upload prepares both local and remote SD streams through the same path. A pending ring prefix may be overwritten; ACK retires only matching surviving timestamps. Preserve existing journal widths, file reclamation of fully retired content and paired raw BMP temperature. A total power interruption may lose uncommitted staging; test rather than infer power-loss qualification. Update or ignore legacy serial text that still calls local sensor buffers RAM: staging is RAM, durable retention is SD (source message is not changed here). Source: bridge SAMPLING.md, node_sd_buffer.cpp, sensor_catalog.cpp.

### Bridge local administration and recovery

The independent embedded HTTP page runs on the router LAN and per-bridge protected direct AP. The configured local hostname is reported by the device; configurable lowercase label 1–63 ASCII letters/digits/internal hyphens, saved in NVS. Use serial i to read hostname/IP, o to change; browser may rename. mDNS refreshes on rename, reconnect or address change; DHCP hostname applies at next association. Direct AP default 192.168.4.1, select a nonoverlapping alternate subnet as needed; per-bridge random persisted wireless password, USB j set/recover; USB k recovers admin password. Same page serves both paths with separate local admin session and CSRF; never expose through port forwarding. AP and STA share radio; scans/channel transitions may interrupt direct AP/ESP-NOW. Reveal saved router password only under appropriate same-LAN/AP authenticated request, read-only and hidden after 30 s/navigation/logout/refresh; HTTP is plaintext. No secrets in ordinary telemetry.

Bridge v0.1.43 recovery policy remains in 0.1.44: main-loop event/scan/link/AP/mDNS service while HTTPS worker runs, POD snapshot crossing worker boundary; deliberate disconnect/scan/AP reconfiguration and STA recovery deferred until worker idle. Retry last successful configured network first; rotate at 10 s attempt timeout, 250 ms nonblocking disconnect settling. After four consecutive timeouts: bounded STA-only disable/enable with AP configured, 500 ms off, 120 s minimum cycle interval, retry failed enable every 10 s. IP success clears streak; suspend/reinitialize ESP-NOW preserving registry and pending queue. NTP fresh callback with 30 s retries. HTTP listener reopen on interface/IP change; diagnostics do not prove TCP reachability. No change to watchdog settings; no automatic processor restart. Extended recovery qualification open.

Bridge v0.1.44 includes configured hostname in authenticated website job snapshot; website v0.1.4 stores by bridge ID, exposes only authorized Bridge Settings, displays .local link and private IPv4 fallback independently with stale/offline status. Click is explicit, no remote proxy or background LAN probe. Earlier firmware provides fallback only. Device display name is not hostname. See bridge COMM_RECOVERY.md/LOCAL_WEB.md and website BRIDGES.md.

### Current website graph, access and deployment design

- New recording file names use -Nx-Cy-, e.g. -N0-C2-. Indexed historical recordings are not renamed. Retain TimelineSlotsV1 missing slots and sparse anchors, source recording identity and raw values. CSV timestamp format/rollover behavior otherwise unchanged.
- Both chart views display 11 grid lines each direction, independent X/Y zoom/pan, compact time cursor with Central time/date and nearest real samples within half their interval (unknown interval: exact only), missing indication. Axis scales honor measurement units/type. X levels 1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000; Y 1–50. High X zoom labels do not invent subsecond samples.
- Channels Delta available for exactly two selected traces of the same measurement type. First selected minus second at first-source acquisition time; exact UTC matches first, otherwise interpolate the second between valid adjacent samples in same file/rate, no extrapolation or missing interval bridge; derived cursor identified. Supports same-type traces from different sensors/nodes, not just AHT/BMP.
- Independent history slider: selected trace union for Channels, selected file for Channel Recordings. Selected duration maintained where possible, rightmost follows live, held UTC anchor at earlier history while data arrive, view switch returns to live; All available disables history slider. Server inclusive bounded UTC range_start/range_end reads ignore live cursor, release state lock before scanning committed rows, keep legacy live incremental read/cursor. One-interval margin supports delta alignment; no database/downsampling.
- Time windows: All available; 1/2/4/8/16 hours; 1/2/4/7/10 days; 1/2/4 weeks; 1/2/4/8/12 months (30-day units); new views default 1 hour. Server-persistent shared views per Bridge in external private per-Bridge view storage; public read, logged-in Normal User/Admin mutation with CSRF, same-origin, lock, atomic replacement and optimistic revision. Guests may temporarily explore but not persist. Saved selection, zoom, toggles persist, active session/history anchor and moving cursor do not. Preserve existing views; optional initial legacy import by confirmation.
- KIP Data Logger uses a registered application target, private server-side configuration outside the web root, and an independent browser session. Legacy site remains separate; no automatic historical migration. Bridge website API URL configurable via USB u. Preserve actual external private state and existing token compatibility. Site Maintenance administrator-only local updater uses trusted sibling KIP installer, exact registered target, confirmation/disabled submit/waiting/result and installed version. First upgrade into v0.1.4 uses old form; verify feedback on a later authorized isolated update. Public Channels/Channel Recordings read/download, protected mutation/administration, login prompt return; Tilted Logic Home navigation available without login. Source: website DESIGN.md/DEPLOYMENT.md and local application updates (internal administrator/developer documentation).

### Verified implementation vs qualification

Successful awake end-to-end sample delivery reported after repairing a broken copper trace in the new Node's RTC ground path. Before repair all six RTC pins measured 3.28 V from common ground, RTC ground to AHT ground was in megohms, while AHT/BMP appeared functional. This hardware finding is not an I2C-driver diagnosis. Add continuity inspection of each required trace and jumper, especially ground to each module connector, before energizing or fitting modules; verify zero-ohm ground continuity after assembly. No low-power/endurance or all-channel qualification inferred. See [Node commissioning](Node-Commissioning-Guide.md) and RTC bench acceptance (internal engineering reference).

## Acquisition and channel configuration

- Fixed channel identities: 0 AHT temperature, 1 humidity, 2 BMP temperature, 3 pressure, 10–25 optional persistent Dallas probes, 100 reserved for retired synthetic Test history only. BMP pressure requires enabled BMP temperature and paired raw temperature for compensation; AHT channels may be independently enabled. Enable and mode are distinct. Current configuration supports Disabled, Continuous, At interval, On request and threshold-triggered operation as capability allows; do not assume every sensor supports every mode. Default 1 s / 4 h / disabled. Sensor configuration is atomic/validated, remote configurations remain pending until acknowledged. Invalid or duplicate/backward timestamps suppress samples, not invent later timestamps; track missed deadlines and preserve real UTC acquisition time. See [sensor catalog](Sensor-Capability-Catalog.md).
- Independent physical sample cadence (actual time before group acquisition), RTC/flash retention or PSRAM/SD commit, and communications interval. After a clock correction retain timestamp guard in nonvolatile state. Physical rates and storage capacity depend on sensor, board and configured policy. Compare actual counts instead of extrapolating from nominal rates.

## Communications design

- Permanent hardware identity (MAC-derived), immutable bridge ID, assigned positive 16-bit remote node number, node 0 reserved; recording key bridge/node/channel. Default remote upload interval 30 min (1–1440 min; zero means configuration mode); configuration interval is propagated from Bridge and applied by the Node. Scheduled sessions use generation, UTC reference, explicit nonce-matched grant, guarded window; stale grants suppress normal physical TX but acquisition proceeds. Shared wire code is maintained in both firmware projects. Durable ACK is separate from schedule grant. See the scheduled communication and sleep design above.
- ESP-NOW integrated 2.4 GHz, default hop limit objective 3 and field range 1–10; 30–40-node cluster with one or two relays is an evaluation case, not demonstrated capacity. Scheduled mesh forwarding, preferred-path alternatives, Continuous Mode, direct-only asynchronous alarms and controller functions remain requirements/design work unless separately evidenced. Never relay asynchronous alarms. See [requirements](Requirements.md) and [communications plan](Communications-Optimization-and-Time-Synchronization-Plan.md).
- Radio shares Bridge Wi-Fi channel; AP/STA transitions can affect ESP-NOW. Authenticated HTTPS combines polling/configuration and bounded multi-stream block upload; reusable connection when possible, reconnection on failure; durable writes precede application ACK, timestamp identities deduplicate retries. Blocked streams must not starve healthy ones. Website queues settings and records current applied/pending state, not a real-time remote actuator.

## Storage and clock design

- Node RTC RAM is pointer-free validated retained state, 192 × 20-byte records; grouped LittleFS spill with flash-first order, exact-record reconciliation and matching ACK retirement. RTC-only records may be lost on complete power failure (approved); no flash durability assumption for RAM. Bridge uses microSD append/recovery journals, local staging as described above; separate staged/durable/acknowledged counts and ring or stop retention. Both maintain valid UTC and suppress timestamps after backward correction until safe. See the RTC sample retention and clock synchronization section above (fixed-record capacity is historical).
- Hosted CSV is the historical sample store (not SQLite or duplicate scaled-value mirror). Store raw values and conversion metadata, sample interval, source identity and UTC start/timeline. TimelineSlotsV1 represents isolated missing samples as empty rows and minor off-grid changes with sparse UTC anchors; rate changes or larger gaps roll over. Existing historical files are preserved. Same durable record identity across retries; private data outside served application tree. See source website DESIGN.md (internal source reference).

## Hardware and power boundaries

- XIAO ESP32-S3, shared I2C, RTC and onboard environmental sensors; optional OneWire. Bridge includes microSD SPI; standard Node does not. USB debug, primary-lithium supply proposal and inline silicon diode; verify actual rail limits, diode drop across load/temperature, nonrechargeable backup-cell charging compatibility, antenna clearance, storage and decoupling before production use. See the original verified-layout screenshots and BOM status in [Hardware Guide](Hardware-Guide.md). Exact cold battery current, ADC accuracy, antenna/range, long bus and enclosure/mechanical qualification remain open. The retained exploratory design studies are in the internal version history, not field specifications.
- Awake by default; persistent serial opt-in low-power mode only for eligible workload. Timer wakes sample without radio, communication wakes reacquire time/schedule/grant, no guaranteed battery life until measured. See the scheduled communication and sleep design above.

## Implementation map and verification

Developer Guide (internal administrator/developer documentation) maps exact source file responsibilities and build/test/deployment flow. internal qualification records controls what has been observed, what is source-complete and what is still open. Independent target tests are needed for schedule, durability, recovery, current and field deployment.

## Public edition revision 2 — 2026-12-23

Consolidates clock/retention and scheduled communication protocols in this document. Earlier private implementation-phase and standalone RTC publications are no longer part of the current public edition.

## Revision and evidence

This revision documents R-118/R-119 and the verified development candidates; no new target-test claim. For original dated measurements, earlier design alternatives and superseded implementations, consult the internal version history.

## v1.29.6 — consolidated configuration and storage budgets

Website 0.1.9 provides vertical sensor forms with storage statistics alongside Sampling Type and a stacked phone layout. Bridge Node opens bridge settings; Sensor Node contains Node 0 first. Channel recordings are scoped by the selected immutable node/channel; historical-only selectors have no sampling controls. Public browsing/display/download remains available. Both Enable Sampling controls use the same immediate configuration action, while all other edits use Apply Configuration. Interval entry/display uses one decimal, preserving exact whole-second cadence when merely switching units. Trigger threshold display/entry follows display decimal places.

Bridge 0.1.47 reports mounted SD filesystem total/free bytes in sensor status; local SD journal records are 16 bytes (20 for BMP pressure). Node 0.1.29 reports LittleFS total/free less the existing 32 KiB reserve in an optional separate storage packet, preserving the existing capability format. The Bridge validates assignment identity and records the last reported capacity/age. Node records are 20 bytes including checksum; RTC retention is not added to persistent sample budget. Unallocated = max(0, total budget − sum of enabled configured full-buffer bytes); selected count = floor(buffer seconds / interval seconds), bytes = count × record width. UI includes drafts in the selected node projection. Website rejects increases beyond known budget while allowing reductions or unchanged allocation; unknown capacity remains unavailable with legacy behavior. This is logical configured allocation, not actual filesystem free space or reserved physical blocks. Filesystem overhead, other files, transfer journals and variable occupancy can further limit physical storage. No journal format change or direct firmware quota is added.

## Website configuration and deletion refinement — v0.1.11

The editor links BMP intervals in both directions when pressure is enabled and includes the linked channel in validation and allocation. The Sampling tab uses the same enable/disable dependency rule. Remote Node requests are persisted together by the hosted API; commands and receipts remain per sensor. Bridge-local writes use individually confirmed commands, with allocation decreases and prerequisite enable/disable ordered as appropriate. A partial failure is reported and unconfirmed settings remain staged for review/retry. Other configuration settings remain independent. Shared interval alone does not guarantee simultaneous acquisition; the device continues to capture the raw compensation temperature with each pressure sample and reference encoding requires exact matching.

Buffer length inputs display one decimal day; legacy underlying hours are preserved until the number is edited. Capacity figures are still estimates of configured allocations, including worst-case bytes; status warnings remain. Themed dialogs handle confirmation and name inputs; file deletion retrieves a fresh scoped catalog and sends only explicitly checked file IDs after acceptance. Multiple deletes are individually executed and failures reported. Cancel/Escape makes no mutation.
