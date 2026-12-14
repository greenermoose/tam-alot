#!/usr/bin/env luajit
-- lint/sync.lua: refresh or check tam-alot's copy of the corpus linter.
--
-- Usage: luajit tools/lint/sync.lua [--check] --bud DIR
--
-- Copies tam-bud's tools/lint-corpus.lua verbatim into
-- tools/vendor/lint-corpus/ and regenerates tools/lint/rules.json by running
-- that engine's own load_rules on the tam-bud checkout (which reads the
-- pinned libtam entity table through tam-bud's source-build.json). The
-- extraction logic is never copied, so the snapshot matches what tam-bud's
-- linter would use. tools/vendor/lint-corpus/REVISION records the sources.
--
-- --check changes nothing: it exits 0 when both files match tam-bud, 1 when
-- either is behind, and 2 when tam-bud or libtam cannot be read.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local tools_dir = script_dir:match("^(.*)/[^/]+$") or ".."
local home = os.getenv("HOME") or ""
package.path = tools_dir .. "/?.lua;" .. tools_dir .. "/lib/?.lua;"
    .. tools_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local proc = require("tam.proc")
local cli = require("tam.cli")
local lint = require("lint")

local M = {}

M.REVISION = posix.join(posix.dirname(lint.VENDOR), "REVISION")

-- Sources in tam-bud whose content feeds the engine or its rules.
M.BUD_SOURCES = {
    "tools/lint-corpus.lua", "tools/glossary-title-allowlist.tsv",
    "tools/first-mention-terms.tsv", "tools/first-mention-terms-extended.tsv",
    "src/tam.c", "src/install.c", "source-build.json",
}

local function git(dir, ...)
    local res = proc.run({ "git", "-C", dir, ... }, { capture = true })
    if res.code ~= 0 then return nil end
    return (res.stdout or ""):gsub("%s+$", "")
end

-- What the vendored file and rules.json should contain for this tam-bud.
-- Returns { engine = text, rules = text, revision = text } or raises.
function M.generate(bud)
    local engine_path = posix.join(bud, "tools", "lint-corpus.lua")
    local engine_text = posix.read_file(engine_path)
    if not engine_text then
        error(engine_path .. ": cannot read (is --bud a tam-bud checkout?)", 0)
    end
    local engine = dofile(engine_path)
    local ok, rules = pcall(engine.load_rules, bud)
    if not ok then
        local msg = type(rules) == "table" and rules.message or tostring(rules)
        error("tam-bud rules: " .. msg, 0)
    end

    local head = git(bud, "rev-parse", "HEAD") or "unknown"
    local dirty = git(bud, "status", "--porcelain", "--", unpack(M.BUD_SOURCES))
    if dirty and dirty ~= "" then head = head .. " (with uncommitted changes)" end
    local manifest = posix.read_file(posix.join(bud, "source-build.json")) or ""
    local libtam = manifest:match('"libtam_revision"%s*:%s*"([0-9a-f]+)"') or "unknown"

    return {
        engine = engine_text,
        rules = lint.encode(lint.to_data(rules)),
        revision = table.concat({
            "Vendored from tam-bud by tools/lint/sync.lua (make lint-sync).",
            "Do not edit lint-corpus.lua here; change it in tam-bud and resync.",
            "",
            "tam-bud " .. head,
            "libtam  " .. libtam,
            "",
        }, "\n"),
    }
end

-- Returns a list of stale items (empty when current).
function M.compare(want)
    local stale = {}
    if posix.read_file(lint.VENDOR) ~= want.engine then
        stale[#stale + 1] = "tools/vendor/lint-corpus/lint-corpus.lua differs from tam-bud"
    end
    if posix.read_file(lint.RULES) ~= want.rules then
        stale[#stale + 1] = "tools/lint/rules.json differs from tam-bud's rules"
    end
    return stale
end

function M.write(want)
    assert(posix.makedirs(posix.dirname(lint.VENDOR)))
    assert(posix.makedirs(posix.dirname(lint.RULES)))
    assert(posix.atomic_write(lint.VENDOR, want.engine))
    assert(posix.atomic_write(lint.RULES, want.rules))
    assert(posix.atomic_write(M.REVISION, want.revision))
end

local USAGE = [[
Usage: luajit tools/lint/sync.lua [--check] --bud DIR

Refresh tam-alot's vendored corpus linter and rules snapshot from a tam-bud
checkout, or with --check only report whether they are current.
]]

function M.main(argv)
    local opts = cli.parse(argv or {}, {
        flags = { check = true, help = true },
        options = { bud = true },
        shorts = { h = "help" },
    })
    if opts.help then
        io.stdout:write(USAGE)
        return 0
    end
    local bud = opts.bud and posix.realpath(opts.bud)
    if not bud then
        io.stderr:write("lint-sync: no tam-bud checkout (pass --bud DIR or BUD=DIR)\n")
        return 2
    end
    local ok, want = pcall(M.generate, bud)
    if not ok then
        io.stderr:write("lint-sync: " .. tostring(want) .. "\n")
        return 2
    end
    local stale = M.compare(want)
    if opts.check then
        if #stale == 0 then
            print("lint-sync: current with " .. bud)
            return 0
        end
        for _, line in ipairs(stale) do print("lint-sync: " .. line) end
        print("lint-sync: run make lint-sync to refresh")
        return 1
    end
    M.write(want)
    if #stale == 0 then
        print("lint-sync: already current with " .. bud)
    else
        for _, line in ipairs(stale) do print("lint-sync: refreshed (" .. line .. ")") end
    end
    return 0
end

if debug.getinfo(3) == nil then
    local argv = {}
    for i = 1, #(arg or {}) do argv[i] = arg[i] end
    os.exit(M.main(argv))
end

return M
