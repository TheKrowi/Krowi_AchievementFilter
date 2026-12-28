local _, addon = ...
local modernWindow = addon.ModernWindow

-- What the window has open (Gui/Windows.lua), and how the shared code reaches its two lists. One tab so far. It lists no
-- Summary and nothing below one.

local tabName = "Expansions"

-- What belongs to the selected category
local function ShowSubFrames()
end

local function GetFirstCategory(_, categories)
    for _, category in ipairs(categories) do
        if not category.IsSummary then
            return category
        end
    end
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