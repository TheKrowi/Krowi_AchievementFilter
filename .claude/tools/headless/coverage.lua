---@diagnostic disable: lowercase-global, undefined-global
-- Runs a headless test runner (run-tests.lua, this tree's or a past tree's) unchanged under a call hook and writes which
-- functions of which addon file it called: what Get-AffectedSuites.ps1 measures to know which suites reach a changed
-- function (docs/work/2026-12-12-affected-suites).
--
-- Usage: lua.exe coverage.lua <out file> <path to run-tests.lua> <run-tests arguments...>
-- Output, written to <out>.tmp and then renamed to <out>:
--   #status ok|failing|error <message>   ok: every scenario passed; failing: the runner exited non-zero after its run
--                                        (a FAIL or SKIP), so the functions are all there; error: the runner stopped
--                                        with a Lua error, so the list is incomplete
--   <rel path>:<first line>-<last line>  one line per function called (the main chunk is 0-0), addon files only:
--                                        chunks outside the repo (absolute paths) and Tests/ files are left out
-- Exit code: the runner's own (0 or 1), 2 on a Lua error.
--
-- Lua 5.1 hooks are per coroutine, so coroutine.create and coroutine.wrap are replaced to set the hook in each new one.
-- client-env.lua names the chunks it loads "=#<index>" (its error messages map them back); loadstring is wrapped to
-- read the caller's local `rel` instead, so those files are counted by their path.

local outPath, runnerPath = arg[1], arg[2]
assert(outPath and runnerPath, "usage: coverage.lua <out file> <run-tests.lua> <arguments...>")
local runnerArgs = {}
for i = 3, #arg do runnerArgs[#runnerArgs + 1] = arg[i] end

local getinfo, getlocal, sethook = debug.getinfo, debug.getlocal, debug.sethook
local seen = {} -- function value -> true; resolved to its chunk and lines once at the end, which is far cheaper per call

local function Hook()
    local info = getinfo(2, "f")
    if info and info.func then seen[info.func] = true end
end

-- A chunk named "=#<index>": the name of the file is the caller's local rel (client-env.lua's LoadFiles)
-- A chunk whose name is not found marks the measurement incomplete, so Get-AffectedSuites.ps1 selects the suite for every
-- change instead of losing the files it loaded
local unnamed = 0
local realLoadstring = loadstring
loadstring = function(text, name)
    if type(name) == "string" and name:match("^=#%d+$") then
        for level = 2, 4 do
            local i = 1
            while true do
                local k, v = getlocal(level, i)
                if not k then break end
                if k == "rel" and type(v) == "string" then return realLoadstring(text, "@" .. v) end
                i = i + 1
            end
        end
        unnamed = unnamed + 1
    end
    return realLoadstring(text, name)
end

local realCreate = coroutine.create
coroutine.create = function(f)
    return realCreate(function(...)
        sethook(Hook, "c")
        return f(...)
    end)
end
coroutine.wrap = function(f)
    local co = coroutine.create(f)
    return function(...)
        local result = { coroutine.resume(co, ...) }
        if not result[1] then error(result[2], 2) end
        return unpack(result, 2)
    end
end

local exitSignal = {}
local realExit = os.exit
os.exit = function(code) error({ [exitSignal] = true, code = code }, 0) end

arg = { [0] = runnerPath, unpack(runnerArgs) }
local chunk = assert(loadfile(runnerPath))
sethook(Hook, "c")
local ok, err = pcall(chunk, unpack(runnerArgs))
sethook()

local exitCode, status = 0, "ok"
if not ok then
    if type(err) == "table" and err[exitSignal] then
        exitCode = tonumber(err.code) or (err.code == false and 1 or 0)
        if exitCode ~= 0 then status = "failing" end
    else
        exitCode, status = 2, "error " .. tostring(err):gsub("[\r\n]+", " ")
    end
end
if unnamed > 0 and not status:match("^error") then
    status = ("error %d chunks named =#<index> without a rel local: their files are not counted"):format(unnamed)
end

local lines, unique = {}, {}
for func in pairs(seen) do
    local info = getinfo(func, "S")
    local source = info.source or ""
    if source:sub(1, 1) == "@" then
        local rel = source:sub(2):gsub("\\", "/")
        if not rel:match("^%a:") and not rel:match("^/") and not rel:match("^Tests/") then
            local key = ("%s:%d-%d"):format(rel, info.linedefined or 0, info.lastlinedefined or 0)
            if not unique[key] then
                unique[key] = true
                lines[#lines + 1] = key
            end
        end
    end
end
table.sort(lines)

local tmp = outPath .. ".tmp"
local f = assert(io.open(tmp, "wb"))
f:write("#status ", status, "\n")
for _, line in ipairs(lines) do f:write(line, "\n") end
f:close()
os.remove(outPath)
assert(os.rename(tmp, outPath))
realExit(exitCode)