local _, addon = ...
local modernWindow = addon.ModernWindow

-- The tabs that show what the game itself lists, with a pair of lists of their own in the same two insets. The addon has no data on
-- it, so none of its filters, counts or categories have a part in them, and the addon's tab that was open last stays the
-- window's Tab beneath. A tab adds itself here:
--   Name             as the player's options know it among Blizzard's tabs
--   Text             on its button
--   GetCategoryIds   the game's list of its categories
--   MakeList(inset)  the list on the right, with ShowCategory(category)
-- and what not every one has:
--   IsAvailable()       false: the game has none, so there is no button
--   GetCount(category)  the text at the end of a category's row
--   MakeMenu            the menu of a filter button of its own; without it the button is greyed
--   Events, IsChangedBy(event, ...)  what the game says when it lists something else, and whether this one is about the tab
-- and keeps for the session which category is selected and which is folded open, by id: the categories are read anew each
-- time the tab or the window opens.
modernWindow.GameTabs = {} -- by name
modernWindow.GameTabsOrder = {}
modernWindow.GameTab = nil -- the open one, nil while one of the addon's is

local gameTabsAddonName = "Blizzard_AchievementUI"
local list = {}
local row = {}

function modernWindow.AddGameTab(gameTab)
    gameTab.AddonName = gameTabsAddonName
    modernWindow.GameTabs[gameTab.Name] = gameTab
    tinsert(modernWindow.GameTabsOrder, gameTab.Name)
end

-- [[ The categories on the left ]] --

-- Each {Id, Name, Level, Parent, Children}, those without a parent in a list
local function ReadCategories(gameTab)
    local top, byId, parentIds = {}, {}, {}
    local ids = gameTab.GetCategoryIds()
    for _, id in ipairs(ids) do
        local name, parentId = GetCategoryInfo(id)
        byId[id], parentIds[id] = {Id = id, Name = name, Children = {}}, parentId
    end
    for _, id in ipairs(ids) do
        local category = byId[id]
        category.Parent = byId[parentIds[id]]
        tinsert(category.Parent and category.Parent.Children or top, category)
    end
    return top, byId
end

local function IsExpanded(gameTab, category)
    return gameTab.ExpandedIds ~= nil and gameTab.ExpandedIds[category.Id] or false
end

-- One path is open at a time, as on the addon's tabs
local function Expand(gameTab, category)
    gameTab.ExpandedIds = {}
    while category do
        gameTab.ExpandedIds[category.Id] = true
        category = category.Parent
    end
end

function row:OnClick()
    self:GetParentList():SelectCategory(self.Category)
end

function list:Draw()
    local gameTab = modernWindow.GameTab
    local provider = CreateDataProvider()
    local function Add(categories, level)
        for _, category in ipairs(categories) do
            category.Level = level
            provider:Insert(category)
            if IsExpanded(gameTab, category) then
                Add(category.Children, level + 1)
            end
        end
    end
    Add(self.Categories, 1)
    self.ScrollBox:SetDataProvider(provider, gameTab == self.ShownTab)
    self.ShownTab = gameTab
end

-- As on the addon's tabs: a click on the selected one folds it, on another one opens it
function list:SelectCategory(category)
    modernWindow.EndSearch()
    local gameTab = modernWindow.GameTab
    local isSelected = category.Id == gameTab.SelectedId
    if isSelected and IsExpanded(gameTab, category) then
        gameTab.ExpandedIds[category.Id] = nil
    else
        Expand(gameTab, category)
    end
    gameTab.SelectedId = category.Id
    self:Draw()
    if not isSelected then
        gameTab.List:ShowCategory(category)
    end
end

local function MakeList(inset)
    local made
    made = modernWindow.MakeCategoryList(inset, list, function(button, category)
        if not button.Label then
            modernWindow.MakeCategoryRow(button)
            button.GetParentList = function() return made end
            button:SetScript("OnClick", row.OnClick)
        end
        button.Category = category
        local gameTab, isExpanded = modernWindow.GameTab, nil
        if #category.Children > 0 then
            isExpanded = IsExpanded(gameTab, category)
        end
        modernWindow.DrawCategoryRow(button, category.Name, category.Level, gameTab.GetCount and gameTab.GetCount(category) or "", isExpanded, category.Id == gameTab.SelectedId)
    end)
    made:SetScript("OnEvent", function(_, event, ...)
        if modernWindow.GameTab.IsChangedBy(event, ...) then
            modernWindow.DrawGameTab()
        end
    end)
    made:SetScript("OnHide", made.UnregisterAllEvents)
    return made
end

-- [[ The window ]] --

-- For the open one only
local function Listen(categoriesFrame, gameTab)
    categoriesFrame:UnregisterAllEvents()
    for _, event in ipairs(gameTab.Events or {}) do
        categoriesFrame:RegisterEvent(event)
    end
end

-- The button of the open tab: its own when it has one, but the addon's over the results of a search
local function ShowFilterButton(gameTab)
    local frame = KrowiAF_ModernWindow
    if gameTab and gameTab.MakeMenu and not gameTab.FilterButton then
        gameTab.FilterButton = modernWindow.MakeFilterButtonFrame(frame)
        gameTab.FilterButton:SetupMenu(gameTab.MakeMenu)
    end
    local own = gameTab and gameTab.FilterButton
    for _, other in next, modernWindow.GameTabs do
        if other.FilterButton then
            other.FilterButton:SetShown(other.FilterButton == own)
        end
    end
    frame.FilterButton:SetShown(not own)
    frame.FilterButton:SetEnabled(not gameTab)
end

-- Which of the lists show: the results of a search take the right side whatever tab is open
function modernWindow.ShowLists()
    local window, gameTab = modernWindow.Window, modernWindow.GameTab
    local isSearching = window.AchievementsFrame.Query ~= nil
    window.CategoriesFrame:SetShown(not gameTab)
    modernWindow.UpdateSelectedCategory(window.CategoriesFrame)
    window.AchievementsFrame:SetShown(not gameTab or isSearching)
    if window.GameCategoriesFrame then
        window.GameCategoriesFrame:SetShown(gameTab ~= nil)
        modernWindow.UpdateSelectedCategory(window.GameCategoriesFrame)
    end
    for name, other in next, modernWindow.GameTabs do
        if other.List then
            other.List:SetShown(gameTab ~= nil and name == gameTab.Name and not isSearching)
        end
    end
    ShowFilterButton(not isSearching and gameTab or nil) -- the addon's filters say nothing about what the game lists
    modernWindow.UpdateHeader()
end

-- The open one, read anew; the first category the first time, and when the one selected is gone
function modernWindow.DrawGameTab()
    local window, gameTab = modernWindow.Window, modernWindow.GameTab
    if not window.GameCategoriesFrame then
        window:AddPart("GameCategoriesFrame", MakeList(window.CategoriesFrame:GetParent()))
    end
    if not gameTab.List then
        gameTab.List = gameTab.MakeList(window.AchievementsFrame:GetParent())
    end
    modernWindow.ShowLists() -- first, so that the window is whole when the game stops what follows
    local categoriesFrame, byId = window.GameCategoriesFrame, nil
    categoriesFrame.Categories, byId = ReadCategories(gameTab)
    local category = byId[gameTab.SelectedId] or categoriesFrame.Categories[1]
    if category and category.Id ~= gameTab.SelectedId then
        gameTab.SelectedId = category.Id
        Expand(gameTab, category)
    end
    categoriesFrame:Draw()
    gameTab.List:ShowCategory(category)
    Listen(categoriesFrame, gameTab)
end