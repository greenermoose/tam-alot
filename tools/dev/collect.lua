-- dev/collect.lua: Working-tree scan and collect changes step
local utils = require("dev.utils")
local constants = require("dev.constants")
local git = require("dev.git")
local posix = require("tam.posix")
local proc = require("tam.proc")
local json = require("tam.json")

local M = {}

function M.load_repo_map(root)
    local map_file = posix.join(tostring(root), "docs", "repo-map.md")
    if not posix.is_file(map_file) then
        return {}
    end
    local mapping = {}
    local text = posix.read_file(map_file) or ""
    for _, line in ipairs(utils.split_lines(text)) do
        local first_code = line:match("`([^`]+)`")
        if first_code then
            local lower = line:lower()
            local found_cat = nil
            for i = 1, #constants.CATEGORIES do
                if lower:find(constants.CATEGORIES[i], 1, true) then
                    found_cat = constants.CATEGORIES[i]
                    break
                end
            end
            if found_cat then
                mapping[utils.trim(first_code)] = found_cat
            end
        end
    end
    return mapping
end

function M.categorize_path(rel_path, repo_map)
    if not repo_map or next(repo_map) == nil then
        return nil
    end
    local best_match = nil
    local best_len = -1
    for entry, cat in pairs(repo_map) do
        local clean = utils.rstrip_slash(entry)
        if utils.path_is_under(rel_path, clean) then
            if #clean > best_len then
                best_len = #clean
                best_match = cat
            end
        end
    end
    return best_match
end

function M.scan_working_tree(root, owner, session)
    local claims_res = proc.run(
        { "tam-work", "status", "--json", "--repo", "tam-alot" },
        { cwd = tostring(root), capture = true }
    )
    if claims_res.code ~= 0 then
        local detail = utils.trim((claims_res.stderr ~= "" and claims_res.stderr) or claims_res.stdout)
        utils.dev_error("tam-work status failed: " .. detail)
    end
    local raw_json = (claims_res.stdout and claims_res.stdout ~= "") and claims_res.stdout or "[]"
    local ok, all_claims = pcall(json.decode, raw_json)
    if not ok then
        utils.dev_error("invalid JSON from tam-work status: " .. tostring(all_claims))
    end

    local other_claims = {}
    for i = 1, #all_claims do
        local row = all_claims[i]
        if row.status ~= "released" and not (row.owner == owner and row.session == session) then
            other_claims[#other_claims + 1] = row
        end
    end

    local status_res = git.run_git(root, "status", "--porcelain=v1", "-z", "--untracked-files=all")
    local tokens = utils.split_nul(status_res.stdout)
    local raw_entries = {}
    local idx = 1
    while idx <= #tokens do
        local entry = tokens[idx]
        idx = idx + 1
        if #entry >= 4 then
            local xy = entry:sub(1, 2)
            local path = utils.rstrip_slash(entry:sub(4))
            local orig_path = nil
            local x = xy:sub(1, 1)
            if (x == "R" or x == "C") and idx <= #tokens then
                orig_path = utils.rstrip_slash(tokens[idx])
                idx = idx + 1
            end
            raw_entries[#raw_entries + 1] = { xy, path, orig_path }
        end
    end

    local paths = {}
    local untracked = {}
    local excluded = {}
    local seen = {}

    local function find_claim(p)
        for i = 1, #other_claims do
            local row = other_claims[i]
            local scopes = row.scopes or {}
            for j = 1, #scopes do
                if utils.scope_covers_path(scopes[j], p) then
                    return row
                end
            end
        end
        return nil
    end

    for i = 1, #raw_entries do
        local xy, path, orig_path = raw_entries[i][1], raw_entries[i][2], raw_entries[i][3]
        if not utils.is_generated_path(path) then
            local matching_claim = find_claim(path)
            if matching_claim ~= nil then
                excluded[#excluded + 1] = { path, matching_claim }
            else
                if not seen[path] then
                    seen[path] = true
                    paths[#paths + 1] = path
                end
                if xy == "??" then
                    untracked[path] = true
                end
                if orig_path and not utils.is_generated_path(orig_path) and not seen[orig_path] then
                    if find_claim(orig_path) == nil then
                        seen[orig_path] = true
                        paths[#paths + 1] = orig_path
                    end
                end
            end
        end
    end

    local corpus, other = {}, {}
    for i = 1, #paths do
        local p = paths[i]
        if p:sub(1, 10) == "knowledge/" then
            corpus[#corpus + 1] = p
        else
            other[#other + 1] = p
        end
    end

    return {
        paths = paths,
        untracked = untracked,
        corpus = corpus,
        other = other,
        excluded = excluded,
    }
end

-- ---------------------------------------------------------------------------
-- 2. Collect changes
-- ---------------------------------------------------------------------------

function M.step_collect_changes(root, claim_state, dry_run, changes)
    print("== 2. Collect changes ==")
    if not changes then
        changes = M.scan_working_tree(root, claim_state.owner, claim_state.session)
    end

    local repo_map = M.load_repo_map(root)
    local warnings = {}

    local function format_entry(p)
        local cat = M.categorize_path(p, repo_map)
        if cat == "generated, never edit" or cat == "history, read-only" then
            warnings[#warnings + 1] = string.format("Warning: %s is marked '%s' in docs/repo-map.md", p, cat)
        end
        local tag = changes.untracked[p] and " (untracked)" or ""
        local cat_label = cat and (" [" .. cat .. "]") or ""
        return string.format("  %s%s%s", p, tag, cat_label)
    end

    local groups = {
        { "Corpus (knowledge/)", "corpus" },
        { "Other", "other" },
    }
    for i = 1, #groups do
        local group_title, key = groups[i][1], groups[i][2]
        local items = changes[key]
        if items and #items > 0 then
            print(group_title .. ":")
            for j = 1, #items do
                print(format_entry(items[j]))
            end
        end
    end

    if #changes.excluded > 0 then
        print("Excluded paths (claimed by another session):")
        for i = 1, #changes.excluded do
            local path, row = changes.excluded[i][1], changes.excluded[i][2]
            local cid = row.id or "unknown"
            local owner = row.owner or "unknown"
            local scopes = table.concat(row.scopes or {}, ", ")
            print(string.format("  %s (excluded by %s, owner %s, scope %s)", path, cid, owner, scopes))
        end
    end

    for i = 1, #warnings do
        print(warnings[i])
    end

    if #changes.paths == 0 then
        print("Nothing to commit.")
        return nil
    end

    local tracked = {}
    for i = 1, #changes.paths do
        local p = changes.paths[i]
        if not changes.untracked[p] then
            tracked[#tracked + 1] = p
        end
    end
    if #tracked > 0 then
        local args = { "diff", "--stat", "HEAD", "--" }
        for i = 1, #tracked do args[#args + 1] = tracked[i] end
        args[#args + 1] = { check = false }
        local stat_res = git.run_git(root, table.unpack(args))
        if utils.trim(stat_res.stdout) ~= "" then
            print((stat_res.stdout:gsub("%s+$", "")))
        end
    end

    local untracked_sorted = {}
    for p in pairs(changes.untracked) do untracked_sorted[#untracked_sorted + 1] = p end
    table.sort(untracked_sorted)
    for i = 1, #untracked_sorted do
        print(string.format(" %s | (new untracked file)", untracked_sorted[i]))
    end

    if dry_run then
        return changes
    end

    while true do
        local ans = utils.trim(utils.read_answer("[c]ontinue, [d]iff, [q]uit [c]: ")):lower()
        if ans == "" or ans == "c" or ans == "continue" then
            return changes
        end
        if ans == "q" or ans == "quit" then
            print("Quit. Nothing was committed.")
            return nil
        end
        if ans == "d" or ans == "diff" then
            local diff_chunks = {}
            if #tracked > 0 then
                local args = { "diff", "HEAD", "--" }
                for i = 1, #tracked do args[#args + 1] = tracked[i] end
                args[#args + 1] = { check = false }
                local d_res = git.run_git(root, table.unpack(args))
                if d_res.stdout and d_res.stdout ~= "" then
                    diff_chunks[#diff_chunks + 1] = d_res.stdout
                end
            end
            for i = 1, #untracked_sorted do
                local u_res = git.run_git(root, "diff", "--no-index", "--", "/dev/null", untracked_sorted[i], { check = false })
                if u_res.stdout and u_res.stdout ~= "" then
                    diff_chunks[#diff_chunks + 1] = u_res.stdout
                end
            end
            local pager = os.getenv("PAGER")
            if not pager or pager == "" then pager = "less" end
            proc.run({ "sh", "-c", pager }, { stdin = table.concat(diff_chunks) })
        end
    end
end

return M
