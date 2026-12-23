# Data Logger — Hardware Guide

**Document version:** 1.0.1  
**Date:** 2026-12-21 (CST)  
**Scope:** Prototype wiring, functional pin map and parts; drawings are original user-provided layouts, not certified manufacturing schematics.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy; source history and internal qualification records are maintained separately. See the [public index](README.md).

## 1. Board variants

The assembled Node uses a half protoboard with XIAO ESP32-S3, shared RTC and AHT/BMP modules, terminal blocks and no fitted microSD. The optional microSD layout is a reconfigurable Bridge candidate; Bridge firmware requires actual compatible SD storage, and this layout has not been qualified as an assembled Bridge. Preserve USB cable clearance, antenna space, and connector access. Review actual module variants and polarity before assembly.

### Final Node layout (no microSD)

![Original user-provided final Node protoboard layout](hardware/Node-Protoboard-Layout.webp)

Source: user-provided final simplified drawing from December 17; original Library image(4).webp, unmodified. Board in drawing viewed as shown with labels, not the underside. In physical photos the module may be rotated; orient using pin markings and known ground nets rather than visual left/right alone.

### Optional microSD layout

![Original user-provided layout with optional microSD](hardware/Optional-MicroSD-Protoboard-Layout.webp)

Source: December 17 drawing from user, Library image(3).webp, unmodified. The optional version includes the green signal paths to the module, but does not establish continuity or SD operation. Verify USB clearance and all SPI/power connections before fitting. Do not install on a normal Node just to provide storage.

## 2. Functional pin map

| XIAO marking | ESP32-S3 GPIO | Expected connection |
|---|---|---|
| A0/D0, A1/D1, A2/D2, A3/D3 | 1, 2, 3, 4 | Analog terminal groups, future devices; no general sensor type assigned automatically |
| SDA / D4 | 5 | RTC, AHT/BMP, external I2C SDA |
| SCL / D5 | 6 | RTC, AHT/BMP, external I2C SCL; 100 kHz |
| D6 | 43 | Optional shared Dallas OneWire data; pull-up to 3.3 V |
| D7 / CS (optional SD) | 44 | SD active-low select if fitted; otherwise D7 terminal |
| D8 / SCK | 7 | Optional SD clock / D8 terminal |
| D9 / MISO | 8 | Optional SD data out / D9 terminal |
| D10 / MOSI | 9 | Optional SD data in / D10 terminal |
| 3V3 / GND | — | Logic supply and common return |
| 5V | — | Supply/terminal distribution as drawn; verify actual board VIN/USB power path and device requirements |

Bridge SD diagnostics source explicitly sets CS 44, SCK 7, MISO 8, MOSI 9 and SD SPI 4 MHz: sd_diagnostics.cpp (internal source reference). Source expects AHT20 at 0x38, BMP280 at 0x77: board_sensors.cpp (internal source reference). RTC address 0x68. D-label to GPIO mapping consistent with XIAO pinout and existing design; confirm board revision. Do not connect a 5 V logic output directly to a 3.3 V GPIO/ADC; design external interfaces for permitted input levels. SPI functions conflict with D7–D10 external use when fitted and active.

Terminal order from final drawing, top to bottom:
- Left I2C: 3V3, SCL, SDA, GND. Analog group 1: 5V, 3V3, A0, A1, GND. Analog group 2: 5V, 3V3, A2, A3, GND.
- Right battery: Batt, GND; digital group: 5V, D7, D8, D9, D10, GND; four temperature connectors each 5V, Temp (shared D6), GND. Rails marked 5V are not guaranteed 5.00 V on battery supply.
- RTC six-pin header from labeled 32K end in the drawing: 32K, SQW, SCL, SDA, VCC, GND. Confirm actual underside silkscreen and continuity on the specific module (DS3231-compatible/DS3232 family discussion), not just square pad or orientation. 32K/SQW are unused in this layout; normal clock access uses I2C.
- AHT/BMP four-pin marking in drawing: SCL, GND, SDA, Vcc. Connect Vcc to 3V3, not SCL; actual module markings control. SD header labels: GND, MISO, CLK, MOSI, !CS, 3V3 in the optional rotated layout.

## 3. Parts and status

| Part | Qty per typical Node | Status / selection |
|---|---|---|
| Seeed Studio XIAO ESP32-S3 + appropriate antenna | 1 | Current firmware platform; verify exact module/antenna revision and connector |
| Combined AHT20/BMP280 environmental module | 1 | Fitted prototype, I2C 0x38/0x77 expected |
| DS3231-compatible RTC module / backup cell | 1 | Fitted user module; confirm variant, pin labels and charge circuit before accepting backup cell |
| Half protoboard, terminal blocks, jumpers and headers | 1 set | Original layout; thin copper trace failure observed |
| 1N4006 diode | 1 | User-selected series protection/drop on battery input; actual voltage drop varies with load/temperature, not a regulator |
| Supply decoupling capacitor | 1 | Layout includes capacitor; value/rating/polarity not established in evidence |
| OneWire pull-up resistor | 1 if used | To 3.3 V; 4.7 kΩ customary, 2 kΩ 1% candidate available; validate actual bus/cable and fitted sensors before qualification. No resistor fitted during earlier initial sensor work. |
| DS18B20 probes | as required | Optional, externally supplied, common ground; no long-cable qualification recorded |
| microSD module/card | optional Bridge only | 3.3 V logic and actual SPI supply levels must be verified; no microSD on normal Node |
| Battery and holder | optional Node field supply | Proposed 3× AA lithium primary cells; actual supply limits/cold load and diode protection need measured qualification |
| Enclosure / mounting / cable strain relief | as needed | [Project box](Data-Logger-Project-Box-Design.md), [OpenSCAD](Data-Logger-Project-Box.scad), [geometry](Data-Logger-Project-Box-Default-Geometry.svg) |

These quantities are a functional prototype BOM, not a purchasing BOM with verified part numbers, resistor/capacitor values, PCB layer/trace specification or tolerance analysis. Final schematic, supply range, primary-cell reverse-current prevention and actual part ratings remain to be independently confirmed. A series diode does not clamp voltage; verify both loaded high- and low-voltage operation and avoid USB/battery backfeed. Do not charge nonrechargeable primary cells (including CR2032); inspect RTC board charging path before selecting backup cell and remove/disable incompatible charging path as appropriate to the specific module design. For 1-Wire devices powered from the 5V rail, keep common ground and pull data only to 3.3 V; verify voltage at device and rise time. For additional I2C modules check idle bus levels/equivalent pull-ups and rise time at 100 kHz; no exact combined pull-up resistance claimed without measuring module values.

## 4. Assembly and continuity checks

1. Disconnect all supply and backup cells. Inspect the entire strip, cuts/jumpers and solder bridges; check intended power and ground continuity from XIAO to every module and isolated power rails. Use meter lead-resistance baseline. Verify SDA/SCL and optional SPI pins end-to-end and no adjacent shorts; compare original image and actual underside mirror.
2. Inspect module pin labels before insertion; fit decoupling with rating/polarity and adequate clearance. Confirm battery diode orientation, polarity and board voltage limits. Before connecting modules, verify powered rail voltages with known reference. Do not connect battery/USB together until power-path isolation is understood.
3. Verify RTC ground to AHT/XIAO ground and RTC VCC relative to its own ground. Probe actual idle SDA/SCL and I2C device presence with scanner if needed. Do not use pin voltage relative to a floating module ground to conclude component damage.
4. Original Node observation: all six RTC pins measured 3.28 V relative to common ground, RTC GND to AHT GND measured in megohms, AHT/BMP appeared working; a broken thin protoboard copper trace was repaired. Samples subsequently appeared on hosted display. Record continuity check for every future assembly.
5. Check USB cable clearance, antenna position, SD fit if Bridge, and strain relief. Follow [Node commissioning](Node-Commissioning-Guide.md) or [Bridge commissioning](Bridge-Commissioning-Guide.md) for powered testing. Measure actual sleep/awake current and battery operation only after initial awake qualification.

## 5. Outstanding hardware engineering

Confirm exact part numbers/module variants, actual pull-up network, capacitor value/rating, wiring diagram/netlist for any assembled Bridge variation, on-board RTC backup circuit, battery power-path behavior, long sensor cables, cold conditions, ADC input performance, enclosure and RF link performance. Both original layouts are retained as source images, not evidence of complete hardware qualification.
