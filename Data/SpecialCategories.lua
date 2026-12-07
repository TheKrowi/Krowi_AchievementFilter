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
            if characterSpecific then
                if playerId and watch[playerId] then
                    addon.WatchAchievement(achievement, false)
                end
            elseif watch.AccountWide then
                addon.WatchAchievement(achievement, false)
            end
        else -- This is to clean up achievements that are no longer in the dataset
            savedAchievements.DropWatched(achievementId)
        end
    end
end

function specialCategories.ReloadWatchedAchievements()
    if not addon.LoadState.AreSpecialCategoriesLoaded() then -- the login load's first seconds (docs/work/2026-12-04-early-login-reads)
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end
    addon.ResetWatchListCategories()
    if addon.Gui.SelectedTab ~= nil then -- If nil, not yet loaded
        KrowiAF_CategoriesFrame:Update(true)
        KrowiAF_AchievementsFrame:ForceUpdate()
    end

    specialCategories.LoadWatchedAchievements()

    if AchievementFrame and AchievementFrame:IsShown() then
        addon.Gui:RefreshViewAfterPlayerLogin()
    end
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

-- listed: achievements already in Time Limited, which every tab's category holds alike
local function AddTimeLimitedAchievements(listed)
    for i = #data.AchievementIds, 1, -1 do
        local achievement = data.Achievements[data.AchievementIds[i]]
        if achievement and not (listed and listed[achievement]) then
            local state = data.TemporaryObtainable:GetObtainableState(achievement)
            if state == "Current" then
                for _, category in next, specialCategories.TimeLimited do
                    category:AddAchievement(achievement)
                end
            end
        end
    end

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
    AddTimeLimitedAchievements(listed)
    for _, category in next, specialCategories.TimeLimited do
        category:MarkCountsDirty()
    end
    if AchievementFrame then -- the window's frames exist; a hidden window updates on its next show
        addon.Gui:RefreshView()
    end
end

-- Filled once, at the end of the login load, with the achievements obtainable now
function specialCategories.LoadTimeLimitedAchievements()
    AddTimeLimitedAchievements()
    if addon.EventData.IsCalendarEventsCacheBuilt() then
        return
    end
    addon.EventData.ContinueOnCalendarEventsCacheBuilt(function()
        C_Timer.After(0, AddLateTimeLimitedAchievements) -- the build can come from inside a row draw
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
        LoadData = function()
            specialCategories.LoadTrackingAchievements()
            addon.Diagnostics.Trace("Tracking achievements loaded")
        end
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
        LoadData = function()
            local version = (GetBuildInfo())
            local major, minor, patch = string.match(version, "(%d+)%.(%d+)%.?(%d*)")
            patch = patch ~= nil and patch ~= "" and patch or 0
            local currentBuildId = KrowiAF.GetBuildVersionId(tonumber(major), tonumber(minor), tonumber(patch))

            for i = #data.AchievementIds, 1, -1 do
                local achievement = data.Achievements[data.AchievementIds[i]]
                if achievement and achievement.BuildVersion and achievement.BuildVersion.Id == currentBuildId then
                    for _, category in next, specialCategories.RecentlyAdded do
                        category:AddAchievement(achievement)
                    end
                end
            end

            for _, category in next, specialCategories.RecentlyAdded do
                category:GetAchievementNumbers()
            end
        end,
        ParentCategoryType = "Summary",
    },
    -- here
    {
        CategoryType = "TimeLimited",
        Text = addon.L["Time Limited"],
        LoadData = function()
            specialCategories.LoadTimeLimitedAchievements()
        end,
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

function specialCategories.LoadData()
    for _, specialCategory in next, specialCategoriesMatrix do
        if specialCategory.LoadData then
            specialCategory.LoadData()
        end
    end
end