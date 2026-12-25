local _, addon = ...
local L = addon.L

-- The achievement calendar's help page in the options window, whether the feature is on or off, and its Show me scene,
-- which the registry wires only while the feature is started (Features.lua AddHelp). The scene is shared with
-- /kaftest pictures through Options.Window.HelpScenes.

local window = addon.Options.Window
local blocks, kit = window.HelpBlocks, window.ShowMeKit

addon.Features.AddHelp("AchievementCalendar", {
    Id = "calendar",
    Title = L["Achievement Calendar"],
    Blocks = blocks.Blocks(
        blocks.Picture("CalendarDays"),
        blocks.Text(L["Help Calendar Intro"]),
        blocks.Term(L["Help Calendar Hover Term"], L["Help Calendar Hover"]),
        blocks.Term(L["Help Calendar Click Term"], L["Help Calendar Click"]),
        blocks.Term(L["Help Calendar Arrow Term"], L["Help Calendar Arrow"]),
        blocks.Term(L["Help Calendar Wheel Term"], L["Help Calendar Wheel"])
    ),
    Scene = function(ready)
        kit.LoadAchievementUI()
        KrowiAF_AchievementCalendarFrame:Show()
        kit.Ready(ready, {Calendar = KrowiAF_AchievementCalendarFrame})
    end
})