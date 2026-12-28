local _, addon = ...
addon.Gui.FilterButton = {}
local filterButton = addon.Gui.FilterButton

local function CreateModern()
    local button = CreateFrame("DropdownButton", "KrowiAF_AchievementFrameFilterButton", AchievementFrame, "KrowiAF_AchievementFrameFilterButton_Modern_Template")
    if AchievementFrame.HeaderDetails then
        button:SetPoint("RIGHT", AchievementFrame.HeaderDetails, "RIGHT", -8, 0)
    else
        button:SetPoint("BOTTOMLEFT", AchievementFrame.Header, "BOTTOMLEFT", 118, 28)
    end
    return button
end

local function CreateClassic()
    local button = CreateFrame("DropDownToggleButton", "KrowiAF_AchievementFrameFilterButton", AchievementFrame, "KrowiAF_AchievementFrameFilterButton_Template")
    button:SetPoint("BOTTOMLEFT", AchievementFrame.Header, "BOTTOMLEFT", 116, 26)
    return button
end

function filterButton:Load()
    addon.Filters:ResetForWindow()
    local button = addon.Util.IsModern and CreateModern() or CreateClassic()
    addon.Windows.Today:AddPart("FilterButton", button)
    tinsert(addon.Gui.SubFrames, button)
	addon.Gui.FilterButton = nil
end