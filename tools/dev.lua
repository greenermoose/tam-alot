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

local script_path = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or ""
local script_dir = script_path:match("^(.*)/[^/]+$") or "."
package.path = script_dir .. "/lib/?.lua;" .. script_dir .. "/?.lua;" .. package.path

local posix = require("posix")
script_path = posix.realpath(script_path) or posix.abspath(script_path)
script_dir = script_path:match("^(.*)/[^/]+$") or "."

local ffi = require("ffi")
local bit = require("bit")
local proc = require("proc")
local re = require("re")
local json = require("json")
local cli = require("cli")
local constants = require("dev.constants")
local utils = require("dev.utils")
local exec = require("dev.exec")
local git = require("dev.git")
local claim = require("dev.claim")
local collect = require("dev.collect")
local roadmap = require("dev.roadmap")
local version = require("dev.version")
local corpus = require("dev.corpus")
local steps = require("dev.steps")

local C = posix.C

local M = {}

M.GENERATED_EXACT = constants.GENERATED_EXACT
M.INDEX_PATHS = constants.INDEX_PATHS
M.CATEGORIES = constants.CATEGORIES
M.PAGE_CHECKS = constants.PAGE_CHECKS
M.RECIPE_RE = constants.RECIPE_RE
M.TIMED_RECIPE_RE = constants.TIMED_RECIPE_RE
M.PAGE_ONLY_OTHER = constants.PAGE_ONLY_OTHER
local MIN_TAM_VERSION = constants.MIN_TAM_VERSION
local NETWORK_GIT_CMDS = constants.NETWORK_GIT_CMDS

M.DevError = utils.DevError
M.dev_error = utils.dev_error
M.is_dev_error = utils.is_dev_error
M.clean_make_env = utils.clean_make_env
M.read_answer = utils.read_answer
M.is_generated_path = utils.is_generated_path
M.scope_covers_path = utils.scope_covers_path
local trim = utils.trim
local rstrip_slash = utils.rstrip_slash
local split_lines = utils.split_lines
local split_nul = utils.split_nul
local expanduser = utils.expanduser
local resolve_path = utils.resolve_path
local which = utils.which
local is_list_member = utils.is_list_member
local path_is_under = utils.path_is_under
local run_streaming = exec.run_streaming
M.run_git = git.run_git
M.step_claim = claim.step_claim
M.release_claim = claim.release_claim
M.load_repo_map = collect.load_repo_map
M.categorize_path = collect.categorize_path
M.scan_working_tree = collect.scan_working_tree
M.step_collect_changes = collect.step_collect_changes
M.staged_text = roadmap.staged_text
M.replace_once = roadmap.replace_once
M.write_staged = roadmap.write_staged
M.history_row_present = roadmap.history_row_present
M.insert_history_row = roadmap.insert_history_row
M.recover_existing_summary = roadmap.recover_existing_summary
M.apply_corpus_version_edits = roadmap.apply_corpus_version_edits
M.HISTORY_HEADING_RE = roadmap.HISTORY_HEADING_RE
M.VERSION_ROW_RE = roadmap.VERSION_ROW_RE
M.parse_semver = version.parse_semver
M.next_versions = version.next_versions
M.read_corpus_version = version.read_corpus_version
M.read_command_version = version.read_command_version
M.prompt_bump_choice = version.prompt_bump_choice
M.prompt_coverage_gap_check = version.prompt_coverage_gap_check
M.prompt_unit_tests = version.prompt_unit_tests
M.step_versions = version.step_versions
M.failing_check = corpus.failing_check
M.is_corpus_only_change = corpus.is_corpus_only_change
M.explain_test_failure = corpus.explain_test_failure
M.step_build_and_test = corpus.step_build_and_test
M.run_make = steps.run_make
M.step_preflight = steps.step_preflight
M.build_default_subject = steps.build_default_subject
M.step_commit = steps.step_commit
M.step_index_followup = steps.step_index_followup
M.step_install = steps.step_install
M.step_push = steps.step_push

if debug.getinfo(3) == nil and arg and arg[0] and arg[0]:match("[^/]+$") == "dev.lua" then
    require("dev.main").main(arg, script_dir)
end

return M