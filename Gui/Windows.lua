local _, addon = ...

-- What an achievement window has open, one table per window (docs/work/2026-12-27-window-same-rules), so that two windows
-- can stand side by side. Not on the tab buttons, since a window need not have any, and never on a Blizzard frame. Not
-- saved: it lasts for the session.
--   window.Tab    what the open tab has selected, nil while none of the addon's tabs is open
--   window.Tabs   the same by tab name, for each tab the window asked for
-- What a tab has selected: SelectedCategory, SelectedAchievement, and Extend, how much higher the selected row is than a
-- collapsed one. A frame of a window, and each row drawn in it, has its window as Window.
addon.Windows = {}
local windows = addon.Windows

local tabMethods = {}
tabMethods.__index = tabMethods

-- Nil while the categories are not loaded yet, so never kept
function tabMethods:GetCategories()
    return addon.Tabs[self.Name].Categories
end

local windowMethods = {}
windowMethods.__index = windowMethods

-- A tab starts at its first category; one asked for before the categories are loaded has none selected yet
function windowMethods:GetTab(name)
    local tab = self.Tabs[name]
    if not tab then
        tab = setmetatable({Name = name}, tabMethods)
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