# P09 · PH07 Tamlinux user core

**Status:** Not started (corpus `0.169.7`).

## Goal

A reader can install, configure and run Tamlinux expertly from the Guide
alone. Baseline: about 29 Tamlinux pages across both volumes; `tam-last`
named on none.

## Versions

Assigned at landing. Work items, each sourced from the owning repository:

- **Install, deepened.** `tamlinux/install.html` and its blocker pages
  are in tam-bud: add verification and recovery from a failed install
  there, and the learner and expert depth here.
- **Tags, workspaces and monitor sets.** The tag model, applied tags,
  window sets and whole-set switching across monitors (Meta+N selects a
  monitor set, not a workspace number), with worked examples. Builds on
  the W52 workspaces section.
- **Keybindings and configuration reference.** Generated or checked
  against each component's `keys/keybindings.md` and shipped defaults;
  file locations, overrides, reset.
- **tam command family reference.** User-facing commands, flags, exit
  codes, scripting contract; finishes what C2 began on
  `desktop/commands.html`.
- **Upgrade and rollback.** Cultivar and component versions, candidates
  and the Test, Run and Release stages as a reader meets them, and
  returning to an earlier working state.
- **Everyday workflows.** Link the existing desktop task pages into a
  Tamlinux way of working instead of duplicating them.

## Acceptance

- Every page linking to an install or reference page resolves.
- A scripted walkthrough (preferred) or a tester following only Guide
  pages reaches a working desktop; blockers are filed.
- The keybinding reference is checked mechanically against the shipped
  files.
- No Tamlinux concept named in the section lacks a page or glossary entry.
- `make lint` and `make corpus-check` pass in both volumes touched.

## Dependencies

None added.

## Risks

- Reference pages go stale as components move. Generate or check them
  from source; date what cannot be checked.
- Half the section is tam-bud's; claim there too.

## Open points

- Who runs the install walkthrough, and on which host.
