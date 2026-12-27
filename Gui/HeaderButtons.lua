local _, addon = ...
addon.Gui.HeaderButtons = {}
local headerButtons = addon.Gui.HeaderButtons

-- The row of buttons on the achievement window's header, right of the achievement points. The features fill it through
-- the slot (Slots.lua, HeaderButtons); the row makes their buttons when the window loads and places each after the one
-- before it, so a feature that is off leaves no hole and no feature knows another's button
-- (docs/work/2026-12-25-calendar-feature).

local buttons = {}

-- Classic's header holds the search box right of the first button, in Blizzard's dropdown inset
-- (Gui/WindowFrames/Search/Search.lua), so there the second one goes right of it, at the header's right end (Krowi,
-- 2026-12-05)
local function Place(button, previous)
    local x, y = button.OffsetX or 0, button.OffsetY or 0
    if not previous then
        button:SetPoint("LEFT", AchievementFrame.Header.PointBorder, "RIGHT", x, y)
    elseif previous == buttons[1] and not addon.Util.IsModern then
        button:SetPoint("LEFT", addon.Windows.Today.SearchBox, "RIGHT", 2 + x, y)
    else
        button:SetPoint("LEFT", previous, "RIGHT", x, y)
    end
end

function headerButtons.Layout()
    local previous
    for _, button in ipairs(buttons) do
        button:ClearAllPoints()
        Place(button, previous)
        previous = button
    end
end

-- A skin's own place for the row: place(button, previous) anchors one button, previous nil for the first
function headerButtons.SetPlace(place)
    Place = place
    headerButtons.Layout()
end

-- Once, when the achievement window has loaded and the search box is made (Gui/Gui.lua)
function headerButtons.Load()
    for _, entry in ipairs(addon.Slots.HeaderButtons.Entries) do
        local button = addon.Slots.HeaderButtons.Make(entry, AchievementFrame.Header)
        if button then -- none from one that raised
            tinsert(buttons, button)
        end
    end
    headerButtons.Layout()
end