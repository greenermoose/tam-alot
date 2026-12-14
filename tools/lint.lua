#!/usr/bin/env luajit
-- lint.lua: tam-alot's corpus linter.
--
-- Usage: luajit tools/lint.lua [--root DIR] [--review] [PAGE ...]
--
-- Checks tam-alot's pages with the same rules as tam-bud, without needing a
-- tam-bud or libtam checkout. The rule engine is a verbatim copy of tam-bud's
-- lint-corpus.lua in tools/vendor/lint-corpus/. The rule data that engine
-- would derive from tam-bud and libtam sources (HTML entities, tam
-- subcommands and install verbs, the glossary-title allowlist and the
-- first-mention terms) is a generated snapshot in tools/lint/rules.json.
-- Refresh both with `make lint-sync`; `make lint-sync-check` says whether
-- they match the sibling tam-bud checkout.
--
-- Prints one finding per line, "knowledge/<page>:<line>: <RULE>: <message>".
-- Exit 0 when clean, 1 with findings, 2 when the rules cannot be loaded.
-- tools/corpus_pipeline.lua loads this file as its linter module.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local json = require("tam.json")

local M = {}

M.VENDOR = posix.join(script_dir, "vendor", "lint-corpus", "lint-corpus.lua")
M.RULES = posix.join(script_dir, "lint", "rules.json")
M.SCHEMA = 1

-- Rule fields that the engine holds as sets ({ name = true }). The snapshot
-- stores them as sorted arrays. first_mentions is a term -> page map.
M.SET_FIELDS = { "entities", "subcommands", "verbs", "stubs", "title_allowlist" }

local engine
function M.engine()
    if not engine then
        -- The vendored file runs its own main only when arg[0] ends in
        -- lint-corpus.lua; this wrapper's name keeps that from firing.
        engine = dofile(M.VENDOR)
    end
    return engine
end

local function sorted_keys(set)
    local out = {}
    for k in pairs(set or {}) do out[#out + 1] = k end
    table.sort(out)
    return json.array(out)
end

-- Turn the engine's rules table into plain data for rules.json.
function M.to_data(rules)
    local data = { schema = M.SCHEMA, rules = {} }
    for _, field in ipairs(M.SET_FIELDS) do
        data.rules[field] = sorted_keys(rules[field])
    end
    local fm = {}
    for term, page in pairs(rules.first_mentions or {}) do fm[term] = page end
    data.rules.first_mentions = fm
    local fmx = {}
    for term, page in pairs(rules.first_mentions_extended or {}) do fmx[term] = page end
    data.rules.first_mentions_extended = fmx
    return data
end

-- Canonical text of a snapshot: stable key order, one item per line.
function M.encode(data)
    return json.encode(data, { sort_keys = true, indent = 1 }) .. "\n"
end

-- Turn rules.json data back into the engine's rules table.
function M.from_data(data)
    if type(data) ~= "table" or data.schema ~= M.SCHEMA or type(data.rules) ~= "table" then
        error("tools/lint/rules.json: unknown format; run make lint-sync", 0)
    end
    local rules = {}
    for _, field in ipairs(M.SET_FIELDS) do
        local set = {}
        for _, name in ipairs(data.rules[field] or {}) do set[name] = true end
        rules[field] = set
    end
    if next(rules.entities) == nil or next(rules.subcommands) == nil or next(rules.verbs) == nil then
        error("tools/lint/rules.json: empty rule set; run make lint-sync", 0)
    end
    local fm = {}
    for term, page in pairs(data.rules.first_mentions or {}) do fm[term] = page end
    rules.first_mentions = fm
    local fmx = {}
    for term, page in pairs(data.rules.first_mentions_extended or {}) do fmx[term] = page end
    rules.first_mentions_extended = fmx
    local files = {}
    for term in pairs(fm) do files[term] = "tools/first-mention-terms.tsv" end
    for term in pairs(fmx) do
        if files[term] == nil then files[term] = "tools/first-mention-terms-extended.tsv" end
    end
    rules.first_mention_file = files
    return rules
end

-- The pipeline keys its cache on this text, so a rules change relints.
function M.entity_source(_root)
    local text = posix.read_file(M.RULES)
    if not text then
        error("tools/lint/rules.json: missing; run make lint-sync", 0)
    end
    return text
end

function M.load_rules(root, source)
    local rules = M.from_data(json.decode(source or M.entity_source(root)))
    -- In a projected standalone Volume 1 build (synthesized knowledge/index.html
    -- alongside volume0-pages.tsv), assemble-corpus.lua strips links to Volume 0
    -- targets. Skip first-mention rules whose target page lives in Volume 0;
    -- raw `make lint` and combined builds still check every rule.
    if root
        and posix.is_file(posix.join(root, "knowledge", "index.html"))
        and posix.is_file(posix.join(root, "knowledge", "volume0-pages.tsv"))
        and not posix.is_file(posix.join(root, "knowledge", "volume1-pages.tsv"))
    then
        local filtered = {}
        for term, page in pairs(rules.first_mentions or {}) do
            if posix.is_file(posix.join(root, "knowledge", page)) then
                filtered[term] = page
            end
        end
        rules.first_mentions = filtered
        local filteredx = {}
        for term, page in pairs(rules.first_mentions_extended or {}) do
            if posix.is_file(posix.join(root, "knowledge", page)) then
                filteredx[term] = page
            end
        end
        rules.first_mentions_extended = filteredx
    end
    return rules
end

function M.check_page(rel, text, rules)
    return M.engine().check_page(rel, text, rules)
end

local function has_root(argv)
    for i = 1, #argv do
        if argv[i] == "--root" or argv[i]:match("^%-%-root=") then return true end
    end
    return false
end

function M.main(argv)
    argv = argv or {}
    local args = {}
    if not has_root(argv) then
        args[1] = "--root"
        args[2] = posix.realpath(script_dir .. "/..") or posix.abspath(script_dir .. "/..")
    end
    for i = 1, #argv do args[#args + 1] = argv[i] end

    local e = M.engine()
    local original = e.load_rules
    e.load_rules = function(root) return M.load_rules(root) end
    local ok, rc = pcall(e.main, args)
    e.load_rules = original
    if not ok then
        io.stderr:write("lint: " .. tostring(rc) .. "\n")
        return 2
    end
    return rc
end

if debug.getinfo(3) == nil then
    local argv = {}
    for i = 1, #(arg or {}) do argv[i] = arg[i] end
    os.exit(M.main(argv))
end

return M
