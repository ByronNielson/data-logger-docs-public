# Data Logger — Node Commissioning Guide

**Document version:** 0.3.2  
**Date:** 2026-12-22 (CST)  
**Scope:** Step-by-step commissioning of a remote Node, initially awake.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy, revision 2 (2026-12-23); source history and internal qualification records are maintained separately. See the [public index](README.md).

For the later Node 0.1.32 / Bridge 0.1.50 source baseline, [System Design](System-Design.md) describes normal slot-only radio operation and scheduled sleep. The procedures below retain their original version scope.

## Before starting

Assemble the board using [Hardware Guide](Hardware-Guide.md), configure an operational compatible Bridge and establish hosted login. Use USB and l0 awake mode until initial sample delivery is proven. The Windows paths, COM ports and radio channel below are examples; substitute your own actual values. See Developer Guide (internal administrator/developer documentation).

## 1. Prepare hardware and firmware

With power and RTC backup cell disconnected, check continuity from XIAO ground to every module ground pin, especially RTC and AHT/BMP; verify each rail and the complete copper strip between intended endpoints, not only solder joints. Check shorts between power/ground and adjacent tracks; verify SDA/SCL end-to-end and their isolation. Inspect low-cost protoboard copper for lifted or fractured traces after soldering. Confirm supply and polarity, I2C pull-ups and RTC backup battery compatibility. Node storage uses internal flash and retained RTC memory; no microSD is required.

| Connection | Firmware expectation |
|---|---|
| I2C | SDA GPIO5 (D4), SCL GPIO6 (D5), 100 kHz |
| RTC | DS3231-compatible device at 0x68; UTC |
| AHT20 / BMP280 | 0x38 / 0x77 respectively; optional as fitted |
| DS18B20 (optional) | D6 / GPIO43; pull-up to 3.3 V; typically 4.7 kΩ |

Connect the new board using a data-capable USB cable. In PowerShell, use the local PlatformIO project folder. COM12 below is an example only, not a permanent hardware identity.

~~~powershell
cd C:\path\to\data-logger-node  # Example; use your actual checkout
git status -sb
git fetch origin
git switch main
git pull --ff-only origin main
# Confirm current HEAD equals the intended baseline before uploading:
git rev-parse HEAD
pio device list
pio run
pio run -t upload
~~~

If the checked-out HEAD differs from the intended baseline, do not upload until the intended source is confirmed. If the actual port differs, use pio run -t upload --upload-port COMx, or update the upload_port and monitor_port settings deliberately. Do not flash the bridge by mistake. These are examples for a verified commissioning baseline; stop on dirty/divergent state, and do not switch or pull until local work is protected. For development follow the Developer Guide. Adapt build_dir, libdeps_dir and COM settings to your machine; do not commit personal paths by default.

### Build configuration already in GitHub

~~~ini
build_dir = D:/PIO-Build/data-logger-node/build
libdeps_dir = D:/PIO-Build/data-logger-node/libdeps
upload_port = COM12
monitor_port = COM12
~~~

### RTC/I2C fault isolation and observed commissioning repair

When AHT/BMP appear to operate but RTC fails, first check RTC VCC measured against a known-good common ground, then module ground to XIAO/AHT ground. With power and coin cell removed ground-to-ground should be essentially zero ohms (allow meter lead resistance). Check RTC SDA→D4/GPIO5, SCL→D5/GPIO6, VCC→3V3, GND→common reference. On this prototype's six-pin ZS-042-style RTC header battery-side layout follows 32K, SQW, SCL, SDA, VCC, GND from the corresponding 32K end; confirm module markings/continuity rather than relying on pad shape alone. In the drawing GND is row 014, through its five-hole strip and short jumper to the left ground rail. If rails/continuity are correct, use idle line levels or a 100 kHz I2C scanner (RTC 0x68) before changing firmware.

**Operator observation (2026-12-21):** Node RTC I2C errors and invalid clock while AHT/BMP appeared operational; all six RTC pins measured 3.28 V relative to ground, RTC GND to AHT GND measured in megohms. Operator found and repaired a broken thin copper trace; samples then reached the website. No software change was required for this repair. The ground net check should be repeated on each new board before powering. This is initial awake commissioning evidence, not a full duration or power qualification.

## 2. Restore monitor access and inspect startup

Open File > Open Folder in VS Code and select the directory containing platformio.ini, not its parent repository. The existing data-logger-node.code-workspace refers to "..", which opens the parent; use Open Folder instead for this project.

~~~powershell
cd C:\path\to\data-logger-node
code .
~~~

- Check that PlatformIO IDE is enabled in Extensions and that the workspace is trusted. Allow the extension to initialize. If its toolbar is missing, use Developer: Reload Window from Ctrl+Shift+P, or open the PlatformIO activity view and select Project Tasks > seeed_xiao_esp32s3 > General > Monitor.
- The icon is optional. In the project terminal, run the following directly. If pio is not on PATH, use the full executable path below. Close any other monitor using the port before opening a new one.

~~~powershell
pio device monitor --port COM12 --baud 115200
# Alternative if pio is not recognized:
& "$env:USERPROFILE\.platformio\penv\Scripts\platformio.exe" device monitor --port COM12 --baud 115200
~~~

Exit the monitor with Ctrl+C before uploading. Keep local echo off; type each serial command followed by Enter. If startup text was missed, press Reset on the board with the monitor open; reconnect the monitor if USB re-enumerates.

### Initial acceptance

- Allow roughly 15 seconds for the cold-start service delay. Expect Data Logger Node Version: 0.1.26, RTC status, fitted sensors detected, ESP-NOW initialization, and Setup complete. Missing optional sensors are acceptable.
- Enter m, then i. Record the node MAC, firmware, clock validity, LittleFS capacity, radio status and current assignment. Enter l0 (letter L, zero) to keep it awake for commissioning.
- A genuinely new node should be unassigned (configuration mode). If the board already has an assignment, investigate before using z; z clears the assignment and disables autonomous sleep, not a full factory erase. Never reset an active node merely to diagnose discovery.

Do not initialize or erase flash, NVS or LittleFS just to commission a board. A blank or invalid RTC should be synchronized from the assigned bridge, not set to local time.

## 3. Discover, assign and synchronize

Open https://www.tiltedlogic.org/KIP-Data-Logger/ and log in. Select the intended Bridge and confirm its identity against the authorized installation records. Confirm bridge online, radio ready, and valid UTC. Keep the node close to the bridge during initial testing.

- Bridge Configuration > Bridge Settings: confirm the Node upload interval. A short bench interval example is 1 minute. This gives four scheduled slots; 2 minutes gives eight. Use a unique positive node number within the available slots (up to 32), not 0. Change the shared interval only if appropriate for all existing nodes.
- Bridge Configuration > Node Configuration: locate Configuration mode with the node MAC matching serial i. Enter a free node number and click Assign node. Wait for assignment and interval confirmation. Save a descriptive Node name. If desired, use bridge v to list nodes as an independent check.
- On the node, enter i. Confirm assigned node number, correct bridge MAC, Bridge lock: locked, matching radio channel, configured upload interval and ESP-NOW ready. Automatic scanning covers channels 1–11. If necessary use r and enter the bridge channel shown by bridge i (currently 1).
- Enter y on the node to request synchronization. Use i to verify valid RTC UTC, accepted clock synchronization from bridge NTP or DS3231, and a reasonable offset. Wait through communication windows if required. Do not proceed with sampling while UTC is invalid.

## 4. Configure sensors and verify acquisition

Use Node Configuration > Configure sensors (or Sensor Configuration, selecting the assigned node). Initially enable only fitted channels; verify each requested setting reports Node confirmed. Pending changes are not yet applied.

| Setting | Recommended awake bench value |
|---|---|
| Sampling type | At interval; enable sampling |
| Sample interval | 5 s (or 10 s for a slower test) |
| Pre-trigger | 0 s; remote pre-trigger not supported |
| Buffer length | 4 h; enough for planned outage |
| Buffer behavior | Ring buffer — overwrite oldest |
| Description / decimals | Meaningful label; temperatures/RH 1, pressure 2 |

Channels 0/1 = AHT temperature (°F)/humidity (%RH); 2/3 = BMP temperature (°F)/pressure (inHg); 10–25 = detected Dallas probes. Enabling BMP pressure also requires BMP temperature. Node v0.1.27 no longer sends the retired synthetic channel 100. If commissioning older firmware, leave Test disabled on the Bridge. Remote on-request is unsupported. Leave unused channels disabled.

Run at least two upload intervals. In Sampling confirm enabled state; in Channels select the node and enabled traces. Check Channel Recordings for actual UTC samples and plausible values. On node s/t inspect pending, stored, retired, missed, dropped, clock and storage errors.

## 5. Qualify the new node

- Capture node i, s and t, plus bridge i and t, as an awake baseline. Confirm physical node traffic is scheduled, not continuously transmitting. Pending records may be normal between upload windows.
- Optional controlled outage: leave node powered and switch off the bridge (only if safe for other recordings). After at least two upload intervals, restore the bridge. Node acquisition should continue with valid RTC, rediscover the bridge, obtain a schedule and drain the backlog. Verify CSV timestamps, no unexplained gaps/duplicates, and no storage failures. Do not intentionally power-cycle a node with uncommitted RTC samples.
- Optional retention checks: f spills retained records to flash; b warm restarts; q sleeps for five seconds. Use only as separate bench tests with diagnostic and recording evidence, not as required steps for a fresh board.

### Autonomous sleep — separate qualification

Keep l0 for normal bench work. When assigned with a confirmed upload interval, configure supported periodic channels at intervals of at least 5 s (10–15 s recommended), no enabled Dallas channels or on-request acquisition. Then enter l1 to enable saved autonomous sleep. Verify sample-only and radio wakes, cumulative counts, scheduled contact and continued recordings. USB serial may disappear during deep sleep; use the 15-second cold-start service window after reset to restore l0. Do not infer battery endurance from USB testing; measure current separately. Sleep, multi-node recovery and endurance remain qualification tasks.

## 6. Serial quick reference

| Command | Purpose |
|---|---|
| m / i / s / t | Menu / information / sampling / diagnostics |
| d / r / y | Toggle debug / set radio channel 1–11 / request clock sync |
| l0 / l1 | Keep awake / enable saved autonomous sleep |
| f / b / q | Flush to flash / warm restart / five-second sleep test |
| z | Clear assignment to configuration mode; disables autonomous sleep |

### Commissioning record

- Node MAC: ____________________  Node # / name: ____________________
- Bridge: _______________________  Firmware: __________  COM: ________
- Sensors/settings: __________________________________________________
- RTC / schedule / recording / recovery: ________________________________
- Date / operator / result: _____________________________________________

Source basis: Node main (internal source reference) (v0.1.26); website main (internal source reference); [Bridge Commissioning Guide](Bridge-Commissioning-Guide.md) and [System Design](System-Design.md) (scheduled communications and sleep). Procedure checked against source; operator reports initial awake Node samples reaching hosted display after hardware repair. Per-channel rate, RTC retention, recovery, autonomous and battery qualification remain open.

## Revision and evidence

Documentation-only revision; earlier results remain available in the internal version history. No new target functional tests, software changes or deployment.
