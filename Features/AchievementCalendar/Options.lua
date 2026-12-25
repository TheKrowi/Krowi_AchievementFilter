local _, addon = ...
local L = addon.L

-- The achievement calendar's settings and its section of the options window, whether the feature is on or off; the
-- registry puts the switch on top (Features.lua). The keys are the ones the settings had before the calendar was a
-- feature, so a player's choices stay (docs/work/2026-12-25-calendar-feature).

local AdjustedWidth = addon.InjectOptions.AdjustedWidth
local feature = addon.AchievementCalendar
local settings = addon.Features.Path("AchievementCalendar") .. ".args.Settings.args."

-- Turning it off resets the place, which is kept account-wide, so only the player's own click on the row does, never a
-- settings-profile switch, as for the achievement window (Options/Layout.lua)
local function RememberPositionSet(_, value)
    if addon.Settings.Get("window.rememberPosition.calendar") == value then
        return
    end
    addon.Settings.Set("window.rememberPosition.calendar", value)
    if not value then
        feature.ResetPosition()
    end
end

local function Rows()
    return {
        LockAchievementMonth = addon.Settings.Row("calendar.lockAchievementMonth", {
            order = 1, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Lock month when closed by achievement"],
            desc = L["Lock month when closed by achievement Desc"]:KAF_AddDefaultValueText("calendar.lockAchievementMonth"),
        }),
        LockMonth = addon.Settings.Row("calendar.lockMonth", {
            order = 2, type = "toggle", width = AdjustedWidth(1.5),
            name = L["Lock month"],
            desc = L["Lock month Desc"]:KAF_AddDefaultValueText("calendar.lockMonth"),
        }),
        FirstDayOfTheWeek = addon.Settings.Row("calendar.firstWeekDay", {
            order = 3, type = "select", width = AdjustedWidth(1.5),
            name = L["First day of the week"],
            desc = L["First day of the week Desc"],
            values = CALENDAR_WEEKDAY_NAMES
        }),
        MouseWheelPanScalar = addon.Settings.Row("calendar.mouseWheelPanScalar", {
            order = 4, type = "range", width = AdjustedWidth(1.5),
            name = L["Mouse Wheel Scroll Speed"],
            desc = L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(L["Achievements"]):KAF_AddDefaultValueText("calendar.mouseWheelPanScalar"),
        }),
        RememberLastPosition = addon.Settings.Row("window.rememberPosition.calendar", {
            order = 5, type = "toggle", width = AdjustedWidth(2),
            name = L["Remember frame position"]:K_ReplaceVars(L["Achievement Calendar"]),
            desc = L["Remember frame position Desc"]:K_ReplaceVars(L["Achievement Calendar"]):KAF_AddDefaultValueText("window.rememberPosition.calendar"),
            set = RememberPositionSet
        }),
        ResetPosition = {
            order = 6, type = "execute", width = AdjustedWidth(),
            name = L["Reset position"],
            desc = L["Reset position Desc"]:K_ReplaceVars(L["Achievement Calendar"]),
            func = function() feature.ResetPosition() end
        },
        -- A group of its own: a skin that places the button puts its note in it
        -- (Plugins/ElvUI/AchievementCalendar.lua and the other skins')
        Button = {
            order = 7, type = "group", inline = true,
            name = L["Calendar button"],
            args = {
                OffsetX = addon.Settings.Row("window.calendarButton.offsetX", {
                    order = 1, type = "range", width = AdjustedWidth(1.45),
                    name = L["Horizontal Position"],
                    desc = L["Calendar button horizontal position Desc"]:K_ReplaceVars(L["Calendar button"]):KAF_AddDefaultValueText("window.calendarButton.offsetX"),
                }),
                OffsetY = addon.Settings.Row("window.calendarButton.offsetY", {
                    order = 2, type = "range", width = AdjustedWidth(1.45),
                    name = L["Vertical Position"],
                    desc = L["Calendar button vertical position Desc"]:K_ReplaceVars(L["Calendar button"]):KAF_AddDefaultValueText("window.calendarButton.offsetY"),
                })
            }
        }
    }
end

-- Between Achievement guides and the Data Manager in the Achievement window group (Options/Window/Map.lua)
local function Sections()
    return {
        { Id = "calendar", Name = L["Calendar"], Card = L["Card Calendar"], NavGroup = "window", Order = 120, Groups = {
            { Header = L["Calendar"], Entries = { -- the switch, which the registry puts on top
                { Path = settings .. "LockAchievementMonth" },
                { Path = settings .. "LockMonth" },
                { Path = settings .. "FirstDayOfTheWeek" },
                { Path = settings .. "MouseWheelPanScalar" },
                { Path = settings .. "RememberLastPosition", With = settings .. "ResetPosition" },
            } },
            { Header = L["Calendar button"], Entries = {
                { Group = settings .. "Button" },
            } },
        } },
    }
end

addon.Features.AddOptions("AchievementCalendar", {
    Defaults = {
        ["calendar.firstWeekDay"] = -1, -- none yet: the game's at login (Button.lua, FixFirstWeekDay)
        ["calendar.lockAchievementMonth"] = true,
        ["calendar.lockMonth"] = false,
        ["calendar.mouseWheelPanScalar"] = {Type = "number", Default = 1, Min = 1, Max = 50, Step = 1},
        ["window.calendarButton.offsetX"] = {Type = "number", Default = 0, Min = -50, Max = 50, Step = 1},
        ["window.calendarButton.offsetY"] = {Type = "number", Default = 0, Min = -50, Max = 50, Step = 1},
        ["window.rememberPosition.calendar"] = false,
    },
    Rows = Rows,
    Sections = Sections
})