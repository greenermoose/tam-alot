# P07 · Program: a corpus that can make a PhD-level expert

**Status:** In progress (corpus `0.170.0`): PH06 (P08) is under way.
Phase order accepted by Fred, 2026-12-21. PH21 (P23) added on Fred's acceptance, 2026-12-21.

## Goal

Empower a reader to become a PhD-level expert about anything they want to
know about their Tamlinux workstation (Fred, 2026-12-21). This plan holds
the rules every phase P08–P22 shares; each phase has its own plan.

Sources: review R4 (`reviews/R4-knowledge-gaps-2026-12-21.md`) and the
milestone plan Fred committed in `66a2e7e`
(`plans/tam-alot-plan-2026-12-21.md`, folded into P07–P22 and removed;
read it with `git show 66a2e7e:plans/tam-alot-plan-2026-12-21.md`).
The documentation northstar of the same date
(`git show 428bd1e:plans/tamlinux-documentation-northstar.md`) was
folded into `docs/corpus-authoring.md`, P08, P09, P21, P22 and the
P24, and removed (W70); its three research reports are in
`ideas/`.

The northstar put the goal's operational half this way: expertise is
worth little if the reader cannot find it at the moment of confusion,
trust it to match the installed version, or reach it with the network
down. Every phase keeps those three conditions.

## Baseline

Volume 1 at `ed65d11` (0.169.4): 2,209 pages, about 829,000 words, 438
substantive (non-glossary, non-bibliography) pages; median expert section
370 words on substantive pages; 314 sandbox pages, 370 quiz pages, 91 pages
with no inbound link, `revisions.json` covering 1,947 pages. Volume 0 (67
pages in tam-bud) was not counted. These numbers came from an index that is
not in any repository; P08 regenerates them reproducibly and replaces them.

## Phase order

| Phase | Plan | Work | Depends on |
| --- | --- | --- | --- |
| PH06 | P08 | Foundations and measurement | P06 C2 |
| PH07 | P09 | Tamlinux user core | PH06 |
| PH08 | P10 | Tamlinux builder core | PH07 |
| PH09 | P11 | Expert-depth pilot: 12 explanation pages | PH06 |
| PH10 | P12 | Research method, statistics, measurement | PH06 |
| PH11 | P13 | Data survival | PH06 |
| PH12 | P14 | Senses: audio, printing, scanning, cameras | PH06 |
| PH13 | P15 | Accessibility, input methods, locale | PH12 |
| PH14 | P16 | Programming craft | PH08 |
| PH15 | P17 | Systems depth | PH06 |
| PH16 | P18 | Network and security operations | PH06 |
| PH17 | P19 | Creation and office workflows | PH12 |
| PH18 | P20 | Foundations: mathematics, law, history, people | PH10 |
| PH19 | P21 | Mastery architecture and currency | PH09–PH18, PH21 |
| PH20 | P22 | Release gate for 1.0.0 | all |
| PH21 | P23 | Hardware depth | PH06 |
| PH22 | P24 | Help entry points, starting with `tam` | PH07 slices (accepted) |

The table shows what a phase needs, not the running order. The running
order is the slice order under "Ready slices": gaps first.

Phases with no dependency between them may run at the same time in
separate claims. Tamlinux itself comes first because it is the corpus's
reason to exist and its thinnest part; the depth pilot and research method
run beside it because they raise every later phase.

PH21 (P23) was added after the first order was accepted, because the
goal covers hardware as well as software and no earlier phase teaches
the devices themselves. It runs beside PH15 (P17), and PH19 and PH20
depend on it.

## Versions

The corpus keeps its existing rule (AGENTS.md): tam-bud and tam-alot share
one version series; new pages bump minor, fixes bump patch, set by hand in
the same commit as the work. Phases do **not** reserve version numbers:
other sessions take minors in the shared series at any time (0.168.0 and
0.169.0 were such pages), so a reserved 0.170.0 would collide. A phase is
closed at whatever version lands its last item, and the ROADMAP row
records that version. 1.0.0 is not a number an agent sets; see P22.

## Ready slices

Corpus slices are numbered CS01, CS02 and so on across all plans, in the
order they are to be done. Next free number: CS07.

| Slice | Plan | Work |
| --- | --- | --- |
| CS01 | P13 | Backup and restore |
| CS02 | P16 | Git |
| CS03 | P12 | Measurement and statistics |
| CS04 | P16 | Debugging with gdb and a core dump |
| CS05 | P18 | Wi-Fi and the home network |
| CS06 | P16 | Arch packaging |

A session takes the lowest-numbered slice whose Status is `todo`, whose
Who is `agent` and whose Needs are met. These rules cover every slice:

- It adds or changes what a reader can learn. A slice that only plans,
  ranks, counts or records is not a slice.
- The page paths in an entry are proposals. Check both volumes for an
  existing page and a clashing topic name first, and correct the entry
  in the same commit if a path changes.
- Use skill ids already in the registry. Declare only the levels a page
  needs.
- Run the exercise again before printing it. The trial recorded in an
  entry shows that it can work, not what the page should quote.
- When no slice is ready, write the entry for the next missing topic in
  P13, P16, P12, P18, P14 or P17, in that order, and do that slice in
  the same session.
- Pilot clusters (P11) come after CS03, one between each two gap slices.

## Rules for every slice

1. One slice, one claim. Claim only the paths the slice edits, in every
   repository it touches; commit only those paths.
2. A slice is 3–8 new pages or one deepened cluster. Split bigger work
   before starting.
3. Find the owning volume first. Install, help, desktop navigation and
   session, and the `tamlinux/` index live in tam-bud; that is tam-bud
   work with its own claim.
4. Start from `docs/templates/` and follow `docs/corpus-authoring.md`,
   `docs/corpus-style.md` and `docs/corpus-pedagogy.md`. Declare only the
   levels a page needs; do not pad.
5. Source Tamlinux claims from the owning component at a named commit, as
   C2 did. Date or cite any claim that can rot (versions, defaults,
   support status), preferring specifications, RFCs, man pages and papers.
6. Teaching examples run as shown and print what the page says, in shell
   or Lua 5.5. Label invented data as invented. Expert sections ground
   the topic on the workstation: the hardware, kernel interface,
   library or Tamlinux component that does the work, with a read-only
   command that shows it. Model new expert sections on the exemplar
   named in `docs/corpus-pedagogy.md`.
7. Define every new term: link an existing glossary page or add one. The
   glossary grows only for terms the new material uses.
8. Before committing: `make lint` and `make corpus-check` here; a version
   bump; a `work/` record; AI trailers per `AI-BLAME.md`.
9. A second agent or Fred reviews each slice against its phase's
   acceptance list. The reviewer is named in the slice's record,
   reruns its commands and arithmetic, and has not seen the author's
   reasoning. Prefer a different model from the author's. The reviewer
   also tries the page's claims on the live desktop, not only the
   commands it prints (W89).
10. Fred is asked once per phase, not once per slice: he tries one page
   as a reader and says whether it helped. A slice is done when its
   review passes. Do not write "awaiting Fred" on a slice or make a
   commit only to record an acceptance.

## What this program does not do

- No glossary bulk; breadth is not the bottleneck.
- No rewrite of the strong clusters (typography, image formats, email,
  texting, media sanitization, databases, cryptography theory) except
  where the depth work reaches them.
- No calendar dates; phases are ordered and closed by their acceptance
  lists.
- Word-count targets are indicators a reviewer reads, never the test.
- No second documentation home. A future website or wiki shows the
  Guide's pages; it does not hold pages of its own that can disagree
  with the installed Guide.
- No accounts, sign-in, points, badges, streaks or chat assistant in
  front of a person. Progress, if the reader keeps any, stays on the
  machine.
- No restating generic configuration the Arch Wiki covers
  (`docs/corpus-authoring.md`, "What the Guide writes and what it
  links").

## Decisions

- Decided by Fred, 2026-12-22: gaps come first, starting with backup.
  This replaces the running order accepted on 2026-12-21; the phases and
  their plans stand. The pilot shrinks from 50 pages to 12 (P11), the
  PH07 walkthrough holds up only PH07's own closure, and Fred reviews
  once per phase.
- Decided by Fred, 2026-12-21: the phase order above stands.
- Decided by Fred, 2026-12-21: P06's C3 moves into P21 and C4 is replaced by the topic
  phases P09–P20.
- Decided by Fred, 2026-12-21: 1.0.0 covers both volumes and the `tam` reader
  together (P22).
- Decided by Fred, 2026-12-21: P23 (hardware depth) is accepted as PH21,
  after PH09, beside PH15, and before PH19 and PH20.
- Decided by Fred, 2026-12-21: P24 (help entry points) is accepted as
  PH22 on the middle path: `tam` first, after PH07, then one program at
  a time.
- Decided by Fred, 2026-12-21: no translation before 1.0.0. Pages are
  written to be translation-ready (`docs/corpus-authoring.md`), and
  translation is revisited after 1.0.0.
- Decided by Fred, 2026-12-21: new style rules go in the existing Lua
  linter (rule data in tam-bud, synced here with `make lint-sync`). No
  new tools or dependencies, so no Vale.

## Open points

- None.
