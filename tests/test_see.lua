#!/usr/bin/env lua5.5
-- test_see.lua: Unit tests for tools/see.lua (make see).

local script_source = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or "."
local script_dir = script_source:match("^(.*)/[^/]+$") or "."
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/../tools/?.lua;" .. script_dir .. "/../tools/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local proc = require("tam.proc")
local vendor = script_dir .. "/vendor"
package.path = vendor .. "/?/init.lua;" .. vendor .. "/?.lua;" .. package.path
local T = require("tam_test")
local see = require("see")

local S = T.suite("test_see")

local function page(title, body)
    return "<!DOCTYPE html>\n<html><head>\n<title>" .. title .. "</title>\n"
        .. '<meta name="topic" content="' .. title:lower() .. '">\n'
        .. "</head><body>\n<p>" .. body .. "</p>\n</body></html>\n"
end

local function put(base, rel, text)
    local path = posix.join(base, rel)
    assert(posix.makedirs(posix.dirname(path)))
    assert(posix.write_file(path, text))
    return path
end

-- Two volumes and an installed Guide that matches them, with a generated
-- glossary index that differs from the checkout's copy as it does for real.
local function fixture(base)
    local f = { alot = posix.join(base, "alot"), bud = posix.join(base, "bud"), dest = posix.join(base, "guide") }
    local both = { ["desktop/a.html"] = page("A", "one"), ["desktop/b.html"] = page("B", "two") }
    for rel, text in pairs(both) do
        put(f.alot, "knowledge/" .. rel, text)
        put(f.dest, rel, text)
    end
    put(f.bud, "knowledge/index.html", page("Guide", "home"))
    put(f.dest, "index.html", page("Guide", "home"))
    put(f.alot, "knowledge/glossary/a/index.html", page("Terms", "source copy"))
    put(f.dest, "glossary/a/index.html", page("Terms", "generated copy"))
    put(f.dest, "templates/search.html", "template")
    put(f.dest, "index.tsv", "index\n")
    put(f.dest, ".build_id", "abc123\n")
    return f
end

local function rels(plan)
    local out = {}
    for i = 1, #plan.copy do out[i] = plan.copy[i].rel end
    return out
end

-- Run main with print captured; returns status or error text, and output.
local function run(argv)
    local lines, original = {}, print
    print = function(s) lines[#lines + 1] = tostring(s) end
    local ok, rc = pcall(see.main, argv)
    print = original
    return ok, rc, table.concat(lines, "\n")
end

local function args(f, ...)
    return { "--root", f.alot, "--bud", f.bud, "--dest", f.dest, ... }
end

S.test("nothing changed: nothing copied and the build id is untouched", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        local ok, rc, out = run(args(f))
        T.ok(ok, rc)
        T.eq(rc, 0)
        T.contains(out, "already has every page")
        T.eq(posix.read_file(posix.join(f.dest, ".build_id")), "abc123\n")
        T.contains(posix.read_file(posix.join(f.dest, "glossary/a/index.html")), "generated copy")
    end)
end)

S.test("a body edit is copied and marks the build id once", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        put(f.alot, "knowledge/desktop/a.html", page("A", "edited"))
        local ok, rc, out = run(args(f))
        T.ok(ok, rc)
        T.contains(out, "tam show desktop/a")
        T.not_contains(out, "out of date")
        T.contains(posix.read_file(posix.join(f.dest, "desktop/a.html")), "edited")
        T.eq(posix.read_file(posix.join(f.dest, ".build_id")), "abc123-edited\n")
        put(f.alot, "knowledge/desktop/a.html", page("A", "again"))
        run(args(f))
        T.eq(posix.read_file(posix.join(f.dest, ".build_id")), "abc123-edited\n")
    end)
end)

S.test("an edit in tam-bud is copied too", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        put(f.bud, "knowledge/index.html", page("Guide", "new home"))
        run(args(f))
        T.contains(posix.read_file(posix.join(f.dest, "index.html")), "new home")
    end)
end)

S.test("new and retitled pages are copied and reported as needing the indexes", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        put(f.alot, "knowledge/desktop/new/c.html", page("C", "three"))
        put(f.alot, "knowledge/desktop/b.html", page("Bee", "two"))
        local ok, rc, out = run(args(f))
        T.ok(ok, rc)
        T.contains(out, "make install-corpus-dev")
        T.contains(out, "desktop/new/c.html is new")
        T.contains(out, "desktop/b.html has a changed title")
        T.ok(posix.is_file(posix.join(f.dest, "desktop/new/c.html")))
    end)
end)

S.test("a deleted page is reported and left installed", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        assert(posix.unlink(posix.join(f.alot, "knowledge/desktop/b.html")))
        local ok, rc, out = run(args(f))
        T.ok(ok, rc)
        T.contains(out, "desktop/b.html is deleted here but still installed")
        T.not_contains(out, "templates/search.html")
        T.ok(posix.is_file(posix.join(f.dest, "desktop/b.html")))
    end)
end)

S.test("--only leaves other edits alone, with or without knowledge/", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        put(f.alot, "knowledge/desktop/a.html", page("A", "mine"))
        put(f.alot, "knowledge/desktop/b.html", page("B", "theirs"))
        local ok, rc = run(args(f, "--only", "knowledge/desktop/a.html"))
        T.ok(ok, rc)
        T.contains(posix.read_file(posix.join(f.dest, "desktop/a.html")), "mine")
        T.not_contains(posix.read_file(posix.join(f.dest, "desktop/b.html")), "theirs")
        T.eq(rels(see.plan({ f.alot, f.bud }, f.dest, { "desktop/b.html" }, true)), { "desktop/b.html" })
    end)
end)

S.test("--only refuses unknown, generated and tldr pages without copying", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        put(f.alot, "knowledge/desktop/a.html", page("A", "edited"))
        for name, want in pairs({
            ["desktop/zzz.html"] = "no such page",
            ["../../etc/passwd"] = "no such page",
            ["glossary/a/index.html"] = "generated",
            ["tldr/pages/common/ls.md"] = "TAM_TLDR_DIR",
        }) do
            local ok, err = run(args(f, "--only", "desktop/a.html", "--only", name))
            T.is_false(ok, name)
            T.contains(tostring(err), want)
        end
        T.not_contains(posix.read_file(posix.join(f.dest, "desktop/a.html")), "edited")
    end)
end)

S.test("without tam-bud, only pages newer than the last full install count", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        -- An installed standalone page has its Volume 0 links stripped.
        put(f.dest, "desktop/b.html", page("B", "links stripped"))
        local src = posix.join(f.alot, "knowledge/desktop/")
        T.eq(os.execute("touch -d 2001-01-01 '" .. src .. "a.html' '" .. src .. "b.html'") and true, true)
        put(f.alot, "knowledge/desktop/a.html", page("A", "edited"))
        T.eq(os.execute("touch -d 2002-01-01 '" .. posix.join(f.dest, "index.tsv") .. "'") and true, true)
        local plan = see.plan({ f.alot }, f.dest, nil, false)
        T.eq(rels(plan), { "desktop/a.html" })
        T.eq(plan.deleted, {})
    end)
end)

S.test("uncommitted edits are listed apart from committed pages", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        local function git(...)
            local res = proc.run({ "git", "-C", f.alot, "-c", "user.name=t", "-c", "user.email=t@example.invalid",
                "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null", ... }, { capture = true, inherit_env = true })
            T.eq(res.code, 0, res.stderr)
        end
        put(f.alot, "knowledge/desktop/b.html", page("B", "committed later"))
        git("init", "-q")
        git("add", "knowledge")
        git("commit", "-q", "-m", "pages")
        put(f.alot, "knowledge/desktop/a.html", page("A", "edited"))
        put(f.alot, "knowledge/desktop/new/c.html", page("C", "untracked"))
        put(f.bud, "knowledge/index.html", page("Guide", "no git here"))
        local ok, rc, out = run(args(f))
        T.ok(ok, rc)
        T.contains(out, "Edited, not committed yet:\n  tam show desktop/a\n  tam show desktop/new/c\n"
            .. "Already committed; the installed copy was different:\n  tam show desktop/b\n"
            .. "Different from the installed copy:\n  tam show index")
    end)
end)

S.test("no installed Guide: says how to make one and writes nothing", function()
    T.with_tempdir(function(base)
        local f = fixture(base)
        local empty = posix.join(base, "empty")
        local ok, err = run({ "--root", f.alot, "--bud", f.bud, "--dest", empty })
        T.is_false(ok)
        T.contains(tostring(err), "make install-corpus-dev")
        T.is_false(posix.exists(empty))
        ok, err = run({ "--root", f.alot, "--dest", "/usr/local/share/doc/tamlinux/knowledge" })
        T.is_false(ok)
        T.contains(tostring(err), "/usr/local")
    end)
end)

if debug.getinfo(3) == nil then
    local ok = S.run({ verbose = true })
    os.exit(ok and 0 or 1)
end

return S
