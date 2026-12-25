local _, addon = ...
local L = addon.L

-- The help page of the section World map and minimap, whether the feature is on or off; its Show me (ShowMe.lua) is wired
-- only while the feature is started (Features.lua, AddHelp)

local blocks = addon.Options.Window.HelpBlocks

addon.Features.AddHelp("WorldMapButton", {
    Id = "maps",
    Title = L["World Map Button"],
    Blocks = blocks.Blocks(
        blocks.Picture("MapButton"),
        blocks.Term(L["Help Shared Hover"], L["Help Maps Hover"]),
        blocks.Term(L["Help Shared Click"], L["Help Maps Click"]),
        blocks.Text(L["Help Maps Minimap"])
    ),
    Attach = addon.WorldMapButton.AttachShowMe
})