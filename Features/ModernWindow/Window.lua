local _, addon = ...
local modernWindow = addon.ModernWindow

-- What the window has open (Gui/Windows.lua), and how the shared code reaches its two lists. It lists no Summary
-- and nothing below one.

-- What belongs to the selected category
local function ShowSubFrames(window)
    window.AchievementsFrame:Update()
end

local function GetFirstCategory(_, categories)
    for _, category in ipairs(categories) do
        if not category.IsSummary then
            return category
        end
    end
end

-- Not a Summary, nor anything below one
function modernWindow.Lists(_, category)
    for _, pathCategory in ipairs(category:GetTree()) do
        if pathCategory.IsSummary then
            return false
        end
    end
    return true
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
    window.HidesSummary = true
    window.GetFirstCategory = GetFirstCategory
    window.Lists = modernWindow.Lists
    addon.Filters:ResetForWindow()
    modernWindow.Window = window
    return window
end