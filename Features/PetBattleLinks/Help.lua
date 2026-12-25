local _, addon = ...
local L = addon.L

-- Pet Battle Links' help page in the options window, whether the feature is on or off, and its Show me scene, which the
-- registry wires only while the feature is started (Features.lua AddHelp): the right-click menu of an achievement with
-- links, one not earned yet if there is one.

local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit

local function HasLinks(id)
    return addon.Data.PetBattleLinkData[id] ~= nil
end

local function NotEarnedWithLinks(id)
    return HasLinks(id) and kit.NotEarned(id)
end

local function Scene(ready)
    if not addon.Slots.AchievementMenu.Opener then -- the menu is off
        return false
    end
    return kit.ShowAchievement(kit.PickAchievement(NotEarnedWithLinks) or kit.PickAchievement(HasLinks), function(row, achievement)
        addon.Slots.AchievementMenu.Open(row, achievement)
        kit.Ready(ready, {Row = row, Achievement = achievement})
    end)
end

addon.Features.AddHelp("PetBattleLinks", {
    Id = "petbattlelinks",
    Title = L["Pet Battle Links"],
    Blocks = blocks.Blocks(
        blocks.Text(L["Help Pet Battle Links Intro"]),
        blocks.Term(L["Xu-Fu's Pet Guides"], L["Help Pet Battle Links Menu"])
    ),
    Scene = Scene
})