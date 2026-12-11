local _, addon = ...

-- The migration runner for every saved variable (docs/work/2026-11-25-settings-store, requirements 11-15), which
-- replaces Data/DataIntegrityManager.lua. KrowiAF_Settings.Version (absent is 0) counts the migrations run, and
-- migrations.Steps lists them in order (docs/work/2026-12-07-migration-runner): migration 1 moves AceDB's three
-- databases into the settings store and carries the DataIntegrityManager's steps over; migration 2 drops the values of
-- the Data Manager's old window; migration 3 drops the filters' old working flags. A new migration is one entry at the
-- end of the list, { Name = <what its log line says it did>, Run = function(sv) ... return <count> end }: safe to run
-- twice, since an error stops it midway and it runs again at the next load.
-- It reads and writes raw tables only and calls nothing that reads a setting: Diagnostics is not loaded yet, and its
-- debug switch is one of the values being moved. Its messages wait in Log until Diagnostics.Load prints them.
addon.Settings.Migrations = {}
local migrations = addon.Settings.Migrations
local check = addon.Settings.Check

-- On since the final build (plan step 12, Krowi 2026-11-27). Off, the migration runs at every load and the addon runs on its
-- result, but Version is not set and the old tables are not cleared: how the branch ran until the headless proof, the
-- dry run on real files and the in-game runs were green. The old variables stay on the .toc either way, so a player
-- who returns months later is still migrated.
migrations.ClearOld = true

migrations.Log = {}       -- the runner's messages, printed by Diagnostics.Load when debug info is on
migrations.Failed = nil   -- KrowiAF_Settings.MigrationFailed when the check failed: the chat line's cue

local function Log(text)
    migrations.Log[#migrations.Log + 1] = text
end

local function Copy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in next, value do copy[k] = Copy(v) end
    return copy
end

-- An error with the stack where it happened, for the failure record a player's saved file carries
local function Traceback(err)
    return tostring(err) .. "\n" .. tostring(debugstack(2))
end

-- An error's message without its stack, for the log
local function Message(err)
    return (tostring(err):match("^[^\n]*"))
end

-- Legion Assaults became one reminder on 5175 (docs/work/2026-10-21-fixed-event-schedules); today's solution 1 of the
-- DataIntegrityManager, run on a copy of the old options profiles. It runs once, marked in fixes; a first install has
-- nothing to merge. AceDB saved a toggle only when it differed from its default, on, so in each profile the one toggle
-- is on if any of the four zones' was, and the other three ids go. On is written as true, not nil.
local legionAssaultZones = { 5177, 5178, 5210 } -- Highmountain, Stormheim, Val'sharah; 5175 Azsuna is the one kept
function migrations.MergeLegionAssaultToggles(profiles, fixes, firstTime)
    if fixes.MergeLegionAssaultToggles then return end
    fixes.MergeLegionAssaultToggles = true
    if firstTime then return end
    for _, profile in next, profiles or {} do
        local world = type(profile) == "table" and type(profile.EventReminders) == "table" and profile.EventReminders.WorldEvents
        if type(world) == "table" then
            local anyOn = world[5175] ~= false
            for _, id in ipairs(legionAssaultZones) do
                anyOn = anyOn or world[id] ~= false
                world[id] = nil
            end
            if anyOn then world[5175] = true end
        end
    end
end

-- KrowiAF_SavedData keys no code reads any more (renames.md, Not carried over)
local deadSavedDataKeys = { "CalendarEventsCache", "CalendarEventsCacheTest", "DFHashVerify", "VerifyHash", "ElvUISkin",
    "GW2_UISkin", "FeaturesTutorial", "WatchedAchievements", "ActiveEvents", "DebugTable" }

-- Migration 1's steps on KrowiAF_SavedData and KrowiAF_Achievements (12.5, 12.6): in place, not copied (the records
-- are 7 MB on a large account), and safe to run twice. Their run-once marks (Verifications) go only with the clear.
local function SavedDataSteps(sv, context)
    local savedData = sv.SavedData
    if type(savedData) ~= "table" then return end
    savedData.AlertSystem = nil -- the copy of the pop-ups' grow direction the game's toasts read before #188
    for _, key in ipairs(deadSavedDataKeys) do savedData[key] = nil end
    -- a character's missing name and realm, from its GUID (Player-<server id>-<hex id>)
    if type(savedData.CharacterList) == "table" then
        for guid, character in next, savedData.CharacterList do
            if type(guid) == "string" and type(character) == "table" then
                local _, realm, name = guid:match("^([^-]*)-([^-]*)-([^-]*)")
                if character.Name == nil then character.Name = name end
                if character.Realm == nil then character.Realm = realm end
            end
        end
    end
    -- on Retail, the account-wide achievements out of the per-character records, once
    local achievements, verifications = sv.Achievements, savedData.Verifications
    if context.IsMainline and type(achievements) == "table"
        and not (type(verifications) == "table" and verifications.AchievementsData) then
        for id, record in next, type(achievements.Completed) == "table" and achievements.Completed or {} do
            if type(record) == "table" and context.IsAccountWide(id) then record.EarnedBy = nil end
        end
        local notCompleted = type(achievements.NotCompleted) == "table" and achievements.NotCompleted or {}
        for id in next, notCompleted do
            if context.IsAccountWide(id) then notCompleted[id] = nil end
        end
        if type(verifications) ~= "table" then
            verifications = {}
            savedData.Verifications = verifications
        end
        verifications.AchievementsData = true
        Log("migration 1: account-wide achievements dropped from the character records")
    end
end

local function NewStore()
    return { Account = {}, Options = { Profiles = {}, ProfileOf = {} }, Filters = { Profiles = {}, ProfileOf = {} } }
end

-- The old tables, with the Legion Assaults merge on a copy of the options profiles unless it ran before
local function ReadOld(sv, context, legionMerged)
    local options = type(sv.Options) == "table" and type(sv.Options.profiles) == "table" and Copy(sv.Options.profiles) or {}
    if not legionMerged then migrations.MergeLegionAssaultToggles(options, {}, false) end
    return check.Old(sv, options, context)
end

-- Migration 1, built aside: every old value moved by the rename table, every old profile kept (also an empty one)
local function Build(old)
    local new = NewStore()
    for name in next, old.OptionsProfiles do new.Options.Profiles[name] = {} end
    for _, name in ipairs(old.FilterProfileNames) do new.Filters.Profiles[name] = {} end
    check.Records(old, function(record, value) check.Move(new, record, value, old) end)
    return new
end

-- The old variables out of the saved file, and the DataIntegrityManager's marks with them (12.5)
local function Clear(sv)
    sv.Options, sv.Filters, sv.SearchOptions = nil, nil, nil
    if type(sv.SavedData) == "table" then
        sv.SavedData.Build, sv.SavedData.Version, sv.SavedData.Fixes, sv.SavedData.Verifications = nil, nil, nil, nil
    end
end

local function LogNotCarried(notCarried)
    for _, line in ipairs(notCarried) do Log("migration 1: not carried, " .. line) end
end

-- Whether the player set what a failed record names since the failure, in its scope (Settings/Store.lua, Touch and
-- the logout save's marks for a live table changed in place). A filter or search value counts as set when its table
-- changed at all since (the store does not see which field), or its whole profile was copied, reset or deleted.
local function Touched(record, touched)
    local section, profile = record.Section, tostring(record.Profile)
    if section == "profileOf" then return touched["profileOf:" .. record.System .. ":" .. tostring(record.Character)] == true end
    if section == "filters" or section == "search" then
        return touched["filters:" .. profile .. ":*"] == true or touched["filters:" .. profile .. ":" .. section] == true
    end
    if section ~= "options" then return false end
    local kind, key, _, account = check.Home(record.Path)
    if not kind then return false end
    if account then return touched["account:" .. key] == true end
    return touched["options:" .. profile .. ":" .. key] == true or touched["options:" .. profile .. ":*"] == true
end

local function LogFailures(failures)
    for n = 1, math.min(#failures, 20) do
        local record = failures[n]
        Log(("migration 1: failing, %s %s %s"):format(record.Section, tostring(record.Profile or record.System or record.Variable),
            check.Join(record.Path or { record.Character })))
    end
    if #failures > 20 then Log(("migration 1: failing, and %d more"):format(#failures - 20)) end
end

-- After a failure, with a new addon version: the failed records (all, when the first run errored) moved again from the
-- old tables where the player has not set the key since, checked again, cleared on a pass
local function Retry(sv, context, settings, failed, dataError)
    -- the character of the first run: its options profile gave the account values, also when another one logs in now
    local first = setmetatable({ Character = failed.Character or context.Character }, { __index = context })
    local old = ReadOld(sv, first, failed.LegionMerged)
    settings.Account = type(settings.Account) == "table" and settings.Account or {}
    for _, section in ipairs({ "Options", "Filters" }) do
        local data = type(settings[section]) == "table" and settings[section] or {}
        settings[section] = data
        data.Profiles = type(data.Profiles) == "table" and data.Profiles or {}
        data.ProfileOf = type(data.ProfileOf) == "table" and data.ProfileOf or {}
    end
    local records = failed.Paths
    if records == nil then
        records = {}
        check.Records(old, function(record) records[#records + 1] = record end)
    end
    local touched, again = type(failed.Touched) == "table" and failed.Touched or {}, {}
    for _, record in ipairs(records) do
        if not Touched(record, touched) then
            again[#again + 1] = record
            check.Move(settings, record, check.OldValue(old, record), old)
        end
    end
    local failures = check.Run(old, settings, again)
    Log(("migration 1 again: %d records moved again, %d still failing"):format(#again, #failures))
    LogFailures(failures)
    if #failures == 0 and not dataError then
        settings.MigrationFailed = nil
        settings.Version = 1
        Clear(sv)
        return "migrated"
    end
    failed.AddonVersion, failed.Paths, failed.Error = context.AddonVersion, failures, dataError
    migrations.Failed = failed
    return "failed"
end

-- Migration 1 on the saved variables; Version 1 once it passed with clearing on
local function RunFirst(sv, context)
    local settings = type(sv.Settings) == "table" and sv.Settings or nil
    if settings and (settings.Version or 0) >= 1 then return "current" end

    local savedData = type(sv.SavedData) == "table" and sv.SavedData or nil
    local legionMerged = savedData ~= nil and type(savedData.Fixes) == "table" and savedData.Fixes.MergeLegionAssaultToggles == true
    local okData, dataError = xpcall(function() SavedDataSteps(sv, context) end, Traceback)
    if okData then dataError = nil else Log("migration 1: the saved-data steps failed: " .. Message(dataError)) end

    local failed = settings and type(settings.MigrationFailed) == "table" and settings.MigrationFailed or nil
    if failed and migrations.ClearOld then
        if failed.AddonVersion == context.AddonVersion then
            migrations.Failed = failed
            Log("migration 1 failed under this version; it runs again after the next update")
            return "waiting"
        end
        local ok, result = xpcall(function() return Retry(sv, context, settings, failed, dataError) end, Traceback)
        if ok then return result end
        failed.AddonVersion, failed.Error = context.AddonVersion, result
        migrations.Failed = failed
        Log("migration 1 again: error: " .. Message(result))
        return "error"
    end

    local old, new
    local ok, err = xpcall(function()
        old = ReadOld(sv, context, legionMerged)
        new = Build(old)
    end, Traceback)
    if not ok then
        -- nothing in place: the old tables stay, the failure is recorded, the addon runs on what the store had
        settings = settings or {}
        settings.MigrationFailed = { AddonVersion = context.AddonVersion, Error = err, Touched = {}, LegionMerged = legionMerged, Character = context.Character }
        sv.Settings = settings
        migrations.Failed = settings.MigrationFailed
        Log("migration 1: error: " .. Message(err))
        return "error"
    end

    local failures, notCarried
    ok, err = xpcall(function() failures, notCarried = check.Run(old, new) end, Traceback)
    if ok then LogNotCarried(notCarried) end
    if ok and #failures == 0 and not dataError then
        if migrations.ClearOld then new.Version = 1 end
        sv.Settings = new
        if migrations.ClearOld then Clear(sv) end
        Log(("migration 1: passed%s"):format(migrations.ClearOld and ", old tables cleared" or ", old tables kept (clearing off)"))
        return "migrated"
    end
    new.MigrationFailed = { AddonVersion = context.AddonVersion, Paths = ok and failures or nil, Error = (not ok and err) or dataError,
        Touched = {}, LegionMerged = legionMerged, Character = context.Character }
    sv.Settings = new
    migrations.Failed = new.MigrationFailed
    Log(("migration 1: check failed, %s"):format(ok and (#failures .. " records") or ("error: " .. Message(err))))
    if ok then LogFailures(failures) end
    return "failed"
end

-- Migration 2 (docs/work/2026-12-05-data-manager): the Data Manager left its own window for a section of the options
-- window, so nothing reads its remembered position or its list's scroll speed any more. Both go from every options
-- profile and the account values, and the position from KrowiAF_SavedData. Migration 1 still moves older files' values
-- into these keys (Settings/Renames.lua), so it runs right after migration 1 too. Safe to run twice.
local dataManagerWindowKeys = { "window.rememberPosition.dataManager", "dataManager.mouseWheelPanScalar" }

local function DropDataManagerWindow(sv)
    local settings, dropped = sv.Settings, 0
    local function Drop(values)
        if type(values) ~= "table" then return end
        for _, key in ipairs(dataManagerWindowKeys) do
            if values[key] ~= nil then
                values[key] = nil
                dropped = dropped + 1
            end
        end
    end
    Drop(settings.Account)
    local profiles = type(settings.Options) == "table" and settings.Options.Profiles
    if type(profiles) == "table" then
        for _, profile in next, profiles do Drop(profile) end
    end
    local positions = type(sv.SavedData) == "table" and sv.SavedData.RememberLastPosition
    if type(positions) == "table" and positions.DataManager ~= nil then
        positions.DataManager = nil
        dropped = dropped + 1
    end
    return dropped
end

-- Migration 3 (docs/work/2026-12-05-filters-suite): Refresh (a tab waits for a recount) and Ignore (the Watch List
-- ignores the filters) were working flags written on the live filter tables, so the logout save kept them in the filter
-- profiles: Refresh on the all-tabs filters, the three special categories' and each tab's, Ignore on the all-tabs
-- filters. They live outside the saved tables now (Filters.lua); the old ones go from every filter profile. Safe to run
-- twice.
local specialFilterTables = { "CurrentZone", "SelectedZone", "TrackingAchievements" }

local function DropFilterFlags(sv)
    local dropped = 0
    local function Drop(t, key)
        if type(t) == "table" and t[key] ~= nil then
            t[key] = nil
            dropped = dropped + 1
        end
    end
    local section = sv.Settings.Filters
    local profiles = type(section) == "table" and section.Profiles
    if type(profiles) ~= "table" then return dropped end
    for _, profile in next, profiles do
        local f = type(profile) == "table" and profile.filters
        if type(f) == "table" then
            Drop(f, "Ignore")
            Drop(f, "Refresh")
            for _, name in ipairs(specialFilterTables) do Drop(f[name], "Refresh") end
            if type(f.Tabs) == "table" then
                for _, tab in next, f.Tabs do Drop(tab, "Refresh") end
            end
        end
    end
    return dropped
end

-- Migration 4 (docs/work/2026-12-07-saved-data-owners, stage 3): the character registry's ids, KrowiAF_Achievements by
-- id, and the keys that live in memory since out of the file (Settings/Conversion.lua). Built apart, checked, then put
-- in place all or nothing; a failed check raises, so nothing changes, Version stays 3, and it runs again at every load
-- (Tell: the chat line at every login while it fails). Entries it skipped go to the load diagnostics at login.
migrations.Skipped = nil
local function ConvertSavedData(sv)
    local conversion = addon.Settings.Conversion
    -- Already converted (the settings store gone while the data stayed, so the runner runs every migration again):
    -- nothing to convert, as every migration is safe to run twice. KrowiAF_Achievements' version says so; migration 1
    -- clears KrowiAF_SavedData.Version again (the old integrity manager's key), so it is stamped back
    if type(sv.Achievements) == "table" and sv.Achievements.Version == 2 then
        if type(sv.SavedData) == "table" then
            sv.SavedData.Version = 1
        end
        Log("migration 4: the saved data is converted already")
        return 0
    end
    local result = conversion.RoundTrip(sv.SavedData, sv.Achievements)
    if #result.Differences > 0 then
        error(("the conversion's check found %d differences, the first at %s"):format(#result.Differences, result.Differences[1]))
    end
    conversion.Place(sv, result)
    migrations.Skipped = result.Skipped
    local characters = 0
    for _ in next, result.New.CharacterList do
        characters = characters + 1
    end
    Log(("migration 4: %d characters, %d entries skipped, %d orphans dropped"):format(characters, #result.Skipped, result.Orphans))
    return characters
end

-- Migration 5 (docs/work/2026-12-09-tabs-every-profile, D1 B): the defaults of the micro button and of the two
-- Achievements tabs' order now give KAF's tab first, as a new install got it (Api/TabDataApi.lua). Every options profile
-- made before keeps what it showed: where one holds no value of its own, the old default is written, the micro button on
-- the list's first tab and each Achievements tab at its own place in the saved tab list. The profiles are those saved and
-- those a character is on; a deleted Default stays deleted (a character that falls back to it gets a new profile). A first
-- install has no tab list yet: nothing to keep. Safe to run twice: it only fills what is empty.
local function KeepTabDefaults(sv)
    local tabs = type(sv.SavedData) == "table" and sv.SavedData.Tabs
    local options = sv.Settings.Options
    if type(tabs) ~= "table" or type(options) ~= "table" then return 0 end
    local place = {}
    for i, tab in next, tabs do
        if type(tab) == "table" and tab.Name == "Achievements" and type(tab.AddonName) == "string" then
            place[tab.AddonName] = i
        end
    end
    local olds = { { "Blizzard_AchievementUI", place.Blizzard_AchievementUI }, { "Krowi_AchievementFilter", place.Krowi_AchievementFilter } }
    if not (olds[1][2] and olds[2][2]) then return 0 end
    if type(options.Profiles) ~= "table" then options.Profiles = {} end
    local names = {}
    for name in next, options.Profiles do names[name] = true end
    if type(options.ProfileOf) == "table" then
        for _, name in next, options.ProfileOf do
            if type(name) == "string" then names[name] = true end
        end
    end
    local written = 0
    for name in next, names do
        if options.Profiles[name] == nil then options.Profiles[name] = {} end
        local profile = options.Profiles[name]
        if type(profile) == "table" then
            if profile["window.microButtonTab"] == nil then
                profile["window.microButtonTab"] = 1
                written = written + 1
            end
            for _, old in ipairs(olds) do
                local order = profile["tabs.order"]
                local entries = type(order) == "table" and order[old[1]]
                if not (type(entries) == "table" and entries.Achievements ~= nil) then
                    if type(order) ~= "table" then
                        order = {}
                        profile["tabs.order"] = order
                    end
                    if type(order[old[1]]) ~= "table" then order[old[1]] = {} end
                    order[old[1]].Achievements = old[2]
                    written = written + 1
                end
            end
        end
    end
    return written
end

-- The migrations in order; entry n sets Version n. Migration 1 keeps its own Version, failure record and retry after
-- the next update (RunFirst, Own; only the first entry may be Own, since the walk does not gate it). Every later one is
-- a Run(sv) that returns how many values it changed, run by RunStep.
migrations.Steps = {
    { Name = "the old settings moved into the settings store", Own = RunFirst },
    { Name = "the Data Manager window's saved values dropped", Run = DropDataManagerWindow },
    { Name = "the filters' working flags dropped", Run = DropFilterFlags },
    { Name = "the saved data converted to character ids", Run = ConvertSavedData, Tell = true },
    { Name = "the old tab defaults kept in existing profiles", Run = KeepTabDefaults },
}

migrations.ConversionFailed = nil -- KrowiAF_Settings.MigrationFailed of a failing step with Tell: the chat line's cue

-- Migration n (n > 1) on a store at Version n - 1. On an error the chain stops: Version stays n - 1, the failure goes in
-- KrowiAF_Settings.MigrationFailed (Step, AddonVersion, Error with its stack; no Touched, so the store does not track
-- the player's changes for it, and no migrations.Failed, so no settings line; a step with Tell sets
-- migrations.ConversionFailed for its own line), and the step runs again at the next load.
-- Migration 1's record has the same AddonVersion and Error, its own fields besides, and no Step (absent is 1).
local function RunStep(sv, context, n, step)
    local ok, result = xpcall(function() return step.Run(sv) end, Traceback)
    local settings = sv.Settings -- read after the step, in case it put a new table in place
    if not ok then
        settings.MigrationFailed = { Step = n, AddonVersion = context.AddonVersion, Error = result }
        if step.Tell then
            migrations.ConversionFailed = settings.MigrationFailed
        end
        Log(("migration %d: error: %s"):format(n, Message(result)))
        return "error"
    end
    settings.Version = n
    if type(settings.MigrationFailed) == "table" and settings.MigrationFailed.Step == n then settings.MigrationFailed = nil end
    Log(("migration %d: %s (%s)"):format(n, step.Name, tostring(result)))
    return "migrated"
end

-- sv: the saved variables by short name (Settings, Options, Filters, SearchOptions, SavedData, Achievements), changed
-- in place; the caller assigns them back. context: Character ("<name> - <realm>"), AddonVersion, IsMainline and
-- IsAccountWide(id). Walks migrations.Steps: each runs once the one before it left Version at its own number, in the
-- same load or a later one, and the walk stops at the first that does not reach its number (with clearing off,
-- migration 1 sets none, so no later one runs). Returns what happened: "current" (nothing to run), "migrated" (at
-- least one ran, none failed), or the first failure: "failed", "error" or "waiting" (a failure of migration 1 under this
-- addon version, retried after the next update), "error" also for a later migration.
function migrations.Run(sv, context)
    local result = "current"
    for n, step in ipairs(migrations.Steps) do
        local stepResult
        if step.Own then
            stepResult = step.Own(sv, context)
        else
            local settings = type(sv.Settings) == "table" and sv.Settings or nil
            local version = settings and settings.Version or 0
            if version < n - 1 then return result end
            stepResult = version >= n and "current" or RunStep(sv, context, n, step)
        end
        if stepResult == "migrated" then
            result = stepResult
        elseif stepResult ~= "current" then
            return stepResult
        end
    end
    return result
end

-- At ADDON_LOADED, before anything reads a setting: runs the migrations on the saved variables, puts the result in
-- place (the new store first, then the old variables, nil once cleared) and loads the store on it
function migrations.Load()
    local sv = { Settings = KrowiAF_Settings, Options = KrowiAF_Options, Filters = KrowiAF_Filters,
        SearchOptions = KrowiAF_SearchOptions, SavedData = KrowiAF_SavedData, Achievements = KrowiAF_Achievements,
        DebugTable = KrowiAF_DebugTable, MapVerifier = KrowiAF_MapVerifier }
    local context = {
        Character = UnitName("player") .. " - " .. GetRealmName(),
        AddonVersion = addon.Metadata.Version,
        IsMainline = addon.Util.IsMainline,
        IsAccountWide = function(id)
            local flags = select(9, addon.GetAchievementInfo(id))
            return bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT
        end,
    }
    local result = migrations.Run(sv, context)
    KrowiAF_Settings = sv.Settings or {}
    KrowiAF_Options, KrowiAF_Filters, KrowiAF_SearchOptions = sv.Options, sv.Filters, sv.SearchOptions
    -- the conversion puts new tables in place, and makes both on a first install
    KrowiAF_SavedData, KrowiAF_Achievements = sv.SavedData, sv.Achievements
    addon.Settings.Load(KrowiAF_Settings)
    -- Every owner on its saved variable, before anything reads one (SavedVariables/, docs/work/2026-12-07-saved-data-owners):
    -- its format check, the defaults it makes and its report of keys nothing declares
    local owners, version = addon.SavedVariables, KrowiAF_Settings.Version
    owners.SavedData.Load(KrowiAF_SavedData, version)
    owners.Achievements.Load(KrowiAF_Achievements, version)
    owners.DebugTable.Load(KrowiAF_DebugTable, version)
    owners.MapVerifier.Load(KrowiAF_MapVerifier, version)
    -- Not converted yet (the conversion failed, or migration 1 waits): the Watch List the player sees comes from the old
    -- shape, the account-wide watches and this character's; changes to it are not saved
    if owners.Achievements.Unconverted then
        local guid = UnitGUID("player")
        owners.Achievements.RestoreWatched(addon.Settings.Conversion.StandInWatched(KrowiAF_Achievements, guid,
            guid and owners.SavedData.Register(guid)))
    end
    return result
end