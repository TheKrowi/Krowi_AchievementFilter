local _, addon = ...
local timeline = addon.EventReminders.Timeline
local L = addon.L

-- The event timeline's button on the achievement window's header (docs/work/2026-12-05-event-timeline): a child of
-- AchievementFrame.Header, with no field set on Blizzard's frame and no hook. The window makes it from its row of header
-- buttons (Slots.lua, HeaderButtons), which places it (Gui/HeaderButtons.lua; docs/work/2026-12-25-calendar-feature). The
-- skins dress it in their Event Reminders parts (Plugins/<Plugin>/EventReminders.lua), which hook LoadButton.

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

-- For any achievement window; Timeline.Button is today's window's, which the skins dress
function timeline.NewButton(parent)
    local button = addon.Gui.HeaderButtons.NewRound(parent, "Interface\\Icons\\INV_Misc_PocketWatch_01")
    button:SetScript("OnClick", timeline.Toggle)
    button:SetScript("OnEnter", OnEnter)
    button:SetScript("OnLeave", OnLeave)
    return button
end

function timeline.LoadButton(header)
    timeline.Button = timeline.NewButton(header)
    return timeline.Button
end