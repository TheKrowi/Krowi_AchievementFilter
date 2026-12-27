-- [[ Namespaces ]] --
local _, addon = ...
local diagnostics = addon.Diagnostics
addon.Data = {}
local data = addon.Data

data.Tabs = {}
data.TabsOrder = {}

data.TasksGroups = {}

data.BuildVersions = {}
data.BuildVersionsGrouped = {}
data.ContentTimeline = nil -- Retail patch id -> the patch where this client reached it, nil on Retail; see Api/BuildVersionDataApi.lua

data.Achievements = {}
data.AchievementIds = {}

data.Categories, data.SummaryCategories = {}, {}
KrowiAF_Categories = data.Categories
-- data.UncategorizedCategories = {};
-- data.ZonesWithAchievements = {};
-- KrowiAF_ZonesWithAchievements = data.ZonesWithAchievements;

data.Maps = {}

data.Events = {}
data.Events[KrowiAF.Enum.EventType.Calendar] = {}
data.Events[KrowiAF.Enum.EventType.Widget] = {}
data.Events[KrowiAF.Enum.EventType.World] = {}

-- A window opened while the load ran counted its categories before the load was done (the excluded achievements, the
-- cache), and a count is kept until something changed; so every tab recounts at its next draw, and an open window starts
-- over
function data.RecountAfterLoad()
    addon.Counts.AllChanged()
    addon.Changes.Fire("Loaded")
end

-- The end of the login load, a task group of its own that runs after every data group (docs/work/2026-12-04-early-login-
-- reads): one task per step, so the runner protects each and one that fails costs only itself. Before, one finish
-- callback did it all, and a tab whose tree had failed stopped it at the special categories: none on any tab, no
-- features' after-load, no cache build (#337's look gate). The load state's moments are triggered here
-- (Data/LoadState.lua); the started features' after-load waits for the special categories (Features.lua)
local function SetSummaryMaximum()
    local custom = addon.Options.Registry.Get(addon.Metadata.Prefix .. "_Layout").args.Summary.args.Summary.args.NumAchievements
    custom.max = #data.AchievementIds
end

local function LoadSpecialCategories()
    addon.SpecialCategories:Load()
end

local function TraceRemaining(numOfWork, start)
    addon.Diagnostics.Trace(numOfWork .. " remaining after " .. ("%.2d"):format(debugprofilestop() - start) / 1000)
end

-- One step without a frame in between: what the player changed while the lists filled is in them when loaded is said
local function FinishLoad(start)
    addon.SpecialCategories.FillChangedAgain()
    addon.LoadState.TriggerOnCacheBuilt() -- every achievement object exists and the special categories are filled

    data.RecountAfterLoad()

    addon.Diagnostics.Trace("On Player Login: Finished loading data in " .. floor(debugprofilestop() - start + 0.5) .. " ms")
end

-- The special lists after the walk, over frames like the rest of the load (docs/work/2026-12-27-data-load)
function data.FillListsAfterWalk(start, sliceStart)
    local tasks = {}
    addon.SpecialCategories.AddFillTasks(tasks)
    tinsert(tasks, {FinishLoad, start})
    tinsert(data.TasksGroups, 1, tasks)
    addon.StartTasksGroups(data.TasksGroups, nil, function(numOfWork) TraceRemaining(numOfWork, start) end, sliceStart)
end

local function BuildCache(start)
    addon.BuildCacheAsync(function(_, sliceStart) data.FillListsAfterWalk(start, sliceStart) end, function(numOfWork) TraceRemaining(numOfWork, start) end, addon.GetSliceStart())
end

function data:RegisterEndOfLoadTasks(start)
    local v = {
        {self.LoadDiagnostics.SetSource, "EndOfLoad"},
        {self.LoadDiagnostics.Print, self.LoadDiagnostics},
        SetSummaryMaximum,
        {self.LoadBlizzardTabAchievements, CanPause = true},
        LoadSpecialCategories,
        {addon.LoadState.TriggerOnSpecialCategoriesLoaded, OwnSlice = addon.Features.HasLongDataLoad},
        self.SortAchievementIds, -- here, so the walk finds them sorted
        {BuildCache, start},
    }
    self.InjectLoadingDebug(v, "End of load")
    tinsert(self.TasksGroups, 1, v)
end

function data:LoadOnPlayerLogin()
    addon.Diagnostics.Trace("On Player Login: Start loading data")

    self.TemporaryObtainable:Load()
    KrowiAF.CreateBuildVersions()

    addon.DataLoader.QueueTasks("Login")

    local overallStart = debugprofilestop()
    self:RegisterEndOfLoadTasks(overallStart)
    addon.StartTasksGroups(
        self.TasksGroups,
        nil,
        function(numOfWork) TraceRemaining(numOfWork, overallStart) end
    )
end

local cachedZone
function data.GetCurrentZoneAchievements()
	diagnostics.Trace("data.GetCurrentZoneAchievements")

    -- The list exists once SpecialCategories:Load runs at the end of the login data load (RegisterEndOfLoadTasks), and the
    -- window can open before that; the zone cache stays unset, so the first update after the load fills Current Zone
    if not addon.LoadState.AreSpecialCategoriesLoaded() then
        return
    end
    local currentZone = addon.SpecialCategories.CurrentZone
    if not currentZone or #currentZone == 0 then -- nil: SpecialCategories:Load raised before it (its own task, the moment is triggered after it anyway)
        return
    end
    if cachedZone == C_Map.GetBestMapForUnit("player") then
        return
    end
    cachedZone = C_Map.GetBestMapForUnit("player")
    local achievements = addon.GetAchievementsInZone(cachedZone)
    for i = 1, #currentZone do
        local category = currentZone[i]
        category.Achievements = addon.Settings.GetEntry("categories.shownOnTab", "CurrentZone", i) and achievements or nil
        category:MarkCountsDirty()
    end
    return true -- Output that the zone has changed
end

function data.AddAchievementIfNil(id)
    if data.Achievements[id] == nil then
        data.Achievements[id] = addon.Objects.Achievement:New(id)
        tinsert(data.AchievementIds, id)
        return true, data.Achievements[id]
    end
    return false, data.Achievements[id]
end

function data.SortAchievementIds()
    local ids = data.AchievementIds
    for i = 2, #ids do
        if ids[i - 1] > ids[i] then
            sort(ids)
            return
        end
    end
end

-- function data:LoadZoneAchievements()
--     for zoneId, achievements in next, self.ZonesWithAchievements do
--         for _, achievementId in next, achievements do
--             tinsert(self.Maps[zoneId].Achievements, self.Achievements[achievementId]);
--         end
--     end
-- end

local tmpC = {}
local function MakeCategories(cats)
    for _, id in next, cats do
        tmpC[id] = addon.Objects.Category:New(id, (GetCategoryInfo(id)))
    end
end

local function LinkRoots(tabCat, cats)
    for _, id in next, cats do
		local _, parentID = GetCategoryInfo(id)
		if parentID == -1 then
			tabCat:AddCategory(tmpC[id])
		end
	end
end

local function LinkParentAndChildren(cats)
    for _, id in next, cats do
		local _, parentID = GetCategoryInfo(id)
		if parentID ~= -1 then
            tmpC[parentID]:AddCategory(tmpC[id])
		end
	end
end

local function LinkChainAchievements(ids)
    for i = 1, #ids do
        local prevId = addon.GetPreviousAchievement(ids[i])
        if prevId and data.Achievements[prevId] then
            data.Achievements[prevId]:AddNext(data.Achievements[ids[i]])
        end
        addon.PauseLoad()
    end
end

local addedOutOfOrder = {}
local function AddAchievementToCategory(categoryID, achId, excludeTracking)
    local achievement = data.Achievements[achId]
    if achievement ~= nil and not (excludeTracking and achievement.IsTracking) then
        tmpC[categoryID]:AddAchievement(achievement)
        addedOutOfOrder[achId] = true

        if achievement.NextAchievements then
            for id, _ in next, achievement.NextAchievements do
                AddAchievementToCategory(categoryID, id)
            end
        end
    end
end

local function AddAchievementsToCategory(ids)
    local excludeTracking = not addon.Settings.Get("categories.trackingAchievements.doLoad")
    for i = 1, #ids do
        local achId = ids[i]
        if addedOutOfOrder[achId] == nil then -- Not yet added
            local categoryID = GetAchievementCategory(achId)
            if tmpC[categoryID] ~= nil then
                achId = addon.GetFirstAchievementId(achId)
                AddAchievementToCategory(categoryID, achId, excludeTracking)
            end
        end
        addon.PauseLoad()
    end
end

local function AddCategoriesToList()
    for k, _ in next, tmpC do
        local newId = data.GetNextFreeCategoryId()
        tmpC[k].Id = newId
        data.Categories[newId] = tmpC[k]
    end
end

-- The long steps can pause (Data/TaskRunner.lua), so they come first and go by a copy of the ids, which another walk can
-- sort meanwhile; the tab gets its categories filled, in one go
function data.LoadBlizzardTabAchievements()
    if not addon.Tabs["Achievements"] then
        return
    end
    local tabCat = assert(addon.Tabs["Achievements"].Category, "The Achievements tab has no categories to add Blizzard's to")
    local cats = GetCategoryList()

    local ids = {}
    for i, id in ipairs(data.AchievementIds) do
        ids[i] = id
    end

    MakeCategories(cats) -- Load all categories, this is done in a random order and is possible for a child to load before a parent
    LinkChainAchievements(ids)
    AddAchievementsToCategory(ids)
    LinkRoots(tabCat, cats)
    LinkParentAndChildren(cats) -- When everything is loaded, we can link children and parents
    AddCategoriesToList()

    -- Clean up after ourselves
    tmpC = nil
    addedOutOfOrder = nil
end

function data.InjectLoadingDebug(workload, name)
    if not addon.Diagnostics.TraceEnabled() then
        return
    end

    tinsert(workload, 1, function() addon.Diagnostics.Trace(name .. ": Start loading data"); end)
    tinsert(workload, function() addon.Diagnostics.Trace(name .. ": Finished loading data"); end)
end

local freeCategoryId = 0
function data.GetNextFreeCategoryId()
    if freeCategoryId == 0 then
        for id, _ in next, data.Categories do
            if id > freeCategoryId then
                freeCategoryId = id
            end
        end
    end
    freeCategoryId = freeCategoryId + 1
    return freeCategoryId
end