local _, addon = ...
local modernWindow = addon.ModernWindow
local trackingSlots = addon.Gui.TrackingSlots

-- The achievement list on the right. What it lists comes from Gui/ListContents.lua; the tooltip, the modifier clicks, the
-- right-click menu and the tracking are the addon's own, shared with today's row.
--
-- An element is a small table of this list's own, {Achievement} or {Name} for a merged category's header: Blizzard's list
-- behaviours write on the element, and today's window has the achievement itself as its element. The one of an achievement
-- is kept from redraw to redraw.

local rowHeight, headerHeight, iconSize = 52, 26, 36
local list = {ChangeKinds = {"Earned", "Filters", "Order", "Lists", "Loaded", "Looks"}} -- Data/Changes.lua
local row = {}

-- [[ A row ]] --

-- The look of a row, shared with the achievements of the guild (Guild.lua)
function modernWindow.MakeAchievementRow(self)
    local highlight = self:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.06)
    local line = self:CreateTexture(nil, "BORDER")
    line:SetPoint("BOTTOMLEFT", 6, 0)
    line:SetPoint("BOTTOMRIGHT", -6, 0)
    line:SetHeight(1)
    line:SetColorTexture(1, 1, 1, 0.08)

    self.Icon = self:CreateTexture(nil, "ARTWORK")
    self.Icon:SetPoint("LEFT", 8, 0)
    self.Icon:SetSize(iconSize, iconSize)
    self.Icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    self.Points = self:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    self.Points:SetPoint("TOPRIGHT", -10, -6)
    self.Date = self:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    self.Date:SetPoint("TOPRIGHT", -10, -24)

    self.Label = self:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    self.Label:SetPoint("TOPLEFT", 50, -5)
    self.Label:SetPoint("TOPRIGHT", -80, -5)
    self.Label:SetJustifyH("LEFT")
    self.Label:SetWordWrap(false)
    self.Description = self:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    self.Description:SetPoint("TOPLEFT", self.Label, "BOTTOMLEFT", 0, -1)
    self.Description:SetPoint("BOTTOMRIGHT", -80, 3) -- a longer one is cut here: SetMaxLines alone lets it grow on
    self.Description:SetJustifyH("LEFT")
    self.Description:SetJustifyV("TOP")
    self.Description:SetMaxLines(2)
end

local function MakeRow(self)
    Mixin(self, row)
    self:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    self:SetScript("OnEnter", self.OnEnter)
    self:SetScript("OnLeave", self.OnLeave)
    self:SetScript("OnClick", self.OnClick)
    modernWindow.MakeAchievementRow(self)

    self.Selected = self:CreateTexture(nil, "BACKGROUND")
    self.Selected:SetAllPoints()
    self.Selected:SetColorTexture(1, 0.82, 0, 0.12)
    self.Check = self:CreateTexture(nil, "OVERLAY")
    self.Check:SetPoint("BOTTOMRIGHT", self.Icon, "BOTTOMRIGHT", 4, -4)
    self.Check:SetSize(16, 16)
    self.Check:SetAtlas("common-icon-checkmark-yellow")
    self.NotObtainable = self:CreateTexture(nil, "ARTWORK")
    self.NotObtainable:SetPoint("TOPRIGHT", -10, -24)
    self.NotObtainable:SetSize(12, 12)
    self.NotObtainable:SetAtlas("common-icon-redx")
    self.Other = modernWindow.MakeOthersText(self, "GameFontDisableSmall")
    self.Other:SetPoint("TOPRIGHT", -10, -38) -- under the player's own date
    self.Other:SetPoint("LEFT", self, "RIGHT", -78, 0)
end

function row:OnEnter()
    addon.Gui.AchievementTooltip:ShowTooltip(self, self.Achievement)
end

function row:OnLeave()
    Krowi_Tooltip:Hide()
end

function row:OnClick(button)
    if button == "RightButton" then
        addon.Slots.AchievementMenu.Open(self, self.Achievement)
    elseif not addon.Gui.AchievementButton.ProcessModifiers(self) then
        local shownList = self.Window.AchievementsFrame
        if shownList.Query then -- a result: to where it stands, which ends the search
            self.Window:SelectAchievement(self.Achievement)
        else
            shownList:ToggleSelected(self.Achievement)
        end
    end
end

-- For the modifier clicks. The mark follows from the game's event
function row:ToggleTracking()
    return trackingSlots.Toggle(self.Achievement.Id)
end

function row:UpdateTracked()
    self.Check:SetShown(trackingSlots.IsAchievementTracked(self.Achievement.Id))
end

-- The date of the player compared with (Compare.lua)
function row:UpdateOther()
    self.Other:SetText(modernWindow.GetOthersDate(self.Achievement.Id))
end

function row:UpdateSelected()
    self.Selected:SetShown(self.Achievement == self.Window.Tab.SelectedAchievement)
end

-- Earned in full colour with its date, the rest dimmed; one that only another character earned has its icon in colour
local function SetEarned(self, isEarned, isHalf)
    local isFull = isEarned and not isHalf
    self.Icon:SetDesaturated(not isEarned)
    self.Icon:SetAlpha(isEarned and 1 or 0.6)
    if isFull then
        self.Label:SetTextColor(1, 0.82, 0)
        self.Points:SetTextColor(1, 0.82, 0)
        self.Description:SetTextColor(1, 1, 1)
    else
        self.Label:SetTextColor(0.75, 0.75, 0.75)
        self.Points:SetTextColor(0.6, 0.6, 0.6)
        self.Description:SetTextColor(0.6, 0.6, 0.6)
    end
end

function modernWindow.DrawAchievementRow(self, icon, name, description, points, isEarned, isHalf, day, month, year)
    self.Icon:SetTexture(icon)
    self.Label:SetText(name)
    self.Description:SetText(description)
    self.Points:SetText(points and points > 0 and points or "")
    SetEarned(self, isEarned, isHalf)
    self.Date:SetText(isEarned and day and not addon.Settings.Get("achievements.hideDateCompleted") and FormatShortDate(day, month, year) or "")
end

function row:SetAchievement(achievement)
    self.Achievement = achievement
    local id = achievement.Id
    local _, name, points, completed, month, day, year, description, _, icon, _, _, wasEarnedByMe = addon.GetAchievementInfo(id)
    if points and points > 0 then
        points = addon.GetSeriesPoints(id)
    end
    local isEarned, isHalf = addon.Filters.IsShownAsEarned(completed, wasEarnedByMe)
    modernWindow.DrawAchievementRow(self, icon, name, description, points, isEarned, isHalf, day, month, year)
    self.NotObtainable:SetShown(not isEarned and achievement:GetObtainableState() == "Past")
    self:UpdateTracked()
    self:UpdateSelected()
    self:UpdateOther()
end

-- [[ A merged category's header ]] --

function modernWindow.DrawHeader(header, element)
    if not header.Label then
        header.Label = header:CreateFontString(nil, "ARTWORK", "GameFontDisable")
        header.Label:SetPoint("BOTTOMLEFT", 8, 5)
    end
    header.Label:SetText(element.Name)
end

-- [[ The list ]] --

local function GetElement(self, achievement)
    local element = self.Elements[achievement]
    if not element then
        element = {Achievement = achievement}
        self.Elements[achievement] = element
    end
    return element
end

local function ShowText(self, text)
    self.Text:SetText(text)
    self.Text:SetShown(text ~= nil)
end

-- As today's window says it: not loaded yet, failed to load, or nothing to show with the filters in use
local function GetNoCategoryText(tab)
    if tab:GetCategories() then
        return addon.L["No category selected"]
    end
    local text = addon.LoadState.AreCategoriesLoaded() and addon.L["Categories failed to load"] or addon.L["Categories not loaded"]
    return text:KAF_InjectAddonName()
end

local function ScrollToAchievement(self, achievement)
    self.ScrollBox:ScrollToElementData(GetElement(self, achievement), ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
end

-- Lists the selected category anew: where it was scrolled to while it is the same one, else at the achievement selected
-- in it, as on coming back to a tab. A selected achievement that is not listed any more is let go
local function Redraw(self)
    local tab = self.Window.Tab
    local category = tab.SelectedCategory
    local retainScrollPosition = category == self.ShownCategory and not addon.Changes.HasMissed(self, "Loaded")
    self.ShownCategory = category

    local provider, isSelectedListed = CreateDataProvider(), false
    local isEmpty = true
    if category then
        for _, group in ipairs(addon.Gui.ListContents.GetGroups(category)) do
            if group.Name then
                provider:Insert({Name = group.Name})
            end
            for _, achievement in ipairs(group.Achievements) do
                provider:Insert(GetElement(self, achievement))
                isSelectedListed = isSelectedListed or achievement == tab.SelectedAchievement
                isEmpty = false
            end
        end
    end
    if not isSelectedListed then
        tab.SelectedAchievement = nil
    end
    self.ScrollBox:SetDataProvider(provider, retainScrollPosition)
    if isSelectedListed and not retainScrollPosition then
        ScrollToAchievement(self, tab.SelectedAchievement)
    end
    ShowText(self, not category and GetNoCategoryText(tab) or isEmpty and addon.L["This category has no achievements"] or nil)
    addon.Changes.SetSeen(self)
end

-- [[ The results of a search ]] --

-- Shown in place of the category's achievements while Query, the text searched for, is set

local function FindResults(query)
    return addon.LoadState.AreCategoriesLoaded() and addon.Gui.AchievementSearch.GetResults(query) or {}
end

local function DrawResults(self, retainScrollPosition)
    local provider = CreateDataProvider()
    for _, achievement in ipairs(self.Results) do
        provider:Insert(GetElement(self, achievement))
    end
    self.ScrollBox:SetDataProvider(provider, retainScrollPosition)
    ShowText(self, not addon.LoadState.AreCategoriesLoaded() and GetNoCategoryText(self.Window.Tab) or #self.Results == 0 and addon.L["No achievements found"] or nil)
    addon.Changes.SetSeen(self)
end

-- query: nil when there is none any more, and the list is back as it was
function list:ShowResults(query)
    if query then
        local results = FindResults(query) -- first: the game can stop it in combat, and then the list stays as it was
        if not self.Query then
            self.ScrolledTo, self.HasChanged = self.ScrollBox:GetScrollPercentage(), false
        end
        self.Query, self.Results = query, results
        modernWindow.ShowLists()
        DrawResults(self)
    elseif self.Query then
        self.Query, self.Results = nil, nil
        modernWindow.ShowLists()
        local tab = self.Window.Tab
        local isSameCategory = self.ShownCategory == tab.SelectedCategory
        -- One the filters hide was let through when it was selected, and a search changes nothing about that
        local selected = not self.HasChanged and tab.SelectedAchievement or nil
        if selected then
            selected.AlwaysVisible = true
        end
        Redraw(self)
        if selected then
            selected.AlwaysVisible = nil
        end
        if isSameCategory then
            self.ScrollBox:SetScrollPercentage(self.ScrolledTo, ScrollBoxConstants.NoScrollInterpolation)
        end
    end
end

-- Redrawn only when it does not show the selected category yet, or that one's achievements come and go by themselves
function list:Update()
    local category = self.Window.Tab.SelectedCategory
    if self.Query then
        return
    end
    if not category or category ~= self.ShownCategory or category.HasFlexibleData then
        Redraw(self)
    end
end

function list:OnChanged()
    if not self.Query then
        Redraw(self)
        return
    end
    self.HasChanged = true
    -- What a search finds hangs on these: the filters, an achievement excluded, the data. Not on an earn, though it does with
    -- Only Search Filtered on: a search at every earn is too much for a fight, and today's does not follow it either
    if addon.Changes.HasMissed(self, "Filters") or addon.Changes.HasMissed(self, "Lists") or addon.Changes.HasMissed(self, "Loaded") then
        self.Results = FindResults(self.Query)
    end
    DrawResults(self, true)
end

-- After the category list, whose counts merge the small categories
function list:OnOpen()
    if addon.Changes.HasMissed(self) then
        self:OnChanged()
    else
        self:Update()
    end
end

local function SetSelected(self, achievement)
    self.Window.Tab.SelectedAchievement = achievement
    self.ScrollBox:ForEachFrame(function(frame)
        if frame.Achievement then
            frame:UpdateSelected()
        end
    end)
end

function list:ClearFullSelection()
    SetSelected(self, nil)
end

function list:ToggleSelected(achievement)
    SetSelected(self, achievement ~= self.Window.Tab.SelectedAchievement and achievement or nil)
end

-- Selects the achievement and brings its row into view (Gui/Windows.lua). Listed anew, since one the filters hide is only
-- let through now
function list:ShowAchievement(achievement)
    Redraw(self)
    SetSelected(self, achievement)
    ScrollToAchievement(self, achievement)
end

local function OnEvent(self, event, ...)
    local id = addon.Gui.AchievementButton.TrackingEventAchievementId(event, ...)
    if not id then
        return
    end
    self.ScrollBox:ForEachFrame(function(frame)
        if frame.Achievement and frame.Achievement.Id == id then
            frame:UpdateTracked()
        end
    end)
end

local function OnShow(self)
    self:RegisterEvent("CONTENT_TRACKING_UPDATE")
    self.ScrollBox:ForEachFrame(function(frame) -- tracked or no longer while the window was closed
        if frame.Achievement then
            frame:UpdateTracked()
        end
    end)
end

local function OnHide(self)
    self:UnregisterEvent("CONTENT_TRACKING_UPDATE")
end

local function CreateView(window)
    local view = CreateScrollBoxListLinearView()
    local function DrawRow(button, element)
        if not button.Label then
            MakeRow(button)
        end
        button.Window = window
        button:SetAchievement(element.Achievement)
    end
    view:SetElementFactory(function(factory, element)
        if element.Achievement then
            factory("Button", DrawRow)
        else
            factory("Frame", modernWindow.DrawHeader)
        end
    end)
    view:SetElementExtentCalculator(function(_, element)
        return element.Achievement and rowHeight or headerHeight
    end)
    view:SetPanExtent(rowHeight)
    return view
end

function modernWindow.MakeAchievements(frame, window)
    local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    inset:SetPoint("TOPLEFT", frame.LeftInset, "TOPRIGHT", 4, 0)
    inset:SetPoint("BOTTOMRIGHT", -6, 5)

    local made = CreateFrame("Frame", nil, inset)
    made:SetPoint("TOPLEFT", 3, -4)
    made:SetPoint("BOTTOMRIGHT", -4, 4)
    Mixin(made, list)
    made.Elements = setmetatable({}, {__mode = "v"}) -- weak by value: an element holds its achievement, the key
    window:AddPart("AchievementsFrame", made)

    made.Text = made:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    made.Text:SetPoint("LEFT", 30, 0)
    made.Text:SetPoint("RIGHT", -30, 0)
    modernWindow.AddScrollList(made, CreateView(window))

    made:SetScript("OnEvent", OnEvent)
    made:SetScript("OnShow", OnShow)
    made:SetScript("OnHide", OnHide)
    addon.Changes.Listen(made)
end