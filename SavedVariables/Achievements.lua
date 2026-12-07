local _, addon = ...

-- KrowiAF_Achievements' owner (docs/work/2026-12-07-saved-data-owners): when each achievement was first earned and by
-- which characters, each character's progress on the ones it has not earned, the Summary's latest list per character and
-- the Watch List. Moved from Data/SavedData/AchievementData.lua; the Watch List's loading, which touches the frames, is in
-- Data/SpecialCategories.lua.
local savedData = addon.SavedVariables.SavedData
local achievements = addon.SavedVariables.New({
    Name = "KrowiAF_Achievements",
    Label = "achievements",
    FormatVersion = 1,
    Create = true,
    Global = function() return KrowiAF_Achievements end,
    Assign = function(t) KrowiAF_Achievements = t end,
    Defaults = function(sv)
        sv.Completed = sv.Completed or {}
        sv.NotCompleted = sv.NotCompleted or {}
        sv.LastCompleted = sv.LastCompleted or {}
        sv.Watched = sv.Watched or {}
    end,
    Keys = {
        Completed = "SavedVariables/Achievements.lua",
        NotCompleted = "SavedVariables/Achievements.lua",
        LastCompleted = "SavedVariables/Achievements.lua",
        Watched = "SavedVariables/Achievements.lua",
    },
})
addon.SavedVariables.Achievements = achievements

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
achievements.Write("SetEarnedBy", function(characterGuid, achievementId)
    return { { "Completed", achievementId }, { "NotCompleted", achievementId, characterGuid } }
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
    record.EarnedBy[characterGuid] = record.EarnedBy[characterGuid] or epoch

    -- Also remove NotCompleted if it would exist
    local notCompleted = sv.NotCompleted[achievementId]
    if notCompleted and notCompleted[characterGuid] then
        notCompleted[characterGuid] = nil
    end
end)

achievements.Write("SetNotEarnedBy", function(_, achievementId)
    return { { "NotCompleted", achievementId } } -- the achievement's row, which the first character not earning it makes
end, function(characterGuid, achievementId, isAccountWide, wasEarnedByMe)
    if wasEarnedByMe or isAccountWide or IsIgnored(characterGuid) then
        return
    end
    local notCompleted = achievements.Data().NotCompleted
    notCompleted[achievementId] = notCompleted[achievementId] or {}
    notCompleted[achievementId][characterGuid] = {}
end)

achievements.Write("SetCriteriaProgress", function(characterGuid, achievementId)
    return { { "NotCompleted", achievementId, characterGuid } }
end, function(characterGuid, achievementId, isAccountWide, wasEarnedByMe, criteriaIndex, progressValue)
    if wasEarnedByMe or isAccountWide or IsIgnored(characterGuid) then
        return
    end
    achievements.Data().NotCompleted[achievementId][characterGuid][criteriaIndex] = progressValue
end)

function achievements.IsEarnedByCharacter(characterGuid, achievement)
    local record = achievements.Data().Completed[achievement.Id]
    if not record then
        return false
    end

    if record.IsAccountWide then
        return record.FirstCompletedOn
    end

    return record.EarnedBy and record.EarnedBy[characterGuid] or false
end

function achievements.GetEarnedByCharacter(characterGuid)
    local earnedBy = {}
    for achievementId, record in next, achievements.Data().Completed do
        tinsert(earnedBy, {
            Id = achievementId,
            Date = (record.EarnedBy and record.EarnedBy[characterGuid]) or record.FirstCompletedOn
        })
    end
    return earnedBy
end

function achievements.GetEarnedByCharacterWithinDateRange(characterGuid, firstDate, lastDate)
    local earnedBy = {}
    local dateTime
    for achievementId, record in next, achievements.Data().Completed do
        dateTime = (record.EarnedBy and record.EarnedBy[characterGuid]) or record.FirstCompletedOn
        if dateTime >= firstDate and dateTime <= lastDate then
            tinsert(earnedBy, {
                Id = achievementId,
                Date = dateTime
            })
        end
    end
    return earnedBy
end

achievements.Write("ClearCompletedForCharacter", function() return { { "Completed" } } end, function(characterGuid)
    for _, record in next, achievements.Data().Completed do
        if record.EarnedBy and record.EarnedBy[characterGuid] then
            record.EarnedBy[characterGuid] = nil
        end
    end
end)

achievements.Write("ClearNotCompletedForCharacter", function() return { { "NotCompleted" } } end, function(characterGuid)
    for _, record in next, achievements.Data().NotCompleted do
        if record[characterGuid] then
            record[characterGuid] = nil
        end
    end
end)

achievements.Write("DeleteForCharacter", function(characterGuid)
    return { { "Completed" }, { "NotCompleted" }, { "LastCompleted", characterGuid } }
end, function(characterGuid)
    achievements.ClearCompletedForCharacter(characterGuid)
    achievements.ClearNotCompletedForCharacter(characterGuid)
    achievements.Data().LastCompleted[characterGuid] = nil
end)

local function InitLastCompleted()
    local lastCompleted = {GetLatestCompletedAchievements()}
    for i = addon.Settings.Get("summary.numAchievements") + 1, #lastCompleted do
        lastCompleted[i] = nil
    end
    return lastCompleted
end

local newAchievementsEarned = {}
local function AddNewAchievementsEarned(lastCompleted)
    local lastCompletedEnum = addon.Util.Enum2(lastCompleted)
    for _, achievementId in next, newAchievementsEarned do
        if not lastCompletedEnum[achievementId] then
            tinsert(lastCompleted, achievementId)
            if #lastCompleted >= addon.Settings.Get("summary.numAchievements") then
                break
            end
        end
    end
    return lastCompleted
end

local function AddFromEarnedByCharacter(characterGuid, lastCompleted)
    local lastCompletedEnum = addon.Util.Enum2(lastCompleted)
    local earnedByCharacter = achievements.GetEarnedByCharacter(characterGuid)
    sort(earnedByCharacter, function(a, b) return a.Date > b.Date; end)
    local max = min(addon.Settings.Get("summary.numAchievements"), #earnedByCharacter)
    for i = 1, max do
        if not lastCompletedEnum[earnedByCharacter[i].Id] then
            tinsert(lastCompleted, earnedByCharacter[i].Id)
        end
    end
    return lastCompleted
end

achievements.Write("RefreshLastCompleted", function(characterGuid) return { { "LastCompleted", characterGuid } } end, function(characterGuid)
    local lastCompleted = InitLastCompleted()
    lastCompleted = AddNewAchievementsEarned(lastCompleted)
    lastCompleted = AddFromEarnedByCharacter(characterGuid, lastCompleted)
    achievements.Data().LastCompleted[characterGuid] = lastCompleted
end)

-- In memory only: the achievements earned this session, newest first, which the Summary's latest list starts with
function achievements.RegisterNewAchievementEarned(achievementId)
    tinsert(newAchievementsEarned, 1, achievementId)
end

-- Every account-wide watch also for this character (the Watch List's Copy option)
achievements.Write("CopyWatchedToCharacter", function() return { { "Watched" } } end, function(characterGuid)
    local watched = achievements.Data().Watched
    for achievementId in next, watched do
        watched[achievementId][characterGuid] = true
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
            watched[achievement.Id][UnitGUID("player")] = true
        else
            watched[achievement.Id].AccountWide = true
        end
        return
    end

    achievement.IsWatched = nil

    if addon.Settings.Get("categories.watchList.characterSpecific") then
        watched[achievement.Id][UnitGUID("player")] = nil
    else
        watched[achievement.Id].AccountWide = nil
    end

    for _, _ in next, watched[achievement.Id] do
        return
    end
    watched[achievement.Id] = nil
end)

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

-- A copy of the Watch List put back as it was (the special suite's teardown)
achievements.Write("RestoreWatched", function() return { { "Watched" } } end, function(watched)
    achievements.Data().Watched = watched
end)