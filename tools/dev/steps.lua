-- dev/steps.lua: Preflight, commit, index follow-up, install, and push steps
local utils = require("dev.utils")
local constants = require("dev.constants")
local git = require("dev.git")
local claim = require("dev.claim")
local corpus = require("dev.corpus")
local posix = require("tam.posix")
local proc = require("tam.proc")
local C = posix.C

local M = {}

local function parse_version(ver_str)
    local m, n, p = ver_str:match("^(%d+)%.(%d+)%.(%d+)")
    if not m then return nil end
    return { tonumber(m), tonumber(n), tonumber(p) }
end

local function compare_version(a, b)
    for i = 1, 3 do
        if a[i] ~= b[i] then
            return a[i] > b[i] and 1 or -1
        end
    end
    return 0
end

local function find_tam_binary(min_version)
    min_version = min_version or constants.MIN_TAM_VERSION

    local candidates = {
        utils.which("tam"),
        posix.join(os.getenv("HOME") or "", ".local/bin/tam"),
        "/usr/bin/tam",
        "/usr/local/bin/tam",
    }

    for _, path in ipairs(candidates) do
        if path and posix.is_file(path) and C.access(path, 1) == 0 then
            local res = proc.run({ path, "--version" }, { capture = true })
            if res.code == 0 then
                local ver_str = (res.stdout or ""):match("tam command (%d+%.%d+%.%d+)")
                    or (res.stdout or ""):match("tam version (%d+%.%d+%.%d+)")
                    or (res.stdout or ""):match("(%d+%.%d+%.%d+)")
                if ver_str then
                    local ver = parse_version(ver_str)
                    if ver and compare_version(ver, min_version) >= 0 then
                        return path, ver
                    elseif ver then
                        print(string.format("Found tam at %s version %d.%d.%d, but need >= %d.%d.%d",
                            path, ver[1], ver[2], ver[3], min_version[1], min_version[2], min_version[3]))
                    end
                end
            end
        end
    end
    return nil, nil
end

-- ---------------------------------------------------------------------------
-- 1. Preflight
-- ---------------------------------------------------------------------------

function M.step_preflight(root, dry_run)
    print("== 1. Preflight ==")
    if not dry_run and not (C.isatty(0) == 1 and C.isatty(1) == 1) then
        utils.dev_error("stdin and stdout must be terminals.")
    end

    local branch_res = git.run_git(root, "symbolic-ref", "--quiet", "--short", "HEAD", { check = false })
    local branch = branch_res.code == 0 and utils.trim(branch_res.stdout) or ""
    if branch ~= "dev" then
        utils.dev_error(string.format(
            "must be on branch 'dev' (current: %s).",
            branch ~= "" and branch or "detached HEAD"
        ))
    end

    local git_dir_res = git.run_git(root, "rev-parse", "--git-dir")
    local git_dir = utils.trim(git_dir_res.stdout)
    if git_dir:sub(1, 1) ~= "/" then
        git_dir = utils.resolve_path(posix.join(tostring(root), git_dir))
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
            utils.dev_error(string.format("%s in progress (%s exists).", op_name, posix.basename(marker)))
        end
    end

    if not utils.which("tam-work") then
        utils.dev_error("tam-work not found on PATH.")
    end
    local tam_path, tam_ver = find_tam_binary()
    if not tam_path then
        utils.dev_error(string.format(
            "tam command not found or older than %d.%d.%d (searched PATH, ~/.local/bin/tam, /usr/bin/tam, /usr/local/bin/tam).",
            constants.MIN_TAM_VERSION[1], constants.MIN_TAM_VERSION[2], constants.MIN_TAM_VERSION[3]))
    end
    print(string.format("Preflight ok: on branch dev, tam-work ready, tam %d.%d.%d at %s.",
        tam_ver[1], tam_ver[2], tam_ver[3], tam_path))
    return tam_path
end

-- ---------------------------------------------------------------------------
-- 6. Commit
-- ---------------------------------------------------------------------------

function M.build_default_subject(summary, corpus_version)
    if corpus_version then
        return string.format("%s; corpus %s", summary, corpus_version)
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
        local ans = utils.trim(utils.read_answer(string.format("Commit subject [%s]: ", default_subject)))
        subject = ans ~= "" and ans or default_subject
    else
        subject = ""
        while subject == "" do
            subject = utils.trim(utils.read_answer("Commit subject: "))
        end
    end

    local body = utils.trim(utils.read_answer("Commit body (optional): "))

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
        git.run_git(root, table.unpack(add_args))
    end

    local commit_cmd = { "commit", "-m", subject }
    if body ~= "" then
        commit_cmd[#commit_cmd + 1] = "-m"
        commit_cmd[#commit_cmd + 1] = body
    end
    commit_cmd[#commit_cmd + 1] = "--"
    for i = 1, #changes.paths do commit_cmd[#commit_cmd + 1] = changes.paths[i] end
    git.run_git(root, table.unpack(commit_cmd))

    local sha = utils.trim(git.run_git(root, "rev-parse", "--short", "HEAD").stdout)
    committed[#committed + 1] = { sha, subject }
    print(string.format("Committed %s: %s", sha, subject))
    return sha
end

-- ---------------------------------------------------------------------------
-- 7. Index follow-up
-- ---------------------------------------------------------------------------

function M.step_index_followup(root, main_sha, claim_state, committed, bud_path)
    print("== 7. Index follow-up ==")
    local ls_args = { "ls-files", "--" }
    for i = 1, #constants.INDEX_PATHS do ls_args[#ls_args + 1] = constants.INDEX_PATHS[i] end
    local tracked_res = git.run_git(root, table.unpack(ls_args))
    if utils.trim(tracked_res.stdout) == "" then
        print("No tracked index files; skipping index follow-up.")
        return
    end

    local build_dir = posix.join(root, "build", "guide")
    local base_knowledge = corpus.detect_base_knowledge(bud_path)
    local cache_dir = corpus.cache_dir_for(root, bud_path, base_knowledge)
    local cmd = corpus.build_assemble_cmd(root, bud_path, build_dir, {
        cache_dir = cache_dir,
        base_knowledge = base_knowledge,
    })
    local start = posix.monotonic()
    local res = proc.run(cmd, { cwd = root, stream = true, merge_stderr = true, inherit_env = true })
    utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
    if res.code ~= 0 then
        utils.dev_error("corpus build failed")
    end

    local st_args = { "status", "--porcelain=v1", "-z", "--" }
    for i = 1, #constants.INDEX_PATHS do st_args[#st_args + 1] = constants.INDEX_PATHS[i] end
    local st = git.run_git(root, table.unpack(st_args))
    local tokens = utils.split_nul(st.stdout)
    local changed_indexes = {}
    local untracked_indexes = {}
    for i = 1, #tokens do
        local entry = tokens[i]
        if #entry >= 4 then
            local xy = entry:sub(1, 2)
            local path = utils.rstrip_slash(entry:sub(4))
            if utils.is_list_member(constants.INDEX_PATHS, path) and not utils.is_list_member(changed_indexes, path) then
                changed_indexes[#changed_indexes + 1] = path
                if xy == "??" then
                    untracked_indexes[#untracked_indexes + 1] = path
                end
            end
        end
    end

    if #changed_indexes > 0 then
        claim.step_claim(root, changed_indexes, claim_state, false)
        if #untracked_indexes > 0 then
            local add_args = { "add", "--" }
            for i = 1, #untracked_indexes do add_args[#add_args + 1] = untracked_indexes[i] end
            git.run_git(root, table.unpack(add_args))
        end
        local idx_subject = "Refresh corpus index revisions after " .. tostring(main_sha)
        local c_args = { "commit", "-m", idx_subject, "--" }
        for i = 1, #changed_indexes do c_args[#c_args + 1] = changed_indexes[i] end
        git.run_git(root, table.unpack(c_args))
        local idx_sha = utils.trim(git.run_git(root, "rev-parse", "--short", "HEAD").stdout)
        committed[#committed + 1] = { idx_sha, idx_subject }
        print(string.format("Committed %s: %s", idx_sha, idx_subject))

        local start2 = posix.monotonic()
        local res2 = proc.run(cmd, { cwd = root, stream = true, merge_stderr = true, inherit_env = true })
        utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start2)
        if res2.code ~= 0 then
            utils.dev_error("second corpus build failed")
        end
    end
end

-- ---------------------------------------------------------------------------
-- 8. Install (corpus to DATADIR)
-- ---------------------------------------------------------------------------

function M.step_install(root, changes, bud_path, default_prefix, tam_path)
    print("== 8. Install ==")
    local default_raw = default_prefix or "~/.local"
    local default_expanded = utils.expanduser(default_raw)
    local ans = utils.trim(utils.read_answer(string.format("Install prefix [%s]: ", default_raw)))
    local raw_prefix = ans ~= "" and ans or default_raw
    local expanded_prefix = utils.expanduser(raw_prefix)
    local resolved_prefix = utils.resolve_path(expanded_prefix)

    if resolved_prefix == utils.resolve_path("/usr/local") then
        utils.dev_error("refusing to install to /usr/local.")
    end

    if resolved_prefix ~= utils.resolve_path(default_expanded) then
        local confirm = utils.trim(utils.read_answer(string.format(
            "Install to non-default prefix '%s'? Type 'yes' to confirm: ", expanded_prefix
        )))
        if confirm ~= "yes" then
            utils.dev_error("non-default install prefix was not confirmed with 'yes'.")
        end
    end

    local output_dir = posix.join(resolved_prefix, "share", "doc", "tamlinux", "knowledge")
    print(string.format("Installing corpus to %s", output_dir))
    io.stdout:flush()

    local build_dir = posix.join(root, "build", "guide")
    local start = posix.monotonic()
    if posix.is_file(posix.join(build_dir, "index.html")) and posix.is_file(posix.join(build_dir, "index.tsv")) then
        print("  copying verified build/guide...")
        io.stdout:flush()
        if posix.exists(output_dir) then posix.rmtree(output_dir) end
        assert(posix.copytree(build_dir, output_dir))
        utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
    else
        local base_knowledge = corpus.detect_base_knowledge(bud_path)
        local cache_dir = corpus.cache_dir_for(root, bud_path, base_knowledge)
        local cmd = corpus.build_assemble_cmd(root, bud_path, output_dir, {
            cache_dir = cache_dir,
            base_knowledge = base_knowledge,
        })
        local res = proc.run(cmd, { cwd = root, stream = true, merge_stderr = true, inherit_env = true })
        utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
        if res.code ~= 0 then
            utils.dev_error("corpus install failed")
        end
    end

    local tam_bin = tam_path or find_tam_binary()
    if tam_bin then
        local ver_res = proc.run(
            { tam_bin, "--version" },
            { capture = true, inherit_env = true, env = { TAM_KNOWLEDGE_DIR = output_dir } }
        )
        if ver_res.code ~= 0 then
            utils.dev_error(string.format("%s --version failed:\n%s", tam_bin, utils.trim(ver_res.stderr or "")))
        end
        print((ver_res.stdout:gsub("%s+$", "")))
        local bid = utils.trim(posix.read_file(posix.join(output_dir, ".build_id")) or "")
        if bid ~= "" then
            local plain_res = proc.run({ tam_bin, "--version" }, { capture = true })
            if plain_res.code == 0 and not (plain_res.stdout or ""):find(bid, 1, true) then
                print(string.format(
                    "Note: active %s reads a different corpus; install tam >= 0.79.7 (which prefers %s automatically) or run:\n  export TAM_KNOWLEDGE_DIR=%q",
                    tam_bin, output_dir, output_dir
                ))
            end
        end
    end
    print("Corpus installed successfully.")
end

-- ---------------------------------------------------------------------------
-- 9. Push
-- ---------------------------------------------------------------------------

function M.step_push(root, committed)
    print("== 9. Push ==")
    git.run_git(root, "fetch")
    local ahead_res = git.run_git(root, "log", "--oneline", "HEAD..@{u}", { check = false })
    local upstream_commits = ahead_res.code == 0 and utils.trim(ahead_res.stdout) or ""
    if upstream_commits ~= "" then
        print("Upstream has commits not in HEAD; not pushing:")
        print(upstream_commits)
        return
    end
    local ans = utils.trim(utils.read_answer("Push to origin/dev? [y/N]: ")):lower()
    if ans == "y" or ans == "yes" then
        git.run_git(root, "push", "origin", "dev")
        print("Pushed.")
    else
        print("Skipped push.")
    end
end

return M
