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
