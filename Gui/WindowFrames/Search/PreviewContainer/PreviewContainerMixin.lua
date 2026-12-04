local _, addon = ...

KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin = CreateFromMixins(KrowiAF_SearchPreviewButtonMixin)

local function ShowSearchResultsAsCategory(query, results)
    for i = 1, #addon.SpecialCategories.SearchResults do
        local category = addon.SpecialCategories.SearchResults[i]
        category.Achievements = addon.Settings.GetEntry("categories.shownOnTab", "SearchResults", i) and results or nil
        category.Name = addon.L["Search Results"] .. " (" .. query .. ")"
        category.CountsDirty = true
    end
    for i = 1, #addon.SpecialCategories.SearchResults do
        if addon.Settings.GetEntry("categories.shownOnTab", "SearchResults", i) then
            KrowiAF_SelectCategory(addon.SpecialCategories.SearchResults[i])
            return
        end
    end
end

local function ShowSearchResultsAsFrame(query, results)
    KrowiAF_SearchResultsFrame:Update(query, results)
    if #results == 0 then
        KrowiAF_SearchResultsFrame:Hide()
        return
    end
    KrowiAF_SearchResultsFrame:Show()
end

function KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin:OnClick()
    local results = KrowiAF_SearchBoxFrame.Results

    if addon.Settings.Get("searchBox.showAllResultsInCategory") then
        -- Search Results exists once the login load made the special categories (docs/work/2026-12-04-early-login-reads)
        if not addon.LoadState.AreSpecialCategoriesLoaded() then
            addon.LoadState.StillLoading(addon.L["Still loading try again"])
            return
        end
        ShowSearchResultsAsCategory(KrowiAF_SearchBoxFrame:GetText(), results)
    else
        ShowSearchResultsAsFrame(KrowiAF_SearchBoxFrame:GetText(), results)
    end

    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    KrowiAF_SearchBoxFrame:ClearFocus()
    self:GetParent():Hide()
end

KrowiAF_SearchPreviewContainerMixin = {}

function KrowiAF_SearchPreviewContainerMixin:OnShow()
    self:SetFrameLevel(self:GetParent():GetFrameLevel() + 7)
    self.ShowFullSearchResultsButton:SetPoint("TOP", self.Buttons[self:GetNumButtons()], "BOTTOM")
end

function KrowiAF_SearchPreviewContainerMixin:GetNumButtons()
    return min(#self.Buttons, addon.Settings.Get("searchBox.numberOfSearchPreviews"))
end

function KrowiAF_SearchPreviewContainerMixin:SelectNext(numResults)
    numResults = min(numResults, self:GetNumButtons())
    local showFullSearchResultsButton = self.ShowFullSearchResultsButton
    local buttons = self.Buttons
    for i = 1, numResults do
        local button = buttons[i - 1]
        if button == nil then
            if showFullSearchResultsButton:IsShown() then
                button = showFullSearchResultsButton
            else
                button = buttons[numResults]
            end
        end
        if button.IsSelected then
            buttons[i]:Highlight()
            return
        end
    end
    if showFullSearchResultsButton:IsShown() then
        showFullSearchResultsButton:Highlight()
    else
        buttons[1]:Highlight()
    end
end

function KrowiAF_SearchPreviewContainerMixin:SelectPrevious(numResults)
    numResults = min(numResults, self:GetNumButtons())
    local showFullSearchResultsButton = self.ShowFullSearchResultsButton
    local buttons = self.Buttons
    for i = numResults, 1, -1 do
        local button = buttons[i + 1]
        if button == nil then
            if showFullSearchResultsButton:IsShown() then
                button = showFullSearchResultsButton
            else
                button = buttons[1]
            end
        end
        if button.IsSelected then
            buttons[i]:Highlight()
            return
        end
    end
    if showFullSearchResultsButton:IsShown() then
        showFullSearchResultsButton:Highlight()
    else
        buttons[numResults]:Highlight()
    end
end