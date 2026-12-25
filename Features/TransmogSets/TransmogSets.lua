local _, addon = ...
addon.TransmogSets = {}
local feature = addon.TransmogSets

-- Transmog Sets (docs/work/2026-12-25-transmog-feature): the transmog sets an achievement asks for, as a line per item
-- slot in its tooltip and a submenu in its right-click menu. Its files, in load order (Files.xml): this registration, the
-- public API and the data kind (Api.lua), the tooltip's lines (Tooltip.lua), the menu entry (MenuEntry.lua), the settings
-- (Options.lua) and the help page (Help.lua). Only Retail's achievements have sets.

local function Start()
    feature.Tooltip.Create()
    addon.Slots.TooltipObjectives.Add(feature.Tooltip)
    addon.Slots.AchievementMenu.Add(feature.MenuEntry)
end

addon.Features.Register({
    Name = "TransmogSets",
    Title = addon.L["Transmog Sets"],
    Switch = "transmogSets.enabled",
    Start = Start
})

local function CheckDecFlags(flags, flag)
    return (flags / flag) % 2 >= 1
end

local function ClassCanUseSet(setInfo, classId)
    return CheckDecFlags(setInfo.classMask, math.pow(2, classId - 1))
end

local function FactionCanUseSet(setInfo, faction)
    return setInfo and (setInfo.requiredFaction == nil or setInfo.requiredFaction == faction)
end

-- The sets of the list the character's class and faction can use
function feature.GetUsableSets(transmogSetIds)
    local usableTransmogSetIds = {}
    local _, _, classId = UnitClass("player")
    local faction = UnitFactionGroup("player")
    for _, transmogSetId in next, transmogSetIds do
        local setInfo = C_TransmogSets.GetSetInfo(transmogSetId)
        if setInfo then
            if ClassCanUseSet(setInfo, classId) and FactionCanUseSet(setInfo, faction) then
                tinsert(usableTransmogSetIds, transmogSetId)
            end
        else
            addon.Diagnostics.Debug("No transmog info found for " .. transmogSetId)
        end
    end
    return usableTransmogSetIds
end