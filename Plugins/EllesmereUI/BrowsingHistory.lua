local _, addon = ...

-- The browsing history's EllesmereUI skin (docs/work/2026-12-25-browsing-history-feature): its two arrows on the
-- achievement window, which stay where the feature puts them. EllesmereUI's part of the browsing history
-- (Plugins/EllesmereUI.lua, AddPart).

KrowiAF.PluginsApi.Plugins.EllesmereUI.AddPart({
    Apply = function(getSkin)
        local skin = getSkin()
        if not (skin and addon.Features.IsStarted("BrowsingHistory")) then
            return
        end
        skin.PageButton(KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, "<")
        skin.PageButton(KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton, ">")
    end
})