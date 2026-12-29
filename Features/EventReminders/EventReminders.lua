local _, addon = ...
addon.EventReminders = {}
local eventReminders = addon.EventReminders

-- Event reminders (docs/work/2026-11-12-event-reminders): pop-ups and chat lines for the events going on and the
-- holidays coming up, on login, on reload and when an event starts, and the side buttons beside the achievement window
-- or the world map. Its switch is the setting reminders always had, EventReminders.Enabled. Its files, in load order
-- (Files.xml): this registration and the table addon.EventReminders, the event sources (Data/: the custom timers,
-- Blizzard's event scheduler, KAF's fixed schedules, the watcher, the active and upcoming events), the pop-ups
-- (AlertFrame/, AlertSystem.lua), the side buttons (SideButton/, SideButtonSystem.lua) and their menu (Menu/), the
-- per-event toggles (EventOptions.lua), the settings (Options.lua) and the help pages (Help.lua). The event data itself,
-- the event objects and the calendar cache are the core's (Api/EventDataApi.lua, Data/EventData.lua): the obtainable
-- state reads them whether reminders are on or off. The GUI tables keep their names under addon.Gui, which the tests reach.

-- The numbers its dropdowns save, by name, each written here once (the rule of addon.Enum, Settings/Enum.lua)
eventReminders.Enum = {
    SideButtonsAnchor = { AchievementWindow = 1, WorldMap = 2 },
    TimeDisplayLine1 = { EndTime = 1, TimeLeft = 2 },
    TimeDisplayLine2 = { None = 1, EndTime = 2, TimeLeft = 3 },
    PopUpsAppliesTo = { EveryAlert = 1, EventReminders = 2 },
    PopUpsGrowDirection = { Up = 1, Down = 2 },
}

-- The reminders on login and on reload, each after its delay and once the calendar is read (Data/EventData.lua); zoning
-- into an instance fires the event too, without either flag (isLogin, isReload)
local function OnEnteringWorld(isLogin, isReload)
    if not (isLogin or isReload) then
        return
    end
    local triggers = addon.Gui.EventReminderAlertSystem.Triggers
    local when = isLogin and "onLogin" or "onReload"
    local popUps, chatMessages = triggers["popUps." .. when], triggers["chatMessages." .. when]
    local popUpsUpcoming, chatMessagesUpcoming = triggers["popUps." .. when .. "Upcoming"], triggers["chatMessages." .. when .. "Upcoming"]
    C_Timer.After(0, function()
        C_Timer.After(addon.Settings.Get("eventReminders.onLoginDelay"), function()
            addon.EventData.ContinueOnCalendarRead(function()
                eventReminders.EventScheduler.EnsureData() -- the times of the events from Blizzard's event scheduler, for the reminders below
                addon.Gui.EventReminderAlertSystem:ShowActiveEventsOnPlayerEnteringWorld(popUps, chatMessages)
                eventReminders.EventObserver.Start() -- after the reminders, so nothing it does can stop them; learns the older events' starts, once a session
            end)
        end)
    end)
    C_Timer.After(0, function()
        C_Timer.After(addon.Settings.Get("eventReminders.onLoginUpcomingDelay"), function()
            addon.EventData.ContinueOnCalendarRead(function()
                addon.Gui.EventReminderAlertSystem:ShowUpcomingCalendarEventsOnPlayerEnteringWorld(popUpsUpcoming, chatMessagesUpcoming)
            end)
        end)
    end)
end

local function OnEvent(self, event, arg1, arg2)
    if event == "PLAYER_ENTERING_WORLD" then
        OnEnteringWorld(arg1, arg2)
    elseif event == "ADDON_LOADED" and arg1 == "Blizzard_Calendar" then
        self:UnregisterEvent("ADDON_LOADED")
        eventReminders.EventData.LoadBlizzard_Calendar()
    end
end

-- At ADDON_LOADED, after the options load (Features.lua StartAll): the pop-ups' own alert container before the login
-- events it waits for, the side buttons on the world map (the achievement window's wait for AfterAchievementUI), the
-- watcher's log in the Data Manager, the event timeline, and last the listener for the login and the calendar, which
-- acts on its own: a start that fails before it leaves no pop-up running (.claude/rules/features.md)
local function Start()
    addon.Gui.EventReminderAlertSystem:Load()
    addon.Gui.EventReminderSideButtonSystem:Load()
    addon.Slots.DataManagerTabs.Add(eventReminders.EventObserver.DataManagerTab)
    -- the event timeline (Timeline/; docs/work/2026-12-05-event-timeline): its slash command and the minimap icon's
    -- Shift click; the window itself is made at its first open
    eventReminders.Timeline.Load()
    addon.Slots.HeaderButtons.Add({Order = 20, Make = function(header) return eventReminders.Timeline.LoadButton(header) end,
        MakeIn = function(parent) return eventReminders.Timeline.NewButton(parent) end})
    addon.Slots.IconClicks.Add({Modifier = "Shift", Label = addon.L["Icon Shift Left click"], Run = eventReminders.Timeline.Open})
    local listener = CreateFrame("Frame")
    eventReminders.Listener = listener
    listener:SetScript("OnEvent", OnEvent)
    listener:RegisterEvent("PLAYER_ENTERING_WORLD")
    if C_AddOns.IsAddOnLoaded("Blizzard_Calendar") then
        eventReminders.EventData.LoadBlizzard_Calendar()
    else
        listener:RegisterEvent("ADDON_LOADED")
    end
end

-- The side buttons on the achievement window, once it exists; Load left them unloaded when it was their anchor
local function AfterAchievementUI()
    local sideButtons = addon.Gui.EventReminderSideButtonSystem
    if not sideButtons.Loaded then
        sideButtons:Load()
    end
end

addon.Features.Register({
    Name = "EventReminders",
    Title = addon.L["Event reminders"],
    Switch = "eventReminders.enabled",
    Start = Start,
    AfterAchievementUI = AfterAchievementUI
})