local _, addon = ...
local L = addon.L
local feature = addon.AchievementGuides

-- Achievement guides' settings and its section of the options window, whether the feature is on or off; the registry puts
-- the switch on top (Features.lua). The keys are the ones the settings had before the feature was split off, so a
-- player's choices stay (docs/work/2026-12-25-guides-feature).

local AdjustedWidth = addon.InjectOptions.AdjustedWidth
local path = addon.Features.Path("AchievementGuides")

-- The dropdowns' choices, each text under the number it saves (addon.Enum, Settings/Enum.lua)
local enum = addon.Enum
local waypointProviders = {
    [enum.GuideWaypointProvider.Both] = L["Map pin and TomTom"],
    [enum.GuideWaypointProvider.MapPin] = L["Map pin"],
    [enum.GuideWaypointProvider.TomTom] = "TomTom"
}
local actionStyles = {
    [enum.GuideActionStyle.Icons] = L["Icons"],
    [enum.GuideActionStyle.Links] = L["Text links"]
}

local function Rows()
    return {
        GuideTooltip = addon.Settings.Row("guides.tooltip", {
            order = 1, type = "toggle", width = AdjustedWidth(1.35),
            name = L["Show Guide in Tooltip"],
            desc = L["Show Guide in Tooltip Desc"]:KAF_AddDefaultValueText("guides.tooltip"),
        }),
        GuideRightClickMenu = addon.Settings.Row("guides.rightClickMenu", {
            order = 2, type = "toggle", width = AdjustedWidth(1.35),
            name = L["Show Guide in Right Click Menu"],
            desc = (L["Show Guide in Right Click Menu Desc"] .. "\n\n" .. L["Feature Controls Desc"]:K_ReplaceVars({feature = L["Right-click menu"]})):KAF_AddDefaultValueText("guides.rightClickMenu"),
            disabled = function() return not addon.Features.IsHostOn("AchievementMenu") end
        }),
        GuideIcon = addon.Settings.Row("guides.icon", {
            order = 3, type = "toggle", width = AdjustedWidth(1.35),
            name = L["Show Guide Icon"],
            desc = L["Show Guide Icon Desc"]:KAF_AddDefaultValueText("guides.icon"),
        }),
        GuideMouseoverShow = addon.Settings.Row("guides.mouseoverShow", {
            order = 4, type = "toggle", width = AdjustedWidth(1.35),
            name = L["Show Guide on Mouseover"],
            desc = L["Show Guide on Mouseover Desc"]:KAF_AddDefaultValueText("guides.mouseoverShow"),
            disabled = function() return not addon.Settings.Get("guides.icon") end
        }),
        GuideExpandedRow = addon.Settings.Row("guides.expandedRow", {
            order = 5, type = "toggle", width = AdjustedWidth(1.35),
            name = L["Show Guide in Expanded Achievement"],
            desc = L["Show Guide in Expanded Achievement Desc"]:KAF_AddDefaultValueText("guides.expandedRow"),
        }),
        GuideActionStyle = addon.Settings.Row("guides.actionStyle", {
            order = 6, type = "select", width = AdjustedWidth(1.35),
            name = L["Guide Action Style"],
            desc = L["Guide Action Style Desc"]:KAF_AddDefaultValueText("guides.actionStyle", actionStyles),
            values = actionStyles,
        })
    }
end

-- Next to the switch, outside the greyed rows: the core places a waypoint by this setting for the event timeline too
-- (Gui/Waypoint.lua), so it stays usable while guides are off. The core declares it (Settings/Declarations.lua).
local function Beside()
    return {
        GuideWaypointProvider = addon.Settings.Row("guides.waypointProvider", {
            order = 3, type = "select", width = AdjustedWidth(1.35),
            name = L["Guide Waypoint"],
            desc = L["Guide Waypoint Desc"]:KAF_AddDefaultValueText("guides.waypointProvider", waypointProviders),
            values = waypointProviders,
        })
    }
end

-- Between Reward Preview and Calendar in the Achievement window group (Options/Window/Map.lua)
local function Sections()
    return {
        { Id = "guides", Name = L["Achievement guides"], Card = L["Card Guides"], CardIcon = "Interface\\Icons\\INV_Misc_Map_01", ChangedIn = "104.0", NavGroup = "window", Order = 110, Groups = {
            { Header = L["Achievement guides"], Entries = {} }, -- the switch, which the registry puts in
            { Header = L["Where guides show"], Entries = {
                { Group = path .. ".args.Settings" },
            } },
            { Header = L["Help Guides Waypoints Term"], Entries = {
                { Path = path .. ".args.GuideWaypointProvider" },
            } },
        } },
    }
end

addon.Features.AddOptions("AchievementGuides", {
    Defaults = {
        ["guides.actionStyle"] = enum.GuideActionStyle.Icons,
        ["guides.expandedRow"] = false, -- off: it makes the selected row taller
        ["guides.icon"] = true, -- the row icon and the side panel it opens
        ["guides.mouseoverShow"] = true, -- hovering the row icon shows the panel; a click pins it
        ["guides.rightClickMenu"] = true,
        ["guides.tooltip"] = true,
    },
    Rows = Rows,
    Beside = Beside,
    Sections = Sections
})

-- A setting that changes what is drawn redraws an open guide panel and the achievement list (the row icon and the block
-- under the selected achievement), whoever changed it: its row or a settings-profile switch. From the feature's Start.
function feature.FollowSettings()
    local function Redraw()
        local panel = addon.Gui.Guide.Panel
        if panel.Frame and panel.Frame:IsShown() then
            panel:Render()
        end
        if not KrowiAF_AchievementsFrame then
            return
        end
        KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
    addon.Settings.OnChange("guides.icon", Redraw)
    addon.Settings.OnChange("guides.expandedRow", Redraw)
    addon.Settings.OnChange("guides.actionStyle", Redraw)
    addon.Settings.OnChange("guides.waypointProvider", Redraw)
end