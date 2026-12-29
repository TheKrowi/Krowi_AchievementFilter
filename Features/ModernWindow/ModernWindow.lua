local _, addon = ...
addon.ModernWindow = {}
local modernWindow = addon.ModernWindow

-- The modern window (docs/work/2026-12-28-modern-window): an achievement window in a frame of the addon's own, next to
-- the one in Blizzard's achievement frame. It never loads Blizzard_AchievementUI by itself (a click on the buttons to today's
-- window or the calendar does), replaces no Blizzard function and
-- writes on no Blizzard frame. Retail only (its line in the .toc), off by default, and its switch shows in debug mode
-- only: players get it once it has Guild, Statistics and Compare. Its files, in load order (Files.xml): this
-- registration, what it has open (Window.lua), its two lists (Categories.lua, Achievements.lua), its start page (StartPage.lua), the tabs
-- that list what the game does (GameTabs.lua, Guild.lua, Statistics.lua), all its tabs (Tabs.lua), the buttons between the two windows
-- (Switching.lua), the filter button and the search box, comparing with a player (Compare.lua, PlayerMenu.lua), the frame (Frame.lua),
-- which window opens (Choice.lua) and the switch (Options.lua).

-- The number its dropdown saves, by name (the rule of addon.Enum, Settings/Enum.lua)
modernWindow.Enum = {
    Window = {Classic = 1, Modern = 2}
}

local function Start()
    modernWindow.LoadChoice()
    addon.Slots.HeaderButtons.Add({Order = 30, Make = modernWindow.LoadHeaderButton})
    modernWindow.LoadPlayerMenu()
end

addon.Features.Register({
    Name = "ModernWindow",
    Title = addon.L["Modern Window"],
    Switch = "modernWindow.enabled",
    Default = false,
    Start = Start
})