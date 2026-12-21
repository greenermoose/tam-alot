# Tamlinux knowledge corpus — milestones and work slices plan

Goal: empower a reader to become a PhD-level expert about anything they want
to know about their Tamlinux workstation.

Baseline: corpus **0.169.4** at `dev` commit `ed65d11` (2026-12-21):
2,209 HTML pages, ~829,000 words, 438 substantive (non-glossary,
non-bibliography) pages, median expert section 97 words overall / 370 words on
substantive pages, metadata complete on every page, 314 sandbox pages,
370 quiz pages, 91 pages with no inbound link, `revisions.json` covering
1,947 of 2,209 pages. Source analysis:
`tamlinux-knowledge-gaps-2026-12-21.md`; index:
`tamlinux-knowledge-index-2026-12-21.{md,csv,json}`.

## Versioning rule

Following the corpus's SemVer standard (`MAJOR.MINOR.PATCH`; minor = new
material, patch = fixes; 0.y.z = initial development):

- Each milestone is one **minor release**: 0.170.0, 0.171.0, … in order.
  A milestone version is declared only when its success checklist passes in
  full; `knowledge/version` is bumped to that version at the gate.
- Work slices landing between gates bump **patch** only (0.170.1, 0.170.2, …)
  and never create a milestone.
- **1.0.0** is reserved for the release gate where the corpus first credibly
  meets the PhD-level goal end to end. After 1.0.0, breaking reorganizations
  (moved/removed pages, changed metadata contract) bump major.
- No two milestones share a version; no milestone is skipped or reused. If a
  milestone is abandoned, its version is retired, not recycled.

## Agent protocol (applies to every slice)

1. One slice = one agent = one non-overlapping path claim (`tam-work`).
   Claim only the paths the slice edits; never blanket-stage; commit only
   claimed paths.
2. Slice size: 3–8 new pages, or one deepened cluster of existing pages.
   If a slice needs more, split it before starting.
3. Every new/changed page follows the authoring anatomy: complete metadata
   (title, topic, summary, keywords, level, kind, track, parent); novice /
   learner / expert sections; sandboxes and practice in learner only; quiz
   with `details.q` folds; expert section carries mechanisms, numbers,
   failure modes, and model answers (`details.q.open`), not student tasks.
4. Every factual claim that can rot (versions, defaults, prices, support
   status) carries a date or a bibliography entry. Primary sources preferred:
   specifications, RFCs, man pages, datasheets, papers.
5. Glossary terms used but not defined get a glossary page or a link to an
   existing one — no new dangling glossary links.
6. Slice verification before commit: corpus lint and guide tests pass
   (`make corpus-and-test` per the package-versions page), internal links in
   claimed paths resolve or are registered as generated (see 0.170.0),
   AI-assisted work recorded per `AI-BLAME.md`.
7. A slice is done when its pages pass review by a second agent or Fred
   against the milestone checklist items it touches — not when it is written.

## Milestone map

| Version | Milestone | Depends on |
|---|---|---|
| 0.170.0 | Agent-ready foundations and measurement | — |
| 0.171.0 | Tamlinux user core | 0.170.0 |
| 0.172.0 | Tamlinux builder core | 0.171.0 |
| 0.173.0 | Expert-depth pilot: top 50 pages | 0.170.0 |
| 0.174.0 | Research method, statistics, measurement | 0.170.0 |
| 0.175.0 | Data survival | 0.171.0 |
| 0.176.0 | Senses: audio, printing, scanning | 0.171.0 |
| 0.177.0 | Accessibility, input methods, i18n | 0.171.0, 0.176.0 |
| 0.178.0 | Programming craft | 0.172.0 |
| 0.179.0 | Systems depth | 0.173.0 |
| 0.180.0 | Network and security operations | 0.173.0 |
| 0.181.0 | Creation and office workflows | 0.176.0 |
| 0.182.0 | Foundations: mathematics, law, history, people | 0.174.0 |
| 0.183.0 | Mastery architecture and currency | 0.173.0–0.182.0 |
| 1.0.0 | PhD-level corpus release gate | all |

Milestones with no dependency between them may run in parallel lanes;
versions are still declared in numeric order, so a later milestone's slices
may land as patch releases while an earlier gate is pending, but its version
is not declared until every earlier milestone has passed.

---

## 0.170.0 — Agent-ready foundations and measurement

Objective: make the corpus measurable and safe for many agents at once, so
every later milestone can prove it succeeded.

Work slices:

- **170-1 Index in-repo.** Land the corpus indexer (or equivalent) and a
  generated index/metrics snapshot; document how to refresh it.
- **170-2 Link-target registry.** Classify every not-in-tree link target as
  generated-by-reader, planned page, or broken; record the registry in-repo.
  Resolve or register the top non-hub targets (`command.html`, `file.html`,
  `terminal.html`, `directory.html`, `tty.html`, `rootstock.html`,
  `scion.html`, `bud.html`, `help/manuals.html`).
- **170-3 Expert-depth standard.** Write the authoring standard for expert
  sections: mechanisms, quantities, trade-off tables, failure catalogs,
  primary sources, open problems; with one exemplar page rewritten to it.
- **170-4 Metrics dashboard.** Per-section page/word/level/sandbox/quiz/
  orphan/broken-link counts, regenerated by one command; baseline recorded.
- **170-5 Slice template.** A copy-paste work-slice brief (claim, paths,
  pages, checklist items, verification commands) agents must use.

Success checklist:

- [ ] One command regenerates the index and metrics; numbers match the
      0.169.4 baseline within explained deltas.
- [ ] Every not-in-tree link target is classified in the registry; zero
      unclassified targets.
- [ ] Expert-depth standard published with one exemplar page passing it.
- [ ] Slice template published and used by at least one real slice.
- [ ] Corpus lint and guide tests pass; `knowledge/version` = 0.170.0.

## 0.171.0 — Tamlinux user core

Objective: a reader can install, configure, and operate Tamlinux expertly
from the corpus alone. (Baseline: 19 tamlinux pages; `tam-last` 0 mentions.)

Work slices:

- **171-1 Install guide.** Rootstock install, bud/scion growth, first boot,
  verification, recovery from a failed install; fills `tamlinux/install.html`.
- **171-2 Tags, workspaces, multi-monitor.** The tag model, visible applied
  tags, window sets, whole-set switching across monitors, worked examples.
- **171-3 Keybindings and configuration reference.** Complete tables, config
  file locations and formats, defaults vs. overrides, undo/reset paths.
- **171-4 tam command family reference.** Every user-facing command, flags,
  exit codes, scripting contract.
- **171-5 Upgrade and rollback.** Cultivar/component versions in practice,
  candidate/Test/Run, returning to an earlier working state.
- **171-6 Everyday Tamlinux workflows.** Files, clipboard, screenshots,
  notifications, lock/idle, displays — the Tamlinux way, cross-linked to
  existing desktop pages instead of duplicating them.

Success checklist:

- [ ] Install guide exists and every page linking to it resolves.
- [ ] A new reader following only corpus pages can install and reach a
      working desktop (verified by a tester or a scripted walkthrough).
- [ ] Tag/workspace/multi-monitor model documented with diagrams/tables and
      at least one sandbox or worked example per concept.
- [ ] Keybinding and configuration reference is complete against the shipped
      defaults (checked mechanically where possible).
- [ ] `tamlinux/` section at least doubles in substantive pages; no
      Tamlinux concept named in the section lacks a page or glossary entry.
- [ ] Lint/tests pass; version = 0.171.0.

## 0.172.0 — Tamlinux builder core

Objective: a reader can build, extend, and debug Tamlinux itself.

Work slices:

- **172-1 tam-pane architecture.** Wayland protocols implemented/planned,
  surface/tag internals, input and output paths, failure modes.
- **172-2 Ta (tam-atom) toolkit.** Widget model, layout, rendering, text,
  accessibility hooks, a complete example application.
- **172-3 tam-last terminal.** Architecture, key handling, configuration,
  scripting/control surface. (Baseline: 0 mentions — this slice creates the
  topic.)
- **172-4 Lua scripting surface.** Lua 5.5 written 5.4-compatible rules, API
  reference, examples, sandboxing and error behavior.
- **172-5 Plugin API.** Beyond dock widgets: lifecycle, permissions,
  versioning, publishing, a worked plugin end to end.
- **172-6 Building and debugging Tamlinux.** Toolchain, build, test, logs,
  diagnostics, contributing a patch that gets accepted.

Success checklist:

- [ ] Dedicated pages exist for tam-pane, Ta, tam-last, Lua surface, plugin
      API; each meets the 0.170.0 expert-depth standard.
- [ ] Every public API/config surface named in the pages is checked against
      the code at a named commit; discrepancies fixed in code or docs.
- [ ] At least two complete worked examples (one Ta app, one plugin) that a
      reader can build by following the page.
- [ ] Glossary entries exist for rootstock, scion, bud, cultivar, host, fruit.
- [ ] Lint/tests pass; version = 0.172.0.

## 0.173.0 — Expert-depth pilot: top 50 pages

Objective: prove the expert layer can carry PhD weight, on the pages readers
actually use most.

Work slices:

- **173-1 Select the 50.** By inbound links, path membership, and section
  centrality from the index; publish the list with rationale.
- **173-2 Deepen in five batches of 10.** Each batch one agent slice:
  mechanisms, numbers, trade-offs, failure catalog, primary sources,
  open problems, model-answer folds.
- **173-3 Depth metrics.** Add per-level word counts and depth-standard
  compliance to the dashboard; report before/after.

Success checklist:

- [ ] All 50 pages pass the expert-depth standard on independent review.
- [ ] Median expert section on the 50 rises from ~370 to ≥900 words, with
      the increase being substance (reviewer-checked), not padding.
- [ ] Each deepened page cites at least two primary sources.
- [ ] No novice/learner regression: sandboxes stay in learner, quizzes intact.
- [ ] Lint/tests pass; version = 0.173.0.

## 0.174.0 — Research method, statistics, measurement

Objective: teach the reader to find out what nobody has written down.

Work slices:

- **174-1 Experimental design.** Questions, controls, confounds, replication,
  lab notebooks, reproducibility.
- **174-2 Statistics and probability.** Distributions, estimation, uncertainty,
  significance and its abuses, Bayesian vs. frequentist in practice.
- **174-3 Measurement.** Instruments, calibration, error budgets, timing and
  power measurement on a workstation, benchmark discipline.
- **174-4 Data analysis.** Cleaning, plotting, spreadsheets/scripts for
  analysis, honest charts.
- **174-5 Reading primary sources.** Papers, RFCs, specifications, man pages,
  datasheets; claim-vs-evidence appraisal; peer review and its limits.
- **174-6 Technical writing and teaching.** Reports, documentation, explaining
  to novice/learner/expert — the corpus's own craft.
- **174-7 Research path rebuild.** Rebuild `paths/research-practice.html` and
  `research/practice.html` around the new cluster with a capstone study.

Success checklist:

- [ ] New `research/` cluster of ≥10 substantive pages meeting the depth
      standard; statistics/probability have dedicated pages.
- [ ] At least three hands-on studies a reader can run on their own
      workstation with recorded-data templates.
- [ ] Capstone: reader designs, runs, and writes up an original measurement;
      rubric included.
- [ ] Lint/tests pass; version = 0.174.0.

## 0.175.0 — Data survival

Objective: the reader's life on the workstation survives disk death, theft,
mistakes, and account loss.

Work slices:

- **175-1 Backup principles.** 3-2-1, versioning, encryption, retention,
  backup vs. sync vs. snapshot vs. archive.
- **175-2 Backup tools in practice.** restic/borg-class tools, scheduling,
  verification, pruning; Tamlinux defaults.
- **175-3 Restore drills.** Bare-metal restore, single-file restore, timed
      drill script, failure catalog.
- **175-4 Sync and file sharing.** Syncthing/Nextcloud-class sync, NFS/SMB,
      conflict handling, phone sync.
- **175-5 Secrets and accounts.** Password managers, passkeys/FIDO2 in daily
      use, account recovery, digital estate, emergency access.
- **175-6 Personal data services.** Calendar/contacts (CalDAV/CardDAV),
      mail archiving, photo/document vaults, export and exit plans.
- **175-7 Data-survival path.** New learning path ending in a completed,
      verified restore.

Success checklist:

- [ ] Dedicated backup, restore, sync, and password-manager pages exist.
- [ ] A reader following the path ends with a verified, timed restore —
      the path's success test is the drill, not the reading.
- [ ] Every tool recommendation dated and version-pinned; exit/export
      covered for every service recommended.
- [ ] Lint/tests pass; version = 0.175.0.

## 0.176.0 — Senses: audio, printing, scanning

Objective: sound and paper work, and the reader understands the stacks.

Work slices:

- **176-1 Audio stack.** ALSA → PipeWire → WirePlumber, routing, latency,
      sample rates, Bluetooth audio, troubleshooting silence.
- **176-2 Audio practice.** Recording, microphones, voice, MIDI/DAW basics,
      podcast workflow.
- **176-3 Printing.** CUPS pipeline, drivers/IPP Everywhere, color, duplex,
      troubleshooting queues.
- **176-4 Scanning and OCR.** SANE, document workflows, OCR quality,
      archival PDFs.
- **176-5 Cameras and video devices.** Webcams, capture, permissions,
      video-call quality.

Success checklist:

- [ ] Dedicated PipeWire/WirePlumber, CUPS, and scanning pages exist
      (baselines: PipeWire 7 mentions, scanner 0).
- [ ] Each stack page has a symptom→cause→fix table and a diagnostic
      sandbox or command sequence.
- [ ] Lint/tests pass; version = 0.176.0.

## 0.177.0 — Accessibility, input methods, i18n

Objective: every reader can use the workstation, in their language, with
their body.

Work slices:

- **177-1 Accessibility stack.** AT-SPI, screen readers (Orca), magnification,
      contrast, motion, hearing, motor, cognitive accessibility.
- **177-2 Accessibility practice.** Testing a Tamlinux session with a screen
      reader and keyboard only; fixing what fails; authoring accessible pages.
- **177-3 Input methods.** IBus/Fcitx5 architecture, text-input/input-method
      protocols in tam-pane, Compose key, emoji input.
- **177-4 Locale and language.** Locales, collation, dates/numbers/currency,
      time zones, spell-checking, translation workflow.
- **177-5 Writing systems in use.** Beyond typography theory: shaping,
      bidirectional text, CJK input and fonts in daily use.

Success checklist:

- [ ] Dedicated screen-reader, AT-SPI, IBus/Fcitx5, Compose/emoji, and
      locale pages exist (baselines: Orca 0, AT-SPI 1, Fcitx 1, IBus 2
      mentions).
- [ ] A keyboard-only and a screen-reader walkthrough of core Tamlinux
      tasks is documented, with every blocker filed or fixed.
- [ ] Lint/tests pass; version = 0.177.0.

## 0.178.0 — Programming craft

Objective: the reader can build, debug, and ship software on the workstation.

Work slices:

- **178-1 Python for the workstation.** Automation, data, scripting vs. shell,
      packaging, virtual environments.
- **178-2 Version control.** Git model, branching, recovery from mistakes,
      collaboration, signing, large files.
- **178-3 Debugging and profiling.** gdb, strace/ltrace, perf, sanitizers in
      practice, core dumps, flame graphs, memory debugging.
- **178-4 Build systems.** Make, Meson, CMake, Ninja; reproducible builds.
- **178-5 Arch packaging.** PKGBUILD, AUR, makepkg, package signing,
      maintaining a package; rootstock packaging vs. Nix contrast.
- **178-6 IPC and services.** D-Bus, sockets, varlink-class interfaces,
      writing a daemon, systemd user services.
- **178-7 Testing and fuzzing.** Unit/property/fuzz testing, CI on a
      workstation, coverage and its limits.
- **178-8 Other languages survey.** Rust, Go, and when each earns its place;
      compiler internals primer.

Success checklist:

- [ ] Dedicated Python, git, debugging, build-system, and PKGBUILD pages
      exist (baselines: Python and git have no page).
- [ ] Each craft page has a learner exercise with a verifiable result.
- [ ] Median programming-section page rises above 800 words.
- [ ] Lint/tests pass; version = 0.178.0.

## 0.179.0 — Systems depth

Objective: under the desktop, the reader is an expert, not a tourist.

Work slices:

- **179-1 Kernel internals.** Scheduler, memory management, VFS, device model
      and drivers, modules, kernel configuration.
- **179-2 Filesystems in depth.** ext4, btrfs, XFS, ZFS; RAID/LVM; snapshots
      vs. backup; corruption and recovery; SMART/NVMe health.
- **179-3 systemd in depth.** Unit authoring, dependencies, journal forensics,
      timers, user vs. system, debugging boot and services.
- **179-4 Boot trust.** UEFI, Secure Boot, TPM/measured boot, initramfs,
      firmware updates (fwupd), recovery when trust breaks.
- **179-5 Power and thermal.** Suspend/resume debugging, battery health,
      thermal management, power measurement, old-hardware limits.
- **179-6 Tracing and performance.** eBPF, ftrace, perf in depth, whole-system
      performance analysis method.
- **179-7 Containers and VMs in depth.** Namespaces/cgroups, Podman, QEMU/KVM,
      virtio, isolation trade-offs.

Success checklist:

- [ ] Dedicated pages for drivers/device model, at least three filesystems,
      systemd unit authoring, Secure Boot/TPM, thermal, and eBPF exist.
- [ ] Each cluster includes a failure catalog with journal/log evidence
      patterns.
- [ ] Median systems-section page rises above 1,000 words.
- [ ] Lint/tests pass; version = 0.179.0.

## 0.180.0 — Network and security operations

Objective: the reader can run and defend a real network, starting at home.

Work slices:

- **180-1 Wi-Fi in depth.** Standards, bands, roaming, drivers/firmware,
      diagnosing weak links.
- **180-2 Home network design.** Addressing, IPv6, segmentation, DNS
      operations and DNSSEC, DHCP, router configuration.
- **180-3 VPNs and remote access.** WireGuard, SSH operations, Tailscale-class
      overlays, NAT traversal.
- **180-4 Firewalling and packet capture.** nftables, tcpdump/Wireshark,
      reading captures, diagnosing with evidence.
- **180-5 TLS and identity operations.** Certificates, ACME, pinning, key
      management in practice.
- **180-6 Sandboxing and supply chain.** Namespaces, seccomp, Landlock,
      package signing, SBOMs, dependency risk.
- **180-7 Privacy and incident response.** Telemetry, tracking, threat
      modeling in practice, detecting and responding to compromise, forensics
      basics.

Success checklist:

- [ ] Dedicated Wi-Fi, IPv6, WireGuard, nftables, packet-capture, and
      sandboxing pages exist.
- [ ] At least two capture/diagnosis exercises with sample data and model
      answers.
- [ ] Median security-section page rises above 1,000 words.
- [ ] Lint/tests pass; version = 0.180.0.

## 0.181.0 — Creation and office workflows

Objective: making things on the workstation, not only understanding it.

Work slices:

- **181-1 Office documents.** LibreOffice-class suites, formats and fidelity,
      templates, mail merge, accessibility of documents.
- **181-2 Spreadsheets and data.** Models, formulas, errors, charts, when to
      graduate to a database or script.
- **181-3 Writing and publishing.** Markdown, LaTeX, static publishing,
      citation/reference management, long-form workflow.
- **181-4 Photo and video workflows.** RAW workflow, editing, video editing,
      color pipelines in practice (building on the formats cluster).
- **181-5 Music and audio creation.** DAW, MIDI, synthesis, recording chain.
- **181-6 CAD, 3D, games, GIS.** Parametric CAD, 3D printing pipeline,
      gaming stack, maps/GIS basics.
- **181-7 Notes and personal knowledge.** Note systems, search, linking,
      export/exit, the Guide as a model.
- **181-8 Phone and migration.** Phone integration, moving from Windows/macOS
      with data intact.

Success checklist:

- [ ] Dedicated LibreOffice, spreadsheet, LaTeX, citation, video-editing,
      and CAD pages exist (baselines: LibreOffice/LaTeX 0 mentions).
- [ ] Each workflow page ends in a made artifact, not just knowledge.
- [ ] Lint/tests pass; version = 0.181.0.

## 0.182.0 — Foundations: mathematics, law, history, people

Objective: where the machine sits in the world.

Work slices:

- **182-1 Discrete mathematics and logic.** Sets, graphs, combinatorics,
      proof, computability limits.
- **182-2 Linear algebra and signal processing.** Vectors/matrices in
      graphics and audio, transforms beyond FFT, sampling in depth.
- **182-3 Information theory.** Entropy, compression limits, channel capacity,
      error correction in depth.
- **182-4 Licensing and law.** Copyright, free-software licenses, compliance,
      patents, trademarks, privacy/accessibility law, contracts for software.
- **182-5 History of computing.** Machines, operating systems, networks,
      free software; primary-source history.
- **182-6 Ergonomics and health.** Posture, eyes, RSI, hearing, attention,
      sustainable work habits.
- **182-7 Community and economics.** Open-source governance, funding models,
      maintaining a project, codes of conduct, succession.

Success checklist:

- [ ] Dedicated discrete-math, linear-algebra, information-theory, and
      licensing pages exist (baseline: licensing/copyright 0 mentions).
- [ ] History cluster cites primary sources, not only summaries.
- [ ] Lint/tests pass; version = 0.182.0.

## 0.183.0 — Mastery architecture and currency

Objective: "expert" becomes checkable, and stays true over time.

Work slices:

- **183-1 Competency map.** Every topic area with novice/learner/expert
      competencies; pages mapped to competencies; gaps visible by construction.
- **183-2 Prerequisites as data.** Machine-readable prerequisite metadata;
      paths generated/validated from it; orphan paths linked or retired.
- **183-3 Placement and assessment.** Diagnostic entry points per path,
      capstone standards and rubrics, teach-it-back step, portfolio evidence.
- **183-4 Currency system.** Dated claims registry, re-verification schedule,
      `revisions.json` coverage to 100% of pages, stale-page report.
- **183-5 Depth sweep.** Apply the expert-depth standard to the next 100
      substantive pages beyond the 0.173.0 pilot.
- **183-6 Orphan and link cleanup.** 91 orphan pages linked, merged, or
      retired with redirects; broken-link registry at zero unclassified.

Success checklist:

- [ ] Competency map covers every section; every substantive page maps to at
      least one competency.
- [ ] Every path has prerequisites, a placement entry, and a capstone with a
      rubric; zero orphan paths.
- [ ] `revisions.json` covers 100% of HTML pages; stale-claim report runs.
- [ ] Orphan pages < 10, each with a recorded reason.
- [ ] Lint/tests pass; version = 0.183.0.

## 1.0.0 — PhD-level corpus release gate

Objective: declare, with evidence, that the corpus meets its goal — or find
out exactly where it does not.

Work slices:

- **100-1 Independent audit.** Agents (or humans) not involved in writing
      sample pages per section against the depth standard and competency map.
- **100-2 Reader trials.** Novice, learner, and expert readers attempt
      capstones using only the corpus; every blocker filed and fixed or
      documented as a known limit.
- **100-3 Consistency pass.** Terminology, cross-links, metadata, duplicate
      titles resolved or justified, glossary completeness for terms used.
- **100-4 Release notes and contract.** What 1.0.0 promises: page/metadata
      stability, deprecation policy, how future breaking changes bump major.

Success checklist:

- [ ] Audit sample passes the depth standard in every section.
- [ ] Reader trials complete capstones in at least five topic areas using
      only the corpus.
- [ ] Zero unclassified broken links; orphan pages < 10 with reasons;
      metadata complete; `revisions.json` at 100%.
- [ ] Median expert section on substantive pages ≥ 700 words.
- [ ] Release notes published; `knowledge/version` = 1.0.0 — declared only
      on Fred's explicit instruction, per the stage discipline.

## What this plan deliberately does not do

- No new glossary bulk: glossary grows only to define terms the new material
  uses. Breadth is not the bottleneck; depth and Tamlinux itself are.
- No rewriting the strong clusters (typography, image formats, email,
  databases, cryptography theory) except where the depth sweep reaches them.
- No dates: milestones are ordered and gated by checklists, not calendar.
  Patch releases between gates keep agents unblocked without diluting what a
  milestone version means.
