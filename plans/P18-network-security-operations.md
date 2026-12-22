# P18 · PH16 Network and security operations

**Status:** Ready to start; slices below (corpus `0.169.7`).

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

## Slices

Ready to run; the shared rules are in P07, "Ready slices".

### CS05 — Wi-Fi and the home network

- **Status:** todo
- **Who:** agent
- **Needs:** a host with Wi-Fi in use for the measured samples. The
  bosgame radio was down in W93, so use slowhp or toughbook, or label
  the samples as invented.
- **Reader can then:** say which step failed when "the Wi-Fi is broken":
  radio, access point, address, route, name lookup or the far end.
- **Claim:** the pages below, `knowledge/networking/index.html`, the
  Wi-Fi glossary entry, new bibliography pages, version files, ROADMAP,
  this plan and `work/`.
- **Pages (new, under knowledge/networking/):**
  1. wi-fi.html — radio, bands, channels, signal, association and
     security, and what a signal number means.
  2. home-network.html — what the router does, DHCP, NAT, IPv6 at home,
     guest networks, and the settings worth changing.
  3. wi-fi-problems.html — the ordered checks, with a symptom, cause and
     check table.
- **Sources:** IEEE 802.11 (bibliography entry exists), RFC 4861, 4862
  and 8200 (entries exist), RFC 2131, iw(8), nmcli(1), resolvectl(1).
- **Exercise:** read-only checks in order with `nmcli`, `iw dev`,
  `ip route`, `resolvectl query` and `ping`, against a set of recorded
  outputs where one step has failed; the reader names the step. Remove
  real network names and addresses from every sample.
- **Leave out:** VPNs, firewalls, packet capture (next P18 slices).
  Link the connections page and the networking/setup series; do not
  repeat them.
- **Done when:** each recorded failure has one answer that the reviewer
  reaches from the page alone; no sample identifies a real network;
  lint and corpus-check pass; the reviewer block is filled.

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
