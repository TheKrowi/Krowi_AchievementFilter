local _, addon = ...

-- The guide of each achievement. The data files fill KrowiAF.GuideData through the builder KrowiAF.Guide
-- (Api/GuideDataApi.lua, Api/GuideDataBuilder.lua) and the login load hands its entries over while the feature is started
-- (Data/DataLoader.lua); a plugin's call does nothing while it is off

function KrowiAF.AddGuideData(achievementId, steps)
    if not addon.Features.IsStarted("AchievementGuides") then
        return
    end
    local achievement = addon.Data.Achievements[achievementId]
    if not achievement then
        addon.Data.LoadDiagnostics:Report(addon.Data.LoadDiagnostics.Kind.UnregisteredAchievement, achievementId, "guide")
        return
    end
    assert(not achievement.Guide, "Achievement " .. achievementId .. " already has a guide")
    achievement.Guide = steps
end

addon.Features.AddDataKind("AchievementGuides", {
    Name = "GuideData", Title = "Guide Data", RefersTo = {"AchievementData"}, Needed = "Login", AddEntry = "AddGuideData"
})