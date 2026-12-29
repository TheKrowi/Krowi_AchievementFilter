local _, addon = ...
local browsingHistory = addon.BrowsingHistory

-- The back and forward arrows on each achievement window (Buttons.xml), and what records a selection. An arrow's History is
-- that of its window (Records.lua)

local history = browsingHistory.History
local switch = "window.trackBrowsingHistory"

KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin = {}

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:OnEnter()

end

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:OnLeave()
    Krowi_Tooltip:Hide()
end

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:Click()
    local own = self.History
    own:SetIndexOffset(self.HistoryOffset)
    own:Update()
    local record = own:GetCurrentRecord()
    if not record then
        own:Unlock()
        return
    end
    local category = addon.Data.Categories[record.CategoryId]
    local achievement = addon.Data.Achievements[record.AchievementId]
    own.Window:SelectAchievementWithCategory(achievement, category)

    if Krowi_Tooltip:GetOwner() == self then
        self:OnEnter()
    end
end

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:OnClick()
    self:Click()
end

local function GetCategoryPath(categoryId)
    local category = addon.Data.Categories[categoryId]
    local categoriesTree = category:GetTree()
    local path = categoriesTree[1].Name
    for j = 2, #categoriesTree do
        path = path .. " > " .. categoriesTree[j].Name
    end
    return path
end

local function SetTooltipHistory(own)
    local records = own:GetAllRecords()
    GameTooltip_AddBlankLineToTooltip(Krowi_Tooltip)
    if #records < 1 then
        local color = addon.Util.Colors.LightGreyRGB
        Krowi_Tooltip:AddLine(addon.L["Select achievements to see your browsing history"], color.R, color.G, color.B)
        Krowi_Tooltip:Show()
        return
    end

    local currentIndex = own:GetCurrentIndex()
    local firstIndex = max(own:GetMinIndex(), currentIndex - 10)
    local lastIndex = min(currentIndex + 10, own:GetMaxIndex())
    for i = firstIndex, lastIndex do
        local color = i == currentIndex and addon.Util.Colors.LightGreenRGB or addon.Util.Colors.LightGreyRGB
        local path = GetCategoryPath(records[i].CategoryId)
        local _, name = addon.GetAchievementInfo(records[i].AchievementId) -- The placeholder name for an id the game does not know, never nil
        Krowi_Tooltip:AddLine(path .. " > " .. name, color.R, color.G, color.B)
    end
    Krowi_Tooltip:Show()
end

KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButtonMixin = CreateFromMixins(KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin)

function KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButtonMixin:OnEnter()
    Krowi_Tooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT", 0, self:GetHeight())
    Krowi_Tooltip:SetText(addon.L["Go back one achievement"])
    SetTooltipHistory(self.History)
end

KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButtonMixin = CreateFromMixins(KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin)

function KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButtonMixin:OnEnter()
    Krowi_Tooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 0, self:GetHeight())
    Krowi_Tooltip:SetText(addon.L["Go forward one achievement"])
    SetTooltipHistory(self.History)
end

local prevName, nextName = "KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton", "KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton"

-- isNamed: today's keep their names, which the skins and other addons know
local function MakeButton(own, template, parent, isNamed)
    local button = CreateFrame("Button", isNamed and template or nil, parent, template .. "_Template")
    button.History = own
    return button
end

local function MakeButtons(own, parent, isNamed)
    own.PrevButton, own.NextButton = MakeButton(own, prevName, parent, isNamed), MakeButton(own, nextName, parent, isNamed)
    return own.PrevButton, own.NextButton
end

-- Shown while the switch is on, whoever changed it; a switch turned on after a login without the feature comes with the
-- next reload, as every feature's
local function ShowOrHide()
    local on = addon.Settings.Get(switch)
    for _, own in next, browsingHistory.Histories do
        if own.PrevButton then
            own.PrevButton:SetShown(on)
            own.NextButton:SetShown(on)
        end
    end
end

function browsingHistory.FollowSwitch()
    addon.Settings.OnChange(switch, ShowOrHide)
end

-- Once, when the achievement window has loaded (Slots.lua, TabFrames). Returns the frame that shows on the addon's own
-- tabs only; none on Classic, whose header shows the arrows on every tab
function browsingHistory.LoadButtons()
    local own = browsingHistory.Of(addon.Windows.Today)
    local frame, prevButton, nextButton
    if AchievementFrame.HeaderDetails then
        -- Blizzard's Back button sits on the same spot of this strip, so the arrows live in a frame of the addon's tabs
        -- and give way to Back on Blizzard's tabs (#325)
        frame = CreateFrame("Frame", nil, AchievementFrame.HeaderDetails)
        -- The strip's left edge follows Blizzard's categories frame, which keeps its width, so the frame starts at the
        -- addon's list instead and moves with Categories width offset (docs/work/2026-12-06-history-arrows-offset)
        frame:SetPoint("TOPLEFT", KrowiAF_CategoriesFrame, "TOPRIGHT")
        frame:SetPoint("BOTTOMRIGHT", AchievementFrame.HeaderDetails, "BOTTOMRIGHT")
        frame:Hide() -- until one of the addon's tabs is selected
        prevButton, nextButton = MakeButtons(own, frame, true)
        prevButton:SetPoint("LEFT", frame, "LEFT", 3, 0)
        nextButton:SetPoint("LEFT", prevButton, "RIGHT", -5, 0)
    else
        local header = AchievementFrame.Header
        prevButton, nextButton = MakeButtons(own, header, true)
        nextButton:SetPoint("RIGHT", header.PointBorder, "LEFT", 10, -1)
        prevButton:SetPoint("RIGHT", nextButton, "LEFT", 5, 0)
    end
    ShowOrHide() -- the switch can be turned off between the login and the window's load
    own:Update()
    return frame
end

-- For another achievement window (Slots.lua, TabFrames)
function browsingHistory.MakeButtonsIn(parent, window)
    local own = browsingHistory.Of(window)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(59, 32) -- the two, as close together as today's
    local prevButton, nextButton = MakeButtons(own, frame)
    prevButton:SetPoint("LEFT")
    nextButton:SetPoint("LEFT", prevButton, "RIGHT", -5, 0)
    ShowOrHide()
    own:Update()
    return frame
end

function history:Update()
    if not self.PrevButton then -- making the arrows raised (Slots.lua, TabFrames)
        return
    end
    self.PrevButton:SetEnabled(self:GetCurrentIndex() > self:GetMinIndex())
    self.NextButton:SetEnabled(self:GetCurrentIndex() < self:GetMaxIndex())
end

-- The key bindings: a press is a click on that arrow of the window in front while it can be clicked, so nothing before the
-- window's first load, with the switch turned off, or at the end of the history
local function Press(name)
    if not addon.Settings.Get(switch) then
        return
    end
    local own = browsingHistory.Histories[addon.Windows.GetFront()]
    local button = own and own[name]
    if button and button:IsEnabled() then
        button:Click()
    end
end

function browsingHistory.PressPrev()
    Press("PrevButton")
end

function browsingHistory.PressNext()
    Press("NextButton")
end

-- An achievement was selected or let go on a tab of the addon (Slots.lua, SelectionWatchers): recorded once the
-- selection settled, since a click on another one lets the first go
browsingHistory.RecordDelay = 0.1
function browsingHistory.OnSelected(tab, window)
    if not addon.Settings.Get(switch) then
        return
    end
    local own = browsingHistory.Of(window)
    addon.Util.DelayFunction(own, browsingHistory.RecordDelay, function() -- one wait for each window
        own:Add(tab.SelectedCategory, tab.SelectedAchievement)
        own:Update()
    end)
end