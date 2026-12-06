#!/usr/bin/env luajit
-- build-tldr-index.lua: Build knowledge/tldr/index.tsv from knowledge/tldr/pages/.
--
-- Each tldr Markdown page under pages/<platform>/<name>.md starts with:
--   # command-name
--   > One-line summary...
--   > More information: <...>.
--
-- This script extracts (name, platform, summary) sorted deterministically by
-- command name and platform (linux before common) and writes index.tsv with a
-- header row:
--   name\tplatform\tsummary

local script_source = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or "."
local script_dir = script_source:match("^(.*)/[^/]+$") or "."
local tam_bud_src = os.getenv("TAM_BUD_SRC")
local fallback_lib = (tam_bud_src and tam_bud_src ~= "")
    and (tam_bud_src .. "/tools/lib")
    or (script_dir .. "/../../tam-bud/tools/lib")
package.path = script_dir .. "/lib/?.lua;" .. fallback_lib .. "/?.lua;" .. package.path

local posix = require("posix")
local re = require("re")
local cli = require("cli")

local SCRIPT_PATH = posix.realpath(script_source) or posix.abspath(script_source)
local ROOT = posix.dirname(posix.dirname(SCRIPT_PATH))

local M = {}

M.PLATFORM_ORDER = { linux = 0, common = 1 }

local PLACEHOLDER_RE = re.compile("\\{\\{\\[([^|\\]]+)\\|([^\\]]+)\\]\\}\\}")
local WS_RE = re.compile("\\s+", re.UCP)

local function strip(s)
    return (s:match("^%s*(.-)%s*$"))
end

local function splitlines(text)
    local norm = text:gsub("\r\n", "\n"):gsub("\r", "\n")
    local lines = {}
    local pos = 1
    local len = #norm
    while pos <= len do
        local nl = norm:find("\n", pos, true)
        if nl then
            lines[#lines + 1] = norm:sub(pos, nl - 1)
            pos = nl + 1
        else
            lines[#lines + 1] = norm:sub(pos)
            break
        end
    end
    return lines
end

function M.write_if_changed(path, content)
    local existing = posix.read_file(path)
    if existing ~= content then
        local ok, err = posix.write_file(path, content)
        if not ok then
            error("failed to write " .. path .. ": " .. tostring(err))
        end
    end
end

function M.extract_summary(md_text)
    local parts = {}
    local lines = splitlines(md_text)
    for i = 1, #lines do
        local line = strip(lines[i])
        if line:sub(1, 1) ~= ">" then
            if #parts > 0 then
                break
            end
        else
            local body = strip(line:sub(2))
            if body ~= "" then
                local low = body:lower()
                if low:sub(1, 17) ~= "more information:" and low:sub(1, 9) ~= "see also:" then
                    body = body:gsub("`", "")
                    body = PLACEHOLDER_RE:sub("[\\1|\\2]", body)
                    body = body:gsub("{{", ""):gsub("}}", "")
                    body = strip(WS_RE:sub(" ", body))
                    if body ~= "" then
                        parts[#parts + 1] = body
                    end
                end
            end
        end
    end
    return #parts > 0 and table.concat(parts, " ") or "Command examples."
end

function M.build_tldr_index(tldr_dir)
    local pages_dir = posix.join(tldr_dir, "pages")
    if not posix.is_dir(pages_dir) then
        return 0
    end

    local plat_entries = posix.listdir(pages_dir) or {}
    table.sort(plat_entries, function(a, b)
        local oa = M.PLATFORM_ORDER[a] or 99
        local ob = M.PLATFORM_ORDER[b] or 99
        if oa ~= ob then return oa < ob end
        return a < b
    end)

    local rows = {}
    for i = 1, #plat_entries do
        local platform = plat_entries[i]
        local plat_dir = posix.join(pages_dir, platform)
        if posix.is_dir(plat_dir) then
            local files = posix.listdir(plat_dir) or {}
            local md_files = {}
            for j = 1, #files do
                local fname = files[j]
                if fname:sub(-3) == ".md" then
                    md_files[#md_files + 1] = {
                        stem = fname:sub(1, -4),
                        path = posix.join(plat_dir, fname),
                    }
                end
            end
            table.sort(md_files, function(a, b) return a.stem < b.stem end)
            for j = 1, #md_files do
                local item = md_files[j]
                local text = posix.read_file(item.path) or ""
                local summary = M.extract_summary(text):gsub("\t", " ")
                rows[#rows + 1] = { item.stem, platform, summary }
            end
        end
    end

    table.sort(rows, function(a, b)
        if a[1] ~= b[1] then return a[1] < b[1] end
        local oa = M.PLATFORM_ORDER[a[2]] or 99
        local ob = M.PLATFORM_ORDER[b[2]] or 99
        if oa ~= ob then return oa < ob end
        return a[2] < b[2]
    end)

    local lines = { "name\tplatform\tsummary\n" }
    for i = 1, #rows do
        local r = rows[i]
        lines[#lines + 1] = r[1] .. "\t" .. r[2] .. "\t" .. r[3] .. "\n"
    end

    M.write_if_changed(posix.join(tldr_dir, "index.tsv"), table.concat(lines))
    return #rows
end

function M.main(argv)
    local opts = cli.parse(argv or {}, {
        flags = { help = true },
        options = { ["tldr-dir"] = true },
        shorts = { h = "help" },
    })
    if opts.help then
        io.stdout:write("Usage: build-tldr-index.lua [--tldr-dir PATH]\n")
        return 0
    end
    local tldr_dir = opts["tldr-dir"] or posix.join(ROOT, "knowledge/tldr")
    if not posix.is_dir(posix.join(tldr_dir, "pages")) then
        io.stderr:write("Error: pages directory not found under " .. tldr_dir .. "\n")
        return 1
    end
    local count = M.build_tldr_index(tldr_dir)
    io.stdout:write(string.format("Generated %s with %d tldr page entries.\n",
        posix.join(tldr_dir, "index.tsv"), count))
    return 0
end

local is_main = false
if arg and arg[0] then
    local a0 = posix.realpath(arg[0]) or posix.abspath(arg[0])
    is_main = (a0 == SCRIPT_PATH)
end
if is_main then
    os.exit(M.main(arg))
end

return M
