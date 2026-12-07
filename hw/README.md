# hw/ — Mechanical Design

This directory holds the mechanical design files for the Hereza enclosure and mounting hardware.

## Contents (planned)

| File | Purpose |
|------|---------|
| `enclosure.scad` | Parametric OpenSCAD enclosure (reference only — adapt to your chassis) |
| `mounting.scad` | SSD / SoM mounting brackets and standoffs |
| `README.md` | This file |
| `*.step`, `*.stl` | Official vendor 3D models (drop them here when available) |

## Vendor 3D models

The following sources provide official or community 3D models for the K3-CoM260. Place any STEP/STL files you obtain into this directory:

| Source | Type | Link |
|--------|------|------|
| Printables — K3 CoM260 Case by James W7TXT | Community STL case | https://www.printables.com/model/1876566-spacemit-k3-com260-case |
| SpacemiT — K3-CoM260 hardware docs (PDF) | Official mechanical dimensions | https://cdn-resource.spacemit.com/file/product/K3/k3_com260_hw/k3-com260_kit_v02_20260306.pdf |
| Bit-Brick — K3 CoM260 docs | Carrier board overview | https://docs.bit-brick.com/docs/k3_com260/root_overview |

> I cannot distribute vendor STEP/STL files I do not hold rights to. Drop any official models you obtain from SpacemiT or Bit-Brick into this directory and update this table.

## Reference dimensions (from K3-CoM260 datasheet v1.3)

| Item | Dimension |
|------|-----------|
| SoM module | 69.6 × 45.0 × 1.2 mm |
| Baseboard | 100 × 70 mm |
| Connector | 260-pin SODIMM gold finger |
| M.2 Slot 1 | 2280 M-Key (22 × 80 mm) |
| M.2 Slot 2 | 2230 M-Key (22 × 30 mm) |
| M.2 E-Key (wireless) | 2230 (Wi-Fi 6 + BT 5.0) |
| Power input | 12V/5A or 19V/2.37A DCIN |
| Operating temperature | -25 to 105 °C |

## Building the OpenSCAD model

Install OpenSCAD (https://openscad.org), then:

```bash
openscad hw/enclosure.scad
```

Render → Export as STL. Adjust the parameters at the top of `enclosure.scad` for wall thickness, mounting holes, fan cutouts, and SSD clearance.

## Contributing mechanical improvements

Issues and pull requests are welcome for enclosure revisions, thermal design, and mounting brackets. All mechanical design files in this directory are licensed under the CERN-OHL v2 Strongly Reciprocal variant (see root `LICENSE`).
