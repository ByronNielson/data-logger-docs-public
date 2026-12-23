# Data Logger — Bridge Commissioning Guide

**Document version:** 1.6.2  
**Date:** 2026-12-22 (CST)  
**Scope:** Step-by-step Bridge installation, setup and verification.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy; source history and internal qualification records are maintained separately. See the [public index](README.md).

## Before starting

Start with an assembled Bridge, microSD and XIAO firmware built from the verified baseline. Follow [Hardware Guide](Hardware-Guide.md) and Developer Guide (internal administrator/developer documentation) for a fresh build and upload to the actual detected port. The hosted site must exist and be reachable for online operation; LAN/AP provisioning is independent. Confirm local admin and authorized hosted account access. Use normal USB power during initial setup.

## 1. Prepare and start the bridge
- With power off, install the microSD card and connect the required sensors and RTC. Check the DS3231 backup battery and charging-circuit compatibility.
- Connect USB, open the PlatformIO serial monitor at 115200 baud, and select the new bridge's actual COM port (check the actual detected port). Disable terminal local echo for passwords. Send commands followed by Enter.
- Allow startup to finish (firmware has a 15-second startup delay). Enter `m` for the menu and `i` for information. Confirm firmware 0.1.44, sensor initialization, bridge ID, RTC and SD capacity. Record the factory-derived 12-digit bridge ID; do not assign a node number to the bridge.
- A new bridge is named Unknown Bridge unless already configured. Reused hardware may retain settings and files. Do not erase existing data merely to commission it.

## 2. Name the bridge and configure Wi-Fi

### Normal local access through the existing router

If the bridge is already connected to your router, open the configured local hostname
from a computer connected to that same network by Ethernet or Wi-Fi. No AP
connection or computer/BIOS configuration is required when mDNS is supported.
Use serial `i` to display the current hostname, mDNS status and router IP.
If the hostname does not resolve, open the router IP reported by `i`.

Use serial `o` to display/change the hostname, or the Hostname field on the
embedded web page. Enter a single label without .local (1–63 ASCII letters,
digits or internal hyphens); uppercase becomes lowercase. Blank serial input
keeps the existing name. The name is stored in NVS and mDNS is restarted after
a change. Use serial information to identify the configured hostname; assign a distinct name to every bridge on
the same LAN. The DHCP hostname changes on the next station association.
Multicast filtering/client mDNS support can affect resolution.

### Direct AP recovery and initial setup

The bridge runs its own password-protected Wi-Fi access point, independent of
either router or Internet connectivity. It also retains both router network
slots and the existing embedded configuration page.

1. Disable terminal local echo. Enter `j`, then enter a unique AP password
   of 8–63 printable ASCII characters (at least 12 recommended). The firmware
   initially generates and persists a random AP password; it is not printed.
   USB `j` establishes a known password or recovers access later.
2. Enter `i`. Locate the direct SSID, `DataLogger-<bridge-id>`, and its address.
3. On your phone or computer, select that Wi-Fi network and enter the AP password.
   Stay connected if prompted that there is no Internet.
4. Open http://192.168.4.1/ in a browser. If `i` reports a different direct
   address, use that address instead. A router subnet conflict can require
   reconnecting at the reported alternative address.
5. On new hardware, use authorized physical USB access and command `k` to set a unique local administrator password before using the local web page. On an existing Bridge, use the configured administrator credentials. The AP password and local administrator password are separate; neither is the hosted website account password.
6. In Bridge and Wi-Fi enter the bridge name and the two router SSIDs. For each
   password select Replace to enter a new one, Keep to retain the existing value,
   or Clear to remove it. Save bridge and Wi-Fi.
7. While connected directly or through the same router subnet, click Show saved beside each network to verify the
   previously stored password independently. Hide saved, 30 seconds, refresh,
   logout or leaving the page clears the read-only display. It is not the
   replacement field. Reveal is restricted to the same router subnet or direct AP; HTTP is unencrypted.
8. Confirm router association using `i`, or the embedded information panel.
   With a connected router, its assigned LAN address also opens the embedded
   page. The direct AP remains configured during router changes.

The AP address normally stays fixed at 192.168.4.1. When the router overlaps the
AP subnet, the bridge chooses a nonoverlapping candidate from 192.168.77.1,
172.31.77.1 or 10.77.77.1. If none is available, direct-AP saved-password reveal is
disabled; USB recovery remains available. The ESP32-S3 has one Wi-Fi radio,
so scanning and channel changes can interrupt connected AP clients briefly.
The existing ESP-NOW scheduling behavior still requires router association.

HTTP itself is unencrypted. Use only a trusted network/client, do not expose
the local page via port forwarding, and avoid sharing AP access. The Wi-Fi
encryption is not end-to-end HTTP encryption.

### Alternative serial setup
Enter each command, press Enter, then enter the requested value and press Enter.

| Command | Value |
|---|---|
| n | Unique descriptive bridge name |
| w1 | Primary Wi-Fi SSID |
| p1 | Primary Wi-Fi password |
| w2 | Secondary Wi-Fi SSID (optional) |
| p2 | Secondary Wi-Fi password (optional) |
| j | Direct access-point password |
| o | Display/change local hostname |
| k | Local web administrator password |

Each entry saves immediately to NVS; no `e` is needed. Values are case-sensitive. Name: 1-64 characters (blank resets to Unknown Bridge); SSID up to 32 bytes; password up to 64 bytes. A blank SSID disables that network. The bridge skips disabled slots, tries the configured profiles, and on ordinary link loss tries the last successful slot first before rotating after each 10 s timeout. It stays connected to the successful network while available. Association is not proof of Internet access. Use `i` to confirm name, configured SSIDs, active network, IP and masked password status. Never include passwords in diagnostic captures.

## 3. Check storage, network and clock
- Before enabling sampling, enter `x` to run the microSD write/readback diagnostic. Expect SD PASS and nonzero capacity. The test uses a separate 64 KiB diagnostic file. To test persistence, reset and enter `x` again (the second run verifies the previous file, deletes it and creates a new test file). The diagnostic's printed instruction to run t is outdated; use x. Do not format or remove production journals.
- Enter `s` to check website communications. If PAUSED, enter `h` once to enable; do not toggle if already enabled.
- With Internet available, use `y` to request fresh NTP synchronization. Use `i` or `t` to verify a valid UTC clock, NTP reference and RTC correction status. The RTC stores UTC, not local time. An invalid RTC needs correction before reliable offline recording.
- If the bridge associates but does not reach the website, use `t` and optionally `d` to inspect communication errors; turn debug off again. Check Internet/DNS/NTP and use serial `u` to display/change the configured HTTPS website API URL (blank retains it). Use the current KIP Data Logger target, not the legacy application. The trusted CA and API bearer token are separate compiled settings; have an authorized administrator verify the private device authentication settings and reload firmware only if required. Never expose the token.

## 4. Select the new bridge on the website
- Open https://www.tiltedlogic.org/KIP-Data-Logger/ and log in with an existing authorized account.
- Select the new bridge from the Bridge selector at the top of the page. Match its name and factory ID against the serial information. The authenticated bridge registers through its normal poll; no manual bridge number assignment is needed. Allow time for the first successful poll.
- Confirm the bridge is online. Do not change another bridge's settings. If necessary refresh the page after successful contact.
- Optional: Communications Test > Start verifies request/response transactions. Stop the test afterward. Communications Test > RTC synchronization > Synchronize RTC requests explicit RTC correction; verify Synchronized and the returned UTC/offset.

## 5. Set the upload interval
Open Bridge Configuration > Bridge Settings. Enter Node upload interval (minutes), then Apply Configuration. Use 2 minutes for commissioning; the firmware default is 30 minutes and supported range is 1-1440 minutes. Confirm Requested and Bridge applied agree and the bridge is online. This interval controls remote node upload scheduling and local Node 0 PSRAM-to-SD transfers in 0.1.33; it is not the sensor sample interval. Early local transfer can occur when staging fills.

## 6. Configure and enable local sensors
Open Sensor Configuration > Bridge (Node 0). Select each available sensor in turn. For a short commissioning test use Enable sampling, Continuous, Sample interval 10 seconds, Pre-trigger seconds 0, Buffer length 24 hours, Ring buffer - overwrite oldest, a meaningful Description, and display decimal places as below. Trigger threshold is unused in Continuous mode. Click Apply Configuration and wait for Board confirmed; inspect Sampling > Bridge (Node 0) for the enabled state. Unused sensors should remain disabled.

| Channel | Sensor | Suggested decimals |
|---|---|---|
| 0 | AHT temperature (F) | 1 |
| 1 | AHT humidity (%RH) | 1 |
| 2 | BMP temperature (F) | 1 |
| 3 | BMP pressure (inHg) | 2 |
| 10-25 | Dallas temperature probes (F), if detected | 1 |

Enabling BMP pressure also enables BMP temperature; disabling BMP temperature disables pressure. Their sample intervals may differ. Channel 100 is retired in Bridge v0.1.45 and Website v0.1.7. If commissioning an older release, leave Test disabled; existing recordings may be retained. The Sampling tab also permits toggling acquisition. Legacy serial sampling commands g, 0-9 and e have been removed; use Sensor Configuration and Sampling.

Buffer length is per channel, up to 168 hours, and must hold at least one sample. Ring buffer overwrites oldest at the limit; Stop when full preserves the oldest and discards new samples. Choose retention for the longest anticipated outage. Pre-trigger behavior is not qualified; leave at zero for ordinary periodic sampling.

## 7. Confirm recording and offline recovery
- Run for at least two upload intervals. In `t`, inspect per-channel staging, SD pending, dropped and transfer retries; check website ACK counts and timing errors. A fully drained SD queue may legitimately show zero pending.
- Open Channels, choose Bridge (Node 0) and select enabled channels; check timestamps, plausible readings and graph updates. In Channel Recordings select the same bridge/device/channel and inspect/download a recording file.
- For a controlled offline test, keep bridge power on and disconnect its Internet access (router off if appropriate) for at least two upload intervals. Use `t` to verify local SD pending increases and staging periodically drains. Remote nodes need not be present.
- Optional persistence test: after a completed local transfer and while still offline, reset the bridge and verify committed Node 0 SD pending records recover. Samples still in volatile staging and samples during power-off can be lost.
- Restore Internet and confirm backlog drains and recording timestamps cover the powered offline interval except any deliberately induced power-off or configured overflow. Check no unexplained gaps, duplicate records or storage errors. Avoid deleting recordings during this test.
- Firmware 0.1.44 retains the v0.1.33 durable local storage path. Operator reports current operation and end-to-end sample display. Full controlled SD recovery, ring/stop, staging overflow and power-interruption validation remain open. The i command still contains a legacy RAM-only description; use t and actual SD counts to distinguish staging from committed retention.

## 8. Apply field settings and record commissioning
Set actual sensor sample intervals, descriptions, buffer lengths, overflow policies and node upload interval for the intended installation. Apply and verify each setting. A 600-second sample interval and 30-minute upload interval are examples, not requirements. For an offline commissioning reset, verify the saved configuration on restart. Leave website communications enabled and serial debug off. Record bridge ID, name, location, firmware/website versions, SD capacity, configured network names (not passwords), active channels and settings, RTC status, and test results.

Optional remote nodes: Bridge Configuration > Node Configuration, select the discovered unassigned device, enter a unique positive node number and Assign node; wait for confirmation, Save name and Configure sensors. A remote device in configuration mode may show node 0; it is not the bridge. For scheduled uploads, select IDs that fit the available slots: min(32, floor(upload interval in seconds / 15)). Two minutes provides eight slots. No remote node is needed to commission the bridge itself.

## Serial quick reference
| Command | Purpose |
|---|---|
| m | Menu |
| i | Hardware, firmware, network, clock and node information (including direct AP) |
| j | Set direct AP password through USB |
| o | Display/change local hostname |
| k | Change/recover embedded administrator password |
| s | Sampling and storage status |
| t | Communications, sampling and SD diagnostics |
| x | SD card diagnostic |
| y | Request fresh NTP synchronization |
| h | Toggle website communications |
| d | Toggle debug output |
| u | Display/change HTTPS API URL |
| r | Request Wi-Fi scan; check i/t |
| n | Set bridge display name |
| w1/p1, w2/p2 | Set primary and secondary SSID/password (w/p alias w1/p1) |
| v | List nodes |
| a | Assign remote node (MAC and number) |

## 9. Local access acceptance tests

- From an Ethernet-connected and a Wi-Fi-connected computer on the router LAN, verify the configured local hostname, login, hostname change via serial and browser, persistence after reboot, and resolution after reconnect/IP change. Check unique hostnames if several bridges share a LAN. Verify IP fallback if multicast is unavailable.
- Disconnect both routers: verify the direct AP, local login, sensor settings,
  and both saved network credentials can be configured without Internet.
- Reboot and verify AP, router credentials and administrator password persist.
- Restore router access and test both the direct AP and router-assigned address.
  Switch between primary and secondary routers and change their credentials
  while connected to the direct AP. Check for recovery without power cycling.
- Use a router with an overlapping subnet and confirm the alternative AP address
  shown by `i`; reconnect and confirm local access.
- For both Wi-Fi networks independently, verify Show saved, Hide saved,
  replacement, clear, timeout, logout, refresh and navigation.
- Confirm normal status responses and diagnostics do not contain saved passwords.
  Unauthenticated, invalid-CSRF, invalid-network and routed remote-subnet reveal attempts
  must fail. Use a trusted direct AP client with DHCP.
- Exercise ESP-NOW scheduled uploads, sampling and storage during AP connection,
  router reconnect and channel changes. Check diagnostics and recording continuity.
- Record actual results. Bridge 0.1.44 is reported running; comprehensive hardware/browser/network qualification remains open.

## Source baseline
Current Bridge and website source SHAs are in the [repository index](README.md) and internal qualification records. Source modules: wifi_manager.cpp, local_web.cpp, local_web_page.h, serial_menus.cpp, node_sd_buffer.cpp, sensor_catalog.cpp, website_test.cpp; bridge LOCAL_WEB.md/COMM_RECOVERY.md/SAMPLING.md; website DESIGN.md/DEPLOYMENT.md/BRIDGES.md. Earlier source checkpoints and revision history are preserved in the linked predecessors.




## 10. Phase 1 network recovery qualification (implemented v0.1.43, retained v0.1.44)

The bridge automatically attempts the last successful network first on link loss, then alternates configured slots after 10 s per attempt. After four consecutive timeouts it may cycle the station interface (500 ms disabled, at least 120 s between cycles). These are configured timings, not guaranteed reconnection times. There is no automatic processor restart. The shared Wi-Fi radio may temporarily interrupt the AP or ESP-NOW during station recovery.

1. If loading firmware is required, pull the verified current bridge main or identical devel tree, build and flash using the usual PlatformIO workflow. Confirm 0.1.44 with i and retain the matching ELF for crash decoding.
2. Record baseline i (hardware, network, resources), t (communications, memory, listener, recovery), r (request scan; read result using i/t), and s (sample and storage). Verify actual AP association and DHCP before opening its reported HTTP address. Verify router IP TCP80 and hostname independently from a wired or wireless LAN client. The counters alone do not prove browser reachability.
3. Keep physical channels sampling at known intervals. Interrupt the active router during website transfers; confirm samples continue to accumulate on SD while acknowledgments stop. Restore the router and confirm the last successful network is preferred, NTP refreshes, pending records upload, and no unacknowledged records retire.
4. Repeat with only network 2 available, invalid network 1 credentials and valid network 2, both unavailable, power-cycle router and restore. Allow the repeated-timeout station recovery to occur; confirm its cycle/error counters, minimum cooldown, no processor reboot and eventual normal connectivity. Avoid changing credentials unless that is the test. Verify AP access while disconnected, then retest AP and LAN after each cycle; reconnect the client if the shared-radio transition interrupts it.
5. Where physical nodes are available, exercise ESP-NOW and compare SD accounting, ACKs, duplicate records and schedule recovery before and after station cycling. Verify actual recorded UTC timeline for missing, duplicate or backward samples; check all expected per-channel counts and pending samples, not just a rendered graph.
6. Run 24–48 hours with normal load, capture i/t/s periodically and on loss. Compare internal heap and PSRAM current/minimum/largest blocks, HTTPS worker stack low-water, uptime/reset reason, event-queue drops and AP/HTTP counters. If a watchdog reset recurs, capture full panic/backtrace and preserve the matching ELF. Watchdog settings remain unchanged.

Pass requires ordinary recovery without processor restart, accessible local configuration over the appropriate connected network, no new acquisition loss or premature retirement, and successful NTP/website and ESP-NOW recovery. The 0.1.43 initial home-LAN boot, hostname and recording/transmission were confirmed by the operator. Bridge 0.1.44 is now reported running; extended recovery results remain pending. Earlier recovery-policy host PASS was reported but execution evidence is unavailable in the current continuity record; rerun before relying on it. See qualification (internal engineering reference).


## 11. Hosted link and website graph qualification (v0.1.4 / 0.1.44)

For an installation older than this baseline, deploy the compatible website before installing 0.1.44. For the confirmed deployed baseline, log in to KIP Data Logger, select the bridge, open Bridge Configuration > Bridge Settings, and compare the shown hostname and IPv4 fallback to serial i. Click the hostname on the same router LAN. If name resolution fails, click the IPv4 fallback; this is LAN access, not a remote internet relay. Change hostname with o or local page, confirm persistence after reboot and that the hosted link updates. Check that another bridge's link follows its own configured hostname, and offline status is clearly labeled. The website does not send or expose the bridge administrator password.

For Channels, choose a time window, select traces, and use the X zoom control (up to 5000×) and its pan independently of Recording history below the graph. Drag the history slider to inspect older data; the right end follows live arrivals. All available displays the whole extent and disables history scrolling. Exactly two same-type traces allow Delta: first selected minus second; cursor indicates interpolated/calculated readings. The per-file recording page also has its own history slider. See website qualification (internal engineering reference) for W1–W6 acceptance and known limits.

## Revision and evidence

Documentation-only revision; earlier results remain available in the internal version history. No new target functional tests, software changes or deployment.
