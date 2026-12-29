local _, addon = ...
local modernWindow = addon.ModernWindow
local extraIconFactory = addon.Gui.AchievementButtonExtraIconFactory
local trackingSlots = addon.Gui.TrackingSlots

-- The achievement list on the right. What it lists comes from Gui/ListContents.lua; the tooltip, the modifier clicks, the
-- right-click menu and the tracking are the addon's own, shared with today's row.
--
-- An element is a small table of this list's own, {Achievement} or {Name} for a merged category's header: Blizzard's list
-- behaviours write on the element, and today's window has the achievement itself as its element. The one of an achievement
-- is kept from redraw to redraw.
--
-- The selected achievement is open when it has more to show than its row holds (Objectives.lua): the list's Opened, whose row
-- is OpenedHeight high. Not among the results of a search, where a click goes to the achievement.

local rowHeight, headerHeight, iconSize = 52, 26, 36
modernWindow.AchievementRowHeight = rowHeight -- of a closed one, for who has to know how many fit (StartPage.lua)
local markSize, marksInLine = 14, 5
local besideBlock = 78 -- left of what an open one shows its icon, right of it a margin and the scroll bar, there or not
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
    self.Icon:SetPoint("TOPLEFT", 8, (iconSize - rowHeight) / 2)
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

-- The tick on the icon of one that is tracked. A click tracks it or stops that; to start with, on the row under the mouse and
-- the selected one, it is there dimmed
local function MakeCheck(self)
    local check = CreateFrame("Button", nil, self)
    check:SetPoint("BOTTOMRIGHT", self.Icon, "BOTTOMRIGHT", 4, -4)
    check:SetSize(16, 16)
    check.Icon = check:CreateTexture(nil, "OVERLAY")
    check.Icon:SetAllPoints()
    check.Icon:SetAtlas("common-icon-checkmark-yellow")
    check:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    check:SetScript("OnClick", function(_, button)
        if button == "RightButton" or IsModifierKeyDown() then -- as anywhere on the row
            self:OnClick(button)
            return
        end
        PlaySound(trackingSlots.IsAchievementTracked(self.Achievement.Id) and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        self:ToggleTracking()
    end)
    check:SetScript("OnEnter", function()
        self:UpdateTracked(true)
        Krowi_Tooltip:SetOwner(check, "ANCHOR_RIGHT")
        Krowi_Tooltip:SetText(trackingSlots.IsAchievementTracked(self.Achievement.Id) and UNTRACK_ACHIEVEMENT_TOOLTIP or TRACK_ACHIEVEMENT_TOOLTIP, nil, nil, nil, nil, true)
    end)
    check:SetScript("OnLeave", self.OnLeave)
    self.Check = check
end

local function MakeRow(self)
    Mixin(self, row)
    self:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    self.UpdateLeft = function() -- made once, not at every leave
        self:UpdateTracked()
    end
    self:SetScript("OnEnter", self.OnEnter)
    self:SetScript("OnLeave", self.OnLeave)
    self:SetScript("OnClick", self.OnClick)
    modernWindow.MakeAchievementRow(self)

    self.Selected = self:CreateTexture(nil, "BACKGROUND")
    self.Selected:SetAllPoints()
    self.Selected:SetColorTexture(1, 0.82, 0, 0.12)
    MakeCheck(self)
    self.NotObtainable = self:CreateTexture(nil, "ARTWORK")
    self.NotObtainable:SetPoint("TOPRIGHT", -10, -24)
    self.NotObtainable:SetSize(12, 12)
    self.NotObtainable:SetAtlas("common-icon-redx")
    self.Other = modernWindow.MakeOthersText(self, "GameFontDisableSmall")
    self.Other:SetPoint("TOPRIGHT", -10, -38) -- under the player's own date
    self.Other:SetPoint("TOPLEFT", self, "TOPRIGHT", -78, -38)
end

function row:OnEnter()
    self:UpdateTracked(true)
    addon.Gui.AchievementTooltip:ShowTooltip(self, self.Achievement)
end

-- Also when the mouse leaves a part of the row that it stops at. It may go to another part of the row, which the game tells
-- only afterwards, so the tick waits for the next frame
function row.OnLeave(frame)
    Krowi_Tooltip:Hide()
    local self = frame.UpdateLeft and frame or frame:GetParent()
    C_Timer.After(0, self.UpdateLeft)
end

-- Whether the mouse is on the row or a part of it. Not whether it is within its edges: a menu or another window can lie over it
local function IsHovered(self)
    if self:IsMouseMotionFocus() or self.Check:IsMouseMotionFocus() then
        return true
    end
    for _, icon in ipairs(self.ExtraIcons or {}) do
        if icon:IsMouseMotionFocus() then
            return true
        end
    end
    return false
end

function row:OnClick(button)
    if button == "RightButton" then
        addon.Slots.AchievementMenu.Open(self, self.Achievement)
    elseif not addon.Gui.AchievementButton.ProcessModifiers(self) then
        local shownList = self.List
        if shownList.Query or shownList.IsStartPage then -- to where it stands, which ends a search
            self.Window:SelectAchievement(self.Achievement)
        else
            shownList:ToggleSelected(self.Achievement)
        end
    end
end

-- The start page marks none: the tab still has the one of the category before it
local function IsSelected(self)
    return self.Achievement == self.Window.Tab.SelectedAchievement and not self.List.IsStartPage
end

-- For the modifier clicks. The mark follows from the game's event
function row:ToggleTracking()
    return trackingSlots.Toggle(self.Achievement.Id)
end

-- isEntered: the mouse comes on it now
function row:UpdateTracked(isEntered)
    local id = self.Achievement.Id
    local isTracked = trackingSlots.IsAchievementTracked(id)
    local isOffered = isTracked or (isEntered or IsHovered(self) or IsSelected(self)) and trackingSlots.CanTrack(id)
    self.Check:SetShown(isOffered)
    self.Check.Icon:SetDesaturated(not isTracked)
    self.Check.Icon:SetAlpha(isTracked and 1 or 0.6)
end

-- [[ The marks ]] --

-- Today's icons with their tooltips and clicks, from the same place (AchievementButtonExtraIconFactory.lua), in a line under
-- the points; those that do not fit there go on before the points
function row:PlaceExtraIcon(icon, index)
    icon:SetSize(markSize, markSize)
    if index <= marksInLine then
        icon:SetPoint("TOPRIGHT", -9 - (index - 1) * markSize, -37)
    else
        icon:SetPoint("TOPRIGHT", -36 - (index - marksInLine - 1) * markSize, -5)
    end
    icon:HookScript("OnLeave", self.OnLeave)
    -- What it does nothing with is a click on the row
    icon:HookScript("OnMouseUp", function(_, button)
        if icon:IsMouseOver() and (button == "RightButton" or button == "LeftButton" and not icon.OnClickCallback) then
            self:OnClick(button)
        end
    end)
end

local factions = {
    [KrowiAF.Enum.Faction.Alliance] = {Setting = "achievements.showAllianceFactionIcon", Atlas = "worldquest-icon-alliance", Text = addon.L["Alliance"]},
    [KrowiAF.Enum.Faction.Horde] = {Setting = "achievements.showHordeFactionIcon", Atlas = "worldquest-icon-horde", Text = addon.L["Horde"]},
}

local function SetFactionMark(self)
    local faction = factions[self.Achievement.Faction]
    if faction and addon.Settings.Get(faction.Setting) then
        local icon = extraIconFactory.Get(self)
        icon.Texture:SetAtlas(faction.Atlas)
        icon.Text = faction.Text
    end
end

-- The date of the player compared with (Compare.lua), or else the marks, whose place it takes
function row:UpdateOther()
    local date = not self.List.IsStartPage and modernWindow.GetOthersDate(self.Achievement.Id) or nil
    self.Other:SetText(date)
    if date then
        for _, icon in ipairs(self.ExtraIcons or {}) do
            if icon.OnLeaveCallback and icon:IsMouseMotionFocus() then -- closes what it shows beside the row
                icon.OnLeaveCallback(icon)
            end
        end
        extraIconFactory.ResetExtraIcons(self)
    else
        extraIconFactory.SetExtraIcons(self, self.Achievement)
        SetFactionMark(self)
    end
end

function row:UpdateSelected()
    self.Selected:SetShown(IsSelected(self))
    self:UpdateTracked()
    local shownList = self.List
    local block, isOpened = shownList.Block, self.Achievement == shownList.Opened
    self.Description:SetShown(not isOpened) -- the block has the whole one
    self:SetHeight(isOpened and shownList.OpenedHeight or rowHeight) -- the list sets it only when it takes the row
    if isOpened then
        block:PutOn(self)
    elseif block and block:GetParent() == self then -- the row showed the open one before
        block:Hide()
    end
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
    local _, name, points, completed, month, day, year, description, flags, icon, _, _, wasEarnedByMe = addon.GetAchievementInfo(id)
    self.accountWide = bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT
    if points and points > 0 then
        points = addon.GetSeriesPoints(id)
    end
    local isEarned, isHalf = addon.Filters.IsShownAsEarned(completed, wasEarnedByMe)
    modernWindow.DrawAchievementRow(self, icon, name, description, points, isEarned, isHalf, day, month, year)
    self.NotObtainable:SetShown(not isEarned and achievement:GetObtainableState() == "Past")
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

-- alignment: where it stands then, unless it is open and higher than the list, which shows its top
local function ScrollToAchievement(self, achievement, alignment)
    if achievement == self.Opened and self.OpenedHeight > self.ScrollBox:GetVisibleExtent() then
        alignment = ScrollBoxConstants.AlignBegin
    end
    self.ScrollBox:ScrollToElementData(GetElement(self, achievement), alignment or ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
end

-- Lists it once more though the filters hide it, until the caller takes AlwaysVisible away again. Only then: its row says so
function modernWindow.LetThrough(achievement, category)
    if addon.Filters.Validate(addon.Filters:GetFilters(category), achievement, category.IgnoreFilters) < 0 then
        achievement.AlwaysVisible = true
    end
end

-- [[ The open achievement ]] --

-- What the game says many times a second in a fight is heard only while there is something open to follow
local function UpdateListening(self)
    if self.Opened and self:IsVisible() then
        self:RegisterEvent("CRITERIA_UPDATE")
        self:RegisterEvent("PLAYER_REGEN_DISABLED")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        self:UnregisterEvent("CRITERIA_UPDATE")
        self:UnregisterEvent("PLAYER_REGEN_DISABLED")
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    end
end

-- Draws the selected achievement open; the rows and the list still have to follow
local function Open(self)
    local achievement = not self.Query and self.Window.Tab.SelectedAchievement or nil
    self.Opened, self.OpenedHeight = nil, nil
    if achievement then
        self.Block = self.Block or modernWindow.MakeObjectives(self)
        local height = self.Block:Draw(achievement, self:GetWidth() - besideBlock, rowHeight)
        self.Opened, self.OpenedHeight = height and achievement, height
        SetFocusedAchievement(achievement.Id) -- the game then sends its progress, as for a row of today's and of Blizzard's
    end
    UpdateListening(self)
end

local function UpdateSelected(frame)
    if frame.Achievement then
        frame:UpdateSelected()
    end
end

-- offset: where the list was scrolled to; moved: how much higher what is above that has become
local function KeepInPlace(self, offset, moved)
    local range = self.ScrollBox:GetDerivedScrollRange()
    if moved ~= 0 and range > 0 then
        self.ScrollBox:SetScrollPercentage(max(0, min(1, (offset + moved) / range)), ScrollBoxConstants.NoScrollInterpolation)
    end
end

-- The rows in view, then the list around them
local function LayOut(self, moved)
    local box = self.ScrollBox
    box:ForEachFrame(UpdateSelected)
    local offset = box:GetDerivedScrollOffset()
    box:FullUpdate(ScrollBoxConstants.UpdateImmediately)
    KeepInPlace(self, offset, moved)
end

-- How high the open one is when all of it stands above what is in view, else nil: what is in view then moves with its height
local function GetHeightAboveView(self)
    if not self.Opened then
        return
    end
    local box = self.ScrollBox
    local index = box:GetDataProvider():FindIndex(GetElement(self, self.Opened))
    return index and box:GetExtentUntil(index) + self.OpenedHeight <= box:GetDerivedScrollOffset() and self.OpenedHeight or nil
end

-- withAdded: also what the features show below it
local function FollowGame(self, withAdded)
    if self.Opened and self:IsVisible() and (self.Block:HasChanged() or withAdded and self.Block:HasAddedChanged()) then
        local heightAbove = GetHeightAboveView(self)
        Open(self)
        LayOut(self, heightAbove and (self.OpenedHeight or rowHeight) - heightAbove or 0)
    end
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
    local heightAbove = retainScrollPosition and GetHeightAboveView(self)
    local offset = heightAbove and self.ScrollBox:GetDerivedScrollOffset()
    Open(self) -- first: the list asks how high its row is
    self.ScrollBox:SetDataProvider(provider, retainScrollPosition)
    if heightAbove then
        KeepInPlace(self, offset, (self.OpenedHeight or rowHeight) - heightAbove)
    end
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
    Open(self) -- none is, among results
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
        if tab.SelectedCategory and tab.SelectedCategory.IsSummary then -- back on the start page, while the results still stand here
            modernWindow.DrawRightSide()
            return
        end
        local isSameCategory = self.ShownCategory == tab.SelectedCategory
        -- One the filters hide was let through when it was selected, and a search changes nothing about that
        local selected = not self.HasChanged and tab.SelectedAchievement or nil
        if selected then
            modernWindow.LetThrough(selected, tab.SelectedCategory)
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

local function IsBefore(self, achievement, other)
    local provider = self.ScrollBox:GetDataProvider()
    local index, otherIndex = provider:FindIndex(GetElement(self, achievement)), provider:FindIndex(GetElement(self, other))
    return index ~= nil and otherIndex ~= nil and index < otherIndex
end

local function SetSelected(self, achievement)
    local moved = 0
    if self.Opened and achievement and IsBefore(self, self.Opened, achievement) then
        moved = rowHeight - self.OpenedHeight -- it closes above this one
    end
    self.Window.Tab.SelectedAchievement = achievement
    Open(self)
    LayOut(self, moved)
    addon.Slots.SelectionWatchers.Selected(self.Window.Tab, self.Window)
end

function list:ClearFullSelection()
    SetSelected(self, nil)
end

function list:ToggleSelected(achievement)
    SetSelected(self, achievement ~= self.Window.Tab.SelectedAchievement and achievement or nil)
    ScrollToAchievement(self, achievement, ScrollBoxConstants.AlignNearest) -- also one that closed around a list scrolled far into it
end

-- Selects the achievement and brings its row into view (Gui/Windows.lua). Listed anew, since one the filters hide is only
-- let through now; one that is not, such as out of the browsing history, only gets its category shown, as in today's
function list:ShowAchievement(achievement)
    Redraw(self)
    local isListed = self.ScrollBox:GetDataProvider():FindIndex(GetElement(self, achievement)) ~= nil
    SetSelected(self, isListed and achievement or nil)
    if isListed then
        ScrollToAchievement(self, achievement)
    end
end

-- The ticks of the rows follow what the game tracks while their list is shown
local function OnTracking(self, event, ...)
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

local function StartTracking(self)
    self:RegisterEvent("CONTENT_TRACKING_UPDATE")
    self.ScrollBox:ForEachFrame(function(frame) -- tracked or no longer while the window was closed
        if frame.Achievement then
            frame:UpdateTracked()
        end
    end)
end

local function StopTracking(self)
    self:UnregisterEvent("CONTENT_TRACKING_UPDATE")
end

-- For a list of rows that hears nothing else (StartPage.lua)
function modernWindow.FollowTracking(shownList)
    shownList:SetScript("OnEvent", OnTracking)
    shownList:SetScript("OnShow", StartTracking)
    shownList:SetScript("OnHide", StopTracking)
end

local function OnEvent(self, event, ...)
    if event == "CRITERIA_UPDATE" then
        if not self.IsWaiting then
            self.IsWaiting = true
            C_Timer.After(1, self.OnWaited)
        end
        return
    end
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        C_Timer.After(0, self.OnCombat) -- the lockdown starts only after the event
        return
    end
    OnTracking(self, event, ...)
end

local function OnShow(self)
    StartTracking(self)
    UpdateListening(self)
    FollowGame(self, true) -- what was done while it was closed
end

local function OnHide(self)
    StopTracking(self)
    self:UnregisterEvent("CRITERIA_UPDATE")
    self:UnregisterEvent("PLAYER_REGEN_DISABLED")
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
end

-- shownList: what holds the rows, with a ScrollBox and its Window; Opened and OpenedHeight as this file's list has them, Query
-- while it shows results, IsStartPage for the latest achievements (StartPage.lua)
function modernWindow.CreateAchievementView(window, shownList)
    local view = CreateScrollBoxListLinearView()
    local function DrawRow(button, element)
        if not button.Label then
            MakeRow(button)
        end
        button.Window, button.List = window, shownList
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
        if not element.Achievement then
            return headerHeight
        end
        return element.Achievement == shownList.Opened and shownList.OpenedHeight or rowHeight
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
    modernWindow.AddScrollList(made, modernWindow.CreateAchievementView(window, made))
    made.ScrollBox:SetDataProvider(CreateDataProvider()) -- the window can open on the start page and select a category from there

    made.OnWaited = function() -- made once, not at every event
        made.IsWaiting = nil
        FollowGame(made)
    end
    made.OnCombat = function()
        FollowGame(made, true)
    end
    made:SetScript("OnEvent", OnEvent)
    made:SetScript("OnShow", OnShow)
    made:SetScript("OnHide", OnHide)
    addon.Changes.Listen(made)
end