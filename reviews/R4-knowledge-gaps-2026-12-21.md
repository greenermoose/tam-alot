# R4: Knowledge corpus gaps against the PhD-level goal

- **Date:** 2026-12-21
- **Reviewer:** not recorded; committed by Fred in `66a2e7e` as
  `plans/tam-alot-gaps-2026-12-21.md` and moved here unchanged below the
  line. Checked and annotated by Claude Code (Claude Opus 5.5) the same day.
- **Revision:** `dev` at `ed65d11`, corpus 0.169.4
- **Scope:** Volume 1 (tam-alot `knowledge/`, 2,209 pages) only. Volume 0
  (tam-bud, 67 pages: install, help, desktop navigation and session, and
  10 `tamlinux/` pages) was not counted.

## Summary

The review's direction holds: the corpus is broad in glossary and formats,
thin on Tamlinux itself, research method, data survival, the senses,
accessibility and input, programming craft and operations, and has no way
to show mastery. Its gaps became phases PH06–PH20 in `ROADMAP.md` (plans
P07–P22). Several specific claims were wrong on checking; they are listed
next, and the original text is kept as written.

## Corrections found on checking (2026-12-21)

1. **`tamlinux/install.html` exists.** It is a Volume 0 page in tam-bud,
   with `install-blockers`, `graphics-blockers`, `no-network`,
   `storage-stall`, `container`, `about` and `developer` beside it. The
   Tamlinux section is about 29 pages across both volumes, not 19.
   Gap 1 stands in substance, but much of its fix is tam-bud work.
2. **The "not-in-tree" link targets are Volume 0 pages.** `command`,
   `file`, `terminal`, `directory`, `tty`, `rootstock`, `scion` and `bud`
   glossary pages all exist in tam-bud and are declared in
   `knowledge/volume0-pages.tsv`. The combined `make corpus-check` reports
   no broken links.
3. **Glossary entries for rootstock, scion, bud, cultivar, host and fruit
   all exist** (the first three in tam-bud, the rest here).
4. **Mention counts are not reproducible as stated.** A case-insensitive
   file count over Volume 1 gives PipeWire 23 (a glossary page exists),
   WireGuard 18, nftables 17, eBPF 11, SANE 7, fwupd 6. The ratios that
   matter (no dedicated teaching page) mostly still hold.
5. **"Licensing/copyright: 0 mentions" is wrong.** 48 Volume 1 pages
   mention copyright and a GPL-3 glossary page exists. There is still no
   page that teaches licensing, which is the real gap.
6. **Python is not "the workstation's automation language".** Tamlinux
   scripts are Lua 5.5 and Tamlinux repositories carry no Python; W48
   replaced python3 samples whose output did not match. Python is a
   language readers meet, not one Tamlinux is built with (see P16).
7. **The index files it cites** (`tamlinux-knowledge-index-2026-12-21.*`)
   are in no repository, so the baseline cannot be regenerated; P08 makes
   the measurement reproducible.

---

Goal (Fred, 2026-12-21): empower a reader to become a PhD-level expert about
anything they want to know about their Tamlinux workstation.

Basis: index snapshot of `dev` commit `ed65d11`, corpus v0.169.4 —
2,209 HTML pages, ~829,000 words. Counts below are from that index and
full-text searches of the checkout. "No page" means no page title/path/keyword
match; a topic may still be mentioned in passing, and mention counts are given
where they matter.

## The shape of the problem

The corpus is a strong encyclopedia with deep pockets, not yet a PhD program.

- 1,455 of 2,209 pages (66%) are glossary, 316 (14%) bibliography. The
  substantive core is 438 pages, ~400,000 words.
- The expert layer is thin: median expert section is 97 words across all pages,
  370 words on substantive pages (novice 169, learner 331). That is a good
  paragraph, not expert depth — no derivations, trade-off tables, failure
  catalogs, or primary-source reading at that length.
- Depth is unevenly allocated. Image formats have ~24 pages, typography ~15,
  texting 12, media sanitization 11, email 11, databases 10, web development 11.
  Tamlinux itself has 19 pages total. Audio has one task page. Printing shares
  one 550-word page with PDFs and documents. Backup has no dedicated page.
- Practice is present but shallow: 314 pages have a `tam-sandbox`, 370 have a
  quiz, but only 30 pages mention exercises, 22 mention experiments, 16 mention
  benchmarks, 4 mention primary sources, 2 mention open problems, and none
  mention peer review. A PhD is made by doing original, measured, criticized
  work; the corpus mostly tells.

## Gap 1 — Tamlinux itself is the thinnest section

19 pages, 14,439 words, for the workstation the whole corpus exists to explain.
`tam-last` is mentioned on 0 pages, `tam-atom` on 2; `tam-pane` is mentioned on
42 pages but has no architecture/protocol page of its own in the section.
Missing or near-missing: install guide (pages link to `tamlinux/install.html`,
not in the tree), the tag/workspace model and multi-monitor set switching,
keybinding and configuration reference, the Lua scripting surface, the plugin
API beyond a 286-word dock-widget page, Ta/tam-atom as a toolkit, upgrading and
rolling back Tamlinux itself, Tamlinux accessibility and IME story, and a
command reference for the `tam` tool family. A reader can become expert on
JPEG XL from this corpus; they cannot become expert on Tamlinux.

## Gap 2 — No research method

One research page (`research/practice.html`, 635 words) plus a 457-word path.
Missing: experimental design, measurement and uncertainty, statistics and
probability (mentioned on ~15 pages, no substantive page), data analysis and
plotting, benchmarking discipline beyond one algorithms page, reading papers
and specifications (RFCs, man pages, datasheets) as primary sources,
reproducibility and lab notebooks, technical writing, and how to tell a
marketing claim from evidence. This is the difference between "knows a lot"
and "PhD-level": the ability to find out what nobody has written down yet.

## Gap 3 — Data survival: backup, sync, recovery drills

Recovery/rollback/snapper pages exist, but there is no dedicated backup page:
no 3-2-1, no versioned/encrypted backup tools (restic, borg: 0 mentions), no
restore drills, no sync-vs-backup distinction (Syncthing, Nextcloud:
0 mentions), no file-sharing depth (NFS/Samba thin), no calendar/contacts sync
(CalDAV/CardDAV: 0), no password-manager page (KeePass: 0), no account-recovery
and digital-estate planning. For a workstation people keep their life on, this
is the highest-stakes everyday gap.

## Gap 4 — The senses and the body: audio, print, scan, accessibility, IME

- Audio: one volume/speaker task page; PipeWire mentioned on 7 pages, no
  ALSA→PipeWire→WirePlumber stack page, no latency, routing, MIDI/DAW depth.
- Printing/scanning: CUPS on 5 pages, scanner on 0; no print pipeline,
  color management for print, or scanning/OCR workflow.
- Accessibility: one substantive page (readable text); Orca 0 mentions,
  AT-SPI 1, screen reader 5. No magnification, switch access, voice control
  depth, hearing, motor, or cognitive accessibility; no accessibility testing.
- Input and language: input methods on 8 pages, Fcitx 1, IBus 2, emoji no page,
  locale no page. A workstation expert who cannot type their own language, or
  help someone who cannot see the screen, is not done.

## Gap 5 — Programming breadth and craft

C17, Lua, web, databases, and numeric computing are present. Missing:
Python (45 mentions, no page — the workstation's automation and data language),
version control as a subject (git mentioned on 63 pages, no dedicated page),
debugging and profiling craft outside the web pages (gdb 15 mentions,
strace 3, perf 4, valgrind 2), build systems (Make/Meson/CMake), Arch
packaging (PKGBUILD/AUR; note Nix gets 5,152 words, the longest substantive
page, while the rootstock's own packaging is thin), IPC and D-Bus, testing and
fuzzing, compiler internals, and other languages a workstation owner meets
(Rust, Go, shell as a full subject). Median programming page is 577 words.

## Gap 6 — Systems depth under the desktop

Kernel-and-processes, scheduling, virtual memory, and interrupts exist at
500–1,400 words each. Missing depth: device drivers and the device model,
per-filesystem internals (btrfs/ext4/XFS/ZFS; RAID and LVM near-absent),
storage health (SMART/NVMe), systemd unit authoring and journal forensics,
boot chain trust (Secure Boot on 8 pages, TPM/measured boot, firmware updates
via fwupd on 3), power and thermal (thermal: no page; suspend/resume debugging,
battery health), tracing (eBPF, ftrace), and performance analysis of a whole
system. Median systems page is 779 words.

## Gap 7 — Network and security operations

Protocol stack, email, and cryptography theory are comparatively strong.
Thin: Wi-Fi as a subject, home-network design, IPv6, VPNs (WireGuard mentioned,
no page), firewalling (one page), packet capture, DNS operations and DNSSEC,
TLS certificate operations, sandboxing (namespaces, seccomp, Landlock),
supply-chain security (signing, SBOMs), privacy and telemetry (no page),
incident response and forensics. Security median page: 718 words.

## Gap 8 — Everyday creation and office work

Formats are deep; workflows are not. LibreOffice 0 mentions, spreadsheet no
page, LaTeX 0, Markdown 4 pages, citation/reference management 0, notes and
personal knowledge management thin, photo workflow vs. photo formats, video
editing 1 mention, music production/MIDI thin, CAD/3D/games near-absent,
phone integration and migration from Windows/macOS (one settle-in path).
"Anything they want to know about their workstation" includes making things
on it, not only understanding it.

## Gap 9 — Foundations: mathematics, law, history, people

Algorithms has 11 pages; discrete mathematics, linear algebra as a subject,
probability/statistics, information theory, and signal processing beyond FFT
are missing. Licensing/copyright/patents: 0 mentions — remarkable for a
free-software workstation. No computing history beyond windowing, no ergonomics
or health, no community governance, no teaching/documentation craft, no
economics of software. PhD-level includes knowing where the machine sits in
the world.

## Gap 10 — Path architecture and proof of mastery

44 paths exist, but 4 have no inbound link, prerequisites are mentioned on only
50 pages, and there is no competency map, placement diagnostic, spaced
repetition, capstone/portfolio standard, or "teach it back" step. `skills/`
is a single hub page. Without assessment against a standard, "expert" is a
feeling. The corpus also needs a currency mechanism: bibliography entries
median 79 words, `revisions.json` covers 1,947 of 2,209 pages, and
version-specific claims need dates and a re-verification habit.

## Suggested order of attack

1. **Tamlinux itself** — install, tags/workspaces/multi-monitor, tam-pane,
   Ta, tam-last, Lua surface, configuration and command reference, upgrade/
   rollback. This is the corpus's reason to exist and its thinnest part.
2. **Expert-depth standard** — pick the top ~50 substantive pages and give the
   expert layer real depth: mechanisms, numbers, failure modes, primary
   sources, open problems. Depth on the core beats breadth at the edges.
3. **Research method + statistics + measurement** — one strong cluster that
   upgrades every other topic.
4. **Data survival** — backup, restore drills, sync, password manager,
   account recovery.
5. **Audio, printing/scanning, accessibility, IME/i18n** — the workstation
   senses and the people who use them differently.
6. **Python, git, debugging/profiling, build systems, Arch packaging.**
7. **Systems and network operations depth** — drivers, filesystems, systemd,
   boot trust, power/thermal, Wi-Fi/VPN/firewall/capture, sandboxing.
8. **Creation workflows, foundations, law/history** — as breadth allows.
9. **Mastery architecture** — competency map, prerequisites as data,
   capstones, currency/re-verification.

Not gaps: glossary breadth, metadata discipline, typography, image formats,
email, texting, media sanitization, databases, cryptography theory. Those
clusters are the model for what "covered" should feel like elsewhere.
