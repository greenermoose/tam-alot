# tam-alot roadmap

Tam-alot owns Volume 1 of the offline Tamlinux Guide.

- **Current version:** `0.191.4` (branch `dev`)
- **Progress:** PH01–PH06 and PH08 are done. PH07 has every slice accepted and waits only for a first-week walkthrough with the next clean install. On 2026-12-22 Fred put gaps first: CS01 (backup and restore) is done at 0.186.0, CS02 (Git) at 0.187.0, and CS03 (measurement and statistics) at 0.188.0, and the next work is CS04–CS06, in the order given in [P07](plans/P07-expert-corpus-program.md). PH09 is cut from 50 pages to 12. The phase tables below hold the detail.
- **Goal (Fred, 2026-12-21):** empower a reader to become a PhD-level expert about anything they want to know about their Tamlinux workstation.
- **Versioning:** VERSION continues the corpus version series.

## Phase summary

| Phase | Versions | Goal | Plan | Status |
| --- | --- | --- | --- | --- |
| PH01 | 0.151.0 | Establish Volume 1 | [P01-volume-one.md](plans/P01-volume-one.md) | **Done** |
| PH02 | 0.149.x–0.150.x | Complete tutorial pages | (this phase) | **Done** |
| PH03 | 0.152.x–0.157.x | Improve Volume 1 quality and coverage | [P02-volume-one-improvement.md](plans/P02-volume-one-improvement.md) | **Done** |
| PH04 | 0.158.0–0.166.7 | Additions after P02 | (none) | **Done** |
| PH05 | 0.166.8–0.169.8 | Corpus reliability and sourced depth | [P06-corpus-reliability.md](plans/P06-corpus-reliability.md) | **Done** |
| PH06–PH20 | assigned at landing | Program to the PhD-level goal | [P07-expert-corpus-program.md](plans/P07-expert-corpus-program.md) and P08–P22 | Not started |

## Phases and milestones

### Phase PH01: Establish Volume 1 (0.151.0) — [P01-volume-one.md](plans/P01-volume-one.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.151.0 | Move extended Guide and reference data into tam-alot | **Done** |

### Phase PH02: Complete tutorial pages (0.149.x–0.150.x)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.149.0 | Finish 5 incomplete tutorial pages (scheduling, virtual-memory, persistence, ip-dns, c-fluency) | **Done** |
| 0.150.0 | Fix C11→C17 references in c-fluency page | **Done** (2026-12-07): page reads C17 throughout, zero C11 references remain |
| 0.150.x | Address corpus audit findings (glossary titles, first-mention links, bibliography sourcing, unresolved acronyms) | **Done** (2026-12-07): addressed as S1–S4 across 0.152.0–0.156.0; see PH03 milestones |

### Phase PH03: Improve Volume 1 quality and coverage (0.152.x–0.157.x) — [P02-volume-one-improvement.md](plans/P02-volume-one-improvement.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.152.0 | Fix S1: expand 65 bare acronym glossary titles | **Done** |
| 0.152.1 | Correct the Northern Torch desktop and recovery guidance | **Done** |
| 0.152.2 | Agent onboarding: AGENTS.md, authoring guide corrected for tam-alot, own linter (`make lint`), doc drift check | Done; closed by Fred 2026-12-22 without a separate review, after agents had used and revised it |
| 0.152.3 | Fix 17 level meta tags, rework standalone Volume 1 builds, sync linter, and polish make dev | **Done** (2026-12-06) |
| 0.153.0 | Fix S2: add first-mention glossary links across 370 pages | Superseded by 0.154.1 (series had passed 0.153.0) |
| 0.154.0 | Resolve S3: bibliography sourcing decision and implementation | **Done** (2026-12-07): hybrid decided; 169 more term pages sourced, zero remaining unsourced pages name a spec document |
| 0.154.1 | Fix S2: promote PNG, JPEG, MIME to curated first-mention terms and link first mentions across graphics, clipboards, email and paths | **Done** (2026-12-07) |
| 0.155.0 | Fix S4 actionable tail: 8 pages (C2PA, SSIM, CIPA, BMFF, HLG, PQ, EXR, PDF/A); document-number fragments closed by ruling | **Done** (2026-12-07) |
| 0.155.1 | Back-link the 8 S4 terms: first-mention glossary links on occurrence pages plus CIPA cite pattern | **Done** (2026-12-07) |
| 0.155.2 | Leftover voluntary links: C2PA in xmp; BMFF in chunk/codec/color-profile/file-container/magic-number; PQ in screenshot/color-depth/cta-861/luminance, PQ+HLG in rgb | **Done** (2026-12-07) |
| 0.156.0 | Harden checker: GLOSSARY-TITLE and FIRST-MENTION proven in `make lint` and `make corpus-check`; P02 wording corrected | **Done** (2026-12-07) |
| 0.152.7 | S3 hybrid batch 1: 51 spec-derived pages cite existing bibliography entries; policy and audit criterion updated | **Done** (2026-12-07) |
| 0.152.8 | S3 hybrid batch 2a: 22 family bibliography entries (IEEE, BT, IEC/ISO, NIST, RFC) plus cites; 72 more pages sourced | **Done** (2026-12-07) |
| 0.154.0 | S3 hybrid batch 2b: 79 single-RFC/standard bibliography entries plus cites; zero spec-derived pages unsourced | **Done** (2026-12-07) |
| 0.157.0 | Complete tutorial coverage: all tutorial pages have full novice/learner/expert anatomy | **Done** (2026-12-07): batch 1 (5 sandboxes) in 0.157.0, batch 2 (13 sandboxes) in 0.157.1; lifecycle exemption recorded in P02 |
| 0.157.1 | M6 batch 2: 13 interactive sandboxes (switching, modular-arithmetic, practice, 10 media-sanitization) | **Done** (2026-12-07) |
| 0.152.4 | GNOME  (GNU Network Object Model Environment) | **Done** (2026-12-06) |
| 0.152.5 | Wordsmithed the tam-atom glossary page | **Done** (2026-12-06) |
| 0.152.6 | Allowlist JPEG 2000 and JPEG XL as format names; all 7 remaining bare titles allowlisted | **Done** (2026-12-07) |
| 0.157.2 | W34 F1: cite ISO 14496-12 and ISO 23008-12 on the BMFF glossary page; Sources list extended | **Done** (2026-12-07) |

### Phase PH04: Additions after P02 (0.158.0–0.166.7)

Pages and fixes that landed between plans; no phase plan.

| Version | Milestone | Status |
| --- | --- | --- |
| 0.158.0 | New Profile-Guided Optimization glossary page; links from compiler, GCC and toolchains; Writing optimized code section on toolchains | **Done** (2026-12-07) |
| 0.159.0 | New RTL, UB, LTO, GIMPLE and SIMPLE glossary pages with links; first-mention checks split into a daily short list plus a review-only extended list (`make lint-review`) | **Done** (2026-12-07) |
| 0.159.1 | Compositor sweep: 30 Volume 1 pages now name tam-pane, not Hyprland, as the Tamlinux Wayland compositor; UWSM marked retired; `tam-pane msg` replaces `hyprctl` in Tamlinux lessons | **Done** (2026-12-07) |
| 0.160.0 | New GLES2 (OpenGL ES 2.0) glossary page with Khronos specification source; links from EGL and tam-pane | **Done** (2026-12-07) |
| 0.161.0 | New Mesa explanation page on how the open-source graphics driver collection turns APIs into GPU commands, compared with vendor, Windows, macOS and FreeBSD stacks; links from GPU architecture, RADV, ANV, NVK, DRM, GBM and EGL; bibliography entry | **Done** (2026-12-10) |
| 0.161.1 | Add the missing learner sandbox to the AI coding agents page, clearing the last coverage warning | **Done** (2026-12-10) |
| 0.161.2 | Retire bundle recovery instructions | **Done** (2026-12-14) |
| 0.166.4 | Port the corpus tools and tests from LuaJIT to Lua 5.5 (Plan 73) | **Done** (2026-12-18) |
| 0.166.5 | Fix small consistency and sourcing issues (example account, stale level terms, neutral example, unsourced intent claims) | **Done** (2026-12-19) |
| 0.166.6 | Make matter-and-energy a true zero-prerequisite on-ramp for the atoms-to-bits path | **Done** (2026-12-19) |
| 0.166.7 | Fix path skill metadata mismatches for build-and-contribute and c17-systems | **Done** (2026-12-19) |

### Phase PH05: Corpus reliability and sourced depth (0.166.8–) — [P06-corpus-reliability.md](plans/P06-corpus-reliability.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.166.8 | Correct stale source authority, retired desktop wording, skills-map links and teaching samples | **Done** (2026-12-19) |
| 0.166.9 | Sync hardened lint and fix surfaced wording, attr, and empty Explore defects | **Done** (2026-12-20) |
| 0.167.0 | Add a real research-practice tutorial and connect it from a new path | **Done** (2026-12-20) |
| 0.167.1 | Replace the modular-arithmetic expert placeholder with sourced residue, inverse and field content, and make its worked example real and honestly labelled | **Done** (2026-12-20) |
| 0.167.2 | Source the workspaces expert section from tam-pane's own design records and make the desktop-mode sample honest | **Done** (2026-12-20) |
| 0.168.0 | New Virtio-gpu glossary page (paravirtual graphics: 2D scanout, VirGL, Venus, DRM native context, virtio-vga) with links from QEMU, virtual machine, VFIO, VGA, hypervisor and virtualization pages | **Done** (2026-12-20) |
| 0.169.0 | New Compose key glossary page (Multi_key sequences, the Compose table, XCompose, dead keys, and who runs the matcher on Wayland, including tam-input) with links from the compositor, keymap and Unicode glossary pages and the input page; hub row and manifest row in tam-bud | **Done** (2026-12-20) |
| 0.169.1 | Source the browser helper expert section from the owning tam-stem commands: default-browser resolution, desktop-entry to argv mapping, launch and private-mode detection; make the learner argv sample honest | **Done** (2026-12-21) |
| 0.169.2 | Source the web-apps expert section from the owning tam-stem commands: install/remove launcher flow, icon and Exec handling, tam-launch-webapp resolution and focus wrapper; make learner samples honest | **Done** (2026-12-21) |
| 0.169.3 | Source the session-control/notification cluster on the desktop commands page (notification send/silencing, clipboard shell, lock, idle, nightlight) from owning commands; remove stale tam-restart-hyprsunset reference and fix the linked night-light task row | **Done** (2026-12-21) |
| 0.169.4 | Source the screenshots/recording expert cluster on the desktop commands page from owning tam-twig capture commands; remove the stray marker after the closing HTML tag | **Done** (2026-12-21) |
| 0.169.5 | Source the Sound expert cluster on the desktop commands page from owning tam-stem audio commands (volume and mute-toggle debounce, sink resolution through DSP sinks, output switching, microphone mute, audio restart and USB recovery); label the Sound sandbox output as fixed teaching data | **Done** (2026-12-21) |
| 0.169.6 | Source the Bluetooth expert cluster on the desktop commands page from owning tam-stem commands (rfkill-persisted power state, device pair/connect/forget semantics, radio-block recovery); correct the tam-restart-bluetooth rows on the commands and Bluetooth task pages, which described a service restart the command does not perform | **Done** (2026-12-21) |
| 0.169.7 | Source the Displays and text size expert cluster on the desktop commands page from owning tam-stem commands (focused-monitor backend routing: brightnessctl, DDC and Apple helpers; DPMS off/on; read-only captures; text-size lockstep across shell, GTK and terminals with snapshot restore); label the Displays sandbox output as fixed teaching data | **Done** (2026-12-21) |
| 0.169.8 | Source the Input devices expert cluster on the desktop commands page from the owning tam-stem command (kind/action parsing before any lookup, toggle by state-file existence, tam-hw device-name lookup and control-character rejection, off guarded by the compositor call and then remembered, on clearing the persisted state first and not checking the compositor call), with read-only checks; correct the touchpad persistence and helper claims on the linked keyboard-and-touchpad task page | **Done** (2026-12-21; P06 closed on Fred's acceptance) |
| 0.169.9 | Corpus metrics from the build (PH06/P08 first slice): build-index writes `metrics.json` with per-section page, word, per-level, sandbox, quiz, orphan and citation counts; tam-bud `make metrics` prints the table; baseline recorded in W64 with reconciliation against R4/P07 | **Done** (2026-12-21) |

### Phase PH06: Foundations and measurement (done) — [P08-foundations-and-measurement.md](plans/P08-foundations-and-measurement.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.169.10 | Checked cross-volume manifests: tam-bud `tools/check-volume-manifests.lua` (Lua 5.5, unit tests) enforces both manifests in tam-alot `make check` and tam-bud `corpus-check` with `TAM_ALOT_SRC`; 165 wrong-volume rows and 8 stale sources removed, 34 undeclared links declared; standalone Volume 1 build verified passing and kept | **Done** (2026-12-21, W65) |
| 0.169.11 | Expert-depth standard in `docs/corpus-pedagogy.md` (mechanism, quantities, trade-offs, failure catalog, primary sources, open problems, folded model answers; reviewer-judged, never word-count-gated) with `knowledge/security/modular-arithmetic.html` rewritten to it as the exemplar | **Done** (2026-12-21, W66) |
| 0.170.0 | Exemplar deepened after review: workstation grounding (instructions, kernel crypto drivers, libraries), a `%` semantics table across shell, C17, awk and Lua 5.5, predicted against measured RSA costs, the RSA trapdoor, field failures with their papers, self-checking examples, and genuine open problems; six primary-source bibliography entries. Standard gains workstation grounding, predict-then-measure, primary sources cited in place, every command and number checked, a named reviewer, and an annotated exemplar map | Reviewed by non-author in W68; see 0.170.1 |
| 0.170.1 | Non-author review of the W67 exemplar (W68): every command rerun as printed, every number recomputed, W67's unrefetched claims checked against primary sources; one stale undated RSA-250 superlative corrected (RSA-260 factored September 2026) with a Lu 2026 bibliography entry | Accepted by Fred 2026-12-21 |
| 0.171.0 | Tamlinux-component exemplar (W69): workspaces expert section rewritten to the standard around tam-pane's tag-mask model at commit `b2214e4` — reference table, commit-gated `ext-workspace-v1` publication, predicted quantities (511, 10 slots, parked cap 8, staged cap 256) against a dated `msg tags` measurement, failure catalog with journal line, self-checking Lua decode; pedagogy annotated map added | Authored; awaiting non-author review and Fred acceptance |
| 0.171.1 | Non-author review of the W69 exemplar (W71): every printed command rerun, every number recomputed, source claims checked at tam-pane `b2214e4`; corrections applied — the `msg desktop` argument guard (a different error, not "command takes no arguments"), the `TP_TAG_SLOTS` and `TP_PARKED_MONITORS_MAX` citation locations, the scratchpad own-monitor qualifier, a definition of `occupied`, and the set-mode selection-bit count (⌊9/width⌋, so tag 9 is unreachable in set mode with four outputs) | Reviewed; pass with corrections; accepted by Fred 2026-12-21 |
| 0.171.2 | Slice brief: `docs/corpus-slice-brief.md` template (claim, owning volume, pages, sources at a named commit, links, terms, version) with author checks from the expert-depth standard and the northstar items the linter cannot make, a named non-author reviewer block (rerun every command, recompute every number, list primary sources, expert-missing pass), and done-when commands; P08's last work item (W72) | **Done** (2026-12-21, W72); PH06 closed on Fred's acceptance of W68 and W71 (2026-12-21) |

### Phases PH06–PH20: Program to the PhD-level goal — [P07-expert-corpus-program.md](plans/P07-expert-corpus-program.md)

From review R4; order accepted by Fred on 2026-12-21. 1.0.0 covers both
volumes and the `tam` reader.
Versions are assigned when work lands, under the shared-series rule
(P07, Versions); no number is reserved. Dependencies are in P07.

| Phase | Goal | Plan | Status |
| --- | --- | --- | --- |
| PH06 | Foundations and measurement: metrics from the build, checked cross-volume links, expert-depth standard | [P08](plans/P08-foundations-and-measurement.md) | **Done** (metrics baseline at 0.169.9, W64; manifests checked at 0.169.10, W65; expert-depth standard at 0.169.11, W66; exemplar deepened at 0.170.0, W67 and reviewed at 0.170.1, W68; Tamlinux-component exemplar authored at 0.171.0, W69, reviewed at 0.171.1, W71 (pass with corrections); slice brief landed at 0.171.2, W72 — closed on Fred's acceptance of W68 and W71, 2026-12-21) |
| PH07 | Tamlinux user core: install, tags and monitor sets, keybinding and command reference, upgrade and rollback | [P09](plans/P09-tamlinux-user-core.md) | In progress (install deepened at 0.172.0, W73; reviewed 0.172.1; tags and monitor sets authored at 0.173.0, W74, accepted by Fred 2026-12-21; keybindings and configuration reference authored at 0.174.0, W75; tam command family reference authored at 0.175.0, W76; upgrade and rollback authored at 0.176.0, W77; everyday workflows authored at 0.177.0, W78; reviewed pass with corrections at 0.177.1; first-week path authored at 0.178.0, W79; troubleshooting keyed to messages authored at 0.179.0, W80; W75 reviewed pass with one correction at 0.185.1, W88; W76, W77, W79 and W80 reviewed pass with corrections at 0.185.2 (W89)) |
| PH08 | Tamlinux builder core: tam-pane, Ta, tam-last, Lua surface, plugin API, building Tamlinux | [P10](plans/P10-tamlinux-builder-core.md) | **Done** (tam-pane architecture authored at 0.180.0, W81; Ta toolkit authored at 0.181.0, W82; tam-last terminal authored at 0.182.0, W83; Lua scripting surface authored at 0.183.0, W85; plugin API authored at 0.184.0, W86; building and debugging Tamlinux authored at 0.185.0, W87; all slices authored and reviewed pass with corrections at 0.185.2 (W89); closed on Fred's acceptance, 2026-12-22) |
| PH09 | Expert-depth pilot on 12 explanation pages | [P11](plans/P11-expert-depth-pilot.md) | In progress (12 pages in four clusters, after CS03; none deepened yet) |
| PH10 | Research method, statistics and measurement | [P12](plans/P12-research-method.md) | In progress: CS03 done (0.188.0) |
| PH11 | Data survival: backup, restore drills, sync, secrets and accounts | [P13](plans/P13-data-survival.md) | In progress: CS01 done (0.186.0) |
| PH12 | Senses: audio, printing, scanning, cameras | [P14](plans/P14-senses-audio-print-scan.md) | Not started |
| PH13 | Accessibility, input methods and locale, including proposed one-handed keyboard and macro lessons | [P15](plans/P15-accessibility-input-locale.md) | Not started |
| PH14 | Programming craft: Git, debugging, build systems, packaging, IPC, testing | [P16](plans/P16-programming-craft.md) | In progress: CS02 done (0.187.0); ready: CS04, CS06 |
| PH15 | Systems depth: kernel, filesystems, systemd, boot trust, power, tracing | [P17](plans/P17-systems-depth.md) | Not started |
| PH16 | Network and security operations | [P18](plans/P18-network-security-operations.md) | Ready: CS05 |
| PH17 | Creation and office workflows | [P19](plans/P19-creation-and-office.md) | Not started |
| PH18 | Foundations: mathematics, law, history, people | [P20](plans/P20-foundations-math-law-history.md) | Not started |
| PH19 | Mastery architecture and currency (takes in P06 C3) | [P21](plans/P21-mastery-and-currency.md) | Not started |
| PH20 | Release gate for 1.0.0, on Fred's Release | [P22](plans/P22-release-gate.md) | Not started |
| PH21 | Hardware depth: processor, memory, storage devices, buses, firmware, sensors and the devices people touch | [P23](plans/P23-hardware-depth.md) | Not started (accepted by Fred, 2026-12-21) |
| PH22 | Help entry points: `tam` first, then one program at a time | [P24](plans/P24-help-entry-points.md) | Not started (accepted by Fred, 2026-12-21) |

### Phase PH07: Tamlinux user core (in progress) — [P09-tamlinux-user-core.md](plans/P09-tamlinux-user-core.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.172.0 | Install, deepened (W73): `tamlinux/install.html` (Volume 0) gains novice, learner and expert sections on verification (`tam grow verify`) and recovery from a failed or interrupted install (`resume`, `rollback`, `uninstall`, `status`), sourced from Grow at `c259d25` — reference and mechanism, three retained generations against a measured status reading (2026-12-21, `bosgame-tamlinux`), trade-offs, failure catalog and folded answers; the four blocker pages link back; cultivar first-mention manifest row added | Reviewed by a non-author session (pass with corrections, applied at 0.172.1); accepted by Fred 2026-12-22 |
| 0.172.1 | W73 review corrections: measured-block spacing, function attributions, conditional anchor retention, split live-recovery mechanisms, rootstock-gate scope, qualified learner status promise | Done (2026-12-21), accepted by Fred 2026-12-22 |
| 0.173.0 | Tags, workspaces and monitor sets (W74): `desktop/navigation/workspaces.html` (Volume 1) novice gains the monitor-set idea, learner gains a whole-set worked example with an honest `msg desktop` sandbox and a guarded Try it, expert gains a measured `msg desktop` reading (set mode, three selections on three outputs, 2026-12-21, `bosgame-tamlinux`, tam-pane `b2214e4`), the `tam-desktop-mode` helper-layer trade-off and failure entry; no new cross-volume links | Authored by W74; accepted by Fred 2026-12-21 |
| 0.174.0 | Keybindings and configuration reference (W75): `desktop/navigation/hotkeys.html` (Volume 0) expert gains a checked chord reference (151 keyboard binds and 5 mouse binds at tam-twig `844b0d2`), load order, override replacement and reset; `desktop/session/config.html` (Volume 1) expert gains file locations, publish-once defaults, settings-recovery snapshots and reset; new mechanical checker `tools/check-keybinding-reference.lua` in tam-bud wired into tam-alot `make check` | Authored by W75; reviewed at 0.185.1 (W88); accepted by Fred 2026-12-22 |
| 0.185.1 | Non-author review of W75 (W88): checker rerun clean (defaults unchanged since `844b0d2` at tam-twig `94e737d`), printed commands rerun (`tam-menu-keybindings --print` outside the sandbox listed 199 rows; `tam-settings-preserve --help` as printed), source claims rechecked at tam-pane `b2214e4`, tam-stem `d147e90` files and tam-twig `844b0d2`; one correction to the hotkeys load-order paragraph (replacement also keys on press-or-release) | Reviewed pass with one correction; accepted by Fred 2026-12-22 |
| 0.175.0 | Tam command family reference (W76): `help/tam.html` (Volume 0) expert gains the checked subcommand tables (21 `--verbose` lines, 23 dispatch verbs at tam-bud `3bcc9e8`), global options and environment, exit-code contract (0/1/2/3 measured), failure catalog including the measured `tam man ls` miss, trade-offs and folded answers; learner version sandbox updated to the four-line form and host commands added; `desktop/commands.html` (Volume 1) gains a pointer to it; developer inventory rows for `look`/`inspect`, `install`, and `upgrade` corrected and missing verbs added | Authored by W76; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.176.0 | Upgrade and rollback (W77): new `tamlinux/upgrade.html` (Volume 0) ladder separating the four independent version numbers, the Development/Test/Run/Release stage table, `tam upgrade`/`tam switch` reference and mechanism from `bin/tam-upgrade` at tam-bud `30f0237` (bounded check constants, refusal catalog, measured restricted-shell transport failure), and the offline command-generation rollback under `~/.local` from Grow scion rollback; hub row, install-page and Volume 1 recovery pointers, manifest rows | Authored by W77; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.179.0 | Troubleshooting keyed to messages (W80): new Volume 0 `tamlinux/troubleshooting.html` ladder quoting exact `tam check`, `tam man`, and `tam-pane` journal/startup messages (parked outputs, 250 ms one-pass warning, connect/backend/socket refusals) with causes, separating checks, and one-line fixes linking their owning pages; Grow verification/transaction/live-recovery and upgrade transport messages included by link; hub row and manifest rows in tam-bud | Authored by W80; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.178.0 | First-week path (W79): new Volume 1 `paths/first-week.html` (novice, six stages, checkpoint per stage, capstone) walking a new recipient or tester from first login to daily use — desktop model, files, network, backup, help and reporting, and a dated what-does-not-work-yet list — linking existing pages only, with a shared core then tester/recipient branches; 11 `neutral-keep` manifest rows for its Volume 0 links | Authored by W79; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.177.1 | W78 review corrections: failure-catalog row 1 separates tam-shell's two failure modes (`-q` silence when the dock is down vs reporting a call a running dock cannot serve); hub keyboard row pairs backlight keys with `tam-brightness-keyboard` and marks the touchpad toggle chordless; hub notifications row qualifies the planned announcement; brightness quantity gains the at-exactly-5-percent asymmetry; silent-helper count harmonised to four in mechanism and quiz | Reviewed by non-author session (pass with corrections, applied here); accepted by Fred 2026-12-22 |
| 0.177.0 | Everyday workflows (W78): the Volume 0 tasks hub gains an at-a-glance table (default shortcut, owning command, read-only check per task, from tam-twig `844b0d2` defaults and the W55–W63 command clusters); the Volume 1 everyday-desktop path gains a full expert section (record/change/re-read/restore pattern, where state lives, quantities, trade-offs, failure catalog, folded answers) replacing its stub; manifest rows for the new cross-volume links | Authored by W78; reviewed pass with corrections at 0.177.1; accepted by Fred 2026-12-22 |

### Phase PH08: Tamlinux builder core (done) — [P10-tamlinux-builder-core.md](plans/P10-tamlinux-builder-core.md)

| Version | Milestone | Status |
| --- | --- | --- |
| 0.180.0 | tam-pane architecture (W81): new Volume 1 `tamlinux/development/tam-pane.html` ladder covering explicit backend selection (tam KMS + libinput, nested, headless; retired wlroots names refused), the native Wayland protocol groups with versions and the 21-unprivileged/19-privileged fail-closed access policy, tag/slot/scene state, input and output paths, quantities predicted from headers and measured at tam-pane 0.8.47, failure catalog, trade-offs and folded answers; development hub row and one `neutral-keep` manifest row | Authored by W81; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.181.0 | Ta toolkit (W82): new Volume 1 `tamlinux/development/tam-atom.html` ladder covering the seven layers (loop over libtam `tam_loop`, draw, font, theme, keys, wl, ui) in one static archive, the thirteen bound Wayland globals with version caps, parent-owned widget tree, measure-then-allocate layout, damage-only drawing, own TrueType text, quantities recomputed at tam-atom `2fa2412` (0.6.4) and measured (PPM sizes, libm/libc-only demo), failure catalog, trade-offs and folded answers, with the learner example compiled and run as printed; development hub row, glossary Learn-more link and two `neutral-keep` manifest rows | Authored by W82; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.182.0 | tam-last terminal (W83): new Volume 1 `tamlinux/development/tam-last.html` ladder covering own Wayland wire (16 KiB buffers, 28 queued fds, 1,024-object table), the ten bound Wayland globals with version caps, seven compiled layouts and key encoding including the kitty keyboard protocol, own TrueType text (glyf outlines only), the pty path, INI configuration, server mode with shared font cache and the OSC 7777 footer row, quantities recomputed at tam-last `605ce22` (0.3.21) and measured headless under tam-pane (six windows mapped, exit statuses 3/7/7/129 propagated, footer row reserved and released), failure catalog, trade-offs and folded answers; development hub row and two `neutral-keep` manifest rows | Authored by W83; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.183.0 | Lua scripting surface (W85): new Volume 1 `tamlinux/development/lua.html` ladder covering the interpreters on this workstation (stock Lua 5.5.1, Lua 5.4.9, LuaJIT 2.1, tam-moon 0.8.0), the module standard (inert imports, entry-point `package.path`, `-E` for privileged entry points), the seven shared `tam.*` modules (two pure Lua, five needing `bit`/`ffi`, measured per runner), and tam-pane's sandboxed Lua 5.5 configuration surface (`tp` table, safe libraries only, 1,500 ms / 10M-instruction config budget, 100 ms / 1M callback budget, 64 MiB allocator cap, staged commit-or-discard), with quantities predicted from headers and measured on bosgame-tamlinux (2026-12-21) and the stale LuaJIT-header disagreement named; development hub row, a pointer row on `programming/lua.html`, and two `neutral-keep` manifest rows | Authored by W85; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.184.0 | Plugin API (W86): new Volume 1 `tamlinux/development/plugin-api.html` ladder covering the fifteen default dock widget ids and their native builders in tam-dock, the helper resolution order (`dock_plugin_helper`, `TAMLINUX_PLUGINS_DIR` with no fallback, keyboard layouts via `TAMLINUX_KEYBOARD_LAYOUTS`), per-widget settings, closed-environment helper jobs, and the shell-host manifest registry measured as validating Lua plugins nothing in the session path loads yet (empty `entries` scan over the shipped tree quoted as printed); quantities recomputed and measured at tam-twig `844b0d2` (0.4.32) on bosgame-tamlinux (2026-12-21); development hub row, a pointer row on `plugins.html`, the stale Quickshell/QML text in the Plugin glossary entry corrected to the native-widget surface, and two `neutral-keep` manifest rows | Authored by W86; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |

| 0.185.0 | Building and debugging Tamlinux (W87): new Volume 1 `tamlinux/development/building-debugging.html` ladder covering the two install roads decided by PREFIX/DESTDIR origin (noninteractive prefix install versus guided Grow), the resolved-path `/usr/local` refusal, the clean-tree gate with its index-only follow-up commit, the Develop loop measured by dry run, journal reading by `_COMM` filter, the sanitizer target, and landing a patch; quantities measured at tam-bud `cb85561` (0.96.1) on bosgame-tamlinux (2026-12-21); development hub row and three `neutral-keep` manifest rows | Authored by W87; reviewed pass with corrections at 0.185.2 (W89); accepted by Fred 2026-12-22 |
| 0.185.2 | Non-author reviews of W76, W77, W79-W83 and W85-W87 (tam-alot W89), with their corrections, then a correction pass against the running desktop: notifications and on-screen display marked as not working, unbound shortcuts and missing `tam-hyprland-*` commands removed, display mirroring and the touchpad switch marked unavailable | Done (2026-12-21), accepted by Fred 2026-12-22 |
| 0.185.3 | Lua scripting surface page follows libtam 0.32.2: module headers now name tam-moon, so the recorded disagreement is removed (W90) | Done (2026-12-22) |
| 0.185.4 | Notifications and on-screen display pages follow tam-dock 0.4.35 (W91) | Done; accepted by Fred 2026-12-22 |
| 0.186.0 | Backup and restore (CS01, W94): three new Volume 1 recovery ladders (what a backup is for; making a backup in practice with restic as the worked example, Borg and rsync compared, schedule and prune run; the restore drill with checksum proof, a timed restore and a damaged-copy check comparison), a Backup glossary entry, restic and BorgBackup bibliography entries, recovery hub rows, five neutral-keep manifest rows, and back-links from snapper, rollback, archives and the rescue path | Done (2026-12-22); non-author review pass with corrections, applied and rechecked (W94) |
| 0.187.0 | Git (CS02, W95): four new Volume 1 ladders under programming/version-control/ (how Git remembers: objects, commits, branches and the index seen with git cat-file and git log --graph; everyday Git: status, diff, commit, branch, merge and a bare-remote push/clone loop; recovering work: restore, revert, reset and the reflog rescue drill with a hash self-check, warnings before every discarding command), a Git manuals bibliography entry, a programming hub row and a glossary back-link | Done (2026-12-22); non-author review pass with corrections, applied and rechecked (W95) |
| 0.188.0 | Measurement and statistics (CS03, W96): three new Volume 1 research ladders (measuring something on your workstation: measurand, resolution, bias, noise and warm-up with a Lua 5.5 timing script run as printed; describing a set of timings: median, mean, spread and a text histogram over a measured 30-timing set recomputed from the printed list; uncertainty: standard error, confidence intervals, comparing two results and significance misuse, with whole launches shown to disagree by more than one launch's standard error because trials in a launch are not independent), five glossary entries (median, outlier, standard deviation, standard error, confidence interval), NIST e-Handbook and JCGM 100 bibliography entries, back-links from research practice, the new pages woven into the Research practice path, and three neutral-keep manifest rows | Done (2026-12-22); non-author review pass with corrections, applied and rechecked (W96) |
| 0.188.1 | `make see` (W97): copies edited pages into the installed Guide so `tam` shows them in under a second, with no build; no page changed | Done; tried by Fred 2026-12-23 |
| 0.188.2 | `make see` lists uncommitted edits apart from committed pages the installed Guide did not have yet (W97) | Done (2026-12-23) |
| 0.190.0 | Desktop terminology update (W98): new glossary entries for display, desktop, dock, backdrop, and tag (workspace); updated workspace, window, wallpaper, tam-dock, displays, bar, and workspaces pages plus `docs/corpus-authoring.md` to standardize on displays, desktop, workspace, dock, windows, backdrop, and tags 1–9 | Done (2026-12-26) |
| 0.191.2 | Remove theme background and preview guidance across appearance, media, and glossary pages (P44, W101) | Done (2026-12-28) |
| 0.191.3 | Name all four rootstocks, with Alpine preferred, wherever pages said Arch today and Void next (W102) | Done (2026-12-29) |
| 0.191.4 | Update bar, plugin, plugin-api, and plugin glossary pages for all six `tam-lets` applets including `fred.monitor` on-demand exit (NB66c, W103) | Done (2026-12-31) |
| 0.191.1 | Three pages say which bar widgets are now applets (W100). |
| 0.191.0 | Keyboard actions lesson (KB29, W99): new Volume 1 `desktop/tasks/keyboard-actions.html` teaching how to insert a signature by held chord, built chord, sequence, `tam-keys` search, and `:sig` abbreviation, then cancel, with clipboard replacement, conflict inspection, and verified context boundaries | Done (2026-12-27) |

### Phase PH09: Expert-depth pilot on 12 explanation pages (in progress) — [P11-expert-depth-pilot.md](plans/P11-expert-depth-pilot.md)

| Version | Milestone | Status |
| --- | --- | --- |
| — | Choose the 50 (W92, work-only, no version change): stated rule over the assembled Guide at 0.185.4 — eligible pages are not hubs, glossary, bibliography, paths or templates, declare an expert level, and are not the two P08 exemplars; score is distinct inbound pages plus 3× path memberships; top 4 per track, filled to 50 by score (desktop 10, hardware 8, systems 8, four each in tamlinux, security, networking, programming, terminal and help; 40 in tam-alot, 10 in tam-bud). Before: median expert section 370 words (W92 tokenizer), 40 of 50 with fewer than 2 citations in the expert section. Batches of ten by round-robin across tracks are listed in W92 | Done (2026-12-22); cut to 12 pages by Fred the same day (P11) |

Supporting plans, all done: [P03](plans/P03-refactor-dev-lua.md) (dev.lua
refactor), [P04](plans/P04-makefile-and-scripts-cleanup.md) (Makefile and
scripts), [P05](plans/P05-validation-relaxation-next-steps.md) (validation
relaxation).

## How a milestone is done

The checks and the non-author review pass. Fred reads one page per phase. Update VERSION, the plan, and this roadmap together.
