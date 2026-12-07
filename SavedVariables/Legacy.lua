local _, addon = ...

-- The three saved variables of the settings before the settings store (AceDB's KrowiAF_Options, KrowiAF_Filters and
-- KrowiAF_SearchOptions): only migration 1 reads them (Settings/Migrations.lua), and nothing else may, so no key is
-- handed out. Listed here so every saved variable of the .toc has an owner (docs/work/2026-12-07-saved-data-owners).
local variables = { KrowiAF_Options = "Settings/Migrations.lua", KrowiAF_Filters = "Settings/Migrations.lua",
    KrowiAF_SearchOptions = "Settings/Migrations.lua" }

addon.SavedVariables.Legacy = {
    Log = {},
    -- for name, module in Declared(): the three variables, each with the only file that reads it
    Declared = function() return next, variables, nil end,
}