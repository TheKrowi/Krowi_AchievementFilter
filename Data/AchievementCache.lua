local _, addon = ...

addon.UncategorizedAchievements = {}
local function AddToUncategorizedCategories(achievementInfo)
    local achievementId = achievementInfo.Id
    addon.Data.Achievements[achievementId].Uncategorized = true
    addon.UncategorizedAchievements[achievementId] = true
end

local function HandleAchievementExistence(achievementInfo)
    local achievementId = achievementInfo.Id
    if achievementInfo.Exists then
        local wasAdded, achievement = addon.Data.AddAchievementIfNil(achievementId)
        return true, wasAdded, achievement
    elseif addon.Data.Achievements[achievementId] then
        addon.Data.Achievements[achievementId].DoesNotExist = true
        return
    else
        return -- Can this be reached?
    end
end

addon.TrackingAchievements = {}
local function HandleTrackingAchievement(achievementInfo)
    local achievementId = achievementInfo.Id
    if not HandleAchievementExistence(achievementInfo) then
        return
    end
    addon.Data.Achievements[achievementId].IsTracking = true
    if not addon.Settings.Get("categories.trackingAchievements.doLoad") then
        return
    end
    addon.TrackingAchievements[achievementId] = true
end

local function HandleCompletedAchievement(characterGuid, achievementInfo)
    addon.Data.SavedData.AchievementData.SetEarnedBy(characterGuid, achievementInfo)
    if achievementInfo.WasEarnedByMe then
        addon.Data.SavedData.CharacterData.AddPoints(characterGuid, achievementInfo.Points)
    end
end

local criteriaCache
local function AddToCriteriaCache(achievementInfo)
    local achievementId = achievementInfo.Id
    local numCriteria = GetAchievementNumCriteria(achievementId)
    if numCriteria <= 0 then
        return 0
    end
    for i = 1, numCriteria do
        local _, criteriaType, _, _, _, _, _, assetId, _, _, _, _ = GetAchievementCriteriaInfo(achievementId, i)
        if criteriaType == 8 then -- See https://wowpedia.fandom.com/wiki/API_GetAchievementCriteriaInfo for all criteria types
            tinsert(criteriaCache, {AchievementId = assetId, RequiredForId = achievementId})
        end
    end
    return numCriteria
end

local function HandleNotCompletedAchievement(characterGuid, achievementInfo, numCriteria)
    addon.Data.SavedData.AchievementData.SetNotEarnedBy(characterGuid, achievementInfo)
    for i = 1, numCriteria do
        local _, _, criteriaIsCompleted, quantity, reqQuantity = GetAchievementCriteriaInfo(achievementInfo.Id, i)
        addon.Data.SavedData.AchievementData.SetCriteriaProgress(characterGuid, achievementInfo, i, reqQuantity > 1 and quantity or criteriaIsCompleted)
    end
end

local function HandleAchievement(characterGuid, achievementInfo)
    if not achievementInfo.Id or addon.Data.SavedData.AchievementData.IgnoreAchievement(achievementInfo) then
        return
    end

    if achievementInfo.Flags.IsTracking and achievementInfo.Id ~= 11558 and achievementInfo.Id ~= 11559 then
        HandleTrackingAchievement(achievementInfo)
        return
    end

    local exists, wasAdded, achievement = HandleAchievementExistence(achievementInfo)
    if not exists then
        return
    end

    if wasAdded and achievement then
        AddToUncategorizedCategories(achievement)
    end

    if achievementInfo.IsCompleted then
        HandleCompletedAchievement(characterGuid, achievementInfo)
    end

    local numCriteria = AddToCriteriaCache(achievementInfo)

    if achievementInfo.WasEarnedByMe or achievementInfo.Flags.IsAccountWide or KrowiAF_SavedData.CharacterList[characterGuid].Ignore then
        return
    end

    HandleNotCompletedAchievement(characterGuid, achievementInfo, numCriteria)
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
local walkGuid, walkId, walkInfo
local numFailedIds, firstFailedId = 0, nil

local function HandleCurrentId()
    walkInfo = addon.GetAchievementInfoTable(walkId)
    HandleAchievement(walkGuid, walkInfo)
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
        walkId, walkInfo = i, nil
        xpcall(HandleCurrentId, OnIdError)
        local achievementInfo = walkInfo -- nil when the id's info itself raised: counted as a gap
        if achievementInfo and achievementInfo.Id and achievementInfo.Exists then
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
    local character = addon.Data.SavedData.CharacterData.Upsert(characterGuid)
    character.Points = 0
    addon.Data.SortAchievementIds() -- Sort beforehand to make sure the highest id is at the end
    local highestId = addon.Data.AchievementIds[#addon.Data.AchievementIds]
    co = coroutine.create(HandleAchievements)
    coMaxDuration = 500 / (tonumber(C_CVar.GetCVar("targetFPS")) or GetFrameRate())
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

    local characterGuid = UnitGUID("player")
    local achievementInfo = addon.GetAchievementInfoTable(achievementId)
    HandleAchievement(characterGuid, achievementInfo)
    addon.Data.SavedData.AchievementData.RegisterNewAchievementEarned(achievementId)
end