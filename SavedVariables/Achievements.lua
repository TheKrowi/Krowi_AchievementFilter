local _, addon = ...

-- KrowiAF_Achievements' owner (docs/work/2026-12-07-saved-data-owners): when each achievement was first earned and by
-- which characters, each character's progress on the ones it has not earned, and the Watch List. Every record is keyed
-- by the character's id from the registry (SavedVariables/SavedData.lua); the functions here take GUIDs. Format 2
-- (Settings/Conversion.lua; format 1, without a Version, keyed them by GUID and saved the Summary's latest list):
--   Completed[achievementId]    { FirstCompletedOn = epoch, IsAccountWide = true or nil, EarnedBy = { [characterId] = epoch } }
--   NotCompleted[achievementId] the achievement's row: slot n for the character with id n, true not earned and no
--                               criteria progress, false or nil earned or not tracked, a table the criteria progress (by
--                               criteria index: the quantity when a criterion needs more than one, else whether it is
--                               done). A row is read by id, never measured with #
--   Watched[achievementId]      { AccountWide = true or nil, [characterId] = true }
-- The Watch List's loading, which touches the frames, is in Data/SpecialCategories.lua.
local savedData = addon.SavedVariables.SavedData
local achievements = addon.SavedVariables.New({
    Name = "KrowiAF_Achievements",
    Label = "achievements",
    FormatVersion = 2,
    Unversioned = 1,
    Create = true,
    Converts = "all",
    Global = function() return KrowiAF_Achievements end,
    Assign = function(t) KrowiAF_Achievements = t end,
    Defaults = function(sv)
        sv.Completed = sv.Completed or {}
        sv.NotCompleted = sv.NotCompleted or {}
        sv.Watched = sv.Watched or {}
    end,
    Keys = {
        Completed = "SavedVariables/Achievements.lua",
        NotCompleted = "SavedVariables/Achievements.lua",
        Watched = "SavedVariables/Achievements.lua",
    },
    Retired = { LastCompleted = true }, -- the Summary's latest list per character, in memory since format 2
})
addon.SavedVariables.Achievements = achievements

local IdOf = savedData.IdOf

local function IsIgnored(characterGuid)
    return savedData.Get("CharacterList")[characterGuid].Ignore
end

local function DateTimeToEpoch(year, month, day)
    return time{
        year = 2000 + year,
        month = month,
        day = day,
        hour = 12,
        min = 0,
        sec = 0
    }
end

-- year: the game's two-digit year (since 2000), as GetAchievementInfo gives it
achievements.Write("SetEarnedBy", function(_, achievementId)
    return { { "Completed", achievementId }, { "NotCompleted", achievementId } }
end, function(characterGuid, achievementId, isAccountWide, wasEarnedByMe, year, month, day)
    local sv = achievements.Data()
    local record = sv.Completed[achievementId]
    if not record then
        record = {}
        sv.Completed[achievementId] = record
    end
    local epoch = DateTimeToEpoch(year, month, day)
    record.FirstCompletedOn = record.FirstCompletedOn and min(record.FirstCompletedOn, epoch) or epoch
    if isAccountWide then
        return
    end
    record.EarnedBy = record.EarnedBy or {}
    if not wasEarnedByMe then
        return
    end
    local id = IdOf(characterGuid)
    record.EarnedBy[id] = record.EarnedBy[id] or epoch

    -- No longer not earned
    local row = sv.NotCompleted[achievementId]
    if row and row[id] then
        row[id] = false
    end
end)

-- Not earned by the character: its slot says so, keeping the progress table it has (the login walk writes the progress
-- into it again, in place). numCriteria: the achievement's criteria count when known, so a table keeps only those; 0
-- drops it. fresh: the slot starts over (an import), as every slot did before format 2
achievements.Write("SetNotEarnedBy", function(_, achievementId)
    return { { "NotCompleted", achievementId } } -- the achievement's row, which the first character not earning it makes
end, function(characterGuid, achievementId, isAccountWide, wasEarnedByMe, numCriteria, fresh)
    if wasEarnedByMe or isAccountWide or IsIgnored(characterGuid) then
        return
    end
    local notCompleted = achievements.Data().NotCompleted
    local row = notCompleted[achievementId]
    if not row then
        row = {}
        notCompleted[achievementId] = row
    end
    local id = IdOf(characterGuid)
    local slot = row[id]
    if fresh or numCriteria == 0 or type(slot) ~= "table" then
        row[id] = true
        return
    end
    if numCriteria then
        for index in next, slot do
            if index > numCriteria then
                slot[index] = nil -- clearing during next is allowed
            end
        end
    end
end)

achievements.Write("SetCriteriaProgress", function(_, achievementId)
    return { { "NotCompleted", achievementId } }
end, function(characterGuid, achievementId, isAccountWide, wasEarnedByMe, criteriaIndex, progressValue)
    if wasEarnedByMe or isAccountWide or IsIgnored(characterGuid) then
        return
    end
    local row = achievements.Data().NotCompleted[achievementId]
    local id = IdOf(characterGuid)
    local slot = row[id]
    if type(slot) ~= "table" then
        slot = {}
        row[id] = slot
    end
    slot[criteriaIndex] = progressValue
end)

-- When the character with this id earned the achievement (the first time, for an account-wide one), else false
function achievements.IsEarnedById(id, achievement)
    local record = achievements.Data().Completed[achievement.Id]
    if not record then
        return false
    end

    if record.IsAccountWide then
        return record.FirstCompletedOn
    end

    local earnedBy = record.EarnedBy
    return earnedBy and earnedBy[id] or false
end

function achievements.IsEarnedByCharacter(characterGuid, achievement)
    return achievements.IsEarnedById(IdOf(characterGuid), achievement)
end

function achievements.GetEarnedByCharacter(characterGuid)
    local earnedBy = {}
    local id = IdOf(characterGuid)
    for achievementId, record in next, achievements.Data().Completed do
        tinsert(earnedBy, {
            Id = achievementId,
            Date = (record.EarnedBy and record.EarnedBy[id]) or record.FirstCompletedOn
        })
    end
    return earnedBy
end

function achievements.GetEarnedByCharacterWithinDateRange(characterGuid, firstDate, lastDate)
    local earnedBy = {}
    local id = IdOf(characterGuid)
    local dateTime
    for achievementId, record in next, achievements.Data().Completed do
        dateTime = (record.EarnedBy and record.EarnedBy[id]) or record.FirstCompletedOn
        if dateTime >= firstDate and dateTime <= lastDate then
            tinsert(earnedBy, {
                Id = achievementId,
                Date = dateTime
            })
        end
    end
    return earnedBy
end

local function ClearCompleted(id)
    for _, record in next, achievements.Data().Completed do
        local earnedBy = record.EarnedBy
        if earnedBy and earnedBy[id] then
            earnedBy[id] = nil
        end
    end
end

local function ClearNotCompleted(id)
    for _, row in next, achievements.Data().NotCompleted do
        if row[id] ~= nil then
            row[id] = nil
        end
    end
end

achievements.Write("ClearCompletedForCharacter", function() return { { "Completed" } } end, function(characterGuid)
    local id = IdOf(characterGuid)
    if id then
        ClearCompleted(id)
    end
end)

achievements.Write("ClearNotCompletedForCharacter", function() return { { "NotCompleted" } } end, function(characterGuid)
    local id = IdOf(characterGuid)
    if id then
        ClearNotCompleted(id)
    end
end)

-- Every record of a character the registry deletes (SavedData.Delete), its Watch List entries too
achievements.Write("DeleteCharacter", function() return { { "Completed" }, { "NotCompleted" }, { "Watched" } } end, function(id)
    ClearCompleted(id)
    ClearNotCompleted(id)
    local watched = achievements.Data().Watched
    for achievementId, entry in next, watched do
        if entry[id] then
            entry[id] = nil
            if next(entry) == nil then
                watched[achievementId] = nil -- clearing during next is allowed
            end
        end
    end
end)

-- [[ The Summary's latest achievements, per character, in memory only ]] --

local lastCompleted = {} -- by GUID

local function InitLastCompleted()
    local list = {GetLatestCompletedAchievements()}
    for i = addon.Settings.Get("summary.numAchievements") + 1, #list do
        list[i] = nil
    end
    return list
end

local newAchievementsEarned = {}
local function AddNewAchievementsEarned(list)
    local listEnum = addon.Util.Enum2(list)
    for _, achievementId in next, newAchievementsEarned do
        if not listEnum[achievementId] then
            tinsert(list, achievementId)
            if #list >= addon.Settings.Get("summary.numAchievements") then
                break
            end
        end
    end
    return list
end

local function AddFromEarnedByCharacter(characterGuid, list)
    local listEnum = addon.Util.Enum2(list)
    local earnedByCharacter = achievements.GetEarnedByCharacter(characterGuid)
    sort(earnedByCharacter, function(a, b) return a.Date > b.Date; end)
    local max = min(addon.Settings.Get("summary.numAchievements"), #earnedByCharacter)
    for i = 1, max do
        if not listEnum[earnedByCharacter[i].Id] then
            tinsert(list, earnedByCharacter[i].Id)
        end
    end
    return list
end

function achievements.RefreshLastCompleted(characterGuid)
    local list = InitLastCompleted()
    list = AddNewAchievementsEarned(list)
    list = AddFromEarnedByCharacter(characterGuid, list)
    lastCompleted[characterGuid] = list
end

-- The character's latest list, nil before the first refresh this session
function achievements.GetLastCompleted(characterGuid)
    return lastCompleted[characterGuid]
end

-- In memory only: the achievements earned this session, newest first, which the Summary's latest list starts with
function achievements.RegisterNewAchievementEarned(achievementId)
    tinsert(newAchievementsEarned, 1, achievementId)
end

-- [[ The Watch List ]] --

-- Every account-wide watch also for this character (the Watch List's Copy option)
achievements.Write("CopyWatchedToCharacter", function() return { { "Watched" } } end, function(characterGuid)
    local watched = achievements.Data().Watched
    local id = IdOf(characterGuid)
    for achievementId in next, watched do
        watched[achievementId][id] = true
    end
end)

achievements.Write("SetWatched", function(achievement)
    return { { "Watched", achievement and achievement.Id } }
end, function(achievement, isWatched)
    if not achievement then
        return
    end
    local watched = achievements.Data().Watched

    if isWatched or isWatched == nil then
        achievement.IsWatched = true
        watched[achievement.Id] = watched[achievement.Id] or {}
        if addon.Settings.Get("categories.watchList.characterSpecific") then
            watched[achievement.Id][IdOf(UnitGUID("player"))] = true
        else
            watched[achievement.Id].AccountWide = true
        end
        return
    end

    achievement.IsWatched = nil

    if addon.Settings.Get("categories.watchList.characterSpecific") then
        watched[achievement.Id][IdOf(UnitGUID("player"))] = nil
    else
        watched[achievement.Id].AccountWide = nil
    end

    for _, _ in next, watched[achievement.Id] do
        return
    end
    watched[achievement.Id] = nil
end)

-- In memory only: no star on its row, for one the Watch List does not hold for whom it lists now
function achievements.MarkNotWatched(achievement)
    achievement.IsWatched = nil
end

-- Whether the Watch List holds the achievement for the character (its own entry or the account-wide one)
function achievements.IsWatchedBy(achievementId, characterGuid)
    local entry = achievements.Data().Watched[achievementId]
    return entry ~= nil and (entry.AccountWide or entry[IdOf(characterGuid)]) or false
end

-- Every watch of one id gone: an id the data no longer has, found while the Watch List loads
achievements.Write("DropWatched", function(achievementId) return { { "Watched", achievementId } } end, function(achievementId)
    achievements.Data().Watched[achievementId] = nil
end)

-- One achievement's record put back as it was, nil for none (key: "Completed" or "NotCompleted"; the datamanager
-- suite's import round trip)
achievements.Write("RestoreRecord", function(key, achievementId) return { { key, achievementId } } end, function(key, achievementId, record)
    assert(key == "Completed" or key == "NotCompleted", "achievements.RestoreRecord: Completed or NotCompleted")
    achievements.Data()[key][achievementId] = record
end)

-- A copy of the Watch List put back as it was (the special suite's teardown; the stand-in's watches while the
-- conversion waits, Settings/Migrations.lua)
achievements.Write("RestoreWatched", function() return { { "Watched" } } end, function(watched)
    achievements.Data().Watched = watched
end)