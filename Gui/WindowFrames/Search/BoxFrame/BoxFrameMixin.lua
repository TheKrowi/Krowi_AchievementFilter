local _, addon = ...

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
	if strlen(self:GetText()) < addon.Settings.Get("searchBox.minimumCharactersToSearch") and not string.match(self:GetText():lower(), "^#") then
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

local function SearchAchievement(text, achievement, results, excludeExcluded, excludeTracking)
	local id, name, _, _, _, _, _, description, _, _, rewardText, _, _, _, _ = GetAchievementInfo(achievement.Id)
	if not id then
		return
	end
	if (addon.Settings.GetObject("search").SearchIds and string.find(tostring(id), text, 1, true))
			or (addon.Settings.GetObject("search").SearchNames and string.find(name:lower(), text, 1, true))
			or (addon.Settings.GetObject("search").SearchDescriptions and string.find(description:lower(), text, 1, true))
			or (addon.Settings.GetObject("search").SearchRewards and string.find(rewardText:lower(), text, 1, true)) then
		if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
			local value = 1
			if addon.Settings.Get("searchBox.onlySearchFiltered") then
				local category
				if addon.Settings.GetObject("filters").MergeSmallCategories then
					category = achievement:GetMergedCategory() -- This way we get the parent category
				end
				category = category or achievement.Category
				-- its tab's filters; an achievement in no category, or under a tree without a tab, meets the all-tabs
				-- filters (docs/work/2026-12-05-filters-suite)
				local tree = category and category:GetTree()
				local tab = tree and addon.Tabs[tree[1].TabName]
				local filters = tab and tab.Filters or addon.Settings.GetObject("filters")
				value = addon.Filters.Validate(filters, achievement)
			end
			if value > 0 then
				achievement.Name = name
				tinsert(results, achievement)
			end
		end
	end
end

local function SearchAchievements(text, numAchievementIds, results, excludeExcluded, excludeTracking)
	local achievement
	for i = 1, numAchievementIds do
		achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
		if achievement then
			SearchAchievement(text, achievement, results, excludeExcluded, excludeTracking)
		end
	end
	return results
end

local function SearchAchievementIds(text, numAchievementIds, results, excludeExcluded, excludeTracking, showPlaceholders)
	local achievement
	for i = 1, numAchievementIds do
		achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
		if string.find(tostring(achievement.Id):lower(), string.sub(text, 2), 1, true) then
			if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
				if achievement.DoesNotExist == nil or (showPlaceholders and achievement.DoesNotExist) then
					tinsert(results, achievement)
				end
			end
		end
	end
	return results
end

-- Each achievement once, in the order first found
local function DistinctTable(tbl)
	local seen, res = {}, {}
	for _, v in ipairs(tbl) do
		if not seen[v] then
			seen[v] = true
			res[#res + 1] = v
		end
	end
	return res
end

-- By the game's name, equal names by id (docs/work/2026-12-05-filters-suite); a name match already holds its name
-- (SearchAchievement), so the game is asked only for the criteria matches'
local function SortByName(results)
	local names = {}
	for _, achievement in next, results do
		local name = achievement.Name
		if not name then
			name = select(2, GetAchievementInfo(achievement.Id))
		end
		names[achievement] = name or ""
	end
	table.sort(results, function(a, b)
		if names[a] == names[b] then
			return a.Id < b.Id
		end
		return names[a] < names[b]
	end)
	return results
end

-- text: the query without the "@" prefix
local criteriaCache
local function SearchCriteria(text, numAchievementIds, results, excludeExcluded, excludeTracking)
	local achievement
	if criteriaCache == nil then
		criteriaCache = {}
		local numCriteria, criteriaString
		for i = 1, numAchievementIds do
			achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
			numCriteria = addon.GetAchievementNumCriteria(achievement.Id)
			for j = 1, numCriteria do -- Build the cache the first time to limit API requests
				criteriaString = addon.GetAchievementCriteriaInfo(achievement.Id, j) or "" -- Custom criteria can resolve to no text
				tinsert(criteriaCache, {Achievement = achievement, CriteriaString = criteriaString})
			end
		end
	end

	local criteriaString
	for _, criteria in next, criteriaCache do
		achievement, criteriaString = criteria.Achievement, criteria.CriteriaString
		if string.find(criteriaString:lower(), text, 1, true) then
			if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
				tinsert(results, achievement)
			end
		end
	end
	return DistinctTable(results)
end

local function GetSearchResults(text)
	text = text:lower()
	local results = {}

	local numAchievementIds = #addon.Data.AchievementIds
	local excludeExcluded = addon.Settings.Get("searchBox.excludeExcluded")
	local excludeTracking = not addon.Settings.Get("categories.trackingAchievements.doLoad")
	local showPlaceholders = addon.Settings.Get("advanced.placeholdersFilter") and addon.Settings.GetObject("filters").ShowPlaceholders

	if string.match(text, "^#") then
		results = SearchAchievementIds(text, numAchievementIds, results, excludeExcluded, excludeTracking, showPlaceholders)
	elseif string.match(text, "^@") then
		results = SortByName(SearchCriteria(string.sub(text, 2), numAchievementIds, results, excludeExcluded, excludeTracking))
	else
		results = SearchAchievements(text, numAchievementIds, results, excludeExcluded, excludeTracking)
		if addon.Settings.GetObject("search").SearchCriteria then
			results = SearchCriteria(text, numAchievementIds, results, excludeExcluded, excludeTracking)
		end
		results = SortByName(results)
	end

    return results
end

-- The results for a query without a frame, for the filters suite (Tests/Filters.lua); not a method, it takes no self
KrowiAF_SearchBoxFrameMixin.GetResults = GetSearchResults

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

	if strlen(self:GetText()) >= addon.Settings.Get("searchBox.minimumCharactersToSearch") or string.match(self:GetText():lower(), "^#") then
		self.Results = GetSearchResults(self:GetText())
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
			self.Results = GetSearchResults(self:GetText())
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