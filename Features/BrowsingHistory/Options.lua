local _, addon = ...
local L = addon.L

-- Browsing history's section of the options window and its two key bindings, whether the feature is on or off; the
-- registry puts the switch in the section (Features.lua), its only setting. The commands are the ones the bindings had
-- before the feature was split off, so a player's keys stay (docs/work/2026-12-25-browsing-history-feature).

addon.Features.AddOptions("BrowsingHistory", {
    -- Between Calendar and the Data Manager in the Achievement window group (Options/Window/Map.lua)
    Section = {Id = "browsinghistory", Name = L["Browsing History"], Card = L["Card Browsing History"], CardIcon = "Interface\\Icons\\INV_Misc_PocketWatch_01", NavGroup = "window", Order = 125}
})

addon.Features.AddBinding("BrowsingHistory", {
    Command = "KrowiAF_BROWSER_HISTORY_PREV",
    Name = L["Go back one achievement"],
    Run = function() addon.BrowsingHistory.PressPrev() end
})

addon.Features.AddBinding("BrowsingHistory", {
    Command = "KrowiAF_BROWSER_HISTORY_NEXT",
    Name = L["Go forward one achievement"],
    Run = function() addon.BrowsingHistory.PressNext() end
})