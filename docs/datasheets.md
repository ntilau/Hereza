# Datasheets & Hardware References

This document collects datasheet and manual locations for the Hereza BOM.

## Bill of Materials — Datasheet Links

| # | Item | Example part | Datasheet / Manual URL | Notes |
|---|------|--------------|------------------------|-------|
| 1 | Compute board | K3-CoM260 Developer Kit | https://cdn-resource.spacemit.com/file/product/K3/k3_com260_ds_en.pdf | M.2 2280 M-Key + M.2 2230 M-Key, 1× GbE, 9–19V DCIN |
| 1a | K3-CoM260 Dev Kit User Guide | K3-CoM260 Developer Kit | https://docs.bit-brick.com/docs/k3_com260/com260_user_guide | Carrier board details, M.2 slots, power input |
| 1b | K3-CoM260 Brief | K3-CoM260 Developer Kit | https://cdn-resource.spacemit.com/file/product/K3/K3-CoM260_brief_en.pdf | Product overview |
| 2 | NVMe SSD — Slot 1 | Kingston NV3 1 TB (SNV3S/1000G) | _TBD_ | M.2 2280 M-Key, PCIe 4.0 x4 |
| 2b | NVMe SSD — Slot 1 (alt) | WD Blue SN580 1 TB | _TBD_ | M.2 2280 M-Key, PCIe 4.0 x4 |
| 3 | NVMe SSD — Slot 2 | Kingston NV3 2230 1 TB | _TBD_ | M.2 2230 M-Key, PCIe 4.0 x4 |
| 3b | NVMe SSD — Slot 2 (alt) | Corsair MP600 Mini 1 TB | _TBD_ | M.2 2230 M-Key, PCIe 4.0 x4 |
| 4 | M.2 mounting screw & standoff | _TBD_ | N/A | Typically M2×3 mm screw + matching standoff |
| 5 | Thermal pad / heatsink | Generic M.2 heatsink or thermal pad kit | _TBD_ | Cut to 2280 / 2230 size |
| 6 | Enclosure / case | To be designed (`hw/`) | N/A | Mechanical design pending |
| 7 | Power supply / adapter | To be specified | _TBD_ | Must match K3-CoM260 carrier input (12V/5A or 19V/2.37A DCIN) |
| 8 | USB install media | USB flash drive ≥ 8 GB | N/A | For Ubuntu 26.10 installer |

## K3-CoM260 Key Specs (from datasheet & user guide)

| Category | Specification | Source |
|---|---------------|--------|
| **Module** | K3-CoM260 SoM, RISC-V (SpacemiT K3 + X100 AI cores) | Datasheet p.1 |
| **CPU** | 8-core RISC-V, up to 2.4 GHz, 130K DMIPS | User guide |
| **AI** | 60 TOPS AI computing power | User guide |
| **Memory** | 2 × LPDDR5, 6400 MT/s, 8/16/32 GB options | User guide |
| **Storage (onboard)** | UFS 2.2, 128/256 GB | User guide |
| **Expandable storage** | M.2 2280 M-Key + M.2 2230 M-Key (NVMe SSD) | User guide |
| **Wireless** | M.2 2230 E-Key, Wi-Fi 6 + BT 5.0 (RTL8852BE) | User guide |
| **Network** | 1 × RJ45 Gigabit Ethernet (10/100/1000M adaptive) | User guide |
| **PCIe** | 2 × M.2 M-Key connectors (PCIe 3.0) for 2280 & 2230 SSDs | User guide |
| **USB** | 4 × USB 3.0/2.0 Type-A + 1 × USB 3.0 Type-C OTG | User guide |
| **Power input** | 19V/2.37A (~45W) or 12V/5A (60W) DCIN | User guide |
| **Module dimensions** | 69.6 × 45.0 × 1.2 mm | Datasheet p.33 |
| **Baseboard dimensions** | 100 × 70 mm | User guide |
| **Connector** | 260-pin SODIMM gold finger | Datasheet p.33 |
| **Operating temp** | -25 to 105 °C | Datasheet p.36 |
| **Storage temp** | 0 to 35 °C (kit) | Datasheet p.36 |
| **FAN** | PWM + TACH support | Datasheet p.34 |
| **OS support** | Bianbu, Ubuntu | User guide |

## Suggested search queries (for SSD datasheets)

- `Kingston NV3 1TB NVMe datasheet pdf`
- `WD Blue SN580 1TB datasheet pdf`
- `Corsair MP600 Mini 1TB datasheet pdf`

## Distributors with open datasheets

- DigiKey
- Mouser
- Tweakers Pricewatch (NL/BE)
- RS Components

These often host manufacturer PDFs without a login wall.

## Cluster sizing implications

Based on the confirmed specs above, here are the key constraints for clustering Hereza units:

- **1 GbE port per node** — cluster network is bounded to 1 Gbps per node; a 24-port 1 GbE switch supports ~24 nodes, uplink becomes the bottleneck
- **45–60W per node** — a 15A/120V circuit (~1800W) supports ~30 nodes at 60W, less with switch/PDU overhead
- **100 × 70 mm baseboard** — compact, high rack density possible with custom enclosure (`hw/`)
- **No BMC/IPMI** — remote power cycling requires smart PDU or external solution at scale
- **1 M.2 E-Key slot free** (if not using Wi-Fi) — could add a 2.5GbE/10GbE PCIe card for faster cluster networking

## Sources

- [K3-CoM260 Datasheet (PDF, SpacemiT)](https://cdn-resource.spacemit.com/file/product/K3/k3_com260_ds_en.pdf)
- [K3-CoM260 Brief (PDF, SpacemiT)](https://cdn-resource.spacemit.com/file/product/K3/K3-CoM260_brief_en.pdf)
- [K3 CoM260 Development Kit User Guide (Bit-Brick)](https://docs.bit-brick.com/docs/k3_com260/com260_user_guide)
- [K3 CoM260 Kit product page (SpacemiT)](https://www.spacemit.com/community/development-kit/k3-com260)
- [K3 CoM260 Kit — RuyiSDK Board Docs](https://boards.ruyisdk.org/en/boards/CoM260_Kit/)
