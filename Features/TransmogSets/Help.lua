local _, addon = ...
local L = addon.L
local feature = addon.TransmogSets

-- Transmog Sets' help page in the options window, whether the feature is on or off, and its Show me scene, which the
-- registry wires only while the feature is started (Features.lua AddHelp): the tooltip of an achievement that asks for a
-- set the character can use, one not earned yet if there is one.

local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit

-- Only one whose tooltip shows its objectives: none for an achievement that can no longer be earned, and an earned one
-- only with that setting on (Gui/AchievementTooltip/Objectives.lua)
local function HasUsableSet(_, achievement)
    return achievement.TransmogSetIds and achievement:GetObtainableState() ~= "Past" and #feature.GetUsableSets(achievement.TransmogSetIds) > 0
        and addon.Settings.Get("tooltips.objectivesProgress.show")
        and (addon.Settings.Get("tooltips.objectivesProgress.showWhenAchievementCompleted") or not achievement:GetEarnedState())
end

local function NotEarnedWithUsableSet(id, achievement)
    return HasUsableSet(id, achievement) and kit.NotEarned(id)
end

local function Scene(ready)
    return kit.ShowAchievement(kit.PickAchievement(NotEarnedWithUsableSet) or kit.PickAchievement(HasUsableSet), function(row, achievement)
        row:ShowTooltip()
        kit.Ready(ready, {Row = row, Achievement = achievement})
    end)
end

addon.Features.AddHelp("TransmogSets", {
    Id = "transmogsets",
    Title = L["Transmog Sets"],
    Blocks = blocks.Blocks(
        blocks.Text(L["Help Transmog Sets Intro"]),
        not addon.Util.IsMainline and blocks.Text(L["Help Transmog Sets Retail Only"]) or nil,
        blocks.Term(L["Tooltip"], L["Help Transmog Sets Tooltip"]),
        blocks.Term(L["Right Click Menu"], L["Help Transmog Sets Menu"])
    ),
    Scene = Scene
})