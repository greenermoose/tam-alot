# P17 · PH15 Systems depth

**Status:** Not started (corpus `0.169.7`).

## Goal

Under the desktop, the reader is an expert, not a visitor.

## Versions

Assigned at landing. Work items:

- Kernel internals: scheduler, memory, VFS, device model and drivers,
  modules, configuration.
- Filesystems: ext4, btrfs, XFS, ZFS; RAID and LVM; snapshots against
  backup; corruption and recovery; SMART and NVMe health.
- systemd: unit authoring, dependencies, journal forensics, timers.
- Boot trust: UEFI, Secure Boot, TPM and measured boot, initramfs,
  firmware updates with fwupd, recovery when trust breaks.
- Power and thermal: suspend and resume debugging, battery health,
  thermals, power measurement, older hardware.
- Tracing and performance: eBPF, ftrace, perf, whole-system method.
- Containers and VMs: namespaces, cgroups, Podman, QEMU/KVM, virtio.

## Acceptance

- Pages for the device model, at least three filesystems, unit authoring,
  Secure Boot/TPM, thermals and eBPF exist.
- Each cluster has a failure catalog with the log evidence for each
  failure.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Existing systems pages (scheduling, virtual memory, interrupts) are
  deepened, not duplicated.

## Open points

- None yet.
