#!/usr/bin/env luajit
-- test_version_sync.lua: Unit tests for tools/version_sync.lua.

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
local vs = require("version_sync")

local S = T.suite("test_version_sync")

local function make_alot_fixture(base, ver)
    posix.makedirs(posix.join(base, "knowledge", "glossary"))
    posix.makedirs(posix.join(base, "knowledge", "paths"))
    assert(posix.write_file(posix.join(base, "knowledge", "version"), ver .. "\n"))
    assert(posix.write_file(posix.join(base, "VERSION"), ver .. "\n"))
    assert(posix.write_file(posix.join(base, "ROADMAP.md"), table.concat({
        "# tam-alot roadmap",
        "",
        "- **Current version:** `" .. ver .. "` (branch `dev`)",
        "",
        "## Phases and milestones",
        "",
        "### Phase PH03",
        "",
        "| Version | Milestone | Status |",
        "| --- | --- | --- |",
        "| " .. ver .. " | Initial milestone | **Done** |",
        "",
        "## How a milestone is done",
        "",
    }, "\n")))
end

S.test("parse, format, max, compare, and bump helpers", function()
    T.eq(vs.parse("0.152.1"), { 0, 152, 1 })
    T.eq(vs.parse(""), { 0, 0, 0 })
    T.eq(vs.parse("bad"), nil)
    T.eq(vs.format({ 1, 2, 3 }), "1.2.3")
    T.eq(vs.max({ 0, 152, 1 }, { 0, 151, 9 }), { 0, 152, 1 })
    T.eq(vs.max({ 0, 152, 1 }, { 0, 153, 0 }), { 0, 153, 0 })
    T.eq(vs.compare({ 0, 152, 1 }, { 0, 152, 0 }), 1)
    T.eq(vs.compare({ 0, 152, 1 }, { 0, 152, 1 }), 0)
    T.eq(vs.compare({ 0, 151, 9 }, { 0, 152, 0 }), -1)
    T.eq(vs.bump_patch({ 0, 152, 1 }), { 0, 152, 2 })
    T.eq(vs.bump_minor({ 0, 152, 1 }), { 0, 153, 0 })
    T.eq(vs.bump_major({ 0, 152, 1 }), { 1, 0, 0 })
end)

S.test("write_version updates knowledge/version, VERSION, and 3-column ROADMAP.md", function()
    T.with_tempdir(function(base)
        make_alot_fixture(base, "0.152.1")
        local v = vs.write_version(base, { 0, 152, 2 }, "Fix Makefile and tools", "2026-12-06")
        T.eq(v, "0.152.2")
        T.eq(posix.read_file(posix.join(base, "knowledge", "version")), "0.152.2\n")
        T.eq(posix.read_file(posix.join(base, "VERSION")), "0.152.2\n")

        local roadmap = posix.read_file(posix.join(base, "ROADMAP.md"))
        T.contains(roadmap, "- **Current version:** `0.152.2` (branch `dev`)")
        T.contains(roadmap, "| 0.152.2 | Fix Makefile and tools | **Done** (2026-12-06) |")
        T.not_contains(roadmap, "**0.152.2 corpus**")

        local ok, msg = vs.validate_roadmap_sync(base)
        T.ok(ok, msg)
    end)
end)

S.test("validate_roadmap_sync escapes literal dots in version string", function()
    T.with_tempdir(function(base)
        make_alot_fixture(base, "0.152.1")
        -- Replace dots with 'X' in ROADMAP.md; unescaped Lua pattern would falsely match
        local rm = posix.read_file(posix.join(base, "ROADMAP.md")):gsub("0%.152%.1", "0X152Y1")
        assert(posix.write_file(posix.join(base, "ROADMAP.md"), rm))
        local ok = vs.validate_roadmap_sync(base)
        T.ok(not ok, "expected validate_roadmap_sync to reject 0X152Y1")
    end)
end)

S.test("sync_versions reads remote read-only and writes only local", function()
    T.with_tempdir(function(base)
        local local_repo = posix.join(base, "alot")
        local remote_repo = posix.join(base, "bud")
        make_alot_fixture(local_repo, "0.152.1")
        make_alot_fixture(remote_repo, "0.153.0")

        local new_ver = vs.sync_versions(local_repo, remote_repo, true, false, "patch", "Sync test")
        T.eq(new_ver, "0.153.1")
        T.eq(posix.read_file(posix.join(local_repo, "knowledge", "version")), "0.153.1\n")
        T.eq(posix.read_file(posix.join(local_repo, "VERSION")), "0.153.1\n")
        -- Remote must remain untouched
        T.eq(posix.read_file(posix.join(remote_repo, "knowledge", "version")), "0.153.0\n")
        T.eq(posix.read_file(posix.join(remote_repo, "VERSION")), "0.153.0\n")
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
