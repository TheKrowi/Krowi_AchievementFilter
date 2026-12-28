local _, addon = ...

-- What an achievement window lists, without a frame: the categories of its open tab, and the achievements of a category in
-- their order (docs/work/2026-12-28-modern-window). Every window asks here and draws the answer its own way.
addon.Gui.ListContents = {}
local listContents = addon.Gui.ListContents

local function AddCategories(window, listed, category, getAchNums)
    if window.HidesSummary and category.IsSummary then -- nor anything below it
        return
    end
    local alwaysVisible = window:IsAlwaysVisible(category)
    if window.Tab:IsShown(category) or alwaysVisible or category.HasFlexibleData then -- If already visible, keep visible
        if category.Parent.TabName ~= nil then -- a top-level category, counted with everything below it
            if getAchNums then
                category:GetAchievementNumbers()
            else
                addon.Counts.Refresh(category)
            end
        end
        if category.NumOfAch > 0 or alwaysVisible then
            tinsert(listed, category)
        end
    end

    local children = category.Children
    if children then
        for _, child in next, children do
            AddCategories(window, listed, child, getAchNums)
        end
    end
end

-- The categories of the window's open tab, from top to bottom; nil while they are not loaded yet, or failed to load.
-- Counts what is not right any more (Data/Counts.lua); getAchNums: all of the tab, right or not
function listContents.GetCategories(window, getAchNums)
    local categories = window.Tab:GetCategories()
    if not categories then
        return nil
    end

    addon.Data.GetCurrentZoneAchievements()

    local listed = {}
    for _, category in next, categories do
        AddCategories(window, listed, category, getAchNums)
    end
    return listed
end

local function Validate(category, achievements, displayAchievements, defaultOrder)
    if not achievements then
        return
    end
    local filters = addon.Filters
    local current, ignoreFilters = filters:GetFilters(category), category.IgnoreFilters -- the same for every row of the list
    for _, achievement in next, achievements do
        if filters.Validate(current, achievement, ignoreFilters) > 0 then -- Greater than 0 means it can be shown
            tinsert(displayAchievements, achievement)
        end
        defaultOrder[achievement] = #displayAchievements
    end
end

-- category: the one the list shows, whose filters the achievements meet, also those of a category merged into it
local function GetFilteredAchievements(category, achievements)
    local displayAchievements = {}
    local defaultOrder = {}

    Validate(category, achievements, displayAchievements, defaultOrder)

    if #displayAchievements == 0 then
        return displayAchievements
    end

    return addon.Filters:Sort(displayAchievements, defaultOrder, category)
end

-- The category's achievements as groups, {Name, Achievements}: its own first, without a name and possibly empty, then each
-- category merged into it that has any, all sorted within their group. The merged ones meet the filters as the category's
-- own do, as its counts take them (Data/Counts.lua)
function listContents.GetGroups(category)
    addon.Counts.Refresh(category:GetTopLevel()) -- the count merges the small categories into this one
    local groups = {{Achievements = GetFilteredAchievements(category, category.Achievements)}}
    for _, merged in next, category.MergedCategories or {} do
        local achievements = GetFilteredAchievements(category, merged.Achievements)
        if #achievements > 0 then
            tinsert(groups, {Name = merged.Name, Achievements = achievements})
        end
    end
    return groups
end