local _, addon = ...
local L = addon.L

-- The world map button's settings, whether the feature is on or off: its switch and its row join the core's section World
-- map and minimap, on top of the minimap's setting (Features.lua, Joins). Both keys are the ones the settings had before
-- the feature was split off, so a player's choices stay (docs/work/2026-12-25-world-map-button-feature).

addon.Features.AddOptions("WorldMapButton", {
    Defaults = {
        ["worldMap.addAddonName"] = false,
    },
    Rows = function()
        return {
            AddAddonNameToWorldMapIcon = addon.Settings.Row("worldMap.addAddonName", {
                order = 1, type = "toggle", width = addon.InjectOptions.AdjustedWidth(1.5),
                name = L["Add addon name to world map icon"],
                desc = L["Add addon name to world map icon Desc"]:KAF_InjectAddonName():KAF_AddDefaultValueText("worldMap.addAddonName"),
            })
        }
    end,
    Section = { Joins = "maps", Header = L["World map"] }
})