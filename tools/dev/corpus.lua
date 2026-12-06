-- dev/corpus.lua: Corpus build, check, and test failure explanation
local utils = require("dev.utils")
local constants = require("dev.constants")
local version = require("dev.version")
local posix = require("posix")
local proc = require("proc")

local M = {}

function M.failing_check(output)
    local last = nil
    for _, line in ipairs(utils.split_lines(output)) do
        local timed_recipe = constants.TIMED_RECIPE_RE:match(line)
        if timed_recipe then
            line = timed_recipe:group(1)
        end
        if constants.RECIPE_RE:match(line) then
            last = utils.trim(line)
        end
    end
    return last
end

function M.is_corpus_only_change(changes)
    if #changes.corpus == 0 then
        return false
    end
    for i = 1, #changes.other do
        if not constants.PAGE_ONLY_OTHER[changes.other[i]] then
            return false
        end
    end
    return true
end

function M.explain_test_failure(output, changes)
    local lines = {}
    for _, line in ipairs(utils.split_lines(output)) do
        if line:sub(1, 4) == "FAIL" then
            lines[#lines + 1] = line
        end
    end
    local check = M.failing_check(output)
    local page_check = false
    if check then
        for i = 1, #constants.PAGE_CHECKS do
            if check:find(constants.PAGE_CHECKS[i], 1, true) then
                page_check = true
                break
            end
        end
    end
    local page_only = M.is_corpus_only_change(changes)
    if check == nil then
        lines[#lines + 1] = "The build failed before the tests ran."
    else
        lines[#lines + 1] = "Failing check: " .. check
    end
    if page_only and not page_check then
        lines[#lines + 1] = "You changed only pages, and this is not a page check: it is a build, " ..
            "command or repository test. Your pages are probably fine. Ask an agent " ..
            "to fix the named test, then run make dev again; it keeps your version bump."
    elseif page_check then
        lines[#lines + 1] = "This check reads the pages. Fix the page it names, then run make dev again."
    end
    return lines
end

function M.step_build_and_test(root, changes, bud_path)
    print("== 5. Build and test ==")
    local is_corpus_only = M.is_corpus_only_change(changes)

    local extra_args = {}
    if not version.prompt_coverage_gap_check() then
        print("Skipping the component coverage gap check for this run.")
        extra_args[#extra_args + 1] = "SKIP_COVERAGE_CHECK=1"
    end

    local run_tool_tests = false
    if is_corpus_only then
        if version.prompt_unit_tests() then
            run_tool_tests = true
        else
            print("Skipping tooling unit tests for this corpus-only run.")
            extra_args[#extra_args + 1] = "SKIP_UNIT_TESTS=1"
        end
    end

    local assemble_script
    local use_bud_as_primary = bud_path ~= nil
    if use_bud_as_primary then
        assemble_script = posix.join(bud_path, "tools", "assemble-corpus.lua")
    else
        assemble_script = posix.join(root, "tools", "assemble-corpus.lua")
    end
    local build_dir = posix.join(root, "build", "guide")
    local cmd = { "luajit", assemble_script, "--output", build_dir }
    if use_bud_as_primary then
        cmd[#cmd + 1] = "--alot"
        cmd[#cmd + 1] = root
    else
        cmd[#cmd + 1] = "--bud"
        cmd[#cmd + 1] = bud_path
    end

    print("Building corpus...")
    local res = proc.run(cmd, { cwd = root, inherit_env = true })
    if res.code ~= 0 then
        io.stderr:write("Corpus build failed:\n")
        io.stderr:write(res.stdout)
        io.stderr:write(res.stderr)
        utils.dev_error("corpus build failed")
    end
    -- Run corpus checks (lightweight - no C source linting)
    -- 1. Build corpus (validates version, hierarchy, links)
    local build_cmd = { "luajit", assemble_script, "--output", build_dir }
    if use_bud_as_primary then
        build_cmd[#build_cmd + 1] = "--alot"
        build_cmd[#build_cmd + 1] = root
    else
        build_cmd[#build_cmd + 1] = "--bud"
        build_cmd[#build_cmd + 1] = bud_path
    end
    local build_res = proc.run(build_cmd, { cwd = root, inherit_env = true })
    if build_res.code ~= 0 then
        utils.dev_error("corpus build failed")
    end

    -- Run corpus checks (lightweight - no C source linting)
    -- The build was already done above, just validate links
    -- Write link validation script to a temp file to avoid heredoc issues
    local check_cwd = bud_path or root
    local tools_dir = posix.join(check_cwd, "tools")
    local link_script = [[
        local root = __ROOT__
        local build_dir = __BUILD_DIR__
        package.path = __TOOLS_DIR__ .. '/?.lua;' .. __TOOLS_DIR__ .. '/lib/?.lua;' .. package.path
        local corpus_pipeline = require('corpus_pipeline')
        local json = require('json')
        local posix = require('posix')
        local coverage_mod = corpus_pipeline.load_module('report-component-coverage')
        local snap = corpus_pipeline.snapshot(root, coverage_mod)
        local builder = corpus_pipeline.load_module('build-index')
        local entries = json.decode(posix.read_file(posix.join(build_dir, 'index.json')))
        local available = {}
        for _, f in ipairs(posix.walk_files(build_dir)) do available[f.rel] = true end
        for _, entry in ipairs(entries) do
            local available_check = {}
            for k, v in pairs(available) do available_check[k] = v end
            for rel, _ in pairs(corpus_pipeline.OUTPUTS) do
                if posix.is_file(posix.join(build_dir, rel)) then available_check[rel] = true end
            end
            local doc = builder.LearningHTML(posix.read_file(posix.join(build_dir, entry.path)) or "")
            local broken = corpus_pipeline.broken_internal_links(doc.hrefs, available_check, entry.search.anchors)
            if #broken > 0 then
                print('Broken links in ' .. entry.path .. ': ' .. table.concat(broken, ', '))
                os.exit(1)
            end
        end
        print('Link validation passed.')
    ]]
    link_script = link_script
        :gsub("__ROOT__", function() return string.format("%q", root) end)
        :gsub("__BUILD_DIR__", function() return string.format("%q", build_dir) end)
        :gsub("__TOOLS_DIR__", function() return string.format("%q", tools_dir) end)
    local link_script_path = posix.join(root, "build", "link_check.lua")
    assert(posix.write_file(link_script_path, link_script))
    local link_check_cmd = { "luajit", link_script_path }
    local env = posix.environ()
    if bud_path then
        env.TAM_BUILD_REPOS = posix.dirname(bud_path)
    end
    local link_res = proc.run(link_check_cmd, { cwd = check_cwd, inherit_env = true, env = env })
    os.remove(link_script_path)
    if link_res.code ~= 0 then
        io.stderr:write("Link validation failed:\n")
        io.stderr:write(link_res.stdout)
        io.stderr:write(link_res.stderr)
        utils.dev_error("Link validation failed")
    end

    print("Corpus build and checks passed.")
end

return M
