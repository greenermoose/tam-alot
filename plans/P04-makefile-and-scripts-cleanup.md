# P04: Makefile and Scripts Audit and Cleanup

**Status:** Done (2026-12-06, corpus version `0.152.1`, branch `dev`)

## Goal

Fix runtime bugs across `tam-alot`'s `Makefile` and scripts, remove dead and `tam-bud`-only code, sync drifted `tools/lib/` modules, harden the `Makefile` with safe defaults and standard targets, and expand automated test coverage so the repository is easy to understand and maintain.

## Decisions

- **2026-12-06 (Fred — 1A, Lean `tam-alot`):** Sync `tools/lib/` and `tools/build-index.lua` from `tam-bud` so standalone runs stay consistent; remove `tam-bud`-only scripts (`tools/lint-corpus.lua`, `tools/report-component-coverage.lua`) that depend on `tam-bud/src/render.c` and `tam-bud/tools/*.tsv` allowlists; update `tools/corpus_pipeline.lua` to skip those modules gracefully when absent during standalone runs. When a sibling `tam-bud` checkout is present, `assemble-corpus.lua` continues to run from `tam-bud`.
- **2026-12-06 (Fred — 2A, `tam-alot`-only `make update`):** `tools/update.lua` reads `tam-bud/knowledge/version` read-only (when present) to compute the merged version, but only edits, commits, and pushes inside `tam-alot`.

---

## Baseline Test Results (`tam-alot` at `0b62950`)

All read-only checks run on 2026-12-06:

| Check | Result | Notes |
| --- | --- | --- |
| `make test` | Pass (1 test) | Only runs `tests/test_archwiki_preprocess.lua`; skips `tools/lib/test_lib.lua` and has no tests for `dev/`, `update.lua`, `version_sync.lua`, or `check-repo.lua`. |
| `luajit tools/lib/test_lib.lua` | Pass (7 suites) | Passes, but not wired into `make test`. |
| `make check-repo` | Pass | Does not verify root `VERSION` against `knowledge/version`. |
| `make dev DRY_RUN=1` | Pass | Prints inverted step headings (`== 1. Preflight ==` then `== 3. Collect changes ==`). |
| `make update DRY_RUN=1` | Pass | Non-dry-run crashes on commit (missing `"git"` in argv). |
| `bash tools/audit-glossary.sh --top 5` | Pass (`rc=0`) | `--help` leaks `set -euo pipefail` and `export LC_ALL=C`. |
| `luajit -bl` (all 35 `.lua` files) | Pass | No syntax errors. |
| `bash -n tools/audit-glossary.sh` | Pass | Unquoted `$(cat "$2")` in `build_index()`. |
| `luajit tools/lint-corpus.lua` | **Fail (`rc=2`)** | `src/render.c: cannot read source file` (`tam-bud` file). |
| `--help` on `corpus_pipeline.lua`, `assemble-corpus.lua`, `build-index.lua`, `dev.lua`, `update.lua` | **Fail (`rc=1`)** | Unhandled stack trace: `unknown option: --help`. |
| Bare `make` | **Footgun** | First target in `Makefile` is `update`, so bare `make` mutates versions/commits. |

---

## Proposed Changes

### 1. Makefile Redesign

#### [MODIFY] `Makefile`
- Set `.DEFAULT_GOAL := help` so bare `make` prints usage instead of running `update`.
- Fix contradictory header comments (remove stale delegation claim vs standalone claim; align `dev` step list with actual execution order).
- Define standard Tamlinux variables:
  ```makefile
  LUAJIT   ?= luajit
  PREFIX   ?= $(HOME)/.local
  DATADIR  ?= $(PREFIX)/share/tamlinux/knowledge
  BUILD    ?= build
  BUD      ?= $(wildcard ../tam-bud)
  ```
- Quote all variable arguments (`"$(SUMMARY)"`, `"$(PREFIX)"`, `"$(BUD)"`) so multi-word summaries or paths with spaces do not split.
- Provide clean, self-documenting targets:
  - `help` — list targets and overridable variables
  - `test` — run `tests/test_archwiki_preprocess.lua`, `tools/lib/test_lib.lua`, `tests/test_version_sync.lua`, and `tests/test_dev_tools.lua`
  - `check-repo` — run `tools/check-repo.lua`
  - `check` — composite verification (`check-repo` + `test`)
  - `corpus` (and `build` alias) — assemble Guide into `$(BUILD)/guide` (using `$(BUD)/tools/assemble-corpus.lua --alot $(CURDIR)` when `$(BUD)` exists, else standalone `tools/assemble-corpus.lua`)
  - `corpus-check` — run `corpus` + link validation
  - `tldr-index` — rebuild `knowledge/tldr/index.tsv` via `tools/build-tldr-index.lua`
  - `audit-glossary` — run read-only `tools/audit-glossary.sh`
  - `install` — assemble and install corpus to `$(DESTDIR)$(DATADIR)` (refusing `/usr/local`, per Tamlinux policy)
  - `clean` — remove `$(BUILD)`
  - `dev` — interactive developer loop (`tools/dev.lua`)
  - `update` — single-command corpus version bump/commit (`tools/update.lua`)
- Add trailing newline.

---

### 2. Version Sync, `update.lua`, and `check-repo.lua`

#### [MODIFY] `tools/version_sync.lua`
- Remove misleading `#!/usr/bin/env luajit` shebang (library module, not a CLI); move `require("proc")` to top-level; remove unused `json` import.
- **Fix PCRE-in-Lua-pattern bug (line 106):** replace `text:match("## (?:%d+%. )?Delivered history")` with `re.compile` matching both `## Phases and milestones` (`tam-alot`) and `## N. Delivered history` (`tam-bud`).
- **Fix unescaped `find`/`match` bugs:**
  - `section:find(last_row, 1, true)` (line 122).
  - Escape literal `.` in `ver_str` inside `validate_roadmap_sync` (lines 208–216).
- **Sync root `VERSION`:** update `write_version` to write both `knowledge/version` and root `VERSION` (if present), and emit a 3-column row (`| X.Y.Z | <summary> | **Done** (YYYY-MM-DD) |`) for `tam-alot`'s `ROADMAP.md` format.
- **Accept `summary` in `sync_versions`** and stop writing to `remote_root` (read-only `tam-bud` per decision 2A).

#### [MODIFY] `tools/update.lua`
- **Fix fatal `commit_changes` bug (lines 136–144):** route through `M.run_git` (which prepends `"git"`) instead of omitting `"git"` from `add`/`commit` argv.
- **Implement decision 2A:** read `bud_root/knowledge/version` read-only; never edit, commit, or push `tam-bud`. Stage and commit changed `knowledge/` files along with `knowledge/version`, `VERSION`, and `ROADMAP.md` in `tam-alot` (explicit paths only, never `git add -A`).
- **Fix `auto_detect_bud` (lines 25–37):** check only `../tam-bud` (and explicit `--bud`); drop the broken `$(PREFIX)/share/tamlinux/knowledge` candidate.
- Check `git log @{u}..` / report clearly before pushing when `--push` is given (and honor `--no-push`).
- Remove unused imports (`re`, `json`), dead `bump_version`, redundant `if not bump_type` branch, and in-function `require("proc")`.
- Add `--help` / `-h` and `chmod +x`.

#### [MODIFY] `tools/check-repo.lua`
- Validate that root `VERSION` matches `knowledge/version`.
- Remove unused `validate_version_format` duplicate, unused `re`/`json` imports, and dead commented-out `validate_git_clean`.
- Add `--help` / `-h` and `chmod +x`.

---

### 3. `tools/dev/` Bug Fixes & Dead-Code Cleanup

#### [MODIFY] `tools/dev/main.lua`, `tools/dev/claim.lua`, `tools/dev/collect.lua`
- Fix step headings to match execution order: `== 2. Collect changes ==` then `== 3. Claim ==`.
- Fix `auto_detect_bud` in `main.lua` (remove invalid `share/tamlinux/knowledge` candidate).
- Add `--help` / `-h` in `main.lua`.

#### [MODIFY] `tools/dev/roadmap.lua` & `ROADMAP.md`
- Fix `insert_history_row` (line 164) to emit a 3-column row (`| X.Y.Z | <summary> | **Done** (YYYY-MM-DD) |`) when editing `tam-alot`'s 3-column `## Phases and milestones` table (keeping 4-column support only if a 4-column `## N. Delivered history` table is detected).
- Update `history_row_present` and `recover_existing_summary` to match both formats.
- Update `apply_corpus_version_edits` to also update root `VERSION` and return `{ "knowledge/version", "VERSION", "ROADMAP.md" }`.
- Repair the malformed 4-column row at `ROADMAP.md` line 44.

#### [MODIFY] `tools/dev/corpus.lua` & `tools/dev/steps.lua`
- **Fix `nil` crash on error paths:** pass `capture = true` (and guard `res.stdout or ""` / `res.stderr or ""`) on `proc.run` calls in `corpus.lua` and `steps.lua`.
- Extract a shared `build_assemble_cmd(root, bud_path, output_dir)` helper in `corpus.lua` to eliminate 3x duplication and the dead `elseif bud_path` branch.
- **Replace temp-file `build/link_check.lua` in `corpus.lua`** with direct Lua validation:
  - Remove unused `corpus_pipeline.snapshot()` call.
  - Build the `available` set once outside the page loop (fixes O(N²) table copy across ~2,030 pages).
  - Report all broken links before failing.
- Simplify `step_index_followup`: skip the redundant second `assemble-corpus.lua` run when no tracked `knowledge/index.*` files changed.
- Remove duplicate in-function `require("proc")` (`steps.lua:45`) and unused `default_expanded` (`steps.lua:286`).

#### [DELETE] `tools/dev/exec.lua`
#### [MODIFY] `tools/dev.lua`, `tools/dev/constants.lua`, `tools/dev/utils.lua`, `tools/dev/version.lua`
- Remove dead `tam-bud` command-lane remnants:
  - `tools/dev/exec.lua` (103 lines, never called)
  - `steps.run_make`
  - `corpus.failing_check`, `corpus.is_corpus_only_change`, `corpus.explain_test_failure`
  - `version.prompt_coverage_gap_check`, `version.prompt_unit_tests`, `version.read_command_version`
  - `utils.clean_make_env` and leftover `-- DEBUG` comment in `utils.split_nul`
  - `constants.PAGE_CHECKS`, `RECIPE_RE`, `TIMED_RECIPE_RE`, `PAGE_ONLY_OTHER`
- Trim the removed exports from `tools/dev.lua` and update `version.lua` to claim `"VERSION"` alongside `"knowledge/version"` and `"ROADMAP.md"`.

---

### 4. Lean `tam-alot` Tools (Decision 1A) & Script Fixes

#### [DELETE] `tools/lint-corpus.lua`, `tools/report-component-coverage.lua`
- Remove `tam-bud`-only scripts that fail in `tam-alot` due to missing `src/render.c` and `tam-bud/tools/*.tsv` files.

#### [MODIFY] `tools/corpus_pipeline.lua`
- Make `load_module("report-component-coverage")` and `load_module("lint-corpus")` optional (return `nil` if the file does not exist in `script_dir`) and guard their call sites in `snapshot()` and `process()` so standalone `tam-alot` builds run cleanly without them.
- Add `--help` / `-h`.

#### [MODIFY] `tools/lib/json.lua`, `tools/lib/posix.lua`, `tools/build-index.lua`
- Sync from `tam-bud/tools/lib/` and `tam-bud/tools/build-index.lua` to eliminate drift.

#### [MODIFY] `tools/assemble-corpus.lua`
- Move `bud_root`/`alot_root` resolution above the source-walking loop to fix the undefined global `bud_root` bug at line 145.
- Guard `src/` and `tests/guide.*` symlinks (lines 218–234) so standalone runs from `tam-alot` do not create dangling symlinks.
- Add `--help` / `-h`.

#### [MODIFY] `tools/build-tldr-index.lua`, `tools/build-archwiki-tam.lua`, `tests/test_archwiki_preprocess.lua`
- Prefer `tam-alot`'s own `tools/lib` first, falling back to `TAM_BUD_SRC/tools/lib` or `../../tam-bud/tools/lib`.

#### [MODIFY] `tools/audit-glossary.sh`
- Fix `usage()` to print lines `2,32p` (stop leaking `set -euo pipefail` and `export LC_ALL=C`).
- Replace unquoted `$(cat "$2")` in `build_index()` with a safe empty-file guard and `mapfile -t` + `"${files[@]}"`.

---

### 5. Automated Test Coverage

#### [NEW] `tests/test_version_sync.lua`
- Test `version_sync.parse`, `format`, `max`, `bump_patch`/`minor`/`major`, `write_version` (verifying `VERSION`, `knowledge/version`, and 3-column `ROADMAP.md`), and `validate_roadmap_sync` (including literal dot escaping).

#### [NEW] `tests/test_dev_tools.lua`
- Test `tools/dev/` modules (`roadmap.insert_history_row` for 3-column and 4-column tables, `roadmap.apply_corpus_version_edits`, `utils.scope_covers_path`, `utils.is_generated_path`, `version.next_versions`) and `tools/check-repo.lua` against temp fixtures.

---

## Acceptance & Verification Plan

1. `make` — prints help and leaves working tree untouched.
2. `make check` — passes `check-repo`, `test_archwiki_preprocess.lua`, `tools/lib/test_lib.lua`, `test_version_sync.lua`, and `test_dev_tools.lua`.
3. `TAM_BUD_SRC=/nonexistent make test` — confirms standalone `tools/lib` resolution works without `tam-bud`.
4. `make dev DRY_RUN=1` and `make update DRY_RUN=1` — clean output, correct step numbering (`1`, `2`, `3`), zero file mutations.
5. `make corpus-check` — builds combined Guide and passes direct O(N) link validation.
6. `bash tools/audit-glossary.sh --help` and `bash tools/audit-glossary.sh --top 5` — clean help output and `rc=0`.
7. `--help` on all CLI scripts (`dev.lua`, `update.lua`, `check-repo.lua`, `assemble-corpus.lua`, `corpus_pipeline.lua`, `build-tldr-index.lua`, `build-archwiki-tam.lua`) and `luajit -bl` / `bash -n` across all scripts.
8. `make install PREFIX=/tmp/tam-alot-test-stage` (and verify `/usr/local` is rejected), then remove `/tmp/tam-alot-test-stage`.

## Dependencies

- No new external dependencies added; removes `tam-alot`'s implicit dependency on a sibling `tam-bud/tools/lib` for `make test`, `build-tldr-index.lua`, and `build-archwiki-tam.lua`.

## Risks

- **Shared checkout:** `opencode` currently holds a claim on `tam-alot/knowledge/paths/settle-in.html`. All edits stay strictly inside `Makefile`, `ROADMAP.md`, `plans/`, `tools/`, and `tests/`; no edits touch `knowledge/`.
- **Standalone vs combined corpus builds:** Guarding optional `lint-corpus` and `report-component-coverage` in `corpus_pipeline.lua` ensures standalone builds work while preserving full checks when running via `tam-bud`.

## Open Points

None — decisions 1A and 2A are recorded above. Ready for Fred's review and approval to execute.
