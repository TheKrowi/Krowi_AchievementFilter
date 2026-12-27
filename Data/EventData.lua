local _, addon = ...
addon.EventData = {}
local eventData = addon.EventData

-- The calendar's holidays, cached for the obtainable state (Data/TemporaryObtainable.lua) and for Event reminders, which
-- reads it for its upcoming and active holidays (Features/EventReminders/Data/EventData.lua). The core's whether the
-- feature is on or off (docs/work/2026-11-12-event-reminders).

local utcOffsetSeconds
-- Read on the realm's clock, so the calendar's and the obtainability dates' times are true UTC seconds even on a PC whose
-- clock is set wrong, and compare with GetServerTime() (docs/work/2026-10-28-active-events-chat-repeat)
function KrowiAF_GetUtcOffsetSeconds()
    local now = GetServerTime()
    local utcNow = date("!*t", now)
    local locNow = date("*t", now)
    local utcServerTimeLocal = date("!*t", C_DateAndTime.GetServerTimeLocal())
    local serverUtcOffsetDays = utcServerTimeLocal.yday - utcNow.yday
    local serverUtcOffsetHours = utcServerTimeLocal.hour - utcNow.hour
    local userUtcOffsetDays = locNow.yday - utcNow.yday
    local userUtcOffsetHours = locNow.hour - utcNow.hour
    local utcOffsethours = (serverUtcOffsetDays * 24 + serverUtcOffsetHours) - (userUtcOffsetDays * 24 + userUtcOffsetHours)
    utcOffsetSeconds = utcOffsethours * 3600
    KrowiAF_GetUtcOffsetSeconds = function() -- Overwrite the current function to not have an if statement
        return utcOffsetSeconds
    end
    return utcOffsetSeconds
end

-- The calendar is read a month at a time, from today's day to the end of the twelfth month after it. Each selection of a
-- month makes Blizzard's hidden calendar redraw, so the whole read is a long frame; the login load and Event reminders'
-- login pass read it in pieces over frames (docs/work/2026-12-27-data-load). The selected month is shared with Blizzard's
-- calendar and other addons: every piece ends on today's month
local numMonths = 13
local calendarEventsCache, calendarEventsCacheDeferred
local waitingForCalendarEventsCache = {} -- ContinueOnCalendarEventsCacheBuilt's functions, until a build succeeds
local reading -- a read going on: Today, the number of the next Month (0 is today's) and the Events so far
local inPiece -- another addon's code run by a selection can ask for a holiday
local function CacheDayEvent(monthDay, index)
    local event = C_Calendar.GetDayEvent(0, monthDay, index)
    if not event then
        return
    end

    -- GetDayEvent is SecretInChatMessagingLockdown: every field turns secret on communication restricted
    -- maps and under encounter, Mythic+ or PvP match restrictions, which tainted code cannot compare
    if canaccessvalue and not canaccessvalue(event.calendarType) then
        calendarEventsCacheDeferred = true
        return
    end

    if not event.eventID or event.calendarType ~= "HOLIDAY" then
        return
    end

    if reading.Events[event.eventID] then
        return
    end

    local startTime = addon.GetSecondsSince(event.startTime) - KrowiAF_GetUtcOffsetSeconds()
    local endTime = addon.GetSecondsSince(event.endTime) - KrowiAF_GetUtcOffsetSeconds()
    reading.Events[event.eventID] = {
        StartTime = startTime,
        EndTime = endTime,
        Name = event.title
    }
end

local function CacheDayEvents(monthDay)
    local numDayEvents = C_Calendar.GetNumDayEvents(0, monthDay)
    for index = 1, numDayEvents do
        CacheDayEvent(monthDay, index)
        if calendarEventsCacheDeferred then
            return
        end
    end
end

local function CacheMonthEvents(startDay)
    startDay = startDay or 1
    for monthDay = startDay, 31 do
        CacheDayEvents(monthDay)
        if calendarEventsCacheDeferred then
            return
        end
    end
end

local function ReadNextMonth()
    local today = reading.Today
    local month = today.month - 1 + reading.Month
    C_Calendar.SetAbsMonth(month % 12 + 1, today.year + floor(month / 12))
    CacheMonthEvents(reading.Month == 0 and today.monthDay or 1)
end

local function SelectTodaysMonth()
    C_Calendar.SetAbsMonth(reading.Today.month, reading.Today.year)
end

-- Blizzard's calendar shows whichever month C_Calendar has selected (CalendarFrame_Update reads GetMonthInfo), and a piece
-- ends on today's month, so a read waits while the player has the calendar open, as the event reminders do; the cache
-- stays nil and the next ask after the calendar closes builds it (docs/work/2026-12-05-calendar-month-jump)
local function IsCalendarOpen()
    return CalendarFrame and CalendarFrame:IsShown() or false
end

function eventData.CanReadCalendar()
    return not calendarEventsCache and not calendarEventsCacheDeferred and not inPiece and not IsCalendarOpen()
end

local function FinishRead()
    calendarEventsCache, reading = reading.Events, nil
    if #waitingForCalendarEventsCache > 0 then
        local waiting = waitingForCalendarEventsCache
        waitingForCalendarEventsCache = {}
        for i = 1, #waiting do
            xpcall(waiting[i], CallErrorHandler)
        end
    end
end

-- Reads at least one month, and as many as fit in maxDuration with the way back to today's month; every month left
-- without it. A month that raises costs only itself. A read the player's calendar or secret values stop is dropped
local function ReadMonths(maxDuration)
    if not eventData.CanReadCalendar() then
        if not inPiece then
            reading = nil
        end
        return
    end

    reading = reading or { Today = C_DateAndTime.GetCurrentCalendarTime(), Month = 0, Events = {} }
    inPiece = true
    local start = debugprofilestop()
    local now = start
    repeat
        local monthStart = now
        xpcall(ReadNextMonth, CallErrorHandler)
        reading.Month = reading.Month + 1
        now = debugprofilestop()
        local isFull = maxDuration and now - start + 2 * (now - monthStart) > maxDuration
    until calendarEventsCacheDeferred or reading.Month >= numMonths or isFull
    xpcall(SelectTodaysMonth, CallErrorHandler)
    inPiece = nil

    if calendarEventsCacheDeferred then
        reading = nil
        addon.Diagnostics.Debug("Calendar events cache deferred, C_Calendar.GetDayEvent returned secret values")
    elseif reading.Month >= numMonths then
        FinishRead()
    end
end

function eventData.BuildCalendarEventsCache()
    ReadMonths()
end

local function ReadPiece()
    ReadMonths(addon.GetFrameBudget())
end

-- The read as tasks of the login load, one for each month: a piece with more months leaves the later ones nothing to do
function eventData.AddReadTasks(tasks)
    for _ = 1, numMonths do
        tinsert(tasks, { ReadPiece, OwnSlice = eventData.CanReadCalendar })
    end
end

local waitingForRead = {}
local function ReadOverFrames()
    if eventData.CanReadCalendar() and xpcall(ReadPiece, CallErrorHandler) then
        C_Timer.After(0, ReadOverFrames)
        return
    end
    reading = nil -- stopped by the calendar opening: a later ask starts over, on its own day
    addon.HoldLoad(false)
    local waiting = waitingForRead
    waitingForRead = {}
    for i = 1, #waiting do
        xpcall(waiting[i], CallErrorHandler)
    end
end

-- Runs func once the calendar needs no reading or cannot be read: at once, else after a read in pieces, however it ends.
-- The first piece comes a frame later, since the load may have worked in this one already
function eventData.ContinueOnCalendarRead(func)
    if not eventData.CanReadCalendar() then
        xpcall(func, CallErrorHandler)
        return
    end
    tinsert(waitingForRead, func)
    if #waitingForRead == 1 then
        addon.HoldLoad(true)
        C_Timer.After(0, ReadOverFrames)
    end
end
function eventData.ClearCalendarEventsCacheDeferral()
    calendarEventsCacheDeferred = nil
end

function eventData.IsCalendarEventsCacheBuilt()
    return calendarEventsCache ~= nil
end

-- In the style of addon.LoadState (Blizzard's EventUtil): runs func at once when the cache is built, else once at the
-- next build that succeeds, after Blizzard's calendar closes or after leaving a restricted map. Each waiting function
-- runs protected, so one that errors costs only itself
function eventData.ContinueOnCalendarEventsCacheBuilt(func)
    if calendarEventsCache then
        xpcall(func, CallErrorHandler)
        return
    end
    tinsert(waitingForCalendarEventsCache, func)
end

function eventData.GetNextEventOccurance(eventId)
    eventId = tonumber(eventId)

    if not calendarEventsCache then
        eventData.BuildCalendarEventsCache()
    end

    return calendarEventsCache and calendarEventsCache[eventId]
end