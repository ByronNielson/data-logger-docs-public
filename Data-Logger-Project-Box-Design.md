# Data Logger — Configurable Project Box Design

**Version:** 1.4.1  
**Date:** 2026-12-09  
**Status:** Prototype design; CAD validated, physical print and screw fit pending.  
**Edition:** Public documentation copy.  
**Companion model:** `Data-Logger-Project-Box.scad`

## 1. Purpose and scope

Provide a reusable, parametrically sized, FDM-printable enclosure for prototype data logger electronics. The supplied reference photograph shows an open rectangular enclosure, four corner cover screw locations and a removable flat lid. The model follows that arrangement without copying unspecified dimensions from the photograph. The same source shall generate multiple box sizes without editing its geometry modules.

## 2. User-configurable requirements

All dimensions in the following table are entered in inches with 0.01-inch increments. The model rounds these dimensions to the nearest hundredth and converts them to millimeters (25.4 mm/in) for OpenSCAD geometry and STL export.

| Parameter | Default (in) | Definition |
|---|---:|---|
| Outside X | 3.50 | Left-to-right exterior length |
| Outside Y | 5.00 | Bottom-to-top exterior length in plan view |
| Outside Z | 2.00 | Assembled exterior height, excluding screw heads |
| Wall thickness | 0.10 | Also used for floor and cover thickness |
| Outside edge radius | 0.05 | Radius on exposed exterior edges; zero disables rounding |
| Lid recess | 0.05 | Depth of the locating lip into the enclosure; zero disables the lip |
| Post height | 0.40 | Board post height above the inside floor |
| X hole center-to-center spacing | 2.20 | Separation of the two X columns |
| Y hole center-to-center spacing | 3.20 | Separation of the two Y rows |
| X offset | 0.65 | Manual first board hole center from outside left edge; used when Center X is disabled |
| Y offset | 0.90 | Manual first board hole center from outside bottom edge; used when Center Y is disabled |

A Boolean Customizer checkbox enables or disables all four board mounting posts together; default enabled. Disabling the posts leaves the floor and all four cover bosses intact.

Two independent Boolean Customizer checkboxes, `Center X` and `Center Y` (`center_x`, `center_y`), default to enabled. With centering enabled on an axis, its effective offset is (outside dimension − post hole spacing) / 2. With centering disabled, its manually entered offset applies. The checkboxes do not rewrite the manual fields; re-enabling either axis immediately restores dynamic centering for that axis. Derived offsets are not rounded again, so a half-hundredth offset is retained when necessary for exact centering. The console reports effective offsets in inches when board posts are enabled. Manual values remain adjustable in 0.01-in increments.

## 3. Mechanical design

- Origin: outside lower-left corner in plan view, at the exterior bottom surface. Positive X goes right, positive Y goes toward the top of the plan, and positive Z goes upward from the floor.
- Box: rounded exterior corners, open top, uniform nominal wall and floor thickness. Body height equals outside Z minus wall thickness. Removable cover has the same exterior X and Y dimensions and plate thickness equal to wall thickness. A locating lip projects from its underside into the enclosure. No gasket, cable openings, ventilation, or sealing rating is included.
- Four cover bosses: each nominally 0.350 in (8.89 mm) diameter, extending from the interior floor to the cover seating plane and merged into adjacent walls. Each center is inset from the two nearest exterior edges by max(0.185 in, wall thickness + 0.100 in); default 0.200 in. The cover holes share those same centers. The bosses are circular cylinders before intersection with the walls.
- Four board bosses: each nominally 0.350 in diameter, extending from the inside floor by the configured post height. Using effective offsets after applying the independent centering controls, center coordinates are (X offset, Y offset), (X offset + X spacing, Y offset), (X offset, Y offset + Y spacing), and (X offset + X spacing, Y offset + Y spacing). The board rests on their top surfaces. The model rejects placements outside the inside floor, overlapping bosses, insufficient height, or invalid fastener dimensions.

### Outside edge radii

The `Box dimensions` Customizer group includes `edge_radius`, default 0.05 in (1.27 mm), with 0.01-in increments. The same radius applies to the four vertical exterior corners of each part, the exterior bottom perimeter of the body, and the exposed top perimeter of the installed lid. The compound corners have a spherical blend approximated by the OpenSCAD facet resolution. The cavity, boss positions, board coordinates, lip, and pilot holes remain unchanged. The enclosure retains its specified overall X, Y and assembled Z. Both mating surfaces remain flat with matching rounded plan outlines; the horizontal seam edges are intentionally not filleted to avoid a groove or reduced contact at the seam.

The allowable effective radius is zero through the wall thickness, inclusive; negative values or a radius larger than the wall thickness are rejected. This keeps the radiusing within the exterior wall/floor/cover envelope. A zero radius restores the square-edged v1.3.0 shape. With the default 0.10-in wall, the maximum effective radius is 0.10 in. For thinner walls, reduce the radius accordingly.

Both parts retain flat bed contact areas. The bottom fillet creates shallow overhangs in the first layers; assess slicer preview, first-layer adhesion and surface finish on the actual printer. A brim or different radius may be useful. No supports are intended by design, but physical printability has not been established.

### Cover locating lip

The `Cover locating lip` Customizer group contains `lid_recess` (default 0.05 in, 0.01-in increments) and `lip_clearance` (default 0.010 in per side, adjustable in 0.001-in increments). Set recess to zero to reproduce the previous flat lid. The lip is a rectangular perimeter rib with nominal width equal to the lesser of wall thickness and 0.08 in. Its outside edge is inset from the enclosure exterior by wall thickness plus the clearance. Circular corner reliefs, radius 0.175 in plus clearance, avoid the four cover bosses; the lid screw holes and seating plane remain unchanged. The lip does not add to the assembled outside Z. It reduces clearance only near the internal perimeter, not across the entire interior.

In the separate Cover output the outer lid face rests on the print bed and the lip projects upward; the Assembled preview flips the cover so the lip projects downward. A recess exceeding the cavity height is rejected. Tall board posts entering the reserved perimeter region are rejected; the PCB preview warns when it enters that region. The fit is nominal and must be verified on the actual printer. This is a locating feature, not a waterproof seal.

### Default derived dimensions

| Feature | Inches | Millimeters |
|---|---:|---:|
| Assembled exterior X × Y × Z | 3.50 × 5.00 × 2.00 | 88.90 × 127.00 × 50.80 |
| Body height | 1.90 | 48.26 |
| Cover plate thickness | 0.10 | 2.54 |
| Exterior edge radius | 0.05 | 1.27 |
| Lip recess depth | 0.05 | 1.27 |
| Lip width | 0.08 | 2.032 |
| Lip clearance per side | 0.010 | 0.254 |
| Lip nominal outside envelope (before corner reliefs) | 3.28 × 4.78 | 83.312 × 121.412 |
| Separate lid overall height | 0.15 | 3.81 |
| Nominal cavity X × Y × height (before bosses) | 3.30 × 4.80 × 1.80 | 83.82 × 121.92 × 45.72 |
| Board seating plane from exterior bottom | 0.50 | 12.70 |
| Board post diameter | 0.350 | 8.89 |

Default board hole centers in inches: (0.65, 0.90), (2.85, 0.90), (0.65, 4.10), (2.85, 4.10). Default cover centers: (0.20, 0.20), (3.30, 0.20), (0.20, 4.80), (3.30, 4.80).

### Default geometry drawing and prototype PCB overlay

![Dimensioned default enclosure with prototype PCB overlay](Data-Logger-Project-Box-Default-Geometry.svg)

The drawing is part of this versioned design and uses the actual default model coordinates. The prototype board is rectangular, 2.625 × 3.645 in (66.675 × 92.583 mm). The four holes are assumed symmetrically located at the corners on the fixed 2.20 × 3.20 in pattern. This yields center-to-edge distances of 0.2125 in along X and 0.2225 in along Y. Actual PCB thickness and hole diameter were not supplied; the preview assumes 0.063 in thickness (adjustable) and 0.150 in clearance holes (tracks cover clearance). The board sits directly on the post tops, at Z = 0.50 in by default.

| Feature | Default (in) |
|---|---:|
| PCB lower-left corner (X, Y) | (0.4375, 0.6775) |
| PCB upper-right corner (X, Y) | (3.0625, 4.3225) |
| PCB outline X × Y | 2.625 × 3.645 |
| PCB hole spacing X × Y | 2.20 × 3.20 |
| PCB hole center-to-edge X / Y | 0.2125 / 0.2225 |

**Default fit:** The prototype PCB and mounting pattern are centered in both axes. The PCB has 0.3375 in clearance from each X wall and 0.5775 in from each Y wall. The shortest distance from any cover boss center to the PCB rectangle is 0.53330 in, giving 0.35830 in nominal radial clearance (approximately 9.10 mm) from each 0.175-in-radius cover boss. The v1.1.0 interference is eliminated with the default centered placement. Centering applies to the mounting pattern; the fixed reference PCB is centered only if its hole spacing matches the configured spacing. Verify physical clearance before printing. The PCB is a reference object, not part of the printable enclosure.

## 4. Fasteners and fit

Both sets of bosses accept #6 sheet-metal self-tapping screws (nominal major diameter 0.138 in). The initial CAD pilot diameter is 0.120 in (3.048 mm), adjustable in 0.001-in increments to compensate for filament, printed-hole shrinkage and actual screw thread form. The cover plate has four 0.150-in (3.81 mm) clearance holes, also adjustable in 0.001-in increments; screws pass freely through the cover and form threads in the bosses, rather than threading into the cover.

Cover pilot depth is 0.50 in or the available height above the interior floor, whichever is less. Board pilot depth equals the post height. Both are blind to preserve the exterior floor. Use pan-head screws and select length based on cover or board thickness and usable pilot depth, including the screw tip. Do not bottom out or drive a screw through the floor. A #6 × 3/8-in or 1/2-in pan-head screw is a reasonable initial cover trial at the default dimensions; check actual engagement. Board screw length must be selected for actual PCB thickness and post height.

The 0.120-in value is an engineering starting point, not a validated universal pilot size. Published Type AB guidance includes a 0.116-in hole for metal; plastic-specific thread-forming screws have different recommendations. Printed plastics and conventional sheet-metal screws are not equivalent to those test conditions. Print a test boss or trial box and adjust the pilot before production. Use sufficient perimeter walls around bosses, and hand-tighten without splitting or stripping them.

Reference: Fastener SuperStore, [Pilot Hole & Drill Bit Sizing Chart](https://www.fastenersuperstore.com/fastener-guides/pilot-hole-drill-bit-sizing-chart).

## 5. OpenSCAD operation

1. Open the companion SCAD file; use the Customizer panel.
2. Set box dimensions, outside edge radius, lid recess and board mounting post parameters. Leave Center X and Center Y checked for automatic centering, or uncheck either independently to use that axis’s manual offset. Read effective offsets from the OpenSCAD console. Save named Customizer presets for individual enclosures if desired.
3. Select `Both` to preview the box and cover side by side, or `Assembled` to check the closed dimensions. Do not export the assembled preview as a printable mesh; the contacting parts must be exported separately. Both is a layout preview, not a requirement to print both together.
4. The `Prototype PCB preview` checkbox shows the translucent fixed-size reference board in F5 when board posts are enabled and the body is visible. Its lower-left hole follows the effective X/Y offsets; the physical hole spacing remains fixed even if the post spacing changes. Preview console warnings identify misalignment, wall/boss interference, or insufficient height. F6 and STL exports exclude the PCB regardless of the checkbox.
5. Select `Box`, render with F6, and export STL. Select `Cover`, render again, and export its STL separately. Both export with their printable flat face on Z=0. The separate default footprints are 88.90 × 127.00 mm each.
6. Slice and print with the enclosure opening upward and the lid exterior face down, lip upward. Verify the lip slides into the box without forcing it. Verify board clearance, screw alignment, screw engagement and absence of cracking. Review the rounded bed-side perimeter for initial-layer overhang and adhesion; supports are not intended but the physical print has not been verified.

Customizer reference: [OpenSCAD User Manual — Customizer](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Customizer).

## 6. Verification and acceptance

| Test | Result |
|---|---|
| Default body STL render, OpenSCAD 2021.01 | Pass; 88.90 × 127.00 × 48.26 mm, watertight, one connected mesh |
| Default cover STL render | Pass; 88.90 × 127.00 × 2.54 mm, watertight, one connected mesh |
| Board posts disabled | Pass; body renders watertight, one connected mesh, unchanged exterior |
| Resized box (4.25 × 6.00 × 2.25 in, 0.12-in wall) | Pass; body renders watertight, one connected mesh |
| v1.0.0 invalid X offset (0.10 in) | Historical pass; assertion rejects board post outside usable floor |
| v1.1.0 default body and cover STL | Pass; watertight, one connected mesh each; triangle geometry identical to v1.0.0 |
| v1.1.0 F5 prototype overlay, former default offsets | Pass; collision warning identifies lower-left cover boss |
| v1.1.0 F5 overlay, X/Y offsets 0.60 in | Pass; no interference warnings |
| v1.2.0 default body and cover | Pass; watertight single connected meshes; exterior dimensions unchanged |
| Center X/Y enabled | Pass; effective offsets 0.65 / 0.90 in; no PCB warning in preview |
| Center X off, Center Y on | Pass; manual X 0.60, automatic Y 0.90 in |
| Center X on, Center Y off | Pass; automatic X 0.65, manual Y 0.70 in |
| Both centering controls off | Pass; manual X 0.60 / Y 0.70 in |
| Resized box, 4.25 × 6.01 in | Pass; offsets 1.025 / 1.405 in preserve exact centering |
| Board posts disabled | Pass; watertight body, exterior unchanged |
| Invalid manual X offset 0.10 in | Pass; assertion rejects board post outside usable floor |
| v1.3.0 default box and separate lid | Pass; watertight single connected meshes, 88.90 × 127.00 × 48.26 mm and 88.90 × 127.00 × 3.81 mm respectively |
| v1.3.0 recess disabled / 0.15-in recess | Pass; watertight single connected lids, height 2.54 / 6.35 mm |
| Default assembled dimensions / overlap | Pass; 88.90 × 127.00 × 50.80 mm; solid intersection of body and installed lid is empty; assembled view not a printable STL |
| Excessive recess (2.00 in) | Pass; assertion rejects recess exceeding cavity height |
| v1.4.0 default rounded box and cover, OpenSCAD STL | Pass; watertight single connected meshes, 88.90 × 127.00 × 48.26 mm and 88.90 × 127.00 × 3.81 mm |
| v1.4.0 default solid interference | Pass; body/installed cover intersection empty |
| v1.4.0 cover radius 0.10 in (maximum for default wall) | Pass; watertight single connected mesh, exterior bounds unchanged |
| v1.4.0 cover radius zero | Pass; same vertex set, volume and bounds as v1.3.0 cover |
| v1.4.0 radius 0.11 in with default wall | Pass; assertion rejects radius larger than wall |
| Physical printing, rounded-edge finish, lip fit, screw fit and PCB installation | Pending prototype evaluation |

## 7. Revision history

| Version | Date | Changes |
|---|---|---|
| 1.0.0 | 2026-12-09 | Initial configurable prototype enclosure and companion OpenSCAD model. |
| 1.1.0 | 2026-12-09 | Added dimensioned default geometry drawing, fixed-size preview-only prototype PCB, and fit diagnostics. Printable default geometry unchanged. |
| 1.2.0 | 2026-12-09 | Center board post pattern by default; add independent X/Y automatic centering controls, retain manual offset overrides, and revise default drawing. |
| 1.3.0 | 2026-12-09 | Add adjustable recessed lid locating lip, fit clearance and corner reliefs; revise cover orientation, drawing and acceptance tests. |
| 1.4.0 | 2026-12-09 | Add adjustable exterior edge radius to both parts; preserve flat seam and interior geometry; update dimensioned drawing and verification. |
