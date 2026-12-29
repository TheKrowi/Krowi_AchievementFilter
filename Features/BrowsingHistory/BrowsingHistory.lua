local _, addon = ...
addon.BrowsingHistory = {}
local feature = addon.BrowsingHistory

-- Browsing history (a feature since docs/work/2026-12-25-browsing-history-feature): the back and forward arrows on each
-- achievement window, through the achievements selected in it this session. Its switch is the setting that always showed the
-- arrows, window.trackBrowsingHistory. Its files, in load order (Files.xml): this registration, the records
-- (Records.lua), the arrows (Buttons.lua, Buttons.xml), the settings with the two key bindings (Options.lua) and the
-- help page (Help.lua).

addon.Features.Register({
    Name = "BrowsingHistory",
    Title = addon.L["Browsing History"],
    Switch = "window.trackBrowsingHistory",
    Start = function()
        addon.Slots.TabFrames.Add({Order = 10, Make = feature.LoadButtons, MakeIn = feature.MakeButtonsIn}) -- a window makes them when it loads
        addon.Slots.SelectionWatchers.Add({Order = 10, OnSelected = feature.OnSelected})
        feature.FollowSwitch()
    end
})