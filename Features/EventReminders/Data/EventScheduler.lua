local _, addon = ...
addon.EventReminders.EventScheduler = {}
local eventScheduler = addon.EventReminders.EventScheduler

-- The times of the World events whose source is Blizzard's event scheduler (KrowiAF.Enum.EventSource.Scheduler), read
-- from C_EventScheduler (docs/work/2026-10-21-event-scheduler). One GetScheduledEvents read returns about three days of
-- occurrences, a few hundred, each a new table, so it is read once after login and again only when the times kept here
-- run low; a refresh looks the times up here and allocates nothing (Tests/Memory.lua).
-- Reading the scheduler never fired EVENT_SCHEDULER_UPDATE inside the addon's own call (Tests/Scheduler.lua, Retail
-- 12.1.5, 2026-10-21), which would run Blizzard's always-listening reminder manager tainted; still, nothing is read or
-- asked for in combat or while the world map, whose Events tab listens to the same event, is shown.

local lowWater = 6 * 3600 -- ask for more when a watched event has less than this left in its kept times
local requestEvery = 300 -- at most one request for more in this many seconds

-- What the cache reads from the game. The events suite swaps in a model of it (Tests/Events.lua, UseSourceForTest), so
-- the read logic runs the same steps in game and headlessly; these functions are made once, at load.
local game = {
    Available = function() return C_EventScheduler ~= nil end,
    HasData = function() return C_EventScheduler.HasData() end,
    GetScheduledEvents = function() return C_EventScheduler.GetScheduledEvents() end,
    RequestEvents = function() C_EventScheduler.RequestEvents() end,
    InCombat = function() return InCombatLockdown() end,
    MapShown = function() return WorldMapFrame and WorldMapFrame:IsShown() end,
    Now = function() return GetServerTime() end,
    PoiName = function(areaPoiId)
        local poi = C_AreaPoiInfo.GetAreaPOIInfo(nil, areaPoiId)
        return poi and poi.name
    end,
    Report = function(message) addon.Diagnostics.Debug(message, true) end,
}
local source = game

local watched -- [areaPoiID] = true for each scheduler event, gathered once the data load has made them
local starts, ends, cursors, names = {}, {}, {}, {} -- [areaPoiID]: occurrences sorted by start, the first one not ended yet at the last lookup, the game's name
local seenKeys = {} -- eventKey = true: the game lists some occurrences twice under one key
local claimed = {} -- [areaPoiID] = {[start] = true}: the occurrences whose rewards the player claimed, as the last read said (IsClaimed)
local unlisted = {} -- [areaPoiID] = true when the last read left it short: the game does not list it that far, so its lookups ask for nothing
local pendingSince -- when the addon asked for data; its answer is read on EVENT_SCHEDULER_UPDATE until requestEvery has passed
local lastAttempt
local inSchedulerCall -- an addon call into C_EventScheduler is running
local stopped -- EVENT_SCHEDULER_UPDATE fired inside such a call, so the scheduler is left alone for the session
local testing -- the events suite has its fixture in the cache; nothing refills it until Reset
local others = {} -- [areaPoiID] = {Starts, Ends}: the scheduled events KAF has no row for, kept only once the event timeline asked (KeepOthers)
local keepOthers

-- The frame that hears the scheduler's update and the end of combat, made the first time it is needed, so loading the
-- file makes nothing (docs/work/2026-11-12-event-reminders)
local listener, OnEvent
local function Listener()
    if not listener then
        listener = CreateFrame("Frame")
        listener:SetScript("OnEvent", OnEvent)
    end
    return listener
end

local function Watched()
    if watched then
        return watched
    end
    if not addon.LoadState.AreSpecialCategoriesLoaded() then
        return
    end
    watched = {}
    for id, event in next, addon.Data.Events[KrowiAF.Enum.EventType.World] do
        if event.Source == KrowiAF.Enum.EventSource.Scheduler then
            watched[id] = true
            starts[id], ends[id], cursors[id], claimed[id] = {}, {}, 1, {}
        end
    end
    return watched
end

-- Keeps the occurrences sorted by start: they arrive nearly sorted, so this moves almost nothing
local function Insert(s, e, startTime, endTime)
    local i = #s + 1
    while i > 1 and s[i - 1] > startTime do
        s[i], e[i] = s[i - 1], e[i - 1]
        i = i - 1
    end
    s[i], e[i] = startTime, endTime
end

-- Replaces the kept times with those of scheduledEvents, in the shape of C_EventScheduler.GetScheduledEvents; returns
-- how many occurrences it kept
function eventScheduler.Fill(scheduledEvents)
    local watching = Watched()
    if not watching then
        return 0
    end
    wipe(seenKeys)
    for areaPoiId in next, watching do
        wipe(starts[areaPoiId])
        wipe(ends[areaPoiId])
        wipe(claimed[areaPoiId])
        cursors[areaPoiId] = 1
    end
    for _, other in next, others do
        wipe(other.Starts)
        wipe(other.Ends)
    end
    local kept = 0
    for _, info in ipairs(scheduledEvents) do
        local areaPoiId = info.areaPoiID
        if not seenKeys[info.eventKey] then
            if watching[areaPoiId] then
                seenKeys[info.eventKey] = true
                Insert(starts[areaPoiId], ends[areaPoiId], info.startTime, info.endTime)
                if info.rewardsClaimed then -- set once the player defeated the surge's boss (docs/work/2026-12-06-curse-surge-early-end)
                    claimed[areaPoiId][info.startTime] = true
                end
                kept = kept + 1
            elseif keepOthers then
                seenKeys[info.eventKey] = true
                local other = others[areaPoiId]
                if not other then
                    other = {Starts = {}, Ends = {}}
                    others[areaPoiId] = other
                end
                Insert(other.Starts, other.Ends, info.startTime, info.endTime)
            end
        end
    end
    return kept
end

local function CanAsk()
    return source.Available() and not stopped and not testing and not source.InCombat() and not source.MapShown()
end

local function WaitForCombat()
    Listener():RegisterEvent("PLAYER_REGEN_ENABLED")
end

local function IsShort(areaPoiId, now)
    local last = starts[areaPoiId][#starts[areaPoiId]]
    return not last or last < now + lowWater
end

local function IsPending(now)
    return pendingSince and now - pendingSince < requestEvery
end

-- Every call into C_EventScheduler goes through here, so an EVENT_SCHEDULER_UPDATE fired inside it is seen (OnEvent). A
-- call that raises reads as no data; it is Blizzard's API failing, not the addon's bug, so it prints in debug mode only,
-- a line per failed call, which is a few per attempt at most (requestEvery; docs/work/2026-12-06-error-isolation)
local function CallScheduler(func)
    inSchedulerCall = true
    local ok, result = pcall(func)
    inSchedulerCall = nil
    if not ok then
        addon.Diagnostics.Debug("Event scheduler: a call raised, read as no data: " .. tostring(result))
        return nil
    end
    return result
end

local function Read(now)
    local scheduled = CallScheduler(source.GetScheduledEvents)
    if not scheduled then
        return false
    end
    eventScheduler.Fill(scheduled)
    for areaPoiId in next, watched do
        unlisted[areaPoiId] = IsShort(areaPoiId, now) or nil
    end
    return true
end

-- Reads what the scheduler has, or asks it for data when it has none; at most once in requestEvery seconds
local function Refill(now)
    if not CanAsk() or (lastAttempt and now - lastAttempt < requestEvery) then
        return
    end
    lastAttempt = now
    if CallScheduler(source.HasData) and Read(now) then
        return
    end
    pendingSince = now
    CallScheduler(source.RequestEvents)
end

-- Whether a reminder can show a watched event: event reminders on and at least one of their toggles on
local function IsWanted()
    if not addon.Settings.Get("eventReminders.enabled") then
        return false
    end
    for areaPoiId in next, watched do
        if addon.Settings.GetEntry("eventReminders.worldEvents", areaPoiId) then
            return true
        end
    end
    return false
end

-- At login, after combat and when a lookup finds the kept times running low
function eventScheduler.EnsureData()
    local watching = Watched()
    if not watching or not next(watching) or not source.Available() or stopped or not IsWanted() then
        return
    end
    Listener():RegisterEvent("EVENT_SCHEDULER_UPDATE")
    if source.InCombat() then
        WaitForCombat()
        return
    end
    Refill(source.Now()) -- with the world map open it does nothing; the next lookup that finds the times short asks again
end

-- Only the answer to a request of the addon's own is read; any other update returns at once and allocates nothing
function eventScheduler.OnSchedulerUpdate()
    local now = source.Now()
    if not IsPending(now) then
        return
    end
    if source.InCombat() then
        WaitForCombat()
        return
    end
    if not CanAsk() then
        return -- stays pending until requestEvery has passed; after that a lookup asks again
    end
    pendingSince = nil
    Read(now)
end

OnEvent = function(_, event) -- the local declared with Listener above
    if event == "EVENT_SCHEDULER_UPDATE" then
        if inSchedulerCall then
            -- Fired inside the addon's own call: Blizzard's reminder manager, which handles it too, ran on the addon's
            -- stack. Never seen (Tests/Scheduler.lua), so the scheduler is left alone for the rest of the session.
            stopped = true
            source.Report("Event scheduler: EVENT_SCHEDULER_UPDATE fired inside the addon's own call; the scheduler is not read again this session")
            return
        end
        eventScheduler.OnSchedulerUpdate()
    elseif event == "PLAYER_REGEN_ENABLED" then
        listener:UnregisterEvent("PLAYER_REGEN_ENABLED")
        if IsPending(source.Now()) then
            eventScheduler.OnSchedulerUpdate()
        else
            eventScheduler.EnsureData()
        end
    end
end

-- The occurrence of the event going on at now: its start and end, or nothing. The cursor moves forward with time and
-- starts again from the first occurrence when now is before it (a test, the clock set back).
function eventScheduler.GetOccurrence(areaPoiId, now)
    local s, e = starts[areaPoiId], ends[areaPoiId]
    if not s then
        if watched then
            return -- not a scheduler event
        end
        eventScheduler.EnsureData() -- the data load had not finished when the login asked
        s, e = starts[areaPoiId], ends[areaPoiId]
        if not s then
            return
        end
    end
    -- Before the walk: a read refills these same tables and puts the cursor back at the first occurrence
    if not unlisted[areaPoiId] and IsShort(areaPoiId, now) and not IsPending(now) then
        Refill(now)
    end
    local i = cursors[areaPoiId]
    if i > 1 and e[i - 1] and e[i - 1] > now then
        i = 1
    end
    while e[i] and e[i] <= now do
        i = i + 1
    end
    cursors[areaPoiId] = i
    if s[i] and s[i] <= now then
        return s[i], e[i]
    end
end

-- The game's name for the event's area POI, read until the game knows it; also the label of its option toggle
function eventScheduler.GetName(areaPoiId)
    local name = names[areaPoiId]
    if not name then
        name = source.PoiName(areaPoiId)
        names[areaPoiId] = name
    end
    return name
end

-- Every kept occurrence of the event that overlaps from to to, in order, as callback(start, end); false when nothing is
-- kept for it yet. For the event timeline (Features/EventReminders/Timeline/Timeline.lua); it reads only what the
-- reminders already asked the scheduler for.
function eventScheduler.ForEachOccurrence(areaPoiId, from, to, callback)
    local s, e = starts[areaPoiId], ends[areaPoiId]
    if not s and others[areaPoiId] then
        s, e = others[areaPoiId].Starts, others[areaPoiId].Ends
    end
    if not s or not s[1] then
        return false
    end
    for i = 1, #s do
        if s[i] >= to then
            break
        end
        if e[i] > from then
            callback(s[i], e[i])
        end
    end
    return true
end

-- Whether the player claimed the rewards of the event's occurrence that starts at start, as the scheduler's last read
-- said; the event timeline counts such a surge as over (docs/work/2026-12-06-curse-surge-early-end)
function eventScheduler.IsClaimed(areaPoiId, start)
    local byStart = claimed[areaPoiId]
    return byStart ~= nil and byStart[start] == true
end

-- Whether any scheduled event KAF has no row for has times kept
local function AnyOtherKept()
    for _, other in next, others do
        if other.Starts[1] then
            return true
        end
    end
    return false
end

-- For the event timeline: from now on a read keeps the scheduled events KAF has no row for as well; while none is kept
-- yet, one read is asked for now, under the reminders' own guards (no combat, no world map)
function eventScheduler.KeepOthers()
    keepOthers = true
    if not Watched() or not source.Available() or stopped then
        return
    end
    Listener():RegisterEvent("EVENT_SCHEDULER_UPDATE")
    if not AnyOtherKept() then
        lastAttempt = nil -- the reminders' last read kept none of them
    end
    if not source.InCombat() then
        Refill(source.Now())
    end
end

-- Each kept scheduled event KAF has no row for, as callback(areaPoiID)
function eventScheduler.ForEachOther(callback)
    for areaPoiId, other in next, others do
        if other.Starts[1] then
            callback(areaPoiId)
        end
    end
end

function eventScheduler.CountOccurrences(areaPoiId)
    return starts[areaPoiId] and #starts[areaPoiId] or 0
end

-- [[ For the suites ]] --

-- The events suite (Tests/Events.lua): a fixture in place of the scheduler's data, and the way back to the real one
function eventScheduler.LoadForTest(scheduledEvents)
    testing = true
    return eventScheduler.Fill(scheduledEvents)
end

-- Keeps stopped: a session that saw the scheduler fire inside the addon's call does not read it again
function eventScheduler.Reset()
    wipe(seenKeys)
    for areaPoiId in next, watched or {} do
        wipe(starts[areaPoiId])
        wipe(ends[areaPoiId])
        wipe(claimed[areaPoiId])
        cursors[areaPoiId] = 1
    end
    for _, other in next, others do
        wipe(other.Starts)
        wipe(other.Ends)
    end
    wipe(unlisted)
    pendingSince, lastAttempt, testing = nil, nil, nil
    if listener then
        listener:UnregisterEvent("PLAYER_REGEN_ENABLED")
    end
end

-- The events suite's scheduler stories: a model of the game in place of the game, nil for the game again. Either way the
-- cache starts empty and unasked; the game's stopped, and whether the event timeline asked to keep the other events,
-- are kept aside while a model runs.
local gameStopped, gameKeepOthers
function eventScheduler.UseSourceForTest(model)
    if source == game then
        gameStopped, gameKeepOthers = stopped, keepOthers
    end
    source = model or game
    if source == game then
        stopped, keepOthers = gameStopped, gameKeepOthers
    else
        stopped, keepOthers = nil, nil
    end
    wipe(names)
    eventScheduler.Reset()
end

-- An event as the listener gets it, for the stories' model to fire
function eventScheduler.HandleEventForTest(event)
    OnEvent(listener, event)
end

-- The memory suite (Tests/Memory.lua): one read as the login makes it, under the same guards; false when the scheduler
-- cannot be asked now (combat, the world map open)
function eventScheduler.ReadForTest()
    if not Watched() or not CanAsk() then
        return false
    end
    return Read(source.Now())
end