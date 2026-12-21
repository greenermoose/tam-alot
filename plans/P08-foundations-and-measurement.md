# P08 · PH06 Foundations and measurement

**Status:** In progress (corpus `0.171.1`). Metrics baseline landed
2026-12-21 (W64): build-index writes `metrics.json`, `make metrics`
in tam-bud prints it, and W64 reconciles it against R4/P07. Cross-volume
manifests checked landed 2026-12-21 (W65): tam-bud's
`tools/check-volume-manifests.lua` enforces both manifests in tam-alot
`make check` and tam-bud `corpus-check` with `TAM_ALOT_SRC`, and the
standalone Volume 1 build was verified (it passes; the earlier "broken"
note was stale). The expert-depth standard landed 2026-12-21 (W66,
corpus 0.169.11): `docs/corpus-pedagogy.md` states it and
`knowledge/security/modular-arithmetic.html` is the exemplar, passed
by a non-author review. A review of that exemplar in W67 (corpus 0.170.0)
found it short of the standard and deepened it. A non-author
review in W68 (corpus 0.170.1) reran every command, recomputed
every number and checked W67's unrefetched claims against primary
sources; one stale undated RSA-250 superlative was corrected
(RSA-260, 862 bits, factored September 2026). The Tamlinux-component
exemplar was authored in W69 (corpus 0.171.0) and reviewed by a
non-author session in W71 (corpus 0.171.1): every printed command
rerun, every number recomputed, source claims checked at tam-pane
`b2214e4`; pass with corrections (the `msg desktop` argument
guard, two citation locations, the scratchpad own-monitor
qualifier, a definition of `occupied`, and the set-mode
selection-bit count), subject to Fred's acceptance. The
slice brief landed 2026-12-21 (W72, corpus 0.171.2), PH06's last
work item; Fred accepted W68 on 2026-12-21, and PH06 closes when
he accepts W71.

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
- **Exemplar deepened. (Done at 0.170.0, W67.)** Claude Code reviewed
  the W66 exemplar for fitness as a model for agents and found it short
  of the standard. Its only sources were two textbooks, so it fell
  short of P11's two primary sources. It never showed where the
  arithmetic runs on a workstation. Its RSA trade-off omitted the
  trapdoor, which is the reason the ring is used. Its awk example
  failed silently above 2^53, a failure its own catalog missed. It had
  no measured quantity, and its "no open problem" overstated what is
  settled: whether factoring is hard and when quantum computers arrive
  are both open. W67 rewrote the expert section to fix each of these and
  added six bibliography entries. It also added four things to the
  standard: workstation grounding, predict-then-measure, at least two
  primary sources cited in place, and the rule that every number and
  command is checked. The reviewer must be named and must rerun the
  checks. An annotated map of the exemplar is in
  `docs/corpus-pedagogy.md`. Novice and learner sections are unchanged.
- **Exemplar reviewed. (Done at 0.170.1, W68.)** A fresh Muse
  session (muse-ember-1.1), not the W67 author, reviewed the deepened
  exemplar against the standard: every printed command rerun and
  matched, every number recomputed, and the claims W67 listed as
  unrefetched verified in primary sources (Heninger percentages, GNFS
  constant, SP 800-57 Table 2 strengths, ML-KEM `q` in FIPS 203, Lua
  manual section numbers). One defect: the undated claim that RSA-250
  was the largest challenge number factored had gone stale (RSA-260,
  862 bits, September 2026, factors independently multiplied back to
  `N`); the sentence now states dated facts citing a new Lu 2026
  bibliography entry. Verdict: pass with that correction; Fred
  accepted it on 2026-12-21, so the exemplar counts as passed.
- **Tamlinux-component exemplar. (Authored at 0.171.0, W69; reviewed
  at 0.171.1, W71.)** `knowledge/desktop/navigation/workspaces.html` rewritten
  to the standard around tam-pane's tag-mask model, from tam-pane
  source at commit `b2214e4`: reference table tied to the owning
  functions, mechanism from bindings through set-mode mapping to
  `ext_workspace_manager_v1` publication and commit, predicted
  quantities (masks, 10 slots, parked cap 8, staged-request cap 256)
  against a dated `tam-pane msg tags` measurement on
  `bosgame-tamlinux`, trade-offs, a failure catalog including the
  parked-output journal line from `src/monitor.c`, self-checking
  advanced usage, and folded model answers. Novice and learner
  sections unchanged. `docs/corpus-pedagogy.md` gains the annotated
  map. The non-author review (W71) reran every command, recomputed
  every number and checked each source claim at `b2214e4`; verdict
  pass with corrections, subject to Fred's acceptance before
  PH06 can close (Fred accepted W68 on 2026-12-21).
- **Slice brief. (Done at 0.171.2, W72.)** A short template in `docs/` (claim, owning volume,
  pages, acceptance items, commands) that the next phases use. Include
  a reviewer checklist taken from the standard's parts and rules: rerun
  every command, recompute every number, list the primary sources, and
  say what an expert would expect that is missing. Add the checks from
  the 2026-12-21 documentation northstar (W70) that the linter cannot
  make: the page's kind and declared levels fit what it does; title and
  keywords use the words a reader would search for; claims carry
  planned, proposed, untested or measured where they need it; generic
  configuration is linked, not restated; warnings come before steps,
  and each step says what the reader should now see; superseded pages
  are retired as `docs/corpus-authoring.md` describes.

## Acceptance

- One command regenerates the metrics; the baseline is recorded.
- The manifests are checked by a command that runs in `make check` or
  `make corpus-check`, or the record says why not.
- The standard and both exemplar pages (mathematical and Tamlinux
  component) are published, and each passes review against it by a
  named reviewer who is not the author.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added. New tool code is Lua 5.5 in tam-bud; `make lint-sync` here
if rule data changes.

## Risks

- Metrics drift into a target: word counts invite padding. The standard
  is judged by a reviewer, and counts are reported, not gated.

## Open points

- None.
