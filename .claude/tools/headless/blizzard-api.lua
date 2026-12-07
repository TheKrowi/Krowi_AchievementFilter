---@diagnostic disable: lowercase-global, undefined-global
-- The Blizzard-API rules of Check-Repo.ps1 (docs/work/2026-12-07-blizzard-api-lint), over a `luac -l` listing:
--   set-cvar           SetCVar, SetCVarBitfield or a C_CVar.Set*/Reset* call: every CVAR_UPDATE handler then runs tainted
--   c-namespace-write  an assignment into a C_* table
--   blizzard-frames    a field written on a Blizzard frame or table (field), SetScript (setscript) or HookScript
--                      (hookscript) on one, hooksecurefunc on a Blizzard table's method or a Blizzard function (hook)
--   c-api              a C_X.Y read Retail no longer has (Check-Repo.c-api, from Update-CApi.ps1); a warning when only
--                      the PTR lacks it
--
-- A register tracker follows each function's instructions: a register holds the global it was read from and the
-- constant keys read from it (GETGLOBAL, GETTABLE, MOVE), or a string constant (LOADK); any other write clears it, and
-- every jump target clears them all, so a value is never followed across a branch. It sees direct uses and locals
-- set in straight-line code, not a frame passed in as a parameter, read from an upvalue or kept in a table.
--
-- "Blizzard's" is every global that is not the addon's own: not KrowiAF*/Krowi*/KROWI_*/Lib*, not a Lua library, not
-- SlashCmdList or StaticPopupDialogs (Blizzard's tables for addons to register into), not a `foreign` line of the
-- allowlist (another addon's global). A Blizzard function the addon replaces (Check-Repo.globals) stays Blizzard's.
--
-- Usage: lua.exe blizzard-api.lua <listing file, or - for standard input> <c-api list> <allowlist>
-- Prints one finding per line: rule, severity, path, line, kind, name, message, tab-separated. The allowlist's lines
-- that match no finding are printed as findings on the allowlist itself. Exit code 0, or 2 when a file is unreadable.

local listingPath, cApiPath, allowPath = ...

local function ReadLines(path)
    local file, err = io.open(path, "rb")
    if not file then
        io.stderr:write("cannot read ", tostring(path), ": ", tostring(err), "\n")
        os.exit(2)
    end
    local text = file:read("*a")
    file:close()
    local lines = {}
    for line in (text:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        lines[#lines + 1] = line
    end
    return lines
end

-- The C_X.Y list: "<name>" or "<name> live-only" (the newer PTR lacks it)
local cApi, cNamespaces = {}, {}
for _, line in ipairs(ReadLines(cApiPath)) do
    local name, state = line:gsub("#.*$", ""):match("^%s*(C_[%w_]+%.[%w_]+)%s*(%S*)")
    if name then
        cApi[name] = state ~= "" and state or true
        cNamespaces[name:match("^(C_[%w_]+)")] = true
    end
end

-- The allowlist: "<path glob> <kind> <name>  # reason" and "foreign <name>  # reason"
local allow, foreign = {}, {}
for number, line in ipairs(ReadLines(allowPath)) do
    local code = line:gsub("#.*$", "")
    local foreignName = code:match("^%s*foreign%s+(%S+)%s*$")
    if foreignName then
        foreign[foreignName] = true
    else
        local glob, kind, name = code:match("^%s*(%S+)%s+(%S+)%s+(%S+)%s*$")
        if glob then
            local pattern = "^" .. glob:gsub("[%^%$%(%)%%%.%[%]%+%-%?]", "%%%0"):gsub("%*", ".*") .. "$"
            allow[#allow + 1] = { Pattern = pattern, Kind = kind, Name = name, Line = number, Used = false }
        end
    end
end

local luaLibraries = {
    _G = true, string = true, table = true, math = true, coroutine = true, os = true, io = true, debug = true,
    bit = true, strsub = true, format = true,
}
local registrationTables = { SlashCmdList = true, StaticPopupDialogs = true }

local function IsOwn(name)
    return name:find("^KrowiAF") or name:find("^Krowi") or name:find("^KROWI") or name:find("^Lib")
        or luaLibraries[name] or registrationTables[name] or foreign[name]
end

-- Lua's own functions: reading them reaches nothing of Blizzard's
local luaBase = {
    assert = true, error = true, getmetatable = true, ipairs = true, next = true, pairs = true, pcall = true,
    print = true, rawequal = true, rawget = true, rawset = true, select = true, setmetatable = true, tonumber = true,
    tostring = true, type = true, unpack = true, xpcall = true,
}

-- Parse the listing into functions. The listing is about 13 MB, most of it the data files' table constructors, so a
-- function is parsed only when it reads a global that is neither the addon's own nor Lua's: no rule can fire without one
local functions = {}
local upvalueCounts = {} -- "<path>@<address>" -> how many upvalue pseudo-instructions follow a CLOSURE of that function
local function Parse(fn)
    local code = {}
    for line in fn.Body:gmatch("[^\r\n]+") do
        local pc, lineNumber, op, args, rest = line:match("^%s*(%d+)%s+%[(%-?%d*)%]%s+(%u+)%s+([%-%d ]+)(.*)$")
        if pc then
            local a, b, c = args:match("^(%-?%d+)%s*(%-?%d*)%s*(%-?%d*)")
            code[#code + 1] = {
                Pc = tonumber(pc), Line = tonumber(lineNumber) or 0, Op = op,
                A = tonumber(a), B = tonumber(b), C = tonumber(c), Comment = rest:match("^%s*;%s*(.*)$") or "",
            }
        end
    end
    fn.Code = code
end
do
    local file, err = io.stdin, nil
    if listingPath ~= "-" then
        file, err = io.open(listingPath, "rb")
    end
    if not file then
        io.stderr:write("cannot read ", tostring(listingPath), ": ", tostring(err), "\n")
        os.exit(2)
    end
    local text = "\n" .. file:read("*a")
    if file ~= io.stdin then
        file:close()
    end
    -- Each function starts at a "main <path:..>" or "function <path:..>" line; its body runs to the next one. The header
    -- ends "at <address>)" and the line after it gives the number of upvalues, which a CLOSURE of it is followed by
    local starts = {}
    local position = 1
    while true do
        local s, e, kind, path, rest = text:find("\n(%l+) <([^\n]-):%d+,%d+>([^\n]*)", position)
        if not s then
            break
        end
        if kind == "main" or kind == "function" then
            path = path:gsub("\\", "/")
            starts[#starts + 1] = { Path = path, From = e + 1, Header = s }
            local address = rest:match("at (%x+)%)")
            local upvalues = text:match("^\n[^\n]-(%d+) upvalue", e + 1)
            if address and upvalues then
                upvalueCounts[path .. "@" .. address] = tonumber(upvalues)
            end
        end
        position = e + 1
    end
    for i, start in ipairs(starts) do
        local body = text:sub(start.From, starts[i + 1] and starts[i + 1].Header or #text)
        for name in body:gmatch("GETGLOBAL[^\n;]*;%s*([%w_]+)") do
            if not luaBase[name] and not IsOwn(name) then
                functions[#functions + 1] = { Path = start.Path, Body = body, Needed = true }
                break
            end
        end
    end
end

-- The constants a comment shows, in order: a quoted string (luac escapes its quotes), "-" for a register, or a number
local function CommentConstants(comment)
    local values, i = {}, 1
    while i <= #comment do
        local ch = comment:sub(i, i)
        if ch == '"' then
            local j, parts = i + 1, {}
            while j <= #comment do
                local cj = comment:sub(j, j)
                if cj == "\\" then
                    parts[#parts + 1] = comment:sub(j + 1, j + 1)
                    j = j + 2
                elseif cj == '"' then
                    break
                else
                    parts[#parts + 1] = cj
                    j = j + 1
                end
            end
            values[#values + 1] = { String = table.concat(parts) }
            i = j + 1
        elseif ch:find("%S") then
            local token = comment:match("^(%S+)", i)
            values[#values + 1] = { Other = token }
            i = i + #token
        else
            i = i + 1
        end
    end
    return values
end

local findings = {}
local function Report(rule, severity, path, line, kind, name, message)
    for _, entry in ipairs(allow) do
        if entry.Kind == kind and entry.Name == name and path:find(entry.Pattern) then
            entry.Used = true
            return
        end
    end
    findings[#findings + 1] = table.concat({ rule, severity, path, line, kind, name, message }, "\t")
end

local reviewHint = "a new one needs krowi:taint-reviewer and a line in .claude/tools/Check-Repo.blizzard-api with its reason"

local function FullName(value)
    if #value.Path == 0 then
        return value.Root
    end
    return value.Root .. "." .. table.concat(value.Path, ".")
end

local function Child(value, key, line)
    local path = {}
    for i, part in ipairs(value.Path) do
        path[i] = part
    end
    path[#path + 1] = key
    return { Global = true, Root = value.Root, Path = path, Line = line or value.Line }
end

local function CheckCApi(path, line, name)
    local state = cApi[name]
    if state == true then
        return
    end
    if state == "live-only" then
        Report("c-api", "Warning", path, line, "capi", name, "reads '" .. name .. "', which the newer PTR no longer has: it errors there, and on live after the patch (.claude/tools/Check-Repo.c-api)")
    elseif cNamespaces[name:match("^(C_[%w_]+)")] then
        Report("c-api", "Error", path, line, "capi", name, "reads '" .. name .. "', which the Retail client no longer has: the call errors in game; use what replaced it (.claude/tools/Check-Repo.c-api; an undocumented function the game still has goes into Check-Repo.blizzard-api)")
    else
        Report("c-api", "Error", path, line, "capi", name, "reads '" .. name .. "' from a namespace .claude/tools/Check-Repo.c-api does not cover: run .claude/tools/Update-CApi.ps1 (Retail may have no such namespace)")
    end
end

local conditional = { EQ = true, LT = true, LE = true, TEST = true, TESTSET = true }
local noWrite = { SETGLOBAL = true, SETUPVAL = true, SETTABLE = true, SETLIST = true, EQ = true, LT = true, LE = true, TEST = true, JMP = true, RETURN = true, CLOSE = true }

local needed = {}
for _, fn in ipairs(functions) do
    if fn.Needed then
        Parse(fn)
        needed[#needed + 1] = fn
    end
end

local function Copy(regs)
    local copy = {}
    for r, v in pairs(regs) do
        copy[r] = v
    end
    return copy
end

-- The register states on every path into one instruction, merged: a register keeps its value only where all paths
-- agree (the values are never changed in place, so the same table means the same value)
local function Merge(states)
    local merged = {}
    for r, v in pairs(states[1]) do
        local same = true
        for i = 2, #states do
            if states[i][r] ~= v then
                same = false
                break
            end
        end
        if same then
            merged[r] = v
        end
    end
    return merged
end

for _, fn in ipairs(needed) do
    local path, code = fn.Path, fn.Code
    -- A loop head (the target of a backward jump) is reached again from below with values not seen yet: it forgets all
    local loopHeads = {}
    for _, ins in ipairs(code) do
        local to = tonumber(ins.Comment:match("^to (%d+)"))
        if to and to <= ins.Pc then
            loopHeads[to] = true
        end
    end

    local regs = {}         -- nil while the code is reached by no fall-through (after a jump or return)
    local arrivals = {}     -- pc -> the register states of the forward jumps to it
    local function JumpTo(target, state)
        arrivals[target] = arrivals[target] or {}
        table.insert(arrivals[target], state)
    end
    local function ClearFrom(first)
        for r in pairs(regs) do
            if r >= first then
                regs[r] = nil
            end
        end
    end
    local pseudo = 0 -- upvalue pseudo-instructions still to skip after a CLOSURE
    for _, ins in ipairs(code) do
        local incoming = arrivals[ins.Pc]
        if incoming then
            if regs then
                table.insert(incoming, 1, regs)
            end
            regs = Merge(incoming)
        end
        if not regs or loopHeads[ins.Pc] then
            regs = {}
        end
        local op, a, b, c, line = ins.Op, ins.A, ins.B, ins.C, ins.Line
        local to = tonumber(ins.Comment:match("^to (%d+)"))
        if pseudo > 0 then
            -- a closure's upvalue pseudo-instruction (MOVE or GETUPVAL), not a register write
            pseudo = pseudo - 1
        elseif op == "GETGLOBAL" then
            regs[a] = { Global = true, Root = ins.Comment, Path = {}, Line = line }
        elseif op == "GETTABLE" then
            local source = regs[b]
            local key = c and c < 0 and CommentConstants(ins.Comment)[1]
            if source and source.Global and key and key.String then
                if source.Root:find("^C_") and #source.Path == 0 then
                    CheckCApi(path, line, source.Root .. "." .. key.String)
                end
                regs[a] = Child(source, key.String, line)
            else
                regs[a] = nil
            end
        elseif op == "MOVE" then
            regs[a] = regs[b]
        elseif op == "LOADK" then
            local constant = CommentConstants(ins.Comment)[1]
            regs[a] = constant and constant.String and { Constant = constant.String } or nil
        elseif op == "SELF" then
            local source = regs[b]
            local method = c and c < 0 and CommentConstants(ins.Comment)[1]
            if source and source.Global and method and (method.String == "SetScript" or method.String == "HookScript") and not IsOwn(source.Root) then
                regs[a] = { Method = method.String, Target = source, Line = line }
            else
                regs[a] = nil
            end
            regs[a + 1] = source
        elseif op == "SETTABLE" then
            local target = regs[a]
            if target and target.Global then
                local keyName = "[]"
                if b < 0 then
                    local key = CommentConstants(ins.Comment)[1]
                    keyName = key and key.String or "[]"
                end
                local name = FullName(target) .. (keyName == "[]" and keyName or "." .. keyName)
                if target.Root:find("^C_") then
                    Report("c-namespace-write", "Error", path, line, "cwrite", name, "assigns '" .. name .. "' into a C_ namespace, Blizzard's own table: shim a missing API into a file-local function instead (.claude/rules/taint.md)")
                elseif not IsOwn(target.Root) then
                    Report("blizzard-frames", "Error", path, line, "field", name, "writes '" .. name .. "' on Blizzard's frame or table, whose code then reads the addon's value: keep it in the addon's own table (.claude/rules/taint.md); " .. reviewHint)
                end
            end
        elseif op == "CALL" or op == "TAILCALL" then
            local callee = regs[a]
            if callee and callee.Method then
                local script = regs[a + 2] and regs[a + 2].Constant or "?"
                local name = FullName(callee.Target) .. ":" .. script
                if callee.Method == "SetScript" then
                    Report("blizzard-frames", "Error", path, callee.Line, "setscript", name, "replaces Blizzard's '" .. name .. "' handler with SetScript: never set a script on Blizzard's frames (.claude/rules/taint.md); " .. reviewHint)
                else
                    Report("blizzard-frames", "Error", path, callee.Line, "hookscript", name, "hooks Blizzard's '" .. name .. "' with HookScript: the addon's code then runs inside Blizzard's (.claude/rules/taint.md); " .. reviewHint)
                end
            elseif callee and callee.Global then
                local full = FullName(callee)
                if full == "hooksecurefunc" then
                    local first, second = regs[a + 1], regs[a + 2]
                    local name
                    if first and first.Constant and not IsOwn(first.Constant) then
                        name = first.Constant
                    elseif first and first.Global and not IsOwn(first.Root) then
                        name = FullName(first) .. ":" .. (second and second.Constant or "?")
                    end
                    if name then
                        Report("blizzard-frames", "Error", path, callee.Line, "hook", name, "hooks Blizzard's '" .. name .. "' with hooksecurefunc: the addon's code then runs inside Blizzard's call; " .. reviewHint)
                    end
                elseif full == "SetCVar" or full == "SetCVarBitfield" or (callee.Root == "C_CVar" and #callee.Path == 1 and (callee.Path[1]:find("^Set") or callee.Path[1]:find("^Reset"))) then
                    local cvar = regs[a + 1] and regs[a + 1].Constant or "?"
                    Report("set-cvar", "Error", path, callee.Line, "cvar", cvar, "sets the CVar '" .. cvar .. "' (" .. full .. "): every CVAR_UPDATE handler then runs under the addon's taint; leave CVars to the player (.claude/rules/taint.md), or list the case in .claude/tools/Check-Repo.blizzard-api with its reason")
                end
            end
            ClearFrom(a)
        elseif op == "CLOSURE" then
            regs[a] = nil
            pseudo = upvalueCounts[path .. "@" .. (ins.Comment:match("^(%x+)") or "")] or 0
        elseif op == "LOADNIL" then
            for r = a, b do
                regs[r] = nil
            end
        elseif op == "VARARG" or op == "TFORLOOP" then
            ClearFrom(a)
        elseif op == "FORPREP" or op == "FORLOOP" then
            for r = a, a + 3 do
                regs[r] = nil
            end
            if op == "FORPREP" and to then
                JumpTo(to, regs)
                regs = nil
            end
        elseif op == "JMP" then
            if to and to > ins.Pc then
                JumpTo(to, regs)
            end
            regs = nil
        elseif op == "RETURN" then
            regs = nil
        elseif op == "TESTSET" then
            -- jumps over the next instruction with R(A) untouched, or falls through to it with R(A) = R(B)
            JumpTo(ins.Pc + 2, Copy(regs))
            regs[a] = regs[b]
        elseif conditional[op] then
            JumpTo(ins.Pc + 2, Copy(regs))
        elseif op == "LOADBOOL" then
            regs[a] = nil
            if c ~= 0 then
                JumpTo(ins.Pc + 2, regs)
                regs = nil
            end
        elseif not noWrite[op] then
            regs[a] = nil
        end
    end
end

local ruleOfKind = { cvar = "set-cvar", cwrite = "c-namespace-write", capi = "c-api" }
for _, entry in ipairs(allow) do
    if not entry.Used then
        local rule = ruleOfKind[entry.Kind] or "blizzard-frames"
        findings[#findings + 1] = table.concat({ rule, "Error", allowPath:gsub("\\", "/"), entry.Line, entry.Kind, entry.Name, "the allowlist line '" .. entry.Name .. "' (" .. entry.Kind .. ") matches no finding any more: remove it" }, "\t")
    end
end

io.stdout:write(table.concat(findings, "\n"), #findings > 0 and "\n" or "")