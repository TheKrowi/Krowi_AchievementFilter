local _, addon = ...

-- The achievement calendar's GW2_UI skin (docs/work/2026-12-25-calendar-feature): its button on the achievement window's
-- header, as a 32-pixel icon. GW2_UI's part of the calendar (Plugins/GW2_UI/GW2_UI.lua, AddPart), installed only when the
-- feature started. The skin itself places the button (Plugins/GW2_UI/GW2_UI.lua, PlaceHeaderButton).

local function SkinCalendarButton()
    if not KrowiAF_AchievementFrameCalendarButton then -- making it raised
        return
    end
    KrowiAF_AchievementFrameCalendarButton:SetText("")
    KrowiAF_AchievementFrameCalendarButton:SetHitRectInsets(0, 0, 0, 0)
    KrowiAF_AchievementFrameCalendarButton:SetSize(32, 32)
    KrowiAF_AchievementFrameCalendarButton:GwStripTextures()
    KrowiAF_AchievementFrameCalendarButton:SetNormalTexture("Interface/AddOns/GW2_UI/textures/icons/calendar")
    KrowiAF_AchievementFrameCalendarButton:SetPushedTexture("Interface/AddOns/GW2_UI/textures/icons/calendar")
    KrowiAF_AchievementFrameCalendarButton:SetHighlightTexture("Interface/AddOns/GW2_UI/textures/icons/calendar")
    KrowiAF_AchievementFrameCalendarButton:GetNormalTexture():SetTexCoord(0, 1, 0, 1)
    KrowiAF_AchievementFrameCalendarButton:GetPushedTexture():SetTexCoord(0, 1, 0, 1)
    KrowiAF_AchievementFrameCalendarButton:GetHighlightTexture():SetTexCoord(0, 1, 0, 1)
end

-- The skin places the button, so the options that move it grey out and say why
local function DisableOptions()
    local button = KrowiAF_GetOptions.GetTable(addon.Metadata.Prefix .. "_Features", "args.AchievementCalendar.args.Settings.args.Button.args")
    button.OffsetX.disabled = true
    button.OffsetY.disabled = true
    KrowiAF.UtilApi.InjectOptions:AddTable(button, "GW2_UIComment", {
        order = KrowiAF.UtilApi.InjectOptions.AutoOrderPlusPlus(), type = "description", width = "full",
        name = addon.L["Calendar Button Position Overwrite Desc"]:K_ReplaceVars(addon.L["GW2_UI"])
    })
end

KrowiAF.PluginsApi.Plugins.GW2_UI.AddPart({
    Install = function(context)
        if not (addon.Features.IsStarted("AchievementCalendar") and context.DoSkin.Achievements) then
            return
        end
        hooksecurefunc(addon.Gui, "LoadWithBlizzard_AchievementUI", SkinCalendarButton)
        DisableOptions()
    end
})