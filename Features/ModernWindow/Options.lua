local _, addon = ...
local L = addon.L

-- The switch, one row among the debug options, there in debug mode only. No section, card or help page: those would show
-- for every player (docs/work/2026-12-28-modern-window)
local debugGroup = "General.args.Debug.args.Debug"

addon.Features.AddOptions("ModernWindow", {
    Into = function()
        return {{
            Path = debugGroup, Key = "ModernWindow",
            MapEntry = {ShowIf = debugGroup .. ".args.EnableDebugInfo"},
            Row = addon.Settings.Row("modernWindow.enabled", {
                type = "toggle", width = "full",
                name = L["Modern Window"],
                desc = L["Feature Switch Desc"]:K_ReplaceVars({feature = L["Modern Window"]}):KAF_AddDefaultValueText("modernWindow.enabled"):K_AddReloadRequired()
            })
        }}
    end
})