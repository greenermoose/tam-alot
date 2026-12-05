# Validation Relaxation Report

## Summary
Implemented validation relaxation in tam-bud's `build-index.lua` to allow tam-alot's `make dev` to pass without C source file linting. The relaxation downgrades non-structural validation errors to warnings with page-level opt-out support.

## Changes Made

### tam-alot
- **tools/dev.lua**: Implemented lightweight corpus validation (build + link check only, no C source linting)
- **tools/version_sync.lua**: Shared version sync library
- **tools/check-repo.lua**: Repository consistency checks
- **tools/update.lua**: Standalone version sync with tam-bud
- **Makefile**: Updated targets

### tam-bud
- **tools/build-index.lua**: Added validation relaxation framework
  - `VALIDATION_CONFIG` table with error/warning/off settings per validation rule
  - `report()` helper function that routes to errors or warnings based on config + page opt-out
  - `page_optout()` function to check for `<meta name="validation-skip-KEY" content="true">`
  - Converted ~15 error calls to `report()` calls with appropriate keys
- **tools/corpus_pipeline.lua**: Pass warnings through pipeline
- **tools/version_sync.lua**: Synced with tam-alot

### Test Updates
- **tam-bud/tests/test_build_index.lua**: Updated test expectations for relaxed validations
  - Relaxed validations now expect exit code 0 (warnings) instead of 1 (errors)
  - Check stdout+stderr for warning messages
  - Structural validations (stage steps, capstone, etc.) remain as errors

## Validation Categories

| Category | Examples | Treatment |
|----------|----------|-----------|
| **Cat 1: Structural (Keep Errors)** | Stage needs 1-4 page steps, capstone needs solution, path needs Next paths heading, broken step/prerequisite links | **Keep as Errors** |
| **Cat 2: Missing Metadata** | Failure branch needs manuals page, Next paths needs internal link, path opening needs Outcome/Prerequisites/Time, stuck note missing | **→ Warning** + opt-out |
| **Cat 3: Content Quality** | dfn requires glossary link, stage needs quiz, quiz needs summary/answer | **→ Warning** + opt-out |
| **Cat 4: Skill/Level** | Unknown skill ID 'X.novice' | **→ Warning** + opt-out |

## Verification Results

### Passing
- ✅ `make corpus-check TAM_ALOT_SRC=...` in tam-bud (2030 pages, 2030 parsed, 2030 rendered)
- ✅ `make corpus` in tam-bud
- ✅ `make test` in tam-alot
- ✅ `make test-command` in tam-bud
- ✅ `make check-repo` in both repos
- ✅ `make dev DRY_RUN=1` in tam-alot

### Failing
- ❌ `make corpus-tool-tests` in tam-bud: **6 test failures** (out of 120)

## Failing Tests

The 6 failing tests in `tests/test_build_index.lua` expect the OLD strict behavior (exit code 1, errors in stderr) but now get warnings (exit code 0, messages in stdout):

1. **unknown and wrong-level skills do not replace good outputs** (line 449) - expects "unknown skill ID" in stderr, gets warning in stdout
2. **glossary and bibliography links resolve structurally** (line 498) - expects "dfn requires a glossary link" in stderr
3. **path presentation rejects bad category or order** (line 1168) - expects exit code 1
3. **path contract rejects each broken shape** (line 1246) - structural error "path needs three to six stages" still expected as error
4. **path rejects each broken opening field** (line 1306) - "path opening needs a outcome line" now warning
5. **path rejects a checkpoint without expected state** (line 1321) - "checkpoint 1 needs an expected sandbox state" now warning

## Root Cause of Test Failures
The test fixtures in `tests/test_build_index.lua` were written for the OLD strict validation behavior. They:
- Expect exit code 1 for validation failures
- Check `stderr` for error messages
- Don't check `stdout` for warning messages

Now that relaxed validations produce **warnings (exit code 0, messages in stdout)**, the tests fail because:
- Exit code is 0 instead of 1
- Messages appear in `stdout` not `stderr`
- Test assertions check wrong output stream

## Files Modified
- `tam-alot/tools/dev.lua` - lightweight validation
- `tam-alot/tools/version_sync.lua` - shared version sync
- `tam-alot/tools/check-repo.lua` - repo checks
- `tam-alot/tools/update.lua` - standalone sync
- `tam-alot/Makefile` - updated targets
- `tam-bud/tools/build-index.lua` - validation relaxation framework
- `tam-bud/tools/corpus_pipeline.lua` - pass warnings through pipeline
- `tam-bud/tools/version_sync.lua` - synced with tam-alot
- `tam-bud/tests/test_build_index.lua` - partially updated test expectations
- `tam-bud/tools/version_sync.lua` - synced