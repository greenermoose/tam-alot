#!/usr/bin/env luajit
-- dev-build.lua: Build and install tam-alot corpus locally for development.
-- Usage: luajit tools/dev-build.lua [--dry-run] [--prefix PATH] [--bud PATH]

local script_dir = (debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$") or ".")
package.path = script_dir .. "/?.lua;" .. script_dir .. "/lib/?.lua;" .. package.path

local posix = require("posix")
local cli = require("cli")

local function expanduser(p)
    if not p then return p end
    local home = os.getenv("HOME") or ""
    if p == "~" then return home ~= "" and home or "~" end
    if p:sub(1, 2) == "~/" then return home .. p:sub(2) end
    return p
end

local function main()
    local opts = cli.parse(arg, {
        flags = { ["dry-run"] = true },
        options = { prefix = true, bud = true },
    })

    local dry_run = opts["dry-run"] or false
    local prefix = expanduser(opts.prefix or "~/.local")
    local bud_path = opts.bud and (posix.realpath(opts.bud) or posix.abspath(opts.bud)) or nil

    -- Auto-detect tam-bud if not provided
    if not bud_path then
        local candidates = {
            posix.join(script_dir, "..", "..", "tam-bud"),  -- sibling
            posix.join(prefix, "share", "tamlinux", "knowledge"),  -- installed
        }
        for _, c in ipairs(candidates) do
            local abs = posix.realpath(c) or posix.abspath(c)
            if posix.is_dir(posix.join(abs, "knowledge")) then
                bud_path = abs
                break
            end
        end
    end

    local alot_root = posix.realpath(posix.join(script_dir, "..")) or posix.abspath(posix.join(script_dir, ".."))
    local output_dir = posix.join(prefix, "share", "tamlinux", "knowledge")

    print(string.format("Building tam-alot corpus"))
    print(string.format("  Source: %s", alot_root))
    print(string.format("  Volume 0 (bud): %s", bud_path or "not found (building standalone)"))
    print(string.format("  Output: %s", output_dir))
    if dry_run then
        print("  DRY RUN - no changes will be made")
    end

    if dry_run then
        return 0
    end

    -- Build the corpus using assemble-corpus.lua
    local assemble_script = posix.join(script_dir, "assemble-corpus.lua")
    local cmd = { "luajit", assemble_script, "--output", output_dir }
    if bud_path then
        cmd[#cmd + 1] = "--bud"
        cmd[#cmd + 1] = bud_path
    end

    print("Running: " .. table.concat(cmd, " "))
    local proc = require("proc")
    local res = proc.run(cmd, { cwd = alot_root, inherit_env = true })

    if res.code ~= 0 then
        io.stderr:write("Build failed:\n")
        io.stderr:write(res.stdout)
        io.stderr:write(res.stderr)
        return res.code
    end

    print("Corpus installed to " .. output_dir)
    return 0
end

os.exit(main())