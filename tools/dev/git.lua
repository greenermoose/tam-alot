-- dev/git.lua: Git subprocess helper
local utils = require("dev.utils")
local constants = require("dev.constants")
local proc = require("tam.proc")
local posix = require("tam.posix")

local M = {}

function M.run_git(root, ...)
    local raw_args = { ... }
    local check = true
    if #raw_args > 0 and type(raw_args[#raw_args]) == "table" then
        local opts = table.remove(raw_args)
        if opts.check ~= nil then check = opts.check end
    end
    local argv = { "git", "-C", tostring(root) }
    for i = 1, #raw_args do argv[#argv + 1] = tostring(raw_args[i]) end
    local start = posix.monotonic()
    local res = proc.run(argv, { capture = true })
    local seconds = posix.monotonic() - start
    if constants.NETWORK_GIT_CMDS[raw_args[1]] then
        utils.NETWORK_SECONDS = utils.NETWORK_SECONDS + seconds
    else
        utils.WORK_SECONDS = utils.WORK_SECONDS + seconds
    end
    res.returncode = res.code
    if check and res.code ~= 0 then
        local detail = utils.trim((res.stderr ~= "" and res.stderr) or res.stdout)
        utils.dev_error("git " .. table.concat(raw_args, " ") .. " failed: " .. detail)
    end
    return res
end

return M
