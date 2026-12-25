local _, addon = ...

-- The browsing history's GW2_UI skin (docs/work/2026-12-25-browsing-history-feature): its two arrows on the achievement
-- window, right of GW2_UI's bread crumb. GW2_UI's part of the browsing history (Plugins/GW2_UI/GW2_UI.lua, AddPart),
-- installed only when the feature started.

KrowiAF.PluginsApi.Plugins.GW2_UI.AddPart({
    Install = function(context)
        if not (addon.Features.IsStarted("BrowsingHistory") and context.DoSkin.Achievements) then
            return
        end
        hooksecurefunc(addon.Gui, "LoadWithBlizzard_AchievementUI", function()
            local prevButton, nextButton = KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton
            if not (prevButton and nextButton) then -- making them raised
                return
            end
            GW2_ADDON.HandleNextPrevButton(prevButton)
            GW2_ADDON.HandleNextPrevButton(nextButton)
            prevButton:ClearPoint("RIGHT")
            nextButton:ClearPoint("RIGHT")
            prevButton:SetPoint("LEFT", AchievementFrame.Header.breadCrumb, "RIGHT", 10, -2)
            nextButton:SetPoint("LEFT", prevButton, "RIGHT")
        end)
    end
})