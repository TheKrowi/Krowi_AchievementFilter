local _, addon = ...

-- Watch, unwatch, exclude and include in the login load's first seconds, until the cache is built and the special
-- categories are filled (docs/work/2026-12-04-early-login-reads; update is false for the filling itself): the choice is saved first, the end of the load builds the Watch List and
-- Excluded from what is saved, and a chat line tells the player so (Krowi's decisions 2 and 3). True when it said so
local function SavedForLater(categoryType, listName, update)
    if addon.LoadState.AreSpecialCategoriesLoaded() and (update == false or addon.LoadState.IsCacheBuilt()) then
        return false
    end
    addon.SpecialCategories.MarkChangedInLoad(categoryType)
    addon.LoadState.StillLoading(addon.L["Still loading change shows in {list}"], { list = listName })
    return true
end

-- Mirrors sourceCategory's chain (tab category down to the achievement's own category) under the special
-- category and returns the leaf, reusing nodes of the same name that are already there
local function AddCategoriesTree(category, sourceCategory, extraFunc)
    local categories = sourceCategory:GetTree()
    for _, cat in next, categories do
        local alreadyAdded
        if category.Children then
            for _, child in next, category.Children do
                if child.Name == cat.Name then
                    alreadyAdded = true
                    category = child
                end
            end
        end
        if alreadyAdded == nil then
            -- Mirror nodes get a fresh id from the shared counter; an offset on the source id overlapped the
            -- auto-generated and Blizzard category ranges and was reused for every tab and every special tree
            local newId = addon.Data.GetNextFreeCategoryId()
            local newCategory = addon.Objects.Category:New(newId, cat.Name)
            addon.Data.Categories[newId] = newCategory
            extraFunc(newCategory)
            category = category:AddCategory(newCategory)
        end
        alreadyAdded = nil
    end
    return category
end

local function AddWatchListCategoriesTree(watchListCategory, achievement)
    if not addon.Settings.Get("categories.watchList.showSubCategories") or achievement.Category == nil then
        return watchListCategory
    end
    return AddCategoriesTree(watchListCategory, achievement.Category, function(newCategory)
        newCategory.IsWatchList = true
    end)
end

-- category: the achievement's data category, or nil for an uncategorized tracking achievement. Passed in
-- rather than read from the achievement because AddAchievement on the first root makes that root the
-- Category of an uncategorized one, and the next root would then mirror the first root's chain under itself
local function AddTrackingAchievementsCategoriesTree(trackingAchievementsCategory, category)
    if not addon.Settings.Get("categories.trackingAchievements.showSubCategories") or category == nil then
        return trackingAchievementsCategory
    end
    return AddCategoriesTree(trackingAchievementsCategory, category, function(newCategory)
        newCategory.IsTracking = true
    end)
end

local function AddExcludedCategoriesTree(excludedCategory, achievement)
    if not addon.Settings.Get("categories.excluded.showSubCategories") or achievement.Category == nil then
        return excludedCategory
    end
    return AddCategoriesTree(excludedCategory, achievement.Category, function(newCategory)
        newCategory.Excluded = true
    end)
end

local function ClearTree(categories)
    for i = #categories, 1, -1 do
        if categories[i].Achievements == nil or #categories[i].Achievements == 0 then -- No more achievements
            if categories[i].Children == nil or #categories[i].Children == 0 then -- And no more children
                if categories[i].Parent.TabName == nil then -- Do not remove the special category
                    categories[i].Parent:RemoveCategory(categories[i])
                end
            end
        end
    end
end

-- The Watch List and Excluded trees are rebuilt from the saved variables when a layout option changes. A rebuild
-- drops the roots' achievements and mirrored sub-categories, so the lists each achievement keeps of the mirror
-- nodes it was added to are dropped with them; a later unwatch or include would otherwise walk an orphaned tree
local function ClearAchievementCategoryLists(category, listName)
    if category.Achievements then
        for _, achievement in next, category.Achievements do
            achievement[listName] = nil
        end
    end
    if category.Children then
        for _, child in next, category.Children do
            ClearAchievementCategoryLists(child, listName)
        end
    end
end

local function ResetCategories(categories, listName)
    for i = 1, #categories do
        ClearAchievementCategoryLists(categories[i], listName)
        categories[i].Achievements = nil
        categories[i].Children = nil
        categories[i]:MarkCountsDirty()
    end
end

function addon.ResetWatchListCategories()
    ResetCategories(addon.SpecialCategories.WatchList, "WatchListCategories")
end

function addon.ResetExcludedCategories()
    ResetCategories(addon.SpecialCategories.Excluded, "ExcludedCategories")
end

-- Tracking achievements are added with the plain AddAchievement, which registers the node as the achievement's
-- Category or in its MoreCategories, so a rebuild unlinks those before the roots are dropped
local function UnlinkTrackingCategories(category)
    if category.Achievements then
        for _, achievement in next, category.Achievements do
            if achievement.Category == category then
                achievement.Category = nil
            elseif achievement.MoreCategories then
                for i = #achievement.MoreCategories, 1, -1 do
                    if achievement.MoreCategories[i] == category then
                        tremove(achievement.MoreCategories, i)
                    end
                end
            end
        end
    end
    if category.Children then
        for _, child in next, category.Children do
            UnlinkTrackingCategories(child)
        end
    end
end

function addon.ResetTrackingAchievementsCategories()
    local categories = addon.SpecialCategories.TrackingAchievements
    for i = 1, #categories do
        UnlinkTrackingCategories(categories[i])
        categories[i].Achievements = nil
        categories[i].Children = nil
        categories[i]:MarkCountsDirty()
    end
end

-- Filled before and now without an achievement and a sub category: with Show Sub Categories on, an achievement can sit
-- directly under the list (one in no category) beside the sub categories of the others
local function IsEmptied(category)
    local achievements, children = category.Achievements, category.Children
    return (achievements or children) and #(achievements or {}) == 0 and #(children or {}) == 0
end

function addon.ClearWatchAchievement(achievement, update)
    achievement:ClearWatch()
    if SavedForLater("WatchList", addon.L["Watch List"], update) then
        return
    end
    local numWatchListCategories = achievement.WatchListCategories and #achievement.WatchListCategories or 0
    for i = 1, numWatchListCategories do
        achievement.WatchListCategories[i]:RemoveWatchedAchievement(achievement)
    end
    if addon.Settings.Get("categories.watchList.showSubCategories") then
        for i = 1, numWatchListCategories do
            ClearTree(achievement.WatchListCategories[i]:GetTree())
        end
    end
    achievement.WatchListCategories = nil
    if update ~= false then
        addon.Changes.Fire("Lists") -- the lists above are marked; a watch counts nowhere else
    end
    for i = 1, #addon.SpecialCategories.WatchList do
        if IsEmptied(addon.SpecialCategories.WatchList[i]) then
            addon.SpecialCategories.WatchList[i].Achievements = nil
        end
    end
end

function addon.WatchAchievement(achievement, update)
    achievement:Watch()
    if SavedForLater("WatchList", addon.L["Watch List"], update) then
        return
    end
    for i = 1, #addon.SpecialCategories.WatchList do
        if addon.Settings.GetEntry("categories.shownOnTab", "WatchList", i) then
            local watchListCategory = AddWatchListCategoriesTree(addon.SpecialCategories.WatchList[i], achievement)
            watchListCategory:AddWatchedAchievement(achievement)
        end
	end
    if update ~= false then
        local scrollBox = KrowiAF_AchievementsFrame and KrowiAF_AchievementsFrame.ScrollBox -- none before the window opens; a chat link's menu watches too
        local scrollPercentage = scrollBox and scrollBox:GetScrollPercentage()
        addon.Changes.Fire("Lists") -- the lists above are marked; a watch counts nowhere else
        if scrollBox then
            scrollBox:SetScrollPercentage(scrollPercentage)
        end
    end
end

function addon.AddToTrackingAchievementsCategories(achievement)
    local category = achievement.Category -- before the first root's AddAchievement can claim it, see AddTrackingAchievementsCategoriesTree
    for i = 1, #addon.SpecialCategories.TrackingAchievements do
        if addon.Settings.GetEntry("categories.shownOnTab", "TrackingAchievements", i) then
            local trackingAchievementsCategory = AddTrackingAchievementsCategoriesTree(addon.SpecialCategories.TrackingAchievements[i], category)
            trackingAchievementsCategory:AddAchievement(achievement)
            trackingAchievementsCategory:MarkCountsDirty()
        end
    end
end

function addon.AddToUncategorizedAchievementsCategories(achievement)
    for i = 1, #addon.SpecialCategories.Uncategorized do
        if addon.Settings.GetEntry("categories.shownOnTab", "Uncategorized", i) then
            local category = addon.SpecialCategories.Uncategorized[i]
            category:AddAchievement(achievement)
            category:MarkCountsDirty()
        end
    end
end

function addon.IncludeAchievement(achievement, update)
    achievement:Include()
    if SavedForLater("Excluded", addon.L["Excluded"], update) then
        return
    end
    local numExcludedCategories = achievement.ExcludedCategories and #achievement.ExcludedCategories or 0
    for i = 1, numExcludedCategories do
        achievement.ExcludedCategories[i]:RemoveExcludedAchievement(achievement)
    end
    if addon.Settings.Get("categories.excluded.showSubCategories") then
        for i = 1, numExcludedCategories do
            ClearTree(achievement.ExcludedCategories[i]:GetTree())
        end
    end
    achievement.ExcludedCategories = nil
    if update ~= false then
        addon.MarkAchievementChanged(achievement)
        addon.Changes.Fire("Lists")
    end
    for i = 1, #addon.SpecialCategories.Excluded do
        if IsEmptied(addon.SpecialCategories.Excluded[i]) then
            addon.SpecialCategories.Excluded[i].Achievements = nil
        end
    end
    addon.SavedVariables.SavedData.ClearExcluded(true) -- only the empty table
end

function addon.ExcludeAchievement(achievement, update)
    achievement:Exclude()
    if SavedForLater("Excluded", addon.L["Excluded"], update) then
        return
    end
    if addon.Settings.Get("categories.excluded.show") then
        for i = 1, #addon.SpecialCategories.Excluded do
            if addon.Settings.GetEntry("categories.shownOnTab", "Excluded", i) then
                local excludedCategory = AddExcludedCategoriesTree(addon.SpecialCategories.Excluded[i], achievement)
                excludedCategory:AddExcludedAchievement(achievement)
            end
        end
    end
    if update ~= false then
        addon.MarkAchievementChanged(achievement)
        addon.Changes.Fire("Lists")
    end
end