# P14 · PH12 Senses: audio, printing, scanning, cameras

**Status:** Not started (corpus `0.169.7`). The W59 Sound cluster on
`desktop/commands.html` covers Tamlinux's own audio commands.

## Goal

Sound and paper work, and the reader understands the stacks under them.

## Versions

Assigned at landing. Work items:

- Audio stack: ALSA, PipeWire, WirePlumber, routing, latency, sample
  rates, Bluetooth audio, finding silence.
- Audio practice: recording, microphones, MIDI and DAW basics.
- Printing: the CUPS pipeline, IPP Everywhere, colour, duplex, queues.
- Scanning and OCR: SANE, document workflow, OCR quality, archival PDF.
- Cameras and video devices: webcams, capture, permissions, call quality.

## Acceptance

- PipeWire/WirePlumber, CUPS and scanning teaching pages exist (a
  PipeWire glossary page exists; no teaching page does).
- Each stack page has a symptom, cause and fix table and a read-only
  diagnostic sequence.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Overlap with existing desktop task pages; link them, do not duplicate.

## Open points

- None yet.
