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

-- Parse version string X.Y.Z into {major, minor, patch}
local function parse_version(ver_str)
    local m, n, p = ver_str:match("^(%d+)%.(%d+)%.(%d+)")
    if not m then return nil end
    return { tonumber(m), tonumber(n), tonumber(p) }
end

-- Compare version tuples: returns 1 if a > b, 0 if equal, -1 if a < b
local function compare_version(a, b)
    for i = 1, 3 do
        if a[i] ~= b[i] then
            return a[i] > b[i] and 1 or -1
        end
    end
    return 0
end

-- Find tam binary and validate its version
local function find_tam_binary(min_version)
    min_version = min_version or MIN_TAM_VERSION
    
    -- Search locations in order of preference
    local candidates = {
        which("tam"),  -- PATH
        posix.join(os.getenv("HOME") or "", ".local/bin/tam"),
        "/usr/bin/tam",
        "/usr/local/bin/tam",
    }
    
    for _, path in ipairs(candidates) do
        if path and posix.is_file(path) and C.access(path, 1) == 0 then
            -- Get version
            local proc = require("proc")
            local res = proc.run({ path, "--version" }, { capture = true })
            if res.code == 0 then
                local ver_str = res.stdout:match("tam command (%d+%.%d+%.%d+)")
                           or res.stdout:match("tam version (%d+%.%d+%.%d+)")
                           or res.stdout:match("(%d+%.%d+%.%d+)")
                if ver_str then
                    local ver = parse_version(ver_str)
                    if ver and compare_version(ver, min_version) >= 0 then
                        return path, ver
                    else
                        print(string.format("Found tam at %s version %d.%d.%d, but need >= %d.%d.%d",
                            path, ver[1], ver[2], ver[3], min_version[1], min_version[2], min_version[3]))
                    end
                end
            end
        end
    end
    return nil, nil
end



-- Core helpers --------------------------------------------------------------

function M.run_make(root, ...)
    local raw_args = { ... }
    local stream = false
    if #raw_args > 0 and type(raw_args[#raw_args]) == "table" then
        local opts = table.remove(raw_args)
        if opts.stream ~= nil then stream = opts.stream end
    end
    local cmd = { "make", "-C", tostring(root), "--no-print-directory" }
    for i = 1, #raw_args do cmd[#cmd + 1] = tostring(raw_args[i]) end
    local env = M.clean_make_env()
    local start = posix.monotonic()
    local res
    if not stream then
        res = proc.run(cmd, { capture = true, merge_stderr = true, env = env })
        res.returncode = res.code
    else
        res = run_streaming(cmd, env)
    end
    utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
    return res
end

-- ---------------------------------------------------------------------------
-- 1. Preflight
-- ---------------------------------------------------------------------------

function M.step_preflight(root, dry_run)
    print("== 1. Preflight ==")
    if not dry_run and not (C.isatty(0) == 1 and C.isatty(1) == 1) then
        M.dev_error("stdin and stdout must be terminals.")
    end

    local branch_res = M.run_git(root, "symbolic-ref", "--quiet", "--short", "HEAD", { check = false })
    local branch = branch_res.code == 0 and trim(branch_res.stdout) or ""
    if branch ~= "dev" then
        M.dev_error(string.format(
            "must be on branch 'dev' (current: %s).",
            branch ~= "" and branch or "detached HEAD"
        ))
    end

    local git_dir_res = M.run_git(root, "rev-parse", "--git-dir")
    local git_dir = trim(git_dir_res.stdout)
    if git_dir:sub(1, 1) ~= "/" then
        git_dir = resolve_path(posix.join(tostring(root), git_dir))
    end

    local in_progress = {
        { "merge", posix.join(git_dir, "MERGE_HEAD") },
        { "rebase", posix.join(git_dir, "rebase-merge") },
        { "rebase", posix.join(git_dir, "rebase-apply") },
        { "cherry-pick", posix.join(git_dir, "CHERRY_PICK_HEAD") },
    }
    for i = 1, #in_progress do
        local op_name, marker = in_progress[i][1], in_progress[i][2]
        if posix.exists(marker) then
            M.dev_error(string.format("%s in progress (%s exists).", op_name, posix.basename(marker)))
        end
    end

    if not which("tam-work") then
        M.dev_error("tam-work not found on PATH.")
    end
    print("Preflight ok: on branch dev, tam-work ready.")
end

-- ---------------------------------------------------------------------------
-- 6. Commit
-- ---------------------------------------------------------------------------

function M.build_default_subject(summary, corpus_version)
    local suffixes = {}
    if corpus_version then
        suffixes[#suffixes + 1] = "corpus " .. corpus_version
    end
    if #suffixes > 0 then
        return string.format("%s; %s", summary, table.concat(suffixes, ", "))
    end
    return summary or ""
end

function M.step_commit(root, changes, version_info, committed)
    print("== 6. Commit ==")
    local default_subject = M.build_default_subject(
        version_info.summary,
        version_info.corpus_version
    )
    local subject
    if default_subject ~= "" then
        local ans = trim(M.read_answer(string.format("Commit subject [%s]: ", default_subject)))
        subject = ans ~= "" and ans or default_subject
    else
        subject = ""
        while subject == "" do
            subject = trim(M.read_answer("Commit subject: "))
        end
    end

    local body = trim(M.read_answer("Commit body (optional): "))

    local untracked_to_add = {}
    for i = 1, #changes.paths do
        local p = changes.paths[i]
        if changes.untracked[p] then
            untracked_to_add[#untracked_to_add + 1] = p
        end
    end
    if #untracked_to_add > 0 then
        local add_args = { "add", "--" }
        for i = 1, #untracked_to_add do add_args[#add_args + 1] = untracked_to_add[i] end
        M.run_git(root, unpack(add_args))
    end

    local commit_cmd = { "commit", "-m", subject }
    if body ~= "" then
        commit_cmd[#commit_cmd + 1] = "-m"
        commit_cmd[#commit_cmd + 1] = body
    end
    commit_cmd[#commit_cmd + 1] = "--"
    for i = 1, #changes.paths do commit_cmd[#commit_cmd + 1] = changes.paths[i] end
    M.run_git(root, unpack(commit_cmd))

    local sha = trim(M.run_git(root, "rev-parse", "--short", "HEAD").stdout)
    committed[#committed + 1] = { sha, subject }
    print(string.format("Committed %s: %s", sha, subject))
    return sha
end

-- ---------------------------------------------------------------------------
-- 7. Index follow-up
-- ---------------------------------------------------------------------------

function M.step_index_followup(root, main_sha, claim_state, committed, bud_path)
    print("== 7. Index follow-up ==")
    local use_bud_as_primary = bud_path ~= nil
    local assemble_script
    if use_bud_as_primary then
        assemble_script = posix.join(bud_path, "tools", "assemble-corpus.lua")
    else
        assemble_script = posix.join(root, "tools", "assemble-corpus.lua")
    end
    local build_dir = posix.join(root, "build", "guide")
    local cmd = { "luajit", assemble_script, "--output", build_dir }
    if use_bud_as_primary then
        cmd[#cmd + 1] = "--alot"
        cmd[#cmd + 1] = root
    else
        cmd[#cmd + 1] = "--bud"
        cmd[#cmd + 1] = bud_path
    end
    local res = proc.run(cmd, { cwd = root, inherit_env = true })
    if res.code ~= 0 then
        M.dev_error("make corpus failed:\n" .. trim(res.stdout))
    end

    local st_args = { "status", "--porcelain=v1", "-z", "--" }
    for i = 1, #M.INDEX_PATHS do st_args[#st_args + 1] = M.INDEX_PATHS[i] end
    local st = M.run_git(root, unpack(st_args))
    local tokens = split_nul(st.stdout)
    local changed_indexes = {}
    local untracked_indexes = {}
    for i = 1, #tokens do
        local entry = tokens[i]
        if #entry >= 4 then
            local xy = entry:sub(1, 2)
            local path = rstrip_slash(entry:sub(4))
            if is_list_member(M.INDEX_PATHS, path) and not is_list_member(changed_indexes, path) then
                changed_indexes[#changed_indexes + 1] = path
                if xy == "??" then
                    untracked_indexes[#untracked_indexes + 1] = path
                end
            end
        end
    end

    if #changed_indexes > 0 then
        M.step_claim(root, changed_indexes, claim_state, false)
        if #untracked_indexes > 0 then
            local add_args = { "add", "--" }
            for i = 1, #untracked_indexes do add_args[#add_args + 1] = untracked_indexes[i] end
            M.run_git(root, unpack(add_args))
        end
        local idx_subject = "Refresh corpus index revisions after " .. tostring(main_sha)
        local c_args = { "commit", "-m", idx_subject, "--" }
        for i = 1, #changed_indexes do c_args[#c_args + 1] = changed_indexes[i] end
        M.run_git(root, unpack(c_args))
        local idx_sha = trim(M.run_git(root, "rev-parse", "--short", "HEAD").stdout)
        committed[#committed + 1] = { idx_sha, idx_subject }
        print(string.format("Committed %s: %s", idx_sha, idx_subject))
    end

    -- Second build to verify
    local res2 = proc.run(cmd, { cwd = root, inherit_env = true })
    if res2.code ~= 0 then
        M.dev_error("second make corpus failed:\n" .. trim(res2.stdout))
    end
end

-- ---------------------------------------------------------------------------
-- 8. Install (corpus to DATADIR)
-- ---------------------------------------------------------------------------

function M.step_install(root, changes, bud_path)
    print("== 8. Install ==")
    local use_bud_as_primary = bud_path ~= nil
    local assemble_script
    if use_bud_as_primary then
        assemble_script = posix.join(bud_path, "tools", "assemble-corpus.lua")
    else
        assemble_script = posix.join(root, "tools", "assemble-corpus.lua")
    end

    local default_raw = "~/.local"
    local default_expanded = expanduser(default_raw)
    local ans = trim(M.read_answer(string.format("Install prefix [%s]: ", default_raw)))
    local raw_prefix = ans ~= "" and ans or default_raw
    local expanded_prefix = expanduser(raw_prefix)
    local resolved_prefix = resolve_path(expanded_prefix)

    if resolved_prefix == resolve_path("/usr/local") then
        M.dev_error("refusing to install to /usr/local.")
    end

    local output_dir = posix.join(resolved_prefix, "share", "tamlinux", "knowledge")
    print(string.format("Installing corpus to %s", output_dir))

    local cmd = { "luajit", assemble_script, "--output", output_dir }
    if use_bud_as_primary then
        cmd[#cmd + 1] = "--alot"
        cmd[#cmd + 1] = root
    else
        cmd[#cmd + 1] = "--bud"
        cmd[#cmd + 1] = bud_path
    end
    local res = proc.run(cmd, { cwd = root, inherit_env = true })
    if res.code ~= 0 then
        M.dev_error("corpus install failed:\n" .. trim(res.stdout))
    end

    print("Corpus installed successfully.")
end

-- ---------------------------------------------------------------------------
-- 9. Push
-- ---------------------------------------------------------------------------

function M.step_push(root, committed)
    print("== 9. Push ==")
    local ans = trim(M.read_answer("Push to origin/dev? [y/N]: ")):lower()
    if ans == "y" or ans == "yes" then
        M.run_git(root, "push", "origin", "dev")
        print("Pushed.")
    else
        print("Skipped push.")
    end
end

-- ---------------------------------------------------------------------------
-- Main
-- ---------------------------------------------------------------------------

local function main()
    local opts = cli.parse(arg, {
        flags = { ["dry-run"] = true },
        options = { prefix = true, bud = true },
    })

    local dry_run = opts["dry-run"] or false
    local prefix = expanduser(opts.prefix or "~/.local")
    local bud_path = opts.bud and (posix.realpath(opts.bud) or posix.abspath(opts.bud)) or nil

    -- Auto-detect tam-bud if not provided
    if not bud_path then
        local candidates = {
            posix.join(script_dir, "..", "..", "tam-bud"),  -- sibling
            posix.join(prefix, "share", "tamlinux", "knowledge"),  -- installed
        }
        for _, c in ipairs(candidates) do
            local abs = posix.realpath(c) or posix.abspath(c)
            if posix.is_dir(posix.join(abs, "knowledge")) then
                bud_path = abs
                break
            end
        end
    end

    local root = posix.realpath(posix.join(script_dir, "..")) or posix.abspath(posix.join(script_dir, ".."))
    local owner = os.getenv("TAM_WORK_OWNER") or "opencode"
    local session = os.getenv("TAM_WORK_SESSION") or "dev-loop-" .. tostring(os.time())
    local claim_state = { owner = owner, session = session, active = false }
    local committed = {}

    local ok, err = pcall(function()
        M.step_preflight(root, dry_run)

        local changes = M.step_collect_changes(root, claim_state, dry_run)
        if not changes then
            print("No changes to commit. Exiting.")
            return
        end

        M.step_claim(root, changes.paths, claim_state)

        local version_info = M.step_versions(root, changes, claim_state, dry_run, os.date("%Y-%m-%d"))
        if dry_run then return end

        M.step_build_and_test(root, changes, bud_path)
        local main_sha = M.step_commit(root, changes, version_info, committed)
        M.step_index_followup(root, main_sha, claim_state, committed, bud_path)
        M.step_install(root, changes, bud_path)
        M.step_push(root, committed)

        print("== 10. Finish ==")
        M.release_claim(root, claim_state, "make dev completed")
        print("Done.")
    end)

    if not ok then
        if claim_state.active then
            M.release_claim(root, claim_state, "make dev failed: " .. tostring(err))
        end
        if M.is_dev_error(err) then
            io.stderr:write(tostring(err) .. "\n")
            os.exit(1)
        else
            error(err)
        end
    end
end

if debug.getinfo(3) == nil and arg and arg[0] and arg[0]:match("[^/]+$") == "dev.lua" then
    main()
end

return M