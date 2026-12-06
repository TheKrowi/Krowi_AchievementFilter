local _, addon = ...
local L = addon.L

-- The right-click menu's settings and its section of the options window, whether the feature is on or off; the registry
-- puts the switch on top (Features.lua). The saved keys stay under RightClickMenu, where they were before the feature
-- moved (docs/work/2026-11-09-right-click-menu). The window draws only a group's leaves, so the two old groups are
-- headers here, drawn as sub-headings (Options/Window/Source.lua, Leaves).

local AdjustedWidth = addon.InjectOptions.AdjustedWidth

-- The choices, each text under the number it saves (addon.Gui.RightClickMenu.Enum, RightClickMenu.lua)
local wowheadTab = addon.Gui.RightClickMenu.Enum.WowheadTab
local wowheadRelatedTabs = {
    [wowheadTab.None] = L["None"],
    [wowheadTab.CriteriaOf] = L["Criteria of"],
    [wowheadTab.Guides] = L["Guides"],
    [wowheadTab.News] = L["News"],
    [wowheadTab.Comments] = L["Comments"],
    [wowheadTab.Screenshots] = L["Screenshots"]
}

local function Rows()
    return {
        Button = {order = 1, type = "header", name = L["Button"]},
        ShowButtonOnAchievement = addon.Settings.Row("rightClickMenu.showButtonOnAchievement", {
            order = 2, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Show Menu Button"],
            desc = L["Show Menu Button Desc"]:KAF_AddDefaultValueText("rightClickMenu.showButtonOnAchievement"):K_AddReloadRequired(),
        }),
        Wowhead = {order = 3, type = "header", name = L["Wowhead link"]},
        AddLocale = addon.Settings.Row("rightClickMenu.wowheadLink.addLocale", {
            order = 4, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Use Game Language"],
            desc = L["Use Game Language Desc"]:KAF_AddDefaultValueText("rightClickMenu.wowheadLink.addLocale"),
        }),
        AddRelatedTab = addon.Settings.Row("rightClickMenu.wowheadLink.addRelatedTab", {
            order = 5, type = "select", width = AdjustedWidth(1.5),
            name = L["Open on Tab"],
            desc = L["Open on Tab Desc"]:KAF_AddDefaultValueText("rightClickMenu.wowheadLink.addRelatedTab", wowheadRelatedTabs),
            values = wowheadRelatedTabs,
        }),
        TransmogSets = {order = 6, type = "header", name = L["Transmog Sets"]},
        -- On, a click on a set opens it from addon code, which taints; off, it prints the set's link for the player's
        -- own click (Features/RightClickMenu/TransmogSets.lua, docs/work/2026-12-06-transmog-sets-taint)
        OpenJournal = addon.Settings.Row("rightClickMenu.transmogSets.openJournal", {
            order = 7, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Open Collections Journal"],
            desc = L["Open Collections Journal Desc"]:KAF_AddDefaultValueText("rightClickMenu.transmogSets.openJournal"),
        })
    }
end

addon.Features.AddOptions("RightClickMenu", {
    Defaults = {
        ["rightClickMenu.showButtonOnAchievement"] = false,
        ["rightClickMenu.wowheadLink.addLocale"] = true,
        ["rightClickMenu.wowheadLink.addRelatedTab"] = wowheadTab.None,
        ["rightClickMenu.transmogSets.openJournal"] = true,
    },
    Rows = Rows,
    -- Between Tooltips and Pop Out in the Achievement window group (Options/Window/Map.lua)
    Section = {Id = "rightclick", Name = L["Right-click menu"], Card = L["Card Right Click"], NavGroup = "window", Order = 90}
})