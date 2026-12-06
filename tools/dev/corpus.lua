-- dev/corpus.lua: Corpus build and link validation
local utils = require("dev.utils")
local posix = require("posix")
local proc = require("proc")
local json = require("json")
local corpus_pipeline = require("corpus_pipeline")

local M = {}

function M.build_assemble_cmd(root, bud_path, output_dir)
    if bud_path then
        return {
            "luajit",
            posix.join(bud_path, "tools", "assemble-corpus.lua"),
            "--output", output_dir,
            "--alot", root,
        }
    end
    return {
        "luajit",
        posix.join(root, "tools", "assemble-corpus.lua"),
        "--output", output_dir,
    }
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

function M.step_build_and_test(root, changes, bud_path)
    print("== 5. Build and test ==")

    local build_dir = posix.join(root, "build", "guide")
    local cmd = M.build_assemble_cmd(root, bud_path, build_dir)

    print("Building corpus...")
    local start = posix.monotonic()
    local res = proc.run(cmd, { cwd = root, capture = true, merge_stderr = true, inherit_env = true })
    utils.WORK_SECONDS = utils.WORK_SECONDS + (posix.monotonic() - start)
    if res.code ~= 0 then
        local detail = utils.trim(res.stdout or "")
        if detail ~= "" then
            io.stderr:write("Corpus build failed:\n" .. detail .. "\n")
        end
        utils.dev_error("corpus build failed")
    end

    M.validate_links(build_dir)
    print("Corpus build and checks passed.")
end

return M
