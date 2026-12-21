# P08 · PH06 Foundations and measurement

**Status:** In progress (corpus `0.169.9`). Metrics baseline landed
2026-12-21 (W64): build-index writes `metrics.json`, `make metrics`
in tam-bud prints it, and W64 reconciles it against R4/P07. The
manifests, expert-depth standard and slice-brief items remain.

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
- **Cross-volume links checked.** Make the two manifests
  (`knowledge/volume0-pages.tsv`, `tam-bud/knowledge/volume1-pages.tsv`)
  enforced, or record why not; WHATNOW notes the standalone Volume 1
  build is broken, so fix or retire that build first.
- **Expert-depth standard.** Add to `docs/corpus-pedagogy.md` what an
  expert section carries: mechanism, quantities, trade-offs, a failure
  catalog, primary sources, open problems, folded model answers. Rewrite
  one page to it as the exemplar.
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
