local _, addon = ...

-- KrowiAF_MapVerifier's owner (docs/work/2026-12-07-saved-data-owners): the Map Verifier's state, a maintainer's tool
-- (raw/MapVerifier.csv is its canonical copy, the sync-mapverifier skill). A player never opens it, so the load never
-- makes the table.
local mapVerifier = "Gui/MapVerifier/MapVerifierMixin.lua"
local owner = addon.SavedVariables.New({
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
addon.SavedVariables.MapVerifier = owner

-- The whole table, made when absent, for the one module that owns every key and reads and writes them in place (the
-- Map Verifier); the test write log names the whole variable
owner.Write("Whole", function() return { {} } end, function()
    local sv = owner.Data()
    if not sv then
        sv = {}
        KrowiAF_MapVerifier = sv
    end
    return sv
end)