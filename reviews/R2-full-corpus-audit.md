# R2: Full corpus audit

- **Date:** 2026-12-09
- **Reviewer:** GitHub Copilot CLI 1.0.123, Auto mode
- **Revision:** `cba64ebc12b518d3527d48e09b519642e72df790`
- **Scope:** Volume 1 knowledge corpus, curated tldr data, corpus lint/vendor
  copy, cross-volume manifests and the assembled Guide. The C reader
  implementation and product component code were outside this corpus-focused
  review except where they directly determine corpus behavior or authority.

## Summary

Volume 1 passes its native lint, assembled corpus, repository and extended
review-lint checks. The previous W34 audit finding for missing BMFF cites is
fixed. Two style/status findings remain: two learner-facing pages still describe
`tam-nut` as scheduled to become `tam-bud`, contrary to the live Volume 0
transition wording, and the authoring page continues to use the retired
"beginner/beginners" terms.

## Findings

### 1. Two pages retain the old bud-rename status (medium)

- **Where:** [Botanical terminology](../knowledge/tamlinux/design/terminology.html#L27),
  [Power and hardware](../knowledge/systems/power.html#L160)
- **What:** Both pages say `tam-nut` is scheduled to be renamed `tam-bud` in
  Tamlinux 1.0.0 or otherwise describe that future rename. Volume 0 now
  describes a live transition from `tam-nut`/`tam-bundle` to `tam-bud` and
  source installs.
- **Evidence:** Rendering the terminology page showed the `tam-nut`/1.0.0
  statement exactly. Volume 0's [bud glossary](../../tam-bud/knowledge/glossary/b/bud.html#L17)
  says Tamlinux is "transitioning" now; tam-bud revision
  `b1e62d23b7123da9df94f2e592b34733ea2a78af` and corpus version `0.160.1`
  record the installed implementation name.
- **Fix:** Replace both future-rename statements with the current transition
  wording and confirm shipped/installed package names with the local package
  database. Keep Nix, Home Manager and tam-bundle explicitly historical or
  transitional where appropriate.
- **Status:** open; this continues W34's F2

### 2. Authoring page uses retired beginner terminology (low)

- **Where:** [Authoring knowledge pages](../knowledge/tamlinux/development/authoring.html#L25),
  [the same page](../knowledge/tamlinux/development/authoring.html#L33),
  [aside label](../knowledge/tamlinux/development/authoring.html#L110),
  [beginner simplification](../knowledge/tamlinux/development/authoring.html#L143)
- **What:** The page uses "beginners", "beginner" and "beginner simplification"
  after Novice/Learner/Expert became the corpus terms.
- **Evidence:** `docs/corpus-authoring.md` and `docs/corpus-style.md` retire
  the beginner/intermediate names for living pages and require Novice,
  Learner and Expert terminology.
- **Fix:** Rewrite the general prose and aside/table labels to "Novice",
  "novice readers" or "Novice simplification" as the sentence's meaning
  requires. Remove the remaining beginner wording.
- **Status:** open

## Verified correct

- W34 finding F1 is fixed: the BMFF expert paragraph now cites the relevant
  ISO entries and lists Sources in the corpus.
- `make lint` passed with no findings.
- `make lint-review` passed the review-only extended first-mention list.
- `make corpus-check` passed; 2,267 pages parsed/rendered and 0 broken links.
- `make check` passed repository structure, version sync, docs-reference and
  unit checks.
- The assembled corpus has 2,205 HTML files in Volume 1; tam-bud has 62
  HTML files. The higher shared corpus version is `0.160.1`.
- Cross-volume and public-boundary searches found no private session,
  conversation or real-home paths in the corpus sources.
- Recent session evidence was sampled; W38 correctly records the GLES2
  Khronos specification and tam-pane/visuals authority rather than inventing
  a source.

## Verification

- `make lint`: passed.
- `make lint-review`: passed.
- `make corpus-check`: passed; 2,267 pages parsed/rendered and 0 broken
  links.
- `make check`: passed repository, unit, lint and check-repo checks.
- `tam show --pipe` rendered the botanical terminology page successfully and
  showed the stale learner text exactly.

## Limits

- This review did not modify or bump the corpus.
- It did not verify every third-party technical statement. General knowledge
  and named standards were sampled against the repository's own sourcing rules.
- The existing tam-alot R1 tooling benchmark is a separate historical
  evidence record and was not rerun.
