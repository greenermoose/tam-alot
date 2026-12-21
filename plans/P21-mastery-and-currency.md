# P21 · PH19 Mastery architecture and currency

**Status:** Not started (corpus `0.169.7`). Takes in P06's Phase C3
(advanced path contracts and lenses), as Fred decided on 2026-12-21.

## Goal

"Expert" becomes something a reader can check, and the Guide stays true
over time.

## Versions

Assigned at landing. Work items:

- Competency map: novice, learner and expert competencies for every
  area, with pages mapped to them, so gaps show by construction. Starts
  from the skills registry in tam-bud.
- Prerequisites as data, with paths checked against them; the four paths
  with no inbound link linked or retired.
- Placement and assessment: an entry diagnostic per path, capstones with
  rubrics, a teach-it-back step.
- Currency: dated claims, a re-check schedule, `revisions.json` on every
  page, a stale-page report. Tamlinux's own pages are re-checked against
  the version that ships them before each corpus milestone.
- Search questions (from the 2026-12-21 documentation northstar, W70): a
  fixed list of real questions in readers' words ("move a window to
  another monitor", "Wi-Fi stopped working", "what is a tag"), each
  with the page it must return first, run by a Lua 5.5 check in tam-bud
  against the reader's own search. A question that fails gets a better
  title or keywords, or a new page. This item may run earlier as its own
  slice, since every phase benefits from it.
- Depth sweep: the next 100 substantive pages after P11.
- Orphans: the 91 pages with no inbound link linked, merged or retired.

## Acceptance

- Every substantive page maps to at least one competency.
- Every path has prerequisites, a placement entry and a capstone with a
  rubric; no orphan paths.
- `revisions.json` covers every page and the stale-page report runs.
- The search-question check runs in `make corpus-check` and passes.
- Fewer than ten orphan pages, each with a recorded reason.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added. Follows PH09–PH18 and PH21 (P23, hardware depth). Tool changes are Lua 5.5 in tam-bud.

## Risks

- Assessment that rewards recall. Capstones ask for made or measured
  work.

## Decisions

- Decided by Fred, 2026-12-21: keep the search-question check and the
  re-check of Tamlinux pages against their shipping version (added in
  W70), in this plan and in the 1.0.0 gate (P22).

## Open points

- What counts as out of date for a Tamlinux page. `revisions.json`
  records when a page changed, not whether it is still true; define the
  test when this phase starts.
