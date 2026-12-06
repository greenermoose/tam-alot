#!/usr/bin/env luajit
-- test_archwiki_preprocess.lua: Tests for tools/build-archwiki-tam.lua pre-processor.

local script_source = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or "."
local script_dir = script_source:match("^(.*)/[^/]+$") or "."
local tam_bud_src = os.getenv("TAM_BUD_SRC")
local fallback_lib = (tam_bud_src and tam_bud_src ~= "")
    and (tam_bud_src .. "/tools/lib")
    or (script_dir .. "/../../tam-bud/tools/lib")
package.path = script_dir .. "/../tools/lib/?.lua;" .. fallback_lib .. "/?.lua;" .. package.path

local posix = require("posix")
local gzip = require("gzip")
local json = require("json")
local vendor = script_dir .. "/vendor"
package.path = vendor .. "/?/init.lua;" .. vendor .. "/?.lua;" .. package.path
local T = require("tam_test")

local SCRIPT_PATH = posix.realpath(script_source) or posix.abspath(script_source)
local ROOT = posix.dirname(posix.dirname(SCRIPT_PATH))
local MOD = dofile(posix.join(ROOT, "tools/build-archwiki-tam.lua"))

local S = T.suite("test_archwiki_preprocess")

local function make_sample_docs_and_lite(base)
    local docs = posix.join(base, "docs/usr/share/doc/arch-wiki/html/en")
    posix.makedirs(posix.join(docs, "Pacman"))

    assert(posix.write_file(posix.join(docs, "Pacman.html"), [[<!DOCTYPE html><html><head><title>pacman - ArchWiki</title></head><body>
<div id="toc"><ul><li>Sidebar TOC</li></ul></div>
<div class="mw-content-ltr mw-parser-output">
  <div class="mw-heading mw-heading2"><h2 id="Usage">Usage</h2><span class="mw-editsection">[edit]</span></div>
  <p>See <a href="../en/Pacman/Package_signing.html">signing</a>,
  <a href="../en/systemd.html">case link</a>,
  <a href="../en/Systemdd.html">fuzzy link</a>,
  <a href="../en/Does_Not_Exist.html">missing</a>, and
  <a href="https://man.archlinux.org/man/pacman.8">pacman(8)</a>.</p>
  <div class="archwiki-template-box archwiki-template-box-tip"><strong>Tip</strong> Use <code>-Syu</code>.</div>
  <div class="archwiki-template-box archwiki-template-box-warning"><strong>Warning</strong> Avoid <code>-Sy</code>.</div>
  <script>alert(1)</script><style>.x{}</style><svg><path d="M0"/></svg><button>btn</button>
</div>
<div id="catlinks">Categories</div>
</body></html>]]))

    assert(posix.write_file(posix.join(docs, "Pacman/Package_signing.html"), [[<!DOCTYPE html><html><head><title>Pacman/Package signing - ArchWiki</title></head><body>
<div class="mw-content-ltr mw-parser-output">
  <p>Back to <a href="../../en/Pacman.html#Usage">Pacman</a>.</p>
</div></body></html>]]))

    assert(posix.write_file(posix.join(docs, "Systemd.html"), [[<!DOCTYPE html><html><head><title>systemd - ArchWiki</title></head><body>
<div class="mw-content-ltr mw-parser-output"><p>Init system.</p></div></body></html>
]]))

    local lite_dir = posix.join(base, "lite")
    posix.makedirs(lite_dir)
    assert(posix.write_file(
        posix.join(lite_dir, "index"),
        "en/Pacman 00000001\nen/Pacman/Package_signing 00000002\nen/Systemd 00000003\n"
    ))
    assert(gzip.write_file(
        posix.join(lite_dir, "arch-wiki.txt.gz"),
        "00000001:Usage\n00000002:Back to Pacman\n00000003:Init system\n"
    ))
    return docs, lite_dir
end

S.test("sanitize_link_mending_broken_and_patches", function()
    T.with_tempdir(function(base)
        local docs, lite = make_sample_docs_and_lite(base)
        local patches = posix.join(base, "patches")
        posix.makedirs(patches)
        assert(posix.write_file(
            posix.join(patches, "0001-mend.patch"),
            "--- a/Systemd.html\n+++ b/Systemd.html\n" ..
            "@@ -1,2 +1,2 @@\n" ..
            " <!DOCTYPE html><html><head><title>systemd - ArchWiki</title></head><body>\n" ..
            '-<div class="mw-content-ltr mw-parser-output"><p>Init system.</p></div></body></html>\n' ..
            '+<div class="mw-content-ltr mw-parser-output"><p>Patched init system.</p></div></body></html>\n'
        ))

        local out = posix.join(base, "tam")
        local summary = MOD.process_archwiki(docs, lite, out, patches)
        T.eq(summary.pages, 3)
        T.eq(summary.lite_guided_pages, 3)
        T.eq(summary.applied_patches, { "0001-mend.patch" })
        T.eq(summary.broken_count, 1)
        T.ok(summary.repaired_count >= 2, "expected repaired_count >= 2, got " .. tostring(summary.repaired_count))

        local pacman_html = assert(posix.read_file(posix.join(out, "Pacman.html")))
        T.contains(pacman_html, 'href="archwiki:Pacman/Package_signing"')
        T.contains(pacman_html, 'href="archwiki:Systemd"')
        T.contains(pacman_html, 'href="tam:archwiki:broken?target=..%2Fen%2FDoes_Not_Exist.html&amp;from=Pacman"')
        T.contains(pacman_html, 'href="https://man.archlinux.org/man/pacman.8"')
        T.contains(pacman_html, '<aside class="tip">')
        T.contains(pacman_html, '<aside class="caution">')
        for _, forbidden in ipairs({ "<script", "<style", "<svg", "<button", "<div", "<span", "Sidebar TOC", "Categories", "[edit]" }) do
            T.not_contains(pacman_html, forbidden)
        end

        local sub_html = assert(posix.read_file(posix.join(out, "Pacman/Package_signing.html")))
        T.contains(sub_html, 'href="archwiki:Pacman#Usage"')

        local sys_html = assert(posix.read_file(posix.join(out, "Systemd.html")))
        T.contains(sys_html, "Patched init system.")

        local broken = json.decode(assert(posix.read_file(posix.join(out, "broken-links.json"))))
        T.eq(#broken.broken, 1)
        T.eq(broken.broken[1].from, "Pacman")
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
