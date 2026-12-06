-- dev/exec.lua: FFI streaming subprocess runner
local ffi = require("ffi")
local bit = require("bit")
local posix = require("posix")
local C = posix.C

local M = {}

local function make_c_strarray(list)
    local n = #list
    local arr = ffi.new("char*[?]", n + 1)
    local keep = {}
    for i = 1, n do
        local s = tostring(list[i])
        local buf = ffi.new("char[?]", #s + 1)
        ffi.copy(buf, s)
        keep[i] = buf
        arr[i - 1] = buf
    end
    arr[n] = nil
    return arr, keep
end

local function make_envp(env_tbl)
    local list = {}
    for k, v in pairs(env_tbl) do
        if v ~= nil then
            list[#list + 1] = tostring(k) .. "=" .. tostring(v)
        end
    end
    return make_c_strarray(list)
end

local function decode_wait_status(st)
    local sig = bit.band(st, 0x7f)
    if sig == 0 then
        return bit.rshift(bit.band(st, 0xff00), 8)
    end
    return -sig
end

function M.run_streaming(argv, env, cwd)
    local p = ffi.new("int[2]")
    assert(C.pipe(p) == 0, "pipe failed")
    local pid = C.fork()
    if pid < 0 then
        C.close(p[0]); C.close(p[1])
        error("fork failed: " .. posix.strerror())
    elseif pid == 0 then
        C.close(p[0])
        C.dup2(p[1], 1)
        C.dup2(p[1], 2)
        C.close(p[1])
        if cwd and C.chdir(cwd) ~= 0 then C._exit(127) end
        local cargv = make_c_strarray(argv)
        if env then
            local cenvp = make_envp(env)
            if argv[1]:find("/", 1, true) then
                C.execve(argv[1], cargv, cenvp)
            else
                local path_str = env.PATH or "/usr/bin:/bin"
                for dir in path_str:gmatch("[^:]+") do
                    C.execve(dir .. "/" .. argv[1], cargv, cenvp)
                end
            end
        else
            if argv[1]:find("/", 1, true) then
                C.execv(argv[1], cargv)
            else
                C.execvp(argv[1], cargv)
            end
        end
        C._exit(127)
    end
    C.close(p[1])
    local chunks = {}
    local buf = ffi.new("char[8192]")
    while true do
        local n = tonumber(C.read(p[0], buf, 8192))
        if n > 0 then
            local s = ffi.string(buf, n)
            io.stdout:write(s)
            io.stdout:flush()
            chunks[#chunks + 1] = s
        elseif n == 0 then
            break
        elseif ffi.errno() ~= posix.EINTR then
            break
        end
    end
    C.close(p[0])
    local st = ffi.new("int[1]")
    while C.waitpid(pid, st, 0) < 0 and ffi.errno() == posix.EINTR do end
    local code = decode_wait_status(st[0])
    return {
        code = code,
        returncode = code,
        stdout = table.concat(chunks),
        stderr = nil,
    }
end

return M
