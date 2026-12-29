local _, addon = ...
local modernWindow = addon.ModernWindow

-- What the window has open (Gui/Windows.lua), and how the shared code reaches its two lists and its start page.

-- What stands on the right on the addon's tabs: the start page for a Summary, else the achievements. The results of a search
-- take that place whatever is open
function modernWindow.ShowRightSide()
    local window = modernWindow.Window
    local category, isSearching = window.Tab.SelectedCategory, window.AchievementsFrame.Query ~= nil
    local isOnStartPage = not isSearching and not modernWindow.GameTab and category ~= nil and category.IsSummary == true
    window.AchievementsFrame:SetShown(isSearching or not modernWindow.GameTab and not isOnStartPage)
    window.SummaryFrame:SetShown(isOnStartPage)
end

-- Neither on a tab of the game's
function modernWindow.DrawRightSide()
    local window = modernWindow.Window
    if window.AchievementsFrame:IsShown() then
        window.AchievementsFrame:OnOpen()
    elseif window.SummaryFrame:IsShown() then
        window.SummaryFrame:OnChanged()
        window.AchievementsFrame.ShownCategory = nil -- so what it lists next starts at the top, as after any other category
    end
end

-- What belongs to the selected category
local function ShowSubFrames()
    modernWindow.ShowRightSide()
    modernWindow.DrawRightSide()
end

-- The shared code asks for a tab with its window first
local function GoToTab(_, tabName)
    modernWindow.Open(tabName)
end

-- A scroll box over the whole of a list, with a bar that is there only when there is something to scroll
function modernWindow.AddScrollList(list, view)
    list.ScrollBar = CreateFrame("EventFrame", nil, list, "MinimalScrollBar")
    list.ScrollBar:SetPoint("TOPRIGHT", -4, -4)
    list.ScrollBar:SetPoint("BOTTOMRIGHT", -4, 4)
    list.ScrollBox = CreateFrame("Frame", nil, list, "WowScrollBoxList")
    ScrollUtil.InitScrollBoxListWithScrollBar(list.ScrollBox, list.ScrollBar, view)
    ScrollUtil.AddManagedScrollBarVisibilityBehavior(list.ScrollBox, list.ScrollBar,
        {CreateAnchor("TOPLEFT", list, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", list, "BOTTOMRIGHT", -18, 0)},
        {CreateAnchor("TOPLEFT", list, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", list, "BOTTOMRIGHT", 0, 0)})
end

-- Made with the frame, so the tabs' filters are the character's before its first count
function modernWindow.NewWindow()
    local window = addon.Windows.New(ShowSubFrames, GoToTab)
    addon.Filters:ResetForWindow()
    modernWindow.Window = window
    return window
end