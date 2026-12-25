local _, addon = ...

-- The sets each achievement asks for. The data files fill KrowiAF.TransmogSetData (Api/TransmogSetDataApi.lua) and the
-- login load hands its entries over while the feature is started (Data/DataLoader.lua); a plugin's call does nothing
-- while it is off
function KrowiAF.AddTransmogSetData(achievementId, transmogSetIds)
    if not addon.Features.IsStarted("TransmogSets") then
        return
    end
    if not addon.Data.Achievements[achievementId] then
        addon.Data.LoadDiagnostics:Report(addon.Data.LoadDiagnostics.Kind.UnregisteredAchievement, achievementId, "transmog set data")
        return
    end
    addon.Data.Achievements[achievementId].TransmogSetIds = transmogSetIds
end

addon.Features.AddDataKind("TransmogSets", {
    Name = "TransmogSetData", Title = "Transmog Set Data", RefersTo = {"AchievementData"}, Needed = "Login", AddEntry = "AddTransmogSetData"
})