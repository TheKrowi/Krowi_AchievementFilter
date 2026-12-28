local _, addon = ...

KrowiAF_CategoriesFrameMixin = {ChangeKinds = {"Earned", "Filters", "Lists", "Loaded"}} -- Data/Changes.lua

local function CreateScrollView(self)
	self.ScrollView = CreateScrollBoxListLinearView()
	self.ScrollView:SetElementInitializer("KrowiAF_CategoryButton_Template", function(button, category)
		button.Window = self.Window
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
local function StartOver(window)
	window.Tab.SelectedCategory = nil
	window:ShowSubFrames() -- shows this frame again, which updates it
end

function KrowiAF_CategoriesFrameMixin:OnChanged()
	local window = addon.Windows.Of(self)
	if addon.Changes.HasMissed(self, "Loaded") and window.Tab then
		StartOver(window)
		return
	end
	self:Update()
end

function KrowiAF_CategoriesFrameMixin:OnShow()
    self:SetRightPoint()
    AchievementFrameCategories:Hide()
    AchievementFrameWaterMark:SetTexture(addon.Gui.SelectedTab and addon.Gui.SelectedTab.WaterMark or "Interface/AchievementFrame/UI-Achievement-AchievementWatermark")
    self:Update()
    addon.Changes.SetSeen(self)
end

function KrowiAF_CategoriesFrameMixin:OnHide()
	AchievementFrameCategories:Show()
	AchievementFrameCategoriesBG:SetWidth(195)
end

local function UpdateDataProvider(self, categories, retainScrollPosition)
	local newDataProvider = CreateDataProvider()
	for _, category in next, categories do
		newDataProvider:Insert(category)
	end
	self.ScrollBox:SetDataProvider(newDataProvider, retainScrollPosition)
end

-- getAchNums: counts all of the tab, right or not (Gui/ListContents.lua)
function KrowiAF_CategoriesFrameMixin:Update(getAchNums, retainScrollPosition)
	local window = addon.Windows.Of(self)
	local tab = window.Tab
	if tab == nil then
		return
	end

	local displayCategories = addon.Gui.ListContents.GetCategories(window, getAchNums)
	if not displayCategories then -- not loaded yet, or failed to load: the list of the tab before goes (#337's look gate)
		self.ScrollBox:SetDataProvider(CreateDataProvider())
		return
	end

	if not addon.Util.TableFindKeyByValue(displayCategories, tab.SelectedCategory) then
		tab.SelectedCategory = displayCategories[1]
		window:ShowSubFrames()
	end
	UpdateDataProvider(self, displayCategories, retainScrollPosition)
end

function KrowiAF_CategoriesFrameMixin:ExpandToCategory(category)
    local tab = addon.Windows.Of(self).Tab
    if tab == nil then
        return
    end

    category = category:GetMergedCategory()
    if not tab:GetCategories() then
        return
    end
    tab:ExpandPath(category)
    tab.SelectedCategory = category
end

-- Selects the category with its path folded open, brings its row into view and shows what belongs to it
function KrowiAF_CategoriesFrameMixin:ShowCategory(category)
	self:ExpandToCategory(category)
	self:Update()

	if not self.ScrollBox:GetDataProvider() then
		return
	end

	self.ScrollBox:ScrollToElementData(category, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)

	self:ShowSubFrame(category)
end

function KrowiAF_CategoriesFrameMixin:ShowSubFrame(category)
	local window = addon.Windows.Of(self)
	local achievementsFrame, summaryFrame = window.AchievementsFrame, window.SummaryFrame
	if category.IsSummary then
		achievementsFrame:Hide()
		summaryFrame:Show()
	else
		summaryFrame:Hide()
		achievementsFrame:Show()
		achievementsFrame:ClearFullSelection()
		achievementsFrame:Update()
	end
end

function KrowiAF_CategoriesFrameMixin:SelectCategory(category)
	local tab = addon.Windows.Of(self).Tab
	if not tab then
		return
	end

	local prevCategory = tab.SelectedCategory

    if not tab:GetCategories() then
        return
    end
	if category == tab.SelectedCategory and tab:IsExpanded(category) then
		tab:Collapse(category)
	else
		tab:Expand(category)
		tab.SelectedCategory = category
	end
    self:Update(nil, true)

	if prevCategory == tab.SelectedCategory and prevCategory.HasFlexibleData ~= true then
		-- If this category was selected already, bail after changing collapsed states.
		return
	end

	self:ShowSubFrame(tab.SelectedCategory)
end