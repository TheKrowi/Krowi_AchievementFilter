local _, addon = ...

-- What a tab of the achievement window has selected and folded open, for the suites and the offline tools: the only file that knows where
-- it is kept. On this build that is the state of today's window (Gui/Windows.lua); on a build before
-- docs/work/2026-12-27-window-same-rules, step 2, it is the tab button. The offline tools run on both, to compare them. The
-- fields are the same on either: SelectedCategory, SelectedAchievement, Extend. What is folded open is in the state since
-- step 3, before it on the category.
addon.Tests.Selection = {}
local selection = addon.Tests.Selection

-- rawget: the headless data load answers every name the addon lacks with a stand-in
local function HasWindows()
    return rawget(addon, "Windows") ~= nil
end

-- The table with the selection of a tab, or without a name that of the open tab: nil when none of the addon's tabs is open
function selection.Tab(tabName)
    if not HasWindows() then
        return not tabName and addon.Gui.SelectedTab or tabName and addon.Tabs[tabName].Button or nil
    end
    local today = addon.Windows.Today
    if tabName then
        return today:GetTab(tabName)
    end
    return today.Tab
end

-- Makes a tab the open one without drawing anything: its name, a stand-in with the fields a scenario needs, or nil for
-- none. Returns the function that puts back what was open
function selection.SetOpen(tab)
    local gui, today = addon.Gui, HasWindows() and addon.Windows.Today
    local button, state = gui.SelectedTab, today and today.Tab
    if type(tab) == "string" then
        gui.SelectedTab = addon.Tabs[tab].Button
        if today then
            today.Tab = today:GetTab(tab)
        end
    else
        gui.SelectedTab = tab
        if today then
            today.Tab = tab
        end
    end
    return function()
        gui.SelectedTab = button
        if today then
            today.Tab = state
        end
    end
end

-- Runs call() with that tab open and puts back what was open, also when it raises
function selection.With(tab, call)
    local putBack = selection.SetOpen(tab)
    local ok, result = pcall(call)
    putBack()
    if not ok then
        error(result, 0)
    end
    return result
end

-- Whether a category is folded open in the open tab, and whether it is shown there because its parent is
function selection.IsExpanded(category)
    local tab = selection.Tab()
    if tab.Expanded then
        return tab.Expanded[category] or false
    end
    return category.NotCollapsed and true or false
end

function selection.IsShown(category)
    local tab = selection.Tab()
    if tab.Expanded then
        return category.Parent.TabName ~= nil or tab.Expanded[category.Parent] or false
    end
    return category.NotHidden and true or false
end

-- Shows the categories of a path although the filters hide them, as KrowiAF_SelectCategory does. Returns the function that
-- takes it back
function selection.ShowPath(path)
    local today = HasWindows() and addon.Windows.Today
    if today and today.ShowPath then
        today:ShowPath(path)
        return function()
            today:ShowPath(nil)
        end
    end
    local marks = {}
    for i, category in ipairs(path) do
        marks[i] = category.AlwaysVisible
        category.AlwaysVisible = true
    end
    return function()
        for i, category in ipairs(path) do
            category.AlwaysVisible = marks[i]
        end
    end
end