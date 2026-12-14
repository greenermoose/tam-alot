#!/usr/bin/env luajit
-- check-repo.lua: Repository consistency checks for tam-alot.
-- Validates VERSION, knowledge/version, ROADMAP.md sync, knowledge/ layout,
-- and that the guidance docs name only make targets and files that exist.
-- With --bud it also warns (without failing) when the vendored linter is
-- behind tam-bud.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local cli = require("tam.cli")
local version_sync = require("version_sync")
local doc_refs = require("doc_refs")

local M = {}

local USAGE = [[
Usage: check-repo.lua [--root PATH] [--bud PATH] [-h|--help]

Validate tam-alot version sync (VERSION, knowledge/version, ROADMAP.md),
required knowledge/ directory structure, and references in AGENTS.md,
README, ROADMAP.md and docs/. With --bud, also check references to tam-bud
and warn when the vendored linter is behind that checkout.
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

function M.validate_doc_refs(root, bud)
    local findings = doc_refs.check(root, bud)
    if #findings > 0 then
        M.fail("references to nothing in the guidance docs:\n  "
            .. table.concat(findings, "\n  "))
    end
    print("Doc references: OK" .. (bud and "" or " (tam-bud references not checked)"))
end

-- A neighbour's tam-bud commit must not block an author, so this only warns.
function M.warn_lint_freshness(bud)
    if not bud then return end
    local ok, sync = pcall(require, "lint.sync")
    if not ok then
        print("Lint copy: WARNING cannot load tools/lint/sync.lua: " .. tostring(sync))
        return
    end
    local gen_ok, want = pcall(sync.generate, bud)
    if not gen_ok then
        print("Lint copy: WARNING cannot read tam-bud rules: " .. tostring(want))
        return
    end
    local stale = sync.compare(want)
    if #stale == 0 then
        print("Lint copy: current with tam-bud")
    else
        for _, line in ipairs(stale) do print("Lint copy: WARNING " .. line) end
        print("Lint copy: WARNING run make lint-sync")
    end
end

function M.check(root, bud)
    print("Checking repository: " .. root)
    M.validate_versions(root)
    M.validate_roadmap_sync(root)
    M.validate_knowledge_structure(root)
    M.validate_doc_refs(root, bud)
    M.warn_lint_freshness(bud)
    print("\nAll checks passed.")
    return 0
end

function M.main(argv)
    local opts = cli.parse(argv or arg, {
        flags = { help = true },
        options = { root = true, bud = true },
        shorts = { h = "help" },
    })
    if opts.help then
        io.stdout:write(USAGE)
        return 0
    end
    local root = opts.root
        and (posix.realpath(opts.root) or posix.abspath(opts.root))
        or (posix.realpath(script_dir .. "/..") or posix.abspath(script_dir .. "/.."))
    local bud = opts.bud and posix.realpath(opts.bud) or nil
    return M.check(root, bud)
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
