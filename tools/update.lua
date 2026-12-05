#!/usr/bin/env luajit
-- update.lua: Standalone version synchronization for tam-alot.
-- Syncs corpus version with tam-bud and updates both repos.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;" .. package.path

local posix = require("posix")
local re = require("re")
local json = require("json")
local cli = require("cli")
local proc = require("proc")
local version_sync = require("version_sync")

local M = {}

function M.expanduser(p)
    if not p then return p end
    local home = os.getenv("HOME") or ""
    if p == "~" then return home ~= "" and home or "~" end
    if p:sub(1, 2) == "~/" then return home .. p:sub(2) end
    return p
end

function M.auto_detect_bud(prefix)
    local candidates = {
        posix.join(script_dir, "..", "..", "tam-bud"),
        posix.join(prefix, "share", "tamlinux", "knowledge"),
    }
    for _, c in ipairs(candidates) do
        local abs = posix.realpath(c) or posix.abspath(c)
        if posix.is_dir(posix.join(abs, "knowledge")) then
            return abs
        end
    end
    return nil
end

function M.run_git(root, ...)
    local argv = { "git", "-C", tostring(root) }
    for i = 1, select("#", ...) do
        argv[#argv + 1] = tostring(select(i, ...))
    end
    local res = proc.run(argv, { capture = true })
    res.returncode = res.code
    if res.code ~= 0 then
        local detail = (res.stderr ~= "" and res.stderr) or res.stdout
        error("git " .. table.concat({...}, " ") .. " failed: " .. detail)
    end
    return res
end

function M.read_corpus_changes(root)
    local proc = require("proc")
    local res = proc.run({ "git", "-C", root, "status", "--porcelain", "--", "knowledge/" }, { capture = true })
    local changes = {}
    for line in res.stdout:gmatch("[^\n]+") do
        if #line >= 3 then
            changes[#changes + 1] = line:sub(4)
        end
    end
    return changes
end

function M.has_corpus_changes(root)
    local changes = M.read_corpus_changes(root)
    return #changes > 0
end

function M.bump_version(root, bump_type, summary)
    local ver = version_sync.read_version(root)
    if not ver then
        error("knowledge/version not found")
    end
    
    local new_ver
    if bump_type == "major" then
        new_ver = version_sync.bump_major(ver)
    elseif bump_type == "minor" then
        new_ver = version_sync.bump_minor(ver)
    else
        new_ver = version_sync.bump_patch(ver)
    end
    
    local ver_str = version_sync.write_version(root, new_ver, summary)
    print("Bumped version to " .. ver_str)
    return ver_str
end

function M.sync_with_bud(alot_root, bud_root, bump_type, summary, dry_run)
    print("Syncing versions between tam-alot and tam-bud...")
    print("  tam-alot: " .. alot_root)
    print("  tam-bud:  " .. (bud_root or "not found"))
    
    local has_alot_changes = M.has_corpus_changes(alot_root)
    local has_bud_changes = bud_root and M.has_corpus_changes(bud_root) or false
    
    print("  tam-alot has corpus changes: " .. (has_alot_changes and "yes" or "no"))
    print("  tam-bud has corpus changes:  " .. (has_bud_changes and "yes" or "no"))
    
    if dry_run then
        local alot_ver = version_sync.read_version(alot_root) or {0,0,0}
        local bud_ver = bud_root and version_sync.read_version(bud_root) or nil
        local merged = version_sync.max(alot_ver, bud_ver or {0,0,0})
        if has_alot_changes or has_bud_changes then
            if bump_type == "major" then
                merged = version_sync.bump_major(merged)
            elseif bump_type == "minor" then
                merged = version_sync.bump_minor(merged)
            else
                merged = version_sync.bump_patch(merged)
            end
        end
        print("DRY RUN: would sync to version " .. version_sync.format(merged))
        return version_sync.format(merged)
    end
    
    -- Determine bump type
    if not bump_type then
        if has_alot_changes or has_bud_changes then
            bump_type = "patch"
        else
            bump_type = "patch" -- default
        end
    end
    
    -- Sync using version_sync library
    local new_version = version_sync.sync_versions(alot_root, bud_root, has_alot_changes, has_bud_changes, bump_type)
    
    print("Synced version: " .. new_version)
    return new_version
end

function M.commit_changes(root, files, summary, new_version)
    local proc = require("proc")
    local add_args = { "add", "--" }
    for i = 1, #files do add_args[#add_args + 1] = files[i] end
    proc.run(add_args, { cwd = root })
    
    local subject = summary or ("Corpus version " .. new_version)
    local body = "Bump corpus version to " .. new_version
    local commit_cmd = { "commit", "-m", subject, "-m", body, "--" }
    for i = 1, #files do commit_cmd[#commit_cmd + 1] = files[i] end
    proc.run(commit_cmd, { cwd = root })
    
    local sha = proc.run({ "git", "rev-parse", "--short", "HEAD" }, { cwd = root, capture = true }).stdout
    print("Committed " .. sha:match("%S+") .. ": " .. subject)
    return sha:match("%S+")
end

function M.push_changes(root)
    local proc = require("proc")
    local res = proc.run({ "git", "-C", root, "push", "origin", "dev" }, { capture = true, check = false })
    if res.code == 0 then
        print("Pushed to origin/dev")
    else
        print("Push skipped or failed: " .. (res.stderr or res.stdout))
    end
end

function M.main()
    local opts = cli.parse(arg, {
        flags = { ["dry-run"] = true, ["push"] = true, ["no-push"] = true, minor = true, major = true },
        options = { bud = true, prefix = true, summary = true },
    })
    
    local dry_run = opts["dry-run"] or false
    local push = opts.push and not opts["no-push"]
    local prefix = M.expanduser(opts.prefix or "~/.local")
    local bud_root = opts.bud and (posix.realpath(opts.bud) or posix.abspath(opts.bud)) or nil
    local bump_type = opts.major and "major" or (opts.minor and "minor" or "patch")
    local summary = opts.summary
    
    local alot_root = posix.realpath(posix.join(script_dir, "..")) or posix.abspath(posix.join(script_dir, ".."))
    
    if not bud_root then
        bud_root = M.auto_detect_bud(prefix)
    end
    
    if dry_run then
        print("DRY RUN - no changes will be made")
    end
    
    local new_version = M.sync_with_bud(alot_root, bud_root, bump_type, summary, dry_run)
    
    if dry_run then
        return 0
    end
    
    -- Collect files to commit
    local files = { "knowledge/version", "ROADMAP.md" }
    if bud_root then
        -- Also commit tam-bud's version and ROADMAP
        -- We'd need to add them from the bud_root perspective
    end
    
    M.commit_changes(alot_root, files, summary, new_version)
    
    if push then
        M.push_changes(alot_root)
        if bud_root then
            M.push_changes(bud_root)
        end
    end
    
    print("Update complete. Version: " .. new_version)
    return 0
end

if debug.getinfo(3) == nil then
    local ok, err = pcall(M.main)
    if not ok then
        io.stderr:write("update: " .. tostring(err) .. "\n")
        os.exit(1)
    end
end

return M