# Datasheets & Hardware References

This document collects datasheet locations for the Hereza BOM. Fill in the direct PDF URLs as you locate them.

## Bill of Materials

| # | Item | Example part | Datasheet URL | Notes |
|---|------|--------------|---------------|-------|
| 1 | Compute board | K3-CoM260 Developer Kit | _TBD_ | Confirm M.2 keying (M-Key), PCIe lane allocation, power input, NIC count/speed |
| 2 | NVMe SSD — Slot 1 | Kingston NV3 1 TB (SNV3S/1000G) or WD Blue SN580 1 TB | _TBD_ | M.2 2280 M-Key, PCIe 4.0 x4 |
| 3 | NVMe SSD — Slot 2 | Kingston NV3 2230 1 TB or Corsair MP600 Mini 1 TB | _TBD_ | M.2 2230 M-Key, PCIe 4.0 x4 |
| 4 | M.2 mounting screw & standoff | _TBD_ | N/A | Typically M2×3 mm screw + matching standoff |
| 5 | Thermal pad / heatsink | Generic M.2 heatsink or thermal pad kit | _TBD_ | Cut to 2280 / 2230 size |
| 6 | Enclosure / case | To be designed (`hw/`) | N/A | Mechanical design pending |
| 7 | Power supply / adapter | To be specified | _TBD_ | Must match K3-CoM260 carrier input |
| 8 | USB install media | USB flash drive ≥ 8 GB | N/A | For Ubuntu 26.10 installer |

## Suggested search queries

- `K3-CoM260 datasheet pdf`
- `Kingston NV3 1TB NVMe datasheet pdf`
- `WD Blue SN580 1TB datasheet pdf`
- `Corsair MP600 Mini 1TB datasheet pdf`

## Distributors with open datasheets

- DigiKey
- Mouser
- Tweakers Pricewatch (NL/BE)
- RS Components

These often host manufacturer PDFs without a login wall.

## Key specs to confirm before clustering

- **NIC count & speed per board** — bounds switch ports and uplink bandwidth
- **Power input (voltage & connector)** — determines PSU selection and per-node wattage
- **M.2 slot keying & PCIe lanes** — confirms SSD compatibility
- **Physical dimensions** — determines enclosure and rack density
