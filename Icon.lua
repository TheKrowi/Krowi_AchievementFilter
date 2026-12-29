local _, addon = ...
local icon = addon.Icon

-- The minimap icon's and the addon compartment's clicks and tooltip; a feature adds a modifier click through
-- addon.Slots.IconClicks (Slots.lua), listed between the plain left and right clicks
function icon.SetMoreTooltipContent(tooltip)
    tooltip:AddLine(addon.L["Left click"] .. " " .. addon.L["Icon Left click"]:SetColorAddonBlue())
    for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
        tooltip:AddLine(addon.L[entry.Modifier] .. " + " .. addon.L["Left click"] .. " " .. (entry.GetLabel and entry.GetLabel() or entry.Label):SetColorAddonBlue())
    end
    tooltip:AddLine(addon.L["Right click"] .. " "  .. addon.L["Icon Right click"]:SetColorAddonBlue())
end

function icon.OnLeftClick()
    local entry = addon.Slots.IconClicks.Find()
    if entry then
        entry.Run()
        return
    end
    local tab = addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.microButtonTab")]
    KrowiAF_ToggleAchievementFrame(tab.AddonName, tab.Name)
end

function icon.OnRightClick()
    addon.Options:Open()
end