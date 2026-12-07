local _, addon = ...

-- One owner per saved variable (docs/work/2026-12-07-saved-data-owners). Each owner file (SavedVariables/) is the only
-- code that names its saved variable: it declares every top-level key with the module that may write it, and holds the
-- write functions everything else calls. Reads go through Get, which hands out the live value (never a copy or a proxy,
-- so a read costs what a direct read cost); writing into what Get handed out is the saved-data-writes lint rule's to
-- catch. Table and Set are for a key's own module only (a feature's records, the options window's place).
-- Nothing here moves or deletes a key: that is a numbered migration's job (Settings/Migrations.lua).
addon.SavedVariables = {}
local savedVariables = addon.SavedVariables

local owners = {} -- every owner New made, in order

local function SortedList(list)
    table.sort(list)
    return table.concat(list, ", ")
end

-- A key path as the test write log and the snapshot diff write it: KrowiAF_SavedData.CharacterList["Player-1-..."].Points
local function PathPart(key)
    if type(key) == "string" and key:match("^[%a_][%w_]*$") then
        return "." .. key
    end
    if type(key) == "string" then
        return ("[%q]"):format(key)
    end
    return "[" .. tostring(key) .. "]"
end

savedVariables.PathPart = PathPart

function savedVariables.Path(name, ...)
    local parts = { name }
    for i = 1, select("#", ...) do
        parts[#parts + 1] = PathPart((select(i, ...)))
    end
    return table.concat(parts)
end

-- spec:
--   Name           the saved variable's global name
--   Label          the debug report's prefix ("saved data")
--   FormatVersion  the format this version reads; the saved table's own Version, a number, says which it holds, and no
--                  Version is the format before any was stamped (1)
--   Global()       the global's current value; read on every call, since code not yet moved to the owner may make the
--                  table after the load (KrowiAF_DebugTable = KrowiAF_DebugTable or {})
--   Assign(t)      sets the global, for an owner that makes its table (Create, or Table on a variable not saved yet)
--   Create         the load makes the table on a first install
--   Defaults(sv)   the keys the load makes, as the code before the owners made them
--   Keys           { key = module }: the declared keys and the file that may write each through Table or Set
--   Runner         { key = true }: keys only the migration runner reads and clears
--   Retired        { key = true }: keys no code reads any more; reported, never deleted here
--   RunnerVersion  Version is the old integrity manager's mark until migration 1 ran (KrowiAF_SavedData)
--   Unversioned    the format a table without a Version holds (default FormatVersion); below FormatVersion, the table
--                  waits for its conversion (Settings/Conversion.lua, migration 4)
--   Converts       while the table waits for its conversion: "all" (the owner works on a stand-in, as when detached) or
--                  { key = true } (only those keys are read and written on a stand-in, the rest stay live); either way
--                  nothing reads or writes the old shape
--   AfterLoad()    at the end of Load, once the owner hands out its tables (the registry's id lookup)
function savedVariables.New(spec)
    local owner = { Log = {}, FormatVersion = spec.FormatVersion, Detached = false, Unconverted = false, Name = spec.Name }
    local keys, runner, retired = {}, spec.Runner or {}, spec.Retired or {}
    for key, module in next, spec.Keys or {} do
        keys[key] = module
    end
    local standIn -- while detached: the table the owner reads and writes instead of the global, never saved
    local pending, pendingStandIn -- while only some keys wait for their conversion: those keys, and their stand-in
    local writes = {} -- name -> describe(...): the paths a write function changes, for the test write log only

    -- key: the top-level key; module: the file that may write it through Table or Set
    function owner.DeclareKey(key, module)
        assert(type(key) == "string" and type(module) == "string", spec.Name .. ": DeclareKey(key, module)")
        assert(key ~= "Version" and not runner[key] and not retired[key], spec.Name .. ": " .. key .. " is no live key")
        keys[key] = module
    end

    -- for key, module in Declared(): every declared key (read only)
    function owner.Declared()
        return next, keys, nil
    end

    -- The file that may write key through Table or Set, nil for an undeclared key
    function owner.ModuleOf(key)
        return keys[key]
    end

    -- The table the owner works on: the global, or the stand-in while detached; nil while the variable is not saved
    function owner.Data()
        return standIn or spec.Global()
    end

    -- The check is written out in each accessor rather than called: Get runs in the tooltips and the login walk, where one
    -- more call per read shows (bench-playtime.lua)
    local undeclared = spec.Name .. ": the undeclared key "

    -- The key's live value, for reading; nil when it was never written; creates nothing
    function owner.Get(key)
        if not keys[key] then
            error(undeclared .. tostring(key), 2)
        end
        local sv = pending and pending[key] and pendingStandIn or standIn or spec.Global()
        return sv and sv[key]
    end

    -- The key's live table, made in place when absent (the variable too). For the key's own module; fetch it once per
    -- operation, never across a Set that replaces it
    function owner.Table(key)
        if not keys[key] then
            error(undeclared .. tostring(key), 2)
        end
        local sv = pending and pending[key] and pendingStandIn or standIn or spec.Global()
        if sv == nil then
            sv = {}
            spec.Assign(sv)
        end
        local t = sv[key]
        if t == nil then
            t = {}
            sv[key] = t
        end
        return t
    end

    -- Replaces the key's value; nil clears it. For the key's own module
    function owner.Set(key, value)
        if not keys[key] then
            error(undeclared .. tostring(key), 2)
        end
        local sv = pending and pending[key] and pendingStandIn or standIn or spec.Global()
        if sv == nil then
            if value == nil then
                return
            end
            sv = {}
            spec.Assign(sv)
        end
        sv[key] = value
    end

    -- An owner write: name is the function's name on the owner, describe(...) returns the key paths a call with those
    -- arguments changes ({ key, subkey, ... } each), which only the test write log reads. A path is the shallowest table
    -- the call may make or remove: a write that makes a key's table names the key, not the entry it puts in it
    function owner.Write(name, describe, fn)
        writes[name] = describe
        owner[name] = fn
    end

    -- At ADDON_LOADED, after the migrations (Settings/Migrations.lua): checks the format of sv, the value the game read
    -- from the saved file, makes the table and its defaults where the code before the owners made them, and reports the
    -- keys nothing declares and the retired keys still saved. A file from a newer KAF detaches the owner: it then works
    -- on a stand-in for the session, so neither this version's reads nor its writes touch that file.
    -- settingsVersion: KrowiAF_Settings.Version after the migrations
    function owner.Load(sv, settingsVersion)
        standIn, owner.Detached, owner.Unconverted, pending, pendingStandIn = nil, false, false, nil, nil
        local version = type(sv) == "table" and sv.Version or nil
        if spec.RunnerVersion and (settingsVersion or 0) < 1 then
            version = nil -- the old integrity manager's mark until migration 1 clears it
        end
        if type(version) ~= "number" then
            version = nil
        end
        if version and version > spec.FormatVersion then
            standIn, owner.Detached = {}, true
            if spec.Defaults then
                spec.Defaults(standIn)
            end
            owner.Log[#owner.Log + 1] = ("%s: the saved file is from a newer version (format %d, this version reads %d); it is left as it is and nothing is saved this session")
                :format(spec.Label, version, spec.FormatVersion)
            if spec.AfterLoad then
                spec.AfterLoad()
            end
            return
        end
        if sv == nil then
            if not spec.Create then
                return
            end
            sv = {}
            if spec.Converts then
                sv.Version = spec.FormatVersion -- made now, so in the current format
                version = spec.FormatVersion
            end
            spec.Assign(sv)
        end
        -- A table waiting for its conversion (it failed, or migration 1 waits for an update): its converted keys, or the
        -- whole of it, on a stand-in for the session; the old shape is neither read nor written
        if spec.Converts and (version or spec.Unversioned or spec.FormatVersion) < spec.FormatVersion then
            owner.Unconverted = true
            if spec.Converts == "all" then
                standIn, owner.Detached = {}, true
                if spec.Defaults then
                    spec.Defaults(standIn)
                end
                owner.Log[#owner.Log + 1] = spec.Label .. ": not converted yet; this session works on a stand-in, nothing of it is saved"
                if spec.AfterLoad then
                    spec.AfterLoad()
                end
                return
            end
            pending, pendingStandIn = spec.Converts, {}
            if spec.Defaults then
                spec.Defaults(pendingStandIn)
            end
            local names = {}
            for key in next, pending do
                names[#names + 1] = key
            end
            owner.Log[#owner.Log + 1] = spec.Label .. ": not converted yet; " .. SortedList(names) .. " on a stand-in this session, nothing of it saved"
        end
        if spec.Defaults then
            spec.Defaults(sv)
        end
        local unknown, old = {}, {}
        for key in next, sv do
            if retired[key] then
                old[#old + 1] = tostring(key)
            elseif not keys[key] and not runner[key] and key ~= "Version" then
                unknown[#unknown + 1] = tostring(key)
            end
        end
        if #unknown > 0 then
            owner.Log[#owner.Log + 1] = spec.Label .. ": keys nothing declares: " .. SortedList(unknown)
        end
        if #old > 0 then
            owner.Log[#owner.Log + 1] = spec.Label .. ": retired keys still saved: " .. SortedList(old)
        end
        if spec.AfterLoad then
            spec.AfterLoad()
        end
    end

    -- Test seam (savedVariables.StartWriteLog below): while a log runs, every owner write, Table and Set hands the path
    -- it may change to add(path); outside a test the functions are the plain ones, so a player pays nothing
    local originals
    function owner.StartWriteLog(add)
        if originals then
            return
        end
        originals = {}
        local function Add(...)
            add(savedVariables.Path(spec.Name, ...))
        end
        for name, describe in next, writes do
            local fn = owner[name]
            originals[name] = fn
            owner[name] = function(...)
                for _, path in next, describe(...) or {} do
                    Add(unpack(path))
                end
                return fn(...)
            end
        end
        -- Table and Set name a whole key: its path made once, so a background job that takes its table on every run (Event
        -- reminders' refresh) allocates nothing under the log either (the memory suite measures it)
        local keyPaths = {}
        local function AddKey(key)
            local path = keyPaths[key]
            if not path then
                path = savedVariables.Path(spec.Name, key)
                keyPaths[key] = path
            end
            add(path)
        end
        local plainTable, plainSet = owner.Table, owner.Set
        originals.Table, originals.Set = plainTable, plainSet
        owner.Table = function(key)
            AddKey(key)
            return plainTable(key)
        end
        owner.Set = function(key, value)
            AddKey(key)
            return plainSet(key, value)
        end
    end

    function owner.StopWriteLog()
        if not originals then
            return
        end
        for name, fn in next, originals do
            owner[name] = fn
        end
        originals = nil
    end

    owners[#owners + 1] = owner
    return owner
end

-- for _, owner in Owners(): every owner, in the order their files load
function savedVariables.Owners()
    return next, owners, nil
end

-- The test write log: every log started and not yet stopped gets every path, so two checks that overlap (a login run
-- while another suite's copy runs) each see their own suite's writes; the owners' plain functions come back once the
-- last log stops. StopWriteLog() without a log stops them all
local activeLogs = {}
local function AddToLogs(path)
    for log in next, activeLogs do
        if not log.Seen[path] then -- each path once: a log grows with the paths written, not with the writes
            log.Seen[path] = true
            log.Paths[#log.Paths + 1] = path
        end
    end
end

function savedVariables.StartWriteLog(log)
    log.Paths = log.Paths or {}
    log.Seen = log.Seen or {}
    activeLogs[log] = true
    for _, owner in next, owners do
        owner.StartWriteLog(AddToLogs)
    end
end

function savedVariables.StopWriteLog(log)
    if log then
        activeLogs[log] = nil
    else
        activeLogs = {}
    end
    if next(activeLogs) then
        return
    end
    for _, owner in next, owners do
        owner.StopWriteLog()
    end
end