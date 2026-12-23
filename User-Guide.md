# Data Logger — User Guide

**Document version:** 1.0.8  
**Date:** 2026-12-22 (CST)  
**Scope:** A technically literate operator new to the system; installation, monitoring, configuration and maintenance.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy, revision 3 (2026-12-23), with reviewed static illustrations and current scheduling supplement where applicable. Original source version/date and baseline above are retained for the earlier text. See the [public index](README.md).

## 1. What the system does

The Data Logger measures physical conditions over time, retains readings locally during outages, and displays historical recordings in a web browser. It is a logging system, not yet a fully qualified general-purpose remote controller or alarm network.

![System architecture: remote Node, Bridge, hosted website, browser and local setup](System-Architecture.png)

For current slot and sleep operation, see [System Design](System-Design.md) and the [communications timing diagrams](Communications-Optimization-and-Time-Synchronization-Plan.md).

| Term | Meaning |
|---|---|
| Bridge | Powered gateway with SD storage, clock reference, Wi-Fi and ESP-NOW; its own sensors are Node 0. |
| Node | Remote assigned board with sensors and RTC RAM/flash; in current strict firmware samples independently, sleeps when eligible and uses its assigned radio slot. |
| Channel | A specific measurement on a board, e.g. humidity on Node 2 channel 1. A channel number alone is not globally unique. |
| Sample | Raw acquired value and UTC position; graph converts to engineering units. Pressure also retains raw temperature for compensation. |
| Recording | A historical file for a bridge/node/channel and sampling interval, with raw data and conversion metadata. |
| View | Named selection of channel traces, display period and graph settings for a Bridge. |
| Sample interval | How often a channel measures; not the network transmission interval. |
| Node upload interval | Period for scheduled Node contact and normal Bridge-local SD transfer; default 30 min. |
| Pending / confirmed | A requested setting has not necessarily been applied; confirm on the relevant board. |
| RTC / NTP / ESP-NOW | Real-time clock, trusted network time source, and local radio protocol; UTC is stored, Central time displayed. |

## Compact sample storage (development release)

Install Website v0.1.10, Bridge v0.1.48, then Node v0.1.30. Back up configuration and any pending or historical recordings first; do not erase filesystems when upgrading. The beta firmware recognizes previous on-disk sample journals and drains them before compact blocks. Do not downgrade while new-format samples are pending. A reported journal integrity error requires recovery/inspection rather than deleting the file.

The bee badge appears at the left of the header. The sensor storage estimate uses the detected board format. For 2,880 ordinary samples at one-minute cadence and 30-minute upload, estimated compact storage is 12,756 bytes; worst-case gap/singleton storage is 46,080 bytes. Unallocated estimates the configured enabled buffers, not current free space. Pressure needs additional compensation words and uses more storage. Real usage can be larger from Legacy data, gaps, filesystem overhead and retired prefixes; leave a margin and monitor device diagnostics with outages/overwrites. Graphs and recorded files continue to use exact UTC and raw data.

## 2. Install and commission

1. Obtain the appropriate assembled boards and modules from the [Hardware Guide](Hardware-Guide.md). Confirm power, continuity, microSD for Bridge, no unintended shorts and a fitted suitable antenna. Use USB for initial configuration. Do not flash or modify a deployed production board without authorization.
2. For a fresh site, a site administrator provisions compatible KIP Interfaces and KIP Data Logger, private state outside the web root, trusted HTTPS, registered deployment target and matching device-auth configuration. Follow Local Application Updates (internal administrator/developer documentation) and the Developer Guide (internal administrator/developer documentation); this is not ordinary guest use. Existing installations should NOT be reinitialized. If the initial account store is empty, restrict access until initial administration is established and change any bootstrap password immediately; never publish credentials.
3. Commission the Bridge first via USB or local web page. Follow [Bridge Commissioning](Bridge-Commissioning-Guide.md) to name it, set Wi-Fi profiles, API URL, confirm RTC/SD and verify online registration. Normal LAN access is the configured local hostname (reported by serial); private IPv4 fallback only from its reachable LAN. Offline use the protected direct AP at the address reported by serial. Use a trusted local network, not port forwarding.
4. Commission each remote board awake on USB in direct Bridge range with [Node Commissioning](Node-Commissioning-Guide.md). Check unique MAC, assign positive node number, match applied interval and radio channel, valid UTC. At 1 minute the initial slot allocation supports four assigned slots; 2 minutes eight. Do not change the common interval for existing Nodes without considering them.
5. Enable fitted channels only; use 5–10 s samples and 1–2 minute upload for short bench observation (adjust for actual operating needs). Verify Bridge/Node confirmed settings and actual samples in Channel Recordings. Return to field cadence and appropriate retention. Do not enable automatic sleep until awake acquisition and communication are qualified.

## 3. Open the hosted site and choose the Bridge

Open [KIP Data Logger](https://www.tiltedlogic.org/KIP-Data-Logger/). In website v0.1.7, use the **Select bridge** dropdown in the shared header. It lists Bridge names only; the header shows the selected name and a date/time clock in US Central (CST/CDT). Choose the appropriate named Bridge. The tab bar directly below the header switches pages without changing the selected Bridge. Changing Bridge reloads the current tab and resets its in-page graph/configuration state. On a phone, the tabs wrap and fields reflow; use the graph's own horizontal scroll when necessary. If identical names are confusing, log in and check Sensor Configuration > Bridge Node > Bridge Settings for the factory MAC, then use unique Bridge names.

This guide describes the v0.1.8 development candidate; earlier installed versions have older controls. The logged-in username and Log In/Log Out are at the right end of the main navigation. Guest users can read and download public data. Log in to configure, mutate recordings/views or administer. Login-required tabs remain visible and prompt login when selected; successful login opens the requested tab. Normal users and administrators have different privileges; Site Update and user maintenance require administrator. Log out on shared devices. The Home control returns to Tilted Logic, not to local Bridge configuration.

| Tab | What it does | Access |
|---|---|---|
| Views | Compare measurements and manage shared named views | Public read; login to save changes |
| Sensor Configuration | Bridge settings, node sensors, sampling configuration and selected-sensor recording files | Public recordings read/download; login to configure or mutate |
| Sampling | Check and control enabled acquisition | Login |
| Communications Test | Start/stop test transactions; request RTC synchronization | Login |
| Site Maintenance | Login User Maintenance and Site Update | Login; admin actions restricted |

## 4. Configure devices and sampling

- Sensor Configuration > Bridge Node > Bridge Settings: in v0.1.5 and later, verify the selected Bridge MAC address against the serial i report (unknown for legacy devices). Set Node upload interval (minutes), then Apply Configuration. Verify Requested and Bridge applied agree. Default 30, range 1–1440 minutes. The change can affect all assigned Nodes; USB configuration mode uses interval zero and is not normal operation.
- Sensor Configuration > Bridge Node > Node Configuration: select matching discovered MAC/Node, assign unused positive number; Save name; Configure sensors. Verify Node confirmed. Node 0 of the selected Bridge is its own local device, whereas an unassigned remote may report 0 in configuration mode.
- Sensor Configuration: select the bridge under **Bridge Node** to open its settings. To configure sensors choose **Sensor Node**: Bridge (Node 0) is first, followed by assigned remote nodes. In row 3, **Node Name** opens a rename dialog; **Sensor** selects a sensor by name. The fixed node name appears in the vertical form; click the sensor name to rename. Other sensor edits are drafts until **Apply Configuration**. **Enable Sampling** immediately requests the same setting as the Sampling tab; each checkbox mirrors the requested state, with board confirmation/pending status shown. Node Name is saved separately. Historic recordings-only entries do not expose sampling configuration.
- Enable sampling and choose supported mode. Disabled suppresses new records, existing pending records may drain. Continuous/At interval use configured cadence; On request and trigger above/below are capability-dependent (remote on-request and pre-trigger not supported in current Node implementation; leave pre-trigger at zero for ordinary periodic sampling). No undocumented trigger or actuator guarantee.
- Choose Sample Interval Units (Seconds, Minutes, Hours, Days), then enter the interval. Changing the units preserves cadence until the number is edited. With updated firmware the valid range is 1 whole second to 10 days; old firmware remains limited to 1 hour. Buffer Length is in days, maximum 10 days with updated firmware, 7 days on older firmware, and must hold at least one sample. The interval field shows one decimal place; trigger threshold uses Display Decimal Places. To the right of Sampling Type (below on small screens), **Max available** is the node sample-storage budget, **Unallocated** is the budget less all enabled configured allocations, **Max buffer samples** is the selected count (1 minute and 2 days gives 2,880), and **Max buffer bytes** is that count times the journal record width. Bridge SD records use 16 bytes except BMP pressure (20); remote node LittleFS records use 20 bytes and the budget excludes its 32 KiB reserve. The display updates with drafts. Requests that would increase allocations beyond known capacity are rejected; reduce the buffer duration or increase the interval. Unknown capacity (older firmware) is shown unavailable. Actual free space and filesystem overhead may further limit retention. Newly initialized sensors default to disabled, At Interval preferred, 1 minute, 2 days, overwrite oldest, 0 display decimal places. Existing configuration and presentation metadata are retained. Stop when full preserves oldest and rejects new samples. Name and display decimals do not change stored raw values. Sensor conversion coefficients are read-only. Upgrade the website and both firmware endpoints before configuring long intervals.
- Channels 0 AHT temperature, 1 humidity, 2 BMP temperature, 3 pressure, 10–25 optional Dallas probes. Channel 100 is retired and no longer configurable in Node v0.1.27 / Bridge v0.1.45 / Website v0.1.7. Existing test recordings can still be viewed or downloaded; the Communications Test page is separate. Pressure requires temperature enabled; enabling pressure also enables BMP temperature. Leave unused physical channels disabled. If an older installed release still shows Test, it is a legacy diagnostic, not a connected physical Node; disable it until upgrading. Sensor failures require direct diagnostics, not replacement of a missing sample with zero.

## 5. Read and export data

### Sensor Configuration — Recording Files

Choose the Bridge in the header, open Sensor Configuration, choose Sensor Node and Sensor, then use Recording Files. Historical-only channels remain available without becoming configurable sensors. View its timestamp range and graph and download CSV using the file controls. Files are associated with immutable identities; new names include -Nx-Cy-, existing indexed files are unchanged. CSV contains metadata including sample interval, sensor type and conversion coefficients and raw rows. Older and timeline-corrected CSV formats coexist. Empty rows can indicate missing samples; a sparse UTC anchor represents actual timestamp adjustment. Do not substitute zero or assume all file rows are values. A new file can begin following a rate change or larger gap. Recording deletion is authorized, destructive and not part of routine field verification; retain required backups.

### Views

Open Views. The row immediately below main navigation manages saved views:

- **Select View:** choose a saved name to display. **Rename View:** select the view and enter its new name. **Add View:** enter a name for a new empty view (default one-hour window). **Delete View:** select a saved view and confirm. This deletes only the view, not recordings.
- In the next row, use **Time Window**: All available, 1/2/4/8/16 hours, 1/2/4/7/10 days, 1/2/4 weeks, 1/2/4/8/12 months (month = 30 days). Use **X Zoom + / − / 1** and **Y Zoom + / − / 1** to increase, decrease or reset magnification. Pan with the corresponding graph scroll control.
- **Add Trace:** select a Node by name, then check a channel to add it or clear the checkbox in this menu to remove it permanently. The menu shows existing saved membership. **Delete Trace:** choose a trace and confirm removal from the view; recorded measurements are retained.
- The color-coded trace list below the controls contains the saved traces. Clearing a checkbox here temporarily hides the plot without removing the saved trace. Recheck to display again; reload restores all saved traces. The graph has an axis for each visible measurement type; No data indicates there are no recorded samples in the current window. No missing sample is replaced with zero.
- **Cursor** toggles the time cursor and readout. **Delta** is enabled when exactly two visible traces use the same measurement type: first saved trace minus second. Temporarily hide other traces to enable Delta. Exact UTC matches take precedence; interpolation of the second trace is limited to valid neighboring samples of the same recording/rate; missing intervals are not bridged. Delta does not modify recorded data. A permanent membership change resets Delta.
- The independent recording history slider moves through full history. The right edge follows live; earlier positions maintain their anchor. A view change returns to live, and All available disables history scrolling. Both graph pages retain their independent history sliders and X zoom through 5000×.
- Logged-in users may change shared views per Bridge. Guests can select views, use time/zoom/cursor/Delta controls and temporarily hide traces but cannot change saved view or trace membership. Unavailable controls are greyed out. Shared edits save automatically; observe status and reload before resuming after a conflict. Temporary trace visibility, cursor movement and historical anchor are not persisted. Recorded timestamps are UTC; graph and header show Central with DST. The next-update display estimates arrival, not a guaranteed sample time.

## 6. Diagnose missing updates

| Symptom | First checks |
|---|---|
| Bridge absent / offline | Check USB i, actual Wi-Fi/IPv4, configured hosted API URL and credentials; wait for successful poll. Use direct protected AP or USB where router unavailable. |
| Local hostname not reachable | Same LAN and mDNS capable client; compare serial i hostname and IPv4, verify actual connected network; try private IPv4 fallback. Hosted link is not an internet tunnel. |
| Remote Node missing | Awake on USB, direct range, matching Bridge/radio channel, MAC/assignment, valid clock/schedule and grant, interval; check i/t. |
| RTC invalid or I2C errors | Verify common ground, VCC and SDA/SCL end-to-end; known Node fault was broken copper trace. See Hardware Guide. |
| Sensor shown but no samples | Confirm applied enable/mode and actual interval; BMP dependency, fitted sensor and read/store failures in s/t. |
| Graph stale / gap | Compare source acquisition, retained pending, Bridge SD pending, last contact, durable ACK and actual CSV; slow upload/sleep is not immediate sensor fault. |
| Storage full | Review oldest pending, configured ring/stop, SD health; do not clear retained records without explicit permission. |

Communications Test > Start checks request/response; Stop after the test. RTC synchronization requests correction from trusted time; verify readback and stored UTC rather than just a button result. Keep debug output off except when diagnosing; avoid echoing passwords.

## 7. Maintenance and qualification

Record hardware IDs, installed versions, site/bridge/node names, configuration, clock, data retention and observed test results. Do not infer field battery life from awake USB operation. For authorized website upgrade use Site Maintenance > Site Update with the approved package, confirm once, wait for status and verify installed/running version, data and login preservation. Do not use unverified ZIPs. Login User Maintenance is admin-only; manage accounts, roles, enable/disable and passwords, retaining at least one enabled administrator. Back up private data by authorized means outside code repository; do not place credentials in documentation.

For engineering recovery and qualification use internal qualification records, commissioning guides and the test index (internal administrator/developer documentation). Initial awake Node sample delivery is observed; complete long-run recovery/sleep/field qualification remains open.

## Website v0.1.11 sensor configuration

- Buffer Length (Days) shows one decimal place. Existing fractional-day settings retain their actual hours until you edit the number. Check Board applied or the field tooltip for the exact legacy hours.
- Storage figures are shown without the sizing explanation; unknown, offline or over-capacity statuses remain. The displayed maximum samples and bytes are configured capacity estimates, not actual file size.
- With BMP Pressure enabled, change Sample Interval on either BMP Temperature or BMP Pressure and select Apply Configuration. Both requested intervals match; retention and sampling type remain independent. Enabling pressure enables temperature; disabling temperature disables pressure. Wait for board confirmation. If a partial configuration fails, review the status and retry the remaining settings. Temperature alone may be configured independently when pressure is disabled.
- To delete recording files, select the sensor, choose Delete File, check only the files to remove, and select Delete selected. Cancel or Escape closes the dialog without deleting anything. The checked files are permanently deleted only on acceptance; there is no undo. Individual failures are reported.
