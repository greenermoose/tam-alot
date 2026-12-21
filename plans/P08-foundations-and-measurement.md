# P08 · PH06 Foundations and measurement

**Status:** In progress (corpus `0.169.11`). Metrics baseline landed
2026-12-21 (W64): build-index writes `metrics.json`, `make metrics`
in tam-bud prints it, and W64 reconciles it against R4/P07. Cross-volume
manifests checked landed 2026-12-21 (W65): tam-bud's
`tools/check-volume-manifests.lua` enforces both manifests in tam-alot
`make check` and tam-bud `corpus-check` with `TAM_ALOT_SRC`, and the
standalone Volume 1 build was verified (it passes; the earlier "broken"
note was stale). The expert-depth standard landed 2026-12-21 (W66,
corpus 0.169.11): `docs/corpus-pedagogy.md` states it and
`knowledge/security/modular-arithmetic.html` is the exemplar, passed
by a non-author review. The slice-brief item remains.

## Goal

Make the corpus measurable from the repository, so every later phase can
show what it changed, and give agents one depth standard to write to.

## Versions

Assigned at landing (P07). Work items:

- **Metrics from the build. (Done at 0.169.9, W64.)** Extend tam-bud's `build-index` output (it
  already writes `coverage.json`) with per-section page, word, per-level
  word, sandbox, quiz, orphan and source counts, in Lua 5.5. One make
  target prints the table. Record the baseline in a `work/` record and
  explain each difference from R4's numbers. This is tam-bud work.
- **Cross-volume links checked. (Done at 0.169.10, W65.)** Make the two
  manifests (`knowledge/volume0-pages.tsv`,
  `tam-bud/knowledge/volume1-pages.tsv`) enforced, or record why not.
  tam-bud's `tools/check-volume-manifests.lua` (Lua 5.5, unit-tested)
  validates every row against the pages (right volumes, real links for
  `neutral-keep`, none for `remove-link`, no duplicates) and every actual
  cross-volume link against the manifests, exempting only the targets a
  standalone Volume 1 build provides itself (`index.html`, generated
  glossary indexes). It runs in tam-alot `make check` (`manifests`
  target) and tam-bud `make corpus-check` with `TAM_ALOT_SRC`. The
  standalone Volume 1 build passes `make corpus-check` without tam-bud
  (2,221 pages, verified in W65), so it is kept, not retired; the stale
  "broken" notes in AGENTS.md and WHATNOW are corrected. Cleanup at
  landing: 165 wrong-volume rows and 8 stale sources removed, 34
  undeclared links declared.
- **Expert-depth standard. (Done at 0.169.11, W66.)** Added to
  `docs/corpus-pedagogy.md` what an expert section carries: mechanism,
  quantities, trade-offs, a failure catalog, primary sources, open
  problems, folded model answers — judged by a non-author reviewer,
  never gated by word counts. `knowledge/security/modular-arithmetic.html`
  rewritten to it as the exemplar; the first non-author review failed
  the draft (an RSA correctness error and a missing Improve it block),
  both were fixed, and the re-review passed.
- **Slice brief.** A short template in `docs/` (claim, owning volume,
  pages, acceptance items, commands) that the next phases use.

## Acceptance

- One command regenerates the metrics; the baseline is recorded.
- The manifests are checked by a command that runs in `make check` or
  `make corpus-check`, or the record says why not.
- The standard and its exemplar page are published; the exemplar passes
  review against it.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added. New tool code is Lua 5.5 in tam-bud; `make lint-sync` here
if rule data changes.

## Risks

- Metrics drift into a target: word counts invite padding. The standard
  is judged by a reviewer, and counts are reported, not gated.

## Open points

- None yet.
