-- dev/claim.lua: tam-work claim lifecycle
local utils = require("dev.utils")
local proc = require("tam.proc")
local posix = require("tam.posix")
local C = posix.C

local M = {}

-- ---------------------------------------------------------------------------
-- 3. Claim
-- ---------------------------------------------------------------------------

function M.step_claim(root, paths, claim_state, print_heading)
    if print_heading == nil then print_heading = true end
    if print_heading then
        print("== 3. Claim ==")
    end
    C.setenv("TAM_WORK_OWNER", claim_state.owner, 1)
    C.setenv("TAM_WORK_SESSION", claim_state.session, 1)
    if not paths or #paths == 0 then
        return
    end
    local argv = { "tam-work", "begin", "--allow-dirty" }
    for i = 1, #paths do
        argv[#argv + 1] = "--scope"
        argv[#argv + 1] = paths[i]
    end
    argv[#argv + 1] = "--note"
    argv[#argv + 1] = "make dev"
    local res = proc.run(argv, { cwd = tostring(root), capture = true })
    if res.code ~= 0 then
        local detail = utils.trim((res.stderr ~= "" and res.stderr) or res.stdout)
        utils.dev_error("tam-work begin failed: " .. detail)
    end
    claim_state.active = true
    if print_heading then
        local trimmed = utils.trim(res.stdout)
        local lines = utils.split_lines(trimmed)
        print(lines[1] or "Claim active.")
    end
end

function M.release_claim(root, claim_state, note)
    note = note or "make dev finished"
    if not claim_state.active then
        return
    end
    claim_state.active = false
    C.setenv("TAM_WORK_OWNER", claim_state.owner, 1)
    C.setenv("TAM_WORK_SESSION", claim_state.session, 1)
    local ok = pcall(proc.run,
        { "tam-work", "finish", "--note", note },
        { cwd = tostring(root), capture = true })
    if not ok then
        io.stderr:write("warning: tam-work finish failed for session "
            .. tostring(claim_state.session) .. "\n")
    end
end

return M
