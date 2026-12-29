local _, addon = ...
local feature = addon.AchievementCalendar

-- The offsets the player gave the button, which the window's row of header buttons reads when it places it
-- (Gui/HeaderButtons.lua)
local function SetOffsets(button)
    button.OffsetX = addon.Settings.Get("window.calendarButton.offsetX")
    button.OffsetY = addon.Settings.Get("window.calendarButton.offsetY")
end

local function NewButton(name, parent)
    local button = CreateFrame("Button", name, parent)
    button:SetSize(40, 40)

    local ntex = button:CreateTexture()
	ntex:SetTexture("Interface/Calendar/UI-Calendar-Button")
	ntex:SetTexCoord(0, 0.390625, 0, 0.78125)
	ntex:SetAllPoints()
	button:SetNormalTexture(ntex)

    local ptex = button:CreateTexture()
	ptex:SetTexture("Interface/Calendar/UI-Calendar-Button")
	ptex:SetTexCoord(0.5, 0.890625, 0, 0.78125)
	ptex:SetAllPoints()
	button:SetPushedTexture(ptex)

    local htex = button:CreateTexture()
	htex:SetTexture("Interface/Minimap/UI-Minimap-ZoomButton-Highlight")
    htex:SetBlendMode("ADD")
	htex:SetAllPoints()
	button:SetHighlightTexture(htex)

    local fs = button:CreateFontString(nil, nil, "GameFontBlack")
    fs:SetPoint("CENTER", 0, -2)
    button:SetFontString(fs)

    button:SetScript("OnClick", function()
		addon.Windows.Today:Prepare() -- the calendar is made with that window, whose Blizzard part it needs
		if KrowiAF_AchievementCalendarFrame then -- nil when making it raised
			KrowiAF_AchievementCalendarFrame:Show()
		end
	end)
    return button
end

local function SetDay(button)
    button:SetText(C_DateAndTime.GetCurrentCalendarTime().monthDay)
end

-- The calendar's frame and its button, once, when the achievement window makes its header buttons (Slots.lua,
-- HeaderButtons)
function feature.Load(header)
    local frame = CreateFrame("Frame", "KrowiAF_AchievementCalendarFrame", UIParent, "KrowiAF_AchievementCalendarFrame_Template")
    addon.Gui:SetFrameToLastPosition(frame, "Calendar")
    local button = NewButton("KrowiAF_AchievementFrameCalendarButton", header)
    SetOffsets(button)
    AchievementFrame:HookScript("OnShow", function()
        SetDay(button)
    end)
    return button
end

-- Another achievement window's, which places it: the offsets are about today's
function feature.MakeButtonIn(parent)
    local button = NewButton(nil, parent)
    button:SetScript("OnShow", SetDay)
    SetDay(button)
    return button
end

-- The calendar's place back to its first one, on a made frame at once; without one it opens there
function feature.ResetPosition()
    addon.SavedVariables.SavedData.SetPosition("Calendar", {
        X = 150,
        Y = -80
    })
    if KrowiAF_AchievementCalendarFrame then
        addon.Gui:SetFrameToLastPosition(KrowiAF_AchievementCalendarFrame, "Calendar")
    end
end

-- The game's first day of the week for a profile that holds none (the declared -1). Blizzard_Calendar's localization sets
-- the game's (CALENDAR_FIRST_WEEKDAY per language); mayLoad: load it for that when it is not loaded, which only the login
-- does. A settings-profile action never loads it (the taint review of docs/work/2026-12-05-profile-switch: loading it from
-- addon code mid-session takes the load from Blizzard's own path) and leaves -1 for the next login instead.
function feature.FixFirstWeekDay(mayLoad)
    local firstWeekDay = addon.Settings.Get("calendar.firstWeekDay")
    if firstWeekDay >= 1 and firstWeekDay <= 7 then
        return
    end
    if not C_AddOns.IsAddOnLoaded("Blizzard_Calendar") then
        if not mayLoad then
            return
        end
        C_AddOns.LoadAddOn("Blizzard_Calendar") -- breaks Blizzard_Calendar
    end
    addon.Settings.Set("calendar.firstWeekDay", CALENDAR_FIRST_WEEKDAY)
end

-- A setting that changes what is drawn acts on a made calendar at once, whoever changed it: its row or a settings-profile
-- switch, copy or reset. From the feature's Start.
function feature.FollowSettings()
    local function MoveButton()
        if KrowiAF_AchievementFrameCalendarButton then
            SetOffsets(KrowiAF_AchievementFrameCalendarButton)
            addon.Gui.HeaderButtons.Layout()
        end
    end
    addon.Settings.OnChange("window.calendarButton.offsetX", MoveButton)
    addon.Settings.OnChange("window.calendarButton.offsetY", MoveButton)
    addon.Settings.OnChange("calendar.firstWeekDay", function() -- FixFirstWeekDay's write comes here too
        if KrowiAF_AchievementCalendarFrame then
            KrowiAF_AchievementCalendarFrame:Update()
        end
    end)
    addon.Settings.OnChange("calendar.mouseWheelPanScalar", function()
        if KrowiAF_AchievementCalendarFrame then
            local list, value = KrowiAF_AchievementCalendarFrame.SideFrame.AchievementsFrame, addon.Settings.Get("calendar.mouseWheelPanScalar")
            list.ScrollBox.wheelPanScalar = value
            list.ScrollBar.wheelPanScalar = value
        end
    end)
    -- A new or reset profile has no first day of the week yet: the game's, as a login gives it, while Blizzard_Calendar is loaded
    addon.Settings.OnProfileChanged("options", function() feature.FixFirstWeekDay(false) end)
end