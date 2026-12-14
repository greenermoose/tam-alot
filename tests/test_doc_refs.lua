#!/usr/bin/env luajit
-- test_doc_refs.lua: Unit tests for tools/doc_refs.lua (the doc drift check).

local script_source = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or "."
local script_dir = script_source:match("^(.*)/[^/]+$") or "."
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/../tools/?.lua;" .. script_dir .. "/../tools/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local vendor = script_dir .. "/vendor"
package.path = vendor .. "/?/init.lua;" .. vendor .. "/?.lua;" .. package.path
local T = require("tam_test")

local SCRIPT_PATH = posix.realpath(script_source) or posix.abspath(script_source)
local doc_refs = require("doc_refs")

local S = T.suite("test_doc_refs")

local function write(base, rel, text)
    local path = posix.join(base, rel)
    assert(posix.makedirs(posix.dirname(path)))
    assert(posix.write_file(path, text))
end

-- A tam-alot fixture with one Makefile target and one tool, plus a tam-bud
-- fixture with its own target and file.
local function fixture(base)
    local alot, bud = posix.join(base, "alot"), posix.join(base, "bud")
    write(alot, "Makefile", "LUAJIT ?= luajit\n.PHONY: lint\nlint:\n\t@true\n")
    write(alot, "tools/lint.lua", "")
    write(alot, "docs/other.md", "")
    write(bud, "Makefile", "corpus-and-test:\n\t@true\n")
    write(bud, "src/tam.c", "")
    return alot, bud
end

S.test("classify tells make commands, paths and placeholders apart", function()
    T.eq({ doc_refs.classify("make lint PAGES=x") }, { "make", "lint" })
    T.eq({ doc_refs.classify("tools/lint.lua:12") }, { "path", "tools/lint.lua" })
    T.eq({ doc_refs.classify("../tam-bud/src/tam.c") }, { "bud-path", "src/tam.c" })
    T.eq({ doc_refs.classify("AI_PROVENANCE.md") }, { "path", "AI_PROVENANCE.md" })
    T.eq({ doc_refs.classify("SUBJECT/index.html") }, {})
    T.eq({ doc_refs.classify("knowledge/<path>") }, {})
    T.eq({ doc_refs.classify("git commit -m x") }, {})
end)

S.test("good references pass", function()
    T.with_tempdir(function(base)
        local alot, bud = fixture(base)
        write(alot, "AGENTS.md", table.concat({
            "Run `make lint`; see `tools/lint.lua` and [other](docs/other.md).",
            "In tam-bud, run `make corpus-and-test` and read `src/tam.c`.",
            "The `tamlinux` repository: `src/commands/` holds commands.",
            "Placeholders such as `PAGE.html` and `knowledge/<x>` are skipped.",
            "",
        }, "\n"))
        T.eq(doc_refs.check(alot, bud), {})
    end)
end)

S.test("stale references fail with file and line", function()
    T.with_tempdir(function(base)
        local alot, bud = fixture(base)
        write(alot, "docs/guide.md", table.concat({
            "# Guide",
            "Run `make corpus-and-test` and `tools/lint-corpus.py`.",
            "See [plan](plans/missing.md) and `tam-bud/tools/gone.lua`.",
            "",
        }, "\n"))
        local found = doc_refs.check(alot, bud)
        T.eq(#found, 4, table.concat(found, "\n"))
        T.contains(found[1], "docs/guide.md:2: `make corpus-and-test` is not a tam-alot Makefile target")
        T.contains(found[2], "docs/guide.md:2: `tools/lint-corpus.py` does not exist in tam-alot")
        T.contains(found[3], "docs/guide.md:3: `tam-bud/tools/gone.lua` does not exist in tam-bud")
        T.contains(found[4], "docs/guide.md:3: link target plans/missing.md does not exist")
    end)
end)

S.test("without tam-bud, tam-bud references are not checked", function()
    T.with_tempdir(function(base)
        local alot = fixture(base)
        write(alot, "AGENTS.md", "In tam-bud, run `make corpus-and-test`; see `tam-bud/tools/gone.lua`.\n")
        T.eq(doc_refs.check(alot, nil), {})
    end)
end)

S.test("template comments are checked for docs/ paths", function()
    T.with_tempdir(function(base)
        local alot, bud = fixture(base)
        write(alot, "docs/templates/single.html",
            "<!--\nSee docs/other.md and docs/plans/learning-levels.md.\n-->\n")
        local found = doc_refs.check(alot, bud)
        T.eq(#found, 1, table.concat(found, "\n"))
        T.contains(found[1], "docs/templates/single.html:2: `docs/plans/learning-levels.md`")
    end)
end)

local is_main = false
if arg and arg[0] then
    local a0 = posix.realpath(arg[0]) or posix.abspath(arg[0])
    is_main = (a0 == SCRIPT_PATH)
end
if is_main then
    local ok = S.run({ verbose = true })
    os.exit(ok and 0 or 1)
end

return S
