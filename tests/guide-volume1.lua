#!/usr/bin/env luajit
-- guide-volume1.lua: Standalone Volume 1 reader verification for tam-alot.
-- Invoked by corpus_pipeline.lua during `make corpus-check BUD=` against the
-- assembled standalone Volume 1 tree.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local root = script_dir:match("^(.*)/[^/]+$") or "."
local home = os.getenv("HOME") or ""
package.path = root .. "/tools/lib/?.lua;"
    .. root .. "/../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local proc = require("tam.proc")

local reader = arg[1]
if not reader or reader == "" then
    io.stderr:write("guide-volume1.lua: usage: luajit tests/guide-volume1.lua <tam-binary>\n")
    os.exit(2)
end

local knowledge = posix.join(root, "knowledge")
local expected_ver = (posix.read_file(posix.join(knowledge, "version")) or ""):match("^%s*(.-)%s*$")
if expected_ver == "" then
    io.stderr:write("guide-volume1.lua: missing knowledge/version\n")
    os.exit(1)
end

local function run_tam(argv)
    local res = proc.run(argv, {
        cwd = root,
        capture = true,
        merge_stderr = true,
        inherit_env = true,
        env = { TAM_KNOWLEDGE_DIR = knowledge },
        timeout = 15,
    })
    return res
end

local function assert_ok(label, res, pattern)
    if res.code ~= 0 then
        io.stderr:write(string.format("guide-volume1.lua: %s failed (exit %d):\n%s\n",
            label, res.code, res.stdout or ""))
        os.exit(1)
    end
    if pattern and not (res.stdout or ""):find(pattern, 1, true) then
        io.stderr:write(string.format("guide-volume1.lua: %s output missing %q:\n%s\n",
            label, pattern, res.stdout or ""))
        os.exit(1)
    end
end

-- 1. Reader accepts the standalone Volume 1 corpus and reports its version.
assert_ok("--version", run_tam({ reader, "--version" }), "knowledge corpus " .. expected_ver)

-- 2. Representative Volume 1 pages render cleanly (including synthesized index).
local sample_pages = {
    { "index", "Tamlinux Guide Volume 1" },
    { "glossary/o/ora", "OpenRaster" },
    { "desktop/graphics/index", "Graphics" },
    { "paths/graphics-foundations", "From pixels to picture files" },
}
for i = 1, #sample_pages do
    local page, expected = sample_pages[i][1], sample_pages[i][2]
    local html_path = posix.join(knowledge, page .. ".html")
    if posix.is_file(html_path) then
        assert_ok("show " .. page, run_tam({ reader, "show", "--pipe", page }), expected)
    end
end

-- 3. Search works against the standalone Volume 1 index.
assert_ok("search OpenRaster", run_tam({ reader, "search", "OpenRaster" }), "ORA")

os.exit(0)
