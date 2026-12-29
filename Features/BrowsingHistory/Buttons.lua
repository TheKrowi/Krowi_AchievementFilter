local _, addon = ...
local browsingHistory = addon.BrowsingHistory

-- The back and forward arrows on the achievement window (Buttons.xml), and what records a selection

local switch = "window.trackBrowsingHistory"

KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin = {}

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:OnEnter()

end

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:OnLeave()
    Krowi_Tooltip:Hide()
end

function KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin:Click()
    browsingHistory:SetIndexOffset(self.HistoryOffset)
    browsingHistory:Update()
    local record = browsingHistory:GetCurrentRecord()
    if not record then
        browsingHistory:Unlock()
        return
    end
    local category = addon.Data.Categories[record.CategoryId]
    local achievement = addon.Data.Achievements[record.AchievementId]
    addon.Windows.Today:SelectAchievementWithCategory(achievement, category)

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

local function SetTooltipHistory()
    local records = browsingHistory:GetAllRecords()
    GameTooltip_AddBlankLineToTooltip(Krowi_Tooltip)
    if #records < 1 then
        local color = addon.Util.Colors.LightGreyRGB
        Krowi_Tooltip:AddLine(addon.L["Select achievements to see your browsing history"], color.R, color.G, color.B)
        Krowi_Tooltip:Show()
        return
    end

    local currentIndex = browsingHistory:GetCurrentIndex()
    local firstIndex = max(browsingHistory:GetMinIndex(), currentIndex - 10)
    local lastIndex = min(currentIndex + 10, browsingHistory:GetMaxIndex())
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
    SetTooltipHistory()
end

KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButtonMixin = CreateFromMixins(KrowiAF_AchievementFrameBrowsingHistoryPrevNextAchievementButtonMixin)

function KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButtonMixin:OnEnter()
    Krowi_Tooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 0, self:GetHeight())
    Krowi_Tooltip:SetText(addon.L["Go forward one achievement"])
    SetTooltipHistory()
end

local prevName, nextName = "KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton", "KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton"

local function MakeButton(name, parent)
    return CreateFrame("Button", name, parent, name .. "_Template")
end

-- Shown while the switch is on, whoever changed it; a switch turned on after a login without the feature comes with the
-- next reload, as every feature's
local function ShowOrHide()
    if not browsingHistory.PrevButton then
        return
    end
    local on = addon.Settings.Get(switch)
    browsingHistory.PrevButton:SetShown(on)
    browsingHistory.NextButton:SetShown(on)
end

function browsingHistory.FollowSwitch()
    addon.Settings.OnChange(switch, ShowOrHide)
end

-- Once, when the achievement window has loaded (Slots.lua, TabFrames). Returns the frame that shows on the addon's own
-- tabs only; none on Classic, whose header shows the arrows on every tab
function browsingHistory.LoadButtons()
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
        prevButton, nextButton = MakeButton(prevName, frame), MakeButton(nextName, frame)
        prevButton:SetPoint("LEFT", frame, "LEFT", 3, 0)
        nextButton:SetPoint("LEFT", prevButton, "RIGHT", -5, 0)
    else
        local header = AchievementFrame.Header
        nextButton, prevButton = MakeButton(nextName, header), MakeButton(prevName, header)
        nextButton:SetPoint("RIGHT", header.PointBorder, "LEFT", 10, -1)
        prevButton:SetPoint("RIGHT", nextButton, "LEFT", 5, 0)
    end
    browsingHistory.PrevButton, browsingHistory.NextButton = prevButton, nextButton
    ShowOrHide() -- the switch can be turned off between the login and the window's load
    browsingHistory:Update()
    return frame
end

function browsingHistory:Update()
    if not self.PrevButton then -- making the arrows raised (Slots.lua, TabFrames)
        return
    end
    self.PrevButton:SetEnabled(self:GetCurrentIndex() > self:GetMinIndex())
    self.NextButton:SetEnabled(self:GetCurrentIndex() < self:GetMaxIndex())
end

-- The key bindings: a press is a click on an arrow that can be clicked, so nothing before the window's first load, with
-- the switch turned off, or at the end of the history
local function Press(button)
    if button and addon.Settings.Get(switch) and button:IsEnabled() then
        button:Click()
    end
end

function browsingHistory.PressPrev()
    Press(browsingHistory.PrevButton)
end

function browsingHistory.PressNext()
    Press(browsingHistory.NextButton)
end

-- An achievement was selected or let go on a tab of the addon (Slots.lua, SelectionWatchers): recorded once the
-- selection settled, since a click on another one lets the first go
browsingHistory.RecordDelay = 0.1
function browsingHistory.OnSelected(tab)
    if not addon.Settings.Get(switch) then
        return
    end
    addon.Util.DelayFunction("KrowiAF_AddToBrowsingHistory", browsingHistory.RecordDelay, function()
        browsingHistory:Add(tab.SelectedCategory, tab.SelectedAchievement)
        browsingHistory:Update()
    end)
end