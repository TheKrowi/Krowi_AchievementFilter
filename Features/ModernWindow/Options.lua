local _, addon = ...
local L = addon.L

-- The switch and which window opens, two rows among the debug options, there in debug mode only. No section, card or help page: those would show
-- for every player (docs/work/2026-12-28-modern-window)
local debugGroup = "General.args.Debug.args.Debug"

local windowEnum = addon.ModernWindow.Enum.Window
local windows = {
    [windowEnum.Classic] = L["Classic Window"],
    [windowEnum.Modern] = L["Modern Window"]
}

addon.Features.AddOptions("ModernWindow", {
    Defaults = {
        ["modernWindow.opens"] = windowEnum.Classic
    },
    Into = function()
        return {{
            Path = debugGroup, Key = "ModernWindow",
            MapEntry = {ShowIf = debugGroup .. ".args.EnableDebugInfo"},
            Row = addon.Settings.Row("modernWindow.enabled", {
                type = "toggle", width = "full",
                name = L["Modern Window"],
                desc = L["Feature Switch Desc"]:K_ReplaceVars({feature = L["Modern Window"]}):KAF_AddDefaultValueText("modernWindow.enabled"):K_AddReloadRequired()
            })
        }, {
            Path = debugGroup, Key = "ModernWindowOpens",
            MapEntry = {ShowIf = debugGroup .. ".args.EnableDebugInfo"},
            Row = addon.Settings.Row("modernWindow.opens", {
                type = "select", width = "full",
                name = L["Achievement Window"],
                desc = L["Opened Achievement Window Desc"]:KAF_AddDefaultValueText("modernWindow.opens", windows),
                values = windows,
                disabled = function() return not addon.Settings.Get("modernWindow.enabled") end
            })
        }}
    end
})