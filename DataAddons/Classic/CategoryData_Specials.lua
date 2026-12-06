local _, addon = ...
local shared = addon.Data.CategoryData.Shared
local CT = shared.CT

-- Classic's own part of the Specials tab, whose tree is in DataAddons/Shared/CategoryData_Specials.lua. It attaches
-- here, last in the tab, because Retail registers most of these ids and would otherwise show them.
local specials = KrowiAF.NewInjection(971)
local tasPetCollection = specials:Named(addon.L["Ta's Pet Collection"], {
    8820, -- WoW's 10th Anniversary
    3478, -- Pilgrim
})
tasPetCollection:Named(CT.PetBattles, {
    1250, -- "Shop Smart, Shop Pet...Smart"
    2516, -- Lil' Game Hunter
    5876, -- Petting Zoo
    5877, -- Menagerie
    5875, -- Littlest Pet Shop
    7521, -- Time to Open a Pet Store
    6582, -- Pro Pet Mob
    9069, -- An Awfully Big Adventure
    8297, -- Merciless Pet Brawler
    8298, -- Vengeful Pet Brawler
    8300, -- Brutal Pet Brawler
})
tasPetCollection:Named(CT.WrathOfTheLichKing, {
    1956, -- Higher Learning
})
tasPetCollection:Named(CT.Cataclysm, {
    5449, -- Rock Lover
})
specials:Register()