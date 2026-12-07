local _, addon = ...

-- KrowiAF_SavedData's owner (docs/work/2026-12-07-saveddata-owner): the account-wide table for what is not a setting,
-- such as the characters, the excluded achievements, the registered tabs, window places and the features' own records.
-- Each top-level key is declared once, by the code that owns it, while its file loads; a feature declares its own keys
-- there too, not in Start, so a switched-off feature's data stays known. Nothing here moves or deletes a key: that is
-- a numbered migration's job (Settings/Migrations.lua). Files that still name KrowiAF_SavedData directly are listed in
-- .claude/tools/Check-Repo.ignore (the saved-data rule); each moves to Get, Table and Set when its area is rebuilt.
addon.SavedData = {}
local savedData = addon.SavedData

savedData.Log = {} -- the load's messages, printed by Diagnostics.Load when debug info is on

local owners = {} -- key -> the area or feature that owns it

-- Keys only the migration runner reads and clears: the old data integrity manager's marks (Migrations.lua, Clear)
local runnerKeys = { Build = true, Version = true, Fixes = true, Verifications = true }

-- Keys no code reads any more. Migration 1 deletes the first eleven (its deadSavedDataKeys, and AlertSystem); the next
-- numbered migration deletes the rest: Characters, from KAF's first versions, and BrowsingHistory, which
-- BrowsingHistory.lua clears at every load since 100.3
local retiredKeys = {
    CalendarEventsCache = true, CalendarEventsCacheTest = true, DFHashVerify = true, VerifyHash = true, ElvUISkin = true,
    GW2_UISkin = true, FeaturesTutorial = true, WatchedAchievements = true, ActiveEvents = true, DebugTable = true,
    AlertSystem = true, Characters = true, BrowsingHistory = true,
}

-- key: the top-level key; owner: who owns it, in words (an area of the core, or the feature that declares it)
function savedData.DeclareKey(key, owner)
    assert(type(key) == "string" and type(owner) == "string", "addon.SavedData.DeclareKey(key, owner)")
    assert(not runnerKeys[key] and not retiredKeys[key], "addon.SavedData: " .. key .. " is no live key")
    owners[key] = owner
end

-- for key, owner in Declared(): every declared key (read only)
function savedData.Declared()
    return next, owners, nil
end

function savedData.Owner(key)
    return owners[key]
end

local function Check(key)
    if not owners[key] then
        error("addon.SavedData: the undeclared key " .. tostring(key), 3)
    end
end

-- The key's value, nil when it was never written; creates nothing
function savedData.Get(key)
    Check(key)
    return KrowiAF_SavedData[key]
end

-- The key's live table, made in place when absent. Fetch it once per operation, never across a Set that replaces it
function savedData.Table(key)
    Check(key)
    local t = KrowiAF_SavedData[key]
    if t == nil then
        t = {}
        KrowiAF_SavedData[key] = t
    end
    return t
end

-- Replaces the key's value; nil clears it
function savedData.Set(key, value)
    Check(key)
    KrowiAF_SavedData[key] = value
end

local function SortedList(list)
    table.sort(list)
    return table.concat(list, ", ")
end

-- At ADDON_LOADED, right after the migrations and before any reader: the table the game read from the saved file, or a
-- new one on a first install; then, for the debug report, the keys no code declares and the retired keys still saved.
-- A key nobody declared is reported, never deleted: it may be a newer version's, or a feature's that failed to load.
function savedData.Load()
    KrowiAF_SavedData = KrowiAF_SavedData or {}
    local unknown, retired = {}, {}
    for key in next, KrowiAF_SavedData do
        if retiredKeys[key] then
            retired[#retired + 1] = tostring(key)
        elseif not owners[key] and not runnerKeys[key] then
            unknown[#unknown + 1] = tostring(key)
        end
    end
    if #unknown > 0 then
        savedData.Log[#savedData.Log + 1] = "saved data: keys nothing declares: " .. SortedList(unknown)
    end
    if #retired > 0 then
        savedData.Log[#savedData.Log + 1] = "saved data: retired keys still saved: " .. SortedList(retired)
    end
end