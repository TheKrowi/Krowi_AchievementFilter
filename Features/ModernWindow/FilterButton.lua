local _, addon = ...
local modernWindow = addon.ModernWindow

-- The filter button: Blizzard's, with the menu of the one in today's window. The filters are the same ones, so a pick in either
-- window reaches both.

-- Without its menu: a tab that shows what the game lists can have one of its own (GameTabs.lua)
function modernWindow.MakeFilterButtonFrame(frame)
    local button = CreateFrame("DropdownButton", nil, frame, "WowStyle1FilterDropdownTemplate")
    button:SetPoint("RIGHT", frame.LastHeaderButton, "LEFT", -8, 0)
    return button
end

function modernWindow.MakeFilterButton(frame)
    local button = modernWindow.MakeFilterButtonFrame(frame)
    Mixin(button, addon.FilterButtonMenu)
    button:Hide() -- Blizzard's builds the whole menu at once for a button that shows, not at the first click
    button:MakeMenuBuilder()
    button:Show()
    frame.FilterButton = button
end