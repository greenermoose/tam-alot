# P09 · PH07 Tamlinux user core

**Status:** In progress. Install, deepened landed at corpus `0.172.0` (W73) and passed non-author review with corrections at `0.172.1`; accepted by Fred on 2026-12-22. Tags, workspaces and monitor sets authored at corpus `0.173.0` (W74) and accepted by Fred on 2026-12-21. Keybindings and configuration reference authored at corpus `0.174.0` (W75), reviewed pass with one correction at `0.185.1` (W88) and accepted by Fred on 2026-12-22. Tam command family reference authored at corpus `0.175.0` (W76), reviewed pass with corrections at `0.185.2` and accepted by Fred on 2026-12-22. Upgrade and rollback authored at corpus `0.176.0` (W77), reviewed pass with corrections at `0.185.2` and accepted by Fred on 2026-12-22. Everyday workflows authored at corpus `0.177.0` (W78), reviewed pass with corrections at `0.177.1` and accepted by Fred on 2026-12-22. First-week path authored at corpus `0.178.0` (W79), reviewed pass with corrections at `0.185.2` and accepted by Fred on 2026-12-22. Troubleshooting keyed to messages authored at corpus `0.179.0` (W80), reviewed pass with corrections at `0.185.2` and accepted by Fred on 2026-12-22. That was P09's last item. Fred read the troubleshooting page as a reader on 2026-12-22 and called it fine. Only the first-week walkthrough remains; it runs with the next clean install and holds up no other phase.

Reviews: W76, W77, W79 and W80 were reviewed pass with corrections at 0.185.2 (W89). Every slice has had a non-author review and Fred's acceptance.

## Goal

A reader can install, configure and run Tamlinux expertly from the Guide
alone. Baseline: about 29 Tamlinux pages across both volumes; `tam-last`
named on none.

## Versions

Assigned at landing. Work items, each sourced from the owning repository:

- **Install, deepened.** `tamlinux/install.html` and its blocker pages
  are in tam-bud: add verification and recovery from a failed install
  there, and the learner and expert depth here.
  **Done at 0.172.0 (W73), reviewed pass-with-corrections at 0.172.1:** install.html
  is a novice/learner/expert ladder sourced from Grow at `c259d25`;
  blocker pages link back to its verification and recovery sections.
- **Tags, workspaces and monitor sets.** The tag model, applied tags,
  window sets and whole-set switching across monitors (Meta+N selects a
  monitor set, not a workspace number — Meta plus a number, in set mode),
  with worked examples. Builds on the W52 workspaces section.
  **Authored at 0.173.0 (W74); accepted by Fred 2026-12-21:** the workspaces page
  novice section teaches monitor sets, the learner section gains a
  whole-set worked example and guarded Try it with a measured
  `msg desktop` sandbox sample, and the expert section gains the
  measured desktop reading and the desktop-mode helper layer. No literal
  Meta+N chord exists; on the measured host `msg binds` lists no
  desktop-cycle binding, only number-key tag views and Meta+Tab back.
- **Keybindings and configuration reference.** Generated or checked
  against each component's `keys/keybindings.md` and shipped defaults;
  file locations, overrides, reset.
  **Authored at 0.174.0 (W75):** the Volume 0 hotkeys expert section
  gains a chord reference table plus counts (151 keyboard binds, 5 mouse
  binds at tam-twig `844b0d2`), load order, override replacement in
  `bind_list_set` and reset by removal plus reload; the Volume 1
  configuration expert section gains file locations, publish-once
  defaults from `tam-session-init`, settings-recovery snapshots from
  `tam-settings-preserve`, and reset procedures. A new mechanical
  checker (`tools/check-keybinding-reference.lua` in tam-bud, unit tests
  included) executes the shipped defaults under a stub and verifies
  every chord and count on the hotkeys page; tam-alot `make check` runs
  it when the tam-bud and tam-twig siblings are present.
- **tam command family reference.** User-facing commands, flags, exit
  codes, scripting contract; finishes what C2 began on
  `desktop/commands.html`.
  **Authored at 0.175.0 (W76):** `help/tam.html` (Volume 0) expert
  gains checked guide/system subcommand tables, global options and
  environment, and the measured 0/1/2/3 exit-code contract at tam-bud
  `3bcc9e8`; learner version sandbox and host-command list corrected;
  Volume 1 `desktop/commands.html` points to it, and the developer
  page's subcommand inventory rows were corrected against the same
  source.
- **Upgrade and rollback.** Cultivar and component versions, candidates
  and the Test, Run and Release stages as a reader meets them, and
  returning to an earlier working state.
  **Authored at 0.176.0 (W77):** new Volume 0
  `tamlinux/upgrade.html` ladder (the four independent version
  numbers, stage table, `tam upgrade`/`tam switch` reference from
  `bin/tam-upgrade` at tam-bud `30f0237`, failure catalog) separating
  the offline per-user command-generation rollback from Grow scion
  rollback; hub, install-page, and Volume 1 recovery pointers with
  manifest rows.
- **Everyday workflows.** Link the existing desktop task pages into a
  Tamlinux way of working instead of duplicating them.
  **Authored at 0.177.0 (W78):** the Volume 0 tasks hub gains an
  at-a-glance table (task, default shortcut, owning command, read-only
  check); the Volume 1 everyday-desktop path's stub expert section is
  replaced with the record/change/re-read/restore pattern, where state
  lives, quantities, trade-offs, a failure catalog keyed to task pages,
  and folded answers. No new page; no task page rewritten.
  Reviewed pass with corrections at 0.177.1.
- **First-week path.** One short, linear path for a new recipient or
  tester, from first login to daily use: the desktop model, files,
  network, getting help and reporting a problem, backup, and what does
  not work yet. It links existing pages in order and adds only the glue
  between them; it is not a second copy of those pages. It serves both
  readers from a shared core, then branches: testers get what to try,
  what is known broken and how to report a problem; recipients get
  gentler extra steps. (From the 2026-12-21 documentation northstar,
  W70; audience decided by Fred, below.)
  **Authored at 0.178.0 (W79):** new Volume 1
  `paths/first-week.html` novice path — six stages
  (first login, windows and workspaces, files,
  network, everyday use and backup, help and
  reporting), a checkpoint per stage, capstone,
  tester/recipient branches, and a dated
  what-does-not-work-yet collection. It links
  existing pages only; the real-install
  walkthrough in Acceptance is still to run.
- **Troubleshooting keyed to messages.** For the journal lines and error
  messages a Tamlinux reader actually meets (from `tam-pane`, install and
  `tam check`), a troubleshooting page that quotes the message, gives the
  cause and the fix, and is found by searching the message text.
  **Authored at 0.179.0 (W80):** new Volume 0 `tamlinux/troubleshooting.html`
  ladder (novice find-by-message, learner separating checks, expert
  produced-by table, failure catalog, trade-offs, folded answers, measured
  readings) covering `tam check` unknown-ID and `graphics_card` evidence,
  the measured `tam man` miss against `man -w`, tam-pane parked-output and
  250 ms one-pass journal lines, connect/backend/socket startup refusals,
  and one-line Grow/upgrade entries linking their owning pages; hub row and
  manifest rows in tam-bud.

## Acceptance

- Every page linking to an install or reference page resolves.
- A scripted walkthrough (preferred) or a tester following only Guide
  pages reaches a working desktop; blockers are filed.
- The keybinding reference is checked mechanically against the shipped
  files.
- No Tamlinux concept named in the section lacks a page or glossary entry.
- The first-week path is walked end to end on a real install, and every
  step's check holds.
- `make lint` and `make corpus-check` pass in both volumes touched.

## Dependencies

None added.

## Risks

- Reference pages go stale as components move. Generate or check them
  from source; date what cannot be checked.
- Half the section is tam-bud's; claim there too.

## Decisions

- Decided by Fred, 2026-12-21: the first-week path is for both
  refurbished-laptop recipients and testers, with a shared core.

## Open points

- Which clean install the walkthrough goes with. It needs a person.
