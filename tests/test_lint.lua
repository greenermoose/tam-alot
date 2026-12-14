#!/usr/bin/env luajit
-- test_lint.lua: Unit tests for tools/lint.lua (tam-alot's corpus linter).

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
local lint = require("lint")

local S = T.suite("test_lint")

local function page(title, kind, body)
    return table.concat({
        "<!DOCTYPE html>", "<html>", "<head>",
        "<title>" .. title .. "</title>",
        '<meta name="kind" content="' .. kind .. '">',
        '<meta name="topic" content="test-page">',
        '<meta name="summary" content="A test page.">',
        "</head>", "<body>", body, "</body>", "</html>", "",
    }, "\n")
end

local function rules_of(findings)
    local out = {}
    for _, f in ipairs(findings) do out[#out + 1] = f[3] end
    table.sort(out)
    return table.concat(out, " ")
end

-- Run main with stdout captured; returns exit code and printed text.
local function run_main(argv)
    local buf = {}
    local fake = { write = function(_, ...) for _, s in ipairs({ ... }) do buf[#buf + 1] = s end end }
    local rc
    T.with_patch(io, "stdout", fake, function() rc = lint.main(argv) end)
    return rc, table.concat(buf)
end

S.test("the rules snapshot loads with every rule set filled", function()
    local rules = lint.load_rules()
    T.ok(rules.entities.amp, "entity table has amp")
    T.ok(next(rules.subcommands) ~= nil, "subcommands present")
    T.ok(next(rules.verbs) ~= nil, "install verbs present")
    T.ok(rules.first_mentions.EWMH ~= nil, "first-mention terms present")
end)

S.test("the snapshot round-trips through to_data and from_data", function()
    local rules = lint.load_rules()
    local text = lint.encode(lint.to_data(rules))
    T.eq(text, posix.read_file(lint.RULES), "re-encoding reproduces rules.json")
    T.eq(lint.from_data(lint.to_data(rules)), rules)
end)

S.test("a bad glossary page reports its title and entity", function()
    local rules = lint.load_rules()
    local text = page("XYZ", "glossary", "<p>A bad entity &notanentity; here.</p>")
    T.eq(rules_of(lint.check_page("knowledge/glossary/x/xyz.html", text, rules)),
        "ENTITY GLOSSARY-TITLE")
end)

S.test("an unlinked first mention is reported; a linked one is clean", function()
    local rules = lint.load_rules()
    local bare = page("Window hints", "explanation", "<p>Window managers read EWMH hints.</p>")
    T.eq(rules_of(lint.check_page("knowledge/desktop/hints.html", bare, rules)), "FIRST-MENTION")
    local linked = bare:gsub("EWMH", '<a href="glossary/e/ewmh.html">EWMH</a>')
    T.eq(#lint.check_page("knowledge/desktop/hints.html", linked, rules), 0)
end)

S.test("a page does not link to itself and quiz questions are italicized", function()
    local rules = lint.load_rules()
    local self_link = page("Window hints", "explanation",
        '<p><a href="desktop/hints.html">This page</a></p>')
    T.eq(rules_of(lint.check_page("knowledge/desktop/hints.html", self_link, rules)), "SELF-LINK")
    local quiz = page("Window hints", "explanation",
        '<details class="q"><summary>Question?</summary><p>Answer</p></details>')
    T.eq(rules_of(lint.check_page("knowledge/desktop/hints.html", quiz, rules)), "QUIZ-STYLE")
    local good = page("Window hints", "explanation",
        '<details class="q"><summary><i>Question?</i></summary><p>Answer</p></details>')
    T.eq(#lint.check_page("knowledge/desktop/hints.html", good, rules), 0)
end)

S.test("main exits 0 on a clean tree and 1 with findings", function()
    T.with_tempdir(function(base)
        local dir = posix.join(base, "knowledge", "glossary", "x")
        assert(posix.makedirs(dir))
        local file = posix.join(dir, "xyz.html")
        assert(posix.write_file(file, page("XYZ (Example Yardstick Zero)", "glossary", "<p>Fine.</p>")))
        local rc, out = run_main({ "--root", base })
        T.eq(rc, 0, out)
        assert(posix.write_file(file, page("XYZ", "glossary", "<p>Fine.</p>")))
        rc, out = run_main({ "--root", base })
        T.eq(rc, 1)
        T.contains(out, "knowledge/glossary/x/xyz.html:4: GLOSSARY-TITLE:")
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
