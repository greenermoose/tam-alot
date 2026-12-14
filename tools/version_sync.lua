-- version_sync.lua: Deterministic version synchronization for tam knowledge corpus.
-- Implements component-wise max merge with deterministic version bumping.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;"
    .. script_dir .. "/../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local posix = require("tam.posix")
local re = require("tam.re")
local proc = require("tam.proc")

local M = {}

local HISTORY_HEADING_RE = re.compile("^## (?:[0-9]+\\. Delivered history|Phases and milestones)$", re.M)
local NEXT_HEADING_RE = re.compile("^## ", re.M)
local ANY_TABLE_ROW_RE = re.compile("^\\|[^\\n]*\\|[ \\t]*$", re.M)

-- Version tuple: {major, minor, patch}
function M.parse(ver_str)
    if not ver_str or ver_str == "" then
        return { 0, 0, 0 }
    end
    local m, n, p = ver_str:match("^(%d+)%.(%d+)%.(%d+)$")
    if not m then
        return nil
    end
    return { tonumber(m), tonumber(n), tonumber(p) }
end

function M.format(t)
    if not t then return "0.0.0" end
    return string.format("%d.%d.%d", t[1] or 0, t[2] or 0, t[3] or 0)
end

function M.format_tuple(t)
    return M.format(t)
end

function M.max(a, b)
    if not a then return b end
    if not b then return a end
    if M.compare(a, b) >= 0 then
        return { a[1] or 0, a[2] or 0, a[3] or 0 }
    end
    return { b[1] or 0, b[2] or 0, b[3] or 0 }
end

function M.bump_patch(t)
    return { t[1] or 0, t[2] or 0, (t[3] or 0) + 1 }
end

function M.bump_minor(t)
    return { t[1] or 0, (t[2] or 0) + 1, 0 }
end

function M.bump_major(t)
    return { (t[1] or 0) + 1, 0, 0 }
end

function M.compare(a, b)
    if not a and not b then return 0 end
    if not a then return -1 end
    if not b then return 1 end
    for i = 1, 3 do
        if a[i] ~= b[i] then
            return a[i] > b[i] and 1 or -1
        end
    end
    return 0
end

function M.read_version(root)
    local path = posix.join(root, "knowledge", "version")
    if not posix.is_file(path) then
        return nil
    end
    local text = posix.read_file(path)
    if not text then return nil end
    local ver = text:match("^%s*(.-)%s*$")
    return M.parse(ver)
end

function M.read_root_version(root)
    local path = posix.join(root, "VERSION")
    if not posix.is_file(path) then
        return nil
    end
    local text = posix.read_file(path)
    if not text then return nil end
    local ver = text:match("^%s*(.-)%s*$")
    return M.parse(ver)
end

function M.read_version_git(root)
    local res = proc.run({ "git", "-C", root, "show", "HEAD:knowledge/version" }, { capture = true, check = false })
    if res.code == 0 then
        local ver = res.stdout:match("^%s*(.-)%s*$")
        return M.parse(ver)
    end
    return nil
end

-- ROADMAP.md format detection
function M.detect_roadmap_format(root)
    local roadmap = posix.join(root, "ROADMAP.md")
    if not posix.is_file(roadmap) then return nil end
    local text = posix.read_file(roadmap) or ""
    if text:match("%- %*%*Current version:%*%* `") then
        return "tam-alot"
    elseif text:match("%*%*Current Corpus Version:%*%* `") then
        return "tam-bud"
    end
    return nil
end

function M.write_version(root, tuple, summary, today)
    local ver_str = M.format(tuple)
    local path = posix.join(root, "knowledge", "version")
    assert(posix.write_file(path, ver_str .. "\n"))

    -- Keep root VERSION in sync when present
    local root_version_path = posix.join(root, "VERSION")
    if posix.is_file(root_version_path) then
        assert(posix.write_file(root_version_path, ver_str .. "\n"))
    end

    -- Update ROADMAP.md
    local roadmap = posix.join(root, "ROADMAP.md")
    if posix.is_file(roadmap) then
        local text = posix.read_file(roadmap) or ""
        local fmt = M.detect_roadmap_format(root)

        -- Update "Current version" line (supports both tam-alot and tam-bud formats)
        text = text:gsub(
            "(- %*%*Current version:%*%* `)%d+%.%d+%.%d+(`)",
            "%1" .. ver_str .. "%2",
            1
        )
        text = text:gsub(
            "(%*%*Current Corpus Version:%*%* `)%d+%.%d+%.%d+(`)",
            "%1" .. ver_str .. "%2",
            1
        )

        local heading = HISTORY_HEADING_RE:search(text)
        if heading then
            local esc = re.escape(ver_str)
            local row_exists = re.search("^\\|\\s*(?:\\*\\*)?" .. esc .. "(?:\\s+corpus\\*\\*)?\\s*\\|", text, re.M) ~= nil
            if not row_exists then
                local date_str = today or os.date("%Y-%m-%d")
                local summary_text = (summary and summary ~= "") and summary or ("Version " .. ver_str)
                local new_row
                if fmt == "tam-bud" then
                    new_row = string.format("| **%s corpus** | %s | Done (%s) | %s |", ver_str, summary_text, date_str, summary_text)
                else
                    new_row = string.format("| %s | %s | **Done** (%s) |", ver_str, summary_text, date_str)
                end

                local section_start = heading:finish() + 1
                local next_heading = NEXT_HEADING_RE:search(text, section_start)
                local section_end = next_heading and (next_heading:start() - 1) or #text
                local section = text:sub(section_start, section_end)

                local last_row = nil
                for m in ANY_TABLE_ROW_RE:finditer(section) do
                    last_row = m
                end
                if last_row then
                    local at = (section_start - 1) + last_row:finish()
                    text = text:sub(1, at) .. "\n" .. new_row .. text:sub(at + 1)
                end
            end
        end

        assert(posix.write_file(roadmap, text))
    end

    return ver_str
end

-- Read remote_root read-only (if present) to compute the merged version, then
-- write only to local_root.
function M.sync_versions(local_root, remote_root, has_local_changes, has_remote_changes, bump_type, summary)
    bump_type = bump_type or "patch"
    local local_ver = M.read_version(local_root) or { 0, 0, 0 }
    local remote_ver = nil

    if remote_root and posix.is_dir(posix.join(remote_root, "knowledge")) then
        remote_ver = M.read_version(remote_root)
    end
    if not remote_ver and remote_root then
        remote_ver = M.read_version_git(remote_root)
    end

    local merged = M.max(local_ver, remote_ver or { 0, 0, 0 })

    if has_local_changes or has_remote_changes then
        if bump_type == "major" then
            merged = M.bump_major(merged)
        elseif bump_type == "minor" then
            merged = M.bump_minor(merged)
        else
            merged = M.bump_patch(merged)
        end
    end

    local effective_summary = summary
    if (not effective_summary or effective_summary == "") and has_local_changes then
        effective_summary = "Update corpus to " .. M.format(merged)
    end
    M.write_version(local_root, merged, effective_summary)

    return M.format(merged)
end

function M.validate_roadmap_sync(root)
    local ver = M.read_version(root)
    if not ver then
        return false, "knowledge/version missing or invalid"
    end
    local ver_str = M.format(ver)
    local esc = re.escape(ver_str)

    local roadmap = posix.join(root, "ROADMAP.md")
    if not posix.is_file(roadmap) then
        return false, "ROADMAP.md missing"
    end
    local text = posix.read_file(roadmap) or ""

    local has_header = re.search("(?:- \\*\\*Current version:\\*\\*|\\*\\*Current Corpus Version:\\*\\*) `" .. esc .. "`", text) ~= nil
    if not has_header then
        return false, "ROADMAP.md missing current version header for " .. ver_str
    end

    local has_row = re.search("^\\|\\s*(?:\\*\\*)?" .. esc .. "(?:\\s+corpus\\*\\*)?\\s*\\|", text, re.M) ~= nil
    if not has_row then
        return false, "ROADMAP.md missing version row for " .. ver_str
    end

    return true, "OK"
end

return M
