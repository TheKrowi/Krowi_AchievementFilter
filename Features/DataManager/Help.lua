local _, addon = ...
local dataManager = addon.DataManager
local L = addon.L
local blocks = addon.Options.Window.HelpBlocks

-- The Data Manager's help page: what the section is, and each column, as the help pane says it for a column under the
-- mouse (Options.lua). No Show me: the section is the thing it would show.
addon.Features.AddHelp("DataManager", {
    Id = dataManager.SectionId,
    Title = L["Data Manager"],
    Blocks = blocks.Blocks(
        blocks.Text(L["Help Data Manager Intro"]),
        blocks.Term(L["Character"], L["Data Manager Character Desc"]),
        blocks.Term(L["Points"], L["Data Manager Points Desc"]),
        blocks.Term(L["Points tooltip"], L["Data Manager Points Tooltip Desc"]),
        blocks.Term(L["Earned By"], L["Data Manager Earned By Desc"]),
        blocks.Term(L["Most progress"], L["Data Manager Most Progress Desc"]),
        blocks.Term(L["Ignore"], L["Data Manager Ignore Desc"]),
        blocks.Term(L["Export"], L["Data Manager Export Desc"]),
        blocks.Term(L["Delete"], L["Data Manager Delete Desc"]),
        blocks.Term(L["Import a character"], L["Data Manager Import Desc"])
    ),
})