local _, addon = ...
local modernWindow = addon.ModernWindow

-- The game's statistics with their values: those of the selected category, then those of each category below it under its
-- name, as Blizzard groups them. The game is asked for a value when its row comes into view, and for the ones in view again
-- at most once a second after it said that something changed.

local rowHeight, headerHeight = 24, 26
local list = {}
local row = {}

-- "?" for one the game hides, "--" for one there is nothing of, as in Blizzard's list
local function GetValue(id)
    local value = GetStatistic(id)
    if not canaccessvalue(value) then
        return "?"
    end
    return value or "--"
end

function row:Update()
    local value = GetValue(self.Id)
    if value ~= self.ShownValue then
        self.ShownValue = value
        self.Value:SetText(value)
    end
end

-- The whole name when it is cut, in the addon's own tooltip
function row:OnEnter()
    if self.Label:IsTruncated() then
        Krowi_Tooltip:SetOwner(self, "ANCHOR_RIGHT")
        Krowi_Tooltip:SetText(self.Label:GetText(), 1, 1, 1, 1, true)
        Krowi_Tooltip:Show()
    end
end

function row:OnLeave()
    Krowi_Tooltip:Hide()
end

local function MakeRow(self)
    Mixin(self, row)
    self:SetScript("OnEnter", self.OnEnter)
    self:SetScript("OnLeave", self.OnLeave)
    local highlight = self:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.06)
    self.Value = self:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    self.Value:SetPoint("RIGHT", -10, 0)
    self.Label = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.Label:SetPoint("LEFT", 10, 0)
    self.Label:SetPoint("RIGHT", self.Value, "LEFT", -10, 0)
    self.Label:SetJustifyH("LEFT")
    self.Label:SetWordWrap(false)
end

local function DrawRow(button, element)
    if not button.Label then
        MakeRow(button)
    end
    button.Id = element.Id
    button.Label:SetText((select(2, GetAchievementInfo(element.Id))))
    button:Update()
end

local ids = {} -- those of a category by their place in it, but for the few the game skips, which are asked for again

local function GetPart(categoryId)
    local count = GetCategoryNumAchievements(categoryId)
    if not ids[categoryId] or ids[categoryId].Count ~= count then
        ids[categoryId] = {Count = count}
    end
    return {First = 1, Last = count, Ids = ids[categoryId], Read = function(index)
        local _, isSkipped, id = GetStatistic(categoryId, index)
        return canaccessvalue(id) and canaccessvalue(isSkipped) and not isSkipped and id or nil
    end}
end

function list:ShowCategory(category)
    local parts = {}
    if category then
        tinsert(parts, GetPart(category.Id))
        for _, child in ipairs(category.Children) do
            tinsert(parts, {Name = child.Name})
            tinsert(parts, GetPart(child.Id))
        end
    end
    modernWindow.FillList(self, parts, category ~= nil and category.Id == self.ShownId)
    self.ShownId = category and category.Id
end

-- [[ What changes while it is shown ]] --

local shown -- the list, once it is made
local isWaiting

local function UpdateRow(frame)
    if frame.Update then -- not a header
        frame:Update()
    end
end

local function UpdateValues()
    shown.ScrollBox:ForEachFrame(UpdateRow)
end

-- Only here is the wait over: ended anywhere else, a second one would run beside it
local function OnWaited()
    isWaiting = nil
    if shown:IsVisible() then
        UpdateValues()
    end
end

-- The game says it many times a second in a fight, and not what changed
local function OnEvent()
    if not isWaiting then
        isWaiting = true
        C_Timer.After(1, OnWaited)
    end
end

local function OnShow(self)
    self:RegisterEvent("CRITERIA_UPDATE")
    UpdateValues() -- what changed while a search or another tab stood in its place
end

local function OnHide(self)
    self:UnregisterEvent("CRITERIA_UPDATE")
end

local function MakeList(inset)
    shown = CreateFrame("Frame", nil, inset)
    shown:Hide()
    shown:SetPoint("TOPLEFT", 3, -4)
    shown:SetPoint("BOTTOMRIGHT", -4, 4)
    Mixin(shown, list)
    local view = CreateScrollBoxListLinearView()
    view:SetElementFactory(function(factory, element)
        if element.Id then
            factory("Button", DrawRow)
        else
            factory("Frame", modernWindow.DrawHeader)
        end
    end)
    view:SetElementExtentCalculator(function(_, element)
        return element.Id and rowHeight or headerHeight
    end)
    modernWindow.AddScrollList(shown, view)
    shown:SetScript("OnEvent", OnEvent)
    shown:SetScript("OnShow", OnShow)
    shown:SetScript("OnHide", OnHide)
    return shown
end

modernWindow.AddGameTab({Name = "Statistics", Text = addon.L["Statistics"], GetCategoryIds = function() return GetStatisticsCategoryList() end, MakeList = MakeList})