local _, addon = ...
local L = addon.L

-- Browsing history's help page in the options window, whether the feature is on or off, and its Show me scene, which the
-- registry wires only while the feature is started (Features.lua AddHelp): an achievement selected, with the back
-- arrow's tooltip.

local feature = addon.BrowsingHistory
local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit

local function Scene(ready)
    if not addon.Settings.Get("window.trackBrowsingHistory") then -- switched off since the login, the arrows are hidden
        return false
    end
    kit.LoadAchievementUI() -- makes the arrows
    if not feature.PrevButton then -- making them raised (Slots.lua, TabFrames)
        return false
    end
    return kit.ShowAchievement(kit.PickAchievement(kit.EarnedByMe) or kit.PickAchievement(kit.NotEarned), function()
        C_Timer.After(feature.RecordDelay * 2, function() -- once the selection is in the history
            feature.PrevButton:OnEnter()
            kit.Ready(ready, {Button = feature.PrevButton})
        end)
    end)
end

addon.Features.AddHelp("BrowsingHistory", {
    Id = "browsinghistory",
    Title = L["Browsing History"],
    Blocks = blocks.Blocks(
        blocks.Text(L["Help Browsing History Intro"]),
        blocks.Term(L["Help Shared Hover"], L["Help Browsing History Hover"]),
        blocks.Text(L["Help Browsing History Keys"]:KAF_InjectAddonName())
    ),
    Scene = Scene
})