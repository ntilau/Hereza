# Hereza — RISC-V Server

Repository for the hardware design of a compact RISC-V server built around the **K3-CoM260 Developer Kit** with mirrored NVMe storage.

## Overview

Hereza is an open hardware design for a small-form-factor RISC-V server. The design targets:

- **Compute:** K3-CoM260 Developer Kit (RISC-V compute board, 32 GB LPDDR5, 128 GB UFS)
- **Storage:** Two M.2 NVMe SSDs in RAID 1 mirror (one 2280, one 2230)
- **Form factor:** Compact, single-board server enclosure design

## Hardware Bill of Materials

| Slot | Component | Example part | Est. price |
|------|-----------|--------------|------------|
| Compute board | K3-CoM260 Developer Kit | 32 GB LPDDR5 + 128 GB UFS | ~$595 / ~€550–€670 landed (EU VAT & shipping) |
| Slot 1 | M.2 2280 M-Key PCIe 4.0 NVMe SSD, 1 TB | Kingston NV3 1 TB or WD Blue SN580 1 TB | ~€140–€155 |
| Slot 2 | M.2 2230 M-Key PCIe 4.0 NVMe SSD, 1 TB | Kingston NV3 2230 1 TB or Corsair MP600 Mini 1 TB | ~€145–€165 |

### Storage note

For the RAID 1 mirror, using two **different SSD models or batches** (e.g., the 2280 + 2230 pair above) reduces the risk of simultaneous wear-out failure, since drives of the same model/batch tend to reach end-of-life around the same time.

## Repository structure

```
.
├── README.md        # This file
├── hw/              # Mechanical design files (enclosure, mounting)
├── pcb/             # Carrier board / interposer design (if any)
├── fw/              # Firmware, bootloader, and BMC sources
├── docs/            # Assembly guides, pinouts, schematics
└── config/          # BIOS/UEFI and OS provisioning examples
```

## Getting started

1. Source the compute board and two NVMe SSDs per the BOM above.
2. Install both SSDs into the M.2 slots on the K3-CoM260 carrier.
3. Configure the two drives as a RAID 1 mirror at the OS/firmware level.
4. Flash the RISC-V bootloader and provision the root filesystem onto the mirrored array.

## License

Open hardware design. Licensed under the MIT License — see `LICENSE`.

## Software — RAID 1 on Ubuntu 26.10

### Step 1: Install Ubuntu & verify drives

1. Install Ubuntu 26.10 onto the onboard 128 GB UFS (`sda` — KINGSTON) as normal.
2. Once booted, confirm both 1 TB NVMe drives are visible and clean:

   ```bash
   lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINT
   ```

   You should see `nvme0n1` and `nvme1n1` at ~931.5 GB each with no mounted partitions.

### Step 2: Wipe existing signatures & create the RAID 1 array

1. Install `mdadm` and clear any factory partition tables on both drives:

   ```bash
   sudo apt update && sudo apt install -y mdadm
   sudo wipefs -a /dev/nvme0n1 /dev/nvme1n1
   ```

2. Build the RAID 1 array using metadata version 1.2 (initial background mirroring starts immediately; you can proceed while it syncs):

   ```bash
   sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/nvme0n1 /dev/nvme1n1
   ```

### Step 3: Format & mount the mirrored volume

1. Create an ext4 filesystem on `/dev/md0` and mount it (e.g. at `/mnt/raid1` or `/srv`):

   ```bash
   sudo mkfs.ext4 -F /dev/md0
   sudo mkdir -p /mnt/raid1
   sudo mount /dev/md0 /mnt/raid1
   ```

### Step 4: Make the array persistent across reboots

1. Save the array UUID to `/etc/mdadm/mdadm.conf` and update the initramfs so Ubuntu assembles `/dev/md0` automatically on boot:

   ```bash
   sudo mdadm --detail --scan | sudo tee -a /etc/mdadm/mdadm.conf
   sudo update-initramfs -u
   ```

2. Add the mount entry to `/etc/fstab` using the filesystem's UUID (safer than `/dev/md0` if device numbering ever shifts):

   ```bash
   echo "UUID=$(sudo blkid -s UUID -o value /dev/md0) /mnt/raid1 ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
   ```

3. Verify your configuration before rebooting:

   ```bash
   sudo mount -a
   cat /proc/mdstat
   ```

### Essential RAID 1 maintenance commands

- Check sync progress & drive health: `cat /proc/mdstat` or `sudo mdadm --detail /dev/md0`
- Enable periodic TRIM (recommended for NVMe longevity):

  ```bash
  sudo systemctl enable --now fstrim.timer
  ```

- Replace a failed drive:

  ```bash
  sudo mdadm --manage /dev/md0 --fail /dev/nvme1n1 --remove /dev/nvme1n1
  # Swap physical SSD, wipe it, then re-add:
  sudo mdadm --manage /dev/md0 --add /dev/nvme1n1
  ```

### Step 5: LUKS full-disk encryption on top of the mirror

LUKS encryption is required for data at rest on the RAID 1 volume. Layer it on top of `/dev/md0`.

1. Initialize the LUKS device (choose a strong passphrase):

   ```bash
   sudo cryptsetup luksFormat /dev/md0
   ```

2. Open the LUKS device, mapping it to `/dev/mapper/raid1-crypt`:

   ```bash
   sudo cryptsetup open /dev/md0 raid1-crypt
   ```

3. Create a filesystem on the mapped device and mount it:

   ```bash
   sudo mkfs.ext4 -F /dev/mapper/raid1-crypt
   sudo mkdir -p /mnt/raid1
   sudo mount /dev/mapper/raid1-crypt /mnt/raid1
   ```

4. Make the mapping persistent. Add an entry to `/etc/crypttab` using the LUKS UUID:

   ```bash
   echo "raid1-crypt UUID=$(sudo blkid -s UUID -o value /dev/md0) none luks,discard" | sudo tee -a /etc/crypttab
   sudo update-initramfs -u
   ```

5. Update `/etc/fstab` to mount the decrypted device at boot:

   ```bash
   echo "/dev/mapper/raid1-crypt /mnt/raid1 ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
   ```

6. Verify before rebooting:

   ```bash
   sudo mount -a
   cat /proc/mdstat
   sudo cryptsetup status raid1-crypt
   ```

With this stack, the physical NVMe drives are mirrored by RAID 1 and the mirrored volume is encrypted with LUKS: a drive failure is tolerated by the mirror, and the data on either drive is unreadable without the LUKS passphrase.

## Contributing

This is a greenfield design repository. Issues and pull requests are welcome for mechanical improvements, storage tiering, and power/thermal refinements.

## Detailed Bill of Materials

| # | Item | Qty | Specification | Example part | Supplier / source | Est. unit price | Est. total | Notes |
|---|------|-----|---------------|--------------|-------------------|-----------------|------------|-------|
| 1 | Compute board | 1 | K3-CoM260 Developer Kit, RISC-V, 32 GB LPDDR5, 128 GB UFS onboard | K3-CoM260 Developer Kit | K3 distributor (~€550–€670 landed incl. EU VAT & shipping) | ~$595 / ~€550–€670 | ~$595 / ~€550–€670 | Primary compute & carrier; provides both M.2 slots |
| 2 | NVMe SSD — Slot 1 | 1 | M.2 2280 M-Key, PCIe 4.0 x4, NVMe, 1 TB | Kingston NV3 1 TB or WD Blue SN580 1 TB | Tweakers Pricewatch / retailer | ~€140–€155 | ~€140–€155 | RAID 1 member A |
| 3 | NVMe SSD — Slot 2 | 1 | M.2 2230 M-Key, PCIe 4.0 x4, NVMe, 1 TB | Kingston NV3 2230 1 TB or Corsair MP600 Mini 1 TB | Tweakers Pricewatch / retailer | ~€145–€165 | ~€145–€165 | RAID 1 member B; different model/batch from Slot 1 recommended |
| 4 | M.2 mounting screw & standoff | 2 | M.2 screw (typically M2×3 mm) + matching standoff | Included with carrier or SSD | Included / hardware store | ~€0–€2 | ~€0–€4 | Verify standoff height matches 2280 and 2230 lengths |
| 5 | Thermal pad / heatsink | 2 | M.2 SSD thermal interface, cut to 2280 / 2230 size | Generic M.2 heatsink or thermal pad kit | Electronics supplier | ~€5–€12 | ~€10–€24 | Recommended under sustained NVMe load |
| 6 | Enclosure / case | 1 | Compact server enclosure, fits K3-CoM260 + 2× M.2, ventilation | To be designed (`hw/`) | Custom / 3D print / off-the-shelf | TBD | TBD | Mechanical design pending |
| 7 | Power supply / adapter | 1 | Matches K3-CoM260 carrier input (verify voltage & connector) | To be specified | Distributor | TBD | TBD | Confirm carrier power requirements |
| 8 | USB install media | 1 | USB flash drive ≥ 8 GB for Ubuntu 26.10 installer | Any reliable USB stick | Retailer | ~€5–€10 | ~€5–€10 | Used to install Ubuntu onto the 128 GB UFS |
| | | | | | | | **Estimated total** | **~€855–€1,140** (excl. enclosure, PSU, shipping/VAT variance) |

### Purchasing guidance

- **EU sourcing:** Use Tweakers Pricewatch (NL/BE) or equivalent regional comparison for the SSDs to land the best price per model.
- **RAID 1 wear-out tip:** Buy the two SSDs from different models or different batches (e.g., one 2280 and one 2230). Drives of the same model/batch tend to reach end-of-life around the same time, so mixing reduces the risk of simultaneous wear-out failure.
- **Verify before ordering:** Confirm the K3-CoM260 carrier's M.2 keying (M-Key), PCIe lane allocation, power input, and supported SSD dimensions before purchasing the enclosure and PSU.

### Excluded / to-be-specified

- Enclosure mechanical design (see `hw/`)
- Carrier power input & PSU selection
- Optional: LUKS passphrase storage / TPM binding
- Optional: UPS or redundant power

## Resources & links

### Software installation

- **Ubuntu 26.10** — download and installation guide: https://ubuntu.com/download/server
- **mdadm (Linux Software RAID)** — official man page and usage: https://man7.org/linux/man-pages/man8/mdadm.8.html
- **cryptsetup / LUKS** — full-disk encryption setup: https://gitlab.com/cryptsetup/cryptsetup/-/wikis/Home
- **TRIM / fstrim for NVMe** — periodic TRIM setup: https://help.ubuntu.com/community/Installation/UEFI-and-BIOS (see storage/encryption sections)

### Hardware references

- **K3-CoM260 Developer Kit** — vendor product page and carrier documentation (confirm M.2 keying, PCIe lanes, power input before ordering)
- **Tweakers Pricewatch** — SSD price comparison (NL/BE): https://tweakers.net/pricewatch/

### Related

- `hw/` — enclosure mechanical design (pending)
- `fw/` — RISC-V bootloader and firmware sources (pending)
- `docs/` — assembly guides, pinouts, schematics (pending)

## Cluster Architecture

There is **no hard cluster limit** in the current Hereza design. How many units you can cluster depends on the K3-CoM260 carrier's I/O specs, power budget, and physical constraints — all of which need to be confirmed from the datasheet (`docs/datasheets.md`).

### Constraints to confirm before clustering

| Constraint | What to check on the carrier |
|---|---|
| **Network** | How many Ethernet ports per board, and at what speed (1GbE / 2.5GbE / 10GbE)? This bounds switch ports and uplink bandwidth. |
| **Storage networking** | If you want shared/networked storage beyond local RAID 1, you'll need NICs capable of NFS/iSCSI/Ceph traffic. |
| **Power** | Per-node PSU wattage × node count must stay under your PDU/breaker capacity. |
| **Physical space & cooling** | Enclosure size (from `hw/`) determines how many fit per rack/U; thermal design determines sustainable heat density. |
| **Out-of-band management** | The dev kit likely lacks BMC/IPMI — at scale, remote power cycling and console access become painful. |

### Suggested cluster sizes

- **Small HA / edge cluster:** 3–7 nodes — enough for quorum, replication, and rolling updates
- **Scale-out:** 10+ nodes — requires switch ports and power/thermal headroom
- **Large scale:** Usually implies moving to rack-mount servers with redundant networking and BMC

### Recommended topology

1. **Network:** One data NIC per node connected to a cluster switch; optionally a second NIC for management/storage traffic.
2. **Storage:** Local RAID 1 + LUKS on each node (as documented in the SW section). For shared storage, layer Ceph, GlusterFS, or NFS over the network.
3. **Orchestration:** Kubernetes (k3s/microk8s), Docker Swarm, or bare-metal Ansible — pick based on operational familiarity.
4. **Power:** One PSU per node, fed from a PDU with breaker headroom for peak draw.

### What to decide before picking a number

1. How many NICs does each Hereza node have, and at what speed?
2. What orchestration will you run (Kubernetes, Docker Swarm, Ansible)?
3. What is your power budget per rack/U?
4. Do you need out-of-band management (BMC/IPMI)?

Once you have the K3-CoM260 datasheet, fill in `docs/datasheets.md` and revisit this section to size the cluster concretely.
