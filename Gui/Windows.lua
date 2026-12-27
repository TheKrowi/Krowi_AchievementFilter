local _, addon = ...

-- What an achievement window has open, one table per window (docs/work/2026-12-27-window-same-rules), so that two windows
-- can stand side by side. Not on the tab buttons, since a window need not have any, and never on a Blizzard frame. Not
-- saved: it lasts for the session.
--   window.Tab    what the open tab has selected, nil while none of the addon's tabs is open
--   window.Tabs   the same by tab name, for each tab the window asked for
--   window.ShownPath   the categories shown for the selection under way although the filters hide them, nil otherwise
-- What a tab has selected: SelectedCategory, SelectedAchievement, and Extend, how much higher the selected row is than a
-- collapsed one; and Expanded, the categories folded open in it (a set). A frame of a window, and each row drawn in it, has its window as Window.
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

-- showSubFrames(window) shows the frames that belong to what the open tab has selected
function windows.New(showSubFrames)
    return setmetatable({Tabs = {}, ShowSubFrames = showSubFrames}, windowMethods)
end

-- The window in Blizzard's achievement frame: the one the public functions mean. Its open tab and addon.Gui.SelectedTab,
-- the button of that tab, are set together by the tab buttons' factory only
windows.Today = windows.New(function()
    addon.Gui.SelectedTab:ShowSubFrames()
end)

-- The window a frame or a row belongs to. One that belongs to none, such as a row of the Summary's or the calendar's list
-- or of a popped out achievement, asks today's
function windows.Of(frame)
    return frame.Window or windows.Today
end