local _, addon = ...

KrowiAF.Enum = KrowiAF.Enum or {}
KrowiAF.Enum.Faction = EnumUtil.MakeEnum(
    "Alliance",
    "Horde"
)
-- EnumUtil.GenerateNameTranslation
KrowiAF.Enum.RewardType = EnumUtil.MakeEnum(
    "NotCategorized",
    "Other",
    "AlliedRace",
    "Garrison",
    "Mount",
    "Pet",
    "RemixBronze",
    "Tabard",
    "Teleport",
    "Title",
    "Toy",
    "TradersTender",
    "Transmog",
    "WarbandCampsite",
    "RemixInfiniteKnowledge",
    "HousingDecor",
    "KeystoneResilience",
    "TaleboundSilver" -- Bound Silver, Talebound's currency (12.1.7); append new types, the saved filters keep each value
)

KrowiAF.AchievementData = {}

local achievementPatch
function KrowiAF.SetAchievementPatch(major, minor, patch)
    achievementPatch = KrowiAF.GetBuildVersion(major, minor, patch)
end

local function AddAchievementData(id, faction, otherFactionAchievementId, rewardType, isPvP, isRealmFirst, temporaryObtainables)
    if addon.Data.Achievements[id] ~= nil then -- no assert: it would join the message for every achievement at login
        error("Achievement " .. id .. " is already registered. Check for duplicate entries or AutoFactionSplit conflicts.")
    end
    addon.Data.Achievements[id] = addon.Objects.Achievement:New(id, achievementPatch, faction, otherFactionAchievementId, rewardType, isPvP, isRealmFirst)
    tinsert(addon.Data.AchievementIds, id)
    if not temporaryObtainables then
        return
    end
    for _, temporaryObtainable in next, temporaryObtainables do
        addon.Data.Achievements[id]:SetTemporaryObtainable(unpack(temporaryObtainable))
        if temporaryObtainable.Weeks then
            addon.Data.Achievements[id]:SetTemporaryObtainableWeeks(temporaryObtainable.Weeks)
        end
    end
end

-- The reward ids the builder writes (Api/AchievementDataBuilder.lua :HousingDecor, :Mount, :Pet, :CreatureDisplay)
local handedOnFields = {"HousingDecorId", "MountId", "PetSpeciesId", "CreatureDisplayId"}

function KrowiAF.AddAchievementData(id, extras)
    if not extras then
        AddAchievementData(id)
        return
    end
    local temporaryObtainables
    if #extras > 0 then
        temporaryObtainables = {}
        for i = 1, #extras do
            tinsert(temporaryObtainables, extras[i])
        end
    end
    AddAchievementData(id, extras.Faction, extras.AltId, extras.RewardType, extras.IsPvP, extras.IsRealmFirst, temporaryObtainables)
    if extras.IsUnconfirmed then
        addon.Data.Achievements[id].IsUnconfirmed = true
    end
    -- The builder's fields the core does not process itself go to the feature that took them, if one started
    -- (Slots.lua, AchievementData); the value is as the builder wrote it, an id or a list of them
    for _, field in ipairs(handedOnFields) do
        if extras[field] ~= nil then
            addon.Slots.AchievementData.Handle(field, id, extras[field])
        end
    end
    if extras.AutoPair and extras.AltId and extras.Faction then
        local mirrorFaction = extras.Faction == KrowiAF.Enum.Faction.Alliance
            and KrowiAF.Enum.Faction.Horde
            or KrowiAF.Enum.Faction.Alliance
        AddAchievementData(extras.AltId, mirrorFaction, id, extras.RewardType, extras.IsPvP, extras.IsRealmFirst, temporaryObtainables)
        if extras.IsUnconfirmed then
            addon.Data.Achievements[extras.AltId].IsUnconfirmed = true
        end
    end
end