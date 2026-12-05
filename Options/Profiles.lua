local _, addon = ...
local options = addon.Options
options.Profiles = {}
local profiles = options.Profiles
tinsert(options.OptionsTables, profiles)

-- The Profiles page holds no options of its own: the options window draws both profile systems through Krowi_Options'
-- Profiles element (2.2), which asks before Copy From, Delete a Profile and Reset Profile, from the two sets below
-- (docs/work/2026-12-05-ask-before-wiping); the AceDBOptions tables it held went (docs/work/2026-11-25-leave-aceconfig).
-- The filters database is made here, during the options' load (Libs/Krowi_Util/Options/Options.lua, Load), where it has
-- always been made.

-- A profile set on the settings store, in the shape the library's Profiles element reads (Libs/Krowi_Options/RowMixins.lua's
-- header): made once per system, because the library keeps a set's rows for as long as the set table lives. The rows'
-- ids are profiles.<Options|Filters>.<key>, as before. Every settings-profile action lights the reload bar: one can turn
-- features on or off, which takes a reload (Features.lua, docs/work/2026-11-08-feature-split-poc); the filters' profiles
-- hold no switch.
local function NewSet(database, system)
    return {
        Id = "profiles." .. database,
        NeedsReload = database ~= "Filters",
        List = function() return addon.Settings.Profiles(system) end,
        Current = function() return addon.Settings.CurrentProfile(system) end,
        Switch = function(name) addon.Settings.SetProfile(system, name) end,
        Copy = function(name) addon.Settings.CopyProfile(system, name) end,
        Delete = function(name) addon.Settings.DeleteProfile(system, name) end,
        Reset = function() addon.Settings.ResetProfile(system) end,
    }
end

local sets = { Options = NewSet("Options", "options"), Filters = NewSet("Filters", "filters") }

-- The options window's elements for one set (Options/Window/Map.lua, the Profiles section)
function profiles.Elements(database)
    return { { Kind = "Profiles", Profiles = sets[database] } }
end

function profiles.RegisterOptionsTable()
    addon.Filters:Load()
    options.Registry.Register(addon.Metadata.Prefix .. "_Profiles", options.OptionsTable.args.Profiles)
end

options.OptionsTable.args["Profiles"] = {
    type = "group", childGroups = "tab",
    name = addon.Util.L["Profiles"],
    args = {}
}