local _, addon = ...

-- KrowiAF_SavedData's owner (docs/work/2026-12-07-saved-data-owners; first made in docs/work/2026-12-07-saveddata-owner):
-- the account-wide table for what is not a setting: the characters, the excluded achievements, the registered tabs,
-- window places and the features' own records. The core's keys are declared here with the file that may write each; a
-- feature declares its own while its files load (DeclareKey), not in Start, so a switched-off feature's data stays known.
-- The character registry: every character has an Id, from NextCharacterId, starting at 1 and never reused, by which
-- KrowiAF_Achievements keys its records (format 1, Settings/Conversion.lua; before it, no Version and no ids).
local idToGuid, guidToId = {}, {} -- the registry's lookups, built at the load, never saved (IdOf runs in the walk and the tooltips)

local savedData = addon.SavedVariables.New({
    Name = "KrowiAF_SavedData",
    Label = "saved data",
    FormatVersion = 1,
    Unversioned = 0,
    RunnerVersion = true,
    Create = true,
    Converts = { CharacterList = true, NextCharacterId = true },
    Global = function() return KrowiAF_SavedData end,
    Assign = function(t) KrowiAF_SavedData = t end,
    Defaults = function(sv) sv.CharacterList = sv.CharacterList or {} end,
    AfterLoad = function() addon.SavedVariables.SavedData.RebuildIds() end,
    Keys = {
        -- each character's Id, name, realm, class, faction, points and Ignore flag
        CharacterList = "SavedVariables/SavedData.lua",
        NextCharacterId = "SavedVariables/SavedData.lua", -- the next character's Id; nil before the first

        ExcludedAchievements = "SavedVariables/SavedData.lua", -- the achievements the player excluded, by id; nil while none
        -- every tab ever registered ({ AddonName, Name, BindingName }) and its display name, by the same index, which
        -- the settings window.microButtonTab, window.tabPriority.tab and tabs.order store
        Tabs = "Api/TabDataApi.lua",
        TabKeys = "Api/TabDataApi.lua",
        RememberLastPosition = "Gui/Gui.lua", -- the windows' last places, by window (achievement window, calendar, text frames)
        FirstTimeSetUp = "Gui/Gui.lua", -- the one-time steps done
        OptionsWindow = "Options/Window/Window.lua", -- the options window's place and seen pages, handed to Krowi_Options
    },
    -- Keys only the migration runner reads and clears: the old data integrity manager's marks (Migrations.lua, Clear)
    Runner = { Build = true, Version = true, Fixes = true, Verifications = true },
    -- Keys no code reads any more. Migration 1 deletes the first eleven (its deadSavedDataKeys, and AlertSystem); the
    -- conversion (migration 4) deletes the rest: Characters, from KAF's first versions, BrowsingHistory, which versions
    -- up to 100.3 wrote, the four event reminder lists (in memory since, Features/EventReminders/AlertSystem.lua) and the
    -- Pop Out's two forensic logs
    Retired = {
        CalendarEventsCache = true, CalendarEventsCacheTest = true, DFHashVerify = true, VerifyHash = true, ElvUISkin = true,
        GW2_UISkin = true, FeaturesTutorial = true, WatchedAchievements = true, ActiveEvents = true, DebugTable = true,
        AlertSystem = true, Characters = true, BrowsingHistory = true, ActiveEventPopUpsShown = true,
        ActiveEventChatMessagesShown = true, UpcomingCalendarEventPopUpsShown = true, UpcomingCalendarEventChatMessagesShown = true,
        PopoutHideDebug = true, PopoutLifecycleLog = true,
    },
})
addon.SavedVariables.SavedData = savedData

-- [[ The character registry ]] --

-- The lookup from id to GUID, made again from the list (the load, a test's restore)
function savedData.RebuildIds()
    wipe(idToGuid)
    wipe(guidToId)
    for guid, character in next, savedData.Get("CharacterList") or {} do
        if type(character) == "table" and type(character.Id) == "number" then
            idToGuid[character.Id] = guid
            guidToId[guid] = character.Id
        end
    end
end

-- A character's id; nil for one the registry does not know
function savedData.IdOf(characterGuid)
    return guidToId[characterGuid]
end

-- The GUID of the character with this id; nil for none
function savedData.GuidOf(id)
    return idToGuid[id]
end

-- Gives a record without an id the next one
local function GiveId(characterGuid, character)
    if character.Id then
        return
    end
    local id = savedData.Get("NextCharacterId") or 1
    character.Id = id
    savedData.Set("NextCharacterId", id + 1)
    idToGuid[id] = characterGuid
    guidToId[characterGuid] = id
end

-- The logged-in character's record, made or refreshed at login with its name, realm, class and faction; a new one gets
-- the next id
savedData.Write("Upsert", function(characterGuid)
    return { { "CharacterList", characterGuid }, { "NextCharacterId" } }
end, function(characterGuid)
    local list = savedData.Get("CharacterList") -- made by the load (Defaults)
    local character = list[characterGuid]
    if not character then
        character = {}
        list[characterGuid] = character
    end
    GiveId(characterGuid, character)
    character.Name = (UnitFullName("player"))
    character.Realm = (select(2, UnitFullName("player")))
    character.Class = (select(2, UnitClass("player")))
    character.Faction = KrowiAF.Enum.Faction[(UnitFactionGroup("player"))]
    character.Points = character.Points or -1
    return character
end)

-- A character known by its GUID only, such as the logged-in one before the login walk: its id, made when new
savedData.Write("Register", function(characterGuid)
    return { { "CharacterList", characterGuid }, { "NextCharacterId" } }
end, function(characterGuid)
    local list = savedData.Get("CharacterList")
    local character = list[characterGuid]
    if not character then
        character = {}
        list[characterGuid] = character
    end
    GiveId(characterGuid, character)
    return character.Id
end)

savedData.Write("AddPoints", function(characterGuid) return { { "CharacterList", characterGuid, "Points" } } end, function(characterGuid, points)
    local character = savedData.Get("CharacterList")[characterGuid]
    character.Points = character.Points + points
end)

-- A character gone from the registry and every record keyed by its id (SavedVariables/Achievements.lua); no other id
-- changes, and its id is never given again
savedData.Write("Delete", function(characterGuid) return { { "CharacterList", characterGuid } } end, function(characterGuid)
    local list = savedData.Get("CharacterList")
    local character = list[characterGuid]
    if not character then
        return
    end
    local id = character.Id
    if id then
        addon.SavedVariables.Achievements.DeleteCharacter(id)
        idToGuid[id] = nil
    end
    guidToId[characterGuid] = nil
    list[characterGuid] = nil
end)

-- The login walk counts the logged-in character's points from zero
savedData.Write("ResetPoints", function(characterGuid) return { { "CharacterList", characterGuid, "Points" } } end, function(characterGuid)
    savedData.Get("CharacterList")[characterGuid].Points = 0
end)

-- One of the Data Manager's tooltip boxes (key: the record's Exclude... key) ticked (shown) or unticked; ticking one also
-- unticks Ignore
savedData.Write("SetCharacterShown", function(characterGuid) return { { "CharacterList", characterGuid } } end, function(characterGuid, key, shown)
    local character = savedData.Get("CharacterList")[characterGuid]
    if not character then
        return
    end
    if shown then
        character[key] = nil
        character.Ignore = nil
    else
        character[key] = true
    end
end)

-- Ignore ticked or unticked, with the tooltip boxes (keys: the record's Exclude... keys) going along
savedData.Write("SetCharacterIgnored", function(characterGuid) return { { "CharacterList", characterGuid } } end, function(characterGuid, ignored, keys)
    local character = savedData.Get("CharacterList")[characterGuid]
    if not character then
        return
    end
    character.Ignore = ignored or nil
    for _, key in next, keys do
        character[key] = ignored or nil
    end
end)

-- [[ Excluded achievements: ExcludedAchievements, by id, nil while there are none ]] --

-- the whole key: the first exclusion makes the table
savedData.Write("Exclude", function() return { { "ExcludedAchievements" } } end, function(achievementId)
    local excluded = savedData.Get("ExcludedAchievements")
    if not excluded then
        excluded = {}
        savedData.Data().ExcludedAchievements = excluded
    end
    excluded[achievementId] = true
end)

savedData.Write("Include", function(achievementId) return { { "ExcludedAchievements", achievementId } } end, function(achievementId)
    local excluded = savedData.Get("ExcludedAchievements")
    if excluded then
        excluded[achievementId] = nil
    end
end)

-- An excluded id the data no longer has, found while the Excluded categories load
savedData.Write("DropUnknownExcluded", function(achievementId) return { { "ExcludedAchievements", achievementId } } end, function(achievementId)
    savedData.Get("ExcludedAchievements")[achievementId] = nil
end)

-- Every exclusion gone, or only the empty table (nil while there are none)
savedData.Write("ClearExcluded", function() return { { "ExcludedAchievements" } } end, function(onlyWhenEmpty)
    local excluded = savedData.Get("ExcludedAchievements")
    if onlyWhenEmpty and excluded and next(excluded) ~= nil then
        return
    end
    savedData.Data().ExcludedAchievements = nil
end)

-- [[ Tabs and windows ]] --

-- Every registered tab of an addon that is no longer loaded, with its display name (Tabs and TabKeys stay index for
-- index; Gui/Gui.lua's tab order clean-up)
savedData.Write("RemoveAddonTabs", function() return { { "Tabs" }, { "TabKeys" } } end, function(tabsAddonName)
    local tabs, tabKeys = savedData.Get("Tabs"), savedData.Get("TabKeys")
    for i = #tabs, 1, -1 do
        if tabs[i].AddonName == tabsAddonName then
            tremove(tabs, i)
            tremove(tabKeys, i)
        end
    end
end)

-- A window's place (key: "AchievementWindow", "Calendar", "TextFrame", ...): { X, Y, Point }
savedData.Write("SetPosition", function() return { { "RememberLastPosition" } } end, function(key, position)
    local positions = savedData.Get("RememberLastPosition")
    if not positions then
        positions = {}
        savedData.Data().RememberLastPosition = positions
    end
    positions[key] = position
end)

-- A copy of the exclusions put back as it was, nil for none (the special suite's teardown)
savedData.Write("RestoreExcluded", function() return { { "ExcludedAchievements" } } end, function(excluded)
    savedData.Data().ExcludedAchievements = excluded
end)

-- A character's record put back as it was, nil for none, and the registry's counter with it (the datamanager suite's
-- import round trip)
savedData.Write("RestoreCharacter", function(characterGuid)
    return { { "CharacterList", characterGuid }, { "NextCharacterId" } }
end, function(characterGuid, character, nextCharacterId)
    savedData.Get("CharacterList")[characterGuid] = character
    savedData.Set("NextCharacterId", nextCharacterId)
    savedData.RebuildIds()
end)

-- An imported character's record, put in the list as the export holds it, with the id the character already has or
-- the next one; one without a name or realm gets them from its GUID (Player-<server id>-<hex id>), as the saved-data
-- check did at every load until the settings store's migration took its place (docs/work/2026-11-25-settings-store)
savedData.Write("PutImportedCharacter", function(characterGuid)
    return { { "CharacterList", characterGuid }, { "NextCharacterId" } }
end, function(characterGuid, character)
    local list = savedData.Get("CharacterList")
    local known = list[characterGuid]
    list[characterGuid] = character
    if type(character) == "table" and type(characterGuid) == "string" then
        character.Id = known and known.Id or nil
        GiveId(characterGuid, character)
        local _, realm, name = strsplit("-", characterGuid)
        character.Name = character.Name or name
        character.Realm = character.Realm or realm
    end
end)