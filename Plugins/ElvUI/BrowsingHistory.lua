local _, addon = ...

-- The browsing history's ElvUI skin (docs/work/2026-12-25-browsing-history-feature): its two arrows on the achievement
-- window, right of the filter button. ElvUI's part of the browsing history (Plugins/ElvUI.lua, AddPart), installed only
-- when the feature started.

KrowiAF.PluginsApi.Plugins.ElvUI.AddPart({
    Install = function(context)
        if not (addon.Features.IsStarted("BrowsingHistory") and context.DoSkin.Achievements) then
            return
        end
        local skins = context.Skins
        hooksecurefunc(addon.Gui, "LoadWithBlizzard_AchievementUI", function()
            local prevButton, nextButton = KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton
            if not (prevButton and nextButton) then -- making them raised
                return
            end
            skins:HandleNextPrevButton(prevButton)
            skins:HandleNextPrevButton(nextButton)
            prevButton:ClearPoint("RIGHT")
            nextButton:ClearPoint("RIGHT")
            prevButton:SetPoint("LEFT", KrowiAF_AchievementFrameFilterButton, "RIGHT")
            nextButton:SetPoint("LEFT", prevButton, "RIGHT")
        end)
    end
})