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

-- [[ A button of the row ]] --

local ring = "Interface/Calendar/UI-Calendar-Button" -- the game's calendar button: its gold ring
local roundMask = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local traceInset, iconInset = 6, 7 -- inside the ring: a dark circle, then the icon a pixel smaller, so the ring frames it

-- A round texture inside the ring, inset pixels from the button's edges
local function RoundTexture(button, layer, subLevel, inset)
    local mask = button:CreateMaskTexture()
    mask:SetTexture(roundMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("TOPLEFT", inset, -inset)
    mask:SetPoint("BOTTOMRIGHT", -inset, inset)
    local texture = button:CreateTexture(nil, layer, nil, subLevel)
    texture:SetPoint("TOPLEFT", inset, -inset)
    texture:SetPoint("BOTTOMRIGHT", -inset, inset)
    texture:AddMaskTexture(mask)
    return texture, mask
end

local function RingTexture(button, left, right)
    local texture = button:CreateTexture()
    texture:SetTexture(ring)
    texture:SetTexCoord(left, right, 0, 0.78125)
    texture:SetAllPoints()
    return texture
end

-- A round button with the icon in a gold ring, as the calendar's
function headerButtons.NewRound(parent, icon)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(40, 40)
    button:SetNormalTexture(RingTexture(button, 0, 0.390625))
    button:SetPushedTexture(RingTexture(button, 0.5, 0.890625))
    -- the icon over the calendar's page, traced by a dark circle; a skin with square buttons hides both rounds
    button.Trace = RoundTexture(button, "OVERLAY", 1, traceInset)
    button.Trace:SetColorTexture(0, 0, 0, 0.85)
    button.Icon, button.IconMask = RoundTexture(button, "OVERLAY", 2, iconInset)
    button.Icon:SetTexture(icon)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    highlight:SetBlendMode("ADD")
    highlight:SetAllPoints()
    button:SetHighlightTexture(highlight)
    return button
end

-- [[ The row ]] --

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