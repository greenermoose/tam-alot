# P06 · Corpus reliability and sourced depth (Phases A–D)

**Status:** In progress (corpus `0.169.7`, branch `dev`). Phases A, B and
C1 done; C2 has one cluster left. This plan writes down the plan agreed in
W48, which until now lived only in `work/WHATNOW`.

## Goal

Make every page clear, accurate and not misleading at every reader level,
before the corpus grows (Fred, 2026-12-19: "Everything, in sequence").

## Versions

| Phase | Work | Versions | Status |
| --- | --- | --- | --- |
| A | Correct stale authority, retired desktop wording, skills map, teaching samples (W48) | 0.166.8 | Done |
| B | Sync the hardened linter and fix what it surfaced (W49) | 0.166.9 | Done |
| C1 | Research practice tutorial and path (W50) | 0.167.0 | Done |
| C2 | Source thin expert sections from the owning component, one cluster per session (W51–W61) | 0.167.1–0.169.7 | In progress: the Input devices cluster of `desktop/commands.html` remains |
| C3 | Advanced path contracts and lenses | — | Moved to P21 (PH19) |
| C4 | Remaining curriculum gaps (`docs/curriculum-gaps.md`) | — | Replaced by the topic phases P09–P20, from review R4 |
| D | Records and handoff | — | Done at each phase close from now on, not as a separate phase |

## Acceptance

- C2: the Input devices cluster is sourced from its owning commands, with
  read-only checks, and no learner row disagrees with the source.
- `make lint` and `make corpus-check` pass; the version is bumped with
  the work.
- Fred accepts the phase. Stop at the phase boundary for his direction.

## Dependencies

None added or removed.

## Risks

- C2 sessions overlap other sessions' version bumps; re-read VERSION and
  ROADMAP before committing (WHATNOW, WATCH OUT).

## Open points

- Fred to confirm the moves of C3 and C4 above (proposed 2026-12-21,
  when R4 and the program plan P07 were folded in). Until he does, C3 and
  C4 still stand as he agreed them.
