#!/usr/bin/env luajit
-- build-archwiki-tam.lua: Pre-process arch-wiki-docs and arch-wiki-lite into compact tam-pager HTML.
--
-- Takes arch-wiki-docs (archive or html/en directory) and arch-wiki-lite
-- (archive or text directory), applies any curated link-mend patches from
-- patches/arch-wiki-docs/, strips HTML tags unsupported by tam's pager,
-- resolves/repairs internal wiki links, rewrites unresolvable links to
-- tam:archwiki:broken?target=...&from=..., and writes the result to
-- /usr/share/doc/arch-wiki/tam/ (or --output).

local script_source = debug.getinfo(1, "S").source:match("^@(.*)$") or (arg and arg[0]) or "."
local script_dir = script_source:match("^(.*)/[^/]+$") or "."
local tam_bud_src = os.getenv("TAM_BUD_SRC")
local fallback_lib = (tam_bud_src and tam_bud_src ~= "")
    and (tam_bud_src .. "/tools/lib")
    or (script_dir .. "/../../tam-bud/tools/lib")
package.path = script_dir .. "/lib/?.lua;" .. fallback_lib .. "/?.lua;" .. package.path

local ffi = require("ffi")
local bit = require("bit")
local posix = require("posix")
local re = require("re")
local json = require("json")
local html = require("html")
local gzip = require("gzip")
local proc = require("proc")
local cli = require("cli")

local C = posix.C
local SCRIPT_PATH = posix.realpath(script_source) or posix.abspath(script_source)
local ROOT = posix.dirname(posix.dirname(SCRIPT_PATH))

local M = {}

M.ALLOWED_VOID_TAGS = { br = true, hr = true }
M.ALLOWED_BLOCK_TAGS = {
    h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true,
    p = true, blockquote = true, pre = true,
    ul = true, ol = true, li = true, dl = true, dt = true, dd = true,
    table = true, thead = true, tbody = true, tfoot = true, tr = true, th = true, td = true,
    aside = true,
}
M.ALLOWED_INLINE_TAGS = {
    code = true, strong = true, b = true, em = true, i = true, dfn = true, a = true,
}
M.SKIP_SUBTREE_TAGS = {
    script = true, style = true, svg = true, button = true,
    figure = true, figcaption = true, nav = true, noscript = true,
}
M.END_MARKERS = {
    '<div id="catlinks"',
    '<div class="printfooter"',
    '<footer',
    '</main>',
    '</body>',
}

local HEX_HASH_RE = re.compile("^[0-9a-f]{32}$")
local TITLE_RE = re.compile("<title[^>]*>(.*?)</title>", bit.bor(re.I, re.S))
local REL_EN_RE = re.compile("^(?:\\.\\./)+en/(.+)$")
local MULTI_NL_RE = re.compile("\n{3,}")

local function strip(s)
    return (s:match("^%s*(.-)%s*$"))
end

local function ends_with(s, suffix)
    return #s >= #suffix and s:sub(-#suffix) == suffix
end

local function starts_with(s, prefix)
    return #s >= #prefix and s:sub(1, #prefix) == prefix
end

local function url_quote(s)
    return (s:gsub("([^A-Za-z0-9%-%._~])", function(c)
        return string.format("%%%02X", c:byte())
    end))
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

function M.is_archive(path)
    if not posix.is_file(path) then return false end
    local name = posix.basename(path)
    return ends_with(name, ".pkg.tar.zst")
        or ends_with(name, ".pkg.tar.xz")
        or ends_with(name, ".pkg.tar.gz")
        or ends_with(name, ".tar.zst")
        or ends_with(name, ".tar.gz")
        or ends_with(name, ".tar.xz")
        or ends_with(name, ".tar")
end

-- Streaming POSIX ustar/PAX/GNU tar reader fed by /usr/bin/bsdtar -cf -
local function parse_tar_octal(field)
    local first = field:byte(1)
    if first and bit.band(first, 0x80) ~= 0 then
        -- GNU base-256 size encoding
        local val = bit.band(first, 0x7f)
        for i = 2, #field do
            val = val * 256 + field:byte(i)
        end
        return val
    end
    local s = field:match("^%s*([0-7]+)")
    return s and tonumber(s, 8) or 0
end

local function trim_nul(s)
    local z = s:find("\0", 1, true)
    return z and s:sub(1, z - 1) or s
end

local function parse_pax_headers(data)
    local out = {}
    local pos = 1
    local len = #data
    while pos <= len do
        local sp = data:find(" ", pos, true)
        if not sp then break end
        local rec_len = tonumber(data:sub(pos, sp - 1))
        if not rec_len or rec_len <= 0 then break end
        local rec = data:sub(sp + 1, pos + rec_len - 1)
        if rec:sub(-1) == "\n" then rec = rec:sub(1, -2) end
        local eq = rec:find("=", 1, true)
        if eq then
            out[rec:sub(1, eq - 1)] = rec:sub(eq + 1)
        end
        pos = pos + rec_len
    end
    return out
end

local function read_exact_fd(fd, n, buf_state)
    local chunks = {}
    local need = n
    while need > 0 do
        if buf_state.pos <= buf_state.len then
            local avail = buf_state.len - buf_state.pos + 1
            local take = math.min(avail, need)
            chunks[#chunks + 1] = buf_state.data:sub(buf_state.pos, buf_state.pos + take - 1)
            buf_state.pos = buf_state.pos + take
            need = need - take
        else
            local r = tonumber(C.read(fd, buf_state.cbuf, 65536))
            if r > 0 then
                buf_state.data = ffi.string(buf_state.cbuf, r)
                buf_state.pos = 1
                buf_state.len = r
            elseif r == 0 then
                break
            elseif ffi.errno() ~= posix.EINTR then
                break
            end
        end
    end
    local s = table.concat(chunks)
    if #s < n then return nil end
    return s
end

local function skip_exact_fd(fd, n, buf_state)
    local need = n
    while need > 0 do
        if buf_state.pos <= buf_state.len then
            local avail = buf_state.len - buf_state.pos + 1
            local take = math.min(avail, need)
            buf_state.pos = buf_state.pos + take
            need = need - take
        else
            local r = tonumber(C.read(fd, buf_state.cbuf, 65536))
            if r > 0 then
                buf_state.data = ffi.string(buf_state.cbuf, r)
                buf_state.pos = 1
                buf_state.len = r
            elseif r == 0 then
                return false
            elseif ffi.errno() ~= posix.EINTR then
                return false
            end
        end
    end
    return true
end

local function has_unsafe_rel(rel)
    if rel == "" or rel == "." or rel:sub(1, 1) == "/" then
        return true
    end
    for seg in rel:gmatch("[^/]+") do
        if seg == ".." then return true end
    end
    return false
end

function M.extract_archive_prefix(archive, prefix, dest_dir)
    local fd = C.open(archive, bit.bor(posix.O_RDONLY, posix.O_NOFOLLOW), 0)
    if fd < 0 then
        error("failed to open archive " .. archive .. ": " .. posix.strerror())
    end

    local out_pipe = ffi.new("int[2]")
    local err_pipe = ffi.new("int[2]")
    if C.pipe(out_pipe) ~= 0 then
        C.close(fd)
        error("pipe failed: " .. posix.strerror())
    end
    if C.pipe(err_pipe) ~= 0 then
        C.close(fd)
        C.close(out_pipe[0]); C.close(out_pipe[1])
        error("pipe failed: " .. posix.strerror())
    end

    local pid = C.fork()
    if pid < 0 then
        C.close(fd)
        C.close(out_pipe[0]); C.close(out_pipe[1])
        C.close(err_pipe[0]); C.close(err_pipe[1])
        error("fork failed: " .. posix.strerror())
    elseif pid == 0 then
        C.close(out_pipe[0])
        C.close(err_pipe[0])
        C.dup2(out_pipe[1], 1)
        C.dup2(err_pipe[1], 2)
        C.close(out_pipe[1])
        C.close(err_pipe[1])
        local arg_list = { "/usr/bin/bsdtar", "-cf", "-", "@/proc/self/fd/" .. tostring(fd) }
        local cargv = ffi.new("char*[5]")
        local keep = {}
        for i = 1, 4 do
            local s = arg_list[i]
            local b = ffi.new("char[?]", #s + 1)
            ffi.copy(b, s)
            keep[i] = b
            cargv[i - 1] = b
        end
        cargv[4] = nil
        C.execv("/usr/bin/bsdtar", cargv)
        C._exit(127)
    end

    C.close(out_pipe[1])
    C.close(err_pipe[1])
    C.close(fd)

    local count = 0
    local ZERO_BLOCK = string.rep("\0", 512)
    local buf_state = { cbuf = ffi.new("char[65536]"), data = "", pos = 1, len = 0 }
    local pax_next = nil
    local pax_global = {}
    local gnu_longname = nil

    local ok, err = pcall(function()
        while true do
            local hdr = read_exact_fd(out_pipe[0], 512, buf_state)
            if not hdr or hdr == ZERO_BLOCK then break end

            local raw_name = trim_nul(hdr:sub(1, 100))
            local size = parse_tar_octal(hdr:sub(125, 136))
            local typeflag = hdr:sub(157, 157)
            local ustar_prefix = trim_nul(hdr:sub(346, 500))
            local name = (ustar_prefix ~= "") and (ustar_prefix .. "/" .. raw_name) or raw_name

            local pad = (512 - (size % 512)) % 512

            if typeflag == "x" then
                local body = read_exact_fd(out_pipe[0], size, buf_state) or ""
                if pad > 0 then skip_exact_fd(out_pipe[0], pad, buf_state) end
                pax_next = parse_pax_headers(body)
            elseif typeflag == "g" then
                local body = read_exact_fd(out_pipe[0], size, buf_state) or ""
                if pad > 0 then skip_exact_fd(out_pipe[0], pad, buf_state) end
                for k, v in pairs(parse_pax_headers(body)) do pax_global[k] = v end
            elseif typeflag == "L" then
                local body = read_exact_fd(out_pipe[0], size, buf_state) or ""
                if pad > 0 then skip_exact_fd(out_pipe[0], pad, buf_state) end
                gnu_longname = trim_nul(body)
            else
                if pax_global.path then name = pax_global.path end
                if pax_next then
                    if pax_next.path then name = pax_next.path end
                    if pax_next.size then size = tonumber(pax_next.size) or size; pad = (512 - (size % 512)) % 512 end
                    pax_next = nil
                end
                if gnu_longname then
                    name = gnu_longname
                    gnu_longname = nil
                end

                if starts_with(name, "./") then
                    name = name:sub(3)
                end

                local is_reg = (typeflag == "0" or typeflag == "\0")
                local extract = false
                local rel = nil
                if is_reg and starts_with(name, prefix) then
                    rel = name:sub(#prefix + 1)
                    if not has_unsafe_rel(rel) then
                        extract = true
                    end
                end

                if extract then
                    local target = posix.join(dest_dir, rel)
                    posix.makedirs(posix.dirname(target))
                    local f = assert(io.open(target, "wb"))
                    local rem = size
                    while rem > 0 do
                        local chunk_sz = math.min(rem, 65536)
                        local chunk = read_exact_fd(out_pipe[0], chunk_sz, buf_state)
                        if not chunk then break end
                        f:write(chunk)
                        rem = rem - #chunk
                    end
                    f:close()
                    if pad > 0 then skip_exact_fd(out_pipe[0], pad, buf_state) end
                    count = count + 1
                else
                    if size + pad > 0 then
                        skip_exact_fd(out_pipe[0], size + pad, buf_state)
                    end
                end
            end
        end
    end)

    C.close(out_pipe[0])

    local err_chunks = {}
    local ebuf = ffi.new("char[4096]")
    while true do
        local r = tonumber(C.read(err_pipe[0], ebuf, 4096))
        if r > 0 then
            err_chunks[#err_chunks + 1] = ffi.string(ebuf, r)
        elseif r == 0 or (r < 0 and ffi.errno() ~= posix.EINTR) then
            break
        end
    end
    C.close(err_pipe[0])

    local st = ffi.new("int[1]")
    while C.waitpid(pid, st, 0) < 0 and ffi.errno() == posix.EINTR do end
    local exit_code = bit.rshift(bit.band(st[0], 0xff00), 8)

    if not ok then error(err, 0) end
    if exit_code ~= 0 then
        error("bsdtar failed on " .. archive .. ": " .. table.concat(err_chunks))
    end
    return count
end

function M.load_archwiki_lite(lite_path, scratch)
    local lite_dir
    if M.is_archive(lite_path) then
        lite_dir = posix.join(scratch, "lite")
        posix.makedirs(lite_dir)
        M.extract_archive_prefix(lite_path, "usr/share/doc/arch-wiki/text/", lite_dir)
    else
        lite_dir = lite_path
        local nested = posix.join(lite_dir, "usr/share/doc/arch-wiki/text")
        if posix.is_dir(nested) then
            lite_dir = nested
        end
    end

    local index_file = posix.join(lite_dir, "index")
    local text_gz = posix.join(lite_dir, "arch-wiki.txt.gz")
    local text_plain = posix.join(lite_dir, "arch-wiki.txt")

    if not posix.is_file(index_file) then
        return {}
    end

    local id_to_slug = {}
    local idx_text = posix.read_file(index_file) or ""
    for _, line in ipairs(splitlines(idx_text)) do
        local key, doc_id = line:match("^(.*) ([^ ]+)$")
        if key and starts_with(key, "en/") then
            id_to_slug[doc_id] = key:sub(4)
        end
    end

    local pages = {}
    for _, slug in pairs(id_to_slug) do
        pages[slug] = {}
    end

    local body_text
    if posix.is_file(text_gz) then
        body_text = assert(gzip.read_file(text_gz))
    elseif posix.is_file(text_plain) then
        body_text = posix.read_file(text_plain) or ""
    else
        return pages
    end

    for _, raw_line in ipairs(splitlines(body_text)) do
        local colon = raw_line:find(":", 1, true)
        if colon then
            local doc_id = raw_line:sub(1, colon - 1)
            local slug = id_to_slug[doc_id]
            if slug then
                local content = raw_line:sub(colon + 1)
                local cleaned = strip(content:gsub("@@b", ""):gsub("@@w", ""):gsub("@@u", ""))
                if cleaned ~= "" then
                    local list = pages[slug]
                    list[#list + 1] = cleaned
                end
            end
        end
    end

    return pages
end

function M.apply_patches(en_dir, patches_dir)
    if not patches_dir or not posix.is_dir(patches_dir) then
        return {}
    end
    local applied = {}
    local entries = posix.listdir(patches_dir) or {}
    for i = 1, #entries do
        local name = entries[i]
        if ends_with(name, ".patch") then
            local patch_file = posix.join(patches_dir, name)
            local ok = false
            local last_res = nil
            for _, strip_opt in ipairs({ "-p1", "-p0" }) do
                local res = proc.run(
                    { "patch", strip_opt, "--batch", "--forward", "-i", patch_file },
                    { cwd = en_dir, capture = true }
                )
                last_res = res
                if res.code == 0 then
                    applied[#applied + 1] = name
                    ok = true
                    break
                end
            end
            if not ok then
                local msg = (last_res and last_res.stderr ~= "") and last_res.stderr or (last_res and last_res.stdout or "")
                error("Failed to apply patch " .. name .. ": " .. msg)
            end
        end
    end
    return applied
end

function M.extract_title_and_body(raw_html, fallback_slug)
    local title
    local m = TITLE_RE:search(raw_html)
    if m then
        title = strip(html.unescape(m:group(1)))
        if ends_with(title, " - ArchWiki") then
            title = strip(title:sub(1, -#(" - ArchWiki") - 1))
        end
    else
        title = fallback_slug:gsub("_", " ")
    end

    local start = 1
    local start_markers = {
        '<div class="mw-content-ltr mw-parser-output"',
        '<div id="mw-content-text"',
        "<body",
    }
    for i = 1, #start_markers do
        local idx = raw_html:find(start_markers[i], 1, true)
        if idx then
            local gt = raw_html:find(">", idx, true)
            if gt then
                start = gt + 1
                break
            end
        end
    end

    local finish = #raw_html
    for i = 1, #M.END_MARKERS do
        local idx = raw_html:find(M.END_MARKERS[i], start, true)
        if idx and (idx - 1) < finish then
            finish = idx - 1
        end
    end

    return title, raw_html:sub(start, finish)
end

-- TamHTMLSanitizer: Strip unsupported MediaWiki HTML and collect links + fragment IDs.
local TamHTMLSanitizer = {}
TamHTMLSanitizer.__index = TamHTMLSanitizer

function TamHTMLSanitizer.new()
    return setmetatable({
        out = {},
        skip_depth = 0,
        skip_stack = {},
        div_stack = {},
        ids = {},
        links = {}, -- list of { idx, raw_href, title_attr }
    }, TamHTMLSanitizer)
end

local function attrs_to_map(attrs)
    local map = {}
    for i = 1, #attrs do
        map[attrs[i][1]] = attrs[i][2] or ""
    end
    return map
end

local HEADING_OR_ITEM_TAGS = {
    h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, li = true, dt = true,
}

function TamHTMLSanitizer:_emit_attrs(tag, attrs)
    local attr_map = attrs_to_map(attrs)
    if attr_map.id and attr_map.id ~= "" then
        self.ids[attr_map.id] = true
    end
    if tag == "a" and attr_map.name and attr_map.name ~= "" then
        self.ids[attr_map.name] = true
    end

    if HEADING_OR_ITEM_TAGS[tag] then
        if attr_map.id and attr_map.id ~= "" then
            self.out[#self.out + 1] = ' id="' .. html.escape(attr_map.id, true) .. '"'
        end
    elseif tag == "p" then
        local align = (attr_map.align or ""):lower()
        if align == "left" or align == "center" or align == "right" then
            self.out[#self.out + 1] = ' align="' .. align .. '"'
        end
    elseif tag == "th" or tag == "td" then
        local colspan = attr_map.colspan or ""
        if colspan:match("^%d+$") then
            local n = tonumber(colspan)
            if n and n >= 1 and n <= 64 then
                self.out[#self.out + 1] = ' colspan="' .. colspan .. '"'
            end
        end
    elseif tag == "a" then
        if attr_map.id and attr_map.id ~= "" then
            self.out[#self.out + 1] = ' id="' .. html.escape(attr_map.id, true) .. '"'
        end
        if attr_map.name and attr_map.name ~= "" then
            self.out[#self.out + 1] = ' name="' .. html.escape(attr_map.name, true) .. '"'
        end
        if attr_map.href ~= nil then
            local href_val = attr_map.href
            local title_val = attr_map.title or ""
            local idx = #self.out + 1
            self.out[idx] = ' href="' .. html.escape(href_val, true) .. '"'
            self.links[#self.links + 1] = { idx, href_val, title_val }
        end
    end
end

local SKIP_VOID_EXTRA = { img = true, meta = true, link = true, input = true }

function TamHTMLSanitizer:handle_starttag(tag, attrs)
    local t = tag:lower()
    if self.skip_depth > 0 then
        if not M.ALLOWED_VOID_TAGS[t] and not SKIP_VOID_EXTRA[t] then
            self.skip_depth = self.skip_depth + 1
            self.skip_stack[#self.skip_stack + 1] = t
        end
        return
    end

    local attr_map = attrs_to_map(attrs)
    local cls = attr_map.class or ""
    local cls_tokens = {}
    for tok in cls:gmatch("%S+") do
        cls_tokens[tok] = true
    end
    local elem_id = attr_map.id or ""

    if M.SKIP_SUBTREE_TAGS[t] then
        self.skip_depth = 1
        self.skip_stack[#self.skip_stack + 1] = t
        return
    end

    if cls_tokens["mw-editsection"]
        or cls_tokens["navbox"]
        or cls_tokens["mw-indicators"]
        or cls_tokens["printfooter"]
        or elem_id == "toc"
        or elem_id == "catlinks"
    then
        self.skip_depth = 1
        self.skip_stack[#self.skip_stack + 1] = t
        return
    end

    if t == "div" then
        if cls_tokens["archwiki-template-box"] then
            local aside_cls
            if cls_tokens["archwiki-template-box-warning"] then
                aside_cls = "caution"
            elseif cls_tokens["archwiki-template-box-tip"] then
                aside_cls = "tip"
            else
                aside_cls = "note"
            end
            self.div_stack[#self.div_stack + 1] = "aside"
            self.out[#self.out + 1] = '<aside class="' .. aside_cls .. '">'
            return
        end
        self.div_stack[#self.div_stack + 1] = false
        if elem_id ~= "" then
            self.ids[elem_id] = true
            self.out[#self.out + 1] = '<a id="' .. html.escape(elem_id, true) .. '"></a>'
        end
        return
    end

    if t == "span" then
        if elem_id ~= "" then
            self.ids[elem_id] = true
            self.out[#self.out + 1] = '<a id="' .. html.escape(elem_id, true) .. '"></a>'
        end
        return
    end

    if M.ALLOWED_VOID_TAGS[t] then
        self.out[#self.out + 1] = "<" .. t .. ">"
        return
    end

    if M.ALLOWED_BLOCK_TAGS[t] or M.ALLOWED_INLINE_TAGS[t] then
        self.out[#self.out + 1] = "<" .. t
        self:_emit_attrs(t, attrs)
        self.out[#self.out + 1] = ">"
        return
    end

    -- Any other unknown tag is unwrapped, preserving its id anchor if present.
    if elem_id ~= "" then
        self.ids[elem_id] = true
        self.out[#self.out + 1] = '<a id="' .. html.escape(elem_id, true) .. '"></a>'
    end
end

function TamHTMLSanitizer:handle_endtag(tag)
    local t = tag:lower()
    if self.skip_depth > 0 then
        local n = #self.skip_stack
        if n > 0 and self.skip_stack[n] == t then
            self.skip_stack[n] = nil
            self.skip_depth = self.skip_depth - 1
        else
            local found = false
            for i = n, 1, -1 do
                if self.skip_stack[i] == t then
                    found = true
                    break
                end
            end
            if found then
                while #self.skip_stack > 0 do
                    local popped = table.remove(self.skip_stack)
                    self.skip_depth = self.skip_depth - 1
                    if popped == t then break end
                end
            end
        end
        return
    end

    if t == "div" then
        if #self.div_stack > 0 then
            local kind = table.remove(self.div_stack)
            if kind == "aside" then
                self.out[#self.out + 1] = "</aside>"
            end
        end
        return
    end

    if M.ALLOWED_BLOCK_TAGS[t] or M.ALLOWED_INLINE_TAGS[t] then
        self.out[#self.out + 1] = "</" .. t .. ">"
    end
end

function TamHTMLSanitizer:handle_data(data)
    if self.skip_depth == 0 then
        self.out[#self.out + 1] = html.escape(data, false)
    end
end

M.TamHTMLSanitizer = TamHTMLSanitizer

function M.normalize_punct(text)
    return (text:lower():gsub("[^a-z0-9/]", ""))
end

-- Ratcliff/Obershelp Gestalt pattern matching (matching Python difflib.SequenceMatcher.ratio)
local function sequence_matcher_ratio(a, b, cutoff)
    local la, lb = #a, #b
    local total = la + lb
    if total == 0 then return 1.0 end
    if cutoff then
        local real_quick = (2.0 * math.min(la, lb)) / total
        if real_quick < cutoff then return 0.0 end
        -- Quick ratio upper bound via byte frequency intersection
        local counts = {}
        for i = 1, lb do
            local c = b:byte(i)
            counts[c] = (counts[c] or 0) + 1
        end
        local matches = 0
        for i = 1, la do
            local c = a:byte(i)
            local n = counts[c]
            if n and n > 0 then
                matches = matches + 1
                counts[c] = n - 1
            end
        end
        if (2.0 * matches) / total < cutoff then return 0.0 end
    end

    -- Build index of byte positions in b
    local b2j = {}
    for j = 1, lb do
        local c = b:byte(j)
        local list = b2j[c]
        if list then
            list[#list + 1] = j
        else
            b2j[c] = { j }
        end
    end

    local function find_longest_match(alo, ahi, blo, bhi)
        local besti, bestj, bestsize = alo, blo, 0
        local j2len = {}
        for i = alo, ahi do
            local newj2len = {}
            local positions = b2j[a:byte(i)]
            if positions then
                for p = 1, #positions do
                    local j = positions[p]
                    if j >= blo then
                        if j > bhi then break end
                        local k = (j2len[j - 1] or 0) + 1
                        newj2len[j] = k
                        if k > bestsize then
                            besti = i - k + 1
                            bestj = j - k + 1
                            bestsize = k
                        end
                    end
                end
            end
            j2len = newj2len
        end
        return besti, bestj, bestsize
    end

    local matched = 0
    local queue = { { 1, la, 1, lb } }
    local qhead = 1
    while qhead <= #queue do
        local item = queue[qhead]
        qhead = qhead + 1
        local alo, ahi, blo, bhi = item[1], item[2], item[3], item[4]
        local i, j, k = find_longest_match(alo, ahi, blo, bhi)
        if k > 0 then
            matched = matched + k
            if alo < i and blo < j then
                queue[#queue + 1] = { alo, i - 1, blo, j - 1 }
            end
            if i + k <= ahi and j + k <= bhi then
                queue[#queue + 1] = { i + k, ahi, j + k, bhi }
            end
        end
    end
    return (2.0 * matched) / total
end

local function get_close_match(word, possibilities, cutoff)
    local best_score = cutoff
    local best_word = nil
    for i = 1, #possibilities do
        local cand = possibilities[i]
        local r = sequence_matcher_ratio(word, cand, best_score)
        if r >= best_score then
            if best_word == nil or r > best_score then
                best_score = r
                best_word = cand
            end
        end
    end
    return best_word
end

-- LinkResolver: Resolve and mend internal Arch Wiki links across all English pages.
local LinkResolver = {}
LinkResolver.__index = LinkResolver

function LinkResolver.new(pages)
    local all_slugs = {}
    for slug in pairs(pages) do
        all_slugs[#all_slugs + 1] = slug
    end
    table.sort(all_slugs)

    local lower_map = {}
    local punct_map = {}
    local base_map = {}
    local id_lower_map = {}

    for i = 1, #all_slugs do
        local slug = all_slugs[i]
        local ids = pages[slug]
        local lslug = slug:lower()
        if lower_map[lslug] == nil then lower_map[lslug] = slug end
        local pslug = M.normalize_punct(slug)
        if punct_map[pslug] == nil then punct_map[pslug] = slug end
        local base = (slug:match("([^/]+)$") or slug):lower()
        local blist = base_map[base]
        if not blist then
            base_map[base] = { slug }
        else
            blist[#blist + 1] = slug
        end
        local imap = {}
        for id in pairs(ids) do
            imap[id:lower()] = id
        end
        id_lower_map[slug] = imap
    end

    return setmetatable({
        pages = pages,
        all_slugs = all_slugs,
        lower_map = lower_map,
        punct_map = punct_map,
        base_map = base_map,
        id_lower_map = id_lower_map,
    }, LinkResolver)
end

function LinkResolver:_resolve_fragment(target_slug, frag)
    if not frag or frag == "" then return "" end
    local ids = self.pages[target_slug]
    if ids and ids[frag] then
        return "#" .. frag
    end
    local imap = self.id_lower_map[target_slug]
    local low = imap and imap[frag:lower()]
    if low then
        return "#" .. low
    end
    return "#" .. frag
end

local EXTERNAL_PREFIXES = {
    "http://", "https://", "mailto:", "irc://", "man:", "tam:", "info:",
}
local SPECIAL_PREFIXES = { "Special:", "File:", "MediaWiki:" }

function LinkResolver:resolve(source_slug, raw_href, title_attr)
    title_attr = title_attr or ""
    if not raw_href or raw_href == "" then
        return raw_href, nil
    end

    for i = 1, #EXTERNAL_PREFIXES do
        if starts_with(raw_href, EXTERNAL_PREFIXES[i]) then
            return raw_href, nil
        end
    end

    if raw_href:sub(1, 1) == "#" then
        return self:_resolve_fragment(source_slug, raw_href:sub(2)), nil
    end

    local path_part, frag
    local hash = raw_href:find("#", 1, true)
    if hash then
        path_part = raw_href:sub(1, hash - 1)
        frag = raw_href:sub(hash + 1)
    else
        path_part = raw_href
        frag = ""
    end

    path_part = strip(html.unquote(path_part))
    if path_part == "" then
        return self:_resolve_fragment(source_slug, frag), nil
    end

    local is_special = path_part:sub(1, 1) == "/"
    if not is_special then
        for i = 1, #SPECIAL_PREFIXES do
            if starts_with(path_part, SPECIAL_PREFIXES[i]) then
                is_special = true
                break
            end
        end
    end
    if is_special then
        return "tam:archwiki:broken?target=" .. url_quote(raw_href) .. "&from=" .. url_quote(source_slug), "broken"
    end

    -- Resolve relative path against source_slug's directory
    local source_dir = source_slug:match("^(.*)/[^/]+$") or ""
    local cand
    local m = REL_EN_RE:match(path_part)
    if m then
        cand = m:group(1)
    else
        local joined = (source_dir ~= "") and (source_dir .. "/" .. path_part) or path_part
        cand = posix.normpath(joined)
        if starts_with(cand, "en/") then
            cand = cand:sub(4)
        end
    end

    if ends_with(cand, ".html") then
        cand = cand:sub(1, -6)
    end
    cand = cand:gsub(" ", "_"):gsub("^/+", ""):gsub("/+$", "")

    -- 1. Exact match
    if self.pages[cand] then
        return "archwiki:" .. cand .. self:_resolve_fragment(cand, frag), nil
    end

    -- 2. Case-insensitive match
    local ltarget = self.lower_map[cand:lower()]
    if ltarget then
        return "archwiki:" .. ltarget .. self:_resolve_fragment(ltarget, frag), "repaired"
    end

    -- 3. Title attribute match
    if title_attr ~= "" then
        local tcand = strip(title_attr):gsub(" ", "_")
        if self.pages[tcand] then
            return "archwiki:" .. tcand .. self:_resolve_fragment(tcand, frag), "repaired"
        end
        local lt = self.lower_map[tcand:lower()]
        if lt then
            return "archwiki:" .. lt .. self:_resolve_fragment(lt, frag), "repaired"
        end
    end

    -- 4. Normalized punctuation match
    local ptarget = self.punct_map[M.normalize_punct(cand)]
    if ptarget then
        return "archwiki:" .. ptarget .. self:_resolve_fragment(ptarget, frag), "repaired"
    end

    -- 5. Unique basename match
    local base = (cand:match("([^/]+)$") or cand):lower()
    local blist = self.base_map[base]
    if blist and #blist == 1 then
        local target = blist[1]
        return "archwiki:" .. target .. self:_resolve_fragment(target, frag), "repaired"
    end

    -- 6. High-confidence fuzzy match
    local fuzzy = get_close_match(cand, self.all_slugs, 0.88)
    if fuzzy then
        return "archwiki:" .. fuzzy .. self:_resolve_fragment(fuzzy, frag), "repaired"
    end

    -- 7. Unresolvable -> broken-page link
    local broken_href = "tam:archwiki:broken?target=" .. url_quote(raw_href) .. "&from=" .. url_quote(source_slug)
    return broken_href, "broken"
end

M.LinkResolver = LinkResolver

function M.find_en_dir(docs_path, scratch)
    if M.is_archive(docs_path) then
        local en_dir = posix.join(scratch, "docs/en")
        posix.makedirs(en_dir)
        local count = M.extract_archive_prefix(docs_path, "usr/share/doc/arch-wiki/html/en/", en_dir)
        if count == 0 then
            error("No usr/share/doc/arch-wiki/html/en/ files found in " .. docs_path)
        end
        return en_dir
    end

    local src
    local opt1 = posix.join(docs_path, "usr/share/doc/arch-wiki/html/en")
    local opt2 = posix.join(docs_path, "html/en")
    if posix.is_dir(opt1) then
        src = opt1
    elseif posix.is_dir(opt2) then
        src = opt2
    else
        src = docs_path
    end

    -- Copy to scratch so patches never mutate input dir
    local en_dir = posix.join(scratch, "docs/en")
    local ok, err = posix.copytree(src, en_dir)
    if not ok then
        error("copytree failed: " .. tostring(err))
    end
    return en_dir
end

function M.process_archwiki(docs_path, lite_path, output_dir, patches_dir, report_path)
    posix.makedirs(output_dir)

    local scratch = assert(posix.mkdtemp("archwiki-tam-"))
    local summary, broken_links, repaired_links

    local ok, err = pcall(function()
        local en_dir = M.find_en_dir(docs_path, scratch)
        local applied_patches = M.apply_patches(en_dir, patches_dir)
        local lite_pages = lite_path and M.load_archwiki_lite(lite_path, scratch) or {}

        -- Pass 1: sanitize HTML and collect all page slugs + anchor IDs
        local parsed = {}
        local slug_order = {}
        local page_ids = {}

        local all_files = posix.walk_files(en_dir, { follow_symlinks = true })
        table.sort(all_files, function(a, b) return a.rel < b.rel end)

        for i = 1, #all_files do
            local item = all_files[i]
            if ends_with(item.rel, ".html") then
                local slug = item.rel:sub(1, -6)
                if not (not slug:find("/", 1, true) and HEX_HASH_RE:match(slug)) then
                    local raw_html = posix.read_file(item.path) or ""
                    local title, body = M.extract_title_and_body(raw_html, slug)
                    local san = TamHTMLSanitizer.new()
                    html.parse(body, san)
                    parsed[slug] = { title = title, san = san }
                    slug_order[#slug_order + 1] = slug
                    page_ids[slug] = san.ids
                end
            end
        end

        local resolver = LinkResolver.new(page_ids)
        broken_links = json.array()
        repaired_links = json.array()
        local total_bytes = 0
        local lite_guided = 0

        -- Pass 2: resolve/mend links and write compact tam HTML
        for i = 1, #slug_order do
            local slug = slug_order[i]
            local entry = parsed[slug]
            local title = entry.title
            local san = entry.san
            if lite_pages[slug] ~= nil then
                lite_guided = lite_guided + 1
            end
            local tokens = {}
            for k = 1, #san.out do tokens[k] = san.out[k] end

            for k = 1, #san.links do
                local link = san.links[k]
                local idx, raw_href, title_attr = link[1], link[2], link[3]
                local new_href, status = resolver:resolve(slug, raw_href, title_attr)
                tokens[idx] = ' href="' .. html.escape(new_href, true) .. '"'
                if status == "broken" then
                    broken_links[#broken_links + 1] = { from = slug, href = raw_href, title = title_attr }
                elseif status == "repaired" then
                    repaired_links[#repaired_links + 1] = {
                        from = slug,
                        href = raw_href,
                        repaired = new_href,
                        title = title_attr,
                    }
                end
            end

            local body_html = strip(MULTI_NL_RE:sub("\n\n", table.concat(tokens)))
            local out_doc =
                "<!DOCTYPE html>\n<html>\n<head>\n" ..
                "<meta charset=\"utf-8\">\n" ..
                "<title>" .. html.escape(title, true) .. "</title>\n" ..
                "</head>\n<body>\n" ..
                body_html .. "\n" ..
                "</body>\n</html>\n"

            local dest = posix.join(output_dir, slug .. ".html")
            posix.makedirs(posix.dirname(dest))
            assert(posix.write_file(dest, out_doc))
            total_bytes = total_bytes + #out_doc
        end

        summary = {
            pages = #slug_order,
            lite_guided_pages = lite_guided,
            total_bytes = total_bytes,
            applied_patches = json.array(applied_patches),
            repaired_count = #repaired_links,
            broken_count = #broken_links,
        }
    end)

    posix.rmtree(scratch)
    if not ok then error(err, 0) end

    local broken_file = report_path or posix.join(output_dir, "broken-links.json")
    assert(posix.write_file(
        broken_file,
        json.encode({ summary = summary, broken = broken_links }, { indent = 2 }) .. "\n"
    ))
    assert(posix.write_file(
        posix.join(output_dir, "repaired-links.json"),
        json.encode(repaired_links, { indent = 2 }) .. "\n"
    ))
    return summary
end

function M.main(argv)
    local opts = cli.parse(argv or {}, {
        flags = { help = true },
        options = {
            docs = true,
            lite = true,
            output = true,
            ["patches-dir"] = true,
            report = true,
        },
        shorts = { h = "help" },
    })
    if opts.help then
        io.stdout:write("Usage: build-archwiki-tam.lua --docs PATH [--lite PATH] [--output PATH] [--patches-dir PATH] [--report PATH]\n")
        return 0
    end
    if not opts.docs then
        io.stderr:write("Error: --docs is required\n")
        return 2
    end

    local output_dir = opts.output or "/usr/share/doc/arch-wiki/tam"
    local patches_dir = opts["patches-dir"] or posix.join(ROOT, "patches/arch-wiki-docs")
    local summary = M.process_archwiki(opts.docs, opts.lite, output_dir, patches_dir, opts.report)
    io.stdout:write(json.encode(summary, { indent = 2 }) .. "\n")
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
