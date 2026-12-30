#!/usr/bin/env lua5.5
-- update.lua: Single-command corpus version bump and commit for tam-alot.
-- Reads sibling tam-bud/knowledge/version read-only (if present) to compute
-- the merged version, then updates and commits only inside tam-alot.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local cli = require("tam.cli")
local proc = require("tam.proc")
local version_sync = require("version_sync")

local M = {}

local USAGE = [[
Usage: update.lua [options]

Bump and commit tam-alot corpus changes. Reads tam-bud/knowledge/version
read-only when a sibling checkout is present, and modifies only tam-alot.

Options:
  --dry-run        Preview version bump without modifying files or committing
  --minor          Bump minor version (default: patch)
  --major          Bump major version (default: patch)
  --summary TEXT   Commit subject and ROADMAP.md milestone summary
  --bud PATH       Path to sibling tam-bud checkout (read-only)
  --push           Push tam-alot dev branch to origin/dev after committing
  --no-push        Do not push (default)
  -h, --help       Show this help message
]]

function M.auto_detect_bud()
    local cand = posix.join(script_dir, "..", "..", "tam-bud")
    local abs = posix.realpath(cand) or posix.abspath(cand)
    if posix.is_dir(posix.join(abs, "knowledge")) then
        return abs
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
        error("git " .. table.concat({ ... }, " ") .. " failed: " .. detail, 0)
    end
    return res
end

function M.read_corpus_changes(root)
    local res = proc.run({ "git", "-C", root, "status", "--porcelain", "--", "knowledge/" }, { capture = true })
    local changes = {}
    for line in (res.stdout or ""):gmatch("[^\n]+") do
        if #line >= 4 then
            changes[#changes + 1] = line:sub(4)
        end
    end
    return changes
end

function M.has_corpus_changes(root)
    return #M.read_corpus_changes(root) > 0
end

function M.sync_with_bud(alot_root, bud_root, bump_type, summary, dry_run)
    print("Syncing corpus version for tam-alot...")
    print("  tam-alot: " .. alot_root)
    print("  tam-bud:  " .. (bud_root and (bud_root .. " (read-only)") or "not found"))

    local has_alot_changes = M.has_corpus_changes(alot_root)
    local has_bud_changes = bud_root and M.has_corpus_changes(bud_root) or false

    print("  tam-alot has corpus changes: " .. (has_alot_changes and "yes" or "no"))
    print("  tam-bud has corpus changes:  " .. (has_bud_changes and "yes" or "no"))

    if dry_run then
        local alot_ver = version_sync.read_version(alot_root) or { 0, 0, 0 }
        local bud_ver = bud_root and version_sync.read_version(bud_root) or nil
        local merged = version_sync.max(alot_ver, bud_ver or { 0, 0, 0 })
        if has_alot_changes or has_bud_changes then
            if bump_type == "major" then
                merged = version_sync.bump_major(merged)
            elseif bump_type == "minor" then
                merged = version_sync.bump_minor(merged)
            else
                merged = version_sync.bump_patch(merged)
            end
        end
        print("DRY RUN: would sync tam-alot to version " .. version_sync.format(merged))
        return version_sync.format(merged)
    end

    local new_version = version_sync.sync_versions(
        alot_root, bud_root, has_alot_changes, has_bud_changes, bump_type, summary
    )
    print("Synced tam-alot version: " .. new_version)
    return new_version
end

function M.commit_changes(root, files, summary, new_version)
    local add_args = { "add", "--" }
    for i = 1, #files do add_args[#add_args + 1] = files[i] end
    M.run_git(root, table.unpack(add_args))

    local subject = (summary and summary ~= "") and summary or ("Corpus version " .. new_version)
    local body = "Bump corpus version to " .. new_version
    local commit_args = { "commit", "-m", subject, "-m", body, "--" }
    for i = 1, #files do commit_args[#commit_args + 1] = files[i] end
    M.run_git(root, table.unpack(commit_args))

    local sha = M.run_git(root, "rev-parse", "--short", "HEAD").stdout:match("%S+")
    print("Committed " .. sha .. ": " .. subject)
    return sha
end

function M.push_changes(root)
    local pending = proc.run({ "git", "-C", root, "log", "@{u}..", "--oneline" }, { capture = true })
    if pending.code == 0 and pending.stdout ~= "" then
        print("Commits to push:")
        io.stdout:write(pending.stdout)
    end
    local res = proc.run({ "git", "-C", root, "push", "origin", "dev" }, { capture = true })
    if res.code == 0 then
        print("Pushed to origin/dev")
    else
        io.stderr:write("Push failed: " .. ((res.stderr ~= "" and res.stderr) or res.stdout) .. "\n")
    end
end

function M.main(argv)
    local opts = cli.parse(argv or arg, {
        flags = { ["dry-run"] = true, push = true, ["no-push"] = true, minor = true, major = true, help = true },
        options = { bud = true, prefix = true, summary = true },
        shorts = { h = "help" },
    })

    if opts.help then
        io.stdout:write(USAGE)
        return 0
    end

    local dry_run = opts["dry-run"] or false
    local push = opts.push and not opts["no-push"]
    local bud_root = opts.bud and (posix.realpath(opts.bud) or posix.abspath(opts.bud)) or M.auto_detect_bud()
    local bump_type = opts.major and "major" or (opts.minor and "minor" or "patch")
    local summary = opts.summary
    local alot_root = posix.realpath(posix.join(script_dir, "..")) or posix.abspath(posix.join(script_dir, ".."))

    if dry_run then
        print("DRY RUN - no changes will be made")
    end

    local corpus_changes = M.read_corpus_changes(alot_root)
    local new_version = M.sync_with_bud(alot_root, bud_root, bump_type, summary, dry_run)

    if dry_run then
        return 0
    end

    local files = {}
    local seen = {}
    local function add_file(p)
        if not seen[p] then
            seen[p] = true
            files[#files + 1] = p
        end
    end
    for i = 1, #corpus_changes do add_file(corpus_changes[i]) end
    add_file("knowledge/version")
    if posix.is_file(posix.join(alot_root, "VERSION")) then
        add_file("VERSION")
    end
    add_file("ROADMAP.md")

    M.commit_changes(alot_root, files, summary, new_version)

    if push then
        M.push_changes(alot_root)
    end

    print("Update complete. Version: " .. new_version)
    return 0
end

if debug.getinfo(3) == nil then
    local ok, err = pcall(M.main, arg)
    if not ok then
        io.stderr:write("update: " .. tostring(err) .. "\n")
        os.exit(1)
    end
    os.exit(err or 0)
end

return M
