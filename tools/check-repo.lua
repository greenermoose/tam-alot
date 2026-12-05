#!/usr/bin/env luajit
-- check-repo.lua: Repository consistency checks for tam-alot.
-- Validates version sync, ROADMAP.md format, and corpus integrity.

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;" .. package.path

local posix = require("posix")
local re = require("re")
local json = require("json")
local version_sync = require("version_sync")

local M = {}

function M.error(msg)
    io.stderr:write("check-repo: " .. msg .. "\n")
    os.exit(1)
end

function M.validate_version_format(root)
    local ver = version_sync.read_version(root)
    if not ver then
        M.error("knowledge/version: missing or invalid (expected X.Y.Z)")
    end
    local ver_str = version_sync.format(ver)
    print("Corpus version: " .. ver_str)
    return ver
end

function M.validate_roadmap_sync(root, ver)
    local ver_str = version_sync.format(ver)
    local roadmap = posix.join(root, "ROADMAP.md")
    
    if not posix.is_file(roadmap) then
        M.error("ROADMAP.md: missing")
    end
    
    local text = posix.read_file(roadmap) or ""
    
    -- Check for current version header (tam-alot format)
    local header_pattern = "- %*%*Current version:%*%* `" .. ver[1] .. "%." .. ver[2] .. "%." .. ver[3] .. "`"
    if not text:match(header_pattern) then
        M.error("ROADMAP.md: missing '- **Current version:** `" .. version_sync.format({ver[1], ver[2], ver[3]}) .. "` (branch `dev`)'")
    end
    print("ROADMAP.md: current version header OK")
    
    -- Check for version in phase tables (tam-alot format)
    -- Tam-alot uses phase tables like:
    -- | Version | Milestone | Status |
    -- | 0.152.1 | Correct the Northern Torch desktop and recovery guidance | **Done** |
    local version_found = false
    for line in text:gmatch("[^\n]+") do
        -- Match table rows with the version
        if line:match("|%s*" .. ver[1] .. "%." .. ver[2] .. "%." .. ver[3] .. "%s*|") then
            version_found = true
            break
        end
    end
    if not version_found then
        M.error("ROADMAP.md: version " .. ver_str .. " not found in phase tables")
    end
    print("ROADMAP.md: version found in phase tables OK")
    
    print("ROADMAP.md: sync validation OK")
end

function M.validate_knowledge_structure(root)
    local knowledge = posix.join(root, "knowledge")
    if not posix.is_dir(knowledge) then
        M.error("knowledge/ directory missing")
    end
    
    -- Check for required subdirectories (tam-alot specific)
    local required = { "glossary", "paths" }
    for _, req in ipairs(required) do
        if not posix.exists(posix.join(knowledge, req)) then
            M.error("knowledge/" .. req .. ": missing")
        end
    end
    print("Knowledge structure: OK")
end

function M.validate_git_clean(root)
    local proc = require("proc")
    local res = proc.run({ "git", "-C", root, "status", "--porcelain" }, { capture = true })
    if res.code ~= 0 then
        M.error("git status failed")
    end
    -- Just report, don't fail on dirty
    if res.stdout and res.stdout ~= "" then
        print("Working tree has uncommitted changes:")
        for line in res.stdout:gmatch("[^\n]+") do
            print("  " .. line)
        end
    else
        print("Working tree: clean")
    end
end

function M.validate_corpus_version(root)
    local ver = version_sync.read_version(root)
    if not ver then
        M.error("knowledge/version: missing or invalid format")
    end
    local ver_str = ver[1] .. "." .. ver[2] .. "." .. ver[3]
    print("Version format: " .. ver_str .. " OK")
    return ver
end

function M.main()
    local root = posix.realpath(script_dir .. "/..") or posix.abspath(script_dir .. "/..")
    print("Checking repository: " .. root)
    
    local ver = M.validate_corpus_version(root)
    M.validate_roadmap_sync(root, ver)
    M.validate_knowledge_structure(root)
    -- M.validate_git_clean(root)  -- Commented out to not fail on dirty
    
    print("\nAll checks passed.")
    return 0
end

if debug.getinfo(3) == nil then
    os.exit(M.main())
end

return M