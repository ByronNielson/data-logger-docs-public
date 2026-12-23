# Data Logger — Sensor Capability Catalog

**Document version:** 1.12.2  
**Date:** 2026-12-22 (CST)  
**Scope:** Installed sensor interfaces and reusable candidate characterization; no new qualification.  
**Baseline:** Node 0.1.26, Bridge 0.1.44, Website 0.1.4; internal qualification records.  
**Edition:** Public documentation copy; source history and internal qualification records are maintained separately. See the [public index](README.md).

## Current implemented sensor and storage capabilities

| Physical channels | Hardware / interface | Current disposition |
|---|---|---|
| 0 AHT temperature, 1 humidity | AHT20, I2C 0x38, 3.3 V | Implemented on Bridge and Node; new Node awake samples reported reaching website after RTC ground repair. |
| 2 BMP temperature, 3 pressure | BMP280, expected I2C 0x77 | Implemented; pressure requires paired contemporaneous raw temperature and enabling temperature; independent acquisition rates supported. |
| 10–25 | Optional DS18B20, D6 / GPIO43 | Implemented enumeration and persistent ROM mapping; hardware and long-cable qualification remain open unless recorded separately. External 5 V sensor supply with pull-up to 3.3 V for the XIAO input is the intended prototype approach; 4.7 kΩ typical, alternate 2 kΩ candidate requires actual bus validation. |
| 100 | Retired synthetic Test | Historical recordings only; no new sensor acquisition or configuration in the v0.1.27/v0.1.45/v0.1.7 candidates. |

Shared I2C GPIO5 SDA/GPIO6 SCL, 100 kHz, RTC address 0x68. Confirm actual pull-up configuration and every supply/ground net on the assembled board. Candidate sensors are listed separately below; conversion metadata and sensor restrictions are defined by current firmware and recorded with each recording. New prototype and future sensor candidates are not automatically implemented.

Bridge Node 0 now stages bounded PSRAM (up to 4096 records/channel) and durably commits per-channel SD journals at bridge upload interval or 75% staging; retention capacity/ring-stop applies to SD, not full RAM allocation. Node retains RTC RAM primary and grouped flash spill; both paths retain sample/paired-temperature identity until matching ACK. Local acquisition, storage transfer and networking are distinct; use current SD semantics instead of earlier RAM-only capacity and rejection descriptions. No firmware sensor type/channel IDs or conversion coefficients were changed by this documentation reconciliation.

Website v0.1.4 Delta compares any two selected same-measurement-type traces across nodes or sensor types (e.g. Dallas vs AHT temperature) with valid time alignment and derived values only; raw measurements/calibration remain unchanged.

## Current display defaults and channel identity

| Channel | Measurement | Default presentation |
|---|---|---|
| 0 | AHT20 temperature | °F, 1 decimal |
| 1 | AHT20 relative humidity | % RH, 1 decimal |
| 2 | BMP280 temperature | °F, 1 decimal |
| 3 | BMP280 pressure | inHg, 2 decimals |
| 10–25 | DS18B20 probes 1–16 | °F, 1 decimal |
| 100 | Retired synthetic Test | Count, legacy history only |

Only fitted/discovered compatible channels are offered. 4–9 and 26 reserved in the prior mapping. AHT20 and BMP280 together are current prototype; ENV-01 BME280 remains a candidate. Display decimals are not stored precision or accuracy. BMP pressure uses sensor-specific factory calibration plus paired raw temperature. User conversion context and raw values stored in CSV; source authority is each firmware's sensor_catalog.cpp and board_sensors.cpp plus website conversion code. Do not infer calibrated assembled-node accuracy or supported field ranges from manufacturer/candidate data.

## Candidate sensors (not implemented unless identified above)

### Purpose and usage
Catalog reusable sensing technologies by ID, capabilities, limitations, cost and evidence status. Application requirements specify needed performance; designers select candidates by catalog ID/version and test application fit. Ranges and prices are approximate unless explicitly documented by manufacturer for a specific part. A family-level entry must be narrowed to a part number before final selection.

### Candidate capability table
| ID | Sensor / technology | Measurement / detection | Nominal range | Coverage / resolution | Supply / operating current | Interface | Approx. hobbyist cost | Evidence / limits |
|---|---|---|---|---|---|---|---|---|
| TMP-01 | DS18B20 1-Wire | Temperature | −55 to +125°C | 9–12-bit selectable; ±0.5°C typical specified portion of range | 3–5.5 V; ~1–1.5 mA during conversion, low standby | 1-Wire | ~$1–$5, clones vary | Datasheet-class figures; clone provenance and probe lag matter |
| ENV-01 | Bosch BME280 | Temperature, RH, pressure | −40 to +85°C; 0–100% RH; 300–1100 hPa | Temperature ~±0.5°C at 25°C; RH ~±3%RH under stated conditions; pressure typical ±1 hPa absolute | 1.71–3.6 V chip; ~3.6 µA typical at 1 Hz in specified use | I²C / SPI | ~$3.50–$6 breakout | Bosch datasheet nominal; breakout current may differ; −50°F exceeds low-temp rating |
| MOT-01 | HC-SR501 PIR module | Human/thermal motion | ~3–7 m | ~110–120° nominal horizontal | Common modules 5–20 V; ~50–100 µA reported | Digital event | ~$1–$3 | Module and Fresnel lens vary; no stationary occupancy guarantee |
| MOT-02 | Panasonic PaPIRs family | Human/thermal motion, slight-motion variants | ~2–12 m, variant-dependent | Pattern/angle varies by lens; some ~90–110° | Microamp-class variants, some ~1–6 µA; supply model-dependent | Digital event | ~$5–$15 | Family-level placeholder, choose exact part before relying on specs |
| PRE-01 | Hi-Link LD2410C 24 GHz radar | Moving / near-stationary human presence | ~6 m nominal | ~120° horizontal / ~60° vertical nominal; sensitivity zones configurable | 5 V module, ~80 mA typical operating estimate | UART + digital presence | ~$3–$10 | Coverage and current are approximate; moving air/objects and walls can cause false triggers |
| VEH-01 | Magnetic vehicle detector / magnetometer | Nearby ferromagnetic vehicle | ~3–15 ft, installation/model dependent | Non-directional field disturbance | Model dependent | Analog / digital | Varies | Roadway vehicles within field may trigger; range must be field tested |
| BEAM-01 | Commercial retroreflective photoelectric | Object interrupts emitter-reflector beam | Models commonly span ~10–30+ ft | Narrow beam, model-specific | Often tens of mA; model-specific | Digital switching | ~$15–$50+ | Industrial units may not support fast power cycling; optics can foul |
| BEAM-02 | DIY pulsed modulated IR retroreflective (concept) | Beam interruption | **20 ft desired; not demonstrated** | Optical geometry and alignment TBD | Duty-cycled target; startup/peak/average current TBD | Digital / MCU sampled | **Target <$5–$10 parts; unverified** | Full sun, winter conditions, reflector, modulation and reliable battery life untested |
| RNG-01 | Laser time-of-flight distance module; Waveshare TOF MINIF family candidate | Absolute distance to reflective target; change/event detection derived from successive readings | **5/10/20 m classes sought; exact 20 m variant and conditions to verify** | Advertised ~3° FOV and up to ~30 Hz for candidate; accuracy/precision, minimum range and sunlight performance require datasheet/bench confirmation | Candidate reported ~170 mW operating; supply voltage, peak/idle current, startup and power gating to verify | UART candidate; voltage levels/protocol to verify | **Target $10–$15; family reported ~$9–$20, variant-dependent; not verified current price** | **Exploratory only.** Candidate reported −20 to +70°C; fails −30°F project cold target. Test reflective/dark targets, ambient sun, fog/snow/rain, optics contamination, beam geometry, response latency and missed returns. Do not assume rated maximum range outdoors. |

### Laser rangefinder characterization plan (RNG-01)
- **Purpose:** characterize a reusable distance sensor, not choose a driveway mounting arrangement. Both across-driveway and down-driveway placement are possible later applications.
- **Record by exact module/firmware:** manufacturer, part/version, wavelength and eye-safety classification, supply/logic voltage, UART frame format, cost/date, min/max range, resolution, repeatability, accuracy, beam divergence, operating temperature, update rate, latency, startup-to-first-valid, and active/idle/sleep current.
- **Bench tests:** fixed targets at 0.5, 1, 2, 5, 10, 15, 20 m where within rated range; multiple target reflectivities and angles; compare reference distances and record invalid-return rate and variation.
- **Environment tests:** indoors versus direct sunlight, cold-weather operation down toward −30°F, precipitation/fog, lens frost/condensation and dirty optics.
- **Dynamic tests:** moving targets, sustained 30 Hz validity, time to detect and clear, false positives, and power-cycle startup time.
- **Status:** candidate added to library; no verified bench measurements and no application-specific approval.

### PIR tube aperture geometry reference
Point-aperture model, 1-inch clear opening, lens recess L; angle = 2 atan(0.5/L). Real Fresnel optics differ.

| Tube length / recess | Nominal total angle | Qualitative sensitivity / range concern |
|---|---:|---|
| 1 in | 53.1° | Some zones blocked; actual loss unknown |
| 2 in | 28.1° | More zones blocked; actual loss unknown |
| 3 in | 18.9° | Substantial obstruction possible; actual loss unknown |
| 4 in | 14.3° | Substantial obstruction possible; actual loss unknown |

### Point-target crossing times (seconds)
Geometry only: width = 2 × distance × tan(angle/2), speed 1 mph = 1.4667 ft/s. Actual PIR detection depends on Fresnel zones, contrast and processing.

| Angle | Distance | Width | 1 mph | 3 mph | 5 mph |
|---|---:|---:|---:|---:|---:|
| 14° | 5 ft | 1.23 ft | 0.84 s | 0.28 s | 0.17 s |
| 14° | 10 ft | 2.46 ft | 1.67 s | 0.56 s | 0.33 s |
| 14° | 15 ft | 3.68 ft | 2.51 s | 0.84 s | 0.50 s |
| 19° | 5 ft | 1.67 ft | 1.14 s | 0.38 s | 0.23 s |
| 19° | 10 ft | 3.35 ft | 2.28 s | 0.76 s | 0.46 s |
| 19° | 15 ft | 5.02 ft | 3.42 s | 1.14 s | 0.68 s |
| 28° | 5 ft | 2.49 ft | 1.70 s | 0.57 s | 0.34 s |
| 28° | 10 ft | 4.99 ft | 3.40 s | 1.13 s | 0.68 s |
| 28° | 15 ft | 7.48 ft | 5.10 s | 1.70 s | 1.02 s |
| 53° | 5 ft | 4.99 ft | 3.40 s | 1.13 s | 0.68 s |
| 53° | 10 ft | 9.97 ft | 6.80 s | 2.27 s | 1.36 s |
| 53° | 15 ft | 14.96 ft | 10.20 s | 3.40 s | 2.04 s |

### Retroreflective duty-cycle illustration
Assume 30 mA active current, 10 ms valid measurement window, zero sleep current; **not a measured commercial or DIY specification**.

| Sampling interval | Idealized sensor average current | Maximum sample delay |
|---|---:|---:|
| 0.10 s | 3.0 mA | 0.10 s |
| 0.25 s | 1.2 mA | 0.25 s |
| 0.50 s | 0.6 mA | 0.50 s |
| 1.00 s | 0.3 mA | 1.00 s |

Beam interruption time for a 15-ft vehicle at 5 mph is ~2.05 s, excluding optical edge effects. Pedestrian crossing can be much shorter. Startup time and power-cycle feasibility must be measured.

### Candidate selection / verification flags
- MOT-01 and MOT-02: Worth testing for low-power lateral motion; masking can narrow coverage but optical pattern unknown.
- PRE-01: Worth testing for presence with powered nodes; current too high for typical year-long primary-cell duty.
- VEH-01: Worth testing away from road; 10-ft road proximity raises false-trigger concern.
- BEAM-01: Commercial option but power, price and cold-weather performance may be limiting.
- BEAM-02: Promising cost/power exploration, **not yet a demonstrated sensor**.

### Provenance and open verification
Manufacturer reference: Bosch BME280 datasheet https://www.bosch-sensortec.com/media/boschsensortec/downloads/datasheets/bst-bme280-ds002.pdf ; other figures from exploratory engineering discussion, not individually verified against current model datasheets. Exact PaPIRs part, HC-SR501 board variant, LD2410C revision and retroreflective model remain unspecified. Future entries should record datasheet revision, ambient conditions, measured results, operating temperature, startup-to-valid-reading, off-state leakage and cost date.

Revision v1.0.0: Initial catalog established from October 31, 2026 discussion. No bench tests performed.

Revision v1.1.0 (2026-11-05): Added exploratory laser time-of-flight rangefinder candidate RNG-01 and characterization protocol. Previous v1.0.0 retained as predecessor.


### Additional laser ranging candidates (revision v1.2.0, 2026-11-05)

These are independent catalog entries; do not conflate specifications with RNG-01.

### RNG-02 — AliExpress 20-meter laser distance module (provisional)
- Listing: https://www.aliexpress.us/item/3256809575871704.html ; selected 20-meter variant.
- Customer review reports 3.3 V supply, UART 9600 baud, command-triggered readings, 3 Hz update rate, and Puya F030K28 MCU.
- Manufacturer/model identification, accuracy, operating/idle current, startup-to-valid reading, minimum range, FOV, laser safety and operating temperature are **not verified**.
- Evidence class: customer review, not manufacturer datasheet. Characterization required before design use.

### RNG-03 — Waveshare TOF Laser Range Sensor (D), 40-meter candidate
- Manufacturer product page: https://www.waveshare.com/product/modules/sensors/light-ranging/tof-laser-range-sensor-c.htm
- Published typical range: 0.05–40 m; typical accuracy ±3 cm; FOV 1°–2°; 905 nm laser.
- Interface: UART at 3.3 V logic, I²C up to 400 kbps, or complementary I/O (I/O does not provide distance); UART default 921600 baud. UART supports active query.
- Supply: 4.3–5.2 V. Active consumption: 250 mW (50 mA at 5 V), manufacturer nominal.
- Ambient light tolerance: up to 100,000 lux (manufacturer claim).
- Operating temperature: −10°C to +60°C, **does not meet −30°F project target**.
- Published update frequency, startup-to-first-valid reading, standby/off current, and power-cycle feasibility: **not yet verified**. Do not transfer RNG-01's 30 Hz specification.
- Manufacturer product family listing: approximately US$22.99–$24.99 for C/D options (variant price to confirm at purchase).
- Status: exploratory; no bench verification. Check manufacturer wiki/datasheet for refresh rate, startup timing and command protocol; test outdoors, dark targets, cold, and duty cycling.

Revision v1.2.0: Preserves v1.1.0; adds distinct RNG-02 and RNG-03 candidates with source/provenance and open verification fields. Earlier catalog revision retained internally.

## Verification

Use catalog ID, device/vendor revision and required range, accuracy, environmental limits, cadence, power, interface, cost and calibration for each application. Confirm physical sensor, pin assignment, actual measurement and failure behavior before adding a production capability. See [Hardware Guide](Hardware-Guide.md).

## Revision and evidence

This revision consolidates current procedures and source-confirmed information. Historical results remain in the internal version history with their original versions and evidence; no new functional test was executed.
