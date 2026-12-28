local _, addon = ...
local modernWindow = addon.ModernWindow

-- An entry in the menu of a right-click on a player: compares with that player in the modern window. Through the way
-- Blizzard offers for it, at the end of its menu, and for the same players as Blizzard's own Compare Achievements

local menuTags = {"MENU_UNIT_PLAYER", "MENU_UNIT_PARTY", "MENU_UNIT_RAID_PLAYER", "MENU_UNIT_ENEMY_PLAYER"} -- those with Blizzard's entry

-- An answer the game hides counts as a no
local function IsYes(value)
    return canaccessvalue(value) and value
end

local function IsNo(value)
    return canaccessvalue(value) and not value
end

local function IsOffered(unit)
    return IsYes(unit) and IsNo(UnitCanAttack("player", unit)) and IsYes(UnitIsHumanPlayer(unit)) and not IsYes(UnitIsUnit(unit, "player"))
end

-- On the tab the window has or last had; Guild has nothing to compare
local function Compare(unit, guid)
    -- Since the menu opened the player can be out of reach, or another one the target
    if not modernWindow.CanCompare(unit) or UnitGUID(unit) ~= guid then
        return
    end
    if not modernWindow.IsShown() then
        local name = modernWindow.GetOpenTabName() or modernWindow.GetShownTabs()[1]
        modernWindow.Open(name == "Guild" and "Expansions" or nil)
    end
    modernWindow.StartCompare(unit)
end

local function AddEntry(_, rootDescription, contextData)
    local unit = contextData and contextData.unit
    if not IsOffered(unit) then
        return
    end
    local canCompare = modernWindow.CanCompare(unit)
    local guid = canCompare and UnitGUID(unit)
    -- No divider or title above it: made by an addon in combat, those give "Interface action failed because of an AddOn"
    local entry = rootDescription:CreateButton(addon.L["Compare in the Modern Window"], function()
        Compare(unit, guid)
    end)
    entry:SetEnabled(canCompare)
end

function modernWindow.LoadPlayerMenu()
    for _, tag in ipairs(menuTags) do
        Menu.ModifyMenu(tag, AddEntry)
    end
end