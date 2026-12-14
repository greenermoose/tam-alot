#!/usr/bin/env luajit
-- test_dev_tools.lua: Unit tests for tools/dev/* and tools/check-repo.lua.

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
local dev_roadmap = require("dev.roadmap")
local dev_utils = require("dev.utils")
local dev_version = require("dev.version")
local dev_corpus = require("dev.corpus")
local check_repo = require("check-repo")

local S = T.suite("test_dev_tools")

S.test("dev.roadmap inserts 3-column row for tam-alot and syncs VERSION", function()
    T.with_tempdir(function(base)
        posix.makedirs(posix.join(base, "knowledge"))
        assert(posix.write_file(posix.join(base, "knowledge", "version"), "0.152.1\n"))
        assert(posix.write_file(posix.join(base, "VERSION"), "0.152.1\n"))
        assert(posix.write_file(posix.join(base, "ROADMAP.md"), table.concat({
            "# tam-alot roadmap",
            "",
            "- **Current version:** `0.152.1` (branch `dev`)",
            "",
            "## Phases and milestones",
            "",
            "| Version | Milestone | Status |",
            "| --- | --- | --- |",
            "| 0.152.1 | Previous work | **Done** |",
            "",
            "## How a milestone is done",
            "",
        }, "\n")))

        local touched = dev_roadmap.apply_corpus_version_edits(base, "0.152.1", "0.152.2", "Improve Makefile", "2026-12-06")
        T.eq(touched, { "knowledge/version", "VERSION", "ROADMAP.md" })
        T.eq(posix.read_file(posix.join(base, "knowledge", "version")), "0.152.2\n")
        T.eq(posix.read_file(posix.join(base, "VERSION")), "0.152.2\n")

        local rm = posix.read_file(posix.join(base, "ROADMAP.md"))
        T.contains(rm, "| 0.152.2 | Improve Makefile | **Done** (2026-12-06) |")
        T.ok(dev_roadmap.history_row_present(rm, "0.152.2", "corpus"))
        T.eq(dev_roadmap.recover_existing_summary(base, "0.152.2", "corpus"), "Improve Makefile")
    end)
end)

S.test("dev.roadmap inserts 4-column row for 4-column Delivered history table", function()
    T.with_tempdir(function(base)
        local rm_path = posix.join(base, "ROADMAP.md")
        assert(posix.write_file(rm_path, table.concat({
            "## 4. Delivered history",
            "",
            "| Version | Summary | Status | Notes |",
            "| --- | --- | --- | --- |",
            "| **0.152.1 corpus** | Old | Done (2026-12-01) | Old |",
            "",
        }, "\n")))
        local texts = {}
        local inserted = dev_roadmap.insert_history_row(texts, rm_path, "0.152.2", "corpus", "New work", "2026-12-06")
        T.ok(inserted)
        T.contains(texts[rm_path], "| **0.152.2 corpus** | New work | Done (2026-12-06) | New work |")
    end)
end)

S.test("dev.utils path and scope helpers", function()
    T.ok(dev_utils.is_generated_path("knowledge/index.json"))
    T.ok(dev_utils.is_generated_path("build/guide/index.html"))
    T.ok(not dev_utils.is_generated_path("knowledge/paths/settle-in.html"))

    T.ok(dev_utils.scope_covers_path("tam-alot", "Makefile"))
    T.ok(dev_utils.scope_covers_path("tam-alot/tools", "tools/dev.lua"))
    T.ok(not dev_utils.scope_covers_path("tam-alot/tools", "Makefile"))
end)

S.test("dev.version next_versions and dev.corpus build_assemble_cmd", function()
    local p, m = dev_version.next_versions("0.152.1", "corpus")
    T.eq(p, "0.152.2")
    T.eq(m, "0.153.0")

    local cmd_bud = dev_corpus.build_assemble_cmd("/alot", "/bud", "/out")
    T.eq(cmd_bud, { "luajit", "/bud/tools/assemble-corpus.lua", "--output", "/out", "--alot", "/alot" })

    local cmd_solo = dev_corpus.build_assemble_cmd("/alot", nil, "/out")
    T.eq(cmd_solo, { "luajit", "/alot/tools/assemble-corpus.lua", "--output", "/out" })

    local cmd_check = dev_corpus.build_assemble_cmd("/alot", "/bud", "/out", { check = true, reader = "/usr/bin/tam" })
    T.eq(cmd_check, { "luajit", "/bud/tools/assemble-corpus.lua", "--output", "/out", "--alot", "/alot", "--check", "--reader", "/usr/bin/tam" })
end)

S.test("assemble-corpus picks higher semver across bud and alot", function()
    local assemble = require("assemble-corpus")
    T.with_tempdir(function(base)
        local bud = posix.join(base, "tam-bud")
        local alot = posix.join(base, "tam-alot")
        local out = posix.join(base, "out")
        posix.makedirs(posix.join(bud, "knowledge"))
        posix.makedirs(posix.join(alot, "knowledge"))
        assert(posix.write_file(posix.join(bud, "knowledge", "volume1-pages.tsv"), "volume1_path\tnotes\tclass\n"))
        assert(posix.write_file(posix.join(alot, "knowledge", "volume0-pages.tsv"), "volume0_path\tnotes\tclass\n"))
        assert(posix.write_file(posix.join(bud, "knowledge", "version"), "0.152.0\n"))
        assert(posix.write_file(posix.join(alot, "knowledge", "version"), "0.152.2\n"))
        assert(posix.write_file(posix.join(bud, "knowledge", "index.html"), "<html><head><title>Index</title></head><body></body></html>\n"))
        local knowledge = assemble.materialize(out, { bud, alot }, true, true)
        T.eq(posix.read_file(posix.join(knowledge, "version")), "0.152.2\n")
    end)
end)

S.test("check-repo catches VERSION mismatch against knowledge/version", function()
    T.with_tempdir(function(base)
        posix.makedirs(posix.join(base, "knowledge", "glossary"))
        posix.makedirs(posix.join(base, "knowledge", "paths"))
        assert(posix.write_file(posix.join(base, "knowledge", "version"), "0.152.1\n"))
        assert(posix.write_file(posix.join(base, "VERSION"), "0.152.0\n"))
        assert(posix.write_file(posix.join(base, "ROADMAP.md"),
            "- **Current version:** `0.152.1` (branch `dev`)\n\n| 0.152.1 | ok | **Done** |\n"))

        T.raises(function()
            check_repo.validate_versions(base)
        end, "does not match")

        assert(posix.write_file(posix.join(base, "VERSION"), "0.152.1\n"))
        T.eq(check_repo.check(base), 0)
    end)
end)

S.test("assemble-corpus standalone Volume 1 synthesizes index.html and preserves Guide breadcrumbs", function()
    local assemble = require("assemble-corpus")
    T.with_tempdir(function(base)
        local alot = posix.join(base, "tam-alot")
        local out = posix.join(base, "out")
        posix.makedirs(posix.join(alot, "knowledge", "desktop", "graphics"))
        assert(posix.write_file(posix.join(alot, "knowledge", "version"), "0.152.3\n"))
        assert(posix.write_file(posix.join(alot, "knowledge", "volume0-pages.tsv"),
            "volume0_path\tvolume1_source_page\tclassification\tnotes\n"
            .. "index.html\tdesktop/graphics/index.html\tneutral-keep\t\n"
            .. "desktop/index.html\tdesktop/graphics/index.html\tneutral-keep\t\n"))
        assert(posix.write_file(posix.join(alot, "knowledge", "desktop", "graphics", "index.html"),
            '<!DOCTYPE html><html><head><title>Graphics</title>'
            .. '<meta name="topic" content="desktop-graphics">'
            .. '<meta name="summary" content="Graphics hub.">'
            .. '<meta name="parent" content="desktop/index.html">'
            .. '<meta name="track" content="use">'
            .. '<meta name="kind" content="hub">'
            .. '</head><body>'
            .. '<nav aria-label="Breadcrumb"><p><a href="index.html">Guide</a> / <a href="desktop/index.html">Desktop</a> / Graphics</p></nav>'
            .. '<p>Hello.</p></body></html>\n'))

        local knowledge = assemble.materialize(out, { alot }, false, true)
        local idx_text = posix.read_file(posix.join(knowledge, "index.html"))
        T.ok(idx_text and idx_text:find('content="volume1-index"', 1, true), "synthesized index.html has volume1-index topic")
        T.ok(idx_text:find('href="desktop/graphics/index.html"', 1, true), "synthesized index.html links present Volume 1 hub")

        local gfx_text = posix.read_file(posix.join(knowledge, "desktop", "graphics", "index.html"))
        T.ok(gfx_text:find('href="index.html"', 1, true), "Guide breadcrumb link preserved")
        T.ok(not gfx_text:find('href="desktop/index.html"', 1, true), "Volume 0 parent link stripped")

        local build_index = require("build-index")
        local errors = {}
        local entries = {
            build_index.parse_page(out, posix.join(knowledge, "index.html"), "index.html", errors, {}),
            build_index.parse_page(out, posix.join(knowledge, "desktop", "graphics", "index.html"), "desktop/graphics/index.html", errors, {}),
        }
        build_index.check_hierarchy(knowledge, entries, "0.152.3", errors, {})
        build_index.validate_global_entries(entries, errors, {})
        T.eq(#errors, 0, "standalone Volume 1 hierarchy/global validation should pass: " .. table.concat(errors, "; "))
    end)
end)

S.test("dev.corpus build_assemble_cmd supports cache_dir, only, deleted, base_knowledge, and check_all_links", function()
    local cmd = dev_corpus.build_assemble_cmd("/alot", nil, "/out", {
        base_knowledge = "/usr/share/doc/tamlinux/knowledge",
        cache_dir = "/alot/build/corpus-cache/packaged-base",
        only = { "glossary/g/gnome.html" },
        deleted = { "glossary/o/old.html" },
        check_all_links = true,
        check = true,
        reader = "/usr/bin/tam",
    })
    T.eq(cmd, {
        "luajit", "/alot/tools/assemble-corpus.lua",
        "--output", "/out",
        "--base-knowledge", "/usr/share/doc/tamlinux/knowledge",
        "--cache-dir", "/alot/build/corpus-cache/packaged-base",
        "--only", "glossary/g/gnome.html",
        "--deleted", "glossary/o/old.html",
        "--check-all-links",
        "--check", "--reader", "/usr/bin/tam",
    })
end)

S.test("proc.run with stream=true captures output", function()
    local proc = require("tam.proc")
    local res = proc.run({ "sh", "-c", "printf 'hello-stream\\n'" }, { stream = true })
    T.eq(res.code, 0)
    T.eq(res.stdout, "hello-stream\n")
end)

S.test("assemble-corpus --base-knowledge overlays packaged Volume 0 while local Volume 1 wins and honors --deleted", function()
    local assemble = require("assemble-corpus")
    local json = require("tam.json")
    T.with_tempdir(function(base)
        local alot = posix.join(base, "tam-alot")
        local pkg = posix.join(base, "pkg-knowledge")
        local out = posix.join(base, "out")
        posix.makedirs(posix.join(alot, "knowledge", "glossary", "g"))
        posix.makedirs(posix.join(pkg, "glossary", "b"))
        posix.makedirs(posix.join(pkg, "glossary", "g"))
        posix.makedirs(posix.join(pkg, "glossary", "o"))

        assert(posix.write_file(posix.join(alot, "knowledge", "version"), "0.152.5\n"))
        assert(posix.write_file(posix.join(alot, "knowledge", "glossary", "g", "gnome.html"),
            "<!DOCTYPE html><html><head><title>GNOME (edited)</title></head><body><p>local edit</p></body></html>\n"))

        assert(posix.write_file(posix.join(pkg, "version"), "0.152.3\n"))
        assert(posix.write_file(posix.join(pkg, "index.html"),
            "<!DOCTYPE html><html><head><title>Guide</title></head><body><p>Volume 0 index</p></body></html>\n"))
        assert(posix.write_file(posix.join(pkg, "glossary", "b", "bud.html"),
            "<!DOCTYPE html><html><head><title>Bud</title></head><body><p>Volume 0 bud</p></body></html>\n"))
        assert(posix.write_file(posix.join(pkg, "glossary", "g", "gnome.html"),
            "<!DOCTYPE html><html><head><title>GNOME (old)</title></head><body><p>packaged old</p></body></html>\n"))
        assert(posix.write_file(posix.join(pkg, "glossary", "o", "old.html"),
            "<!DOCTYPE html><html><head><title>Old</title></head><body><p>deleted in alot</p></body></html>\n"))
        assert(posix.write_file(posix.join(pkg, "index.json"), json.encode({
            { path = "index.html", rev = 7, updated = "2026-12-01 10:00" },
            { path = "glossary/b/bud.html", rev = 3, updated = "2026-12-02 11:00" },
        })))

        local knowledge = assemble.materialize(out, { alot }, false, true, {
            base_knowledge = pkg,
            deleted = { ["glossary/o/old.html"] = true },
        })

        T.eq(posix.read_file(posix.join(knowledge, "version")), "0.152.5\n")
        T.contains(posix.read_file(posix.join(knowledge, "index.html")) or "", "Volume 0 index")
        T.contains(posix.read_file(posix.join(knowledge, "glossary", "b", "bud.html")) or "", "Volume 0 bud")
        T.contains(posix.read_file(posix.join(knowledge, "glossary", "g", "gnome.html")) or "", "local edit")
        T.ok(not posix.exists(posix.join(knowledge, "glossary", "o", "old.html")), "deleted page must not be resurrected")

        local revs = json.decode(posix.read_file(posix.join(knowledge, "revisions.json")))
        T.eq(revs["glossary/b/bud.html"][1], 3)
        T.eq(revs["glossary/b/bud.html"][2], "2026-12-02 11:00")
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
