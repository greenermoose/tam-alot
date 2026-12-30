#!/usr/bin/env lua5.5
-- see.lua: Put edited Guide pages where `tam` reads them, without a build.
--
-- Usage: lua tools/see.lua --dest DIR [--bud DIR] [--only PAGE]...
--
-- `tam` opens a page's HTML straight from the installed Guide, so an edit is
-- visible as soon as its file is copied there. This copies each page whose
-- text differs from the installed copy, from this checkout and the sibling
-- tam-bud, and lints only those pages. Findings are warnings here;
-- `make corpus-check` is still the gate before a commit.
--
-- The indexes behind search, topic lists and revision stamps are not
-- rebuilt. A new, deleted or retitled page is reported as needing
-- `make install-corpus-dev`. Until that runs, the installed build id ends in
-- "-edited", so `tam --version` shows that the Guide is a mixture.
--
-- Exit 0 when the pages are in place, 1 when nothing could be copied.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local proc = require("tam.proc")
local cli = require("tam.cli")

local M = {}

M.EDITED = "-edited"
M.FULL_INSTALL = "make install-corpus-dev"
M.LIST_LIMIT = 20

local function trim(s) return (s or ""):match("^%s*(.-)%s*$") end

local function fail(fmt, ...) error("see: " .. string.format(fmt, ...), 0) end

-- The assembler writes these from the glossary entries, so the checkout's
-- copy is never what the installed Guide holds.
function M.is_generated(rel)
    return rel == "glossary/index.html" or rel:match("^glossary/[^/]+/index%.html$") ~= nil
end

local function is_page(rel)
    return rel:sub(-5) == ".html" and not M.is_generated(rel)
end

-- Page path -> source file, over every knowledge/ root.
function M.source_pages(roots)
    local pages = {}
    for i = 1, #roots do
        for _, f in ipairs(posix.walk_files(posix.join(roots[i], "knowledge"))) do
            if is_page(f.rel) and not pages[f.rel] then
                f.root = roots[i]
                pages[f.rel] = f
            end
        end
    end
    return pages
end

-- The title and <meta> lines: what the indexes and lists are built from.
function M.head_fields(text)
    local out = { text:match("<title>(.-)</title>") or "" }
    for tag in text:gmatch("<meta%s[^>]*>") do out[#out + 1] = tag end
    return table.concat(out, "\n")
end

-- Pages with uncommitted changes in a checkout, as a set of page paths.
-- nil when git cannot say, for example in an unpacked archive.
function M.uncommitted(root)
    if not posix.exists(posix.join(root, ".git")) or not posix.which("git") then return nil end
    local res = proc.run({
        "git", "--no-optional-locks", "-C", root, "status", "--porcelain=v1", "-z",
        "--no-renames", "--untracked-files=all", "--", "knowledge",
    }, { capture = true, inherit_env = true })
    if res.code ~= 0 then return nil end
    local set = {}
    for entry in (res.stdout or ""):gmatch("[^%z]+") do
        local rel = entry:sub(4):match("^knowledge/(.+)$")
        if rel then set[rel] = true end
    end
    return set
end

local function newer(a, b)
    if a.mtime_sec ~= b.mtime_sec then return a.mtime_sec > b.mtime_sec end
    return a.mtime_nsec > b.mtime_nsec
end

-- What would change. `only` is a list of page paths, or nil for all.
-- Without tam-bud, the installed pages may have had their Volume 0 links
-- stripped, so a difference counts only when the source is newer than the
-- last full install.
function M.plan(roots, dest, only, has_bud)
    local pages = M.source_pages(roots)
    local rels = {}
    if only and #only > 0 then
        for i = 1, #only do
            local rel = only[i]:gsub("^%./", ""):gsub("^knowledge/", "")
            if rel:sub(1, 5) == "tldr/" then
                fail("%s: tldr pages need no copy; run\n  TAM_TLDR_DIR=knowledge/tldr tam tldr <command>", rel)
            elseif M.is_generated(rel) then
                fail("%s is generated from the glossary entries; run %s", rel, M.FULL_INSTALL)
            elseif not pages[rel] then
                fail("%s: no such page in %s", rel, table.concat(roots, " or "))
            end
            rels[#rels + 1] = rel
        end
    else
        for rel in pairs(pages) do rels[#rels + 1] = rel end
    end
    table.sort(rels)

    local indexed = not has_bud and posix.stat(posix.join(dest, "index.tsv")) or nil
    local plan = { copy = {}, deleted = {}, pages = pages }
    for i = 1, #rels do
        local rel = rels[i]
        local src = pages[rel]
        local text = assert(posix.read_file(src.path))
        local old = posix.read_file(posix.join(dest, rel))
        if old ~= text and ((only and #only > 0) or not indexed or newer(src.stat, indexed)) then
            plan.copy[#plan.copy + 1] = {
                rel = rel, text = text, root = src.root, new = old == nil,
                retitled = old ~= nil and M.head_fields(old) ~= M.head_fields(text),
            }
        end
    end
    -- One volume alone cannot tell a deleted page from the other volume's.
    if has_bud and not (only and #only > 0) then
        for _, f in ipairs(posix.walk_files(dest)) do
            if is_page(f.rel) and f.rel:sub(1, 10) ~= "templates/" and not pages[f.rel] then
                plan.deleted[#plan.deleted + 1] = f.rel
            end
        end
        table.sort(plan.deleted)
    end
    return plan
end

function M.apply(plan, dest)
    for i = 1, #plan.copy do
        local item = plan.copy[i]
        local ok, err = posix.atomic_write(posix.join(dest, item.rel), item.text, nil, { fsync = false })
        if not ok then fail("cannot write %s: %s", posix.join(dest, item.rel), tostring(err)) end
    end
    if #plan.copy == 0 then return end
    local id_path = posix.join(dest, ".build_id")
    local id = trim(posix.read_file(id_path))
    if id:sub(-#M.EDITED) ~= M.EDITED then
        local ok, err = posix.atomic_write(id_path, id .. M.EDITED .. "\n", nil, { fsync = false })
        if not ok then fail("cannot write %s: %s", id_path, tostring(err)) end
    end
end

-- Findings for the copied pages, as printable lines. Never raises: a broken
-- rule set must not keep a page from being seen.
function M.lint(plan, dest)
    local lines = {}
    if #plan.copy == 0 then return lines end
    local ok, err = pcall(function()
        local lint = require("lint")
        local rules = lint.load_rules(nil)
        local available = {}
        for rel in pairs(plan.pages) do available[rel] = true end
        for _, f in ipairs(posix.walk_files(dest)) do available[f.rel] = true end
        for i = 1, #plan.copy do
            local item = plan.copy[i]
            for _, f in ipairs(lint.engine().check_page("knowledge/" .. item.rel, item.text, rules, available)) do
                lines[#lines + 1] = string.format("%s:%d: %s: %s", f[1], f[2], f[3], f[4])
            end
        end
    end)
    if not ok then lines[#lines + 1] = "lint did not run: " .. tostring(err) end
    return lines
end

-- True when `tam`, run plainly, reads the Guide at dest; nil when unknown.
function M.reader_uses(dest)
    local tam = posix.which("tam")
    local id = trim(posix.read_file(posix.join(dest, ".build_id")))
    if not tam or id == "" then return nil end
    local res = proc.run({ tam, "--version" }, { capture = true, inherit_env = true })
    if res.code ~= 0 then return nil end
    return (res.stdout or ""):find(id, 1, true) ~= nil
end

local function print_list(items, format_item)
    for i = 1, math.min(#items, M.LIST_LIMIT) do print("  " .. format_item(items[i])) end
    if #items > M.LIST_LIMIT then print(string.format("  ... and %d more", #items - M.LIST_LIMIT)) end
end

-- Split copied pages by whether git holds them: uncommitted, committed, and
-- unknown where git cannot say.
function M.group(copied)
    local groups, status = { uncommitted = {}, committed = {}, unknown = {} }, {}
    for i = 1, #copied do
        local item = copied[i]
        if status[item.root] == nil then status[item.root] = M.uncommitted(item.root) or false end
        local set = status[item.root]
        local name = not set and "unknown" or (set[item.rel] and "uncommitted" or "committed")
        groups[name][#groups[name] + 1] = item
    end
    return groups
end

local function print_pages(heading, items)
    if #items == 0 then return end
    print(heading)
    print_list(items, function(item) return "tam show " .. item.rel:sub(1, -6) end)
end

function M.main(argv)
    local start = posix.monotonic()
    local opts = cli.parse(argv, {
        options = { dest = true, bud = true, root = true },
        multi = { only = true },
    })
    local root = opts.root or posix.realpath(script_dir .. "/..") or posix.abspath(script_dir .. "/..")
    local dest = opts.dest
    if not dest or dest == "" then fail("--dest is required") end
    local resolved = posix.realpath(dest) or posix.abspath(dest)
    if resolved == "/usr/local" or resolved:sub(1, 11) == "/usr/local/" then
        fail("refusing to write under /usr/local")
    end
    if not posix.is_file(posix.join(dest, "index.html")) or not posix.is_file(posix.join(dest, "index.tsv")) then
        fail("no installed Guide at %s; run %s once first", dest, M.FULL_INSTALL)
    end

    local roots = { root }
    local has_bud = opts.bud ~= nil and opts.bud ~= ""
    if has_bud then
        if not posix.is_dir(posix.join(opts.bud, "knowledge")) then
            fail("--bud has no knowledge/ folder: %s", opts.bud)
        end
        roots[2] = opts.bud
    end

    local plan = M.plan(roots, dest, opts.only, has_bud)
    M.apply(plan, dest)

    local stale = {}
    for i = 1, #plan.copy do
        local item = plan.copy[i]
        if item.new then stale[#stale + 1] = item.rel .. " is new" end
        if item.retitled then stale[#stale + 1] = item.rel .. " has a changed title or <meta> line" end
    end
    for i = 1, #plan.deleted do stale[#stale + 1] = plan.deleted[i] .. " is deleted here but still installed" end

    if #plan.copy == 0 then
        print("The installed Guide already has every page as it is here.")
    else
        print(string.format("%d page(s) ready to see (%.2fs):", #plan.copy, posix.monotonic() - start))
        local groups = M.group(plan.copy)
        print_pages("Edited, not committed yet:", groups.uncommitted)
        print_pages("Already committed; the installed copy was different:", groups.committed)
        print_pages("Different from the installed copy:", groups.unknown)
    end

    local findings = M.lint(plan, dest)
    if #findings > 0 then
        print("Warnings from the linter:")
        print_list(findings, function(line) return line end)
    end
    if #stale > 0 then
        print("Search and topic lists are out of date; run " .. M.FULL_INSTALL .. " to refresh them:")
        print_list(stale, function(line) return line end)
    end
    if M.reader_uses(dest) == false then
        print("Note: tam reads a different Guide. To read this one:")
        print(string.format("  export TAM_KNOWLEDGE_DIR=%s", proc.shell_quote(dest)))
    end
    return 0
end

if debug.getinfo(3) == nil and arg and arg[0] and arg[0]:match("[^/]+$") == "see.lua" then
    local argv = {}
    for i = 1, #arg do argv[i] = arg[i] end
    local ok, rc = pcall(M.main, argv)
    if not ok then
        io.stderr:write(tostring(rc) .. "\n")
        os.exit(1)
    end
    os.exit(rc)
end

return M
