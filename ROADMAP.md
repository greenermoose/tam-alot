# tam-alot roadmap

Tam-alot owns Volume 1 of the offline Tamlinux Guide.

- **Current version:** `0.169.7` (branch `dev`)
- **Progress:** Volume 1 established; C17 correction done; S1 allowlisted; S3 hybrid complete; S4 actionable tail done; M5 checker hardening done; M6 batches 1 and 2 done; all P02 milestones M1–M6 done and P02 closed (2026-12-07).
- **Versioning:** VERSION continues the corpus version series.

## Phase summary

| Phase | Versions | Goal | Plan | Status |
| --- | --- | --- | --- | --- |
| PH01 | 0.151.0 | Establish Volume 1 | [P01-volume-one.md](plans/P01-volume-one.md) | **Done** |
| PH02 | 0.149.x–0.150.x | Complete tutorial pages | (this phase) | **Done** |
| PH03 | 0.152.x–0.157.x | Improve Volume 1 quality and coverage | [P02-volume-one-improvement.md](plans/P02-volume-one-improvement.md) | **Done** |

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
| 0.152.2 | Agent onboarding: AGENTS.md, authoring guide corrected for tam-alot, own linter (`make lint`), doc drift check | Awaiting Fred |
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
| 0.158.0 | New Profile-Guided Optimization glossary page; links from compiler, GCC and toolchains; Writing optimized code section on toolchains | **Done** (2026-12-07) |
| 0.159.0 | New RTL, UB, LTO, GIMPLE and SIMPLE glossary pages with links; first-mention checks split into a daily short list plus a review-only extended list (`make lint-review`) | **Done** (2026-12-07) |
| 0.159.1 | Compositor sweep: 30 Volume 1 pages now name tam-pane, not Hyprland, as the Tamlinux Wayland compositor; UWSM marked retired; `tam-pane msg` replaces `hyprctl` in Tamlinux lessons | **Done** (2026-12-07) |
| 0.160.0 | New GLES2 (OpenGL ES 2.0) glossary page with Khronos specification source; links from EGL and tam-pane | **Done** (2026-12-07) |
| 0.161.0 | New Mesa explanation page on how the open-source graphics driver collection turns APIs into GPU commands, compared with vendor, Windows, macOS and FreeBSD stacks; links from GPU architecture, RADV, ANV, NVK, DRM, GBM and EGL; bibliography entry | **Done** (2026-12-10) |
| 0.161.2 | Retire bundle recovery instructions | **Done** (2026-12-14) |
| 0.166.4 | Port the corpus tools and tests from LuaJIT to Lua 5.5 (Plan 73) | **Done** (2026-12-18) |
| 0.166.5 | Fix small consistency and sourcing issues (example account, stale level terms, neutral example, unsourced intent claims) | **Done** (2026-12-19) |
| 0.166.6 | Make matter-and-energy a true zero-prerequisite on-ramp for the atoms-to-bits path | **Done** (2026-12-19) |
| 0.166.7 | Fix path skill metadata mismatches for build-and-contribute and c17-systems | **Done** (2026-12-19) |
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
| 0.161.1 | Add the missing learner sandbox to the AI coding agents page, clearing the last coverage warning | **Done** (2026-12-10) |
| 0.169.5 | Source the Sound expert cluster on the desktop commands page from owning tam-stem audio commands (volume and mute-toggle debounce, sink resolution through DSP sinks, output switching, microphone mute, audio restart and USB recovery); label the Sound sandbox output as fixed teaching data | **Done** (2026-12-21) |
| 0.169.6 | Source the Bluetooth expert cluster on the desktop commands page from owning tam-stem commands (rfkill-persisted power state, device pair/connect/forget semantics, radio-block recovery); correct the tam-restart-bluetooth rows on the commands and Bluetooth task pages, which described a service restart the command does not perform | **Done** (2026-12-21) |
| 0.169.7 | Source the Displays and text size expert cluster on the desktop commands page from owning tam-stem commands (focused-monitor backend routing: brightnessctl, DDC and Apple helpers; DPMS off/on; read-only captures; text-size lockstep across shell, GTK and terminals with snapshot restore); label the Displays sandbox output as fixed teaching data | **Done** (2026-12-21) |

## How a milestone is done

The phase checks pass and Fred accepts the build. Update VERSION, the plan, and this roadmap together.
