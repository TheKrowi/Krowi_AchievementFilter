local _, addon = ...
addon.AchievementCalendar = {}
local feature = addon.AchievementCalendar

-- The achievement calendar (a feature since docs/work/2026-12-25-calendar-feature): the month view of the achievements
-- this character earned, opened by its button on the achievement window's header. Its files, in load order (Files.xml):
-- this registration, the month it shows (MonthCursor.lua), the button and the frame (Button.lua; DayButton/, Frame/,
-- SideFrame/), the settings (Options.lua) and the help page (Help.lua). The achievements earned per date are the core's
-- (SavedVariables/).

local function Start()
    addon.Slots.HeaderButtons.Add({Order = 10, Make = function(header) return feature.Load(header) end, MakeIn = function(parent) return feature.MakeButtonIn(parent) end}) -- a window makes it when it loads
    addon.Slots.MovableFrames.Add({Order = 10, GetFrame = function() return KrowiAF_AchievementCalendarFrame end, Position = "Calendar"})
    feature.FollowSettings()
    feature.FixFirstWeekDay(true) -- last: it may load Blizzard_Calendar
end

addon.Features.Register({
    Name = "AchievementCalendar",
    Title = addon.L["Achievement Calendar"],
    Switch = "calendar.enabled",
    Start = Start
})