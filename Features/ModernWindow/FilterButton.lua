local _, addon = ...
local modernWindow = addon.ModernWindow

-- The filter button: Blizzard's, with the menu of the one in today's window. The filters are the same ones, so a pick in either
-- window reaches both.

function modernWindow.MakeFilterButton(frame)
    local button = CreateFrame("DropdownButton", nil, frame, "WowStyle1FilterDropdownTemplate")
    button:SetPoint("RIGHT", frame.SwitchButton, "LEFT", -8, 0)
    Mixin(button, addon.FilterButtonMenu)
    button:MakeMenuBuilder()
    frame.FilterButton = button
end