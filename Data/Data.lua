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

function data:RegisterAchievementDataTasks()
    local name = "Achievement Data: "
    local keys = {}
    for k in next, KrowiAF.AchievementData do
        tinsert(keys, k)
    end
    table.sort(keys)
    for _, k in next, keys do
        local v = KrowiAF.AchievementData[k]
        local major = tonumber(k:sub(1, 2))
        local minor = tonumber(k:sub(4, 5))
        local patch = tonumber(k:sub(7, 8))
        tinsert(v, 1, {KrowiAF.SetAchievementPatch, major, minor, patch})
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "AchievementData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterCustomCriteriaDataTasks()
    local name = "Custom Criteria Data: "
    for k, v in next, KrowiAF.CustomCriteriaData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "CustomCriteriaData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterCategoryDataTasks()
    local name = "Category Data: "
    local v = {{self.LoadDiagnostics.SetSource, "CategoryData"}, KrowiAF.StartCategories}
    for _, treeName in next, KrowiAF.CategoryTreeOrder do -- a task per tab tree, so a failing tree costs only its tab
        tinsert(v, {KrowiAF.CreateCategoryTree, treeName})
    end
    tinsert(v, KrowiAF.CreatePluginCategoryTrees)
    tinsert(v, KrowiAF.FinishCategories)
    tinsert(v, addon.LoadState.TriggerOnCategoriesLoaded) -- the build has run; a tab whose tree failed has no categories now
    self.InjectLoadingDebug(v, name .. 1)
    tinsert(self.TasksGroups, 1, v)
end

function data:RegisterEventDataTasks()
    local name = "Event Data: "
    for k, v in next, KrowiAF.EventData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "EventData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterPetBattleLinkDataTasks()
    local name = "Pet Battle Link Data: "
    for k, v in next, KrowiAF.PetBattleLinkData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "PetBattleLinkData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterTooltipDataTasks()
    local name = "Additional Tooltip Data: "
    for k, v in next, KrowiAF.TooltipData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "TooltipData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterTransmogSetDataTasks()
    local name = "Transmog Set Data: "
    for k, v in next, KrowiAF.TransmogSetData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "TransmogSetData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterGuideDataTasks()
    local name = "Guide Data: "
    for k, v in next, KrowiAF.GuideData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "GuideData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

function data:RegisterZoneDataTasks()
    local name = "Zone Data: "
    for k, v in next, KrowiAF.ZoneData do
        tinsert(v, 1, {self.LoadDiagnostics.SetSource, "ZoneData", k})
        self.InjectLoadingDebug(v, name .. k)
        tinsert(self.TasksGroups, 1, v)
    end
end

-- A window opened while the load ran counted its categories before the load was done (the excluded achievements, the
-- cache), and the categories frame keeps a count until its tab's filters ask for a recount; so every tab recounts at
-- its next draw
function data.RecountAfterLoad()
    for _, tab in next, addon.Tabs do
        addon.Filters.MarkRecount(tab.Filters)
    end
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

local function FinishCacheBuild(start)
    xpcall(addon.SpecialCategories.LoadData, CallErrorHandler)
    addon.LoadState.TriggerOnCacheBuilt() -- every achievement object exists and the special categories are filled

    data.RecountAfterLoad()
    if AchievementFrame and AchievementFrame:IsShown() then
        addon.Gui:RefreshViewAfterPlayerLogin()
    end

    addon.Diagnostics.Trace("On Player Login: Finished loading data in " .. floor(debugprofilestop() - start + 0.5) .. " ms")
end

local function BuildCache(start)
    addon.BuildCacheAsync(function() FinishCacheBuild(start) end, function(numOfWork)
        addon.Diagnostics.Trace(numOfWork .. " remaining after " .. ("%.2d"):format(debugprofilestop() - start) / 1000)
    end)
end

-- The client caches the guide NPCs' names before a guide shows them. Last, so nothing in it can stop the load
local function RequestGuideNpcNames()
    addon.Gui.Guide.RequestNpcNames(data.Achievements)
end

function data:RegisterEndOfLoadTasks(start)
    local v = {
        {self.LoadDiagnostics.SetSource, "EndOfLoad"},
        {self.LoadDiagnostics.Print, self.LoadDiagnostics},
        SetSummaryMaximum,
        self.LoadBlizzardTabAchievements,
        LoadSpecialCategories,
        addon.LoadState.TriggerOnSpecialCategoriesLoaded,
        {BuildCache, start},
        RequestGuideNpcNames,
    }
    self.InjectLoadingDebug(v, "End of load")
    tinsert(self.TasksGroups, 1, v)
end

function data:LoadOnPlayerLogin()
    addon.Diagnostics.Trace("On Player Login: Start loading data")

    self.TemporaryObtainable:Load()
    KrowiAF.CreateBuildVersions()

    self:RegisterAchievementDataTasks()
    self:RegisterCustomCriteriaDataTasks()
    self:RegisterCategoryDataTasks()
    self:RegisterEventDataTasks()

    self:RegisterTooltipDataTasks()
    self:RegisterPetBattleLinkDataTasks()
    self:RegisterTransmogSetDataTasks()
    self:RegisterGuideDataTasks()
    self:RegisterZoneDataTasks()

    local overallStart = debugprofilestop()
    self:RegisterEndOfLoadTasks(overallStart)
    addon.StartTasksGroups(
        self.TasksGroups,
        nil,
        function(numOfWork)
            addon.Diagnostics.Trace(numOfWork .. " remaining after " .. ("%.2d"):format(debugprofilestop() - overallStart) / 1000)
        end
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
        category.CountsDirty = true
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
    sort(data.AchievementIds)
end

-- function data:LoadZoneAchievements()
--     for zoneId, achievements in next, self.ZonesWithAchievements do
--         for _, achievementId in next, achievements do
--             tinsert(self.Maps[zoneId].Achievements, self.Achievements[achievementId]);
--         end
--     end
-- end

local tmpC = {}
local function LoadAllCategories(tabCat, cats)
    for _, id in next, cats do
		local name, parentID = GetCategoryInfo(id)
        tmpC[id] = addon.Objects.Category:New(id, name)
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

local function LinkChainAchievements()
    for i = 1, #data.AchievementIds do
        local prevId = addon.GetPreviousAchievement(data.AchievementIds[i])
        if prevId and data.Achievements[prevId] then
            data.Achievements[prevId]:AddNext(data.Achievements[data.AchievementIds[i]])
        end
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

local function AddAchievementsToCategory()
    local excludeTracking = not addon.Settings.Get("categories.trackingAchievements.doLoad")
    for i = 1, #data.AchievementIds do
        local achId = data.AchievementIds[i]
        if addedOutOfOrder[achId] == nil then -- Not yet added
            local categoryID = GetAchievementCategory(achId)
            if tmpC[categoryID] ~= nil then
                achId = addon.GetFirstAchievementId(achId)
                AddAchievementToCategory(categoryID, achId, excludeTracking)
            end
        end
    end
end

local function AddCategoriesToList()
    for k, _ in next, tmpC do
        local newId = data.GetNextFreeCategoryId()
        tmpC[k].Id = newId
        data.Categories[newId] = tmpC[k]
    end
end

function data.LoadBlizzardTabAchievements()
    if not addon.Tabs["Achievements"] then
        return
    end
    local tabCat = addon.Tabs["Achievements"].Category
    local cats = GetCategoryList()

    LoadAllCategories(tabCat, cats) -- Load all categories, this is done in a random order and is possible for a child to load before a parent
    LinkParentAndChildren(cats) -- When everything is loaded, we can link children and parents
    LinkChainAchievements()
    AddAchievementsToCategory()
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