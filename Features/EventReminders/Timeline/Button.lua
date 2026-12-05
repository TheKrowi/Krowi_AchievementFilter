local _, addon = ...
local timeline = addon.EventReminders.Timeline
local L = addon.L

-- The event timeline's button on the achievement window's header, beside KAF's calendar button
-- (Gui/AchievementCalendar/Calendar.lua; docs/work/2026-12-05-event-timeline), made as that one is: a child of
-- AchievementFrame.Header, with no field set on Blizzard's frame and no hook. Anchored to the calendar button, it follows
-- that button's offset settings and needs none of its own. The skins place and dress it in their Event Reminders parts
-- (Plugins/<Plugin>/EventReminders.lua), which hook LoadButton. Made by the feature's AfterAchievementUI
-- (EventReminders.lua), once.

local function OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(L["Event Timeline"], 1, 0.82, 0)
    GameTooltip:AddLine(L["Open Event Timeline Desc"], 1, 1, 1, true)
    GameTooltip:Show()
end

-- Hidden only while it is this button's: hiding a Blizzard tooltip with a widget set from addon code clears the set
-- tainted (WoWUIBugs #811)
local function OnLeave(self)
    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end
end

function timeline.LoadButton()
    local calendarButton = KrowiAF_AchievementFrameCalendarButton
    if timeline.Button or not calendarButton then
        return
    end
    local button = CreateFrame("Button", nil, AchievementFrame.Header)
    button:SetSize(30, 30)
    button:SetPoint("LEFT", calendarButton, "RIGHT", 2, 0)
    button.IconMask = button:CreateMaskTexture() -- round, as the calendar's art; a skin with square buttons removes it
    button.IconMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    button.IconMask:SetAllPoints()
    button.Icon = button:CreateTexture(nil, "ARTWORK")
    button.Icon:SetAllPoints()
    button.Icon:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
    button.Icon:AddMaskTexture(button.IconMask)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight") -- the calendar button's
    highlight:SetBlendMode("ADD")
    highlight:SetAllPoints()
    button:SetHighlightTexture(highlight)
    button:SetScript("OnClick", timeline.Toggle)
    button:SetScript("OnEnter", OnEnter)
    button:SetScript("OnLeave", OnLeave)
    timeline.Button = button
end