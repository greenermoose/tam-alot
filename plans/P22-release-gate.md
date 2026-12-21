# P22 · PH20 Release gate for 1.0.0

**Status:** Not started (corpus `0.169.7`).

## Goal

Show with evidence that the Guide meets its goal, or find exactly where
it does not.

## Versions

Work items:

- Independent audit: reviewers who did not write the pages sample every
  section against the depth standard and competency map.
- Reader trials: novice, learner and expert readers attempt capstones
  using only the Guide; every blocker filed and fixed or written down as
  a known limit.
- Consistency pass: terms, links, metadata, duplicate titles, glossary
  completeness.
- Release notes and contract: what 1.0.0 promises about page paths and
  metadata, and how later breaking changes bump the major number.

## Acceptance

- The audit sample passes in every section.
- Reader trials finish capstones in at least five areas.
- No unclassified broken links; fewer than ten orphans, each with a
  reason; `revisions.json` on every page.
- The search questions (P21) return their pages first, and no Tamlinux
  page is flagged stale against the candidate's version.
- Fred's "Release" for the exact candidate. No agent sets 1.0.0.

## Dependencies

None added.

## Risks

- Declaring done by count. The audit and trials decide, not the metrics.

## Decisions

- Decided by Fred, 2026-12-21: 1.0.0 covers both volumes and the `tam` reader
  together, since they share one version series. The gate's audit and
  trials therefore include Volume 0 and the reader.
- Decided by Fred, 2026-12-21: the gate requires the P21 search
  questions to pass and no Tamlinux page to be out of date for the
  candidate's version (added in W70).

## Open points

- None.
