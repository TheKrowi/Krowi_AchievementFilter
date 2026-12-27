local _, addon = ...

KrowiAF_AchievementsFrameMixin = {ChangeKinds = {"Earned", "Filters", "Order", "Lists", "Loaded", "Looks"}} -- Data/Changes.lua

local function CreateScrollView(self)
	local template = "KrowiAF_AchievementButton_" .. (addon.Settings.Get("achievements.compact") and "Small" or "Normal") .. "_Template"
    self.DummyFrame = CreateFrame("Button", nil, self, template)

	-- An element is an achievement, or the header of a merged category: a table with its HeaderText and its Height
	-- (GetListElements), which a hidden list keeps after the style changed
	local headerTemplate = "KrowiAF_AchievementsFrameHeader_Template"
	local function UpdateButton(button, achievement)
		button.Window = self.Window
		button.MergedCategory = self.MergedNames[achievement] -- before the row draws its achievement, which can show its tooltip
		button:Update(achievement)
		addon.Gui.AchievementsFrameHeader.UpdateRow(button)
	end
	local function UpdateHeader(header, element)
		header:Update(element)
	end
	self.ScrollView = CreateScrollBoxListLinearView()
	self.ScrollView:SetElementFactory(function(factory, element)
		if element.HeaderText then
			factory(headerTemplate, UpdateHeader)
		else
			factory(template, UpdateButton)
		end
	end)
	self.ScrollView:SetElementExtentCalculator(function(_, achievement) -- This fires before setting the elements
		if achievement.HeaderText then
			return achievement.Height
		end
		local tab = addon.Windows.Of(self).Tab
		local base = self.DummyFrame.CollapsedHeight
		if tab and SelectionBehaviorMixin.IsElementDataIntrusiveSelected(achievement) then
			base = base + (tab.Extend or 0)
		end
		return base
	end)
	-- One wheel step is one row. Unset, Blizzard takes the first element's height of the first list that scrolls and keeps
	-- it (GetPanExtent), and that element can be a header
	self.ScrollView:SetPanExtent(self.DummyFrame.CollapsedHeight)
    self.ScrollView:SetPadding(0, 0, 5, 5, 0)
	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView)
	ScrollUtil.AddResizableChildrenBehavior(self.ScrollBox)
end

local function AddManagedScrollBarVisibilityBehavior(self)
	local anchorsWithBar = {
        CreateAnchor("TOPLEFT", self, "TOPLEFT", 0, -5),
        CreateAnchor("BOTTOMRIGHT", self.ScrollBar, "BOTTOMLEFT", 0, 5)
    }

    local anchorsWithoutBar = {
        CreateAnchor("TOPLEFT", self, "TOPLEFT", 0, -5),
        CreateAnchor("BOTTOMRIGHT", self, "BOTTOMRIGHT", 0, 5)
    }

    ScrollUtil.AddManagedScrollBarVisibilityBehavior(self.ScrollBox, self.ScrollBar, anchorsWithBar, anchorsWithoutBar)
end

local function ScrollBoxSelectionChanged(self, achievement, selected)
	-- print("ScrollBoxSelectionChanged", achievement and achievement.Id, selected, achievement and achievement.selected)
	local window = addon.Windows.Of(self)
	local tab = window.Tab
	if not tab then
		return
	end

	--[[ Note
		This should fix the strange behaviour where achievements are partially selected when switching between tabs
	]]
	if achievement.selected == nil then
		return
	end

	if selected then
		tab.SelectedAchievement = achievement
	elseif achievement == tab.SelectedAchievement then
		tab.SelectedAchievement = nil
	end
	local button = self.ScrollBox:FindFrame(achievement)
	if not button then
		return
	end

	button:Update(achievement, nil, not achievement.selected)
	SetFocusedAchievement(achievement.Id)
	tab.Extend = button:GetHeight() - self.DummyFrame.CollapsedHeight

	-- print("Selecting", tab.SelectedAchievement and tab.SelectedAchievement.Id)
	if window == addon.Windows.Today then -- the watchers' own buttons are on that one
		addon.Slots.SelectionWatchers.Selected(tab)
	end
end

local function AddSelectionBehavior(self)
	self.SelectionBehavior = ScrollUtil.AddSelectionBehavior(self.ScrollBox, SelectionBehaviorFlags.Deselectable, SelectionBehaviorFlags.Intrusive)
	self.SelectionBehavior:RegisterCallback(SelectionBehaviorMixin.Event.OnSelectionChanged, ScrollBoxSelectionChanged, self)
end

function KrowiAF_AchievementsFrameMixin:OnLoad()
	self.ScrollBox.wheelPanScalar = addon.Settings.Get("achievements.mouseWheelPanScalar")
	self.ScrollBar.wheelPanScalar = addon.Settings.Get("achievements.mouseWheelPanScalar")

	CreateScrollView(self)
	AddManagedScrollBarVisibilityBehavior(self)
	AddSelectionBehavior(self)

	hooksecurefunc("AchievementFrame_ForceUpdate", function()
		self:ForceUpdate()
	end)

	addon.Changes.Listen(self)
end

function KrowiAF_AchievementsFrameMixin:OnChanged()
	self:ForceUpdate()
end

-- A tab with no category selected: its categories not loaded yet, failed to load (Data/LoadState.lua, docs/work/337-
-- handynotes-categories), or none selected. From OnShow and Update, so a tab switch while the window is open shows it
-- too, and the list of the tab before goes (docs/work/2026-12-04-early-login-reads, #337's look gate)
local function ShowNoCategoryText(self, tab)
	local text
	if not tab:GetCategories() then
		text = addon.LoadState.AreCategoriesLoaded() and addon.L["Categories failed to load"] or addon.L["Categories not loaded"]
		text = text:KAF_InjectAddonName()
	else
		text = addon.L["No category selected"]
	end
	self.ShownCategory, self.ShownElements = nil, nil
	self.ScrollBox:SetDataProvider(CreateDataProvider())
	self.Text:SetText(text)
	self.Text:Show()
end

function KrowiAF_AchievementsFrameMixin:OnShow()
	if addon.Changes.HasMissed(self) then
		self:ForceUpdate()
		addon.Changes.SetSeen(self)
	end

	local tab = addon.Windows.Of(self).Tab
	if not tab then
		return
	end

	self.Text:Hide()

	local selectedCategory = tab.SelectedCategory
	if not selectedCategory then
		ShowNoCategoryText(self, tab)
		return
	end

	if selectedCategory.IsCurrentZone then
		self:ForceUpdate()
	end
end

local function Validate(category, achievements, displayAchievements, defaultOrder)
	if not achievements then
		return
	end
	local filters = addon.Filters
	local current, ignoreFilters = filters:GetFilters(category), category.IgnoreFilters -- the same for every row of the list
	for _, achievement in next, achievements do
		if filters.Validate(current, achievement, ignoreFilters) > 0 then -- Greater than 0 means it can be shown
			tinsert(displayAchievements, achievement)
		end
		defaultOrder[achievement] = #displayAchievements
	end
end

-- category: the one the list shows, whose filters the achievements meet, also those of a category merged into it
local function GetFilteredAchievements(category, achievements)
	local displayAchievements = {}
	local defaultOrder = {}

	Validate(category, achievements, displayAchievements, defaultOrder)

	if #displayAchievements == 0 then
		return displayAchievements
	end

	return addon.Filters:Sort(displayAchievements, defaultOrder, category)
end

-- The category's own achievements, then each category merged into it under a header with its name, all sorted within
-- their group. The merged ones meet the filters as the category's own do, as its counts take them (Data/Counts.lua).
-- Second, the name of the merged category each achievement came from
local function GetListElements(category)
	local header, mergedNames = addon.Gui.AchievementsFrameHeader, {}
	local elements = GetFilteredAchievements(category, category.Achievements)
	for _, merged in next, category.MergedCategories or {} do
		local achievements = GetFilteredAchievements(category, merged.Achievements)
		if #achievements > 0 then
			if header.IsShownAfter(#elements) then
				tinsert(elements, {HeaderText = merged.Name, Height = header.GetHeight()})
			end
			for _, achievement in ipairs(achievements) do
				tinsert(elements, achievement)
				mergedNames[achievement] = merged.Name
			end
		end
	end
	return elements, mergedNames
end

local function UpdateDataProvider(self, elements, retainScrollPosition)
	local newDataProvider = CreateDataProvider()
	for _, element in ipairs(elements) do
		newDataProvider:Insert(element)
	end
	self.ScrollBox:SetDataProvider(newDataProvider, retainScrollPosition)
end

function KrowiAF_AchievementsFrameMixin:Update(retainScrollPosition)
	local tab = addon.Windows.Of(self).Tab
	if not tab then
		return
	end

	local selectedCategory = tab.SelectedCategory
	if not selectedCategory then
		ShowNoCategoryText(self, tab)
		return
	end

	-- Kept while the category stays the same, which speeds up scrolling
	local updateAchievements = self.ShownCategory ~= selectedCategory or selectedCategory.HasFlexibleData
	self.ShownCategory = selectedCategory
	if updateAchievements then
		addon.Counts.Refresh(selectedCategory:GetTopLevel()) -- the count merges the small categories into this one
		self.ShownElements, self.MergedNames = GetListElements(selectedCategory)
	end
	UpdateDataProvider(self, self.ShownElements, retainScrollPosition)

	self.Text:Hide()
	if #self.ShownElements == 0 then
		self.Text:SetText(addon.L["This category has no achievements"])
		self.Text:Show()
		return
	end

	-- Make sure the correct tooltip is shown when scrolling
	if self.HighlightedButton then
		self.HighlightedButton:ShowTooltip()
	end
end

function KrowiAF_AchievementsFrameMixin:SetHighlightedButton(button)
	self.HighlightedButton = button
end

function KrowiAF_AchievementsFrameMixin:ClearHighlightedButton()
	self.HighlightedButton = nil
end

function KrowiAF_AchievementsFrameMixin:ScrollToNearest(achievement)
	local scrollBox = self.ScrollBox
	scrollBox:RecalculateDerivedExtent()
	local dataIndex = scrollBox:FindFrameElementDataIndex(achievement)
	if not dataIndex then
		return
	end
	local scrollOffset = scrollBox:GetDerivedScrollOffset()
	local achievementButtonTop = scrollBox:GetExtentUntil(dataIndex)
	local achievementButtonBottom = achievementButtonTop + scrollBox:GetElementExtent(dataIndex)
	local scrollBoxHeight = scrollBox:GetVisibleExtent()
	if achievementButtonBottom > (scrollOffset + scrollBoxHeight) then
		scrollBox:ScrollToElementDataIndex(dataIndex, ScrollBoxConstants.AlignEnd)
	elseif achievementButtonTop < scrollOffset then
		scrollBox:ScrollToElementDataIndex(dataIndex, ScrollBoxConstants.AlignBegin)
	end
end

function KrowiAF_AchievementsFrameMixin:ClearFullSelection()
	local window = addon.Windows.Of(self)
	window.Objectives:Hide()
	window.Tab.SelectedAchievement = nil
	self.SelectionBehavior:ClearSelections()
end

function KrowiAF_AchievementsFrameMixin:ForceUpdate()
	-- Clear the cache
	self.ShownCategory, self.ShownElements = nil, nil

	-- Clear all selected achievements if they can not be shown anymore
	local window = addon.Windows.Of(self)
	for name, tab in next, window.Tabs do
		if tab.SelectedAchievement then
			if addon.Filters.Validate(addon.Tabs[name].Filters, tab.SelectedAchievement, tab.SelectedCategory.IgnoreFilters) < 0 then
				tab.SelectedAchievement = nil
			end
		end
	end

	if not self:IsShown() then
		return
	end

	local tab = window.Tab
	if not tab then
		return
	end
	if tab.SelectedCategory and tab.SelectedCategory.IsCurrentZone then
		addon.Data.GetCurrentZoneAchievements()
	end

	local buttons = self.ScrollView:GetFrames()
	for _, button in next, buttons do
		button.Achievement = nil
	end

	self:Update()

	if tab.SelectedAchievement then
		self.ScrollBox:ScrollToElementData(tab.SelectedAchievement, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
		-- print("forceupdate select")
		self.SelectionBehavior:SelectElementData(tab.SelectedAchievement)
		self:ScrollToNearest(tab.SelectedAchievement)
	end
end
