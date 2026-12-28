local addonName, addon = ...

-- What an achievement window has open, one table per window (docs/work/2026-12-27-window-same-rules), so that two windows
-- can stand side by side. Not on the tab buttons, since a window need not have any, and never on a Blizzard frame. Not
-- saved: it lasts for the session.
--   window.Tab    what the open tab has selected, nil while none of the addon's tabs is open
--   window.Tabs   the same by tab name, for each tab the window asked for
--   window.ShownPath   the categories shown for the selection under way although the filters hide them, nil otherwise
-- What a tab has selected: SelectedCategory, SelectedAchievement, and Extend, how much higher the selected row is than a
-- collapsed one; and Expanded, the categories folded open in it (a set).
-- A frame of a window, and each row drawn in it, has its window as Window, and the window has its parts by name:
--   CategoriesFrame, AchievementsFrame, SummaryFrame, Objectives (the frame under the selected row), SearchBox, FilterButton
-- A part reaches another through their window, never by its global name (window-parts lint rule).
addon.Windows = {}
local windows = addon.Windows

local tabMethods = {}
tabMethods.__index = tabMethods

-- Nil while the categories are not loaded yet, so never kept
function tabMethods:GetCategories()
    return addon.Tabs[self.Name].Categories
end

-- Weak: a category that is removed, as from the Watch List, is not kept for having been open
local weakKeys = {__mode = "k"}

local function NewExpanded()
    return setmetatable({}, weakKeys)
end

-- A category is shown when its parent is folded open; one right below the tab always
function tabMethods:IsShown(category)
    return category.Parent.TabName ~= nil or self.Expanded[category.Parent] or false
end

function tabMethods:IsExpanded(category)
    return self.Expanded[category] or false
end

local function FoldFromLevel(expanded, level)
    for category in next, expanded do
        if category.Level >= level then
            expanded[category] = nil
        end
    end
end

-- One path is open at a time: opening a category folds those beside it, and everything below them and below itself
function tabMethods:Expand(category)
    FoldFromLevel(self.Expanded, category.Level)
    self.Expanded[category] = true
end

function tabMethods:Collapse(category)
    FoldFromLevel(self.Expanded, category.Level)
end

-- Folds open a category and everything above it, and nothing else
function tabMethods:ExpandPath(category)
    self.Expanded = NewExpanded()
    for _, pathCategory in next, category:GetTree() do
        self.Expanded[pathCategory] = true
    end
end

local windowMethods = {}
windowMethods.__index = windowMethods

-- A tab starts at its first category; one asked for before the categories are loaded has none selected yet
function windowMethods:GetTab(name)
    local tab = self.Tabs[name]
    if not tab then
        tab = setmetatable({Name = name, Expanded = NewExpanded()}, tabMethods)
        local categories = tab:GetCategories()
        tab.SelectedCategory = categories and categories[1]
        self.Tabs[name] = tab
    end
    return tab
end

-- name: nil when the window goes to a tab that is not the addon's
function windowMethods:OpenTab(name)
    self.Tab = name and self:GetTab(name) or nil
end

-- path: a list of categories, or nil once the selection is made, so that the next redraw hides them again
function windowMethods:ShowPath(path)
    self.ShownPath = nil
    if path then
        self.ShownPath = {}
        for _, category in next, path do
            self.ShownPath[category] = true
        end
    end
end

-- Shown whatever the filters say: by the player's setting, for a special category, or for the selection under way
function windowMethods:IsAlwaysVisible(category)
    return category.AlwaysVisible or self.ShownPath ~= nil and self.ShownPath[category]
end

function windowMethods:AddPart(name, frame)
    self[name] = frame
    frame.Window = self
end

-- [[ Showing something in the window ]] --

local function ShowCategory(self, category)
    local categoriesFrame = self.CategoriesFrame
    categoriesFrame:ExpandToCategory(category)
    categoriesFrame:Update()

    local scrollBox = categoriesFrame.ScrollBox
    local dataProvider = scrollBox:GetDataProvider()
    if not dataProvider then
        return
    end

    scrollBox:ScrollToElementData(category, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)

    categoriesFrame:ShowSubFrame(category)
end

-- Opens the window on the category and returns the one it shows, which is the parent when the category is merged into it
function windowMethods:SelectCategory(category)
    self:GoToTab(category:GetTree()[1].TabName) -- draws both the category list and the achievement list

    -- Something the open window has not redrawn yet, such as an earn, can have changed the counts: made right before they and
    -- the merges are read, or the redraw in ShowCategory changes them under us
    addon.Counts.Refresh(category:GetTopLevel())

    -- Get the merged category now we're sure it's loaded
    category = category:GetMergedCategory()

    -- Force showing the category if it would not be visible normally due to filters
    if category.NumOfAch == nil then
        category:GetAchievementNumbers()
    end
    -- Set anew by every selection, so one that stopped on an error leaves nothing shown for good
    self:ShowPath(category.NumOfAch == 0 and category:GetTree() or nil)

    ShowCategory(self, category)

    -- Reset the forced show so when clicking away, the category will be hidden again
    self:ShowPath(nil)

    return category
end

local function ShowAchievement(self, achievement)
    local achievementsFrame = self.AchievementsFrame
    local scrollBox = achievementsFrame.ScrollBox
    local dataProvider = scrollBox:GetDataProvider()
    if not dataProvider then
        return
    end

    achievementsFrame:ForceUpdate()
    scrollBox:ScrollToElementData(achievement, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
    achievementsFrame.SelectionBehavior:SelectElementData(achievement)
    achievementsFrame:ScrollToNearest(achievement)
end

function windowMethods:SelectAchievementWithCategory(achievement, category)
    self:SelectCategory(category)

    ShowAchievement(self, achievement)

    achievement.AlwaysVisible = nil
end

-- In the achievement's own category, or the one the player's tab priority gives
function windowMethods:SelectAchievement(achievement)
    if not achievement then
        addon.Diagnostics.Debug("No achievement provided")
        return
    end

    if achievement.Category and not achievement.Category:IsOnTab() then
        if not addon.LoadState.AreSpecialCategoriesLoaded() then -- after the load: its tab's step failed, and there is nothing to show
            addon.LoadState.StillLoading(addon.L["Still loading try again"])
        end
        return
    end

    local filters = addon.Filters

    -- Get category
    local category
    if filters and addon.Settings.GetObject("filters").MergeSmallCategories then
        if achievement.Category then
            addon.Counts.Refresh(achievement.Category:GetTopLevel()) -- a change since that tab was drawn can have undone the merge
        end
        category = achievement:GetMergedCategory() -- This way we get the parent category
    else
        category = achievement.Category
    end

    if addon.Settings.Get("window.tabPriority.enabled") and achievement.MoreCategories then
        for _, moreCategory in next, achievement.MoreCategories do
            if moreCategory:IsOnTab() and moreCategory:GetTree()[1].TabName == addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.tabPriority.tab")].Name then
                category = moreCategory
            end
        end
    end

    if not category and achievement.IsTracking then
        return
    end

    local tabFilters = addon.Tabs[category:GetTree()[1].TabName].Filters
    achievement = filters.GetHighestAchievementWhenCollapseSeries(tabFilters, achievement)
    if filters.Validate(tabFilters, achievement, category.IgnoreFilters) < 0 then
        achievement.AlwaysVisible = true
    end

    self:SelectAchievementWithCategory(achievement, category)
end

-- Also before the achievement window was opened once: loading Blizzard's part of it sets the faction filters read below
function windowMethods:SelectAchievementFromId(id)
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end

    self:SelectAchievement(addon.Data.Achievements[id])
end

-- showSubFrames(window) shows the frames that belong to what the open tab has selected
-- goToTab(window, tabName) opens the window on that tab, or leaves it there
function windows.New(showSubFrames, goToTab)
    return setmetatable({Tabs = {}, ShowSubFrames = showSubFrames, GoToTab = goToTab}, windowMethods)
end

-- The window in Blizzard's achievement frame: the one the public functions mean. Its open tab and addon.Gui.SelectedTab,
-- the button of that tab, are set together by the tab buttons' factory only
windows.Today = windows.New(function()
    addon.Gui.SelectedTab:ShowSubFrames()
end, function(_, tabName)
    KrowiAF_ToggleAchievementFrame(addonName, tabName, nil, true)
end)

-- The window a frame or a row belongs to. One that belongs to none, such as a row of the calendar's list or of a popped
-- out achievement, asks today's
function windows.Of(frame)
    return frame.Window or windows.Today
end