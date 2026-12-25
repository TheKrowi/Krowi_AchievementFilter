local _, addon = ...
local compatibility = KrowiAF.PluginsApi.Plugins.EllesmereUI

-- The achievement calendar's EllesmereUI skin (docs/work/2026-12-25-calendar-feature): its button on the achievement
-- window's header, its frame and its side window. EllesmereUI's part of the calendar (Plugins/EllesmereUI.lua, AddPart);
-- without a started calendar none of the three exists. The button stays where the window puts it.
local skin -- EllesmereUI's skin primitives, nil until it registered them

local function SkinCalendarButton()
    if not (skin and KrowiAF_AchievementFrameCalendarButton) then
        return
    end
    local button = KrowiAF_AchievementFrameCalendarButton
    skin.Button(button)
    skin.Font(button:GetFontString())
    skin.White(button:GetFontString()) -- GameFontBlack
    button:SetSize(22, 22) -- 40x40 art tile once flattened
end

local function SkinCalendarDayButton(button)
    if not (skin and button) then
        return
    end
    skin.Button(button)
    if button.DarkFrame then
        button.DarkFrame:SetAlpha(0.5)
    end
end

local function SkinCalendarTodayFrame(todayFrame)
    if not (skin and todayFrame) then
        return
    end

    -- No primitive covers a custom "today" highlight; repurpose the existing Glow
    -- art with the live accent color instead, per Guidelines for self-colored elements.
    if todayFrame.Texture then
        todayFrame.Texture:Hide()
    end
    if todayFrame.Glow then
        local r, g, b = skin.GetAccentColor()
        todayFrame.Glow:Show()
        todayFrame.Glow:SetVertexColor(r, g, b)
    end
end

local function SkinCalendarFrame()
    if not (skin and KrowiAF_AchievementCalendarFrame) then
        return
    end

    local frame = KrowiAF_AchievementCalendarFrame
    skin.Shell(frame)
    skin.CloseButton(frame.CloseButton)
    frame.CloseButton:SetPoint("TOPRIGHT", -4, -4)

    for i = 1, 7 do
        compatibility.FadeTexture(frame.WeekDayBackgrounds[i])
    end
    compatibility.FadeTexture(frame.MonthBackground)
    compatibility.FadeTexture(frame.YearBackground)

    skin.PageButton(frame.PrevMonthButton, "<")
    skin.PageButton(frame.NextMonthButton, ">")

    for i = 1, 42 do
        SkinCalendarDayButton(frame.DayButtons[i])
    end

    if frame.WeekdaySelectedTexture then
        frame.WeekdaySelectedTexture:SetDesaturated(true)
        frame.WeekdaySelectedTexture:SetVertexColor(1, 1, 1, 0.6)
    end

    SkinCalendarTodayFrame(frame.TodayFrame)
    frame.MonthAchievementsAndPoints:SetPoint("TOPRIGHT", -40, -13)
end

local function SkinCalendarSideFrame()
    if not (skin and KrowiAF_AchievementCalendarFrame) then
        return
    end

    local sideFrame = KrowiAF_AchievementCalendarFrame.SideFrame
    skin.Panel(sideFrame)
    sideFrame:ClearAllPoints()
    sideFrame:SetPoint("TOPLEFT", sideFrame:GetParent(), "TOPRIGHT", 3, -24)
    skin.FadeRegions(sideFrame.Header)
    skin.CloseButton(sideFrame.CloseButton)

    compatibility.SkinAchievementsFrameLight(sideFrame.AchievementsFrame)
end

compatibility.AddPart({
    -- The options that move the button grey out and say why, as they always did with this skin
    Install = function()
        if not addon.Features.IsStarted("AchievementCalendar") then
            return
        end
        local button = KrowiAF_GetOptions.GetTable(addon.Metadata.Prefix .. "_Features", "args.AchievementCalendar.args.Settings.args.Button.args")
        button.OffsetX.disabled = true
        button.OffsetY.disabled = true
        addon.InjectOptions:AddTable(button, "EllesmereUIComment", {
            order = KrowiAF.UtilApi.InjectOptions.AutoOrderPlusPlus(), type = "description", width = "full",
            name = addon.L["Calendar Button Position Overwrite Desc"]:K_ReplaceVars(addon.L["EllesmereUI"])
        })
    end,
    Apply = function(getSkin)
        skin = getSkin()
        SkinCalendarButton()
        SkinCalendarFrame()
        SkinCalendarSideFrame()
    end
})