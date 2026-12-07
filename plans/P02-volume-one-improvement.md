# P02 · Improve Volume 1 Quality and Coverage

**Status:** Done (2026-12-07, corpus version `0.157.1`, branch `dev`)

Build on the established Volume 1 (0.151.0) by fixing the corpus audit findings, hardening the checker, and extending tutorial coverage so the Guide carries a complete novice to expert mastery.

## Background

Volume 1 was established in P01 (0.151.0). The 2026-12-02 corpus audit (work/history/2026-12-02-tam-corpus-audit.md) found four mechanical gaps across the assembled 2010-page Guide:

| ID | Finding | Scale |
|---|---|---|
| S1 | 65 acronym glossary titles lack an expansion (bare initialisms) | 65 pages |
| S2 | 769 acronym + 581 multiword first mentions don't link to their glossary page | 370 pages affected |
| S3 | 1193 term pages have no specific bibliography source; policy exempts general Linux knowledge | Decision needed |
| S4 | 359 unresolved acronym tokens; standard-designator tokens are actionable | 904 occurrences |

The audit also recommended adding the title-format check and a curated first-mention check to the corpus checker so rules stop drifting.

## Scope

This plan addresses:
1. **Fix S1** — Expand the 65 bare acronym titles to `ACRONYM (Meaning)` format, except product/format/standard names already allowlisted.
2. **Fix S2** — Add first-mention glossary links for the curated terms across 370 affected pages.
3. **Resolve S3** — Get a developer ruling on per-term bibliography sourcing; then either add sources or document the exemption.
4. **Fix S4 (actionable tail)** — Add glossary pages for standard-designator acronyms (3GPP, GSMA, ITU-T, NIST SP, OSI, LAN, etc.).
5. **Harden the checker** — Verify the `GLOSSARY-TITLE` and `FIRST-MENTION` rules in tam-bud `tools/lint-corpus.lua` are complete and enforced by `make lint` and `make corpus-check` so future pages can't regress.
6. **Extend tutorial coverage** — Finish any remaining incomplete tutorial pages; ensure every `kind="tutorial"` page has all three level sections with proper anatomy.

## Deliverables

| Milestone | Version | Acceptance |
|---|---|---|
| M1 | 0.152.0 | S1 fixed; all 65 titles expanded or explicitly allowlisted |
| M2 | 0.154.1 | S2 fixed; curated first-mention links present on all 370 pages |
| M3 | 0.154.0 | S3 decision recorded; if sourced, pages updated; if exempt, policy amended in corpus-authoring.md |
| M4 | 0.155.0 | S4 actionable tail resolved; new glossary pages for standard-designator acronyms added |
| M5 | 0.156.0 | Checker hardened: `GLOSSARY-TITLE` and `FIRST-MENTION` rules enforced in `make lint` and `make corpus-check` |
| M6 | 0.157.0 | Tutorial coverage complete; every tutorial page has novice/learner/expert sections with proper anatomy (Goals, Sandbox, Check yourself, etc.) |

## Work breakdown

### M1: Fix glossary title expansions (S1)
- For each of the 65 bare titles in the audit list:
  - If it's an initialism (RSA, SHA-256, EWMH, etc.), rename the page to `ACRONYM (Meaning)` and update all links.
  - If it's a product/format/standard name (BLAKE2, QUIC, QWERTY, etc.), add it to `tools/glossary-title-allowlist.tsv` in tam-bud.
- Run `make lint` and `make corpus-check` to verify zero `GLOSSARY-TITLE` findings.

### M2: Fix first-mention glossary links (S2)
- Use the audit's "Most common plain first mentions" lists as priority order.
- For each curated term in `tools/first-mention-terms.tsv`, ensure its first prose occurrence on every content page links to its glossary page.
- Where the first mention sits inside another link, wrap the term in its own glossary link and keep the original link on the spec number (see corpus-authoring.md example).
- Run `make lint` and `make corpus-check` to verify zero `FIRST-MENTION` findings.

### M3: Resolve bibliography sourcing (S3)
- **Decided (Fred, hybrid) and done in 0.152.7-0.154.0:** general Linux knowledge stays exempt; every term page that names a specific standard or specification document (RFC number, ISO/IEC/IEEE/ITU designator, ECMA, T.81, NIST SP, ...) cites that document's bibliography entry with the `<cite data-ref>` pattern from `docs/corpus-authoring.md`. Batch 1 covered the 51 pages with existing entries; batch 2a added 22 family entries; batch 2b added 79 single-document entries. Audit S3 reads 1083 missing (was 1252) with zero remaining unsourced pages naming a spec document.
- Scoped 2026-12-07: 162 unsourced pages named a specific document identifier (all in tam-alot). Batch 1 covered the 51 pages whose document already had an entry; batch 2a added 22 family entries and sourced 72 more pages; batch 2b added 79 single-document entries and cited them from the remaining 44 pages plus secondary mentions, closing the subset in 0.154.0.
- If exempt: amend `docs/corpus-authoring.md` "Where facts live" table and the sourcing rule to make the exemption explicit and testable. (Done for the hybrid: sourcing rule amended, audit criterion updated.)
- Update the audit script's criterion to match the decision. (Done.)

### M4: Add glossary pages for unresolved standard-designator acronyms (S4)
- Priority tokens from the audit: 3GPP, GSMA, ITU-T, NIST SP, OSI, LAN, RCC, TS, I/O, SP, MB, GB, etc.
- For each, create a glossary page in `glossary/<initial>/` with novice/learner/expert sections.
- Link them from the pages where they appear unresolved.
- Run `tools/audit-glossary.sh` to verify the unresolved count drops.

### M5: Harden the corpus checker
- The `GLOSSARY-TITLE` rule (`check_glossary_title`, line 734) and `FIRST-MENTION` rule (`check_first_mentions`, line 752) already exist in tam-bud `tools/lint-corpus.lua`, dispatched from `Page:check()` (lines 538–539). tam-alot runs the same engine through its vendored copy (`tools/vendor/lint-corpus/lint-corpus.lua`) plus the rules snapshot (`tools/lint/rules.json`); keep both in sync with `make lint-sync`.
- Verify both rules run on all pages and fail the build on violations: `make lint` exits nonzero on any finding, and the assembled `make corpus-check` (tam-bud `assemble-corpus.lua --check` via `corpus_pipeline.lua`) collects `linter.check_page` findings into the same failure list as broken links and aborts with `CorpusError`. Both gates were proven with scratch violations in 0.156.0 (unlinked `PNG` first mention; bare-acronym glossary title).
- Standalone fallback (no `../tam-bud` or no `tam` reader): `make corpus-check` assembles without `--check` and validates links only, so the rule gate there is `make lint` (also part of `make check`). This is the documented pairing, not a gap.
- Document the rules in `docs/corpus-authoring.md` and `docs/corpus-audit.md` (done: both name `make lint` and `make corpus-check`).
- If any gaps are found (e.g., missing allowlist entries, incomplete first-mention term list), fix them in the same milestone. None found in 0.156.0: `make lint-sync-check` reports current, `tools/glossary-title-allowlist.tsv` holds 32 rows and `tools/first-mention-terms.tsv` 18 curated terms.

### M6: Complete tutorial coverage
- Inventory all pages with `kind="tutorial"` (or `how-to` used as tutorial).
- For each, verify it has:
  - Novice section: What this is, Why it matters, How to think about it, New words (no Goals, no sandboxes, no quizzes)
  - Learner section: Goal, Learning path links, Sandbox with goal/hints/fallback, Try it, If it goes wrong, On Tamlinux, Check yourself quiz
  - Expert section: Reference tables, How it works, Advanced usage, Edge cases, Check yourself (open prompts), Sources & Improve it
- Fill any missing blocks. Use `docs/templates/ladder.html` as the pattern.
- Ensure every tutorial page declares `<meta name="skills">` mapping to the skills registry.
- Run `make corpus-check`; verify `coverage.json` shows no anatomy/quiz gaps for tutorial pages.

Re-scoped 2026-12-07 (W30): the premise that no `kind="tutorial"` page
exists is wrong — 155 tutorial and 53 how-to pages exist, all with
novice/learner/expert sections, skills meta and quizzes, and
`coverage.json` warnings read 0 over the assembled 2250-page corpus. The
remaining M6 gap is the worked-example device: 24 tutorial pages use a
static `<pre>` transcript where `corpus-pedagogy.md` (D225) wants an
interactive `<tam-sandbox>` with goal, hints and fallback.

- Batch 1 (done in 0.157.0): the systems trio
  (`systems/scheduling-and-concurrency`, `systems/virtual-memory`,
  `systems/persistence-and-failures`), `networking/ip-and-dns` and
  `programming/c-fluency`.
- Batch 2 (done in 0.157.1): `hardware/switching`,
  `security/modular-arithmetic`, `research/practice` and the 10
  media-sanitization pages converted from static examples to
  sandboxes that teach a decision (match method to media, sequence a
  job) against sample files; scripted rules cover tools the sandbox
  cannot simulate, labeled as samples.
- Exempt (busywork ruling): the 6 `hardware/lifecycle` pages are
  physical-world topics with no computer decision to simulate. A
  sandbox there would be false or busywork, so their prose and list
  worked examples stand and the builder gates already pass.

## Dependencies

- Requires tam-bud `tools/glossary-title-allowlist.tsv` and `tools/first-mention-terms.tsv` updates (shared lane).
- Checker verification in tam-bud `tools/lint-corpus.lua` (corpus lane).
- Bibliography entries for S3 (if sourced) go in tam-alot `knowledge/bibliography/`.
- Tutorial pages may need new sandbox commands; coordinate with command lane if new `tam-*` verbs are needed.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Mass edits across 370 pages introduce regressions | Do M1–M4 in small batches (20–30 pages per commit); run `make corpus-check` after each batch. |
| First-mention matching misses inflected forms | The curated list in `first-mention-terms.tsv` is the authority; only those exact terms are checked. |
| Bibliography sourcing decision blocks M3 | Time-box the decision: if Fred doesn't rule in 3 days, default to "exempt" and amend policy explicitly. |
| New glossary pages for S4 create maintenance burden | Only add pages for standard-designator tokens (specs, standards bodies); skip console output/key names. |

## Verification

Each milestone passes when:
- `make lint` and `make corpus-check` report zero findings for the relevant rules.
- `tools/audit-glossary.sh` shows the target metric at zero (or decision recorded for S3).
- `coverage.json` shows no anatomy/quiz gaps for tutorial pages (M6).
- Fred accepts the build.

## Versioning

- Minor bump (0.15x.0) for each milestone that adds pages or changes checker rules.
- Patch bump (0.15x.y) for pure corrections (title expansions, link fixes).
- Update `VERSION`, `knowledge/version`, and `ROADMAP.md` in the same commit as each milestone.

## Follow-through

- The next corpus audit (per corpus-audit.md cadence) re-checks S1–S4 findings marked fixed.
- Checker rules prevent regression; no manual re-audit needed for title format or first-mention links.
- Tutorial anatomy becomes a hard requirement once `skills.json` `enforce_tracks` includes the relevant domains.

## Out of scope

- Rewriting page prose for style (covered by corpus-style.md, not a plan gate).
- Adding new subject areas beyond current tracks.
- Changing the learning level model (three levels fixed by D226).
- Volume 0 (tam-bud) content; this plan is tam-alot only.