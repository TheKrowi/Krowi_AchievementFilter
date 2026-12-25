local _, addon = ...
addon.WorldMapButton = {}
local feature = addon.WorldMapButton

-- The achievement button on the world map (a feature since docs/work/2026-12-25-world-map-button-feature): it counts the
-- shown map's achievements in its tooltip and opens them in the Selected Zone category. Its switch is the setting the
-- button always had, worldMap.showIcon. Its files, in load order (Files.xml): this registration, the button
-- (Button.lua, ButtonMixin.lua, Button.xml), the settings (Options.lua), and the help page (Help.lua) with its Show me,
-- which opens the map from secure code (ShowMe.lua). The category it fills is the core's (Data/SpecialCategories.lua).

addon.Features.Register({
    Name = "WorldMapButton",
    Title = addon.L["World Map Button"],
    Switch = "worldMap.showIcon",
    Start = function()
        feature.LoadButton()
        feature.FollowSwitch()
    end
})