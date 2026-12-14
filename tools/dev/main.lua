-- dev/main.lua: CLI parsing, workflow step sequence, and error handling
local utils = require("dev.utils")
local collect = require("dev.collect")
local claim = require("dev.claim")
local version = require("dev.version")
local corpus = require("dev.corpus")
local steps = require("dev.steps")
local cli = require("tam.cli")
local posix = require("tam.posix")

local M = {}

local USAGE = [[
Usage: dev.lua [options]

Interactive developer loop for committing, testing, and installing
tam-alot corpus edits.

Options:
  --dry-run       Preview steps without claiming, writing, or committing
  --prefix PATH   Default install prefix (default: ~/.local)
  --bud PATH      Path to sibling tam-bud checkout
  -h, --help      Show this help message
]]

function M.main(arg, script_dir)
    local opts = cli.parse(arg, {
        flags = { ["dry-run"] = true, help = true },
        options = { prefix = true, bud = true },
        shorts = { h = "help" },
    })

    if opts.help then
        io.stdout:write(USAGE)
        return
    end

    local dry_run = opts["dry-run"] or false
    local prefix_raw = opts.prefix or "~/.local"
    local bud_path = opts.bud and (posix.realpath(opts.bud) or posix.abspath(opts.bud)) or nil

    -- Auto-detect sibling tam-bud checkout if not provided
    if not bud_path then
        local cand = posix.join(script_dir, "..", "..", "tam-bud")
        local abs = posix.realpath(cand) or posix.abspath(cand)
        if posix.is_dir(posix.join(abs, "knowledge")) then
            bud_path = abs
        end
    end

    local root = posix.realpath(posix.join(script_dir, "..")) or posix.abspath(posix.join(script_dir, ".."))
    local owner = os.getenv("TAM_WORK_OWNER") or "fred"
    local session = os.getenv("TAM_WORK_SESSION") or "dev-loop-" .. tostring(os.time())
    local claim_state = { owner = owner, session = session, active = false }
    local committed = {}

    local traceback
    local ok, err = xpcall(function()
        local tam_path = steps.step_preflight(root, dry_run)

        local changes = collect.step_collect_changes(root, claim_state, dry_run)
        if not changes then
            print("No changes to commit. Exiting.")
            return
        end

        if not dry_run then
            claim.step_claim(root, changes.paths, claim_state)
        end

        local version_info = version.step_versions(root, changes, claim_state, dry_run, os.date("%Y-%m-%d"), bud_path)
        if dry_run then return end

        corpus.step_build_and_test(root, changes, bud_path, tam_path)
        local main_sha = steps.step_commit(root, changes, version_info, committed)
        steps.step_index_followup(root, main_sha, claim_state, committed, bud_path)
        steps.step_install(root, changes, bud_path, prefix_raw, tam_path)
        steps.step_push(root, committed)

        print("== 10. Finish ==")
        claim.release_claim(root, claim_state, "make dev completed")
        print(string.format(
            "Time: git/make %.1fs, network %.1fs, prompts %.1fs",
            utils.WORK_SECONDS, utils.NETWORK_SECONDS, utils.PROMPT_SECONDS))
        print("Done.")
    end, function(e)
        traceback = debug.traceback(tostring(e), 2)
        return e
    end)

    if not ok then
        if claim_state.active then
            claim.release_claim(root, claim_state, "make dev failed: " .. tostring(err))
        end
        if utils.is_dev_error(err) then
            io.stderr:write(tostring(err) .. "\n")
            os.exit(1)
        else
            io.stderr:write(tostring(traceback or err) .. "\n")
            os.exit(1)
        end
    end
end

return M
