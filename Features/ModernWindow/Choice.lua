local _, addon = ...
local modernWindow = addon.ModernWindow
local L = addon.L

-- Which of the two windows the ways to open go to (Slots.lua, AchievementWindows): the player's choice, read each time, so
-- it acts at once

local key = "modernWindow.opens"
local windowEnum = modernWindow.Enum.Window

local function IsChosen()
    return addon.Settings.Get(key) == windowEnum.Modern
end

-- Without names where it was last, which it always has
local function HasTab(tabAddonName, tabName)
    if not tabName then
        return true
    end
    local gameTab = modernWindow.GameTabs[tabName]
    if gameTab and gameTab.AddonName == tabAddonName then
        return not gameTab.IsAvailable or gameTab.IsAvailable()
    end
    local tab = addon.Tabs[tabName]
    return tab ~= nil and tab.AddonName == tabAddonName
end

-- The open tab's first category without a search; of a tab of the game's only the search
local function ResetView()
    modernWindow.EndSearch()
    if modernWindow.GameTab then
        return
    end
    local window = modernWindow.Window
    window.Tab.SelectedCategory = nil
    window.CategoriesFrame:Update() -- selects the first it lists, which the filters and the player's options decide
    if window.Tab.SelectedCategory then
        window:SelectCategory(window.Tab.SelectedCategory)
    end
end

local function IsOpen(tabName)
    return modernWindow.IsShown() and modernWindow.GetOpenTabName() == tabName
end

-- The player's two settings about opening do here what they do for today's window (gui:ToggleAchievementFrame)
local function Toggle(tabName, resetView, forceOpen)
    local resets = addon.Settings.Get("window.resetViewOnOpen")
    local keepsView = not resets and addon.Settings.Get("window.toggleWindow")
    local openName = modernWindow.GetOpenTabName()
    local isAsked = resetView or forceOpen
    if modernWindow.IsShown() and (keepsView or not tabName or tabName == openName) and not isAsked then
        modernWindow.Close()
        return
    end
    modernWindow.Open((not openName or not keepsView or isAsked) and tabName or nil)
    if resets or resetView then
        ResetView()
    end
end

-- [[ The other one, by a click on the minimap icon ]] --

local function ToggleOther()
    if IsChosen() then
        local tab = addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.microButtonTab")]
        addon.Gui:ToggleAchievementFrame(tab.AddonName, tab.Name)
    else
        Toggle()
    end
end

local function GetOtherLabel()
    return IsChosen() and L["Icon Ctrl Left click Classic"] or L["Icon Ctrl Left click"]
end

function modernWindow.LoadChoice()
    addon.Slots.AchievementWindows.Add({Order = 10, IsChosen = IsChosen, GetWindow = modernWindow.GetWindow, HasTab = HasTab, IsOpen = IsOpen, Toggle = Toggle})
    addon.Slots.IconClicks.Add({Order = 20, Modifier = "Ctrl", GetLabel = GetOtherLabel, Run = ToggleOther})
end