local _, addon = ...

KrowiAF_AchievementFrameTabMixin = {}

function KrowiAF_AchievementFrameTabMixin:OnClick()
    addon.Gui.AchievementFrameTabButtonFactory:Call_OnClick(self:GetID())
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
end

function KrowiAF_AchievementFrameTabMixin:ShowSubFrames()
    AchievementFrame_ShowSubFrame() -- Hide all frames

    AchievementFrame_ShowSubFrame(unpack(self.FramesToShow))
    local tab = addon.Windows.Today:GetTab(self.Index)
    if tab.SelectedCategory and tab.SelectedCategory.IsSummary then
		KrowiAF_SummaryFrame:Show()
		KrowiAF_AchievementsFrame:Hide()
	else
		KrowiAF_SummaryFrame:Hide()
		KrowiAF_AchievementsFrame:Show()
        KrowiAF_AchievementsFrame:Update()
        if tab.SelectedAchievement then
            KrowiAF_AchievementsFrame.ScrollBox:ScrollToElementData(tab.SelectedAchievement, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
            -- print("tab select", tab.SelectedAchievement and tab.SelectedAchievement.Id)
            KrowiAF_AchievementsFrame.SelectionBehavior:SelectElementData(tab.SelectedAchievement)
            KrowiAF_AchievementsFrame:ScrollToNearest(tab.SelectedAchievement)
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