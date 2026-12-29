local _, addon = ...
local modernWindow = addon.ModernWindow
local summaryContents = addon.Gui.SummaryContents

-- The start page: the Summary of a tab, in place of the achievements on the right. The player's latest achievements, and below
-- them a thin bar for the whole tab and one per category, which goes there with a click. What it shows is today's Summary
-- (Gui/SummaryContents.lua); its rows are the window's own (Achievements.lua), and a click goes to where one stands.
-- PlaceParts alone decides how the two stand on the page.

local titleHeight, cellHeight, columnGap, sideGap = 24, 27, 16, 8
local barHeight = 4
local maxRows = 9 -- of bars, before there is one more column
local page = {ChangeKinds = {"Earned", "Filters", "Lists", "Loaded", "Looks", "Summary"}} -- Data/Changes.lua
local bar = {}

-- [[ A bar ]] --

local fills = { -- earned, comes back later, gone for good: as today's, less bright
    {0.25, 0.68, 0.25}, {0.85, 0.5, 0.12}, {0.7, 0.18, 0.14}
}

function bar:OnEnter()
    if self.NumOfAch > 0 then
        addon.Gui.ShowStatusBarTooltip(self)
    end
end

function bar.OnLeave()
    addon.ProgressBarLib.GameTooltipWithProgressBar:Hide()
end

function bar:OnClick()
    self.Window:SelectCategory(self.Category)
end

local function MakeBar(self, isCategory)
    local made = Mixin(CreateFrame("Button", nil, self.Bars), bar)
    made.Window = self.Window
    made:SetHeight(cellHeight)
    made.Count = made:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    made.Count:SetPoint("TOPRIGHT", 0, -4)
    made.Label = made:CreateFontString(nil, "ARTWORK", isCategory and "GameFontHighlightSmall" or "GameFontNormalSmall")
    made.Label:SetPoint("TOPLEFT", 0, -4)
    made.Label:SetPoint("RIGHT", made.Count, "LEFT", -6, 0)
    made.Label:SetJustifyH("LEFT")
    made.Label:SetWordWrap(false)

    local track = made:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("BOTTOMLEFT", 0, 3)
    track:SetPoint("BOTTOMRIGHT", 0, 3)
    track:SetHeight(barHeight)
    track:SetColorTexture(1, 1, 1, 0.1)
    made.Fills = {}
    for index, color in ipairs(fills) do
        local fill = made:CreateTexture(nil, "ARTWORK")
        fill:SetHeight(barHeight)
        fill:SetColorTexture(unpack(color))
        made.Fills[index] = fill
    end

    made:SetScript("OnEnter", made.OnEnter)
    made:SetScript("OnLeave", made.OnLeave)
    if isCategory then
        local highlight = made:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetPoint("TOPLEFT", -4, 0)
        highlight:SetPoint("BOTTOMRIGHT", 4, 0)
        highlight:SetColorTexture(1, 1, 1, 0.06)
        made:SetScript("OnClick", made.OnClick)
    end
    return made
end

-- counts: a category, or the sums of them all by the same names
function bar:Draw(name, counts, width)
    self.Text = name -- with the counts below what the tooltip reads
    self.NumOfAch, self.NumOfCompAch, self.NumOfFutureAch, self.NumOfNotObtAch = counts.NumOfAch, counts.NumOfCompAch, counts.NumOfFutureAch, counts.NumOfNotObtAch
    local text, future, past = addon.Gui.GetProgressBarParts(self.NumOfAch, self.NumOfCompAch, self.NumOfFutureAch, self.NumOfNotObtAch)
    self.Label:SetText(name)
    self.Count:SetText(text)
    self:SetWidth(width)
    local x = 0
    for index, count in ipairs({self.NumOfCompAch, future, past}) do
        local fill, fillWidth = self.Fills[index], self.NumOfAch > 0 and width * count / self.NumOfAch or 0
        fill:SetShown(fillWidth > 0)
        fill:SetWidth(fillWidth)
        fill:SetPoint("BOTTOMLEFT", x, 3)
        x = x + fillWidth
    end
    self:Show()
end

-- [[ The page ]] --

-- As many columns as it takes; returns how high all of it is
local function DrawBars(self)
    local categories, total = summaryContents.GetBars(self.Window.Tab)
    local width = self:GetWidth() - 2 * sideGap
    self.Total:Draw(addon.L["Achievements Earned"], total, width)
    local columns = max(2, ceil(#categories / maxRows))
    local cellWidth = floor((width - (columns - 1) * columnGap) / columns)
    for index, category in ipairs(categories) do
        local cell = self.Cells[index]
        if not cell then
            cell = MakeBar(self, true)
            self.Cells[index] = cell
        end
        local column, row = (index - 1) % columns, floor((index - 1) / columns)
        cell.Category = category
        cell:SetPoint("TOPLEFT", sideGap + column * (cellWidth + columnGap), -titleHeight - (row + 1) * cellHeight)
        cell:Draw(category.Name, category, cellWidth)
    end
    for index = #categories + 1, #self.Cells do
        self.Cells[index]:Hide()
    end
    return titleHeight + (1 + ceil(#categories / columns)) * cellHeight
end

local function DrawLatest(self, isEarned, count)
    local provider = CreateDataProvider()
    local ids = summaryContents.GetLatest(isEarned)
    for index = 1, min(#ids, count) do
        local achievement = addon.Data.Achievements[ids[index]]
        if achievement then -- the game has some the addon does not know
            provider:Insert({Achievement = achievement})
        end
    end
    self.Latest.ScrollBox:SetDataProvider(provider)
    self.Text:SetShown(#ids == 0)
end

-- The latest achievements above and the bars right below them, both over the whole width. Returns how many rows fit as a whole
local function PlaceParts(self, numLatest, barsHeight)
    local rowHeight = modernWindow.AchievementRowHeight
    local available = max(self:GetHeight() - titleHeight - barsHeight, rowHeight)
    local fitting = floor(available / rowHeight)
    if addon.Settings.Get("summary.autoNumAchievements") then
        numLatest = min(numLatest, fitting)
    end
    self.Latest:SetHeight(min(available, max(numLatest, 1) * rowHeight))
    self.Bars:SetHeight(barsHeight)
    return fitting
end

-- After the category list, whose counts merge the small categories
function page:OnChanged()
    local isEarned = addon.Changes.HasMissed(self, "Earned")
    local fitting = PlaceParts(self, #summaryContents.GetLatest(isEarned), DrawBars(self))
    DrawLatest(self, false, addon.Settings.Get("summary.autoNumAchievements") and fitting or math.huge)
    addon.Changes.SetSeen(self)
end

local function MakeTitle(parent, text)
    local title = parent:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    title:SetPoint("TOPLEFT", sideGap, -7)
    title:SetText(text)
end

function modernWindow.MakeStartPage(_, window)
    local made = Mixin(CreateFrame("Frame", nil, window.AchievementsFrame:GetParent()), page)
    made:SetPoint("TOPLEFT", 3, -4)
    made:SetPoint("BOTTOMRIGHT", -4, 4)
    made:Hide()
    window:AddPart("SummaryFrame", made)
    MakeTitle(made, LATEST_UNLOCKED_ACHIEVEMENTS)

    local latest = CreateFrame("Frame", nil, made)
    latest:SetPoint("TOPLEFT", 0, -titleHeight)
    latest:SetPoint("TOPRIGHT", 0, -titleHeight)
    latest.IsStartPage = true
    modernWindow.AddScrollList(latest, modernWindow.CreateAchievementView(window, latest))
    made.Latest = latest
    made.Text = latest:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    made.Text:SetPoint("CENTER")
    made.Text:SetText(NO_COMPLETED_ACHIEVEMENTS)

    made.Bars = CreateFrame("Frame", nil, made)
    made.Bars:SetPoint("TOPLEFT", latest, "BOTTOMLEFT")
    made.Bars:SetPoint("TOPRIGHT", latest, "BOTTOMRIGHT")
    MakeTitle(made.Bars, ACHIEVEMENT_CATEGORY_PROGRESS)
    made.Total, made.Cells = MakeBar(made), {}
    made.Total:SetPoint("TOPLEFT", sideGap, -titleHeight)
    addon.Changes.Listen(made)
end