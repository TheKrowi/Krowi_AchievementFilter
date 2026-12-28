local _, addon = ...

KrowiAF_AchievementFrameTabMixin = {}

function KrowiAF_AchievementFrameTabMixin:OnClick()
    addon.Gui.AchievementFrameTabButtonFactory:Call_OnClick(self:GetID())
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
end

function KrowiAF_AchievementFrameTabMixin:ShowSubFrames()
    AchievementFrame_ShowSubFrame() -- Hide all frames

    AchievementFrame_ShowSubFrame(unpack(self.FramesToShow))
    local window = addon.Windows.Today
    local tab, achievementsFrame, summaryFrame = window:GetTab(self.Index), window.AchievementsFrame, window.SummaryFrame
    if tab.SelectedCategory and tab.SelectedCategory.IsSummary then
		summaryFrame:Show()
		achievementsFrame:Hide()
	else
		summaryFrame:Hide()
		achievementsFrame:Show()
        achievementsFrame:Update()
        if tab.SelectedAchievement then
            achievementsFrame.ScrollBox:ScrollToElementData(tab.SelectedAchievement, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
            -- print("tab select", tab.SelectedAchievement and tab.SelectedAchievement.Id)
            achievementsFrame.SelectionBehavior:SelectElementData(tab.SelectedAchievement)
            achievementsFrame:ScrollToNearest(tab.SelectedAchievement)
        end
	end
    AchievementFrameWaterMark:SetTexture(self.WaterMark)
end

function KrowiAF_AchievementFrameTabMixin:Select()
    if addon.Gui.SelectedTab ~= self then
        self:OnClick()
    end
end

function KrowiAF_AchievementFrameTabMixin:GetCategories()
    -- Can't return self.Categories because it's possible these are not loaded yet
    return addon.Tabs[self.Index].Categories
end