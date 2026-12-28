local _, addon = ...

KrowiAF_CategoryButtonMixin = {}

function KrowiAF_CategoryButtonMixin:OnEnter()
	if self.showTooltipFunc then
		local extraText = self.Category.Tooltip
		if addon.Diagnostics.DebugEnabled() then
			if extraText then
				extraText = extraText .. "\r\n\r\n" ..  self.Category.Id
			else
				extraText = self.Category.Id
			end
		end
		self.showTooltipFunc(self, nil, extraText)
	end
end

function KrowiAF_CategoryButtonMixin:OnLeave()
	addon.ProgressBarLib.GameTooltipWithProgressBar:Hide()
end

function KrowiAF_CategoryButtonMixin:OnClick()
    addon.Windows.Of(self).CategoriesFrame:SelectCategory(self.Category)
end

local function SetType(self, category)
	if category.Parent.TabName ~= nil then
		self.Label:SetFontObject("GameFontNormal")
		self.BackgroundLeft:SetVertexColor(1, 1, 1)
		self.BackgroundMid:SetVertexColor(1, 1, 1)
		self.BackgroundRight:SetVertexColor(1, 1, 1)
		return
	end
	-- Not top level category
	self.Label:SetFontObject("GameFontHighlight")
	self.BackgroundLeft:SetVertexColor(0.6, 0.6, 0.6)
	self.BackgroundMid:SetVertexColor(0.6, 0.6, 0.6)
	self.BackgroundRight:SetVertexColor(0.6, 0.6, 0.6)
end

local function SetLabel(self, category)
	local children = category.Children
	local name = category.Name
	if children and #children > 0 and (category.ShowCollapseIcon or category.IsSummary) then
		local tab = addon.Windows.Of(self).Tab
		if tab and tab:IsExpanded(category) then
			name = "- " .. name
		else
			name = "+ " .. name
		end
	end
	self.Label:SetText(name)
end

function KrowiAF_CategoryButtonMixin:SetTooltipData(category)
	self.Text = category.Name
	self.NumOfAch, self.NumOfCompAch, self.NumOfNotObtAch, self.NumOfFutureAch = category.NumOfAch, category.NumOfCompAch, category.NumOfNotObtAch, category.NumOfFutureAch
	if category.IsSummary then
		self.showTooltipFunc = nil
	else
		self.showTooltipFunc = addon.Gui.ShowStatusBarTooltip
	end
end

function KrowiAF_CategoryButtonMixin:SetCategory(category)
	if not category then
		self.Category = nil
		return
	end

	self.Category = category
	SetType(self, category)
	SetLabel(self, category)
	self:SetTooltipData(category)

	local tab = addon.Windows.Of(self).Tab
	if not tab then
		return
	end

	if category == tab.SelectedCategory then
		self:LockHighlight()
	else
		self:UnlockHighlight()
	end
end