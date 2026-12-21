# P18 · PH16 Network and security operations

**Status:** Not started (corpus `0.169.7`).

## Goal

The reader can run and defend a real network, starting at home.

## Versions

Assigned at landing. Work items:

- Wi-Fi: standards, bands, roaming, drivers and firmware, weak links.
- Home network design: addressing, IPv6, segments, DNS operations and
  DNSSEC, DHCP, router setup.
- VPNs and remote access: WireGuard, SSH, overlays, NAT traversal.
- Firewalls and packet capture: nftables, tcpdump, Wireshark, reading
  a capture as evidence.
- TLS operations: certificates, ACME, key management.
- Sandboxing and supply chain: namespaces, seccomp, Landlock, package
  signing, SBOMs, dependency risk.
- Privacy and incident response: telemetry, threat modelling, finding and
  answering compromise, forensics basics.

## Acceptance

- Wi-Fi, IPv6, WireGuard, nftables, packet-capture and sandboxing pages
  exist (several are named on many pages today but taught on none).
- At least two capture exercises with sample data and model answers.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Builds on the network-setup curriculum plan in tam-bud
  (`docs/plans/network-setup-curriculum.md`); read it first.

## Open points

- None yet.
