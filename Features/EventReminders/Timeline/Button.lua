local _, addon = ...
local timeline = addon.EventReminders.Timeline
local L = addon.L

-- The event timeline's button on the achievement window's header (docs/work/2026-12-05-event-timeline), made as KAF's
-- calendar button is (Gui/AchievementCalendar/Calendar.lua): a child of AchievementFrame.Header, with no field set on
-- Blizzard's frame and no hook. On Retail it sits beside the calendar button, anchored to it, so it follows that button's
-- offset settings and needs none of its own. Classic's header holds KAF's search box right of the calendar button, in
-- Blizzard's dropdown inset (Gui/WindowFrames/Search/Search.lua), so there it sits right of the search box, at the
-- header's right end (Krowi, 2026-12-05). The skins place and dress it in their Event Reminders parts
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

local ring = "Interface/Calendar/UI-Calendar-Button" -- the calendar button's own art (Calendar.lua): its gold ring
local roundMask = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local traceInset, iconInset = 6, 7 -- inside the ring: a dark circle, then the clock a pixel smaller, so the ring frames it

-- A round texture inside the ring, inset pixels from the button's edges
local function RoundTexture(button, layer, subLevel, inset)
    local mask = button:CreateMaskTexture()
    mask:SetTexture(roundMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("TOPLEFT", inset, -inset)
    mask:SetPoint("BOTTOMRIGHT", -inset, inset)
    local texture = button:CreateTexture(nil, layer, nil, subLevel)
    texture:SetPoint("TOPLEFT", inset, -inset)
    texture:SetPoint("BOTTOMRIGHT", -inset, inset)
    texture:AddMaskTexture(mask)
    return texture, mask
end

local function RingTexture(button, left, right)
    local texture = button:CreateTexture()
    texture:SetTexture(ring)
    texture:SetTexCoord(left, right, 0, 0.78125)
    texture:SetAllPoints()
    return texture
end

function timeline.LoadButton()
    local calendarButton = KrowiAF_AchievementFrameCalendarButton
    if timeline.Button or not calendarButton then
        return
    end
    local button = CreateFrame("Button", nil, AchievementFrame.Header)
    button:SetSize(40, 40) -- the calendar button's
    local searchBox = not addon.Util.IsModern and KrowiAF_SearchBoxFrame
    if searchBox then
        button:SetPoint("LEFT", searchBox, "RIGHT", 2, 0)
    else
        button:SetPoint("LEFT", calendarButton, "RIGHT", 0, 0)
    end
    button:SetNormalTexture(RingTexture(button, 0, 0.390625))
    button:SetPushedTexture(RingTexture(button, 0.5, 0.890625))
    -- the clock over the calendar's page, traced by a dark circle; a skin with square buttons hides both rounds
    button.Trace = RoundTexture(button, "OVERLAY", 1, traceInset)
    button.Trace:SetColorTexture(0, 0, 0, 0.85)
    button.Icon, button.IconMask = RoundTexture(button, "OVERLAY", 2, iconInset)
    button.Icon:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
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