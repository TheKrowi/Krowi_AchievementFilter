local _, addon = ...
local L = addon.L

-- Achievement guides' help page in the options window, whether the feature is on or off, and its Show me scene, which the
-- registry wires only while the feature is started (Features.lua AddHelp). The scene is shared with /kaftest pictures
-- through Options.Window.HelpScenes. Only Retail has guides, so only there a scene to show.

local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit
local isMainline = addon.Util.IsMainline

local ebonBladeResearch = 60962 -- Legendary Research of the Ebon Blade, the guide the mockup named
local function Scene(ready)
    local achievement = addon.Data.Achievements[ebonBladeResearch]
    if not (achievement and achievement.Guide) then
        return false
    end
    return kit.ShowAchievement(achievement, function(row, selected)
        local panel = addon.Gui.Guide.Panel
        if not (panel.Frame and panel.Frame:IsShown() and panel.Frame.Pinned and panel.Frame.OwnerButton == row and panel.Frame.Achievement == selected) then
            panel:TogglePin(row, selected)
        end
        kit.Ready(ready, {Row = row, Achievement = selected, Panel = panel.Frame})
    end)
end

addon.Features.AddHelp("AchievementGuides", {
    Id = "guides",
    Title = L["Guides"],
    Blocks = blocks.Blocks(
        isMainline and blocks.Picture("GuidePanel") or nil, -- not RetailOnly(Picture(...)), which would list it as missing on Classic
        blocks.Text(L["Help Guides Intro"]),
        not isMainline and blocks.Text(L["Help Transmog Sets Retail Only"]) or nil,
        blocks.Term(L["Help Guides Icon Term"], L["Help Guides Icon"]),
        blocks.Term(L["Help Guides Waypoints Term"], L["Help Guides Waypoints"])
    ),
    Scene = isMainline and Scene or nil
})