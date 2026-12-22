# P12 · PH10 Research method, statistics and measurement

**Status:** In progress: CS03 done at corpus `0.188.0` (W96); further
slices follow the P07 order. Builds on W50's
`research/practice.html` and the Research practice path.

## Goal

Teach the reader to find out what nobody has written down.

## Versions

Assigned at landing. Work items:

- Experimental design: questions, controls, confounds, replication,
  notebooks, reproducibility.
- Statistics and probability: distributions, estimation, uncertainty,
  significance and its misuse.
- Measurement: instruments, calibration, error budgets, timing and power
  measurement on a workstation, benchmark discipline.
- Data analysis: cleaning, plotting, honest charts, with shell and Lua
  examples.
- Reading primary sources: papers, RFCs, specifications, man pages,
  datasheets; telling a claim from evidence; peer review and its limits.
- Technical writing and teaching, including the novice, learner and
  expert levels the Guide itself uses.
- Rebuild the research path around this cluster with a capstone study.

## Slices

Ready to run; the shared rules are in P07, "Ready slices".

### CS03 — Measurement and statistics

- **Status:** done 2026-12-22, 0.188.0 (W96)
- **Who:** agent
- **Needs:** nothing
- **Reader can then:** time something, state the result with its
  uncertainty, and say whether two results really differ.
- **Claim:** the pages below, `knowledge/research/practice.html`,
  `knowledge/paths/research-practice.html`, new glossary and bibliography
  pages, version files, ROADMAP, this plan and `work/`.
- **Pages (new, under knowledge/research/):**
  1. measurement.html — what is measured, resolution, bias, noise, and
     warm-up; one change at a time.
  2. describing-data.html — median, mean, spread, outliers and
     distributions, with a text plot.
  3. uncertainty.html — standard error, confidence intervals, comparing
     two results, and how significance is misused.
- **Sources:** the NIST/SEMATECH e-Handbook of Statistical Methods and
  the JCGM Guide to the Expression of Uncertainty in Measurement, each
  read where its claim is cited. A textbook does not count.
- **Exercise (trial run on bosgame, W93):** a short Lua 5.5 script times
  one loop 30 times and prints n, minimum, median, mean, maximum,
  standard deviation and standard error. Three W93 runs gave medians of
  24.09, 24.60 and 24.63 ms. Have the reader repeat the run and find
  that whole runs can differ by more than one run's standard error
  suggests, then explain why (the samples are not independent).
- **Leave out:** textbook probability not needed by the exercise; it
  gets its own later slice. Link algorithms/measuring-performance.html
  and do not repeat it.
- **Done when:** the script runs as printed under stock Lua 5.5; every
  statistic on the pages is recomputed by the reviewer; the research
  path includes the pages; lint and corpus-check pass; the reviewer
  block is filled.

## Acceptance

- At least ten substantive `research/` pages meet the depth standard;
  statistics and probability have their own pages.
- At least three studies a reader can run on their own machine, with a
  template for recording data.
- A capstone with a rubric: design, run and write up an original
  measurement.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Statistics pages drift into textbook breadth. Tie each to a
  measurement a reader makes on the workstation.

## Open points

- None yet.
