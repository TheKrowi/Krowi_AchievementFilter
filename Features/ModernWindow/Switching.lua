local addonName, addon = ...
local modernWindow = addon.ModernWindow
local L = addon.L

-- A button in each window opens the other on the same tab, category and achievement, and leaves its own open. Going to today's
-- window loads Blizzard's achievement window, as opening it any other way does.

local icon = "Interface\\Icons\\Achievement_Dungeon_Heroic_GloryoftheRaider"

-- Shows in the window what the tab has selected; with no achievement selected there, none is here
local function ShowSame(window, tab)
    local achievement = tab.SelectedAchievement
    if achievement then
        modernWindow.LetThrough(achievement, tab.SelectedCategory) -- this very one, also when the filters hide it or show a later one of its series
        window:SelectAchievementWithCategory(achievement, tab.SelectedCategory)
    else
        window:SelectCategory(tab.SelectedCategory)
    end
end

-- Whether the modern window lists it: not a Summary, nor anything below one
local function IsListed(category)
    for _, pathCategory in ipairs(category:GetTree()) do
        if pathCategory.IsSummary then
            return false
        end
    end
    return true
end

-- The name of the one of Blizzard's tabs today's window has open, when the modern window has it too
local function GetTodaysGameTab()
    for name, gameTab in next, modernWindow.GameTabs do
        local button = addon.Gui.Tabs[gameTab.AddonName][name]
        if button and button:GetID() == AchievementFrame.selectedTab then
            return name
        end
    end
end

-- What today's window shows; where the modern one last was when it does not have that
local function GoToModern()
    local tab = addon.Windows.Today.Tab
    local gameTab = not tab and GetTodaysGameTab()
    if gameTab then
        modernWindow.Open(gameTab)
        return
    end
    if tab and tab.SelectedCategory and IsListed(tab.SelectedCategory) then
        modernWindow.Open(tab.Name) -- first: it makes the window
        ShowSame(modernWindow.Window, tab)
    else
        modernWindow.Open(tab and not tab.SelectedCategory and tab.Name or nil) -- the same tab when it has nothing selected there
    end
end

local function GoToTodays()
    modernWindow.EndSearch()
    local gameTab, tab = modernWindow.GameTab, modernWindow.Window.Tab
    if gameTab then
        KrowiAF_ToggleAchievementFrame(gameTab.AddonName, gameTab.Name, nil, true)
    elseif tab.SelectedCategory then
        ShowSame(addon.Windows.Today, tab)
    else
        KrowiAF_ToggleAchievementFrame(addonName, tab.Name, nil, true)
    end
    AchievementFrame:Raise()
end

-- [[ The buttons ]] --

-- The addon's own tooltip: taking over Blizzard's from addon code can taint it (WoWUIBugs #811)
local function OnLeave()
    Krowi_Tooltip:Hide()
end

local function NewButton(parent, title, description, onClick)
    local button = addon.Gui.HeaderButtons.NewRound(parent, icon)
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self)
        Krowi_Tooltip:SetOwner(self, "ANCHOR_RIGHT")
        Krowi_Tooltip:SetText(title, 1, 0.82, 0)
        Krowi_Tooltip:AddLine(description, 1, 1, 1, true)
        Krowi_Tooltip:Show()
    end)
    button:SetScript("OnLeave", OnLeave)
    return button
end

-- In today's window, one of its row of header buttons (Slots.lua, HeaderButtons)
function modernWindow.LoadHeaderButton(header)
    modernWindow.HeaderButton = NewButton(header, L["Modern Window"], L["Switch To Modern Window Desc"], GoToModern)
    return modernWindow.HeaderButton
end

function modernWindow.MakeSwitchButton(frame)
    frame.SwitchButton = NewButton(frame, L["Achievements"], L["Switch To Achievement Window Desc"], GoToTodays)
    frame.SwitchButton:SetPoint("TOPRIGHT", -8, -21)
end