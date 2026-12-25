local _, addon = ...
addon.PetBattleLinks = {}
local feature = addon.PetBattleLinks

-- Pet Battle Links (docs/work/2026-12-25-pet-battle-links): the links to Xu-Fu's Pet Guides (wow-petguide.com) in the
-- right-click menu of a pet battle achievement. Its files, in load order (Files.xml): this registration, the public API
-- and the data kind (Api.lua), the menu entry (MenuEntry.lua), the settings (Options.lua) and the help page (Help.lua).

local function Start()
    addon.Slots.AchievementMenu.Add(feature.MenuEntry)
end

addon.Features.Register({
    Name = "PetBattleLinks",
    Title = addon.L["Pet Battle Links"],
    Switch = "petBattleLinks.enabled",
    Start = Start
})