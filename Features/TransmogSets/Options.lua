local _, addon = ...
local L = addon.L

-- Transmog Sets' section of the options window, whether the feature is on or off; the registry puts the switch on top
-- (Features.lua). Open Collections Journal keeps the key it had in the right-click menu's settings, so a player's choice
-- stays (docs/work/2026-12-25-transmog-feature).

local AdjustedWidth = addon.InjectOptions.AdjustedWidth

local function Rows()
    return {
        -- On, a click on a set opens it from addon code, which taints; off, it prints the set's link for the player's
        -- own click (MenuEntry.lua, docs/work/2026-12-06-transmog-sets-taint)
        OpenJournal = addon.Settings.Row("rightClickMenu.transmogSets.openJournal", {
            order = 1, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Open Collections Journal"],
            desc = (L["Open Collections Journal Desc"] .. "\n\n" .. L["Feature Controls Desc"]:K_ReplaceVars({feature = L["Right-click menu"]})):KAF_AddDefaultValueText("rightClickMenu.transmogSets.openJournal"),
            disabled = function() return not addon.Features.IsHostOn("AchievementMenu") end
        })
    }
end

addon.Features.AddOptions("TransmogSets", {
    Defaults = {
        ["rightClickMenu.transmogSets.openJournal"] = true,
    },
    Rows = Rows,
    -- Between Right-click menu and Obtainability Report in the Achievement window group (Options/Window/Map.lua)
    Section = {Id = "transmogsets", Name = L["Transmog Sets"], Card = L["Card Transmog Sets"], CardIcon = "Interface\\Icons\\INV_Chest_Cloth_17", NavGroup = "window", Order = 92}
})