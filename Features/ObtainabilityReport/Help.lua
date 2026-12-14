local _, addon = ...
local L = addon.L

-- Obtainability Report's help page in the options window, whether the feature is on or off, and its Show me scene, which
-- the registry wires only while the feature is started (Features.lua AddHelp): the window for the achievement selected
-- in the achievement window, else one not earned yet.

local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit

local function Scene(ready)
    kit.LoadAchievementUI()
    local achievement = KrowiAF_AchievementsFrame.SelectionBehavior:GetFirstSelectedElementData() or kit.PickAchievement(kit.NotEarned)
    if not achievement then
        return false
    end
    local frame = addon.Gui.ObtainabilityReport:Open(achievement)
    if not frame then -- the first open in combat waits for its end (Window.lua)
        return false
    end
    kit.Ready(ready, {Frame = frame, Achievement = achievement})
end

local function Intro()
    return L["Help Obtainability Report {entry}"]:K_ReplaceVars({entry = L["Report Obtainability"]})
end

addon.Features.AddHelp("ObtainabilityReport", {
    Id = "obtainability",
    Title = L["Obtainability Report"],
    Blocks = blocks.Blocks(
        blocks.Text(Intro),
        blocks.Term(L["Not confirmed whether this can still be earned"], L["Help Obtainability Not Confirmed"])
    ),
    Scene = Scene
})