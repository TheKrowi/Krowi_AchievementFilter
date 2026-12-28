local _, addon = ...
local achievementSearch = addon.Gui.AchievementSearch

KrowiAF_SearchBoxFrameMixin = {}

local function LoadOptionsMenuButton(self)
	self.OptionsMenuButton = CreateFrame("DropDownToggleButton", "KrowiAF_SearchOptionsMenuButton", self, "KrowiAF_SearchOptionsMenuButton_Template")
	local button = self.OptionsMenuButton
	button:SetFrameLevel(self:GetFrameLevel() + 7)
	button:SetPoint("LEFT", -6, 0)
end

local function LoadPreviewContainer(self)
	self.PreviewContainer = CreateFrame("Frame", "KrowiAF_SearchPreviewContainer", self, "KrowiAF_SearchPreviewContainer_Template")
	local container = self.PreviewContainer
	container:SetPoint("TOPLEFT", self, "BOTTOMLEFT", -4, 3)

    -- Populate the frame with buttons - doing this in code allows us to change the number of buttons later
    container.Buttons = {}
    for i = 1, addon.Settings.Get("searchBox.numberOfSearchPreviews") do
        container.Buttons[i] = CreateFrame("Button", "KrowiAF_SearchPreview" .. i, container, "KrowiAF_SearchPreviewButton_Template")
		if i == 1 then
    		container.Buttons[i]:SetPoint("TOPLEFT")
		else
        	container.Buttons[i]:SetPoint("TOPLEFT", container.Buttons[i - 1], "BOTTOMLEFT")
		end
    end

    local numButtons = #container.Buttons
    local showFullSearchResultsButton = container.ShowFullSearchResultsButton
    showFullSearchResultsButton:SetPoint("LEFT", container.Buttons[numButtons])
    showFullSearchResultsButton:SetPoint("RIGHT", container.Buttons[numButtons])

	self.HasStickyFocus = function()
		return DoesAncestryIncludeAny(container, GetMouseFoci())
    end
end

local function LoadResultsFrame(self)
    self.ResultsFrame = CreateFrame("Frame", "KrowiAF_SearchResultsFrame", AchievementFrame, "KrowiAF_SearchResultsFrame_Template")
	local frame = self.ResultsFrame
	frame.SearchBox = self
	frame:SetPoint("TOP", 0, -112)
	frame:SetPoint("BOTTOM", 0, 7)
end

function KrowiAF_SearchBoxFrameMixin:OnLoad()
	SearchBoxTemplate_OnLoad(self)
	self:SetFrameLevel(self:GetParent():GetFrameLevel() + 7)
	self.searchIcon:Hide()

	LoadOptionsMenuButton(self)
	LoadPreviewContainer(self)
	LoadResultsFrame(self)
end

function KrowiAF_SearchBoxFrameMixin:OnShow()
	if AchievementFrame.Header.RightDDLInset and addon.Util.IsClassicWithAchievements then
		AchievementFrame.Header.RightDDLInset:Show()
	end
	if not addon.Util.IsClassicWithAchievements then
		AchievementFrame.SearchBox:Hide()
		if AchievementFrame.HeaderDetails and AchievementFrame.HeaderDetails.Back then
			AchievementFrame.HeaderDetails.Back:Hide()
		end
	end
	self.OptionsMenuButton:Show()
end

function KrowiAF_SearchBoxFrameMixin:OnHide()
	if addon.Util.IsClassicWithAchievements and AchievementFrame.Header.RightDDLInset and not AchievementFrameFilterDropdown:IsShown() then
		AchievementFrame.Header.RightDDLInset:Hide()
	end
	if not addon.Util.IsClassicWithAchievements then
		AchievementFrame.SearchBox:Show()
		-- if AchievementFrame.Header.RightDDLInset then
		-- 	AchievementFrame.Header.RightDDLInset:Show();
		-- end
	end
	if not AchievementFrame:IsShown() then
		self:SetText("")
	end
	self.PreviewContainer:Hide()
	self.ResultsFrame:Hide()
	self.OptionsMenuButton:Hide()
end

function KrowiAF_SearchBoxFrameMixin:OnEnterPressed()
	if not achievementSearch.IsLongEnough(self:GetText()) then
		return
	end

	local showFullSearchResultsButton = self.PreviewContainer.ShowFullSearchResultsButton
	if showFullSearchResultsButton.IsSelected and showFullSearchResultsButton:IsShown() then
		showFullSearchResultsButton:Click()
	else
		local buttons = self.PreviewContainer.Buttons
		for _, button in next, buttons do
			if button.IsSelected and button:IsShown() then
				button:Click()
			end
		end
	end
end

-- The results for a query without a frame, for the filters suite (Tests/Filters.lua); not a method, it takes no self
KrowiAF_SearchBoxFrameMixin.GetResults = achievementSearch.GetResults

local function ShowSearchPreviewResults(self)
	local results = self.Results
	local numResults = #results
	local previewFrame = self.PreviewContainer
	if numResults > 0 then
		previewFrame.Buttons[1]:Highlight()
	end
	local buttons = previewFrame.Buttons
	local numButtons = previewFrame:GetNumButtons()
	local lastButton
	for i = 1, #buttons do
		if i <= numResults and i <= numButtons then
			local achievementId = results[i].Id
			local _, name, _, _, _, _, _, _, _, icon, _, _, _, _ = addon.GetAchievementInfo(achievementId)
			buttons[i].Name:SetText(name)
			buttons[i].Icon:SetTexture(icon)
			buttons[i].Achievement = results[i]
			buttons[i]:Show()
			lastButton = buttons[i]
		else
			buttons[i].AchievementID = nil
			buttons[i]:Hide()
		end
	end
	local showFullSearchResultsButton = previewFrame.ShowFullSearchResultsButton
	if numResults > numButtons then
		showFullSearchResultsButton:Show()
		lastButton = showFullSearchResultsButton
		showFullSearchResultsButton.Text:SetText(string.format(ENCOUNTER_JOURNAL_SHOW_SEARCH_RESULTS, numResults))
	else
		showFullSearchResultsButton:Hide()
	end
	if lastButton then
		previewFrame.BorderAnchor:SetPoint("BOTTOM", lastButton, "BOTTOM", 0, -8)
		previewFrame.Background:Hide()
		previewFrame:Show()
	else
		previewFrame:Hide()
	end
end

function KrowiAF_SearchBoxFrameMixin:OnTextChanged()
	SearchBoxTemplate_OnTextChanged(self)

	if achievementSearch.IsLongEnough(self:GetText()) then
		self.Results = achievementSearch.GetResults(self:GetText())
		ShowSearchPreviewResults(self)
	else
		self.PreviewContainer:Hide()
	end
end

function KrowiAF_SearchBoxFrameMixin:Focus()
	SearchBoxTemplate_OnEditFocusGained(self)
	self.ResultsFrame:Hide()

	if self:HasFocus() and strlen(self:GetText()) >= addon.Settings.Get("searchBox.minimumCharactersToSearch") then
		if addon.SearchOptions.Changed then
			self.Results = achievementSearch.GetResults(self:GetText())
		end
		ShowSearchPreviewResults(self)
	else
		self.PreviewContainer:Hide()
	end
end

function KrowiAF_SearchBoxFrameMixin:OnEditFocusGained()
	self:Focus()
end

function KrowiAF_SearchBoxFrameMixin:OnEditFocusLost()
	SearchBoxTemplate_OnEditFocusLost(self)
	self.PreviewContainer:Hide()
end

function KrowiAF_SearchBoxFrameMixin:OnKeyDown(key)
	local previewFrame = self.PreviewContainer
	if not previewFrame:IsShown() then -- No results to walk, or none yet
		return
	end
	if key == "UP" then
		previewFrame:SelectPrevious(#self.Results)
	elseif key == "DOWN" then
		previewFrame:SelectNext(#self.Results)
	end
end

function KrowiAF_SearchBoxFrameMixin:OnMouseDown(button)
	if addon.Settings.Get("searchBox.clearOnRightClick") then
		if button == "RightButton" then
			self:SetText("")
		end
	end
end