#!/usr/bin/env luajit
-- check-repo.lua: Repository consistency checks for tam-alot.
-- Validates VERSION, knowledge/version, ROADMAP.md sync, and knowledge/ layout.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;" .. package.path

local posix = require("posix")
local cli = require("cli")
local version_sync = require("version_sync")

local M = {}

local USAGE = [[
Usage: check-repo.lua [--root PATH] [-h|--help]

Validate tam-alot version sync (VERSION, knowledge/version, ROADMAP.md)
and required knowledge/ directory structure.
]]

function M.fail(msg)
    error("check-repo: " .. msg, 0)
end

function M.validate_versions(root)
    local ver = version_sync.read_version(root)
    if not ver then
        M.fail("knowledge/version: missing or invalid format (expected X.Y.Z)")
    end
    local ver_str = version_sync.format(ver)
    print("knowledge/version: " .. ver_str .. " OK")

    local root_ver = version_sync.read_root_version(root)
    if not root_ver then
        M.fail("VERSION: missing or invalid format (expected X.Y.Z)")
    end
    local root_ver_str = version_sync.format(root_ver)
    if root_ver_str ~= ver_str then
        M.fail(string.format("VERSION (%s) does not match knowledge/version (%s)", root_ver_str, ver_str))
    end
    print("VERSION: " .. root_ver_str .. " matches knowledge/version OK")
    return ver
end

function M.validate_roadmap_sync(root)
    local ok, err = version_sync.validate_roadmap_sync(root)
    if not ok then
        M.fail(err)
    end
    print("ROADMAP.md: sync validation OK")
end

function M.validate_knowledge_structure(root)
    local knowledge = posix.join(root, "knowledge")
    if not posix.is_dir(knowledge) then
        M.fail("knowledge/ directory missing")
    end

    local required = { "glossary", "paths" }
    for _, req in ipairs(required) do
        if not posix.exists(posix.join(knowledge, req)) then
            M.fail("knowledge/" .. req .. ": missing")
        end
    end
    print("Knowledge structure: OK")
end

function M.check(root)
    print("Checking repository: " .. root)
    M.validate_versions(root)
    M.validate_roadmap_sync(root)
    M.validate_knowledge_structure(root)
    print("\nAll checks passed.")
    return 0
end

function M.main(argv)
    local opts = cli.parse(argv or arg, {
        flags = { help = true },
        options = { root = true },
        shorts = { h = "help" },
    })
    if opts.help then
        io.stdout:write(USAGE)
        return 0
    end
    local root = opts.root
        and (posix.realpath(opts.root) or posix.abspath(opts.root))
        or (posix.realpath(script_dir .. "/..") or posix.abspath(script_dir .. "/.."))
    return M.check(root)
end

if debug.getinfo(3) == nil then
    local ok, res = pcall(M.main, arg)
    if not ok then
        io.stderr:write(tostring(res) .. "\n")
        os.exit(1)
    end
    os.exit(res or 0)
end

return M
