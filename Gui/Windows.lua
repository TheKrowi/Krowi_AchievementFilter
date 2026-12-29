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
-- A window without a Summary says so with HidesSummary, and its lists leave out the categories that are one.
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

-- Where a tab starts; a window that does not list every category has its own
function windowMethods:GetFirstCategory(categories)
    return categories[1]
end

-- One asked for before the categories are loaded has none selected yet
function windowMethods:GetTab(name)
    local tab = self.Tabs[name]
    if not tab then
        tab = setmetatable({Name = name, Expanded = NewExpanded()}, tabMethods)
        local categories = tab:GetCategories()
        tab.SelectedCategory = categories and self:GetFirstCategory(categories)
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

-- What it needs before anything is read for it; nothing for most
function windowMethods:Prepare()
end

-- Whether it can show the category; today's shows every one
function windowMethods:Lists(_)
    return true
end

-- The frame the player sees, nil until it is made
function windowMethods:GetFrame()
    return self.Frame
end

function windowMethods:AddPart(name, frame)
    self[name] = frame
    frame.Window = self
end

-- [[ Showing something in the window ]] --

-- Opens the window on the category and returns the one it shows, which is the parent when the category is merged into it
function windowMethods:SelectCategory(category)
    self:GoToTab(category:GetTree()[1].TabName) -- draws both the category list and the achievement list

    -- Something the open window has not redrawn yet, such as an earn, can have changed the counts: made right before they and
    -- the merges are read, or the redraw in the list's ShowCategory changes them under us
    addon.Counts.Refresh(category:GetTopLevel())

    -- Get the merged category now we're sure it's loaded
    category = category:GetMergedCategory()

    -- Force showing the category if it would not be visible normally due to filters
    if category.NumOfAch == nil then
        category:GetAchievementNumbers()
    end
    -- Set anew by every selection, so one that stopped on an error leaves nothing shown for good
    self:ShowPath(category.NumOfAch == 0 and category:GetTree() or nil)

    self.CategoriesFrame:ShowCategory(category)

    -- Reset the forced show so when clicking away, the category will be hidden again
    self:ShowPath(nil)

    return category
end

function windowMethods:SelectAchievementWithCategory(achievement, category)
    self:SelectCategory(category)

    self.AchievementsFrame:ShowAchievement(achievement)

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
            if moreCategory:IsOnTab() and self:Lists(moreCategory) and moreCategory:GetTree()[1].TabName == addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.tabPriority.tab")].Name then
                category = moreCategory
            end
        end
    end

    if not category then -- a tracking achievement while those are not loaded, or one the addon has in no category
        return
    end

    local tabFilters = addon.Tabs[category:GetTree()[1].TabName].Filters
    achievement = filters.GetHighestAchievementWhenCollapseSeries(tabFilters, achievement)
    if filters.Validate(tabFilters, achievement, category.IgnoreFilters) < 0 then
        achievement.AlwaysVisible = true
    end

    self:SelectAchievementWithCategory(achievement, category)
end

-- Also before the window was opened once: making it sets the faction filters read below
function windowMethods:SelectAchievementFromId(id)
    self:Prepare()
    self:SelectAchievement(addon.Data.Achievements[id])
end

-- showSubFrames(window) shows the frames that belong to what the open tab has selected
-- goToTab(window, tabName) opens the window on that tab, or leaves it there
local all = {}
function windows.New(showSubFrames, goToTab)
    local window = setmetatable({Tabs = {}, ShowSubFrames = showSubFrames, GoToTab = goToTab}, windowMethods)
    tinsert(all, window)
    return window
end

-- The window in Blizzard's achievement frame. Its open tab and addon.Gui.SelectedTab,
-- the button of that tab, are set together by the tab buttons' factory only
windows.Today = windows.New(function()
    addon.Gui.SelectedTab:ShowSubFrames()
end, function(_, tabName)
    addon.Gui:ToggleAchievementFrame(addonName, tabName, nil, true)
end)

function windows.Today:Prepare()
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end
end

function windows.Today:GetFrame()
    return AchievementFrame
end

-- The window a frame or a row belongs to. One that belongs to none, such as a row of the calendar's list or of a popped
-- out achievement, asks today's
function windows.Of(frame)
    return frame and frame.Window or windows.Today
end

-- The window of the frame, or of what it stands on
local function FindWindow(frame)
    while frame do
        local window = frame.Window
        if type(window) == "table" and getmetatable(window) == windowMethods then
            return window
        end
        frame = frame.GetParent and frame:GetParent()
    end
end

-- The window to show something in: a click inside a window stays in it, everything else goes to the one the player chose
-- (Slots.lua, AchievementWindows). Today's for a category the other can't show. Both are optional
function windows.For(category, frame)
    local window = FindWindow(frame)
    if not window then
        local chosen = addon.Slots.AchievementWindows.FindChosen()
        window = chosen and chosen.GetWindow() or windows.Today
    end
    if category and not window:Lists(category) then
        return windows.Today
    end
    return window
end

-- The window a key acts on: the open one, the one in front when more are, and with none open the one the player chose
function windows.GetFront()
    local front, frontLevel
    for _, window in ipairs(all) do
        local frame = window:GetFrame()
        if frame and frame:IsShown() then
            local level = frame:GetFrameLevel() -- both are toplevel frames of one strata: a click or an opening raises it
            if not front or level > frontLevel then
                front, frontLevel = window, level
            end
        end
    end
    return front or windows.For()
end