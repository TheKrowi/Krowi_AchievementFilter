local _, addon = ...

-- KrowiAF_MapVerifier's owner (docs/work/2026-12-07-saved-data-owners): the Map Verifier's state, a maintainer's tool
-- (raw/MapVerifier.csv is its canonical copy, the sync-mapverifier skill). A player never opens it, so the load never
-- makes the table.
local mapVerifier = "Gui/MapVerifier/MapVerifierMixin.lua"
addon.SavedVariables.MapVerifier = addon.SavedVariables.New({
    Name = "KrowiAF_MapVerifier",
    Label = "map verifier",
    FormatVersion = 1,
    Global = function() return KrowiAF_MapVerifier end,
    Assign = function(t) KrowiAF_MapVerifier = t end,
    Keys = {
        Cursor = mapVerifier, RangeStart = mapVerifier, RangeEnd = mapVerifier, Maps = mapVerifier, NameOverrides = mapVerifier,
        ParentOverrides = mapVerifier, Links = mapVerifier, Expansions = mapVerifier, Comments = mapVerifier,
    },
})