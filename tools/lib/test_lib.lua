#!/usr/bin/env luajit
-- Self-test suite for corpus-specific helpers in tam-alot/tools/lib/
local dir = arg[0]:match("^(.*)/[^/]+$") or "."
local home = os.getenv("HOME") or ""
package.path = dir .. "/?.lua;"
    .. dir .. "/../../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local html = require("html")
local gzip = require("gzip")
local T = require("test")

local S = T.suite("tools/lib")

S.test("html parser + entities + unquote", function()
    local events = {}
    html.parse('<html><meta name="topic" content="a&amp;b"/><p>Hi &mdash; &#x41;<!-- c --></p></html>', {
        handle_starttag = function(_, tag, attrs) events[#events + 1] = "S:" .. tag .. ":" .. #attrs end,
        handle_startendtag = function(_, tag, attrs)
            local d = html.attrs_dict(attrs)
            events[#events + 1] = "SE:" .. tag .. ":" .. (d.content or "")
        end,
        handle_endtag = function(_, tag) events[#events + 1] = "E:" .. tag end,
        handle_data = function(_, data) events[#events + 1] = "D:" .. data end,
        handle_comment = function(_, c) events[#events + 1] = "C:" .. c end,
    })
    T.eq(events, { "S:html:0", "SE:meta:a&b", "S:p:0", "D:Hi — A", "C: c ", "E:p", "E:html" })
    T.eq(html.unquote("foo%20bar%2Fbaz"), "foo bar/baz")
end)

S.test("gzip write_file and read_file", function()
    T.with_tempdir(function(tmp)
        local gzp = tmp .. "/test.gz"
        T.ok(gzip.write_file(gzp, "compressed payload 123"))
        T.eq(gzip.read_file(gzp), "compressed payload 123")
    end)
end)

local ok = S.run({ verbose = true })
os.exit(ok and 0 or 1)
