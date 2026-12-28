local addonName, addon = ...
local modernWindow = addon.ModernWindow
local L = addon.L

-- A button in each window opens the other on the same category and achievement, and leaves its own open. Going to today's
-- window loads Blizzard's achievement window, as opening it any other way does.

local tabName = "Expansions"
local icon = "Interface\\Icons\\Achievement_Dungeon_Heroic_GloryoftheRaider"

-- Shows in the window what the tab has selected; with no achievement selected there, none is here
local function ShowSame(window, tab)
    local achievement = tab.SelectedAchievement
    if achievement then
        achievement.AlwaysVisible = true -- this very one, also when the filters hide it or show a later one of its series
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

-- What today's window shows; where the modern one last was when it does not have that
local function GoToModern()
    local tab = addon.Windows.Today.Tab
    if tab and tab.Name == tabName and tab.SelectedCategory and IsListed(tab.SelectedCategory) then
        modernWindow.Open() -- first: it makes the window
        ShowSame(modernWindow.Window, tab)
    else
        modernWindow.Open()
    end
end

local function GoToTodays()
    local tab = modernWindow.Window.Tab
    if tab.SelectedCategory then
        ShowSame(addon.Windows.Today, tab)
    else
        KrowiAF_ToggleAchievementFrame(addonName, tabName, nil, true)
    end
    AchievementFrame:Raise()
end

-- [[ The buttons ]] --

local function OnLeave(self)
    if GameTooltip:IsOwned(self) then -- hiding another's from addon code can taint it (Timeline/Button.lua)
        GameTooltip:Hide()
    end
end

local function NewButton(parent, title, description, onClick)
    local button = addon.Gui.HeaderButtons.NewRound(parent, icon)
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(description, 1, 1, 1, true)
        GameTooltip:Show()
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