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

local calendarEventsCache, calendarEventsCacheDeferred
local waitingForCalendarEventsCache = {} -- ContinueOnCalendarEventsCacheBuilt's functions, until a build succeeds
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

    if calendarEventsCache[event.eventID] then
        return
    end

    local startTime = addon.GetSecondsSince(event.startTime) - KrowiAF_GetUtcOffsetSeconds()
    local endTime = addon.GetSecondsSince(event.endTime) - KrowiAF_GetUtcOffsetSeconds()
    calendarEventsCache[event.eventID] = {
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

function eventData.BuildCalendarEventsCache()
    if calendarEventsCacheDeferred then
        return
    end

    -- Blizzard's calendar shows whichever month C_Calendar has selected (CalendarFrame_Update reads GetMonthInfo), and the
    -- walk below ends on today's month, so it waits while the player has the calendar open, as the event reminders do;
    -- the cache stays nil and the next read after the calendar closes builds it (docs/work/2026-12-05-calendar-month-jump)
    if CalendarFrame and CalendarFrame:IsShown() then
        return
    end

    calendarEventsCache = {}

    local currentDate = C_DateAndTime.GetCurrentCalendarTime()
    C_Calendar.SetAbsMonth(currentDate.month, currentDate.year)

    local startDay = currentDate.monthDay
    for _ = 1, 13 do
        CacheMonthEvents(startDay)
        if calendarEventsCacheDeferred then
            break
        end
        C_Calendar.SetMonth(1)
        startDay = nil
    end

    C_Calendar.SetAbsMonth(currentDate.month, currentDate.year)

    if calendarEventsCacheDeferred then
        calendarEventsCache = nil
        addon.Diagnostics.Debug("Calendar events cache deferred, C_Calendar.GetDayEvent returned secret values")
        return
    end

    if #waitingForCalendarEventsCache > 0 then
        local waiting = waitingForCalendarEventsCache
        waitingForCalendarEventsCache = {}
        for i = 1, #waiting do
            xpcall(waiting[i], CallErrorHandler)
        end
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