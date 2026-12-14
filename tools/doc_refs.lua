-- doc_refs.lua: find references in tam-alot's guidance that point nowhere.
--
-- The authoring docs began as a copy of tam-bud's and kept naming tools,
-- make targets and files that tam-alot does not have. check-repo runs this
-- so such a reference fails as soon as it is written.
--
-- Scanned: AGENTS.md, README, ROADMAP.md, docs/*.md and docs/templates/*.html.
-- Checked, per line:
--   - `make <target>` in a code span (or an indented README command line)
--     must be a tam-alot Makefile target. When the line mentions tam-bud,
--     the target must be in the tam-bud Makefile instead (skipped without one).
--   - a code span that is a repository path (tools/..., docs/..., src/...,
--     AGENTS.md, ...) must exist in tam-alot, or in tam-bud when the line
--     mentions tam-bud. tam-bud/... and ../tam-bud/... spans must exist in
--     the tam-bud checkout (skipped without one). Lines that name another
--     repository ("the `tamlinux` repository", libtam) are not checked for
--     paths.
--   - a relative Markdown link target must exist relative to its file.
--   - in templates, docs/... and plans/... words in comments must exist.
-- Spans with placeholders (<x>, *, ..., UPPER-CASE names such as PAGE.html)
-- and spans containing spaces other than make commands are not paths.

local posix = require("tam.posix")

local M = {}

M.SCANNED_FILES = { "AGENTS.md", "README", "ROADMAP.md" }
M.SCANNED_DIRS = { { "docs", "%.md$" }, { "docs/templates", "%.html$" } }

-- First segments that make a code span a tam-alot path. src/ and build/
-- belong to tam-bud's layout; naming them unqualified is the drift we catch.
M.PATH_PREFIXES = {
    tools = true, docs = true, knowledge = true, tests = true, plans = true,
    work = true, arch = true, patches = true, ideas = true, reviews = true,
    bugs = true, src = true,
}
M.TOP_FILE_EXT = { md = true, lua = true, tsv = true, json = true, inc = true }

local function makefile_targets(path)
    local text = posix.read_file(path)
    if not text then return nil end
    local targets = {}
    for line in text:gmatch("[^\n]+") do
        if not line:match("^[\t#]") and not line:match("^%s*[%w_]+%s*[:?+]?=") then
            local names = line:match("^([%w%._%-%s]+):")
            if names and not line:match("^[^:]*:=") then
                for name in names:gmatch("%S+") do targets[name] = true end
            end
        end
    end
    return targets
end

local function is_placeholder(span)
    if span:find("[<>%*{}%$]") or span:find("...", 1, true) or span:find("\226\128\166") then
        return true
    end
    for seg in span:gmatch("[^/]+") do
        local stem, ext = seg:match("^(.-)%.(%w+)$")
        stem = stem or seg
        -- UPPER-CASE names stand for something: PAGE.html, SUBJECT, TOPIC.
        -- Real upper-case files that matter (AI_PROVENANCE.md) carry .md.
        if stem:match("^[%u_%-]+$") and (ext == nil or ext == "html") then
            return true
        end
    end
    return false
end

-- Classify a code span. Returns kind ("make", "path", "bud-path") and value.
function M.classify(span)
    span = span:gsub("^%s+", ""):gsub("%s+$", "")
    local target = span:match("^make%s+([%w%._%-]+)")
    if target and not target:find("=", 1, true) then return "make", target end
    if span:find("%s") then return nil end
    -- Drop a trailing :line, #anchor or punctuation.
    span = span:gsub("#.*$", ""):gsub(":%d+$", ""):gsub("[%.,;:]$", "")
    if span == "" or is_placeholder(span) then return nil end
    local bud_rel = span:match("^%.%./tam%-bud/(.+)$") or span:match("^tam%-bud/(.+)$")
    if bud_rel then return "bud-path", bud_rel end
    if span:find("://", 1, true) or span:sub(1, 1) == "/" or span:sub(1, 2) == ".." then
        return nil
    end
    local first = span:match("^([^/]+)/")
    if first and M.PATH_PREFIXES[first] then return "path", span end
    if not first then
        local ext = span:match("%.(%w+)$")
        if ext and M.TOP_FILE_EXT[ext] and span:match("^[%u_%-]+%.%w+$") then
            return "path", span
        end
    end
    return nil
end

local function list_files(root)
    local files = {}
    for _, rel in ipairs(M.SCANNED_FILES) do
        if posix.is_file(posix.join(root, rel)) then files[#files + 1] = rel end
    end
    for _, spec in ipairs(M.SCANNED_DIRS) do
        local names = posix.listdir(posix.join(root, spec[1])) or {}
        table.sort(names)
        for _, name in ipairs(names) do
            local rel = spec[1] .. "/" .. name
            if name:match(spec[2]) and posix.is_file(posix.join(root, rel)) then
                files[#files + 1] = rel
            end
        end
    end
    return files
end

-- Check one file's text. ctx = { root, bud, targets, bud_targets }.
-- Returns findings as "file:line: message" strings.
function M.check_text(rel, text, ctx)
    local findings = {}
    local function add(n, msg) findings[#findings + 1] = string.format("%s:%d: %s", rel, n, msg) end
    local dir = posix.dirname(rel)
    if dir == "" then dir = "." end
    local is_template = rel:match("%.html$") ~= nil
    local in_fence = false
    local n = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local mentions_bud = line:lower():find("tam-bud", 1, true) ~= nil
        local other_repo = false
        for name in line:gmatch("`([%w%-]+)` repositor") do
            if name ~= "tam-alot" and name ~= "tam-bud" then other_repo = true end
        end
        if line:find("libtam", 1, true) then other_repo = true end
        local function check_make(target)
            if ctx.targets[target] then
                return
            elseif mentions_bud then
                if ctx.bud_targets and not ctx.bud_targets[target] then
                    add(n, "`make " .. target .. "` is in neither tam-alot's nor tam-bud's Makefile")
                end
            elseif not ctx.targets[target] then
                add(n, "`make " .. target .. "` is not a tam-alot Makefile target"
                    .. " (say tam-bud on the line if it runs there)")
            end
        end
        local function check_span(span)
            local kind, value = M.classify(span)
            if kind == "make" then
                check_make(value)
            elseif kind == "path" and not other_repo then
                if not posix.exists(posix.join(ctx.root, value)) then
                    if not mentions_bud then
                        add(n, "`" .. value .. "` does not exist in tam-alot"
                            .. " (write tam-bud/" .. value .. " if it lives there)")
                    elseif ctx.bud and not posix.exists(posix.join(ctx.bud, value)) then
                        add(n, "`" .. value .. "` exists in neither tam-alot nor tam-bud")
                    end
                end
            elseif kind == "bud-path" and ctx.bud then
                if not posix.exists(posix.join(ctx.bud, value)) then
                    add(n, "`tam-bud/" .. value .. "` does not exist in tam-bud")
                end
            end
        end

        if line:match("^%s*```") then
            in_fence = not in_fence
        elseif in_fence then
            -- Fenced blocks hold examples; check only make commands in them.
            local target = line:match("^%s*make%s+([%w%._%-]+)")
            if target and not target:find("=", 1, true) then check_make(target) end
        elseif rel == "README" then
            local target = line:match("^%s+make%s+([%w%._%-]+)")
            if target and not target:find("=", 1, true) then check_make(target) end
        elseif is_template then
            for word in line:gmatch("[%w%._/%-]+") do
                if word:match("^docs/") or word:match("^plans/") then
                    check_span(word)
                end
            end
        else
            for span in line:gmatch("`([^`]+)`") do check_span(span) end
            for target in line:gmatch("%]%(([^%)%s]+)%)") do
                if not target:find("^%a[%w+.-]*:") and target:sub(1, 1) ~= "#" then
                    local path = target:gsub("#.*$", "")
                    if path ~= "" and not is_placeholder(path)
                        and not posix.exists(posix.join(ctx.root, dir, path)) then
                        add(n, "link target " .. path .. " does not exist")
                    end
                end
            end
        end
    end
    return findings
end

-- Check tam-alot at root; bud is the tam-bud checkout or nil.
function M.check(root, bud)
    local ctx = {
        root = root,
        bud = bud,
        targets = makefile_targets(posix.join(root, "Makefile")) or {},
        bud_targets = bud and makefile_targets(posix.join(bud, "Makefile")) or nil,
    }
    local findings = {}
    for _, rel in ipairs(list_files(root)) do
        local text = posix.read_file(posix.join(root, rel)) or ""
        for _, f in ipairs(M.check_text(rel, text, ctx)) do findings[#findings + 1] = f end
    end
    return findings
end

return M
