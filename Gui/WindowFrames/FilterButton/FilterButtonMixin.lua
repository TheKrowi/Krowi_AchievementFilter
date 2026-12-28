local _, addon = ...

local isModern = addon.Util.IsModern

KrowiAF_AchievementFrameFilterButtonMixin = CreateFromMixins(addon.FilterButtonMenu)

do -- Mixin
    function KrowiAF_AchievementFrameFilterButtonMixin:OnLoad()
        -- Call parent mixin OnLoad if Modern
        if isModern then
            WowStyle1FilterDropdownMixin.OnLoad(self)
        end

        self:SetFrameLevel(self:GetParent():GetFrameLevel() + 7)

        self:MakeMenuBuilder()
    end

    function KrowiAF_AchievementFrameFilterButtonMixin:OnMouseDown()
        if isModern then
            WowStyle1FilterDropdownMixin.OnMouseDown(self)
        else
            UIMenuButtonStretchMixin.OnMouseDown(self)
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            self.menuBuilder:Show(self, 96, 15)
        end
    end

    function KrowiAF_AchievementFrameFilterButtonMixin:OnShow()
        if isModern then
            WowStyle1FilterDropdownMixin.OnShow(self)
        end
        if AchievementFrame.Header.LeftDDLInset then
            AchievementFrame.Header.LeftDDLInset:Show()
        end
    end

    function KrowiAF_AchievementFrameFilterButtonMixin:OnHide()
        if AchievementFrame.Header.LeftDDLInset and (addon.Util.IsCataClassic or not AchievementFrameFilterDropdown:IsShown()) then
            AchievementFrame.Header.LeftDDLInset:Hide()
        end
    end
end