local _, addon = ...
addon.Tests.Events = {}
local events = addon.Tests.Events
local line1, line2 = addon.EventReminders.Enum.TimeDisplayLine1, addon.EventReminders.Enum.TimeDisplayLine2

-- Event reminders from Blizzard's event scheduler and from fixed schedules (docs/work/2026-10-21-event-scheduler). The
-- scenarios run at fixed times on a fixture shaped like what C_EventScheduler returned in game on 2026-10-21
-- (Tests/Scheduler.lua): the five Curse Surge variants of The Coiled Isle, area POIs 8936-8940, one every 1800 s in
-- the order the game showed, each lasting 1800 s plus a few seconds, and one occurrence listed twice under its key, as
-- the game lists every Aqir Invasion. In game the fixture replaces the scheduler cache for the run and the real data
-- is read again after it; headlessly (.claude/tools/headless/run-tests.lua) the same fixture comes from a model of the
-- scheduler, on the real data load. The soup's scenarios read Community Feast: Active (4731) at fixed UTC times, with
-- the widget absent, as anywhere outside the Azure Span (its Next row is gone: no lead-up phases, Krowi, 2026-12-05). They read the player's region, so in game they
-- SKIP outside Europe; the schedule of the other regions is checked directly on its own function.
-- Kind:
--   Surge: GetWorldEventDetails of Event at T0 + At; "no event" when no event is registered for the POI, "not active",
--     or "ends at T0+<seconds>" and whether its name is the game's
--   Surges: which of the five Curse Surge events is going on at T0 + At
--   Duplicates: how many occurrences the scheduler cache keeps for Poi after the fixture
--   Soup: GetWidgetEventDetails of Event at At; "not shown", or "ends in <seconds>"
--   FeastTimes: the soup schedule of Region at At: "next start in <seconds>, active <seconds> left | not active"
--   Scheduler: what Features/EventReminders/Data/EventScheduler.lua does in the story Story, told through a model of the game in place of the
--     game (UseSourceForTest): the scheduler's answers and the calls made to it, combat, the world map and the clock. The
--     model lists the five Curse Surges every 9000 s for three days from its clock, as the game does, so the stories
--     run the same in game and headlessly.
--   DateLine: the date line of an upcoming or an active reminder (Reminder) for a calendar event that is never
--     registered, with the date format Format, time display line 1 End Time and line 2 Line2 (None unless given), and
--     with Names the day and month names replaced, as on a non-English client, by test names in place of the addon's
--     own (docs/work/2026-10-25-upcoming-reminder-date). "error" when the line raises; otherwise one description per
--     line, joined with " / ": with Names "start names" or "end names" when it is that date in the test names (their
--     first three characters with Short), without "start" or "end" when it is date(Format) of that date; else "other". Until 2026-10-25 an upcoming line showed the occurrence's end, and raised with Names because it
--     read the names from the active occurrence an upcoming event does not have ("end" and "error", verified in game on
--     Retail 12.1.5 on 2026-10-25); it now shows the start, with the start's names. The code review of the fix found
--     that %a and %b cut the names by bytes ("other", headless only) and that line 2's End Time showed the start a
--     second time ("start / start"); line 2 now shows the end, as Krowi chose on 2026-10-25.
--   ChatPasses: the chat lines of the active events' reminder for test events that are never registered, one per entry
--     of Ends, each ending that many seconds from the realm's clock, in that order, through Passes refresh passes at the
--     same second (ShowActiveEvents with chat messages on and pop-ups off, then ForgetEndedReminders, as the refresh runs
--     them, so the pruning drops only records that have already ended): "headers <n>, lines <n>", with ", a line before
--     its header" when an event line comes before the first header. Until 2026-10-28 an
--     event the reminders judged ended printed the "Active events:" header with no line under it, and as its record was
--     dropped in the same pass, the header came back on every pass ("headers 3, lines 0"; in a raid on Retail, 33 times
--     in a minute; docs/work/2026-10-28-active-events-chat-repeat). The header now comes with the pass's first line.
--   PoiSeconds: GetWorldEventDetails of a world event that is never registered, whose POI is on its map and reports
--     SecondsLeft, through a model of C_AreaPoiInfo that only the headless runner has (SKIP in game): "not active",
--     "no time data", "ends in <seconds>" or "ended <seconds> s ago". Until 2026-10-28 negative seconds left gave an end
--     in the past ("ended 20 s ago"); they now count as not active, as Krowi chose on 2026-10-28.
--   CalendarMonth: the month Blizzard's calendar shows and what the holiday cache (Data/EventData.lua) answers at the
--     end of the story Story, through a model of Blizzard's calendar that only the headless runner has (env.Calendar;
--     SKIP in game: test code never opens Blizzard's calendar, whose OnShow would run tainted, and the game's C_Calendar
--     cannot be swapped for a model): "month +<n>, holiday found|not found", n the months from today's to the one the
--     calendar has selected. Each story starts on a fresh cache. open-after-restriction: the first read meets secret
--     values, as after a login inside a restricted place; the player opens the calendar and pages two months on;
--     PLAYER_ENTERING_WORLD on leaving clears the refusal; a read (a row, a tooltip, the reminders' tick).
--     closed-after-restriction: the same with a read while the calendar is open, then the calendar closes and a read.
--     not-loaded: Blizzard's calendar not loaded yet, a read. Until 2026-12-05 a read rebuilt the cache with the calendar
--     open, which walked the months and left the calendar on today's ("month +0, holiday found" for
--     open-after-restriction); the cache now waits until the calendar closes, as Krowi chose on 2026-12-05
--     (docs/work/2026-12-05-calendar-month-jump).
--   LoginPass: the chat lines of the reminders around the login passes, in the story Story, on test events and with
--     the session put back to before the login passes (the reminder lists empty, neither pass run) and restored after;
--     the refresh is its reminder step (RemindOnRefresh) with chat-only event-start triggers. Calendar: on the holiday of
--     the headless calendar model (SKIP in game). ActiveBeforeLogin: a refresh, the active login pass, a refresh with a
--     second event that started since; UpcomingBeforeLogin: the same for a holiday, with no second one;
--     UpcomingSwitchedOn: the upcoming login pass with Upcoming Holidays off, then switched on, two refreshes. "<step>
--     <lines>" per step. Until 2026-12-08 a refresh before the login pass reminded every event, which the login pass
--     then reminded again ("refresh 1, login 1"), when a side button's window opened within the login delays; a
--     regression of #520, which moved the lists into memory (docs/work/2026-12-08-event-reminder-lists). Upcoming
--     Holidays switched on mid-session reminds each holiday once at the next refresh, as Krowi chose on 2026-12-08.
-- Until 2026-10-21 no Curse Surge event existed, nothing kept scheduler data, and the soup was only shown while its
-- widget was there, in its zone (the Recorded values of the before-run, verified in game on Retail 12.1.5). The code
-- review of 2026-10-21 found what the scheduler stories record, and Krowi chose that the soup's Next shows only in the
-- 15 minutes before a cooking, not all the time.

local surgeOrder = {8938, 8936, 8939, 8937, 8940}
local surgeT0 = 1800000000 -- 2027-01-15 08:00:00 UTC, on the half hour
local surgeLength, surgeJitter, surgeCount = 1800, 28, 10
local duplicatedIndex = 3 -- the third occurrence is listed twice, as the game lists every Aqir Invasion
local soupAt = 1800000000 -- 08:00 UTC: Europe's soups start at 01:00 and every 90 minutes, so the next at 08:30
events.Scenarios = {
    {Name = "curse-surge-active", Kind = "Surge", Event = 8938, At = 100, RetailOnly = true,
        Recorded = "ends at T0+1828, game name", Target = "ends at T0+1828, game name"},
    {Name = "curse-surge-rotation", Kind = "Surges", At = 1840, RetailOnly = true, -- past the first one's end, start plus its 28 s
        Recorded = "8936", Target = "8936"},
    {Name = "curse-surge-after-last", Kind = "Surges", At = surgeCount * surgeLength + 100, RetailOnly = true,
        Recorded = "none", Target = "none"},
    {Name = "curse-surge-duplicate-key", Kind = "Duplicates", Poi = 8939, RetailOnly = true,
        Recorded = "2", Target = "2"},
    {Name = "soup-active-eu", Kind = "Soup", Event = 4731, At = soupAt + 1800 + 300, RetailOnly = true,
        Recorded = "ends in 600", Target = "ends in 600"},
    {Name = "soup-between-eu", Kind = "Soup", Event = 4731, At = soupAt, RetailOnly = true,
        Recorded = "not shown", Target = "not shown"},
    {Name = "feast-times-na", Kind = "FeastTimes", Region = 1, At = soupAt,
        Recorded = "next start in 3600, not active", Target = "next start in 3600, not active"},
    {Name = "feast-times-kr", Kind = "FeastTimes", Region = 2, At = soupAt + 60, -- Korea's soups start at 00:30 and every 90 minutes: 08:00 here
        Recorded = "next start in 5340, active 840 left", Target = "next start in 5340, active 840 left"},
    {Name = "feast-times-unknown-region", Kind = "FeastTimes", Region = 99, At = soupAt,
        Recorded = "no schedule", Target = "no schedule"},
    {Name = "scheduler-answer", Kind = "Scheduler", Story = "Answer", RetailOnly = true,
        Recorded = "login with no data: asked 1, read 0; the answer: read 1; an update not asked for: read 0", Target = "login with no data: asked 1, read 0; the answer: read 1; an update not asked for: read 0"},
    {Name = "scheduler-refill", Kind = "Scheduler", Story = "Refill", RetailOnly = true,
        Recorded = "reads 1; times short: reads 2; a lookup after: reads 2", Target = "reads 1; times short: reads 2; a lookup after: reads 2"},
    {Name = "scheduler-refill-mid-lookup", Kind = "Scheduler", Story = "RefillMidLookup", RetailOnly = true,
        Recorded = "going on", Target = "going on"},
    {Name = "scheduler-pending-lapses", Kind = "Scheduler", Story = "PendingLapses", RetailOnly = true,
        Recorded = "answer with the map open: read 0; while pending: calls 0; 301 s after asking: read 1", Target = "answer with the map open: read 0; while pending: calls 0; 301 s after asking: read 1"},
    {Name = "scheduler-combat", Kind = "Scheduler", Story = "Combat", RetailOnly = true,
        Recorded = "in combat: calls 0; after combat: read 1", Target = "in combat: calls 0; after combat: read 1"},
    {Name = "scheduler-fired-inside", Kind = "Scheduler", Story = "FiredInside", RetailOnly = true,
        Recorded = "reported; calls after 0", Target = "reported; calls after 0"},
    {Name = "scheduler-unlisted-variant", Kind = "Scheduler", Story = "Unlisted", RetailOnly = true,
        Recorded = "reads in six hours 1", Target = "reads in six hours 1"},
    {Name = "scheduler-reminders-off", Kind = "Scheduler", Story = "RemindersOff", RetailOnly = true,
        Recorded = "calls 0", Target = "calls 0"},
    {Name = "scheduler-name-arrives", Kind = "Scheduler", Story = "NameArrives", RetailOnly = true,
        Recorded = "before: none; after: game", Target = "before: none; after: game"},
    {Name = "scheduler-for-each-occurrence", Kind = "Scheduler", Story = "ForEachOccurrence", RetailOnly = true,
        Recorded = "8938: kept, 10 in a day, the first -100..1728; an event KAF has no row for: nothing kept", Target = "8938: kept, 10 in a day, the first -100..1728; an event KAF has no row for: nothing kept"},
    {Name = "scheduler-keep-others", Kind = "Scheduler", Story = "KeepOthers", RetailOnly = true,
        Recorded = "before: others none; asked: reads 1, others 99001, 10 in a day; asked again: reads 0", Target = "before: others none; asked: reads 1, others 99001, 10 in a day; asked again: reads 0"},
    {Name = "upcoming-date-default-format", Kind = "DateLine", Reminder = "upcoming", Format = "%d/%m/%Y %R", Names = false,
        Recorded = "start", Target = "start"},
    {Name = "upcoming-date-names", Kind = "DateLine", Reminder = "upcoming", Format = "%A %d %B %Y", Names = true,
        Recorded = "start names", Target = "start names"},
    {Name = "active-date-names", Kind = "DateLine", Reminder = "active", Format = "%A %d %B %Y", Names = true,
        Recorded = "end names", Target = "end names"},
    {Name = "active-date-abbreviated", Kind = "DateLine", Reminder = "active", Format = "%a %d %b %Y", Names = true, Short = true,
        Recorded = "end names", Target = "end names"},
    {Name = "upcoming-date-both-lines", Kind = "DateLine", Reminder = "upcoming", Format = "%d/%m/%Y %R", Names = false, Line2 = line2.EndTime,
        Recorded = "start / end", Target = "start / end"},
    {Name = "chat-ended-event", Kind = "ChatPasses", Ends = {-10}, Passes = 3,
        Recorded = "headers 0, lines 0", Target = "headers 0, lines 0"},
    {Name = "chat-active-event", Kind = "ChatPasses", Ends = {600}, Passes = 3,
        Recorded = "headers 1, lines 1", Target = "headers 1, lines 1"},
    {Name = "chat-ended-then-active", Kind = "ChatPasses", Ends = {-10, 600, 900}, Passes = 3,
        Recorded = "headers 1, lines 2", Target = "headers 1, lines 2"},
    {Name = "poi-negative-seconds", Kind = "PoiSeconds", SecondsLeft = -20, RetailOnly = true,
        Recorded = "not active", Target = "not active"},
    {Name = "poi-seconds-left", Kind = "PoiSeconds", SecondsLeft = 600, RetailOnly = true,
        Recorded = "ends in 600", Target = "ends in 600"},
    {Name = "calendar-open-after-restriction", Kind = "CalendarMonth", Story = "open-after-restriction",
        Recorded = "month +2, holiday not found", Target = "month +2, holiday not found"},
    {Name = "calendar-closed-after-restriction", Kind = "CalendarMonth", Story = "closed-after-restriction",
        Recorded = "month +0, holiday found", Target = "month +0, holiday found"},
    {Name = "calendar-not-loaded", Kind = "CalendarMonth", Story = "not-loaded",
        Recorded = "month +0, holiday found", Target = "month +0, holiday found"},
    -- The read in pieces for the login passes (docs/work/2026-12-27-data-load; before it, one long frame): the pieces and
    -- the months the calendar stood on after each, when the waiting pass ran and what it found of a holiday today, one
    -- three months on and one in the last month read, next year, whether the load waited meanwhile and no longer after, the selections and the errors
    {Name = "calendar-pieces-slow-selection", Kind = "CalendarRead", SelectMs = 4,
        Recorded = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 0",
        Target = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 0"},
    {Name = "calendar-pieces-fast-selection", Kind = "CalendarRead", SelectMs = 1,
        Recorded = "pieces 2 on +0, ran 1 today later next-year, held yes then no, selections 15, errors 0",
        Target = "pieces 2 on +0, ran 1 today later next-year, held yes then no, selections 15, errors 0"},
    {Name = "calendar-opened-between-pieces", Kind = "CalendarRead", SelectMs = 4, After = 5, Do = "open",
        Recorded = "pieces 5 on +0, ran 1 nothing, held yes then no, selections 12, errors 0, player's month +2, closed today later next-year",
        Target = "pieces 5 on +0, ran 1 nothing, held yes then no, selections 12, errors 0, player's month +2, closed today later next-year"},
    {Name = "calendar-hidden-between-pieces", Kind = "CalendarRead", SelectMs = 4, After = 2, Do = "hide",
        Recorded = "pieces 4 on +0, ran 1 nothing, held yes then no, selections 8, errors 0",
        Target = "pieces 4 on +0, ran 1 nothing, held yes then no, selections 8, errors 0"},
    {Name = "calendar-asked-between-pieces", Kind = "CalendarRead", SelectMs = 4, After = 5, Do = "ask",
        Recorded = "pieces 5 on +0, ran 1 today later next-year, held yes then no, selections 19, errors 0, asked today later next-year",
        Target = "pieces 5 on +0, ran 1 today later next-year, held yes then no, selections 19, errors 0, asked today later next-year"},
    {Name = "calendar-asked-inside-a-piece", Kind = "CalendarRead", SelectMs = 4, After = 0, Do = "ask-inside",
        Recorded = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 0, asked nothing",
        Target = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 0, asked nothing"},
    {Name = "calendar-month-raises", Kind = "CalendarRead", SelectMs = 4, After = 0, Do = "bad-month",
        Recorded = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 1",
        Target = "pieces 13 on +0, ran 1 today later next-year, held yes then no, selections 26, errors 1"},
    {Name = "calendar-open-before-the-pass", Kind = "CalendarRead", SelectMs = 4, After = 0, Do = "open-first",
        Recorded = "pieces 0 on -, ran 1 nothing, held no then no, selections 2, errors 0, player's month +2, closed today later next-year",
        Target = "pieces 0 on -, ran 1 nothing, held no then no, selections 2, errors 0, player's month +2, closed today later next-year"},
    {Name = "active-refresh-before-login", Kind = "LoginPass", Story = "ActiveBeforeLogin",
        Recorded = "refresh 0, login 1, refresh after 1", Target = "refresh 0, login 1, refresh after 1"},
    {Name = "upcoming-refresh-before-login", Kind = "LoginPass", Story = "UpcomingBeforeLogin", Calendar = true,
        Recorded = "refresh 0, login 1, refresh after 0", Target = "refresh 0, login 1, refresh after 0"},
    {Name = "upcoming-switched-on-mid-session", Kind = "LoginPass", Story = "UpcomingSwitchedOn", Calendar = true,
        Recorded = "refresh after switching on 1, again 0", Target = "refresh after switching on 1, again 0"}
}
-- RetailOnly: the Curse Surges and the soup are DataAddons/Retail events, and the POI scenarios read the world event
-- toggles, which Classic does not have; FeastTimes runs on every client
local europe = 3 -- GetCurrentRegion

-- The fixture, as C_EventScheduler.GetScheduledEvents returns it: one table per occurrence
function events.Fixture()
    local list = {}
    for i = 1, surgeCount do
        local poi = surgeOrder[(i - 1) % #surgeOrder + 1]
        local start = surgeT0 + (i - 1) * surgeLength
        local info = {areaPoiID = poi, eventID = 41 + poi - 8935, eventKey = "fixture" .. i, startTime = start, endTime = start + surgeLength + surgeJitter, duration = surgeLength}
        tinsert(list, info)
        if i == duplicatedIndex then
            tinsert(list, {areaPoiID = poi, eventID = 99, eventKey = info.eventKey, startTime = start, endTime = info.endTime, duration = surgeLength})
        end
    end
    return list
end

local function WorldEvent(id)
    return addon.Data.Events[KrowiAF.Enum.EventType.World][id]
end

local function WidgetEvent(id)
    return addon.Data.Events[KrowiAF.Enum.EventType.Widget][id]
end

local function DescribeSurge(env, scenario)
    local event = WorldEvent(scenario.Event)
    if not event then
        return "no event"
    end
    local details = addon.EventReminders.EventData.GetWorldEventDetails(event, surgeT0 + scenario.At)
    if not details or not details.EndTime then
        return "not active"
    end
    return ("ends at T0+%d, %s name"):format(details.EndTime - surgeT0, details.Name == env.PoiName(scenario.Event) and "game" or "fallback")
end

local function DescribeSurges(scenario)
    local active = {}
    for _, poi in ipairs(surgeOrder) do
        local event = WorldEvent(poi)
        if event and addon.EventReminders.EventData.GetWorldEventDetails(event, surgeT0 + scenario.At) then
            tinsert(active, tostring(poi))
        end
    end
    sort(active)
    return #active > 0 and table.concat(active, ",") or "none"
end

local function DescribeDuplicates(scenario)
    local scheduler = addon.EventReminders.EventScheduler
    if not scheduler then
        return "no scheduler"
    end
    return tostring(scheduler.CountOccurrences(scenario.Poi))
end

local function DescribeSoup(scenario)
    local event = WidgetEvent(scenario.Event)
    if not event then
        return "no event"
    end
    local details = addon.EventReminders.EventData.GetWidgetEventDetails(event, scenario.At)
    if not details or not details.EndTime then
        return "not shown"
    end
    return ("ends in %d"):format(details.EndTime - scenario.At)
end

local function DescribeFeastTimes(scenario)
    local timers = addon.EventReminders.CustomWidgetEventTimers
    if not timers.FeastTimes then
        return "no schedule"
    end
    local secondsToNext, secondsLeft = timers.FeastTimes(scenario.At, scenario.Region)
    if not secondsToNext then
        return "no schedule"
    end
    return ("next start in %d, %s"):format(secondsToNext, secondsLeft and ("active " .. secondsLeft .. " left") or "not active")
end

-- [[ The scheduler stories: Features/EventReminders/Data/EventScheduler.lua driven through a model of the game ]] --

local soonAfterLogin = 26 * surgeLength * 5 + 50 -- 26 rotations on: inside an occurrence, and the kept times short

local function NewModel()
    local scheduler = addon.EventReminders.EventScheduler
    local model = {Now = surgeT0, Data = true, Combat = false, Map = false, FireInside = false, Names = {}, Reads = 0, Requests = 0}
    model.Listed = {}
    for _, poi in ipairs(surgeOrder) do
        model.Listed[poi] = true
    end
    local function Fire()
        if model.FireInside then
            scheduler.HandleEventForTest("EVENT_SCHEDULER_UPDATE")
        end
    end
    model.Source = {
        Available = function() return true end,
        HasData = function() return model.Data end,
        GetScheduledEvents = function()
            model.Reads = model.Reads + 1
            Fire()
            local list = {}
            for poi in next, model.Listed do
                for n = 0, 28 do
                    local start = model.Now - 100 + n * surgeLength * 5
                    tinsert(list, {areaPoiID = poi, eventKey = poi .. ":" .. start, startTime = start, endTime = start + surgeLength + surgeJitter})
                end
            end
            return list
        end,
        RequestEvents = function()
            model.Requests = model.Requests + 1
            Fire()
        end,
        InCombat = function() return model.Combat end,
        MapShown = function() return model.Map end,
        Now = function() return model.Now end,
        PoiName = function(id) return model.Names[id] end,
        Report = function(message) model.Reported = message end,
    }
    return model
end

local function Calls(model)
    return model.Reads + model.Requests
end

local stories = {}

function stories.Answer(model, scheduler)
    model.Data = false
    scheduler.EnsureData()
    local login = ("login with no data: asked %d, read %d"):format(model.Requests, model.Reads)
    model.Data = true
    scheduler.HandleEventForTest("EVENT_SCHEDULER_UPDATE")
    local answered = model.Reads
    scheduler.HandleEventForTest("EVENT_SCHEDULER_UPDATE")
    return ("%s; the answer: read %d; an update not asked for: read %d"):format(login, answered, model.Reads - answered)
end

function stories.Refill(model, scheduler)
    scheduler.EnsureData()
    local login = model.Reads
    model.Now = model.Now + soonAfterLogin
    scheduler.GetOccurrence(8938, model.Now)
    local short = model.Reads
    model.Now = model.Now + 10
    scheduler.GetOccurrence(8938, model.Now)
    return ("reads %d; times short: reads %d; a lookup after: reads %d"):format(login, short, model.Reads)
end

-- The lookup that finds the times short and reads again finds the occurrence going on in what it read
function stories.RefillMidLookup(model, scheduler)
    scheduler.EnsureData()
    model.Now = model.Now + soonAfterLogin
    return scheduler.GetOccurrence(8938, model.Now) and "going on" or "not active"
end

function stories.PendingLapses(model, scheduler)
    model.Data = false
    scheduler.EnsureData()
    model.Data, model.Map = true, true
    scheduler.HandleEventForTest("EVENT_SCHEDULER_UPDATE")
    local mapOpen = model.Reads
    model.Map = false
    local before = Calls(model)
    model.Now = model.Now + 100
    scheduler.GetOccurrence(8938, model.Now)
    local pending = Calls(model) - before
    model.Now = model.Now + 201
    scheduler.GetOccurrence(8938, model.Now)
    return ("answer with the map open: read %d; while pending: calls %d; 301 s after asking: read %d"):format(mapOpen, pending, model.Reads)
end

function stories.Combat(model, scheduler)
    model.Combat = true
    scheduler.EnsureData()
    local during = Calls(model)
    model.Combat = false
    scheduler.HandleEventForTest("PLAYER_REGEN_ENABLED")
    return ("in combat: calls %d; after combat: read %d"):format(during, model.Reads)
end

-- The update fires inside the addon's read: the scheduler is left alone after it, also after a Reset
function stories.FiredInside(model, scheduler)
    model.FireInside = true
    scheduler.EnsureData()
    model.FireInside = false
    local before = Calls(model)
    model.Now = model.Now + soonAfterLogin
    scheduler.GetOccurrence(8938, model.Now)
    scheduler.Reset()
    scheduler.EnsureData()
    return ("%s; calls after %d"):format(model.Reported and "reported" or "not reported", Calls(model) - before)
end

-- One variant the game does not list, looked up every minute for six hours with the others
function stories.Unlisted(model, scheduler)
    model.Listed[8936] = nil
    scheduler.EnsureData()
    for _ = 1, 360 do
        model.Now = model.Now + 60
        scheduler.GetOccurrence(8936, model.Now)
        scheduler.GetOccurrence(8938, model.Now)
    end
    return ("reads in six hours %d"):format(model.Reads)
end

-- The login with event reminders turned off
function stories.RemindersOff(model, scheduler)
    local settings = addon.Settings
    local enabled = settings.Get("eventReminders.enabled")
    settings.Set("eventReminders.enabled", false)
    local ok, err = pcall(scheduler.EnsureData)
    settings.Set("eventReminders.enabled", enabled)
    if not ok then
        error(err, 0)
    end
    return ("calls %d"):format(Calls(model))
end

-- The game does not know the POI's name at the first lookup, and does at the next
function stories.NameArrives(model, scheduler)
    local before = scheduler.GetName(8938)
    model.Names[8938] = "Curse Surge: The Broodmother's Nest"
    local after = scheduler.GetName(8938)
    return ("before: %s; after: %s"):format(before and "game" or "none", after and "game" or "none")
end

-- The event timeline's reads (docs/work/2026-12-05-event-timeline): every kept occurrence of a day, and nothing for an
-- event the scheduler keeps no times for
function stories.ForEachOccurrence(model, scheduler)
    scheduler.EnsureData()
    local count, first = 0, nil
    local kept = scheduler.ForEachOccurrence(8938, model.Now, model.Now + 86400, function(s, e)
        count = count + 1
        first = first or ("%d..%d"):format(s - model.Now, e - model.Now)
    end)
    local other = scheduler.ForEachOccurrence(99001, model.Now, model.Now + 86400, function() end)
    return ("8938: %s, %d in a day, the first %s; an event KAF has no row for: %s"):format(kept and "kept" or "nothing kept", count,
        tostring(first), other and "kept" or "nothing kept")
end

-- The timeline asks the scheduler to keep the events KAF has no row for: one read for them, then none when it asks again
-- (a second open of the window)
function stories.KeepOthers(model, scheduler)
    model.Listed[99001] = true
    scheduler.EnsureData()
    local function Others()
        local ids = {}
        scheduler.ForEachOther(function(id) tinsert(ids, tostring(id)) end)
        return #ids > 0 and table.concat(ids, ",") or "none"
    end
    local before, reads = Others(), model.Reads
    scheduler.KeepOthers()
    local first = model.Reads - reads
    local count = 0
    scheduler.ForEachOccurrence(99001, model.Now, model.Now + 86400, function() count = count + 1 end)
    reads = model.Reads
    scheduler.KeepOthers()
    return ("before: others %s; asked: reads %d, others %s, %d in a day; asked again: reads %d"):format(before, first, Others(), count,
        model.Reads - reads)
end

-- The story runs on a model; then the game is the source again, and the fixture back in the cache for the next scenario
local function TellStory(scenario)
    local scheduler = addon.EventReminders.EventScheduler
    if not scheduler or not scheduler.UseSourceForTest then
        return "no scheduler"
    end
    local model = NewModel()
    scheduler.UseSourceForTest(model.Source)
    local ok, result = pcall(stories[scenario.Story], model, scheduler)
    scheduler.UseSourceForTest(nil)
    scheduler.LoadForTest(events.Fixture())
    if not ok then
        error(result, 0)
    end
    return result
end

local dateLineStart = 1800000000 -- 2027-01-15 08:00 UTC, as the Curse Surge fixture
local dateLineEnd = dateLineStart + 6 * 86400

-- The day and month names of the scenarios with Names, in place of the addon's own for the call: Cyrillic letters take
-- two bytes, as on a ruRU client, and none is the C library's English, so a line that holds them came through the
-- addon's names. Short: the first three characters, as %a and %b write them
local testMonths, testWeekdays = {}, {}
local testMonthNames, testWeekdayNames = {}, {}
for month = 1, 12 do
    testMonths[month] = {Name = ("М%02dесяц"):format(month), Short = ("М%02d"):format(month)}
    testMonthNames[month] = testMonths[month].Name
end
for weekday = 1, 7 do
    testWeekdays[weekday] = {Name = ("Д%dень"):format(weekday), Short = ("Д%dе"):format(weekday)}
    testWeekdayNames[weekday] = testWeekdays[weekday].Name
end

-- The date as "%A %d %B %Y" writes it in the test names, or "%a %d %b %Y" with short
local function DateInTestNames(time, short)
    local dateTable = date("*t", time)
    local key = short and "Short" or "Name"
    return ("%s %02d %s %d"):format(testWeekdays[dateTable.wday][key], dateTable.day, testMonths[dateTable.month][key], dateTable.year)
end

local function DescribePart(scenario, part)
    if scenario.Names then
        return part == DateInTestNames(dateLineStart, scenario.Short) and "start names" or part == DateInTestNames(dateLineEnd, scenario.Short) and "end names" or "other"
    end
    return part == date(scenario.Format, dateLineStart) and "start" or part == date(scenario.Format, dateLineEnd) and "end" or "other"
end

-- One description per time display line, joined with " / "
local function DescribeLine(scenario, text)
    local parts = {}
    for part in (text .. "\n"):gmatch("(.-)\n") do
        tinsert(parts, DescribePart(scenario, part))
    end
    return table.concat(parts, " / ")
end

-- "raised at <file> line <n>: <message>": an observation in the "<file>:<n>: " form would read as a failing scenario to
-- the unit-tests lint rule, which parses run-tests.lua -check output
local function DescribeError(problem)
    local file, line, message = tostring(problem):match("^(.-):(%d+): (.*)$")
    if not file then
        return "raised: " .. tostring(problem)
    end
    return ("raised at %s line %s: %s"):format(file, line, message)
end

-- The player's settings are put back before the line is judged, also when it raised
local function DescribeDateLine(scenario, observations)
    local alertSystem = addon.Gui.EventReminderAlertSystem
    local settings = addon.Settings
    local saved = {
        Format = settings.Get("eventReminders.dateTimeFormat.startTimeAndEndTime"),
        Line1 = settings.Get("eventReminders.timeDisplay.line1"),
        Line2 = settings.Get("eventReminders.timeDisplay.line2"),
        Compact = settings.Get("eventReminders.compact"),
        Names = alertSystem.LocalizeDateNames,
        MonthNames = addon.MonthNames,
        WeekdayNames = addon.WeekdayNames
    }
    settings.Set("eventReminders.dateTimeFormat.startTimeAndEndTime", scenario.Format)
    settings.Set("eventReminders.timeDisplay.line1", line1.EndTime)
    settings.Set("eventReminders.timeDisplay.line2", scenario.Line2 or line2.None)
    settings.Set("eventReminders.compact", false)
    alertSystem.LocalizeDateNames = scenario.Names
    if scenario.Names then
        addon.MonthNames, addon.WeekdayNames = testMonthNames, testWeekdayNames
    end
    local occurrence = {StartTime = dateLineStart, EndTime = dateLineEnd, Name = "Test"}
    local event = {Id = 0, Name = "Test"}
    local built, line
    if scenario.Reminder == "upcoming" then
        event.UpcomingEventDetails = occurrence
        built, line = pcall(alertSystem.GetUpcomingText, alertSystem, event)
    else
        event.EventDetails = occurrence
        built, line = pcall(alertSystem.GetRuntimeText, alertSystem, event)
    end
    settings.Set("eventReminders.dateTimeFormat.startTimeAndEndTime", saved.Format)
    settings.Set("eventReminders.timeDisplay.line1", saved.Line1)
    settings.Set("eventReminders.timeDisplay.line2", saved.Line2)
    settings.Set("eventReminders.compact", saved.Compact)
    alertSystem.LocalizeDateNames = saved.Names
    addon.MonthNames, addon.WeekdayNames = saved.MonthNames, saved.WeekdayNames
    if not built then
        tinsert(observations, scenario.Name .. " " .. DescribeError(line))
        return "error"
    end
    return DescribeLine(scenario, line)
end

-- [[ The chat reminders and the POI timers ]] --

local chatMessagesOn = {Show = true, ShowInInstances = true, ShowOnlyWhenTimeDataIsAvailable = true}
local popUpsOff = {Show = false}

-- The chat lines are counted instead of printed; the session's records keep everything but the test events'
local function DescribeChatPasses(scenario, observations)
    local alertSystem = addon.Gui.EventReminderAlertSystem
    local popUpsShown, chatShown = alertSystem.Shown.ActiveEventPopUpsShown, alertSystem.Shown.ActiveEventChatMessagesShown -- in memory
    local headers, lines, lineFirst = 0, 0, false
    local gamePrint = alertSystem.Print
    alertSystem.Print = function(first)
        if first == "    -" then
            lineFirst = lineFirst or headers == 0
            lines = lines + 1
        else
            headers = headers + 1
        end
    end
    local now = GetServerTime()
    local activeEvents = {}
    for i, endIn in ipairs(scenario.Ends) do
        activeEvents[i] = {Id = "kaftest-chat-" .. i, Name = "Test", EventDetails = {Name = "Test", EndTime = now + endIn}}
    end
    local ran, problem = pcall(function()
        for _ = 1, scenario.Passes do
            alertSystem:ShowActiveEvents(popUpsOff, chatMessagesOn, now, activeEvents)
            alertSystem:ForgetEndedReminders(now)
        end
    end)
    alertSystem.Print = gamePrint
    for _, event in ipairs(activeEvents) do
        popUpsShown[event.Id] = nil
        chatShown[event.Id] = nil
    end

    if not ran then
        tinsert(observations, scenario.Name .. " " .. DescribeError(problem))
        return "error"
    end
    return ("headers %d, lines %d"):format(headers, lines) .. (lineFirst and ", a line before its header" or "")
end

-- [[ The login passes and the refresh around them ]] --

local eventStartTriggers = {"popUps.onEventStart", "chatMessages.onEventStart", "popUps.onEventStartUpcoming", "chatMessages.onEventStartUpcoming"}
local upcomingSwitch = "eventReminders.upcomingCalendarEvents.enabled"

-- The session as before the login passes: the four reminder lists empty and neither pass run; the event-start triggers
-- chat only and the chat lines counted. Returns what Restore puts back.
local function BeforeLoginPasses(alertSystem, counter)
    local saved = {Lists = {}, Marks = {}, Triggers = {}, Print = alertSystem.Print, Switch = addon.Settings.Get(upcomingSwitch)}
    for key, list in next, alertSystem.Shown do
        local copy = {}
        for id, value in next, list do
            copy[id] = value
        end
        saved.Lists[key] = copy
        wipe(list)
    end
    for kind, ran in next, alertSystem.LoginPassRan do
        saved.Marks[kind] = ran
        alertSystem.LoginPassRan[kind] = false
    end
    for _, key in ipairs(eventStartTriggers) do
        saved.Triggers[key] = alertSystem.Triggers[key]
        alertSystem.Triggers[key] = key:find("^popUps") and popUpsOff or chatMessagesOn
    end
    alertSystem.Print = function(first)
        if first == "    -" then
            counter.Lines = counter.Lines + 1
        end
    end
    return saved
end

local function RestoreSession(alertSystem, saved)
    for key, list in next, alertSystem.Shown do
        wipe(list)
        for id, value in next, saved.Lists[key] do
            list[id] = value
        end
    end
    for kind, ran in next, saved.Marks do
        alertSystem.LoginPassRan[kind] = ran
    end
    for key, trigger in next, saved.Triggers do
        alertSystem.Triggers[key] = trigger
    end
    alertSystem.Print = saved.Print
    addon.Settings.Set(upcomingSwitch, saved.Switch)
end

local loginStories = {}

-- Each step's chat lines, as "<step> <lines>"
local function Steps(counter, steps)
    local parts = {}
    for _, step in ipairs(steps) do
        local before = counter.Lines
        step[2]()
        tinsert(parts, ("%s %d"):format(step[1], counter.Lines - before))
    end
    return table.concat(parts, ", ")
end

function loginStories.ActiveBeforeLogin(alertSystem, counter, now)
    local first = {Id = "kaftest-login-1", Name = "Test", EventDetails = {Name = "Test", EndTime = now + 600}}
    local second = {Id = "kaftest-login-2", Name = "Test", EventDetails = {Name = "Test", EndTime = now + 900}}
    return Steps(counter, {
        {"refresh", function() alertSystem:RemindOnRefresh(now, {first}, {}) end},
        {"login", function() alertSystem:ShowActiveEventsOnPlayerEnteringWorld(popUpsOff, chatMessagesOn, {first}) end},
        {"refresh after", function() alertSystem:RemindOnRefresh(now, {first, second}, {}) end}
    })
end

function loginStories.UpcomingBeforeLogin(alertSystem, counter, now, holiday)
    addon.Settings.Set(upcomingSwitch, true)
    return Steps(counter, {
        {"refresh", function() alertSystem:RemindOnRefresh(now, {}, {holiday}) end},
        {"login", function() alertSystem:ShowUpcomingCalendarEventsOnPlayerEnteringWorld(popUpsOff, chatMessagesOn, {holiday}) end},
        {"refresh after", function() alertSystem:RemindOnRefresh(now, {}, {holiday}) end}
    })
end

function loginStories.UpcomingSwitchedOn(alertSystem, counter, now, holiday)
    addon.Settings.Set(upcomingSwitch, false)
    alertSystem:ShowUpcomingCalendarEventsOnPlayerEnteringWorld(popUpsOff, chatMessagesOn, {holiday})
    addon.Settings.Set(upcomingSwitch, true)
    return Steps(counter, {
        {"refresh after switching on", function() alertSystem:RemindOnRefresh(now, {}, {holiday}) end},
        {"again", function() alertSystem:RemindOnRefresh(now, {}, {holiday}) end}
    })
end

-- In game the login passes ran long before: the story runs on the session put back to before them, and the player's
-- lists, marks, triggers and switch come back after it, also when it raised. The real active login pass starts the
-- refresh ticker, which a normal login has already started unless every login reminder is off.
local function TellLoginStory(env, scenario, observations)
    local alertSystem = addon.Gui.EventReminderAlertSystem
    local calendar = scenario.Calendar and env.Calendar
    if calendar then
        calendar.Install()
    end
    local counter = {Lines = 0}
    local saved = BeforeLoginPasses(alertSystem, counter)
    local ran, got = pcall(function()
        local holiday
        if calendar then
            calendar.Fresh()
            holiday = {Id = calendar.HolidayId, Name = "Test"}
        end
        return loginStories[scenario.Story](alertSystem, counter, GetServerTime(), holiday)
    end)
    RestoreSession(alertSystem, saved)
    if calendar then
        calendar.Remove()
    end
    if not ran then
        tinsert(observations, scenario.Name .. " " .. DescribeError(got))
        return "error"
    end
    return got
end

local poiTestId, poiTestMap = 999999, 1

-- env.SetPoi(id, mapId, secondsLeft) puts the POI on the map in the model, SetPoi(id) takes it off
local function DescribePoiSeconds(env, scenario, observations)
    env.SetPoi(poiTestId, poiTestMap, scenario.SecondsLeft)
    local now = GetServerTime()
    local event = {Id = poiTestId, MapId = poiTestMap, Name = "Test"}
    local ran, details = pcall(addon.EventReminders.EventData.GetWorldEventDetails, event, now)
    env.SetPoi(poiTestId)
    if not ran then
        tinsert(observations, scenario.Name .. " " .. DescribeError(details))
        return "error"
    end
    if not details then
        return "not active"
    end
    if not details.EndTime then
        return "no time data"
    end
    local left = details.EndTime - now
    if left < 0 then
        return ("ended %d s ago"):format(-left)
    end
    return ("ends in %d"):format(left)
end

-- env.Calendar: the headless runner's model of Blizzard's calendar (.claude/tools/headless/run-tests.lua, ModelCalendar)
local function TellCalendarStory(env, scenario, observations)
    local calendar = env.Calendar
    calendar.Install()
    local ran, got = pcall(function()
        calendar.Fresh()
        local holidayId = calendar.HolidayId
        if scenario.Story == "not-loaded" then
            calendar.SetLoaded(false)
        else
            calendar.Secret = true
            addon.EventData.GetNextEventOccurance(holidayId)
            calendar.Show()
            calendar.Page(2)
            calendar.Secret = false
            addon.EventData.ClearCalendarEventsCacheDeferral()
            if scenario.Story == "closed-after-restriction" then
                addon.EventData.GetNextEventOccurance(holidayId)
                calendar.Hide()
            end
        end
        local occurrence = addon.EventData.GetNextEventOccurance(holidayId)
        return ("month %+d, holiday %s"):format(calendar.MonthOffset(), occurrence and "found" or "not found")
    end)
    calendar.Remove()
    if not ran then
        tinsert(observations, scenario.Name .. " " .. DescribeError(got))
        return "error"
    end
    return got
end

-- The holidays found now; the ask reads the calendar when it is not read yet
local function FoundHolidays(calendar)
    local eventData = addon.EventData
    local found = {}
    if eventData.GetNextEventOccurance(calendar.HolidayId) then
        tinsert(found, "today")
    end
    if eventData.GetNextEventOccurance(calendar.LaterHolidayId) then
        tinsert(found, "later")
    end
    if eventData.GetNextEventOccurance(calendar.NextYearHolidayId) then
        tinsert(found, "next-year")
    end
    return #found > 0 and table.concat(found, " ") or "nothing"
end

local function TellCalendarRead(env, scenario, observations)
    local calendar = env.Calendar
    calendar.Install()
    local ran, got = pcall(function()
        calendar.Fresh()
        calendar.SelectMs = scenario.SelectMs
        local pieces, passes, found, months, extra = 0, 0, nil, {}, ""
        local function OpenCalendar()
            calendar.Show()
            calendar.Page(2)
        end
        local function Act()
            if scenario.Do == "open" then
                OpenCalendar()
            elseif scenario.Do == "hide" then
                calendar.LaterSecret = true
            elseif scenario.Do == "ask" then
                extra = ", asked " .. FoundHolidays(calendar)
            elseif scenario.Do == "ask-inside" then
                calendar.OnSelect = function()
                    calendar.OnSelect = nil
                    extra = ", asked " .. FoundHolidays(calendar)
                end
            elseif scenario.Do == "bad-month" then
                calendar.BadMonth = 1
            end
        end
        if scenario.Do == "open-first" then
            OpenCalendar()
        end
        addon.EventData.ContinueOnCalendarRead(function()
            passes = passes + 1
            found = FoundHolidays(calendar)
        end)
        local wasHeld = calendar.IsHeld
        if scenario.After == 0 then
            Act()
        end
        for _ = 1, 50 do
            local selections = calendar.Selections
            if not calendar.RunTimers() then
                break
            end
            if calendar.Selections > selections then
                pieces = pieces + 1
                months[("%+d"):format(calendar.MonthOffset())] = true
                if pieces == scenario.After then
                    Act()
                end
            end
        end
        local stoodOn = {}
        for month in next, months do
            tinsert(stoodOn, month)
        end
        table.sort(stoodOn)
        local selections = calendar.Selections
        if scenario.Do == "open" or scenario.Do == "open-first" then
            extra = (", player's month %+d"):format(calendar.MonthOffset())
            calendar.Hide()
            extra = extra .. ", closed " .. FoundHolidays(calendar)
        end
        return ("pieces %d on %s, ran %d %s, held %s then %s, selections %d, errors %d%s"):format(pieces,
            #stoodOn > 0 and table.concat(stoodOn, " ") or "-", passes, tostring(found), wasHeld and "yes" or "no",
            calendar.IsHeld and "yes" or "no", selections, calendar.Handled, extra)
    end)
    calendar.Remove()
    if not ran then
        tinsert(observations, scenario.Name .. " " .. DescribeError(got))
        return "error"
    end
    return got
end

-- env: IsRetail() -> bool; Region() -> GetCurrentRegion(); PoiName(id) -> the game's name for an area POI; SetPoi and
-- Calendar, the headless runner's only
-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario, observations)
    local got, blocked
    if scenario.Kind == "Surge" then
        got = DescribeSurge(env, scenario)
    elseif scenario.Kind == "Surges" then
        got = DescribeSurges(scenario)
    elseif scenario.Kind == "Duplicates" then
        got = DescribeDuplicates(scenario)
    elseif scenario.Kind == "Soup" then
        if env.Region() ~= europe then
            blocked = "the soup scenarios read the player's region, Europe; the other regions are the feast-times scenarios"
        else
            got = DescribeSoup(scenario)
        end
    elseif scenario.Kind == "FeastTimes" then
        got = DescribeFeastTimes(scenario)
    elseif scenario.Kind == "Scheduler" then
        got = TellStory(scenario)
    elseif scenario.Kind == "DateLine" then
        got = DescribeDateLine(scenario, observations)
    elseif scenario.Kind == "ChatPasses" then
        got = DescribeChatPasses(scenario, observations)
    elseif scenario.Kind == "PoiSeconds" then
        if not env.SetPoi then
            blocked = "needs a model of C_AreaPoiInfo, which the game's own cannot be swapped for; the headless run has one"
        else
            got = DescribePoiSeconds(env, scenario, observations)
        end
    elseif scenario.Kind == "CalendarMonth" or scenario.Kind == "CalendarRead" then
        if not env.Calendar then
            blocked = "needs a model of Blizzard's calendar: test code never opens it, and the game's C_Calendar cannot be swapped for a model; the headless run has one"
        else
            got = (scenario.Kind == "CalendarMonth" and TellCalendarStory or TellCalendarRead)(env, scenario, observations)
        end
    elseif scenario.Kind == "LoginPass" then
        if scenario.Calendar and not env.Calendar then
            blocked = "needs a holiday from a model of Blizzard's calendar, which the game's C_Calendar cannot be swapped for; the headless run has one"
        else
            got = TellLoginStory(env, scenario, observations)
        end
    else
        blocked = "unknown kind " .. tostring(scenario.Kind)
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("events/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, tail)
    }
end

-- The toggles the scenarios read, on for the run whatever the player chose, and put back after it. A client has a
-- type's toggles only when it has events of that type: Classic has neither world nor widget event toggles.
local function ForceToggles()
    local settings = addon.Settings
    local saved = {Enabled = settings.Get("eventReminders.enabled"), World = {}, Widget = {}}
    settings.Set("eventReminders.enabled", true)
    if addon.Util.IsMainline then
        for _, poi in ipairs(surgeOrder) do
            saved.World[poi] = settings.GetEntry("eventReminders.worldEvents", poi)
            settings.SetEntry("eventReminders.worldEvents", poi, true)
        end
        for _, id in ipairs({4731}) do
            saved.Widget[id] = settings.GetEntry("eventReminders.widgetEvents", id)
            settings.SetEntry("eventReminders.widgetEvents", id, true)
        end
    end
    return saved
end

-- The player's toggles back, and the events' details read again at the real time, which the scenarios' times replaced
local function RestoreToggles(saved)
    local settings = addon.Settings
    settings.Set("eventReminders.enabled", saved.Enabled)
    for poi, value in next, saved.World do
        settings.SetEntry("eventReminders.worldEvents", poi, value)
        local event = WorldEvent(poi)
        if event then
            addon.EventReminders.EventData.GetWorldEventDetails(event)
        end
    end
    for id, value in next, saved.Widget do
        settings.SetEntry("eventReminders.widgetEvents", id, value)
        local event = WidgetEvent(id)
        if event then
            addon.EventReminders.EventData.GetWidgetEventDetails(event)
        end
    end
end

-- The fixture goes into the scheduler cache for the run; Restore() puts the real data back after it
function events.Run(env, observations)
    -- Every scenario reads the feature's own code, which must stay idle while Event reminders did not start this session
    -- (Features.lua): the matrix's off steps then prove nothing of it runs (docs/work/2026-11-12-event-reminders)
    if not addon.Features.IsStarted("EventReminders") then
        local results = {}
        local isRetail = env.IsRetail()
        for _, scenario in ipairs(events.Scenarios) do
            if isRetail or not scenario.RetailOnly then
                tinsert(results, {Name = scenario.Name, Status = "SKIP",
                    Line = ("events/%s: SKIP recorded=[%s] event reminders are off this session"):format(scenario.Name, scenario.Recorded)})
            end
        end
        return results
    end
    local scheduler = addon.EventReminders.EventScheduler
    local saved = ForceToggles()
    if scheduler then
        scheduler.LoadForTest(events.Fixture())
    end
    local results = {}
    local isRetail = env.IsRetail()
    local ok, err = pcall(function()
        for _, scenario in ipairs(events.Scenarios) do
            if isRetail or not scenario.RetailOnly then
                tinsert(results, RunScenario(env, scenario, observations))
            end
        end
    end)
    if scheduler then
        env.Restore()
    end
    RestoreToggles(saved)
    if not ok then
        error(err, 0)
    end
    if not scheduler then
        tinsert(observations, "no scheduler cache (Features/EventReminders/Data/EventScheduler.lua) on this build")
    end
    return results
end

-- [[ Environment: the game's own scheduler, POI names and region; the headless runner provides a model of them ]] --

local gameEnv = {}
events.GameEnv = gameEnv

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

function gameEnv.Region()
    return GetCurrentRegion()
end

function gameEnv.PoiName(id)
    local poi = C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo(nil, id)
    return poi and poi.name
end

function gameEnv.Restore()
    local scheduler = addon.EventReminders.EventScheduler
    scheduler.Reset()
    scheduler.EnsureData()
end

-- What is going on now, from the real data: the Curse Surge and its end, and the soup; standing in the Azure Span, the
-- widget's own reading next to the schedule's, which checks the region offsets (Features/EventReminders/Data/CustomWidgetEventTimers.lua)
local function ObserveLive(observations)
    local now = GetServerTime()
    local surge
    for _, poi in ipairs(surgeOrder) do
        local event = WorldEvent(poi)
        local details = event and addon.EventReminders.EventData.GetWorldEventDetails(event)
        if details and details.EndTime then
            surge = ("%s (%d) until %s"):format(tostring(details.Name), poi, date("%H:%M:%S", details.EndTime))
        end
    end
    tinsert(observations, "Curse Surge now: " .. (surge or "none known"))
    local timers = addon.EventReminders.CustomWidgetEventTimers
    if timers.FeastTimes then
        local secondsToNext, secondsLeft = timers.FeastTimes(now, GetCurrentRegion())
        tinsert(observations, ("soup by the schedule: next start in %s s, %s"):format(tostring(secondsToNext), secondsLeft and ("active, " .. secondsLeft .. " s left") or "not active"))
    end
    for _, widgetId in ipairs({4729, 4731}) do
        local info = C_UIWidgetManager.GetTextWithStateWidgetVisualizationInfo(widgetId)
        tinsert(observations, ("soup widget %d: %s"):format(widgetId, info and ("%q"):format(tostring(info.text)) or "not here (only in the Azure Span)"))
    end
end

addon.Tests.Ready.events = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Suites.events = function()
    local observations = {}
    local results = events.Run(gameEnv, observations)
    if addon.Util.IsMainline then
        ObserveLive(observations)
    end
    return results, observations
end