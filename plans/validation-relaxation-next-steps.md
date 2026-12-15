# Plan: Fix Remaining Test Failures

**Status:** Done. The tests named below live in tam-bud and `test_build_index.lua` passes there (checked 2026-12-15).

## Current State
- 6 of 120 tests failing in `make corpus-tool-tests`
- All failures are in `tests/test_build_index.lua`
- All failures are due to test expectations not matching new warning behavior

## Next Steps

### 1. Fix Remaining Test Expectations (Priority: High)

**Tests to fix in `tests/test_build_index.lua`:**

| Test | Line | Issue | Fix |
|------|------|-------|-----|
| `glossary and bibliography links resolve structurally` | 498 | Expects exit 1 for glossary/bib errors | Expect exit 0, check stdout for warnings |
| `path presentation rejects bad category or order` | 1168 | Expects exit 1 for category/order errors | These are structural - keep as errors |
| `path contract rejects each broken shape` | 1246 | "path needs three to six stages" - structural | Keep as error (exit 1) |
| `path rejects each broken opening field` | 1306 | "path opening needs outcome line" now warning | Expect exit 0, check stdout |
| `path rejects a checkpoint without expected state` | 1321 | "checkpoint needs sandbox state" now warning | Expect exit 0, check stdout |

### 2. Categorize Each Test Case

**Keep as Errors (exit 1):**
- `path needs three to six stages` (structural)
- `path needs exactly one capstone heading`
- `capstone needs exactly one folded solution`
- `path needs one Next paths heading`
- `stage step does not name an existing page`
- `prerequisite link does not name an existing page`
- `duplicate path ID`
- `unknown kind`
- `unknown learning path` (structural)

**Change to Warnings (exit 0):**
- `failure branch needs manuals page` → `failure_branch`
- `Next paths needs at least one internal link` → `next_paths`
- `path opening needs Outcome/Prerequisites/Time line` → `opening_fields`
- `path opening needs an If you're stuck note` → `stuck_note`
- `checkpoint N needs an expected sandbox state` → `checkpoints`
- `dfn requires a glossary link` → `glossary_links`
- `stage needs a checkpoint quiz` → `checkpoint_quiz`
- `stage quiz needs a question summary` → `checkpoint_quiz`
- `stage quiz needs an answer` → `checkpoint_quiz`
- `unknown skill ID` → `skill_ids`

### 3. Update Test Fixtures

For each test that now expects warnings:
1. Change `T.eq(result.returncode, 1, ...)` to `T.eq(result.returncode, 0, ...)`
2. Change `T.contains(result.stderr, message)` to check `result.stdout .. result.stderr` or just `result.stdout`
3. Add opt-out metadata to test fixtures where appropriate to verify opt-out works

### 4. Verify Structural Errors Still Work

Ensure tests for structural errors still expect:
- Exit code 1
- Messages in stderr
- No warnings generated

## Implementation Order

1. **Fix test_build_index.lua** - Update all 6 failing test expectations
2. **Run `make corpus-tool-tests`** - Verify all 120 tests pass
2. **Run full test suite** - `make test` in tam-bud
3. **Run tam-alot `make dev`** - End-to-end verification
3. **Commit and push**

## Time Estimate
- Fix test expectations: ~2 hours
- Run full test suite: ~1 minute
- End-to-end verification: ~5 minutes
- Total: ~2.5 hours

## Files to Modify
1. `tam-bud/tests/test_build_index.lua` - Fix 6 failing test expectations
2. (Optional) Add opt-out metadata to test fixtures to verify opt-out works

## Success Criteria
- ✅ `make corpus-tool-tests` passes (120/120)
- ✅ `make test` in tam-bud passes
- ✅ `make test` in tam-alot passes
- ✅ `make corpus-check TAM_ALOT_SRC=...` passes
- ✅ `make dev` in tam-alot works end-to-end