local _, addon = ...
local modernWindow = addon.ModernWindow

-- What the window has open (Gui/Windows.lua), and how the shared code reaches its two lists. One tab so far. It lists no
-- Summary and nothing below one.

local tabName = "Expansions"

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

-- Made with the frame, so the tab's filters are the character's before its first count
function modernWindow.NewWindow()
    local window = addon.Windows.New(ShowSubFrames, modernWindow.Open)
    window.HidesSummary = true
    window.GetFirstCategory = GetFirstCategory
    addon.Filters:ResetForWindow()
    window:OpenTab(tabName)
    modernWindow.Window = window
    return window
end