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
local function Compare(unit)
    if not modernWindow.CanCompare(unit) then -- out of reach since the menu opened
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
    rootDescription:CreateDivider()
    local entry = rootDescription:CreateButton(addon.L["Compare in the Modern Window"], function()
        Compare(unit)
    end)
    entry:SetEnabled(modernWindow.CanCompare(unit))
end

function modernWindow.LoadPlayerMenu()
    for _, tag in ipairs(menuTags) do
        Menu.ModifyMenu(tag, AddEntry)
    end
end