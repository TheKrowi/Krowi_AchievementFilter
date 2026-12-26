local _, addon = ...

local savedData = addon.SavedVariables.SavedData

local trackingFlag = 0x00100000 -- the game's flag of a tracking achievement; Blizzard has no constant for it

-- Achievements the client DB still carries but that were never obtainable; they are neither statistics nor
-- negative-point entries, so without this list the cache would count them as regular achievements
local ignoreAchievementIds = {}
ignoreAchievementIds[7268] = true -- The Temple of Kotmogu: Mists of Pandaria beta scenario, never released
ignoreAchievementIds[7269] = true -- Stay Off the Grass: same scenario
ignoreAchievementIds[7270] = true -- For Display Only: same scenario
if addon.Util.IsMainline then
    ignoreAchievementIds[40910] = true -- Successfully Stress Test CN Realms
else
    ignoreAchievementIds[40821] = true -- Successfully Stress Test CN Realms
end

local function IgnoreAchievement(achievementId, points, isGuild, isStatistic)
    return points < 0 or isStatistic or isGuild or ignoreAchievementIds[achievementId]
end

addon.UncategorizedAchievements = {}
local function AddToUncategorizedCategories(achievementId)
    addon.Data.Achievements[achievementId].Uncategorized = true
    addon.UncategorizedAchievements[achievementId] = true
end

addon.TrackingAchievements = {}
local function HandleTrackingAchievement(achievementId)
    addon.Data.AddAchievementIfNil(achievementId)
    addon.Data.Achievements[achievementId].IsTracking = true
    if not addon.Settings.Get("categories.trackingAchievements.doLoad") then
        return
    end
    addon.TrackingAchievements[achievementId] = true
end

local criteriaCache
-- Reads each criterion once to populate criteriaCache and, for an uncompleted character achievement, record progress
-- in place (a login walk that finds nothing changed allocates nothing)
local function HandleCriteria(characterGuid, achievementId, isAccountWide, wasEarnedByMe, recordProgress)
    local numCriteria = GetAchievementNumCriteria(achievementId)
    if numCriteria < 0 then
        numCriteria = 0
    end
    local achievementData
    if recordProgress then
        achievementData = addon.SavedVariables.Achievements
        achievementData.SetNotEarnedBy(characterGuid, achievementId, isAccountWide, wasEarnedByMe, numCriteria)
    end
    for i = 1, numCriteria do
        local _, criteriaType, criteriaIsCompleted, quantity, reqQuantity, _, _, assetId = GetAchievementCriteriaInfo(achievementId, i)
        if criteriaType == 8 then -- See https://wowpedia.fandom.com/wiki/API_GetAchievementCriteriaInfo for all criteria types
            tinsert(criteriaCache, {AchievementId = assetId, RequiredForId = achievementId})
        end
        if recordProgress then
            achievementData.SetCriteriaProgress(characterGuid, achievementId, isAccountWide, wasEarnedByMe, i, reqQuantity > 1 and quantity or criteriaIsCompleted)
        end
    end
end

-- An id the game knows, with the game's values
local function HandleAchievement(characterGuid, id, points, completed, month, day, year, flags, isGuild, wasEarnedByMe, isStatistic)
    local savedVariables = addon.SavedVariables
    if IgnoreAchievement(id, points, isGuild, isStatistic) then
        return
    end

    if bit.band(flags, trackingFlag) == trackingFlag and id ~= 11558 and id ~= 11559 then
        HandleTrackingAchievement(id)
        return
    end

    local wasAdded, achievement = addon.Data.AddAchievementIfNil(id)
    if wasAdded and achievement then
        AddToUncategorizedCategories(id)
    end

    local isAccountWide = bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT
    if completed then
        savedVariables.Achievements.SetEarnedBy(characterGuid, id, isAccountWide, wasEarnedByMe, year, month, day)
        if wasEarnedByMe then
            savedVariables.SavedData.AddPoints(characterGuid, points)
        end
    end

    local recordProgress = not (wasEarnedByMe or isAccountWide or savedData.Get("CharacterList")[characterGuid].Ignore)
    HandleCriteria(characterGuid, id, isAccountWide, wasEarnedByMe, recordProgress)
end

-- Whether the game knew the last id ReadAndHandle read; set before the id is handled, so an id whose handling raises
-- still counts as known
local readKnown

-- The game's values for id read into locals and handled. An achievement of the data that the game does not know (yet)
-- is marked DoesNotExist
local function ReadAndHandle(characterGuid, id)
    local knownId, _, points, completed, month, day, year, _, flags, _, _, isGuild, wasEarnedByMe, _, isStatistic = GetAchievementInfo(id)
    readKnown = knownId ~= nil
    if knownId then
        HandleAchievement(characterGuid, id, points, completed, month, day, year, flags, isGuild, wasEarnedByMe, isStatistic)
        return
    end
    local achievement = addon.Data.Achievements[id]
    if achievement and not IgnoreAchievement(id, 0, false, false) then
        achievement.DoesNotExist = true
    end
end

local buildCacheHelper = CreateFrame("Frame")
local co, coMaxDuration, coStart, coStarted, coFinished
local coOnFinish, coOnDelay = {}, {}
local maxGapSize = 20000 -- Biggest gap is 19320 in 11.0.5 as of 2024-11-10

-- The criteria list of the last walk that finished; while the Data Manager walks again it stays the one before
-- (docs/work/2026-12-05-required-for)
local builtCriteriaCache

-- Nil until the first walk has finished
function addon.GetBuiltCriteriaCache()
    return builtCriteriaCache
end

-- One error costs only itself (docs/work/2026-12-06-error-isolation): each id's work and each callback runs protected,
-- the call and its arguments through file-level variables, so the walk allocates nothing per id. Lua 5.1 cannot yield
-- across xpcall, so the walk's yield stays outside. The first failing id goes to the game's error handler with its
-- stack; the others are counted and the count is printed in debug mode at the walk's end, since a fault that is not one
-- id's data (a Blizzard API change) would otherwise report tens of thousands of times inside the login.
local walkGuid, walkId
local numFailedIds, firstFailedId = 0, nil

local function HandleCurrentId()
    ReadAndHandle(walkGuid, walkId)
end
local function OnIdError(err)
    numFailedIds = numFailedIds + 1
    if numFailedIds == 1 then
        firstFailedId = walkId
        CallErrorHandler("Cache: achievement " .. tostring(walkId) .. ": " .. tostring(err))
    end
end

local currentCallback, currentArg
local function RunCurrentCallback()
    currentCallback(currentArg)
end

local function RunCallback(callback, arg)
    currentCallback, currentArg = callback, arg
    xpcall(RunCurrentCallback, CallErrorHandler)
    currentCallback, currentArg = nil, nil
end

local function FinishCache()
    buildCacheHelper:SetScript("OnUpdate", nil)
    builtCriteriaCache = criteriaCache
    coFinished = true
    coStarted = nil
    addon.Diagnostics.Trace("Cache: Finished loading data")
    if numFailedIds > 1 then
        addon.Diagnostics.Debug("Cache: " .. numFailedIds .. " achievement ids raised an error and were skipped, the first " .. tostring(firstFailedId))
    end
    local onFinishes = coOnFinish
    coOnFinish, coOnDelay = {}, {}
    for _, onFinish in next, onFinishes do
        RunCallback(onFinish, criteriaCache)
    end
end

-- coroutine.resume returns an error instead of raising it, so the cache hands it to the game's error handler itself,
-- with the coroutine's stack, and finishes with what it has: the end of the login load still runs
-- (docs/work/337-handynotes-categories)
local function ResumeCache(...)
    local ok, err = coroutine.resume(co, ...)
    if ok then
        return
    end
    CallErrorHandler(tostring(err) .. "\n" .. tostring(debugstack(co)))
    if coFinished then -- a finish callback raised: the cache itself was done
        buildCacheHelper:SetScript("OnUpdate", nil)
    else
        FinishCache()
    end
end

-- local biggestGapSize = 0;
local function HandleAchievements(gapSize, i, highestId, characterGuid)
    walkGuid = characterGuid
    while gapSize < maxGapSize or i < highestId do
        walkId, readKnown = i, false
        xpcall(HandleCurrentId, OnIdError)
        if readKnown then -- false also when the id's read itself raised: counted as a gap
            gapSize = 0
        else
            gapSize = gapSize + 1
        end
        -- if gapSize > biggestGapSize then
        --     biggestGapSize = gapSize;
        -- end
        i = i + 1
        if (debugprofilestop() - coStart > coMaxDuration) then
            if #coOnDelay >= 1 then
                for _, onDelay in next, coOnDelay do
                    RunCallback(onDelay, highestId + maxGapSize - i)
                end
            end
            coroutine.yield()
        end
    end
    -- print("Biggest gap size:", biggestGapSize);
    FinishCache()
end

local function GetFrameBudget()
    local fps = tonumber(C_CVar.GetCVar("targetFPS"))
    if not fps or fps <= 0 then
        fps = GetFrameRate()
    end
    if not fps or fps <= 0 then
        fps = 60
    end
    local budget = 500 / fps
    return budget > 50 and 50 or budget
end

function addon.BuildCacheAsync(onFinish, onDelay)
    if coFinished then
        if onFinish then
            onFinish(criteriaCache)
        end
        return
    end

    if coStarted then
        tinsert(coOnFinish, onFinish)
        tinsert(coOnDelay, onDelay)
        return
    end

    coStarted = true
    numFailedIds, firstFailedId = 0, nil
    addon.Diagnostics.Trace("Cache: Start loading data")
    local characterGuid = UnitGUID("player")
    criteriaCache = {}
    local gapSize, i = 0, 1
    addon.SavedVariables.SavedData.Upsert(characterGuid)
    addon.SavedVariables.SavedData.ResetPoints(characterGuid)
    addon.Data.SortAchievementIds() -- Sort beforehand to make sure the highest id is at the end
    local highestId = addon.Data.AchievementIds[#addon.Data.AchievementIds]
    co = coroutine.create(HandleAchievements)
    coMaxDuration = GetFrameBudget()
    coStart = debugprofilestop()
    tinsert(coOnFinish, onFinish)
    tinsert(coOnDelay, onDelay)
    buildCacheHelper:SetScript("OnUpdate", function()
        if co ~= nil then
            coStart = debugprofilestop()
            ResumeCache(gapSize, i, highestId, characterGuid)
        end
    end)
    ResumeCache(gapSize, i, highestId, characterGuid)
    addon.Data.SortAchievementIds() -- Achievements are added to the back so we need to make sure the list is sorted again
end

function addon.ResetCache()
    coFinished = nil
end

-- What the achievement window redraws after an earn; Tests/Earned.lua calls it to simulate an earn without saving anything.
-- Only the categories the earn can change are recounted: recounting a whole tab in one script ran past the game's time
-- limit in combat (docs/work/2026-10-25-toast-script-too-long)
function addon.MarkEarnedInWindow(achievementId)
    addon.AchievementEarnedUpdateSummaryFrameOnNextShow = true
    addon.AchievementEarnedUpdateAchievementsFrameOnNextShow = true
    local achievement = addon.Data.Achievements[achievementId]
    if achievement then
        achievement.IsTracked = nil
        achievement:MarkCountsDirty() -- the counts ignore collapse series (addon.GetAchievementNumbers), so the next one in a series needs nothing
    end
    for _, tab in next, addon.Tabs do -- Current Zone, Selected Zone and Search Results hold lists that do not link back to their achievements
        if tab.Categories then
            for _, category in next, tab.Categories do
                if category.HasFlexibleData then
                    category.CountsDirty = true
                end
            end
        end
    end
end

function addon.OnAchievementEarned(achievementId)
    addon.MarkEarnedInWindow(achievementId) -- also before the cache build starts: the window can be open during the login load
    if criteriaCache == nil then
        return -- Achievement window is not opened yet
    end

    ReadAndHandle(UnitGUID("player"), achievementId)
    addon.SavedVariables.Achievements.RegisterNewAchievementEarned(achievementId)
end