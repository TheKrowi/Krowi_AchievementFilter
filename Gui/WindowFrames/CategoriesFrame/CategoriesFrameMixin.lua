local _, addon = ...

KrowiAF_CategoriesFrameMixin = {ChangeKinds = {"Earned", "Filters", "Lists", "Loaded"}} -- Data/Changes.lua

local function CreateScrollView(self)
	self.ScrollView = CreateScrollBoxListLinearView()
	self.ScrollView:SetElementInitializer("KrowiAF_CategoryButton_Template", function(button, category)
		button:SetCategory(category)
	end)
	self.ScrollView:SetElementIndentCalculator(function(category)
		if not category then
			return 0
		end
		return 2 + (category.Level - 1) * addon.Settings.Get("categories.indentation")
	end)
	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView)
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

function KrowiAF_CategoriesFrameMixin:SetRightPoint()
	self:SetPoint("RIGHT", AchievementFrameCategories, addon.Settings.Get("window.categoriesFrameWidthOffset"), 0)
	AchievementFrameCategoriesBG:SetWidth(self:GetWidth() - 4)
end

function KrowiAF_CategoriesFrameMixin:OnLoad()
	self.ScrollBox.wheelPanScalar = addon.Settings.Get("categories.mouseWheelPanScalar")
	self.ScrollBar.wheelPanScalar = addon.Settings.Get("categories.mouseWheelPanScalar")

	CreateScrollView(self)
	AddManagedScrollBarVisibilityBehavior(self)

	addon.Changes.Listen(self)
end

-- After the data loaded, or was loaded again, the tab starts over at its first category
local function StartOver()
	AchievementFrame.Header.Points:SetText()
	local selectedTab = addon.Gui.SelectedTab
	selectedTab.SelectedCategory = nil
	selectedTab:ShowSubFrames() -- shows this frame again, which updates it
end

function KrowiAF_CategoriesFrameMixin:OnChanged()
	if addon.Changes.HasMissed(self, "Loaded") and addon.Gui.SelectedTab then
		StartOver()
		return
	end
	self:Update()
end

local function RestoreScrollPosition(frame)
	local selectedTab = addon.Gui.SelectedTab
	if selectedTab == nil then
		return
	end
	if selectedTab.SelectedCategory and selectedTab.CategoryScrollPercentage then
		frame.ScrollBox:SetScrollPercentage(selectedTab.CategoryScrollPercentage)
	end
end

function KrowiAF_CategoriesFrameMixin:OnShow()
    self:SetRightPoint()
    AchievementFrameCategories:Hide()
    AchievementFrameWaterMark:SetTexture(addon.Gui.SelectedTab and addon.Gui.SelectedTab.WaterMark or "Interface/AchievementFrame/UI-Achievement-AchievementWatermark")
    self:Update()
    addon.Changes.SetSeen(self)
    RestoreScrollPosition(self)
end

function KrowiAF_CategoriesFrameMixin:OnHide()
	AchievementFrameCategories:Show()
	AchievementFrameCategoriesBG:SetWidth(195)
end

local function GetDisplayCategories(displayCategories, category, getAchNums)
    if category.NotHidden or category.AlwaysVisible or category.HasFlexibleData then -- If already visible, keep visible
        if category.Parent.TabName ~= nil then -- a top-level category, counted with everything below it
            if getAchNums then
                category:GetAchievementNumbers()
            else
                addon.Counts.Refresh(category)
            end
        end
        if category.NumOfAch > 0 or category.AlwaysVisible then
            tinsert(displayCategories, category)
        end
    end

    local children = category.Children
    if children then
        for _, child in next, children do
            GetDisplayCategories(displayCategories, child, getAchNums)
        end
    end
end

local function UpdateDataProvider(self, categories, retainScrollPosition)
	local newDataProvider = CreateDataProvider()
	for _, category in next, categories do
		newDataProvider:Insert(category)
	end
	self.ScrollBox:SetDataProvider(newDataProvider, retainScrollPosition)
end

-- Counts what is not right any more (Data/Counts.lua); getAchNums: all of the tab, right or not
function KrowiAF_CategoriesFrameMixin:Update(getAchNums, retainScrollPosition)
	local selectedTab = addon.Gui.SelectedTab
	if selectedTab == nil then
		return
	end

	local displayCategories = {}
	local categories = addon.Gui.SelectedTab:GetCategories()
    if not categories then -- not loaded yet, or failed to load: the list of the tab before goes (#337's look gate)
        self.ScrollBox:SetDataProvider(CreateDataProvider())
        return
    end

	addon.Data.GetCurrentZoneAchievements()

	for _, category in next, categories do
		GetDisplayCategories(displayCategories, category, getAchNums)
	end
	if not addon.Util.TableFindKeyByValue(displayCategories, selectedTab.SelectedCategory) then
		selectedTab.SelectedCategory = displayCategories[1]
		selectedTab:ShowSubFrames()
	end
	UpdateDataProvider(self, displayCategories, retainScrollPosition)
end

local function OpenCloseCategory(targetCategory, category)
	if category.Level == targetCategory.Level and category.Parent == targetCategory.Parent then -- Category on same level and same parent
		category.NotCollapsed = nil
	end
	if category.Level > targetCategory.Level then -- Category on higher level
		if category.Parent == targetCategory then -- Show child of clicked button
			category.NotHidden = true
		else
			category.NotHidden = nil -- Hide the rest
		end
		category.NotCollapsed = nil
	end

	local children = category.Children
	if children then
		for _, child in next, children do
			OpenCloseCategory(targetCategory, child)
		end
	end
end

local function ExpandCategory(categories, targetCategory)
	for _, category in next, categories do
		OpenCloseCategory(targetCategory, category)
	end
	targetCategory.NotCollapsed = true
end

-- What ExpandCategory once per level of the path leaves, in one walk: a category is shown when its parent is on the path
-- and expanded when it is on the path itself
local function ExpandPath(path, category)
    category.NotHidden = path[category.Parent]
    category.NotCollapsed = path[category]

    local children = category.Children
    if children then
        for _, child in next, children do
            ExpandPath(path, child)
        end
    end
end

local function HideCategory(targetCategory, category)
	if category.Level > targetCategory.Level then
		category.NotHidden = nil
	end

	local children = category.Children
	if children then
		for _, child in next, children do
			HideCategory(targetCategory, child)
		end
	end
end

local function CollapseCategory(categories, targetCategory)
	for _, category in next, categories do
		HideCategory(targetCategory, category)
	end
	targetCategory.NotCollapsed = nil
end

function KrowiAF_CategoriesFrameMixin:ExpandToCategory(category)
    local selectedTab = addon.Gui.SelectedTab
    if selectedTab == nil then
        return
    end

    category = category:GetMergedCategory()
    local categoriesTree = category:GetTree()

    local categories = selectedTab:GetCategories()
    if not categories then
        return
    end
    local path = {}
    for _, pathCategory in next, categoriesTree do
        path[pathCategory] = true
    end
    for _, topLevel in next, categories do
        ExpandPath(path, topLevel)
    end
    categoriesTree[1].NotCollapsed = true -- the tab root, which the walk does not visit
    selectedTab.SelectedCategory = category
end

function KrowiAF_CategoriesFrameMixin:ShowSubFrame(category)
	if category.IsSummary then
		KrowiAF_AchievementsFrame:Hide()
		KrowiAF_SummaryFrame:Show()
	else
		KrowiAF_SummaryFrame:Hide()
		KrowiAF_AchievementsFrame:Show()
		KrowiAF_AchievementsFrame:ClearFullSelection()
		KrowiAF_AchievementsFrame:Update()
	end
end

function KrowiAF_CategoriesFrameMixin:SelectCategory(category)
	local selectedTab = addon.Gui.SelectedTab
	if not selectedTab then
		return
	end

	local prevCategory = selectedTab.SelectedCategory

	local categories = selectedTab:GetCategories()
    if not categories then
        return
    end
	if category == selectedTab.SelectedCategory and category.NotCollapsed then
		CollapseCategory(categories, category)
	else
		ExpandCategory(categories, category)
		selectedTab.SelectedCategory = category
	end
    self:Update(nil, true)

	if prevCategory == selectedTab.SelectedCategory and prevCategory.HasFlexibleData ~= true then
		-- If this category was selected already, bail after changing collapsed states.
		return
	end

	self:ShowSubFrame(selectedTab.SelectedCategory)
end