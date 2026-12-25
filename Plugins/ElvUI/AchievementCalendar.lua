local _, addon = ...

-- The achievement calendar's ElvUI skin (docs/work/2026-12-25-calendar-feature): its button on the achievement window's
-- header, its frame and its side window. ElvUI's part of the calendar (Plugins/ElvUI.lua, AddPart), installed only when
-- the feature started. The skin itself places the button (Plugins/ElvUI.lua, PlaceHeaderButton).
local doSkin, engine, skins, SkinAchievementsFrameLight -- from the context

local function SkinCalendarButton()
    skins:HandleButton(KrowiAF_AchievementFrameCalendarButton)
    KrowiAF_AchievementFrameCalendarButton:Size(22, 22)
    local fs = KrowiAF_AchievementFrameCalendarButton:CreateFontString(nil, nil, "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    KrowiAF_AchievementFrameCalendarButton:SetFontString(fs)
    local currentCalendarTime = C_DateAndTime.GetCurrentCalendarTime()
    KrowiAF_AchievementFrameCalendarButton:SetText(currentCalendarTime.monthDay)
end

local function SkinCalendarDayButton(button)
    button.DarkFrame:SetAlpha(.5)

    if doSkin.NoParchment then
        button:DisableDrawLayer('BACKGROUND')
    end

    button:SetTemplate(nil, nil, nil, true)
    button:SetBackdropColor(0,0,0,0)
    button:SetHighlightTexture(engine.media.glossTex)
    button:SetFrameLevel(button:GetFrameLevel() + 1)

    local hl = button:GetHighlightTexture()
    hl:SetVertexColor(1, 1, 1, 0.3)
    hl:Point('TOPLEFT', -1, 1)
    hl:Point('BOTTOMRIGHT')
    hl.SetAlpha = engine.noop
end

local function SkinCalendarFrame()
    KrowiAF_AchievementCalendarFrame:DisableDrawLayer("BORDER")
    KrowiAF_AchievementCalendarFrame:CreateBackdrop("Transparent")

    local closeButton = KrowiAF_AchievementCalendarFrame.CloseButton
    skins:HandleCloseButton(closeButton)
    closeButton:Point("TOPRIGHT", -4, -4)

    for i = 1, 7 do
        KrowiAF_AchievementCalendarFrame.WeekDayBackgrounds[i]:SetAlpha(0)
    end

    KrowiAF_AchievementCalendarFrame.MonthBackground:SetAlpha(0)
    KrowiAF_AchievementCalendarFrame.YearBackground:SetAlpha(0)

    skins:HandleNextPrevButton(KrowiAF_AchievementCalendarFrame.PrevMonthButton, nil, nil, true)
    skins:HandleNextPrevButton(KrowiAF_AchievementCalendarFrame.NextMonthButton, nil, nil, true)

    for i = 1, 42 do
        SkinCalendarDayButton(KrowiAF_AchievementCalendarFrame.DayButtons[i])
    end

    local weekdaySelectedTexture = KrowiAF_AchievementCalendarFrame.WeekdaySelectedTexture
    weekdaySelectedTexture:SetDesaturated(true)
    weekdaySelectedTexture:SetVertexColor(1, 1, 1, 0.6)

    local todayFrame = KrowiAF_AchievementCalendarFrame.TodayFrame
    todayFrame.Texture:Hide()
    todayFrame.Glow:Hide()

    todayFrame:SetTemplate()
    todayFrame:SetBackdropBorderColor(_G.NORMAL_FONT_COLOR:GetRGB())
    todayFrame:SetBackdropColor(0, 0, 0, 0)
    todayFrame:SetScript("OnUpdate", nil)

    hooksecurefunc(KrowiAF_AchievementCalendarFrame, "SetToday", function()
        todayFrame:SetAllPoints()
    end)

    KrowiAF_AchievementCalendarFrame.MonthAchievementsAndPoints:SetPoint("TOPRIGHT", -40, -13)
end

local function SkinCalendarSideFrame()
    KrowiAF_AchievementCalendarFrame.SideFrame:StripTextures(true)
    KrowiAF_AchievementCalendarFrame.SideFrame:SetTemplate('Transparent')
    KrowiAF_AchievementCalendarFrame.SideFrame:Point('TOPLEFT', KrowiAF_AchievementCalendarFrame.SideFrame:GetParent(), 'TOPRIGHT', 3, -24)
    KrowiAF_AchievementCalendarFrame.SideFrame.Header:StripTextures()
    skins:HandleCloseButton(KrowiAF_AchievementCalendarFrame.SideFrame.CloseButton)

    SkinAchievementsFrameLight(KrowiAF_AchievementCalendarFrame.SideFrame.AchievementsFrame)
end

-- The skin places the button, so the options that move it grey out and say why
local function DisableOptions()
    local button = KrowiAF_GetOptions.GetTable(addon.Metadata.Prefix .. "_Features", "args.AchievementCalendar.args.Settings.args.Button.args")
    button.OffsetX.disabled = true
    button.OffsetY.disabled = true
    addon.InjectOptions:AddTable(button, "ElvUIComment", {
        order = KrowiAF.UtilApi.InjectOptions.AutoOrderPlusPlus(), type = "description", width = "full",
        name = addon.L["Calendar Button Position Overwrite Desc"]:K_ReplaceVars(addon.L["ElvUI"])
    })
end

KrowiAF.PluginsApi.Plugins.ElvUI.AddPart({
    Install = function(context)
        if not addon.Features.IsStarted("AchievementCalendar") then
            return
        end
        doSkin, engine, skins, SkinAchievementsFrameLight = context.DoSkin, context.Engine, context.Skins, context.SkinAchievementsFrameLight
        hooksecurefunc(addon.Gui, "LoadWithBlizzard_AchievementUI", function()
            if doSkin.Achievements and KrowiAF_AchievementFrameCalendarButton then -- nil when making it raised
                SkinCalendarButton()
            end
            if doSkin.Calendar and KrowiAF_AchievementCalendarFrame then
                SkinCalendarFrame()
                SkinCalendarSideFrame()
            end
        end)
        if doSkin.Achievements then
            DisableOptions()
        end
    end
})