local _, addon = ...

-- The test write check (docs/work/2026-12-07-saved-data-owners, Done when 2): around a suite, a copy of every owned saved
-- variable before, the owners' write log while it runs (SavedVariables/Owner.lua, StartWriteLog), and after it every path
-- that changed without an owner write naming it. The in-game runner (Tests/Tests.lua) and the headless runner
-- (.claude/tools/headless/run-tests.lua) load this same file.
--   local session = savedWrites.Start()        copy and log; inside a coroutine the copy yields every few thousand tables
--   local result = savedWrites.Check(session)  { Unlogged = { path, ... }, Pending = { path, ... }, Covered = n }
-- A path whose key is still written directly until its area moves to its owner (Pending below) is reported, not failed;
-- Check(session, { Strict = true }) fails those too.
addon.SavedWrites = {}
local savedWrites = addon.SavedWrites
local savedVariables = addon.SavedVariables
local PathPart = savedVariables.PathPart

-- The runner's own records, written by the runner around every suite
local skipped = { ["KrowiAF_DebugTable.Tests"] = true }

-- Keys still written directly, by path; stage 2 empties this list area by area
savedWrites.Pending = {
    -- characters: the Data Manager's flags and Ignore (Features/DataManager/Characters.lua)
    ["KrowiAF_SavedData.CharacterList"] = true,
    -- excluded (Objects/Achievement.lua, Data/SpecialCategories.lua), tabs (Api/, Gui/Gui.lua), windows (Gui/), the options window
    ["KrowiAF_SavedData.ExcludedAchievements"] = true,
    ["KrowiAF_SavedData.Tabs"] = true,
    ["KrowiAF_SavedData.TabKeys"] = true,
    ["KrowiAF_SavedData.RememberLastPosition"] = true,
    ["KrowiAF_SavedData.FirstTimeSetUp"] = true,
    ["KrowiAF_SavedData.OptionsWindow"] = true,
    -- Event reminders and the Pop Out (Features/)
    ["KrowiAF_SavedData.ActiveEventPopUpsShown"] = true,
    ["KrowiAF_SavedData.ActiveEventChatMessagesShown"] = true,
    ["KrowiAF_SavedData.UpcomingCalendarEventPopUpsShown"] = true,
    ["KrowiAF_SavedData.UpcomingCalendarEventChatMessagesShown"] = true,
    ["KrowiAF_SavedData.EventObservations"] = true,
    ["KrowiAF_SavedData.AchievementPopouts"] = true,
    ["KrowiAF_SavedData.LastPopoutPosition"] = true,
    ["KrowiAF_SavedData.PopoutHideDebug"] = true,
    ["KrowiAF_SavedData.PopoutLifecycleLog"] = true,
    -- the debug tools and the map verifier
    ["KrowiAF_DebugTable"] = true,
    ["KrowiAF_MapVerifier"] = true,
}

local yieldEvery = 2000 -- tables copied or compared between two yields, inside a coroutine
local visited = 0
local function Step()
    visited = visited + 1
    if visited >= yieldEvery then
        visited = 0
        if coroutine.running() then
            coroutine.yield()
        end
    end
end

local function Copy(t)
    Step()
    local copy = {}
    for k, v in next, t do
        copy[k] = type(v) == "table" and Copy(v) or v
    end
    return copy
end

function savedWrites.Start()
    local session = { Log = { Paths = {} }, Before = {} }
    for _, owner in savedVariables.Owners() do
        local data = owner.Data()
        session.Before[owner.Name] = type(data) == "table" and Copy(data) or data
    end
    savedVariables.StartWriteLog(session.Log)
    return session
end

-- Walks old against new below path; a path the log names covers everything under it. pending: the Pending entry above
-- path, if any
local function Diff(old, new, path, pending, out)
    Step()
    if out.Logged[path] then
        out.Covered = out.Covered + 1
        return
    end
    if skipped[path] then
        return
    end
    if not pending and not out.Strict and savedWrites.Pending[path] then
        pending = path
    end
    if type(old) == "table" and type(new) == "table" then
        for k, v in next, old do
            Diff(v, new[k], path .. PathPart(k), pending, out)
        end
        for k, v in next, new do
            if old[k] == nil then
                Diff(nil, v, path .. PathPart(k), pending, out)
            end
        end
        return
    end
    if old ~= new or type(old) == "table" or type(new) == "table" then
        if pending then
            out.Pending[#out.Pending + 1] = path
            out.PendingKeys[pending] = true
        else
            out.Unlogged[#out.Unlogged + 1] = path
        end
    end
end

-- opts.Strict: no key counts as pending
function savedWrites.Check(session, opts)
    savedVariables.StopWriteLog(session.Log)
    local out ={ Logged = {}, Strict = opts and opts.Strict, Unlogged = {}, Pending = {}, PendingKeys = {}, Covered = 0 }
    for _, path in next, session.Log.Paths do
        out.Logged[path] = true
    end
    for _, owner in savedVariables.Owners() do
        local before, now = session.Before[owner.Name], owner.Data()
        if before ~= nil or now ~= nil then
            Diff(before, now, owner.Name, nil, out)
        end
    end
    table.sort(out.Unlogged)
    table.sort(out.Pending)
    return { Unlogged = out.Unlogged, Pending = out.Pending, PendingKeys = out.PendingKeys, Covered = out.Covered }
end

-- The result as the runners report it: a FAIL line when a path changed without an owner write, else nothing; and an
-- observation with the counts and the pending keys, never a PASS line, so a run that skipped everything still passes
-- nothing
function savedWrites.Report(suiteName, result)
    local keys = {}
    for key in next, result.PendingKeys do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    local observation = ("saved-writes: %d changed through owner writes; written directly, pending: %s"):format(result.Covered,
        #keys > 0 and table.concat(keys, ", ") or "none")
    if #result.Unlogged == 0 then
        return nil, observation
    end
    local line = ("%s/saved-writes: FAIL changed without an owner write: %s"):format(suiteName, table.concat(result.Unlogged, ", "))
    return { Name = "saved-writes", Status = "FAIL", Line = line }, observation
end