local _, addon = ...
local L = addon.L

-- Pet Battle Links' section of the options window, whether the feature is on or off; the registry puts the switch in it
-- (Features.lua), its only setting
addon.Features.AddOptions("PetBattleLinks", {
    -- Between Transmog Sets and Obtainability Report in the Achievement window group (Options/Window/Map.lua)
    Section = {Id = "petbattlelinks", Name = L["Pet Battle Links"], Card = L["Card Pet Battle Links"], CardIcon = "Interface\\Icons\\INV_Pet_BattlePetTraining", NavGroup = "window", Order = 93}
})