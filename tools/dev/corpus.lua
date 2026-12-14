-- dev/corpus.lua: Corpus build and link validation
local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
local home = os.getenv("HOME") or ""
package.path = script_dir .. "/../../../libtam/lua/?.lua;"
    .. home .. "/.local/share/tamlinux/lua/?.lua;/usr/share/tamlinux/lua/?.lua;"
    .. package.path

local utils = require("dev.utils")
local posix = require("tam.posix")
local proc = require("tam.proc")
local json = require("tam.json")
local corpus_pipeline = require("corpus_pipeline")

local M = {}

M.PACKAGED_KNOWLEDGE = "/usr/share/doc/tamlinux/knowledge"

function M.detect_base_knowledge(bud_path)
    if bud_path and bud_path ~= "" then
        return nil
    end
    local env_base = os.getenv("TAM_BASE_KNOWLEDGE")
    if env_base ~= nil then
        if env_base == "" then return nil end
        if posix.is_file(posix.join(env_base, "index.html")) then
            return env_base
        end
        return nil
    end
    if posix.is_file(posix.join(M.PACKAGED_KNOWLEDGE, "index.html")) then
        return M.PACKAGED_KNOWLEDGE
    end
    return nil
end

function M.cache_dir_for(root, bud_path, base_knowledge)
    local mode = (bud_path and bud_path ~= "") and "combined"
        or ((base_knowledge and base_knowledge ~= "") and "packaged-base" or "alot")
    return posix.join(root, "build", "corpus-cache", mode)
end

function M.dirty_corpus_pages(root, changes)
    local dirty_html = {}
    local deleted_html = {}
    if not changes or not changes.paths then
        return dirty_html, deleted_html
    end
    for i = 1, #changes.paths do
        local p = changes.paths[i]
        if p:sub(1, 10) == "knowledge/" and p:sub(-5) == ".html" then
            local rel = p:sub(11)
            if posix.is_file(posix.join(root, p)) then
                dirty_html[#dirty_html + 1] = rel
            else
                deleted_html[#deleted_html + 1] = rel
            end
        end
    end
    return dirty_html, deleted_html
end

function M.build_assemble_cmd(root, bud_path, output_dir, opts)
    local cmd
    if bud_path then
        cmd = {
            "luajit",
            posix.join(bud_path, "tools", "assemble-corpus.lua"),
            "--output", output_dir,
            "--alot", root,
        }
    else
        cmd = {
            "luajit",
            posix.join(root, "tools", "assemble-corpus.lua"),
            "--output", output_dir,
        }
        if opts and opts.base_knowledge and opts.base_knowledge ~= "" then
            cmd[#cmd + 1] = "--base-knowledge"
            cmd[#cmd + 1] = opts.base_knowledge
        end
    end
    if opts and opts.cache_dir and opts.cache_dir ~= "" then
        cmd[#cmd + 1] = "--cache-dir"
        cmd[#cmd + 1] = opts.cache_dir
    end
    if opts and opts.only then
        for i = 1, #opts.only do
            cmd[#cmd + 1] = "--only"
            cmd[#cmd + 1] = opts.only[i]
        end
    end
    if opts and opts.deleted then
        for i = 1, #opts.deleted do
            cmd[#cmd + 1] = "--deleted"
            cmd[#cmd + 1] = opts.deleted[i]
        end
    end
    if opts and opts.check_all_links then
        cmd[#cmd + 1] = "--check-all-links"
    end
    if opts and opts.check then
        cmd[#cmd + 1] = "--check"
        if opts.reader and opts.reader ~= "" then
            cmd[#cmd + 1] = "--reader"
            cmd[#cmd + 1] = opts.reader
        end
    end
    return cmd
end

function M.validate_links(build_dir)
    local index_path = posix.join(build_dir, "index.json")
    local index_text = posix.read_file(index_path)
    if not index_text then
        utils.dev_error("Link validation failed: missing " .. index_path)
    end
    local entries = json.decode(index_text)
    local available = {}
    for _, f in ipairs(posix.walk_files(build_dir)) do
        available[f.rel] = true
    end
    for rel, _ in pairs(corpus_pipeline.OUTPUTS) do
        if posix.is_file(posix.join(build_dir, rel)) then
            available[rel] = true
        end
    end

    local builder = corpus_pipeline.load_module("build-index")
    local failures = {}
    for i = 1, #entries do
        local entry = entries[i]
        local doc = builder.LearningHTML(posix.read_file(posix.join(build_dir, entry.path)) or "")
        local broken = corpus_pipeline.broken_internal_links(doc.hrefs, available, entry.search.anchors)
        if #broken > 0 then
            failures[#failures + 1] = string.format("Broken links in %s: %s", entry.path, table.concat(broken, ", "))
        end
    end

    if #failures > 0 then
        for i = 1, #failures do
            io.stderr:write(failures[i] .. "\n")
        end
        utils.dev_error(string.format("Link validation failed (%d page(s) with broken links)", #failures))
    end
    print("Link validation passed.")
end

function M.step_build_and_test(root, changes, bud_path, tam_path)
    print("== 5. Build and test ==")

    local step_start = posix.monotonic()
    local build_dir = posix.join(root, "build", "guide")
    local base_knowledge = M.detect_base_knowledge(bud_path)
    local cache_dir = M.cache_dir_for(root, bud_path, base_knowledge)
    local dirty_html, deleted_html = M.dirty_corpus_pages(root, changes)

    if base_knowledge then
        print(string.format("Using packaged Volume 0 base from %s (no sibling tam-bud checkout).", base_knowledge))
    end

    local has_html_edits = #dirty_html > 0 or #deleted_html > 0
    local use_check = (tam_path ~= nil and tam_path ~= "") and has_html_edits
    local assemble_opts = {
        check = use_check,
        reader = use_check and tam_path or nil,
        cache_dir = cache_dir,
        base_knowledge = base_knowledge,
        only = (#dirty_html > 0) and dirty_html or nil,
        deleted = (#deleted_html > 0) and deleted_html or nil,
        check_all_links = #deleted_html > 0,
    }
    local cmd = M.build_assemble_cmd(root, bud_path, build_dir, assemble_opts)

    if use_check and #dirty_html > 0 then
        print(string.format("Checking %d changed page(s) and updating corpus indexes...", #dirty_html))
    elseif use_check then
        print(string.format("Checking links after %d deleted page(s) and updating corpus indexes...", #deleted_html))
    else
        print("Updating corpus indexes...")
    end
    io.stdout:flush()

    local start = posix.monotonic()
    local res = proc.run(cmd, {
        cwd = root,
        stream = true,
        merge_stderr = true,
        inherit_env = true,
        env = { SKIP_COVERAGE_CHECK = "1" },
    })
    utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
    if res.code ~= 0 then
        utils.dev_error("corpus build failed")
    end

    if not use_check and (tam_path == nil or tam_path == "") then
        M.validate_links(build_dir)
    end

    print("Running repository checks...")
    io.stdout:flush()
    local repo_cmd = { "luajit", posix.join(root, "tools", "check-repo.lua") }
    if bud_path and bud_path ~= "" then
        repo_cmd[#repo_cmd + 1] = "--bud"
        repo_cmd[#repo_cmd + 1] = bud_path
    end
    local repo_start = posix.monotonic()
    local repo_res = proc.run(
        repo_cmd,
        { cwd = root, stream = true, merge_stderr = true, inherit_env = true }
    )
    utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - repo_start)
    if repo_res.code ~= 0 then
        utils.dev_error("repository consistency check failed")
    end

    print(string.format("Corpus build and checks passed (%.1fs).", posix.monotonic() - step_start))
end

return M
