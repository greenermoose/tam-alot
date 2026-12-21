# P23 · PH21 Hardware depth: the machine on the desk

**Status:** Proposed (corpus `0.170.0`), awaiting Fred's decision. Not
in the phase order Fred accepted on 2026-12-21. Written in W67 because
the goal includes the workstation's hardware, and R4 and P07–P22 do not
cover it as a subject.

## Goal

The reader understands the physical machine as well as its software:
what each component does, how it is built, how fast it is and why, and
how to read its state on their own computer.

## Why a phase

Volume 1 has 43 hardware pages, mostly foundations (matter, circuits,
digital logic, clocks), displays, signals, lifecycle and energy, with
one page each for computer architecture, the instruction cycle and GPU
architecture. R4 counted the hardware shelf among the covered areas and
listed none of the gaps below. P17 covers how the kernel drives devices
(the device model, drivers, power, storage health), not the devices
themselves. Without this phase, a reader could become an expert on the
kernel's view of an NVMe drive while knowing nothing of the flash
inside it.

## Versions

Assigned at landing (P07). Work items, each one slice:

- **Processor microarchitecture.** Pipelines, out-of-order execution,
  branch prediction, the cache hierarchy and coherence, SIMD, and
  speculative execution with its vulnerabilities and mitigations. Show
  state with `lscpu`, `/proc/cpuinfo` flags and
  `/sys/devices/system/cpu/vulnerabilities/`.
- **Memory.** DRAM cells and refresh, channels and ranks, ECC, NUMA,
  the memory controller, the IOMMU and DMA. Show state with
  `/proc/meminfo`, `/sys/devices/system/node/` and the IOMMU groups.
- **Storage devices.** NAND flash cells, the flash translation layer,
  wear and write amplification, TRIM, NVMe queues against SATA's
  single queue, and spinning disks for comparison. P17 keeps
  filesystems and SMART reporting.
- **Buses and links.** PCIe lanes, generations, link training and
  bandwidth arithmetic; USB generations, power delivery and USB4 and
  Thunderbolt tunnelling. Show negotiated speed and width with
  `lspci -vv` and `/sys/bus/usb/devices/`.
- **Firmware and the embedded controller.** UEFI as a program, ACPI
  tables and methods, the embedded controller (fans, keyboard,
  battery), and microcode. P17 keeps boot trust.
- **Sensors, batteries and thermals.** hwmon sensors, battery fuel
  gauges and wear, charge thresholds, and the thermal path from die to
  fan. Give quantities from real Tamlinux laptops and desktops.
- **The devices people touch.** Keyboard matrices and HID, touchpads,
  audio codecs (HDA), webcams (UVC), Wi-Fi and Bluetooth radios as
  hardware. Link to P14 and P15 for how each is used.
- **Read your own machine.** One capstone page that inventories a
  workstation from `/sys`, `/proc`, `lspci`, `lsusb` and `dmidecode`
  and explains every line. It links to each page above.

## Acceptance

- Each item has at least one page whose expert section passes the
  standard in `docs/corpus-pedagogy.md` on non-author review. That
  includes a "where it runs" grounding with read-only commands and at
  least one quantity predicted and then measured on named hardware.
- Each page cites the governing specification or datasheet (PCI-SIG,
  USB-IF, JEDEC, NVM Express, UEFI and ACPI, or vendor manuals) as a
  primary source, dated where it can go stale.
- Every command is read-only, needs no root unless it says so, and
  prints what the page shows, or the page labels the output as
  invented.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added. `dmidecode` needs root; pages show the non-root `/sys`
alternative first.

## Risks

- Overlap with P17. P17 owns what the kernel does with a device; this
  phase owns the device. Each page links the other side.
- Numbers that go stale (bus generations, cache sizes). Date them and
  give the specification revision.
- Facts about one vendor presented as general. Name the part a
  measurement came from.

## Open points

- For Fred: accept this phase, and where it goes in the order. The
  proposal is after PH09 (P11), beside PH15 (P17), and before PH19
  (P21) and the release gate.
