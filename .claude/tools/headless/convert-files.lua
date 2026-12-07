-- KAF saved files, counted for the format conversion (docs/work/2026-12-07-saved-data-owners, stage 3): per file, the
-- characters, the rows and slots of KrowiAF_Achievements, the entries keyed by a character the registry does not know
-- (orphans) and the entries of a shape no code writes (broken). Counts only, never a value or a GUID, so the output may
-- go into a report. Test-Conversion.ps1 copies the files and runs this.
-- roundtrip: the conversion the game runs (Settings/Conversion.lua of <repo>) on each file, converted back and compared
-- entry by entry: characters, entries skipped, orphans dropped, differences (must be 0), and the time it took.
-- usage: lua.exe convert-files.lua count <label>=<file> [<label>=<file> ...]
--        lua.exe convert-files.lua roundtrip <repo> <label>=<file> [<label>=<file> ...]
local mode = arg[1]
assert(mode == "count" or mode == "roundtrip", "usage: convert-files.lua count|roundtrip [<repo>] <label>=<file> ...")

local function Load(file)
    local env = {}
    local chunk, err = loadfile(file)
    if not chunk then
        return nil, err
    end
    setfenv(chunk, env)
    local ok, runErr = pcall(chunk)
    if not ok then
        return nil, runErr
    end
    return env
end

local function IsGuid(key)
    return type(key) == "string" and key:match("^Player%-%d+%-%x+$") ~= nil
end

local function Size(t)
    local n = 0
    for _ in next, t do
        n = n + 1
    end
    return n
end

-- counts: name -> number; orphans: guid -> true (kept only to count distinct ones)
local function Count(env)
    local c = setmetatable({}, { __index = function() return 0 end })
    local function Add(name, n)
        c[name] = c[name] + (n or 1)
    end
    local settings = env.KrowiAF_Settings
    c.settingsVersion = type(settings) == "table" and tonumber(settings.Version) or -1
    local savedData = env.KrowiAF_SavedData
    local characters = type(savedData) == "table" and type(savedData.CharacterList) == "table" and savedData.CharacterList or {}
    c.savedDataVersionType = type(savedData) == "table" and type(savedData.Version) or "none"
    for guid, character in next, characters do
        Add("characters")
        if not IsGuid(guid) then
            Add("brokenCharacterKey")
        end
        if type(character) ~= "table" then
            Add("brokenCharacter")
        elseif character.Ignore then
            Add("charactersIgnored")
        end
    end
    local orphans, used = {}, {}
    local function Seen(guid, where)
        if characters[guid] == nil then
            orphans[guid] = true
            Add("orphan" .. where)
        else
            used[guid] = true
        end
    end
    local ach = env.KrowiAF_Achievements
    if type(ach) ~= "table" then
        c.achievementsMissing = 1
        ach = {}
    end
    if type(ach.NotCompleted) == "table" then
        for id, row in next, ach.NotCompleted do
            Add("ncRows")
            if type(id) ~= "number" then
                Add("ncBrokenId")
            end
            if type(row) ~= "table" then
                Add("ncBrokenRow")
            else
                local n = 0
                for guid, slot in next, row do
                    n = n + 1
                    Add("ncSlots")
                    if not IsGuid(guid) then
                        Add("ncBrokenKey")
                    else
                        Seen(guid, "NotCompleted")
                    end
                    if type(slot) ~= "table" then
                        Add("ncBrokenSlot")
                    elseif next(slot) == nil then
                        Add("ncEmptySlots")
                    else
                        Add("ncProgressSlots")
                        for k, v in next, slot do
                            Add("ncCriteria")
                            -- the quantity when the criterion needs more than one, else whether it is done
                            if type(k) ~= "number" or (type(v) ~= "number" and type(v) ~= "boolean") then
                                Add("ncBrokenCriteria")
                            end
                        end
                    end
                end
                if n == 0 then
                    Add("ncEmptyRows")
                end
                if n > c.ncMaxSlotsPerRow then
                    c.ncMaxSlotsPerRow = n
                end
            end
        end
    elseif ach.NotCompleted ~= nil then
        Add("ncBrokenKeyType")
    end
    if type(ach.Completed) == "table" then
        for id, record in next, ach.Completed do
            Add("cRecords")
            if type(id) ~= "number" then
                Add("cBrokenId")
            end
            if type(record) ~= "table" then
                Add("cBrokenRecord")
            else
                if record.IsAccountWide then
                    Add("cAccountWide")
                end
                if type(record.FirstCompletedOn) ~= "number" then
                    Add("cNoFirstCompletedOn")
                end
                if type(record.EarnedBy) == "table" then
                    Add("cWithEarnedBy")
                    for guid, epoch in next, record.EarnedBy do
                        Add("cEarnedBy")
                        if not IsGuid(guid) then
                            Add("cBrokenEarnedByKey")
                        else
                            Seen(guid, "Completed")
                        end
                        if type(epoch) ~= "number" then
                            Add("cBrokenEarnedByValue")
                        end
                    end
                elseif record.EarnedBy ~= nil then
                    Add("cBrokenEarnedBy")
                end
                for k in next, record do
                    if k ~= "EarnedBy" and k ~= "FirstCompletedOn" and k ~= "IsAccountWide" then
                        Add("cOtherField")
                    end
                end
            end
        end
    elseif ach.Completed ~= nil then
        Add("cBrokenKeyType")
    end
    if type(ach.Watched) == "table" then
        for id, entry in next, ach.Watched do
            Add("wIds")
            if type(id) ~= "number" then
                Add("wBrokenId")
            end
            if type(entry) ~= "table" then
                Add("wBrokenEntry")
            else
                if next(entry) == nil then
                    Add("wEmptyEntry")
                end
                for key, v in next, entry do
                    if key == "AccountWide" then
                        Add("wAccountWide")
                    elseif IsGuid(key) then
                        Add("wCharacter")
                        Seen(key, "Watched")
                    else
                        Add("wBrokenKey")
                    end
                    if v ~= true then
                        Add("wBrokenValue")
                    end
                end
            end
        end
    elseif ach.Watched ~= nil then
        Add("wBrokenKeyType")
    end
    if type(ach.LastCompleted) == "table" then
        c.lastCompletedLists = Size(ach.LastCompleted)
    end
    for k in next, ach do
        if k ~= "Completed" and k ~= "NotCompleted" and k ~= "Watched" and k ~= "LastCompleted" and k ~= "Version" then
            Add("achOtherKey")
        end
    end
    c.orphanCharacters = Size(orphans)
    for guid in next, characters do
        if not used[guid] then
            Add("charactersWithNoEntry")
        end
    end
    if type(savedData) == "table" then
        for _, key in ipairs({ "ActiveEventPopUpsShown", "ActiveEventChatMessagesShown", "UpcomingCalendarEventPopUpsShown",
            "UpcomingCalendarEventChatMessagesShown", "PopoutHideDebug", "PopoutLifecycleLog", "Characters", "BrowsingHistory" }) do
            if savedData[key] ~= nil then
                Add("dropKeysPresent")
            end
        end
    end
    return c
end

local order = { "settingsVersion", "savedDataVersionType", "achievementsMissing", "characters", "charactersIgnored",
    "charactersWithNoEntry", "brokenCharacterKey", "brokenCharacter", "ncRows", "ncEmptyRows", "ncSlots", "ncEmptySlots",
    "ncProgressSlots", "ncCriteria", "ncMaxSlotsPerRow", "ncBrokenKeyType", "ncBrokenId", "ncBrokenRow", "ncBrokenKey",
    "ncBrokenSlot", "ncBrokenCriteria", "cRecords", "cAccountWide", "cNoFirstCompletedOn", "cWithEarnedBy", "cEarnedBy",
    "cOtherField", "cBrokenKeyType", "cBrokenId", "cBrokenRecord", "cBrokenEarnedBy", "cBrokenEarnedByKey",
    "cBrokenEarnedByValue", "wIds", "wEmptyEntry", "wAccountWide", "wCharacter", "wBrokenKeyType", "wBrokenId",
    "wBrokenEntry", "wBrokenKey", "wBrokenValue", "lastCompletedLists", "achOtherKey", "dropKeysPresent",
    "orphanCharacters", "orphanNotCompleted", "orphanCompleted", "orphanWatched" }

if mode == "roundtrip" then
    local repo = arg[2]:gsub("\\", "/")
    local addon = { Settings = {} }
    local chunk = assert(loadfile(repo .. "/Settings/Conversion.lua"))
    chunk("Krowi_AchievementFilter", addon)
    local conversion = addon.Settings.Conversion
    local failed = 0
    for i = 3, #arg do
        local label, file = arg[i]:match("^([^=]+)=(.+)$")
        local env, err = Load(file)
        if not env then
            print(("%s: LOAD FAIL %s"):format(label, tostring(err):gsub("^.-:%d+: ", "")))
            failed = failed + 1
        else
            local started = os.clock()
            local ok, result = pcall(conversion.RoundTrip, env.KrowiAF_SavedData, env.KrowiAF_Achievements)
            local ms = (os.clock() - started) * 1000
            if not ok then
                print(("%s: RAISED %s"):format(label, tostring(result):gsub("^.-:%d+: ", "")))
                failed = failed + 1
            else
                local characters = 0
                for _ in next, result.New.CharacterList do
                    characters = characters + 1
                end
                print(("%s: characters=%d skipped=%d orphans=%d differences=%d ms=%d"):format(label, characters, #result.Skipped,
                    result.Orphans, #result.Differences, ms))
                if #result.Differences > 0 then
                    failed = failed + 1
                end
            end
        end
    end
    print(("roundtrip: %d files, %d failed"):format(#arg - 2, failed))
    os.exit(failed == 0 and 0 or 1)
end

local totals = {}
for i = 2, #arg do
    local label, file = arg[i]:match("^([^=]+)=(.+)$")
    local env, err = Load(file)
    if not env then
        print(("%s: LOAD FAIL %s"):format(label, tostring(err):gsub("^.-:%d+: ", "")))
    else
        local c = Count(env)
        local parts = {}
        for _, name in ipairs(order) do
            local v = rawget(c, name)
            if v ~= nil and v ~= 0 then
                parts[#parts + 1] = name .. "=" .. tostring(v)
                if type(v) == "number" and name ~= "settingsVersion" and name ~= "ncMaxSlotsPerRow" then
                    totals[name] = (totals[name] or 0) + v
                end
            end
        end
        print(("%s: %s"):format(label, table.concat(parts, " ")))
    end
end
local parts = {}
for _, name in ipairs(order) do
    if totals[name] then
        parts[#parts + 1] = name .. "=" .. totals[name]
    end
end
print("total: " .. table.concat(parts, " "))