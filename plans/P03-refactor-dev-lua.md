# Refactor `tools/dev.lua` — Execution Plan for an AI Agent

**Status:** Done — extraction commits (`075c1ea`–`5ef0c4e`) plus bug-fix commits (`96f3453`–`7cd1b57`) landed; the live loop was proven in W32. Post-plan delta: P04 (`54be978`) removed `tools/dev/exec.lua`, folding FFI streaming into `tools/lib/proc.lua`, so the §1 target structure (11 modules + facade) now reads 10 modules + facade. The §0 STOP precondition (1,676-line `tools/dev.lua`) no longer holds; do not run this plan again.

## 0. Read this first

You are refactoring one file: `tools/dev.lua` in the tam-alot repository
(expected path: `/home/fred/Code/tamlinux/tam-alot/tools/dev.lua`).

The file you must start from is **1,676 lines** and begins:

```lua
#!/usr/bin/env luajit
-- dev.lua: Interactive developer loop for committing, testing, and installing tam-alot corpus edits.
```

**STOP and report to Fred before editing anything if:**

- `tools/dev.lua` is not 1,676 lines, or the function names / line ranges in
  Section 4 do not match the file. Do not "adapt" the plan silently.
- The working tree is dirty, or you are not on branch `dev`.
- `luajit` is not available.
- Baseline validation (Section 3) fails on the *original* file in a way not
  listed in Section 2. Record the failure; do not fix it as part of this refactor.

### Golden rules (no exceptions without Fred's explicit approval)

1. **Move code verbatim.** Function bodies, comments, strings, prompts, and
   even bugs move unchanged. The only permitted edits are listed in Section 6.
2. **No behavior changes** in extraction commits 1–12. Fred approved fixing
   the known bugs, but only afterward, one bug-fix commit at a time
   (commits 13–22, Section 11), each with its own validation and baseline
   recapture. Never mix a bug fix into an extraction commit.
3. **No renames, no reformatting, no "cleanups" during extraction.**
   Dead code moves intact first; it is removed or wired up only in the
   Section 11 bug-fix commits.
4. **Do not invent functions.** There is no `build_corpus` or
   `validate_links` in the original; do not create them.
5. **There is no `ffi.cdef` anywhere in the original.** `local C = posix.C`
   provides the C functions. Do **not** create `ffi_defs.lua`.
6. **One module per commit.** Validate after every commit (Section 7).
   If validation fails, fix that commit or revert it; never stack the next
   extraction on a broken state.
7. **Namespaced requires only:** `require("dev.utils")`, never
   `require("utils")`. The existing bootstrap already puts `tools/` on
   `package.path`, so `dev.*` resolves to `tools/dev/*.lua` from commit 1.
8. **Never run the real workflow against the real repo/origin/install
   prefix for validation.** Use the scratch-clone procedure in Section 8.
9. If you are unsure whether an edit changes behavior, **stop and ask Fred**.
   Guessing is the failure mode this plan exists to prevent.

### Decisions already made (defaults; Fred may override)

- The final `tools/dev.lua` preserves the original dual behavior: run as a
  script it executes the workflow; `require`d it returns an API table with
  the same keys as the original `M` (Section 9).
- Fred approved fixing the known bugs (Section 2). They are preserved
  during extraction commits 1–12 so behavior can be compared, then fixed
  one per commit in commits 13–22 (Section 11).
- Validation uses a scratch clone, scripted stdin, a local bare origin, and
  a temporary install prefix.
- **Work directly on branch `dev`. Do not create a refactor branch**
  (Fred's instruction). Commit each step on `dev` with plain `git`.
  Do not push unless Fred explicitly tells you to.

---

## 1. Target structure

```
tools/
├── dev.lua            -- facade: script entry point + requireable API table
└── dev/
    ├── constants.lua  -- data tables + compiled regexes (requires re)
    ├── utils.lua      -- errors, timing, string/path helpers, prompts
    ├── exec.lua       -- FFI streaming subprocess runner
    ├── git.lua        -- run_git only
    ├── claim.lua      -- tam-work claim lifecycle
    ├── collect.lua    -- working-tree scan + collect step
    ├── roadmap.lua    -- staged-text edits + ROADMAP history rows
    ├── version.lua    -- version parsing/prompts + versions step
    ├── corpus.lua     -- corpus build/check step + failure explanation
    ├── steps.lua      -- preflight, make, commit, index, install, push
    └── main.lua       -- CLI parse + step sequence + error handling
```

11 modules + facade. No `ffi_defs.lua` (see Golden Rule 5).

### Require graph (exact; do not add requires not listed here)

```
dev.constants : re
dev.utils     : dev.constants, posix
dev.exec      : ffi, bit, posix
dev.git       : dev.utils, dev.constants, proc, posix
dev.claim     : dev.utils, proc, posix
dev.collect   : dev.utils, dev.constants, dev.git, proc, json
dev.roadmap   : dev.utils, posix, re
dev.version   : dev.utils, dev.git, dev.claim, dev.roadmap, posix, re
dev.corpus    : dev.utils, dev.constants, dev.version, posix, proc
dev.steps     : dev.utils, dev.constants, dev.git, dev.claim, dev.exec, posix, proc
dev.main      : dev.utils, dev.collect, dev.claim, dev.version, dev.corpus, dev.steps, cli, posix
dev.lua facade: dev.main (script mode); all modules (require mode, Section 9)
```

Notes that contradict earlier drafts — trust this plan, it was derived from
the actual source:

- `exec.lua` does **not** require `proc`; `run_streaming` is pure FFI.
- `corpus.lua` does **not** require `git`, `exec`, or `ffi`.
- `roadmap.lua` does **not** require `git`, `constants`, or `json`.
- `version.lua` does **not** require `json`.
- `steps.lua` does **not** require `version`, `corpus`, `collect`,
  `roadmap`, `re`, or `json`.
- `main.lua` requires `dev.collect` (it calls `collect.step_collect_changes`).
- External modules `posix`, `proc`, `re`, `json`, `cli` live in `tools/lib/`
  and are already on `package.path`. Do not move or edit them.

---

## 2. Known bugs and dead code — preserve during extraction, fix after

Fred approved fixing these. During commits 1–12 they move verbatim so the
refactor can be validated against original behavior. Section 11 fixes them
one per commit, in order. Log each fix and its validation in your report.

1. **Dry-run claim leak** (fix: commit 13): `main` calls
   `step_claim` before the dry-run stop after `step_versions`, and never
   releases it in dry-run.
2. `find_tam_binary` (line 208), `read_command_version` (1087), and
   `run_make` (402) have no internal callers, so the script never checks
   the `tam` binary. Move them intact during extraction. Fred wants the
   tam check: fix (commit 19) wires `find_tam_binary` into preflight so
   the workflow fails early if `tam` is missing or older than 0.79.0.
   Keep `run_make` and `read_command_version` (public `M` API, preserved
   per Fred's decision); fix `read_command_version`'s HEAD-missing case
   in commit 20.
3. In `step_build_and_test`, `extra_args` and `run_tool_tests` are computed
   from prompts but never used. Keep them during extraction.
   Fix: commit 18 (investigate the real mechanism first; see Section 11).
4. `step_build_and_test` runs the assemble command twice. Keep both during
   extraction. Fix: commit 15 removes the duplicate second run.
5. The generated link-check script (lines ~1362–1390) references undefined
   globals `root` and `build_dir`, and uses a relative `package.path`.
   Copy the string **byte-for-byte** during extraction. If the real run
   fails there, it fails the same way before and after the refactor; that
   is the comparison that matters (Section 8). Fix: commit 14.
6. When `bud_path` is nil, `--bud` is appended with no value
   (`cmd[#cmd + 1] = bud_path` inserts nothing) at three sites
   (build/test, index follow-up, install). Fix: commit 16.
7. `--prefix` does not set the install prompt's default; it only affects
   tam-bud auto-detection. Fix: commit 17.
8. `step_install` ignores its `changes` parameter; `step_push` ignores
   `committed`. Keep the parameters (public API / future use); this is not
   a bug to fix. Do not churn signatures for luacheck cosmetics.
9. The header comment lists Claim before Collect; `main` actually collects
   before claiming. Fix the comment: commit 22.
10. Timing counters (`WORK_SECONDS`, etc.) are written but never read for
    display. They live in exactly one place: `dev.utils` (Section 5).
    Fix: commit 21 prints a timing summary at Finish. Note the counters
    only cover git/make/prompt time, so label them as such; do not claim
    total elapsed time.

---

## 3. Setup and baseline (before any edit)

Work directly on branch `dev` — Fred explicitly said not to create a
refactor branch. Commit with plain `git`, never via `tools/dev.lua`
itself, and do not push unless Fred tells you to.

```bash
cd /home/fred/Code/tamlinux/tam-alot
git status --porcelain          # must be empty; STOP if not
git branch --show-current       # must print: dev; STOP if not
git status --branch --porcelain # note ahead/behind vs origin/dev; STOP if diverged
mkdir -p /tmp/dev-refactor
git rev-parse HEAD > /tmp/dev-refactor/base-commit.txt   # starting point for audit/rollback
wc -l tools/dev.lua             # must print 1676; STOP if not
luajit -e "assert(loadfile('tools/dev.lua'))" && echo SYNTAX-OK
```

Capture baselines into `/tmp/dev-refactor/` (outside the repo):

```bash
mkdir -p /tmp/dev-refactor
./tools/dev.lua --help > /tmp/dev-refactor/help.out 2> /tmp/dev-refactor/help.err; echo $? > /tmp/dev-refactor/help.exit
./tools/dev.lua --no-such-flag > /tmp/dev-refactor/bad.out 2> /tmp/dev-refactor/bad.err; echo $? > /tmp/dev-refactor/bad.exit
```

Record the exit codes; do not assume `--help` is supported — whatever the
original does is the baseline.

If `luacheck` exists and the repo has a luacheck config, record baseline
warnings: `luacheck tools/dev.lua > /tmp/dev-refactor/luacheck-baseline.txt 2>&1 || true`.
If luacheck is absent, note that and move on; do not install anything.
Pre-existing warnings (unused `extra_args`, etc.) are baseline, not yours
to fix. Your obligation: **no new warnings**.

### Baseline API keys

The original `M` table has exactly these keys. Save this list; Section 9
and Section 10 check against it.

```
CATEGORIES, DevError, GENERATED_EXACT, HISTORY_HEADING_RE, INDEX_PATHS,
NETWORK_SECONDS, PAGE_CHECKS, PAGE_ONLY_OTHER, PROMPT_SECONDS, RECIPE_RE,
TIMED_RECIPE_RE, VERSION_ROW_RE, WORK_SECONDS,
apply_corpus_version_edits, build_default_subject, clean_make_env,
categorize_path, dev_error, explain_test_failure, failing_check,
history_row_present, insert_history_row, is_corpus_only_change,
is_dev_error, is_generated_path, load_repo_map, next_versions,
parse_semver, prompt_bump_choice, prompt_coverage_gap_check,
prompt_unit_tests, read_answer, read_command_version, read_corpus_version,
recover_existing_summary, release_claim, replace_once, run_git, run_make,
scan_working_tree, scope_covers_path, staged_text, step_build_and_test,
step_claim, step_collect_changes, step_commit, step_index_followup,
step_install, step_preflight, step_push, step_versions, write_staged
```

### Baseline pure-function tests

Write `/tmp/dev-refactor/test_api.lua`. It must work against the original
file now and the facade later, unchanged:

```lua
package.path = "tools/lib/?.lua;tools/?.lua;" .. package.path
local dev = require("dev")
local function eq(a, b, msg)
  if a ~= b then error((msg or "mismatch") .. ": " .. tostring(a) .. " ~= " .. tostring(b)) end
end
eq(dev.is_generated_path("knowledge/index.tsv"), true)
eq(dev.is_generated_path("knowledge/page.md"), false)
eq(dev.scope_covers_path("tam-alot", "anything.lua"), true)
eq(dev.scope_covers_path("tam-alot/knowledge", "knowledge/page.md"), true)
eq(dev.scope_covers_path("tam-alot/knowledge", "src/main.c"), false)
local p, m = dev.next_versions("1.2.3", "corpus")
eq(p, "1.2.4"); eq(m, "1.3.0")
eq(dev.build_default_subject("Fix pages", "1.2.4"), "Fix pages; corpus 1.2.4")
eq(dev.build_default_subject("Fix pages", nil), "Fix pages")
eq(dev.is_corpus_only_change({ corpus = { "knowledge/a.md" }, other = {} }), true)
eq(dev.is_corpus_only_change({ corpus = { "knowledge/a.md" }, other = { "src/x.c" } }), false)
eq(dev.is_corpus_only_change({ corpus = { "knowledge/a.md" }, other = { "ROADMAP.md" } }), true)
eq(dev.failing_check("noise\ntests/test_build_index.lua\nmore"), "tests/test_build_index.lua")
local texts = { ["ROADMAP.md"] = "## Phases and milestones\n\n| Version | Summary |\n|---|---|\n| **1.2.3 corpus** | old |\n" }
eq(dev.history_row_present(texts["ROADMAP.md"], "1.2.3", "corpus"), true)
eq(dev.insert_history_row(texts, "ROADMAP.md", "1.2.4", "corpus", "New pages", "2026-12-05"), true)
eq(dev.history_row_present(texts["ROADMAP.md"], "1.2.4", "corpus"), true)
local t2 = { ["f.txt"] = "version 1.2.3 here" }
dev.replace_once(t2, "f.txt", "1.2.3", "1.2.4")
eq(t2["f.txt"], "version 1.2.4 here")
local ok, err = pcall(dev.parse_semver, "not-a-version", "corpus")
eq(ok, false); eq(dev.is_dev_error(err), true)
print("API TESTS OK")
```

Run from repo root: `luajit /tmp/dev-refactor/test_api.lua`.
It must print `API TESTS OK` on the original file. If it does not, STOP:
either the source differs from this plan or a `tools/lib` module behaves
differently than expected. Report which assertion failed; do not edit the
test to make it pass.

Note: requiring `dev` must not run the workflow. The original guard
(`debug.getinfo(3) == nil and arg[0]` basename is `dev.lua`) ensures this
when `arg[0]` is the test script. If the workflow starts, STOP.

---

## 4. Exact assignment of original lines to modules

Line numbers are from the original 1,676-line file. Ranges include the
function and its preceding comment lines where noted. Blank separator lines
between functions may move with either neighbor or be dropped; nothing else
may be dropped.

| Original lines | Contents | Target |
|---|---|---|
| 1–14 | shebang + header comment | `dev.lua` facade |
| 16–22 | script path + `package.path` bootstrap | `dev.lua` facade |
| 23–31 | requires (`posix` … `cli`) | distributed per Section 1 |
| 32 | `local C = posix.C` | each module that uses `C` (utils, exec, claim, steps) |
| 33 | `local M = {}` | per-module `local M = {}` |
| 35–67 | `GENERATED_EXACT`, `INDEX_PATHS`, `CATEGORIES` | `constants.lua` |
| 69–86 | timing counters, `DevError_mt`, `dev_error`, `is_dev_error` | `utils.lua` |
| 90–185 | `trim`, `rstrip_slash`, `split_lines`, `split_nul`, `expanduser`, `resolve_path`, `which` | `utils.lua` |
| 188 | `MIN_TAM_VERSION` | `constants.lua` |
| 191–241 | `parse_version`, `compare_version`, `find_tam_binary` | `steps.lua` (preflight's tam check; wired up in commit 19) |
| 245–250 | `is_list_member` | `utils.lua` |
| 252–344 | `make_c_strarray`, `make_envp`, `decode_wait_status`, `run_streaming` | `exec.lua` |
| 348–373 | `clean_make_env`, `read_answer` | `utils.lua` |
| 375–376 | `NETWORK_GIT_CMDS` | `constants.lua` |
| 377–400 | `run_git` | `git.lua` |
| 402–422 | `run_make` | `steps.lua` |
| 424–458 | `is_generated_path`, `path_is_under`, `scope_covers_path` | `utils.lua` |
| 460–606 | `load_repo_map`, `categorize_path`, `scan_working_tree` | `collect.lua` |
| 608–767 | `staged_text`, `expand_py_replacement`, `replace_once`, `write_staged`, history regexes (720–723), `history_row_present`, `insert_history_row` | `roadmap.lua` |
| 773–811 | `step_preflight` (+ section comment 769–771) | `steps.lua` |
| 817–856 | `step_claim`, `release_claim` (+ section comment 813–815) | `claim.lua` |
| 862–975 | `step_collect_changes` (+ section comment 858–860) | `collect.lua` |
| 981–1010 | `parse_semver`, `next_versions`, `read_corpus_version` | `version.lua` |
| 1012–1021 | `recover_existing_summary` | `roadmap.lua` |
| 1023–1064 | `prompt_bump_choice`, `prompt_coverage_gap_check`, `prompt_unit_tests` | `version.lua` |
| 1066–1085 | `apply_corpus_version_edits` | `roadmap.lua` |
| 1087–1102 | `read_command_version` | `version.lua` |
| 1104–1217 | `step_versions` | `version.lua` |
| 1223–1238 | `PAGE_CHECKS`, `RECIPE_RE`, `TIMED_RECIPE_RE`, `PAGE_ONLY_OTHER` | `constants.lua` |
| 1240–1406 | `failing_check`, `is_corpus_only_change`, `explain_test_failure`, `step_build_and_test` | `corpus.lua` |
| 1412–1602 | `build_default_subject`, `step_commit`, `step_index_followup`, `step_install`, `step_push` (+ section comments) | `steps.lua` |
| 1603–1670 | `main` | `main.lua` |
| 1672–1676 | run guard + `return M` | replaced by facade logic (Section 9) |

Accounting check: assigned ranges cover 1,560 unique lines
(1,550 to modules/facade + 9 distributed requires + 1 `local M = {}`);
the remaining 116 lines are blank separators and section comments.
1,560 + 116 = 1,676. If your count differs, STOP — the source is not the
file this plan was written against.

Approximate final sizes (source + boilerplate): collect ~275, version ~215,
steps ~295, roadmap ~200, corpus ~180, utils ~190, main ~85, exec ~100,
constants ~60, claim ~50, git ~35, facade ~70. These are sanity checks,
not targets. Do not split or merge modules to hit a number.

---

## 5. Module templates and shared-state rules

Every module file follows this shape. Adapt only the require list and the
exported names:

```lua
-- dev/<name>.lua: <one-line purpose>
local utils = require("dev.utils")        -- only requires from Section 1
local posix = require("posix")
local C = posix.C                          -- only if the moved code uses C

local M = {}

-- moved code here, verbatim, with M.<name> definitions kept as M.<name>

return M
```

Rules:

- **No globals.** Every helper stays `local` or becomes `M.<name>`.
  Module-local helpers that other modules need are exported on `M`
  (e.g. `utils.trim`) even if they were `local` in the original.
  Helpers used only inside their own module stay `local`
  (`expand_py_replacement`, `make_c_strarray`, `make_envp`,
  `decode_wait_status`, `parse_version`, `compare_version`,
  `path_is_under`, `NEXT_HEADING_RE`, `ANY_TABLE_ROW_RE`).
- **Timing counters live only in `dev.utils`** as `utils.WORK_SECONDS`,
  `utils.NETWORK_SECONDS`, `utils.PROMPT_SECONDS`. Every increment in moved
  code is rewritten to that form (Section 6). No other module declares its
  own copy.
- **Constants are read-only.** Modules reference `constants.GENERATED_EXACT`
  etc.; nobody mutates them. The compiled regexes in `constants.lua`
  (`RECIPE_RE`, `TIMED_RECIPE_RE`) and `roadmap.lua`
  (`HISTORY_HEADING_RE`, `VERSION_ROW_RE`) are created once at require time,
  exactly as in the original.
- **State tables keep their exact shapes:**
  - `claim_state = { owner = string, session = string, active = boolean }`
  - `changes = { paths, untracked (set), corpus, other, excluded = { {path, claim_row}, ... } }`
  - `version_info = { corpus_version = string|nil, summary = string|nil }`
  - `committed = { { sha, subject }, ... }` (positional pairs, as in original)
- `release_claim` keeps its original contract: no-op if `active` is false,
  clears `active` before calling `tam-work finish`, ignores the result.
  Do not add `pcall` around it during extraction commits.

---

## 6. The only permitted edits when moving code

When you cut a function from `dev.lua` into a module, you may change
**only** these things, and nothing else in the function body:

1. Definition header: `local function trim(s)` → `function M.trim(s)`
   if exported, or keep `local function` if module-private.
   `function M.run_git(...)` stays exactly that inside `git.lua`.
2. Call sites of functions that now live in another module:
   `M.run_git(...)` → `git.run_git(...)`, `trim(...)` → `utils.trim(...)`,
   `M.dev_error(...)` → `utils.dev_error(...)`, etc.
   Calls to functions in the **same** module stay `M.<name>(...)`.
3. Field references: `M.GENERATED_EXACT` → `constants.GENERATED_EXACT`,
   `M.INDEX_PATHS` → `constants.INDEX_PATHS`, `M.CATEGORIES` →
   `constants.CATEGORIES`, `M.PAGE_CHECKS`/`M.RECIPE_RE`/
   `M.TIMED_RECIPE_RE`/`M.PAGE_ONLY_OTHER` → `constants.*`,
   `M.HISTORY_HEADING_RE`/`M.VERSION_ROW_RE` → `roadmap.*` outside
   `roadmap.lua` (inside, keep `M.*`), timing counters → `utils.*`
   (inside `utils.lua`, keep `M.*`).
4. Add the require lines from Section 1 and `return M`.
5. In the shrinking `tools/dev.lua`, after each extraction, add one require
   and alias lines so the remaining code keeps working unchanged, e.g.:

   ```lua
   local git = require("dev.git")
   M.run_git = git.run_git
   ```

   For originally-`local` helpers now exported from a module:
   `local trim = utils.trim`. Aliases are temporary scaffolding; the final
   facade (Section 9) replaces them. Table-valued fields alias by
   reference (`M.GENERATED_EXACT = constants.GENERATED_EXACT`).
   Timing counters do **not** alias (numbers copy); instead, in the utils
   commit, rewrite remaining `M.WORK_SECONDS` / `M.NETWORK_SECONDS` /
   `M.PROMPT_SECONDS` references in `dev.lua` to `utils.*` form.

If a moved block needs any edit not in this list, STOP and ask Fred.

**Moved-block verification (every commit):** before committing, diff the
new module against the original lines you removed. The only differences
allowed are items 1–4 above. A practical way:

```bash
git show HEAD:tools/dev.lua | sed -n '377,400p' > /tmp/dev-refactor/block.orig
# compare with the corresponding lines in tools/dev/git.lua by eye or diff,
# after accounting for the permitted prefix changes
diff -u /tmp/dev-refactor/block.orig tools/dev/git.lua
```

Read the diff. If you cannot explain every hunk by Section 6, do not commit.

---

## 7. Extraction commits, in order

Validate after **every** commit with Section 7.1 before starting the next.

| # | Commit | Creates | Requires (Section 1) | Alias in `dev.lua` |
|---|---|---|---|---|
| 1 | `refactor(dev): extract dev.constants` | `constants.lua` | `re` | `M.GENERATED_EXACT`, `M.INDEX_PATHS`, `M.CATEGORIES`, `M.PAGE_CHECKS`, `M.RECIPE_RE`, `M.TIMED_RECIPE_RE`, `M.PAGE_ONLY_OTHER` = `constants.*`; `local MIN_TAM_VERSION = constants.MIN_TAM_VERSION`; `local NETWORK_GIT_CMDS = constants.NETWORK_GIT_CMDS` |
| 2 | `refactor(dev): extract dev.utils` | `utils.lua` | `dev.constants`, `posix` | `M.dev_error`, `M.is_dev_error`, `M.DevError`, `M.clean_make_env`, `M.read_answer`, `M.is_generated_path`, `M.scope_covers_path` = `utils.*`; `local trim/rstrip_slash/split_lines/split_nul/expanduser/resolve_path/which/is_list_member/path_is_under` = `utils.*`; rewrite timing refs to `utils.*` |
| 3 | `refactor(dev): extract dev.exec` | `exec.lua` | `ffi`, `bit`, `posix` | `local run_streaming = exec.run_streaming` |
| 4 | `refactor(dev): extract dev.git` | `git.lua` | `dev.utils`, `dev.constants`, `proc`, `posix` | `M.run_git = git.run_git` |
| 5 | `refactor(dev): extract dev.claim` | `claim.lua` | `dev.utils`, `proc`, `posix` | `M.step_claim`, `M.release_claim` = `claim.*` |
| 6 | `refactor(dev): extract dev.collect` | `collect.lua` | `dev.utils`, `dev.constants`, `dev.git`, `proc`, `json` | `M.load_repo_map`, `M.categorize_path`, `M.scan_working_tree`, `M.step_collect_changes` = `collect.*` |
| 7 | `refactor(dev): extract dev.roadmap` | `roadmap.lua` | `dev.utils`, `posix`, `re` | `M.staged_text`, `M.replace_once`, `M.write_staged`, `M.history_row_present`, `M.insert_history_row`, `M.recover_existing_summary`, `M.apply_corpus_version_edits`, `M.HISTORY_HEADING_RE`, `M.VERSION_ROW_RE` = `roadmap.*` |
| 8 | `refactor(dev): extract dev.version` | `version.lua` | `dev.utils`, `dev.git`, `dev.claim`, `dev.roadmap`, `posix`, `re` | `M.parse_semver`, `M.next_versions`, `M.read_corpus_version`, `M.read_command_version`, `M.prompt_bump_choice`, `M.prompt_coverage_gap_check`, `M.prompt_unit_tests`, `M.step_versions` = `version.*` |
| 9 | `refactor(dev): extract dev.corpus` | `corpus.lua` | `dev.utils`, `dev.constants`, `dev.version`, `posix`, `proc` | `M.failing_check`, `M.is_corpus_only_change`, `M.explain_test_failure`, `M.step_build_and_test` = `corpus.*` |
| 10 | `refactor(dev): extract dev.steps` | `steps.lua` | `dev.utils`, `dev.constants`, `dev.git`, `dev.claim`, `dev.exec`, `posix`, `proc` | `M.run_make`, `M.step_preflight`, `M.build_default_subject`, `M.step_commit`, `M.step_index_followup`, `M.step_install`, `M.step_push` = `steps.*` |
| 11 | `refactor(dev): extract dev.main` | `main.lua` | `dev.utils`, `dev.collect`, `dev.claim`, `dev.version`, `dev.corpus`, `dev.steps`, `cli`, `posix` | `dev.lua` keeps bootstrap + aliases + run guard calling `main.main(arg, script_dir)` |
| 12 | `refactor(dev): thin facade for dev.lua` | final `dev.lua` | Section 9 | aliases replaced by facade |
| 13 | `fix(dev): do not claim in dry-run` | edit `main.lua` only | — | Section 11.1 |
| 14 | `fix(dev): pass root/build_dir to link-check script` | edit `corpus.lua` | — | Section 11.2 |
| 15 | `fix(dev): remove duplicate corpus assemble run` | edit `corpus.lua` | — | Section 11.3 |
| 16 | `fix(dev): omit --bud when no bud path` | edit `corpus.lua`, `steps.lua` | — | Section 11.4 |
| 17 | `fix(dev): honor --prefix as install default` | edit `main.lua`, `steps.lua` | — | Section 11.5 |
| 18 | `fix(dev): wire coverage/unit-test prompts` | edit `corpus.lua` (+ investigated target) | — | Section 11.6; STOP gate inside |
| 19 | `fix(dev): fail early if tam missing or older than 0.79.0` | edit `steps.lua` | — | Section 11.7 |
| 20 | `fix(dev): tolerate missing version.h in HEAD` | edit `version.lua` | — | Section 11.8 |
| 21 | `fix(dev): best-effort claim release, traceback, timing summary` | edit `claim.lua`, `main.lua` | — | Section 11.9 |
| 22 | `docs(dev): correct workflow order in header comment` | edit `dev.lua` facade comment | — | Section 11.10 |

Per-module notes:

- **constants (1):** the four source regions (35–67, 188, 375–376,
  1223–1238) become fields of one returned table. `MIN_TAM_VERSION` and
  `NETWORK_GIT_CMDS` were `local`; export them as
  `constants.MIN_TAM_VERSION`, `constants.NETWORK_GIT_CMDS`.
- **utils (2):** `DevError_mt` stays local; export `M.DevError = DevError_mt`
  as the original did. `which` uses `C.access`, so utils needs
  `local C = posix.C`.
- **exec (3):** export only `run_streaming`. The three helpers stay local.
  `run_streaming` uses `posix.strerror()` and `posix.EINTR`; keep verbatim.
- **git (4):** `run_git` increments `utils.NETWORK_SECONDS` /
  `utils.WORK_SECONDS` and calls `utils.trim`, `utils.dev_error`, and reads
  `constants.NETWORK_GIT_CMDS`.
- **claim (5):** uses `C.setenv`; needs `local C = posix.C`.
- **collect (6):** `scan_working_tree` calls `git.run_git`,
  `utils.is_generated_path`, `utils.scope_covers_path`, `utils.split_nul`,
  `utils.rstrip_slash`, `utils.trim`, `utils.dev_error`, `proc.run`
  (tam-work status), `json.decode`. `load_repo_map` reads
  `constants.CATEGORIES`. `step_collect_changes` calls its own module's
  `M.scan_working_tree` / `M.load_repo_map` / `M.categorize_path`, plus
  `git.run_git`, `utils.read_answer`, `utils.trim`, `proc.run` (pager).
- **roadmap (7):** `recover_existing_summary` and
  `apply_corpus_version_edits` move here even though they sat in the
  versions section of the original. Internal calls stay `M.*`.
- **version (8):** `step_versions` calls `claim.step_claim`, `roadmap.*` (staged text,
  history row, apply edits, write staged), `git.run_git` via
  `read_corpus_version`, `utils.read_answer`, `utils.trim`,
  `utils.is_list_member`.
- **corpus (9):** `step_build_and_test` calls
  `version.prompt_coverage_gap_check` and `version.prompt_unit_tests`.
  Copy the link-check script string byte-for-byte (Section 2, item 5).
- **steps (10):** `parse_version`, `compare_version`, and
  `find_tam_binary` (lines 191–241) move here as module-local functions;
  nothing calls `find_tam_binary` yet during extraction (commit 19 wires
  it into preflight). It uses `utils.which`, `constants.MIN_TAM_VERSION`,
  `posix`, `C.access`, and its own inline `require("proc")` — keep that
  inline require verbatim. `run_make` calls `exec.run_streaming`,
  `utils.clean_make_env`, increments `utils.WORK_SECONDS`.
  `step_preflight` uses `C.isatty`, `utils.which`, `utils.resolve_path`.
  `step_index_followup` reads `constants.INDEX_PATHS` and calls
  `claim.step_claim`. `step_install` uses `utils.expanduser`,
  `utils.resolve_path`.
- **main (11):** signature is `function M.main(arg, script_dir)`.
  The body is original lines 1603–1670 with these substitutions only:
  `M.step_preflight` → `steps.step_preflight`,
  `M.step_collect_changes` → `collect.step_collect_changes`,
  `M.step_claim`/`M.release_claim` → `claim.*`,
  `M.step_versions` → `version.step_versions`,
  `M.step_build_and_test` → `corpus.step_build_and_test`,
  `M.step_commit`/`M.step_index_followup`/`M.step_install`/`M.step_push`
  → `steps.*`, `M.is_dev_error` → `utils.is_dev_error`,
  `expanduser` → `utils.expanduser`.
  Keep `root` and tam-bud candidate derivation **exactly** as written,
  using the passed-in `script_dir` (the `tools/` directory), so paths do
  not shift now that main lives in `tools/dev/`.
  Keep the `pcall` and error handling exactly as-is in this commit,
  including `error(err)` rethrow and `os.exit(1)` for dev errors.
  Do not convert to `xpcall` during extraction.
- After commit 11, `tools/dev.lua` contains only: header comment,
  bootstrap (lines 16–22), requires + alias assignments, and the run guard
  calling `require("dev.main").main(arg, script_dir)`. Verify by reading
  the whole file. If any function body remains, STOP.

### 7.1 Validation after every extraction commit

Run all of these from the repo root. Every command must succeed; a crash
that prints nothing is a failure, not a pass. Check exit codes explicitly.

```bash
# 1. Syntax of every Lua file involved
for f in tools/dev.lua tools/dev/*.lua; do
  luajit -e "assert(loadfile('$f'))" || { echo "SYNTAX FAIL: $f"; exit 1; }
done; echo SYNTAX-OK

# 2. Module load + no new globals (fresh process per module)
cat > /tmp/dev-refactor/load_check.lua <<'EOF'
package.path = "tools/lib/?.lua;tools/?.lua;" .. package.path
local before = {}
for k in pairs(_G) do before[k] = true end
local name = arg[1]
local m = require(name)
assert(type(m) == "table", name .. " did not return a table")
for k in pairs(_G) do
  if not before[k] then error("global leaked by " .. name .. ": " .. tostring(k)) end
end
print("LOAD OK " .. name)
EOF
for m in dev.constants dev.utils dev.exec dev.git dev.claim dev.collect \
         dev.roadmap dev.version dev.corpus dev.steps dev.main; do
  [ -f "tools/${m//.//}.lua" ] || continue
  luajit /tmp/dev-refactor/load_check.lua "$m" || { echo "LOAD FAIL: $m"; exit 1; }
done

# 3. API tests (must still pass via the alias scaffolding / facade)
luajit /tmp/dev-refactor/test_api.lua || { echo "API FAIL"; exit 1; }

# 4. Help / bad-flag behavior identical to baseline
./tools/dev.lua --help > /tmp/dev-refactor/help2.out 2> /tmp/dev-refactor/help2.err; echo $? > /tmp/dev-refactor/help2.exit
./tools/dev.lua --no-such-flag > /tmp/dev-refactor/bad2.out 2> /tmp/dev-refactor/bad2.err; echo $? > /tmp/dev-refactor/bad2.exit
diff /tmp/dev-refactor/help.out /tmp/dev-refactor/help2.out
diff /tmp/dev-refactor/help.err /tmp/dev-refactor/help2.err
diff /tmp/dev-refactor/help.exit /tmp/dev-refactor/help2.exit
diff /tmp/dev-refactor/bad.out /tmp/dev-refactor/bad2.out
diff /tmp/dev-refactor/bad.err /tmp/dev-refactor/bad2.err
diff /tmp/dev-refactor/bad.exit /tmp/dev-refactor/bad2.exit

# 5. No flat requires, no cdef, no stray globals in new code
grep -rn 'require("utils")\|require("git")\|require("claim")\|require("collect")\|require("roadmap")\|require("version")\|require("corpus")\|require("steps")\|require("main")\|require("constants")\|require("exec")' tools/dev.lua tools/dev/ && echo "FLAT REQUIRE FOUND" && exit 1
grep -rn 'ffi\.cdef' tools/dev.lua tools/dev/ && echo "CDEF FOUND" && exit 1
git diff --check
```

Notes:

- In load-check `package.path`, use only `tools/lib/?.lua;tools/?.lua;`.
  Do **not** add `tools/dev/?.lua` — that would let flat requires resolve
  and could load a module twice under two names.
- If a `tools/lib` module itself leaks a global, the load check fails on
  the original code too. Verify by running the same check against a lib
  module directly; if the leak is pre-existing, record it, exclude only
  that specific global name in the check with a comment, and tell Fred.
  Do not silently weaken the check.
- If luacheck baseline exists: `luacheck tools/dev.lua tools/dev/*.lua`
  must show no warnings beyond the baseline list.

Then commit with the exact message from the table, one module per commit:

```bash
git add tools/dev.lua tools/dev/<name>.lua
git commit -m "refactor(dev): extract dev.<name>"
```

Do not commit `/tmp` files, test scripts, or unrelated changes.

---

## 8. Dry-run and end-to-end validation in a scratch clone

Do this once on the original code (baseline, before commit 1) and again
after commit 12, and compare. Also run the dry-run part after any commit
that touches `collect`, `version`, `claim`, or `main` if you want extra
confidence; the per-commit checks in 7.1 are the minimum.

Warnings:

- **Pre-fix dry-run leaks a tam-work claim** (Section 2, item 1). Every
  dry-run before commit 13 must be followed by an explicit release, below.
- Use a unique owner/session so you never touch Fred's real claims.
- `step_preflight` requires branch `dev` and `tam-work` on PATH.
  If either is unavailable, STOP and report; do not fake it.

```bash
rm -rf /tmp/dev-refactor/scratch /tmp/dev-refactor/origin-bare
git clone --branch dev /home/fred/Code/tamlinux/tam-alot /tmp/dev-refactor/scratch
cd /tmp/dev-refactor/scratch
# Point origin at a local bare repo so a real run can never push for real:
git clone --bare . /tmp/dev-refactor/origin-bare
git remote set-url origin /tmp/dev-refactor/origin-bare
git branch --set-upstream-to=origin/dev dev

export TAM_WORK_OWNER="refactor-validation"
export TAM_WORK_SESSION="refactor-validation-$$"

# Controlled fixture: one tracked corpus edit, one untracked corpus file,
# one tracked non-corpus edit. Use files that exist in this repo; if
# knowledge/version or ROADMAP.md do not exist, STOP and ask Fred.
printf '\nValidation edit.\n' >> ROADMAP.md
echo "# Validation page" > knowledge/validation-page.md
git add ROADMAP.md   # leave the new page untracked on purpose

./tools/dev.lua --dry-run > /tmp/dev-refactor/dry.out 2> /tmp/dev-refactor/dry.err
echo "dry-run exit: $?"

# Release the claim the pre-fix dry-run leaked (harmless if none):
tam-work finish --note "refactor validation dry-run cleanup" || true

git reset --hard HEAD
rm -f knowledge/validation-page.md
```

Normalize before comparing baseline vs refactored output — and normalize
**both** sides with the same function:

```bash
normalize() {
  sed -E 's/\x1b\[[0-9;]*m//g; s/[0-9]+\.[0-9]+s/XXXs/g; s#/tmp/dev-refactor/scratch#SCRATCH#g; s/refactor-validation-[0-9]+/SESSION/g'
}
normalize < /tmp/dev-refactor/dry-baseline.out > /tmp/dev-refactor/dry-baseline.norm
normalize < /tmp/dev-refactor/dry.out > /tmp/dev-refactor/dry.norm
diff -u /tmp/dev-refactor/dry-baseline.norm /tmp/dev-refactor/dry.norm
```

Also compare exit codes and normalized stderr. Any diff you cannot explain
by session id, timing, date, or scratch path is a failure.

**Real end-to-end run (after commit 12, and ideally once on original code
for comparison):** in the scratch clone with the same fixture, feed
scripted answers. The prompt sequence for a corpus+other change is:
collect `[c]ontinue` → version bump `[p]atch` → one-line summary →
coverage check `n` → (unit tests `n`, only if corpus-only) →
commit subject (blank = default) → commit body (blank) →
install prefix (type the temp prefix; `--prefix` does not set it) →
push `y`.

```bash
mkdir -p /tmp/dev-refactor/install-prefix
printf 'c\np\nValidation change\nn\n\n\n/tmp/dev-refactor/install-prefix\ny\n' \
  | ./tools/dev.lua > /tmp/dev-refactor/e2e.out 2> /tmp/dev-refactor/e2e.err
echo "e2e exit: $?"
git log --oneline -3
git -C /tmp/dev-refactor/origin-bare log --oneline -3
ls /tmp/dev-refactor/install-prefix/share/tamlinux/knowledge/ || true
tam-work finish --note "refactor validation e2e cleanup" || true
```

Expectations and stop conditions:

- If the run fails at the link-check step or the `--bud` handling, check
  whether the **original** code fails at the same place with the same
  output in an identical scratch clone. Same failure = refactor is
  faithful; record it and report to Fred. Do not fix it here.
- If prompts differ from the sequence above, STOP, read the actual prompt
  from the output, and adjust the scripted answers. Do not guess blindly
  and do not use a pty or `expect` unless Fred approves.
- Verify the claim was released on success (`tam-work status` for your
  session shows no active claim) and that commits landed in the bare
  origin, not the real one: `git remote -v` in scratch must show only
  `/tmp/dev-refactor/origin-bare`.
- Also verify invocation from another directory:
  `cd /tmp && /tmp/dev-refactor/scratch/tools/dev.lua --dry-run`
  (then release the leaked claim again, pre-commit-13).

Clean up scratch dirs only after Fred has seen the results.

---

## 9. Final facade (`tools/dev.lua`, commit 12)

Replace the alias scaffolding with this. It preserves the original dual
behavior: script mode runs the workflow; require mode returns the API
table with the original `M` keys. Timing counters are proxied to
`dev.utils` so `require("dev").WORK_SECONDS` always reads the live value.

```lua
#!/usr/bin/env luajit
-- dev.lua: Interactive developer loop for committing, testing, and installing tam-alot corpus edits.
--
-- Runs the corpus-lane workflow:
--   1. Preflight
--   2. Claim
--   3. Collect changes
--   4. Versions (corpus only)
--   5. Build and test (corpus-check)
--   6. Commit
--   7. Index follow-up
--   8. Install (corpus to DATADIR)
--   9. Push
--  10. Finish
--
-- Implementation lives in tools/dev/*.lua. This file is the entry point:
-- executed as a script it runs the workflow; required as a module it
-- returns the public API table.

local script_path = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or ""
local script_dir = script_path:match("^(.*)/[^/]+$") or "."
package.path = script_dir .. "/lib/?.lua;" .. script_dir .. "/?.lua;" .. package.path

local posix = require("posix")
script_path = posix.realpath(script_path) or posix.abspath(script_path)
script_dir = script_path:match("^(.*)/[^/]+$") or "."

local is_script = debug.getinfo(3) == nil
    and arg and arg[0] and arg[0]:match("[^/]+$") == "dev.lua"

if is_script then
    require("dev.main").main(arg, script_dir)
    return
end

local constants = require("dev.constants")
local utils = require("dev.utils")
local roadmap = require("dev.roadmap")
local claim = require("dev.claim")
local collect = require("dev.collect")
local version = require("dev.version")
local corpus = require("dev.corpus")
local steps = require("dev.steps")
local git = require("dev.git")

local M = {
    GENERATED_EXACT = constants.GENERATED_EXACT,
    INDEX_PATHS = constants.INDEX_PATHS,
    CATEGORIES = constants.CATEGORIES,
    PAGE_CHECKS = constants.PAGE_CHECKS,
    RECIPE_RE = constants.RECIPE_RE,
    TIMED_RECIPE_RE = constants.TIMED_RECIPE_RE,
    PAGE_ONLY_OTHER = constants.PAGE_ONLY_OTHER,
    HISTORY_HEADING_RE = roadmap.HISTORY_HEADING_RE,
    VERSION_ROW_RE = roadmap.VERSION_ROW_RE,
    DevError = utils.DevError,
    dev_error = utils.dev_error,
    is_dev_error = utils.is_dev_error,
    clean_make_env = utils.clean_make_env,
    read_answer = utils.read_answer,
    is_generated_path = utils.is_generated_path,
    scope_covers_path = utils.scope_covers_path,
    run_git = git.run_git,
    run_make = steps.run_make,
    load_repo_map = collect.load_repo_map,
    categorize_path = collect.categorize_path,
    scan_working_tree = collect.scan_working_tree,
    staged_text = roadmap.staged_text,
    replace_once = roadmap.replace_once,
    write_staged = roadmap.write_staged,
    history_row_present = roadmap.history_row_present,
    insert_history_row = roadmap.insert_history_row,
    recover_existing_summary = roadmap.recover_existing_summary,
    apply_corpus_version_edits = roadmap.apply_corpus_version_edits,
    step_preflight = steps.step_preflight,
    step_claim = claim.step_claim,
    release_claim = claim.release_claim,
    step_collect_changes = collect.step_collect_changes,
    parse_semver = version.parse_semver,
    next_versions = version.next_versions,
    read_corpus_version = version.read_corpus_version,
    prompt_bump_choice = version.prompt_bump_choice,
    prompt_coverage_gap_check = version.prompt_coverage_gap_check,
    prompt_unit_tests = version.prompt_unit_tests,
    read_command_version = version.read_command_version,
    step_versions = version.step_versions,
    failing_check = corpus.failing_check,
    is_corpus_only_change = corpus.is_corpus_only_change,
    explain_test_failure = corpus.explain_test_failure,
    step_build_and_test = corpus.step_build_and_test,
    build_default_subject = steps.build_default_subject,
    step_commit = steps.step_commit,
    step_index_followup = steps.step_index_followup,
    step_install = steps.step_install,
    step_push = steps.step_push,
}

-- Timing counters live in dev.utils; proxy reads/writes so this table
-- always shows live values.
local TIMING = { WORK_SECONDS = true, NETWORK_SECONDS = true, PROMPT_SECONDS = true }
setmetatable(M, {
    __index = function(_, k)
        if TIMING[k] then return utils[k] end
        return nil
    end,
    __newindex = function(t, k, v)
        if TIMING[k] then
            utils[k] = v
        else
            rawset(t, k, v)
        end
    end,
})

return M
```

Facade checks (in addition to Section 7.1):

```bash
# API keys exactly match Section 3 baseline list
luajit -e '
package.path = "tools/lib/?.lua;tools/?.lua;" .. package.path
local dev = require("dev")
local keys = {}
for k in pairs(dev) do keys[#keys + 1] = k end
table.sort(keys)
print(table.concat(keys, "\n"))
' > /tmp/dev-refactor/api-keys.txt
# Timing keys are proxied, not stored, so pairs() will not show them.
# Verify them separately:
luajit -e '
package.path = "tools/lib/?.lua;tools/?.lua;" .. package.path
local dev = require("dev")
assert(type(dev.WORK_SECONDS) == "number")
assert(type(dev.NETWORK_SECONDS) == "number")
assert(type(dev.PROMPT_SECONDS) == "number")
print("TIMING PROXY OK")
'
```

Compare `api-keys.txt` plus the three timing keys against the Section 3
list. Every baseline key present, no extras. Note in your report that
timing keys do not appear in `pairs()` iteration — that is the one
observable difference from the original table, accepted by this plan.
If Fred wants `pairs()` to show them too, that needs a different facade;
ask, do not improvise.

Also confirm script mode still works: `./tools/dev.lua --help` and the
Section 8 dry-run comparison.

---

## 10. Final audit (after commit 12, before commit 13)

Run and record output for Fred:

```bash
wc -l tools/dev.lua tools/dev/*.lua
grep -rn 'require(' tools/dev.lua tools/dev/ | sort
grep -rn 'ffi\.cdef' tools/dev.lua tools/dev/ || echo "no cdef (correct)"
grep -rn 'M\.\(WORK_SECONDS\|NETWORK_SECONDS\|PROMPT_SECONDS\)' tools/dev/ | grep -v 'dev/utils.lua' || echo "timing only in utils (correct)"
git log --oneline "$(cat /tmp/dev-refactor/base-commit.txt)..HEAD"
```

Verify by reading, not just grep:

- [ ] Every function from Section 4 exists exactly once, in its assigned module.
- [ ] Require lines in each file match Section 1 exactly — none missing, none extra.
- [ ] No module returns anything but its `M` table; no module executes
      workflow code at require time.
- [ ] `tools/dev.lua` contains no function bodies from the original.
- [ ] Section 7.1 validation passes; Section 8 dry-run diff is clean;
      e2e result matches original-code behavior (success, or same failure).
- [ ] API keys match baseline (Section 9 checks).
- [ ] Known-bugs list (Section 2) is still present and unfixed at this
      point; fixes start at commit 13.

Do not claim "implementation complete" unless every box is checked with
command output to show for it.

---

## 11. Bug-fix commits 13–22 (after extraction passes)

Fred approved fixing the known bugs. Rules for this phase:

- One bug per commit, in the order below. Run Section 7.1 validation after
  each, plus the specific check named for that fix.
- After each fix, recapture the affected baseline (dry-run output, e2e
  output) so the next commit compares against current behavior.
- If a fix turns out to need a design decision not specified here, STOP
  and ask Fred. Do not invent behavior.
- Public API keys (Section 3) must not change in any fix commit, except
  that `step_install` gains an optional fourth parameter (11.5).

### 11.1 Commit 13 — do not claim in dry-run

In `tools/dev/main.lua`, change only the claim call:

```lua
-- before
claim.step_claim(root, changes.paths, claim_state)

-- after
if not dry_run then
    claim.step_claim(root, changes.paths, claim_state)
end
```

Validation: Section 8 dry-run output matches the pre-fix normalized
output, **and** `tam-work status` shows no active claim for your session
afterward without running `tam-work finish`.
Commit: `fix(dev): do not claim in dry-run`.

### 11.2 Commit 14 — link-check script gets real root/build_dir

In `corpus.lua` `step_build_and_test`, the generated `link_script` string
references undefined globals `root` and `build_dir` and a relative
`package.path`. Fix by substituting quoted values. Keep the rest of the
script identical.

Change the start of the string to use placeholders:

```lua
local link_script = [[
    local root = __ROOT__
    local build_dir = __BUILD_DIR__
    package.path = __TOOLS_DIR__ .. '/?.lua;' .. __TOOLS_DIR__ .. '/lib/?.lua;' .. package.path
    local corpus_pipeline = require('corpus_pipeline')
    ...
]]
```

and after the string, before writing it:

```lua
local tools_dir = posix.join(check_cwd, "tools")
link_script = link_script
    :gsub("__ROOT__", string.format("%q", root))
    :gsub("__BUILD_DIR__", string.format("%q", build_dir))
    :gsub("__TOOLS_DIR__", string.format("%q", tools_dir))
```

Notes: `check_cwd` is `bud_path or root`, already computed below the
string in the original; move its definition above the substitution, do not
change its value. `string.format("%q", ...)` produces a safely quoted Lua
string literal. Do not use plain concatenation of paths into code.

Validation: scratch e2e (Section 8) now gets past link validation, or
fails later for a different, named reason. Record the new failure point
if any; do not fix further in this commit.
Commit: `fix(dev): pass root/build_dir to link-check script`.

### 11.3 Commit 15 — remove duplicate assemble run

In `corpus.lua` `step_build_and_test`, delete the second assemble block
(the `build_cmd` construction and `build_res` run, original lines
~1349–1360) and the now-stale comments above it ("Run corpus checks
(lightweight...)", "The build was already done above, just validate
links" — keep a single accurate comment such as
`-- Validate links in the assembled corpus`). Keep the first assemble run
and its error reporting exactly as-is. Do **not** touch the second build
in `steps.step_index_followup`; that one verifies index refresh and is
intentional.

Validation: e2e output shows one "Building corpus..." assemble before
link validation; final result unchanged from commit 14.
Commit: `fix(dev): remove duplicate corpus assemble run`.

### 11.4 Commit 16 — omit `--bud` when bud_path is nil

At all three sites (`corpus.step_build_and_test`,
`steps.step_index_followup`, `steps.step_install`), the pattern is:

```lua
if use_bud_as_primary then
    cmd[#cmd + 1] = "--alot"
    cmd[#cmd + 1] = root
else
    cmd[#cmd + 1] = "--bud"
    cmd[#cmd + 1] = bud_path
end
```

Change the `else` branch to `elseif bud_path then`. Nothing else.
Note: when `use_bud_as_primary` is true, `bud_path` is non-nil by
definition, so behavior there is unchanged.

Validation: grep shows no remaining unconditional `"--bud"` append;
e2e in scratch (where bud may or may not auto-detect) still passes or
fails at the same point as commit 15. Also run once with an explicit
`--bud` pointing at a scratch bud fixture if one exists, and once in a
scratch layout with no sibling `tam-bud` and no installed knowledge dir,
confirming assemble is invoked without a dangling `--bud`.
Commit: `fix(dev): omit --bud when no bud path`.

### 11.5 Commit 17 — honor `--prefix` as install default

- `main.lua`: keep `local prefix = expanduser(opts.prefix or "~/.local")`
  for bud auto-detection, and also keep the raw value:
  `local prefix_raw = opts.prefix or "~/.local"`.
  Pass it: `steps.step_install(root, changes, bud_path, prefix_raw)`.
- `steps.lua`: signature becomes
  `function M.step_install(root, changes, bud_path, default_prefix)`.
  Replace `local default_raw = "~/.local"` with
  `local default_raw = default_prefix or "~/.local"`.
  Everything else unchanged (prompt, expansion, `/usr/local` refusal).

This is backward compatible for API callers (new parameter optional).

Validation: e2e with `--prefix /tmp/dev-refactor/install-prefix` and a
blank answer at the install prompt installs into that prefix; e2e without
`--prefix` still prompts with `[~/.local]`.
Commit: `fix(dev): honor --prefix as install default`.

### 11.6 Commit 18 — wire coverage / unit-test prompts (STOP gate)

The prompts currently compute `extra_args` / `run_tool_tests` and discard
them. Do **not** guess the mechanism. First investigate the repo:

```bash
grep -rn "SKIP_COVERAGE_CHECK\|SKIP_UNIT_TESTS" --include='*.lua' --include='*.py' --include='*.sh' --include='Makefile*' . | grep -v '^./tools/dev'
grep -rn "coverage" Makefile* tools/assemble-corpus.lua tools/corpus_pipeline.lua 2>/dev/null | head -50
```

Then exactly one of these applies:

- **A mechanism exists** (env vars read by assemble/corpus_pipeline, or a
  make target): wire the prompt answers to it in the smallest way that
  matches how the mechanism is already used elsewhere. Show Fred the
  grep evidence and your wiring in the commit message body. Remove the
  dead `extra_args`/`run_tool_tests` variables if your wiring replaces
  them; keep the prompt wording and defaults identical.
- **No mechanism exists:** STOP. Report the grep results to Fred and ask
  whether to (a) remove the prompts, or (b) build the mechanism as a
  separate task. Do not remove user-facing prompts on your own authority,
  and do not leave this commit half-done; skip to commit 19 only if Fred
  says so.

Validation: e2e answering `n` and `y` to each prompt produces the
documented difference (skipped vs run), with output to prove it.
Commit: `fix(dev): wire coverage/unit-test prompts`.

### 11.7 Commit 19 — fail early if tam missing or older than 0.79.0

Fred wants this check. `find_tam_binary` already exists in `steps.lua`
(module-local, with `parse_version`/`compare_version` and
`constants.MIN_TAM_VERSION = { 0, 79, 0 }`) but nothing calls it.

First fix a latent crash in `find_tam_binary`: if a candidate's
`--version` output contains no parseable version, `ver` is nil and the
`else` branch dereferences `ver[1]`. Change that branch to only print
when `ver` is non-nil:

```lua
if ver and compare_version(ver, min_version) >= 0 then
    return path, ver
elseif ver then
    print(string.format("Found tam at %s version %d.%d.%d, but need >= %d.%d.%d",
        path, ver[1], ver[2], ver[3], min_version[1], min_version[2], min_version[3]))
end
```

Then wire it into `step_preflight`, after the `tam-work` check and before
the success print. This applies to dry-run too — failing early is the point:

```lua
local tam_path, tam_ver = find_tam_binary()
if not tam_path then
    utils.dev_error(string.format(
        "tam command not found or older than %d.%d.%d (searched PATH, ~/.local/bin/tam, /usr/bin/tam, /usr/local/bin/tam).",
        constants.MIN_TAM_VERSION[1], constants.MIN_TAM_VERSION[2], constants.MIN_TAM_VERSION[3]))
end
print(string.format("Preflight ok: on branch dev, tam-work ready, tam %d.%d.%d at %s.",
    tam_ver[1], tam_ver[2], tam_ver[3], tam_path))
```

Replace the old `print("Preflight ok: on branch dev, tam-work ready.")`
with the new print; do not print both. Candidate search order stays as
written in `find_tam_binary`: PATH, `~/.local/bin/tam`, `/usr/bin/tam`,
`/usr/local/bin/tam`, first one meeting the minimum wins.

Validation, all in the scratch clone:

1. Normal environment: dry-run passes preflight and prints the tam
   version/path line. Recapture dry-run baseline (output changed).
2. Missing tam: run with a PATH that has git/tam-work/luajit but no tam,
   and HOME pointed at an empty temp dir so `~/.local/bin/tam` misses.
   If `/usr/bin/tam` or `/usr/local/bin/tam` exists on this machine, this
   case cannot be simulated by PATH alone — say so in your report and
   rely on case 3. Expected: dev error, exit 1, no claim acquired,
   collect step never runs.
3. Old tam: create a fake `tam` earlier on PATH:
   `printf '#!/bin/sh\necho "tam command 0.78.0"\n' > /tmp/dev-refactor/fakebin/tam && chmod +x /tmp/dev-refactor/fakebin/tam`,
   prepend that dir to PATH, empty HOME as above. Expected: "Found tam
   at ... but need >= 0.79.0" for the fake, then either a later real
   candidate passes or the dev error fires. Also test a fake printing
   garbage (`echo hello`) to prove the nil-version crash is fixed:
   it must be skipped, not crash.
4. New-enough fake (`tam command 0.79.0`): preflight passes using it.

Commit: `fix(dev): fail early if tam missing or older than 0.79.0`.

### 11.8 Commit 20 — read_command_version HEAD case

In `version.read_command_version`, the `from_head` branch uses
`git.run_git(root, "show", "HEAD:src/version.h")` with checking on, so a
missing file in HEAD raises instead of returning `"0.0.0"`. Change to
`{ check = false }` and return `"0.0.0"` when `res.code ~= 0`, matching
`read_corpus_version`'s pattern and the non-HEAD branch.

Validation: Section 7.1 passes; API keys unchanged; in scratch clone,
`require("dev").read_command_version(scratch_root, true)` returns a
version string or `"0.0.0"`, never raises for a missing HEAD file.
Commit: `fix(dev): tolerate missing version.h in HEAD`.

### 11.9 Commit 21 — release robustness, traceback, timing summary

Three small, related robustness fixes; keep them minimal:

1. `claim.release_claim`: wrap the `tam-work finish` call so a failure
   cannot mask the original error or fail a completed run:

   ```lua
   local ok = pcall(proc.run,
       { "tam-work", "finish", "--note", note },
       { cwd = tostring(root), capture = true })
   if not ok then
       io.stderr:write("warning: tam-work finish failed for session "
           .. tostring(claim_state.session) .. "\n")
   end
   ```

   Keep the idempotence and clear-`active`-first behavior.
2. `main.lua`: preserve the error object **and** capture a traceback.
   Replace `local ok, err = pcall(function() ... end)` with:

   ```lua
   local traceback
   local ok, err = xpcall(function()
       -- step sequence unchanged
   end, function(e)
       traceback = debug.traceback(tostring(e), 2)
       return e
   end)
   ```

   In the error branch: dev errors still print message + `os.exit(1)`;
   other errors print `traceback` to stderr and `os.exit(1)` instead of
   `error(err)` (which loses the original traceback). Claim release on
   error stays before the branch, unchanged.
3. Timing summary: in `main.lua` after `print("== 10. Finish ==")` and
   release, before `print("Done.")`, add:

   ```lua
   print(string.format(
       "Time: git/make %.1fs, network %.1fs, prompts %.1fs",
       utils.WORK_SECONDS, utils.NETWORK_SECONDS, utils.PROMPT_SECONDS))
   ```

Validation: force a dev error in scratch (e.g. wrong branch) → clean
message, exit 1, no traceback. Force a non-dev error (temporarily, in
scratch only, e.g. rename `knowledge/version`) → traceback printed, exit
1, claim released. Successful e2e prints the timing line; update the
normalize function if needed so baselines still compare.
Commit: `fix(dev): best-effort claim release, traceback, timing summary`.

### 11.10 Commit 22 — header comment order

In the facade header comment, reorder to match actual flow:
1 Preflight, 2 Collect changes, 3 Claim, 4 Versions, 5 Build and test,
6 Commit, 7 Index follow-up, 8 Install, 9 Push, 10 Finish.
Comment-only change; verify with `git diff` that nothing else changed.
Commit: `docs(dev): correct workflow order in header comment`.

---

## 12. Rollback

All work is on `dev`, so rollback must be conservative:

| Situation | Action |
|---|---|
| Latest commit bad, not pushed, nothing else on top | Ask Fred, then `git reset --hard HEAD~1` and redo that step |
| Any bad commit already pushed, or other work on top | `git revert <bad-commit>` (or `git revert <first>^..<last>` for a range, reverts in reverse order) |
| Whole refactor bad | Ask Fred first; revert the range `$(cat /tmp/dev-refactor/base-commit.txt)..HEAD` — do not reset `dev` without his explicit approval |

Never rewrite history that Fred or anyone else has pulled. If unsure
whether commits were pushed/shared, ask Fred before any reset/revert.

---

## 13. Report to Fred when done

Include, with actual command output, not summaries of it:

1. `git log --oneline` of the new commits on `dev` (22 commits, or fewer with the
   stopping point named).
2. `wc -l tools/dev.lua tools/dev/*.lua`.
3. Section 7.1 validation results and Section 8 dry-run diff (empty) and
   e2e outcome, including any same-as-original failure.
4. API-key comparison result, noting the timing-proxy `pairs()` caveat.
5. The Section 2 known-bugs list, confirming each fix commit and its
   validation, or naming any fix stopped at a STOP gate (especially 11.6).
6. Anything you stopped on, skipped, or could not verify, stated plainly.
