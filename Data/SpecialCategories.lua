local _, addon = ...
local data = addon.Data
addon.SpecialCategories = {}
local specialCategories = addon.SpecialCategories

local savedAchievements = addon.SavedVariables.Achievements

local function LoadAchievements(sourceTable, func)
    if sourceTable == nil or type(sourceTable) ~= "table" then
        return
    end

    for achievementId, _ in next, sourceTable do
        if data.Achievements[achievementId] then
            func(data.Achievements[achievementId], false)
        else -- This is to clean up achievements that are no longer in the dataset
            sourceTable[achievementId] = nil
        end
    end
end

-- Also the reload half of the rebuilds in Options/Layout.lua; the reset half is in SpecialCategoryAchievements.lua
function specialCategories.LoadTrackingAchievements()
    LoadAchievements(addon.TrackingAchievements, addon.AddToTrackingAchievementsCategories)
end

-- The Excluded categories from the saved exclusions; an id the data no longer has is dropped from the file
function specialCategories.LoadExcludedAchievements()
    local excluded = addon.SavedVariables.SavedData.Get("ExcludedAchievements")
    if type(excluded) ~= "table" then
        return
    end
    for achievementId in next, excluded do
        local achievement = data.Achievements[achievementId]
        if achievement then
            addon.ExcludeAchievement(achievement, false)
        else
            addon.SavedVariables.SavedData.DropUnknownExcluded(achievementId)
        end
    end
end

-- The Watch List from KrowiAF_Achievements.Watched (moved from Data/SavedData/AchievementData.lua): the account-wide
-- watches, or this character's when the list is per character; an id the data no longer has is dropped from the file
function specialCategories.LoadWatchedAchievements()
    local watched = savedAchievements.Get("Watched")
    if type(watched) ~= "table" then
        return
    end
    local characterSpecific = addon.Settings.Get("categories.watchList.characterSpecific")
    local playerId = addon.SavedVariables.SavedData.IdOf(UnitGUID("player")) -- nil for a character not saved yet
    for achievementId, watch in next, watched do
        local achievement = data.Achievements[achievementId]
        if achievement then
            local isListed
            if characterSpecific then
                isListed = playerId and watch[playerId]
            else
                isListed = watch.AccountWide
            end
            if isListed then
                addon.WatchAchievement(achievement, false)
            else
                savedAchievements.MarkNotWatched(achievement) -- watched for another owner
            end
        else -- This is to clean up achievements that are no longer in the dataset
            savedAchievements.DropWatched(achievementId)
        end
    end
end

function specialCategories.ReloadWatchedAchievements()
    if not addon.LoadState.IsCacheBuilt() then -- the login load's first seconds (docs/work/2026-12-04-early-login-reads)
        specialCategories.MarkChangedInLoad("WatchList")
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end
    addon.ResetWatchListCategories()
    specialCategories.LoadWatchedAchievements()
    addon.Changes.Fire("Loaded")
end

-- Every watch off: each watched achievement the data has
function specialCategories.ClearWatchedAchievements()
    for achievementId in next, savedAchievements.Get("Watched") do
        savedAchievements.SetWatched(data.Achievements[achievementId], false)
    end
end

-- The Watch List's Copy option: every account-wide watch also for this character, then the list again
function specialCategories.CopyAccountWideToCharacter()
    local characterGuid = UnitGUID("player")
    if not characterGuid then
        return
    end
    savedAchievements.CopyWatchedToCharacter(characterGuid)
    specialCategories.ReloadWatchedAchievements()
end

-- The filling at the end of the login load, as tasks (docs/work/2026-12-27-data-load). A list in batches stops at its first
-- error, with what it has by then
local function AddBatches(tasks, numItems, batchSize, fill, finish)
    local hasFailed = false
    local function Protected(func, ...)
        if hasFailed then
            return
        end
        hasFailed = true -- until func has returned
        func(...)
        hasFailed = false
    end
    for first = 1, numItems, batchSize do
        tinsert(tasks, { Protected, fill, first, min(first + batchSize - 1, numItems) })
    end
    if finish then
        tinsert(tasks, { Protected, finish })
    end
end

-- The lists the player's choices fill. A choice made after a list began to fill and before the load is done is saved, and
-- the list is filled again right before the end
local changeable = {
    WatchList = { Reset = function() addon.ResetWatchListCategories() end, Fill = specialCategories.LoadWatchedAchievements },
    TrackingAchievements = { Reset = function() addon.ResetTrackingAchievementsCategories() end, Fill = specialCategories.LoadTrackingAchievements },
    Excluded = { Reset = function() addon.ResetExcludedCategories() end, Fill = specialCategories.LoadExcludedAchievements }
}
local isFilling, isChanged = {}, {}

function specialCategories.MarkChangedInLoad(categoryType)
    if isFilling[categoryType] then
        isChanged[categoryType] = true
    end
end

function specialCategories.FillChangedAgain()
    for categoryType in next, isChanged do
        local list = changeable[categoryType]
        xpcall(list.Reset, CallErrorHandler)
        xpcall(list.Fill, CallErrorHandler)
    end
    wipe(isChanged)
    wipe(isFilling)
end

-- listed: achievements already in Time Limited, which every tab's category holds alike. first and last count from the end
-- of ids
local function AddTimeLimitedAchievements(ids, first, last, listed)
    for i = #ids - first + 1, #ids - last + 1, -1 do
        local achievement = data.Achievements[ids[i]]
        if achievement and not (listed and listed[achievement]) then
            local state = data.TemporaryObtainable:GetObtainableState(achievement)
            if state == "Current" then
                for _, category in next, specialCategories.TimeLimited do
                    category:AddAchievement(achievement)
                end
            end
        end
    end
end

local function CountTimeLimited()
    for _, category in next, specialCategories.TimeLimited do
        category:GetAchievementNumbers()
    end
end

-- A holiday with no cached occurrence reads as Past (docs/obtainability.md), so a fill made while the holiday cache could
-- not be built (Blizzard's calendar open, or its values secret on a restricted map) left the holidays going on out. Once
-- the cache builds, they are added; nothing is removed, since a missing cache never made an achievement read Current
-- (docs/work/2026-12-05-calendar-month-jump)
local function AddLateTimeLimitedAchievements()
    local listed = {}
    local first = specialCategories.TimeLimited[1]
    if first and first.Achievements then
        for _, achievement in next, first.Achievements do
            listed[achievement] = true
        end
    end
    AddTimeLimitedAchievements(data.AchievementIds, 1, #data.AchievementIds, listed)
    CountTimeLimited()
    for _, category in next, specialCategories.TimeLimited do
        category:MarkCountsDirty()
    end
    addon.Counts.AllChanged() -- the holidays' achievements read otherwise in every category now
    addon.Changes.Fire("Lists")
end

-- Filled once, at the end of the login load, with the achievements obtainable now
local function AddTimeLimitedTasks(tasks, ids)
    local isMissingHolidays = false
    AddBatches(tasks, #ids, 500, function(first, last)
        AddTimeLimitedAchievements(ids, first, last)
        if not addon.EventData.IsCalendarEventsCacheBuilt() then -- a later batch can find the calendar closed again
            isMissingHolidays = true
        end
    end, function()
        CountTimeLimited()
        if isMissingHolidays then
            addon.LoadState.ContinueOnCacheBuilt(function() -- not before loaded is said
                addon.EventData.ContinueOnCalendarEventsCacheBuilt(function()
                    C_Timer.After(0, AddLateTimeLimitedAchievements) -- the build can come from inside a row draw
                end)
            end)
        end
    end)
end

local function AddTrackingTasks(tasks)
    local ids = {}
    for achievementId in next, addon.TrackingAchievements do
        ids[#ids + 1] = achievementId
    end
    AddBatches(tasks, #ids, 100, function(first, last)
        isFilling.TrackingAchievements = true
        for i = first, last do
            local achievement = data.Achievements[ids[i]]
            if achievement then
                addon.AddToTrackingAchievementsCategories(achievement)
            else -- This is to clean up achievements that are no longer in the dataset
                addon.TrackingAchievements[ids[i]] = nil
            end
        end
    end)
end

local function AddRecentlyAddedTasks(tasks, ids)
    local version = (GetBuildInfo())
    local major, minor, patch = string.match(version, "(%d+)%.(%d+)%.?(%d*)")
    patch = patch ~= nil and patch ~= "" and patch or 0
    local currentBuildId = KrowiAF.GetBuildVersionId(tonumber(major), tonumber(minor), tonumber(patch))
    AddBatches(tasks, #ids, 2000, function(first, last)
        for i = #ids - first + 1, #ids - last + 1, -1 do
            local achievement = data.Achievements[ids[i]]
            if achievement and achievement.BuildVersion and achievement.BuildVersion.Id == currentBuildId then
                for _, category in next, specialCategories.RecentlyAdded do
                    category:AddAchievement(achievement)
                end
            end
        end
    end, function()
        for _, category in next, specialCategories.RecentlyAdded do
            category:GetAchievementNumbers()
        end
    end)
end

local specialCategoriesMatrix = { -- Order of this list is important
    {
        CategoryType = "Summary",
        Text = addon.L["Summary"],
        Side = "TOP",
        PostLoad = function(category, index)
            local value = addon.Settings.GetEntry("categories.shownOnTab", "Summary", index)
            category:SetAlwaysVisible(value)
            category.IsSummary = true
        end,
        ShowByDefault = true
    },
    {
        CategoryType = "WatchList",
        Text = addon.L["Watch List"],
        Side = "TOP",
        PostLoad = function(category)
            category:SetFlexibleData(true)
            category.IsWatchList = true
        end,
        LoadData = function()
            specialCategories.LoadWatchedAchievements()
            addon.Diagnostics.Trace("Watched achievements loaded")
        end
    },
    {
        CategoryType = "CurrentZone",
        Text = addon.L["Current Zone"],
        Side = "TOP",
        PostLoad = function(category)
            category:SetFlexibleData(true)
            category.IsCurrentZone = true
        end
    },
    {
        CategoryType = "SelectedZone",
        Text = addon.L["Selected Zone"],
        Side = "TOP",
        PostLoad = function(category)
            category:SetFlexibleData(true)
            category.IsSelectedZone = true
        end
    },
    {
        CategoryType = "SearchResults",
        Text = addon.L["Search Results"],
        Side = "TOP",
        PostLoad = function(category)
            category:SetFlexibleData(true)
        end
    },
    {
        CategoryType = "TrackingAchievements",
        Text = addon.L["Tracking Achievements"],
        Side = "BOTTOM",
        PostLoad = function(category)
            category:SetFlexibleData(true)
            category.IsTracking = true
        end,
        AddFillTasks = AddTrackingTasks
    },
    {
        CategoryType = "Excluded",
        Text = addon.L["Excluded"],
        Side = "BOTTOM",
        PostLoad = function(category)
            category:SetFlexibleData(true)
        end,
        LoadData = function()
            specialCategories.LoadExcludedAchievements()
            addon.Diagnostics.Trace("Excluded achievements loaded")
        end
    },
    {
        CategoryType = "Uncategorized",
        Text = addon.L["Uncategorized"],
        Side = "BOTTOM",
        PostLoad = function(category)
            category:SetFlexibleData(true)
        end,
        LoadData = function()
            LoadAchievements(addon.UncategorizedAchievements, addon.AddToUncategorizedAchievementsCategories)
            addon.Diagnostics.Trace("Uncategorized achievements loaded")
        end
    },
    {
        CategoryType = "RecentlyAdded",
        Text = addon.L["Recently Added"],
        NeedsCalendar = true, -- its count reads whether a holiday is on
        AddFillTasks = AddRecentlyAddedTasks,
        ParentCategoryType = "Summary",
    },
    -- here
    {
        CategoryType = "TimeLimited",
        Text = addon.L["Time Limited"],
        NeedsCalendar = true,
        AddFillTasks = AddTimeLimitedTasks,
        ParentCategoryType = "Summary",
    },
}

local specialCategoryIds = {}

local function AddCategory(id, specialCategory, categoryTypeTable, tab, categoryOrder)
    tinsert(specialCategoryIds[specialCategory.CategoryType], id)
    specialCategoryIds[specialCategory.CategoryType][tab.Name] = id
    data.Categories[id] = addon.Objects.Category:New(id, specialCategory.Text)
    -- A tab whose tree failed to load has no root category (docs/work/337-handynotes-categories): its special category
    -- is made but hangs nowhere, so each list keeps one entry per tab, in tab order, as categories.shownOnTab reads it
    if tab.Category then
        local parentCategoryId = tab.Category.Id
        if specialCategory.ParentCategoryType then
            local parentCategoryIds = specialCategoryIds[specialCategory.ParentCategoryType]
            if parentCategoryIds then
                parentCategoryId = parentCategoryIds[tab.Name] or parentCategoryId
            end
        end
        if specialCategory.Side == "TOP" then
            data.Categories[parentCategoryId]:InsertCategory(data.Categories[id], categoryOrder)
        else
            data.Categories[parentCategoryId]:AddCategory(data.Categories[id])
        end
    end
    tinsert(categoryTypeTable, data.Categories[id])
    if specialCategory.PostLoad then
        specialCategory.PostLoad(data.Categories[id], #categoryTypeTable)
    end
end

function specialCategories:Load()
    local categoryOrder = 0
    for _, specialCategory in next, specialCategoriesMatrix do
        specialCategories[specialCategory.CategoryType] = specialCategories[specialCategory.CategoryType] or {}
        wipe(specialCategories[specialCategory.CategoryType])
        specialCategoryIds[specialCategory.CategoryType] = specialCategoryIds[specialCategory.CategoryType] or {}
        wipe(specialCategoryIds[specialCategory.CategoryType])
        categoryOrder = categoryOrder + 1
        for _, tabName in next, addon.TabsOrder do
            AddCategory(data.GetNextFreeCategoryId(), specialCategory, specialCategories[specialCategory.CategoryType], addon.Tabs[tabName], categoryOrder)
        end
    end
end

function specialCategories.InjectDynamicOptions()
    for _, specialCategory in next, specialCategoriesMatrix do
        if not specialCategory.ParentCategoryType then
            for index, tabName in next, addon.TabsOrder do
                addon.Options.Layout.InjectDynamicAdjustableCategoryOptions(
                    specialCategory.CategoryType,
                    specialCategory.Text,
                    index,
                    tabName,
                    addon.Tabs[tabName].Text,
                    specialCategory.ShowByDefault or tabName == "Specials"
                )
            end
        end
    end
end

local function Fill(specialCategory)
    isFilling[specialCategory.CategoryType] = true
    specialCategory.LoadData()
end

-- Every list's tasks, in the matrix's order; the calendar's before the first list that asks for it. A list whose tasks
-- cannot be made costs only itself: the end of the load follows them. The batches go by a copy of the ids, since another
-- walk (Ignore unticked in the Data Manager) sorts them between two frames
function specialCategories.AddFillTasks(tasks)
    local isCalendarAdded, ids = false, {}
    for i, id in ipairs(data.AchievementIds) do
        ids[i] = id
    end
    for _, specialCategory in next, specialCategoriesMatrix do
        if specialCategory.NeedsCalendar and not isCalendarAdded then
            isCalendarAdded = true
            addon.EventData.AddReadTasks(tasks)
        end
        if specialCategory.AddFillTasks then
            xpcall(function() specialCategory.AddFillTasks(tasks, ids) end, CallErrorHandler)
        elseif specialCategory.LoadData then
            tinsert(tasks, { Fill, specialCategory })
        end
    end
end