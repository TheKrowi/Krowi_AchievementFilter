local _, addon = ...
addon.EventReminders.Timeline = {}
local timeline = addon.EventReminders.Timeline
local L = addon.L

-- The event timeline (docs/work/2026-12-05-event-timeline): the hours ahead of every recurring event whose times KAF
-- knows, one lane per event, and the calendar's holidays on or near, in a window of its own. The lanes read what the
-- reminders use: KAF's fixed schedules, Blizzard's event scheduler, the soup's computed times, the core's calendar cache.
-- A family whose times only the watcher learns (Theater Troupe, Dreamsurges, ...) has no lane until its times are known
-- (Krowi, 2026-12-05). Mists has the holidays alone: KAF has no world events there. A click on a bar or a lane's name
-- does what a side button's does; a right click sets which of the lane's events are tracked, the reminders' own
-- per-event toggles, and the untracked ones are left out until Show untracked or Edit. Nothing is made until the window
-- first opens; while it is shown it redraws every 30 s, and never while it is hidden.

local hour, day, week = 3600, 86400, 604800
local span = day -- the time the lanes show
local lead = hour -- of it, before now
local maxOffset = 6 * day -- how far the mouse wheel moves ahead
local headerHeight, labelWidth, axisHeight = 22, 320, 24
local defaultLaneHeight, minLaneHeight, maxLaneHeight = 36, 36, 52 -- the rows share the window's height between these; below 36 a row's two lines are cramped
local compactLaneHeight = 24 -- a row of one line, the name's, when the window's height cannot give every lane shown minLaneHeight
local laneHeight = defaultLaneHeight -- set by Layout from the window's height
local frameWidth, frameHeight, minFrameWidth, maxFrameWidth = 1618, 883, 820, 2400 -- the default: the talent window's size and place (PlayerSpellsFrame)
local frameX, frameY = 0, -41 -- the default place: the window's top centre against the screen's
-- The defaults of the settings that remember the window (Options.lua declares them)
timeline.Defaults = {Width = frameWidth, Height = frameHeight, MinWidth = minFrameWidth, MaxWidth = maxFrameWidth, X = frameX, Y = frameY}
local chrome = 60 + 6 + axisHeight + 6 + 30 -- the window's height around the rows: title, axis, legend

local kinds = {
    Active = {Color = {1, 0.78, 0.25}, Text = {0.12, 0.08, 0}, Height = 18, Legend = L["Timeline Legend Schedule"]},
    Scheduler = {Color = {0.96, 0.52, 0.26}, Text = {0.14, 0.05, 0}, Height = 18, Legend = L["Timeline Legend Scheduler"]},
    Holiday = {Color = {0.42, 0.8, 0.46}, Text = {0.03, 0.12, 0.04}, Height = 18, Legend = L["Timeline Legend Holidays"]},
}
local legendOrder = {"Holiday", "Active", "Scheduler"} -- Mists shows the first alone: it has no schedules

-- What the window reads from the game. The timeline suite swaps in a model of it (Tests/Timeline.lua, UseSourceForTest),
-- so the lanes draw the same hours in game as headlessly
local game = {
    Now = function() return GetServerTime() end,
    Region = function() return GetCurrentRegion() end,
    ShiftDown = function() return IsShiftKeyDown() end, -- a left click's Shift: the map pin
    -- Whether the player stands on mapId or a map under it: a surge's boss shows only there
    OnMap = function(mapId)
        local map = C_Map.GetBestMapForUnit("player")
        while map do
            if issecretvalue and issecretvalue(map) then -- probed before any comparison: a secret map is not this one
                return false
            end
            if map == 0 then
                return false
            end
            if map == mapId then
                return true
            end
            local info = C_Map.GetMapInfo(map)
            map = info and info.parentMapID
        end
        return false
    end,
    -- Whether a vignette of one of these ids is known; one whose id is secret counts as up, so nothing ends on a guess.
    -- The second value: whether the game lists another vignette on mapId, so the island's vignettes are in
    BossUp = function(vignetteIds, mapId)
        local guids = C_VignetteInfo.GetVignettes()
        if not guids or (canaccesstable and not canaccesstable(guids)) then
            return true
        end
        local listed = false
        for _, guid in ipairs(guids) do
            if issecretvalue and issecretvalue(guid) then -- probed before use: GetVignetteInfo takes no secret from addon code
                return true
            end
            local info = C_VignetteInfo.GetVignetteInfo(guid)
            if info and canaccesstable and not canaccesstable(info) then
                return true
            end
            local id = info and info.vignetteID
            if issecretvalue and issecretvalue(id) then -- probed before the comparisons below
                return true
            end
            for _, wanted in ipairs(vignetteIds) do
                if id == wanted then
                    return true
                end
            end
            if not listed then -- one left from the zone just left is no sign: only one on the island
                local position = C_VignetteInfo.GetVignettePosition(guid, mapId)
                listed = not (issecretvalue and issecretvalue(position)) and position ~= nil -- probed before the test
            end
        end
        return false, listed
    end,
    MapName = function(mapId)
        local info = C_Map.GetMapInfo(mapId)
        return info and info.name
    end,
}
local source = game

-- [[ Times as the player reads them: the hours and minutes of the player's own clock (date(), as the reminders' times),
-- and the day and month names from the game's own translated lists, since Lua's date("%a %b") writes English on every
-- client ]] --

local function Clock(t)
    return date("%H:%M", t)
end

local function Weekday(t)
    return CALENDAR_WEEKDAY_NAMES[tonumber(date("%w", t)) + 1] -- Sunday first, as %w counts
end

local function DayMonth(t)
    return L["Timeline Day Month"]:K_ReplaceVars({day = tonumber(date("%d", t)), month = CALENDAR_FULLDATE_MONTH_NAMES[tonumber(date("%m", t))]})
end

local function WeekdayDay(t)
    return L["Timeline Weekday Day"]:K_ReplaceVars({weekday = Weekday(t), day = tonumber(date("%d", t))})
end

local function FullDate(t)
    return L["Timeline Weekday Date Time"]:K_ReplaceVars({weekday = Weekday(t), date = DayMonth(t), time = Clock(t)})
end

local function Event(id)
    local events = addon.Data.Events
    return events[KrowiAF.Enum.EventType.World][id] or events[KrowiAF.Enum.EventType.Widget][id]
end

-- A part of an event's name, which the data writes as "Group: Name" or "Group: Name: State"
local function NamePart(id, part)
    local event = Event(id)
    if not event or not event.Name then
        return
    end
    local i = 0
    for piece in event.Name:gmatch("[^:]+") do
        i = i + 1
        if i == part then
            return strtrim(piece)
        end
    end
end

local function AfterColon(name)
    return name and name:match(":%s*(.+)$")
end

-- [[ What a lane draws: each Collect(from, to, add) calls add(start, end, kind, label, eventId) and returns whether its
-- times are known for the player's region, and a note for an empty lane. The event id, where a bar has one, is what a
-- click on the bar opens and what its tracking is ]] --

-- KAF's fixed schedules; ids: {{eventId, kind, labelPart}}
local function FromSchedule(ids)
    return function(from, to, add)
        local known = false
        for _, entry in ipairs(ids) do
            local id, kind, part = entry[1], entry[2], entry[3]
            addon.EventReminders.EventSchedules.ForEachWindow(id, from, to, function(s, e)
                known = true
                add(s, e, kind, part and NamePart(id, part), id)
            end)
        end
        return known
    end
end

local function FromScheduler(ids)
    return function(from, to, add)
        local scheduler = addon.EventReminders.EventScheduler
        local known = false
        for _, id in ipairs(ids) do
            local label = AfterColon(scheduler.GetName(id))
            known = scheduler.ForEachOccurrence(id, from, to, function(s, e)
                add(s, e, "Scheduler", label, id)
            end) or known
        end
        return known, L["Timeline Waiting For Scheduler"]
    end
end

local function Feast(from, to, add)
    local offset, interval, length = addon.EventReminders.CustomWidgetEventTimers.FeastSchedule(source.Region())
    if not offset then
        return false
    end
    local k = math.floor((from - offset - length) / interval)
    while true do
        local start = offset + k * interval
        if start >= to then
            break
        end
        add(start, start + length, "Active", nil, 4731)
        k = k + 1
    end
    return true
end

-- Retail's lanes under a header per expansion (Expansion: the EXPANSION_NAME<n> number), newest expansion first and,
-- within one, the newest event first: the reverse of the order KAF's Events tab adds them in (CategoryData_Events.lua;
-- for Dragonflight 10.2.5, 10.2, 10.1.5, then 10.0). Only events whose times KAF knows have one (Krowi, 2026-12-05):
-- Theater Troupe, Dreamsurges, Researchers Under Fire, Fyrakk Assaults, Primal Storms, Grand Hunts and the covenant and
-- N'Zoth assaults get theirs when their times are confirmed. Blizzard's scheduled events that KAF has no row for get
-- lanes of their own after the Curse Surges once the scheduler lists them (SyncSchedulerLanes), the holidays theirs on
-- top (SyncHolidayLanes).
local function RetailLanes()
    return {
        {Expansion = 11, NameId = 8936, IconId = 8936, SchedulerAnchor = true, Collect = FromScheduler({8936, 8937, 8938, 8939, 8940})},
        {Expansion = 9, NameId = 5592, IconId = 5592, Collect = FromSchedule({{5592, "Active"}})}, -- 10.2.5
        {Expansion = 9, NameId = 5323, IconId = 5323, Collect = FromSchedule({{5323, "Active"}})}, -- 10.2
        {Expansion = 9, NameId = 4987, IconId = 4987, Collect = FromSchedule({{4987, "Active"}})}, -- 10.1.5
        {Expansion = 9, NameId = 4731, IconId = 4731, Collect = Feast}, -- 10.0
        {Expansion = 9, NameId = 7104, IconId = 7104, Collect = FromSchedule({{7104, "Active"}})}, -- 10.0
        {Expansion = 7, NameId = 5964, IconId = 5964, Collect = FromSchedule({{5964, "Active", 2}, {5973, "Active", 2}, {5896, "Active", 2}, {5969, "Active", 2}, {5966, "Active", 2}, {5970, "Active", 2}})},
        {Expansion = 6, NameId = 5175, IconId = 5175, Collect = FromSchedule({{5175, "Active"}})},
    }
end

local lanes = {} -- top to bottom: Retail's from RetailLanes when the window is made, the holidays' and the scheduler's as they come

-- [[ Tracking: the per-event toggles of the options' Reminder events section, which a side button's Stop tracking clears
-- too; one setting, so the reminders, the side buttons and this window agree. A lane's entries are the toggles of its
-- options group (the events whose name starts with the group's): one per event with its linked ids, or one per group
-- for the storms; a holiday's is its own. An event the player does not track is left out here, its lane too once none
-- of its events is tracked, until Show untracked or edit mode shows them dimmed. Blizzard's scheduled events KAF has no
-- row for have no toggle: always shown ]] --

local function TrackKey(event)
    local eventType = KrowiAF.Enum.EventType
    if event.Type == eventType.Calendar then
        return "eventReminders.calendarEvents"
    elseif event.Type == eventType.Widget then
        return "eventReminders.widgetEvents"
    end
    return "eventReminders.worldEvents"
end

local function IsTracked(entry)
    for _, event in ipairs(entry.Events) do
        if addon.Settings.GetEntry(TrackKey(event), event.Id) then
            return true
        end
    end
    return false
end

local function SetTracked(entry, value)
    for _, event in ipairs(entry.Events) do
        addon.Settings.SetEntry(TrackKey(event), event.Id, value)
    end
end

local function GroupOf(event)
    return event.Name and strtrim(event.Name:match("^([^:]+)") or "")
end

-- Puts an event and its linked ids into an entry
local function Claim(lane, entry, event)
    tinsert(entry.Events, event)
    lane.EntryOf[event.Id], lane.EventOf[event.Id] = entry, event
    if not event.LinkedEventIds then
        return
    end
    local sameType = addon.Data.Events[event.Type]
    for _, linkedId in ipairs(event.LinkedEventIds) do
        local linked = sameType[linkedId]
        if linked and not lane.EntryOf[linkedId] then
            tinsert(entry.Events, linked)
            lane.EntryOf[linkedId], lane.EventOf[linkedId] = entry, linked
        end
    end
end

-- The categories a lane's achievements come from: its events', each once
local function CollectCategories(lane)
    lane.Categories = {}
    local has = {}
    for _, entry in ipairs(lane.Entries) do
        for _, event in ipairs(entry.Events) do
            if event.Category and not has[event.Category] then
                has[event.Category] = true
                tinsert(lane.Categories, event.Category)
            end
        end
    end
end

local function MakeEntries(lane)
    lane.Entries, lane.EntryOf, lane.EventOf = {}, {}, {}
    if lane.Holiday then -- a holiday is one toggle: its event with its linked ids
        local entry = {Events = {}}
        tinsert(lane.Entries, entry)
        Claim(lane, entry, lane.Holiday)
        CollectCategories(lane)
        return
    end
    local named = lane.NameId and Event(lane.NameId)
    local group = named and GroupOf(named)
    local found = {}
    if group then
        for _, eventType in ipairs({KrowiAF.Enum.EventType.World, KrowiAF.Enum.EventType.Widget}) do
            for _, event in next, addon.Data.Events[eventType] do
                if GroupOf(event) == group then
                    tinsert(found, event)
                end
            end
        end
    end
    table.sort(found, function(a, b) return a.Id < b.Id end)
    for _, event in ipairs(found) do
        if not lane.EntryOf[event.Id] then
            local entry = {Events = {}}
            tinsert(lane.Entries, entry)
            Claim(lane, entry, event)
        end
        lane.Bosses = lane.Bosses or (event.Place ~= nil and event.Place.BossVignettes ~= nil) -- the Curse Surges: CheckEnded watches them
    end
    CollectCategories(lane)
end

-- An event's own name: the game's for a scheduler event, as the options show it, else the part after the group's
local function EventLabel(event)
    if event.Source == KrowiAF.Enum.EventSource.Scheduler then
        local name = addon.EventReminders.EventScheduler.GetName(event.Id)
        if name then
            return AfterColon(name) or name
        end
    end
    return AfterColon(event.Name) or event.Name or tostring(event.Id)
end

-- The name a toggle shows: its first event's
local function EntryLabel(entry)
    return EventLabel(entry.Events[1])
end

-- [[ Achievements, what KAF adds to a timeline: a lane's are those of its events' categories and their subcategories,
-- each once, without the other faction's and without the unearned ones no longer obtainable. Earned is Blizzard's
-- answer, account-wide where the achievement is; tracked is Blizzard's objective tracker, which KAF tracks in too. ]] --

local playerFaction -- KrowiAF.Enum.Faction's value for the player, read once per redraw
local seen = {} -- the achievements a walk met, wiped per walk
local trackedAchievements = {} -- [achievement id] = true, read once per redraw

-- The mark of a tracked achievement: the map pin of Retail's tracker; Classic has no Waypoint-MapPin atlas, so its Track
-- check box's tick (Blizzard_AchievementUI's AchievementCheckButtonTemplate)
local markIcon = addon.Util.IsModern and "|A:Waypoint-MapPin-Tracked:14:14|a" or "|TInterface\\Buttons\\UI-CheckBox-Check:14:14|t"

local function SetMark(texture)
    if addon.Util.IsModern then
        texture:SetAtlas("Waypoint-MapPin-Tracked")
    else
        texture:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    end
end

local function ReadTrackedAchievements()
    wipe(trackedAchievements)
    -- Classic's own list first: its Blizzard code calls C_ContentTracking too, for appearances (TrackingSlots.lua)
    local ids = GetTrackedAchievements and {GetTrackedAchievements()} or C_ContentTracking.GetTrackedIDs(Enum.ContentTrackingType.Achievement)
    for _, id in ipairs(ids) do
        trackedAchievements[id] = true
    end
end

-- visit(achievement, name, completed) for each achievement of the category and its subcategories
local function Walk(category, visit)
    local achievements = category.Achievements
    if achievements then
        for _, achievement in next, achievements do
            local id = achievement.Id
            if not seen[id] then
                seen[id] = true
                if not achievement.Faction or achievement.Faction == playerFaction then
                    local _, name, _, completed = GetAchievementInfo(id)
                    if name and (completed or achievement:GetObtainableState() ~= "Past") then
                        visit(achievement, name, completed)
                    end
                end
            end
        end
    end
    if category.Children then
        for _, child in next, category.Children do
            Walk(child, visit)
        end
    end
end

local function WalkAll(categories, visit)
    wipe(seen)
    for _, category in ipairs(categories) do
        Walk(category, visit)
    end
end

local earnedCount, totalCount, trackedCount = 0, 0, 0
local function CountVisit(achievement, _, completed)
    totalCount = totalCount + 1
    if completed then
        earnedCount = earnedCount + 1
    elseif trackedAchievements[achievement.Id] then
        trackedCount = trackedCount + 1
    end
end

local function CountLane(lane)
    earnedCount, totalCount, trackedCount = 0, 0, 0
    WalkAll(lane.Categories, CountVisit)
    lane.Earned, lane.Total, lane.TrackedAchievements = earnedCount, totalCount, trackedCount
    lane.Completed = totalCount > 0 and earnedCount == totalCount
end

-- The tooltip's list of what is left to earn: the tracked ones first, at most listMax names
local listMax = 6
local listNames, listTracked = {}, {}
local function ListVisit(achievement, name, completed)
    if completed then
        return
    end
    if trackedAchievements[achievement.Id] then
        tinsert(listTracked, name)
    else
        tinsert(listNames, name)
    end
end

local oneCategory = {}
-- event: a bar's event, whose own category is listed; nil for the lane's name, which lists the lane's categories
local function AddAchievementLines(lane, event)
    local categories = lane.Categories
    if event and event.Category then
        oneCategory[1] = event.Category
        categories = oneCategory
    end
    earnedCount, totalCount, trackedCount = 0, 0, 0
    WalkAll(categories, CountVisit)
    if totalCount == 0 then
        return
    end
    if earnedCount == totalCount then
        GameTooltip:AddLine(L["Timeline All Earned"]:K_ReplaceVars({count = totalCount}), 0.4, 1, 0.4)
        return
    end
    wipe(listNames)
    wipe(listTracked)
    WalkAll(categories, ListVisit)
    GameTooltip:AddLine(L["Timeline Still To Earn"]:K_ReplaceVars({earned = earnedCount, total = totalCount}), 1, 0.82, 0)
    local shown = 0
    for _, name in ipairs(listTracked) do
        if shown < listMax then
            GameTooltip:AddLine(markIcon .. " " .. name, 1, 1, 1)
            shown = shown + 1
        end
    end
    for _, name in ipairs(listNames) do
        if shown < listMax then
            GameTooltip:AddLine("    " .. name, 0.85, 0.85, 0.85)
            shown = shown + 1
        end
    end
    local left = totalCount - earnedCount
    if left > shown then
        GameTooltip:AddLine("    " .. L["Timeline More"]:K_ReplaceVars({count = left - shown}), 0.6, 0.6, 0.6)
    end
end

-- [[ What each lane shows, judged once per redraw ]] --

local showUntracked = false -- the Show untracked button, remembered (eventReminders.timeline.showUntracked)
local hideCompleted = false -- the Hide completed button, remembered (eventReminders.timeline.hideCompleted)
local editMode = false -- the Edit button: untracked events shown, and a click tracks or untracks; off at every open
local anyOnOffer = false -- whether any lane is on offer, tracked or not: the empty window says which it is

local function ShowingUntracked()
    return showUntracked or editMode
end

-- Reads every toggle and counts every lane's achievements; returns whether a lane came or went, and how many toggles
-- of the lanes on offer are off. A holiday lane is on offer (Present) only while its holiday is on or near.
local function UpdateTracking()
    local changed, untracked = false, 0
    anyOnOffer = false
    playerFaction = KrowiAF.Enum.Faction[UnitFactionGroup("player")]
    ReadTrackedAchievements()
    for _, lane in ipairs(lanes) do
        local present = lane.Present ~= false
        anyOnOffer = anyOnOffer or present
        local any = #lane.Entries == 0
        for _, entry in ipairs(lane.Entries) do
            entry.On = IsTracked(entry)
            any = any or entry.On
            if present and not entry.On then
                untracked = untracked + 1
            end
        end
        lane.Tracked = any
        CountLane(lane)
        local shown = present and (any or ShowingUntracked()) and not (hideCompleted and lane.Completed)
        if lane.Shown ~= shown then
            lane.Shown, changed = shown, true
        end
    end
    return changed, untracked
end

-- A bar's tracking: its event's, or the lane's for a bar KAF has no toggle for (a scheduled event KAF has no row for)
local function BarTracked(lane, id)
    local entry = id and lane.EntryOf[id]
    if entry then
        return entry.On
    end
    return lane.Tracked
end

-- The event a click on a bar or a lane's name opens: the bar's, else the lane's own
local function ClickEvent(lane, id)
    return (id and lane.EventOf[id]) or lane.Lead
end

-- [[ Surges over before their scheduled end (docs/work/2026-12-06-curse-surge-early-end): the scheduler gives a Curse
-- Surge 30 minutes, but it is over once its boss is defeated. On The Coiled Isle the boss's vignette is there while it
-- lives and gone after (Krowi, 2026-12-06: shown from anywhere on the island); from 5 minutes after the start, past the
-- start countdown of about 3, a surge going on without it on two checks 30 s apart is over, remembered for the session,
-- cut where it was first missed. The scheduler's rewardsClaimed does not say it: the game sets it on every running
-- occurrence of a surge whose reward the player already has (the probe, 2026-12-06). Read only while the window is
-- shown, at its draws and at the game's vignette updates (docs/work/2026-12-07-surge-end-delay): no background job. ]] --

local startMargin = 300
-- A boss missing counts at once when the window saw it alive during this surge, or when the game lists other vignettes,
-- so the island's are in (Krowi, 2026-12-07: "(1) At once"). Only on arriving, nothing listed yet, can the window draw
-- before the game has sent the island's vignettes: then it takes a second check at least confirmAfter later with the
-- boss still missing, and the cut stays at the first (Krowi, 2026-12-06). A boss seen again takes its end back.
local confirmAfter = 30
local endedAt = {} -- [eventId] = {[start] = when the window first saw its boss gone, confirmed}
local missingSince = {} -- [eventId] = {[start] = when the window first saw its boss gone, not yet confirmed}
local seenUp = {} -- [eventId] = {[start] = true once the window saw its boss alive}
local checkChanged, checkPending -- what the last CheckEnded did: an end made or taken back; a miss waiting for its second check

-- "Ended" with when it was first seen over, or nil while the occurrence counts as going on
local function Over(id, s)
    if not id then
        return nil
    end
    local byStart = endedAt[id]
    local at = byStart and byStart[s]
    if at then
        return "Ended", at
    end
end

local checkNow, checking
local function CheckOccurrence(s, e, _, _, id)
    local event = id and checking.EventOf[id]
    local place = event and event.Place
    if not (place and place.BossVignettes) or s + startMargin > checkNow or e <= checkNow then
        return
    end
    if not source.OnMap(place.MapId) then
        if seenUp[id] then
            seenUp[id][s] = nil -- off the island: coming back is arriving again, before the game resends its vignettes
        end
        return
    end
    local pending = missingSince[id]
    local since = pending and pending[s]
    local up, listed = source.BossUp(place.BossVignettes, place.MapId)
    if up then
        if since then
            pending[s] = nil -- seen again: a first check that found it missing came too early
        end
        seenUp[id] = seenUp[id] or {}
        seenUp[id][s] = true
        if Over(id, s) then
            endedAt[id][s] = nil -- seen again after KAF ended it: the end was wrong
            checkChanged = true
        end
        return
    end
    if Over(id, s) then
        return
    end
    local seen = seenUp[id] and seenUp[id][s]
    if seen or listed or (since and checkNow - since >= confirmAfter) then
        if pending then
            pending[s] = nil
        end
        endedAt[id] = endedAt[id] or {}
        endedAt[id][s] = since or checkNow
        checkChanged = true
    elseif not since then
        missingSince[id] = pending or {}
        missingSince[id][s] = checkNow
        checkPending = true
    else
        checkPending = true
    end
end

-- Whether the check ended a surge or took an end back, and whether a miss waits for its second check
local function CheckEnded(lanesToCheck, now)
    checkNow, checkChanged, checkPending = now, false, false
    for _, lane in ipairs(lanesToCheck) do
        if lane.Shown and lane.Bosses then
            checking = lane
            lane.Collect(now, now + 1, CheckOccurrence)
        end
    end
    checking = nil
    return checkChanged, checkPending
end

-- [[ The window ]] --

local frame, body, axis, lanesArea, overlay, nowLine, nowLabel, shade, weekText, emptyText, hintText
local nowButton, untrackedButton, completedButton, editButton
local bars, lines, labels = {}, {}, {}
local barCount, lineCount, labelCount = 0, 0, 0
local offset = 0 -- how far the mouse wheel moved the hours ahead
local ticker
local confirmTimer -- the second check of a boss missed once, while the window is shown
local current -- the lane whose times Collect is adding
local viewStart, trackWidth, renderNow
local tones = {1, 0.78, 0.9, 0.68, 0.84, 0.74} -- one shade per label within a lane, so back-to-back bars (the Curse Surges) stay apart
local Render, Draw, ScheduleConfirm
local menuBuilder -- made at the first right-click
local holidayKey = "Holidays" -- the holiday lanes' Expansion: their header is the first
local preferredHeight = frameHeight -- the height the player last dragged the window to, remembered; lanes coming back restore it

local function Wheel(_, delta)
    offset = math.min(math.max(offset - delta * hour, 0), maxOffset)
    Draw()
end

-- A left click on a bar or a lane's name: what a side button's does, its event's achievements in KAF's window. That
-- window is MEDIUM and this one HIGH, so this one makes way; the pop-ups it held back show then.
local function OpenEvent(lane, id)
    local event = ClickEvent(lane, id)
    if not event or not event.Category then
        return
    end
    frame:Hide()
    addon.EventReminders.ShowCategory(event.Category, lane.Title)
end

local function TrackingChanged()
    addon.Gui.EventReminderSideButtonSystem:Refresh()
    Render()
end

local function SetAll(lane, value)
    for _, entry in ipairs(lane.Entries) do
        SetTracked(entry, value)
    end
    TrackingChanged()
end

-- Edit mode's click on a lane's name (onlyLane) or an expansion's header: every toggle of those lanes on, or off when
-- all of them are on already
local function InGroup(lane, expansion, onlyLane)
    if onlyLane then
        return lane == onlyLane
    end
    return lane.Expansion == expansion and lane.Present ~= false
end

local function ToggleLanes(expansion, onlyLane)
    local allOn = true
    for _, lane in ipairs(lanes) do
        if InGroup(lane, expansion, onlyLane) then
            for _, entry in ipairs(lane.Entries) do
                allOn = allOn and IsTracked(entry)
            end
        end
    end
    for _, lane in ipairs(lanes) do
        if InGroup(lane, expansion, onlyLane) then
            for _, entry in ipairs(lane.Entries) do
                SetTracked(entry, not allOn)
            end
        end
    end
    TrackingChanged()
end

-- A right click on a bar or a lane's name: a checkbox per toggle of the lane's options group, which keeps the menu open
local function OpenMenu(lane)
    if #lane.Entries == 0 then
        return
    end
    menuBuilder = menuBuilder or addon.MenuBuilder:New({modern = addon.Util.IsModern})
    menuBuilder:ShowPopup(function()
        local menu = menuBuilder:GetMenu()
        menuBuilder:CreateTitle(menu, lane.Title)
        local single = #lane.Entries == 1
        for _, entry in ipairs(lane.Entries) do
            menuBuilder:CreateCustomCheckbox(menu, single and L["Timeline Track"] or EntryLabel(entry),
                function()
                    return IsTracked(entry)
                end,
                function()
                    SetTracked(entry, not IsTracked(entry))
                    TrackingChanged()
                end)
        end
        if not single then
            menuBuilder:CreateDivider(menu)
            menuBuilder:CreateButton(menu, L["Timeline Track All"], function() SetAll(lane, true) end):SetResponse(MenuResponse.Refresh)
            menuBuilder:CreateButton(menu, L["Timeline Track None"], function() SetAll(lane, false) end):SetResponse(MenuResponse.Refresh)
        end
    end)
end

-- [[ Map pins (docs/work/2026-12-06-timeline-map-pins): Shift + Left click on a bar pins its event's place, on a lane's
-- name the place of the lane's event going on, else of its next to start, of those that have one, tracked or shown,
-- as the row's second line names it; through the guides' waypoint
-- actions (Gui/Guide/Waypoint.lua), so their option picks the map pin, TomTom or both, and a map pin is never placed in
-- combat. Only an event going on gets its area POI, which the game then navigates to by its own marker, as Blizzard's
-- event list does; one still to come has no marker yet, so it gets a map pin at its place ]] --

local function PinPoint(event, s, e)
    local place = event and event.Place
    if not place then
        return nil
    end
    local now = source.Now()
    local goingOn = event.Type == KrowiAF.Enum.EventType.World and s ~= nil and s <= now and e > now
    return {MapId = place.MapId, X = place.X, Y = place.Y, PoiId = goingOn and event.Id or nil, Title = EventLabel(event)}
end

-- The point a Shift click on a bar (its start and end) or a lane's name (bar nil) pins, or nil
local function ClickPoint(lane, id, bar)
    if bar then
        return PinPoint(id and lane.EventOf[id], bar.Start, bar.End)
    end
    -- what the row's second line names: the one going on, else the next to start (Krowi, 2026-12-06); one over early is
    -- skipped, as the line skips it
    local now = source.Now()
    local nextEvent, nextStart, nextEnd
    lane.Collect(now, now + span, function(s, e, _, _, eventId)
        local event = eventId and lane.EventOf[eventId]
        if e > now and event and event.Place and (not nextStart or s < nextStart) and (BarTracked(lane, eventId) or ShowingUntracked())
            and not Over(eventId, s) then
            nextEvent, nextStart, nextEnd = event, s, e
        end
    end)
    return PinPoint(nextEvent, nextStart, nextEnd)
end

local function Pin(lane, id, bar)
    local point = ClickPoint(lane, id, bar)
    if not point then
        return
    end
    for _, action in ipairs(addon.Gui.Guide.Waypoint.GetCurrentActions(point)) do
        if action.Enabled then
            action.Func()
        end
    end
end

-- The tooltip's lines for the Shift click: what each action does, or why it cannot
local function AddPinHints(lane, id, bar)
    local point = ClickPoint(lane, id, bar)
    if not point then
        return
    end
    for _, action in ipairs(addon.Gui.Guide.Waypoint.GetCurrentActions(point)) do
        local text = L["Timeline Shift Click Pin"]:K_ReplaceVars({action = action.Text})
        if action.Enabled then
            GameTooltip:AddLine(text, 0.1, 1, 0.1)
        else
            GameTooltip:AddLine(text, 0.6, 0.6, 0.6)
        end
    end
end

-- A click on a bar (id: its event's, if it has one; bar: the bar) or a lane's name (id and bar nil)
local function OnMouseClick(lane, id, button, bar)
    if button == "RightButton" then
        OpenMenu(lane)
    elseif button == "LeftButton" then
        if not editMode then
            if source.ShiftDown() then
                Pin(lane, id, bar)
            else
                OpenEvent(lane, id)
            end
            return
        end
        local entry = id and lane.EntryOf[id]
        if entry then
            SetTracked(entry, not IsTracked(entry))
            TrackingChanged()
        elseif #lane.Entries > 0 then
            ToggleLanes(nil, lane)
        end
    end
end

local function AddHints(lane, id, bar)
    if editMode then
        local entry = id and lane.EntryOf[id]
        if entry then
            GameTooltip:AddLine(entry.On and L["Timeline Click Stop Tracking"] or L["Timeline Click Track"], 0.1, 1, 0.1)
        elseif #lane.Entries > 0 then
            GameTooltip:AddLine(L["Timeline Click Toggle Lane"], 0.1, 1, 0.1)
        end
    else
        local event = ClickEvent(lane, id)
        if event and event.Category then
            GameTooltip:AddLine(L["Timeline Click Open"], 0.1, 1, 0.1)
        end
        AddPinHints(lane, id, bar)
    end
    if #lane.Entries > 0 then
        GameTooltip:AddLine(L["Timeline Right Click"], 0.1, 1, 0.1)
    end
end

local function X(t)
    return labelWidth + (t - viewStart) / span * trackWidth
end

-- Lines, bar edges and the gaps between bars on whole screen pixels: a 1-pixel line at a fractional position comes out
-- smeared, or not at all
local pixel = 1 -- the lanes' UI units per physical pixel, set by Render

local function Snap(v)
    return math.floor(v / pixel + 0.5) * pixel
end

-- The tooltip is hidden only while it is a bar's own: hiding a Blizzard tooltip with a widget set from addon code clears
-- the set tainted (WoWUIBugs #811, as the Data Manager's tabs)
local function BarOnLeave(self)
    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end
end

local function BarOnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(self.LaneName or "", 1, 0.82, 0)
    if self.Label then
        GameTooltip:AddLine(self.Label, 1, 1, 1)
    end
    if date("%Y%m%d", self.Start) == date("%Y%m%d", self.End) then
        GameTooltip:AddLine(Weekday(self.Start) .. " " .. Clock(self.Start) .. " - " .. Clock(self.End), 1, 1, 1)
    else -- a holiday, or a window past midnight: the end's day too
        GameTooltip:AddLine(FullDate(self.Start) .. " - " .. FullDate(self.End), 1, 1, 1)
    end
    local now = source.Now()
    local place = self.EventId and self.Lane.EventOf[self.EventId] and self.Lane.EventOf[self.EventId].Place
    if self.Over == "Ended" then
        GameTooltip:AddLine(L["Timeline Ended Early"]:K_ReplaceVars({time = Clock(self.OverAt)}), 0.6, 0.6, 0.6)
    elseif self.Start > now then
        GameTooltip:AddLine(L["Timeline Starts In"]:K_ReplaceVars({time = SecondsToTime(self.Start - now, true)}), 0.55, 1, 0.55)
    elseif self.End > now then
        GameTooltip:AddLine(L["Timeline Ends In"]:K_ReplaceVars({time = SecondsToTime(self.End - now, true)}), 1, 0.65, 0.4)
        -- away from the surge's island nothing says whether its boss is down
        if place and place.BossVignettes and not source.OnMap(place.MapId) then
            GameTooltip:AddLine(L["Timeline May Be Over"]:K_ReplaceVars({zone = source.MapName(place.MapId) or tostring(place.MapId)}), 1, 0.82, 0, true)
        end
    else
        GameTooltip:AddLine(L["Timeline Ended"], 0.6, 0.6, 0.6)
    end
    local legend = kinds[self.Kind].Legend
    if legend then
        GameTooltip:AddLine(legend, 0.6, 0.6, 0.6, true)
    end
    if not self.On then
        GameTooltip:AddLine(L["Timeline Not Tracked"], 1, 0.45, 0.45)
    end
    AddAchievementLines(self.Lane, self.EventId and self.Lane.EventOf[self.EventId])
    AddHints(self.Lane, self.EventId, self)
    GameTooltip:Show()
end

local function BarOnMouseUp(self, button)
    OnMouseClick(self.Lane, self.EventId, button, self)
end

local function NextBar()
    barCount = barCount + 1
    local bar = bars[barCount]
    if not bar then
        bar = CreateFrame("Frame", nil, lanesArea)
        bar:SetFrameLevel(lanesArea:GetFrameLevel() + 5)
        bar.Fill = bar:CreateTexture(nil, "ARTWORK")
        bar.Fill:SetAllPoints()
        bar.Edge = bar:CreateTexture(nil, "ARTWORK", nil, 1)
        bar.Edge:SetPoint("BOTTOMLEFT")
        bar.Edge:SetPoint("BOTTOMRIGHT")
        bar.Edge:SetHeight(1)
        bar.Text = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        bar.Text:SetPoint("LEFT", 4, 0)
        bar.Text:SetPoint("RIGHT", -2, 0)
        bar.Text:SetJustifyH("LEFT")
        bar.Text:SetWordWrap(false)
        bar.Text:SetShadowOffset(0, 0)
        bar:EnableMouse(true)
        bar:EnableMouseWheel(true)
        bar:SetScript("OnEnter", BarOnEnter)
        bar:SetScript("OnLeave", BarOnLeave)
        bar:SetScript("OnMouseUp", BarOnMouseUp)
        bar:SetScript("OnMouseWheel", Wheel)
        bars[barCount] = bar
    end
    return bar
end

-- One bar of the occurrence s to e, drawn from partFrom to partTo; faded: the part of a surge after KAF saw it over
local function DrawPart(s, e, kind, label, id, on, partFrom, partTo, faded, over, overAt)
    local from, to = math.max(partFrom, viewStart), math.min(partTo, viewStart + span)
    if to <= from then
        return
    end
    local style = kinds[kind]
    local bar = NextBar()
    local x1, x2 = Snap(X(from)), Snap(X(to))
    local width = math.max(x2 - x1 - pixel, 2 * pixel) -- a pixel short, so a bar that ends where the next begins shows its edge
    bar:ClearAllPoints()
    bar:SetPoint("LEFT", lanesArea, "TOPLEFT", x1, -(current.Top + laneHeight / 2))
    bar:SetSize(width, math.max(style.Height - 2, math.min(26, math.floor(laneHeight * 0.55)))) -- taller rows, taller bars
    local tone = 1
    if label then
        local tonesInLane = current.Tones
        if not tonesInLane[label] then
            tonesInLane.Count = (tonesInLane.Count or 0) + 1
            tonesInLane[label] = tones[(tonesInLane.Count - 1) % #tones + 1]
        end
        tone = tonesInLane[label]
    end
    local r, g, b = unpack(style.Color)
    r, g, b = r * tone, g * tone, b * tone
    local alpha = style.Alpha or 1
    if not on or faded then -- an untracked event while Show untracked is on, or a surge over early: dark and see-through
        r, g, b, alpha = r * 0.45, g * 0.45, b * 0.45, 0.55
    end
    bar.Fill:SetColorTexture(r, g, b, alpha)
    bar.Edge:SetColorTexture(r * 0.55, g * 0.55, b * 0.55, alpha)
    -- a bar going on now starts its label right of the now line, out of the past's shade
    local textLeft = 4
    if partFrom < renderNow and partTo > renderNow and X(renderNow) > x1 then
        textLeft = X(renderNow) - x1 + 4
    end
    bar.Text:ClearAllPoints()
    bar.Text:SetPoint("LEFT", textLeft, 0)
    bar.Text:SetPoint("RIGHT", -2, 0)
    bar.Text:SetText(style.Text and not faded and label or "") -- the faded rest of a surge over early carries no label
    if style.Text then
        if on then
            bar.Text:SetTextColor(unpack(style.Text))
        else
            bar.Text:SetTextColor(0.8, 0.8, 0.8)
        end
        if bar.Text:GetStringWidth() > width - textLeft - 2 then
            bar.Text:SetText("")
        end
    end
    bar.LaneName, bar.Label, bar.Start, bar.End, bar.Kind = current.Title, label, s, e, kind
    bar.Lane, bar.EventId, bar.On = current, id, on
    bar.Faded, bar.Over, bar.OverAt = faded, over, overAt
    bar:Show()
    current.Bars = current.Bars + 1
end

-- A lane's occurrence s to e: one bar, or for a surge KAF saw over early, a bar to that moment and the rest faded
local function Add(s, e, kind, label, id)
    local on = BarTracked(current, id)
    if not on and not ShowingUntracked() then
        return
    end
    local over, overAt = Over(id, s)
    if over == "Ended" then
        local cut = math.min(math.max(overAt, s), e)
        DrawPart(s, e, kind, label, id, on, s, cut, false, over, overAt)
        DrawPart(s, e, kind, label, id, on, cut, e, true, over, overAt)
    else
        DrawPart(s, e, kind, label, id, on, s, e, false, over, overAt)
    end
end

local function NextLine()
    lineCount = lineCount + 1
    local line = lines[lineCount]
    if not line then
        line = lanesArea.Grid:CreateTexture(nil, "BACKGROUND", nil, 2)
        line:SetWidth(1)
        lines[lineCount] = line
    end
    return line
end

local function NextLabel()
    labelCount = labelCount + 1
    local label = labels[labelCount]
    if not label then
        label = axis:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        labels[labelCount] = label
    end
    return label
end

-- The hour lines, and a label every third hour of the player's clock and at midnight, left out where it would run into
-- the now label (nowX, nil when now is out of view)
local function DrawGrid(nowX)
    for i = 1, lineCount do
        lines[i]:Hide()
    end
    for i = 1, labelCount do
        labels[i]:Hide()
    end
    lineCount, labelCount = 0, 0
    -- the first whole hour of the player's clock: whole UTC hours fall at :30 in a half-hour time zone
    local t = viewStart - tonumber(date("%M", viewStart)) * 60 - tonumber(date("%S", viewStart))
    if t < viewStart then
        t = t + hour
    end
    while t < viewStart + span do
        local x = Snap(X(t))
        local hourOfDay = tonumber(date("%H", t))
        local midnight = hourOfDay == 0
        local everyThird = hourOfDay % 3 == 0
        local third = everyThird and not (nowX and x > nowX - 22 and x < nowX + 78)
        local line = NextLine()
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", lanesArea, "TOPLEFT", x, 0)
        line:SetPoint("BOTTOMLEFT", lanesArea, "BOTTOMLEFT", x, 0)
        line:SetWidth(pixel)
        line:SetColorTexture(1, 1, 1, midnight and 0.36 or everyThird and 0.2 or 0.09)
        line:Show()
        if midnight or third then
            local label = NextLabel()
            label:ClearAllPoints()
            label:SetPoint("BOTTOM", axis, "BOTTOMLEFT", x - labelWidth, 5)
            label:SetText(midnight and WeekdayDay(t) or Clock(t))
            if midnight then
                label:SetTextColor(1, 1, 1)
            else
                label:SetTextColor(0.62, 0.62, 0.62)
            end
            label:Show()
        end
        t = t + hour
    end
end

local function WeekText(now)
    local untilReset = C_DateAndTime.GetSecondsUntilWeeklyReset()
    if not untilReset then
        return ""
    end
    local reset = math.floor((now + untilReset + 30) / 60) * 60 -- to the nearest minute: the game counts a second short
    return L["Timeline Weekly Reset"]:K_ReplaceVars({when = Weekday(reset) .. " " .. Clock(reset)})
end

-- [[ The line under each lane's name: the occurrence going on, else the next start, within a week ]] --

local nextStart, nextEnd, nextLabel

local function NoteNext(s, e, _, label, id)
    if e <= renderNow or not BarTracked(current, id) or Over(id, s) then -- one over early: the next instead
        return
    end
    if not nextStart or s < nextStart then
        nextStart, nextEnd, nextLabel = s, e, label
    end
end

-- A time as far ahead as it is: the clock today, the weekday within the week, the date beyond
local function When(t, now)
    local ahead = t - now
    if ahead > 6 * day then
        return DayMonth(t) .. " " .. Clock(t)
    elseif ahead > 20 * hour then
        return Weekday(t) .. " " .. Clock(t)
    end
    return Clock(t)
end

local function ShowNext(lane, now)
    local line = lane.Row.Next
    if not lane.Tracked then
        line:SetText(L["Timeline Not Tracked"])
        line:SetTextColor(1, 0.45, 0.45)
        return
    end
    nextStart, nextEnd, nextLabel = nil, nil, nil
    current = lane
    lane.Collect(now, now + (lane.Ahead or week), NoteNext) -- a holiday's: the reminders' Days Ahead
    current = nil
    if not nextStart then
        line:SetText("")
    elseif nextStart <= now then
        local when = When(nextEnd, now)
        line:SetText(nextLabel and L["Timeline Until"]:K_ReplaceVars({name = nextLabel, when = when})
            or L["Timeline On Now Until"]:K_ReplaceVars({when = when}))
        line:SetTextColor(0.5, 1, 0.5)
    else
        local vars = {name = nextLabel, when = When(nextStart, now), duration = SecondsToTime(nextStart - now, true, false, 2)}
        line:SetText((nextLabel and L["Timeline At"] or L["Timeline Next At"]):K_ReplaceVars(vars))
        line:SetTextColor(0.72, 0.72, 0.72)
    end
end

-- [[ The rows: made once per lane, laid out again when a lane is added, comes or goes ]] --

local function HitOnClick(self, button)
    OnMouseClick(self.Lane, nil, button)
end

-- The name column takes a lane's clicks, as the bars do, and leaves the hours to the mouse wheel; in edit mode the whole
-- row does, under the bars, so a click anywhere on the lane's line tracks or untracks all of it
local function PlaceHit(row)
    row.Hit:ClearAllPoints()
    row.Hit:SetPoint("TOPLEFT")
    row.Hit:SetPoint("BOTTOMLEFT")
    if editMode then
        row.Hit:SetPoint("TOPRIGHT")
        row.Hit:SetPoint("BOTTOMRIGHT")
    else
        row.Hit:SetWidth(labelWidth)
    end
end

local function HitOnEnter(self)
    local lane = self.Lane
    GameTooltip:SetOwner(self, editMode and "ANCHOR_CURSOR" or "ANCHOR_RIGHT")
    GameTooltip:SetText(lane.Title, 1, 0.82, 0)
    local nextLine = lane.Row.Next
    if lane.Row.Compact and lane.Tracked and nextLine:GetText() then -- a row of one line hides it; the tooltip has it
        local r, g, b = nextLine:GetTextColor()
        GameTooltip:AddLine(nextLine:GetText(), r, g, b)
    end
    if #lane.Entries == 0 then
        GameTooltip:AddLine(L["Timeline No Reminder"], 0.6, 0.6, 0.6, true)
    elseif not lane.Tracked then
        GameTooltip:AddLine(L["Timeline Not Tracked"], 1, 0.45, 0.45)
    end
    AddAchievementLines(lane, nil)
    AddHints(lane, nil)
    GameTooltip:Show()
end

local function MakeLane(lane)
    MakeEntries(lane)
    local row = CreateFrame("Frame", nil, lanesArea)
    row:SetHeight(laneHeight)
    row.Stripe = row:CreateTexture(nil, "BACKGROUND")
    row.Stripe:SetAllPoints()
    row.Stripe:SetColorTexture(1, 1, 1, 0.025)
    row.Hit = CreateFrame("Button", nil, row)
    PlaceHit(row)
    row.Hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.Hit:EnableMouseWheel(true)
    row.Hit.Lane = lane
    row.Hit:SetScript("OnClick", HitOnClick)
    row.Hit:SetScript("OnEnter", HitOnEnter)
    row.Hit:SetScript("OnLeave", BarOnLeave)
    row.Hit:SetScript("OnMouseWheel", Wheel)
    local highlight = row.Hit:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.06)
    row.Icon = row:CreateTexture(nil, "ARTWORK")
    row.Icon:SetSize(22, 22)
    row.Icon:SetPoint("LEFT", 6, 0)
    lane.Lead = lane.Holiday or Event(lane.NameId or lane.IconId) -- what a click on the name opens
    if lane.IconAtlas then
        row.Icon:SetAtlas(lane.IconAtlas)
    else
        local event = lane.Holiday or (lane.IconId and Event(lane.IconId))
        row.Icon:SetTexture(event and event.Icon or 134400)
        row.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    lane.Title = lane.Name or NamePart(lane.NameId, 1) or "?"
    -- the name above the row's middle and its next line below it, apart at any row height; the achievements earned of
    -- the lane's and a mark while one of them is tracked on the name's line, at the column's right
    row.Count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Count:SetPoint("BOTTOMRIGHT", row, "LEFT", labelWidth - 8, 2)
    row.Count:SetJustifyH("RIGHT")
    row.Mark = row:CreateTexture(nil, "OVERLAY")
    row.Mark:SetSize(14, 14)
    row.Mark:SetPoint("RIGHT", row.Count, "LEFT", -2, 0)
    SetMark(row.Mark)
    row.Mark:Hide()
    row.Name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Name:SetPoint("BOTTOMLEFT", row, "LEFT", 38, 1)
    row.Name:SetWidth(labelWidth - 44 - 84) -- room for the count and the mark
    row.Name:SetJustifyH("LEFT")
    row.Name:SetWordWrap(false)
    row.Name:SetText(lane.Title)
    row.Next = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Next:SetPoint("TOPLEFT", row, "LEFT", 38, -2)
    row.Next:SetWidth(labelWidth - 44)
    row.Next:SetJustifyH("LEFT")
    row.Next:SetWordWrap(false)
    row.Note = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.Note:SetPoint("LEFT", labelWidth + 8, 0)
    lane.Row = row
end

-- The lanes shown and their expansion headers; a lane not judged yet (Shown nil) counts as shown
local function ShownCounts()
    local laneCount, headerCount, previous = 0, 0, nil
    for _, lane in ipairs(lanes) do
        if lane.Shown ~= false then
            laneCount = laneCount + 1
            if lane.Expansion ~= previous then
                headerCount, previous = headerCount + 1, lane.Expansion
            end
        end
    end
    return laneCount, headerCount
end

-- The window's height with every row shown at rowHeight
local function FrameHeight(rowHeight)
    local laneCount, headerCount = ShownCounts()
    return chrome + headerCount * headerHeight + math.max(laneCount, 1) * rowHeight
end

-- A header row per expansion: Blizzard's own name for it, over a dark band the hour lines do not cross; the holidays'
-- reads KAF's name for them. In edit mode a click on it tracks or untracks every event under it.
local headers = {} -- [expansion] = frame

local function HeaderOnMouseUp(self, button)
    if editMode and button == "LeftButton" then
        ToggleLanes(self.Expansion)
    end
end

local function HeaderOnEnter(self)
    if not editMode then
        return
    end
    self.Glow:Show()
    GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
    GameTooltip:SetText(self.Text:GetText(), 1, 0.82, 0)
    GameTooltip:AddLine(L["Timeline Click Toggle Expansion"], 0.1, 1, 0.1)
    GameTooltip:Show()
end

local function HeaderOnLeave(self)
    self.Glow:Hide()
    BarOnLeave(self)
end

local function Header(expansion)
    local header = headers[expansion]
    if not header then
        header = CreateFrame("Frame", nil, lanesArea)
        header:SetFrameLevel(lanesArea:GetFrameLevel() + 3)
        header:SetHeight(headerHeight)
        local band = header:CreateTexture(nil, "BACKGROUND")
        band:SetAllPoints()
        band:SetColorTexture(0, 0, 0, 0.6)
        header.Glow = header:CreateTexture(nil, "BORDER")
        header.Glow:SetAllPoints()
        header.Glow:SetColorTexture(1, 0.82, 0, 0.12)
        header.Glow:Hide()
        local line = header:CreateTexture(nil, "BORDER", nil, 1)
        line:SetPoint("BOTTOMLEFT")
        line:SetPoint("BOTTOMRIGHT")
        line:SetHeight(1)
        line:SetColorTexture(1, 0.82, 0, 0.35)
        header.Text = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header.Text:SetPoint("LEFT", 8, 0)
        if expansion == holidayKey then
            header.Text:SetText(L["Holidays"])
        else
            header.Text:SetText(_G["EXPANSION_NAME" .. expansion] or "")
        end
        header.Expansion = expansion
        header:EnableMouse(true)
        header:EnableMouseWheel(true)
        header:SetScript("OnMouseUp", HeaderOnMouseUp)
        header:SetScript("OnEnter", HeaderOnEnter)
        header:SetScript("OnLeave", HeaderOnLeave)
        header:SetScript("OnMouseWheel", Wheel)
        headers[expansion] = header
    end
    return header
end

-- A row too low for two lines shows the name alone, its count beside it
local function SetCompact(row, compact)
    if row.Compact == compact then
        return
    end
    row.Compact = compact
    row.Name:ClearAllPoints()
    row.Count:ClearAllPoints()
    if compact then
        row.Name:SetPoint("LEFT", 38, 0)
        row.Count:SetPoint("RIGHT", row, "LEFT", labelWidth - 8, 0)
    else
        row.Name:SetPoint("BOTTOMLEFT", row, "LEFT", 38, 1)
        row.Count:SetPoint("BOTTOMRIGHT", row, "LEFT", labelWidth - 8, 2)
    end
    row.Icon:SetSize(compact and 18 or 22, compact and 18 or 22)
    row.Next:SetShown(not compact)
end

-- The shown rows top to bottom, a header before each expansion's first shown lane. The rows share the window's height:
-- the height the player last dragged to, or the default, within what the lanes shown allow at their least and most, so
-- lanes that go and come back leave the window as it was; more lanes than that height holds at two lines each turn every
-- row to one line, and only more than it holds at one line grow the window, up to the screen's height. The resize grip's
-- limits follow the number of lanes shown; while it is dragged (its own isActive) the height is the grip's.
local function Layout()
    local screen = UIParent:GetHeight() - 20
    local minHeight = math.min(FrameHeight(compactLaneHeight), screen)
    local maxHeight = math.max(minHeight, math.min(FrameHeight(maxLaneHeight), screen))
    frame:SetResizeBounds(minFrameWidth, minHeight, maxFrameWidth, maxHeight)
    frame.ResizeButton.minHeight, frame.ResizeButton.maxHeight = minHeight, maxHeight -- PanelResizeButtonMixin's own limits
    local wanted = frame.ResizeButton.isActive and frame:GetHeight() or preferredHeight
    local height = math.max(minHeight, math.min(maxHeight, wanted))
    if math.abs(frame:GetHeight() - height) > 0.5 then
        frame:SetHeight(height)
    end
    local laneCount, headerCount = ShownCounts()
    laneHeight = math.max(16, math.min(maxLaneHeight, -- below compactLaneHeight only on a screen too low for the lanes
        math.floor((height - chrome - headerCount * headerHeight) / math.max(laneCount, 1))))
    local compact = laneHeight < minLaneHeight
    for _, header in next, headers do
        header:Hide()
    end
    local y, previous, index = 0, nil, 0
    for _, lane in ipairs(lanes) do
        local row = lane.Row
        if lane.Shown == false then
            row:Hide()
        else
            index = index + 1
            if previous ~= lane.Expansion then
                local header = Header(lane.Expansion)
                header:ClearAllPoints()
                header:SetPoint("TOPLEFT", 0, -y)
                header:SetPoint("TOPRIGHT", 0, -y)
                header:Show()
                y = y + headerHeight
                previous = lane.Expansion
            end
            lane.Top = y
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", 0, -y)
            row:SetHeight(laneHeight)
            SetCompact(row, compact)
            row.Stripe:SetShown(index % 2 == 0)
            row:Show()
            y = y + laneHeight
        end
    end
    lanesArea:SetHeight(math.max(y, 1))
    emptyText:SetShown(index == 0)
end

-- A lane per name group (the part before a colon) of the scheduled events KAF has no row for, after the Curse Surges; on
-- offer (Present) only while the scheduler lists one of its events, so an event whose season ended leaves no lane behind
local schedulerLanes = {} -- [group] = lane
local schedulerLaneCount = 0

local function SyncSchedulerLanes()
    local scheduler = addon.EventReminders.EventScheduler
    local added = false
    for _, lane in next, schedulerLanes do
        lane.Present = false
    end
    scheduler.ForEachOther(function(areaPoiId)
        local name = scheduler.GetName(areaPoiId)
        if not name then
            return
        end
        local group = strtrim(name:match("^(.-):") or name)
        local lane = schedulerLanes[group]
        if not lane then
            local poi = C_AreaPoiInfo.GetAreaPOIInfo(nil, areaPoiId)
            lane = {Expansion = 11, Name = group, IconAtlas = poi and poi.atlasName, Ids = {}, Has = {}}
            lane.Collect = FromScheduler(lane.Ids)
            schedulerLanes[group] = lane
            schedulerLaneCount = schedulerLaneCount + 1
            local anchor = 1
            for i, other in ipairs(lanes) do
                if other.SchedulerAnchor then
                    anchor = i
                end
            end
            tinsert(lanes, anchor + schedulerLaneCount, lane)
            MakeLane(lane)
            added = true
        end
        if not lane.Has[areaPoiId] then
            lane.Has[areaPoiId] = true
            tinsert(lane.Ids, areaPoiId)
        end
        lane.Present = true
    end)
    if added then
        Layout()
    end
end

-- [[ Holidays: the calendar's, from the core's calendar cache that the upcoming-holiday reminders read (Data/EventData.lua),
-- a lane per holiday going on now or starting within the reminders' Days Ahead, under a header of their own on top,
-- the soonest first ]] --

local holidayLanes = {} -- [the lowest id of the holiday's linked ids] = lane

local function HolidayCollect(lane)
    return function(from, to, add)
        local occurrence = lane.Occurrence
        if not occurrence then
            return false
        end
        if occurrence.EndTime > from and occurrence.StartTime < to then
            add(occurrence.StartTime, occurrence.EndTime, "Holiday", nil, lane.Holiday.Id)
        end
        return true
    end
end

local function HolidayOccurrence(event)
    local occurrence = addon.EventData.GetNextEventOccurance(event.Id)
    if occurrence or not event.LinkedEventIds then
        return occurrence
    end
    for _, linkedId in ipairs(event.LinkedEventIds) do
        occurrence = addon.EventData.GetNextEventOccurance(linkedId)
        if occurrence then
            return occurrence
        end
    end
end

local function HolidayKey(event)
    local key = event.Id
    if event.LinkedEventIds then
        for _, linkedId in ipairs(event.LinkedEventIds) do
            key = math.min(key, linkedId)
        end
    end
    return key
end

local function InsertHolidayLane(lane)
    local at = 1
    while lanes[at] and lanes[at].Holiday and lanes[at].Occurrence.StartTime <= lane.Occurrence.StartTime do
        at = at + 1
    end
    tinsert(lanes, at, lane)
end

local function SyncHolidayLanes(now)
    if CalendarFrame and CalendarFrame:IsShown() then
        -- the core's cache waits while Blizzard's calendar is open, so as not to move its month (Data/EventData.lua,
        -- docs/work/2026-12-05-calendar-month-jump); the lanes stay as they are instead of going while it waits
        return
    end
    local ahead = addon.Settings.Get("eventReminders.upcomingCalendarEvents.days") * day
    local added = false
    for _, event in next, addon.Data.Events[KrowiAF.Enum.EventType.Calendar] do
        local occurrence = HolidayOccurrence(event)
        local present = occurrence and occurrence.StartTime and occurrence.EndTime
            and occurrence.EndTime > now and occurrence.StartTime <= now + ahead or false
        local key = HolidayKey(event)
        local lane = holidayLanes[key]
        if present and not lane then
            lane = {Expansion = holidayKey, Name = event.Name, Holiday = event, Occurrence = occurrence}
            lane.Collect = HolidayCollect(lane)
            holidayLanes[key] = lane
            InsertHolidayLane(lane)
            MakeLane(lane)
            added = true
        end
        if lane then -- on offer while any of its linked ids is on or near
            if lane.Stamp ~= now then
                lane.Stamp, lane.Present = now, false
            end
            if present then
                lane.Present, lane.Occurrence = true, occurrence
            end
            lane.Ahead = ahead
        end
    end
    if added then
        Layout()
    end
end

-- [[ Drawing: Render reads what the lanes are (the scheduler's and the holidays' lanes, the toggles, the achievements,
-- each lane's next start) and draws; Draw only draws the hours in view, for the mouse wheel and the resize grip ]] --

local untrackedCount = 0

-- A top bar button as wide as its text, which is longer in some languages
local function FitButton(button, minWidth)
    button:SetWidth(math.max(minWidth, button:GetTextWidth() + 24))
end

function Draw() -- the local declared with the window's state
    local now = source.Now()
    renderNow = now
    pixel = PixelUtil.GetPixelToUIUnitFactor() / lanesArea:GetEffectiveScale()
    local untracked = untrackedCount
    viewStart = now - lead + offset
    local width = lanesArea:GetWidth()
    trackWidth = (width and width > labelWidth and width or frameWidth - 26) - labelWidth -- before the first layout: the inset's width
    for i = 1, barCount do
        bars[i]:Hide()
    end
    barCount = 0
    local inView = now >= viewStart and now < viewStart + span
    DrawGrid(inView and X(now) or nil)
    local noteX = inView and math.max(labelWidth + 8, X(now) + 8) or labelWidth + 8 -- an empty lane's note right of the now line, not under it
    for _, lane in ipairs(lanes) do
        if lane.Shown then
            lane.Bars = 0
            lane.Tones = lane.Tones or {}
            current = lane
            local known, note = lane.Collect(viewStart, viewStart + span, Add)
            local row = lane.Row
            local grey = known and 1 or 0.5 -- a lane with no known times is greyed
            if not lane.Tracked then
                grey = 0.6
            elseif lane.Completed and known then
                grey = 0.75 -- nothing left to earn there
            end
            row.Name:SetTextColor(grey, grey, grey)
            row.Icon:SetDesaturated(not known)
            row.Icon:SetAlpha(lane.Tracked and 1 or 0.45) -- an untracked lane, shown by Show untracked or edit mode, fades
            if lane.Total == 0 then
                row.Count:SetText("")
            elseif lane.Completed then
                row.Count:SetText("|A:common-icon-checkmark:12:12|a " .. lane.Earned .. "/" .. lane.Total)
                row.Count:SetTextColor(0.4, 1, 0.4)
            else
                row.Count:SetText(lane.Earned .. "/" .. lane.Total)
                row.Count:SetTextColor(0.85, 0.85, 0.85)
            end
            row.Mark:SetShown(lane.TrackedAchievements > 0)
            row.Note:ClearAllPoints()
            row.Note:SetPoint("LEFT", noteX, 0)
            if not known then
                row.Note:SetText(note or L["Timeline Not Known"])
            elseif lane.Bars == 0 then
                row.Note:SetText(note or L["Timeline Nothing In View"])
            else
                row.Note:SetText("")
            end
        end
    end
    current = nil
    if showUntracked then
        untrackedButton:SetText(L["Timeline Hide Untracked"])
    else
        untrackedButton:SetText(untracked > 0 and L["Timeline Show Untracked Count"]:K_ReplaceVars({count = untracked}) or L["Timeline Show Untracked"])
    end
    untrackedButton:SetEnabled(not editMode and (showUntracked or untracked > 0)) -- edit mode shows them anyway
    completedButton:SetText(hideCompleted and L["Timeline Show Completed"] or L["Timeline Hide Completed"])
    editButton:SetText(editMode and L["Timeline Done"] or L["Timeline Edit"])
    FitButton(untrackedButton, 160)
    FitButton(completedButton, 124)
    FitButton(editButton, 80)
    if editMode then
        hintText:SetText(L["Timeline Edit Hint"])
        hintText:SetTextColor(1, 0.82, 0)
    else
        hintText:SetText(L["Timeline Hint"])
        hintText:SetTextColor(0.5, 0.5, 0.5)
    end
    emptyText:SetText(anyOnOffer and L["Timeline Nothing To Show"] or L["Timeline Nothing Coming"])
    if inView then
        local x = Snap(X(now))
        nowLine:SetWidth(2 * pixel)
        nowLine:ClearAllPoints()
        nowLine:SetPoint("TOP", axis, "TOPLEFT", x - labelWidth, 0)
        nowLine:SetPoint("BOTTOM", lanesArea, "BOTTOMLEFT", x, 0)
        nowLabel:ClearAllPoints()
        nowLabel:SetPoint("BOTTOMLEFT", axis, "BOTTOMLEFT", x - labelWidth + 4, 5)
        nowLabel:SetText(L["Timeline Now At"]:K_ReplaceVars({time = Clock(now)}))
        shade:SetPoint("BOTTOMRIGHT", lanesArea, "BOTTOMLEFT", x, 0)
    end
    nowLine:SetShown(inView)
    nowLabel:SetShown(inView)
    shade:SetShown(inView)
    nowButton:SetShown(offset > 0)
    weekText:SetText(WeekText(now))
end

-- A miss waiting for its second check gets it on time, not at the ticker's next 30 s; one more second, since the
-- realm's clock counts whole seconds
local function ConfirmDue()
    confirmTimer = nil
    Render()
end

function ScheduleConfirm(pending)
    if pending and not confirmTimer and frame:IsShown() then
        confirmTimer = C_Timer.NewTimer(confirmAfter + 1, ConfirmDue)
    end
end

function Render() -- the local declared with the window's state
    local now = source.Now()
    renderNow = now
    SyncSchedulerLanes()
    SyncHolidayLanes(now)
    local laneChanged
    laneChanged, untrackedCount = UpdateTracking()
    if laneChanged then
        Layout()
    end
    local _, pending = CheckEnded(lanes, now)
    for _, lane in ipairs(lanes) do
        if lane.Shown then
            ShowNext(lane, now)
        end
    end
    Draw()
    ScheduleConfirm(pending)
end

-- The game's vignette update while the window is shown: a boss gone or back shows at once; a draw only when the
-- check changed something. A loading screen is arriving again: the bosses seen alive are forgotten until seen anew.
local function OnEvent(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        wipe(seenUp)
        return
    end
    local changed, pending = CheckEnded(lanes, source.Now())
    if changed then
        Render()
    else
        ScheduleConfirm(pending)
    end
end

local function MakeLegend()
    local x = 14
    for i = 1, addon.Util.IsMainline and #legendOrder or 1 do
        local style = kinds[legendOrder[i]]
        local swatch = frame:CreateTexture(nil, "OVERLAY")
        swatch:SetSize(14, style.Height == 8 and 6 or 10)
        swatch:SetPoint("LEFT", frame, "BOTTOMLEFT", x, 15)
        swatch:SetColorTexture(unpack(style.Color))
        local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", swatch, "RIGHT", 6, 0)
        text:SetText(style.Legend)
        x = x + 14 + 6 + text:GetStringWidth() + 22
    end
    hintText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall") -- its text and colour set by Render
    hintText:SetPoint("RIGHT", frame, "BOTTOMRIGHT", -28, 15)
end

local relayoutPending
local function Relayout() -- once per frame while the window is being resized
    relayoutPending = nil
    Layout()
    Draw()
end

-- [[ Where the window is and how big: remembered per profile (Options.lua declares the settings), its place as its top
-- centre against the screen's, so the default stays centred whatever the screen's width ]] --

local function Round(v)
    return math.floor(v + 0.5)
end

local function PlaceFrame()
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "TOP", addon.Settings.Get("eventReminders.timeline.offsetX"), addon.Settings.Get("eventReminders.timeline.offsetY"))
end

-- After a move or a resize: the place the player left it at, and the width and the height they dragged to; anchored
-- again by its top centre, which keeps it where it is
local function SaveFrame()
    local left, top, width = frame:GetLeft(), frame:GetTop(), frame:GetWidth()
    if not left or not top then
        return
    end
    addon.Settings.Set("eventReminders.timeline.offsetX", Round(left + width / 2 - UIParent:GetWidth() / 2))
    addon.Settings.Set("eventReminders.timeline.offsetY", Round(top - UIParent:GetHeight()))
    addon.Settings.Set("eventReminders.timeline.width", Round(width))
    addon.Settings.Set("eventReminders.timeline.height", Round(preferredHeight))
    PlaceFrame()
end

local function OnDragStop()
    frame:StopMovingOrSizing()
    frame:SetUserPlaced(false) -- the settings remember it, per profile, not the game's layout cache
    SaveFrame()
end

local function Make()
    frame = CreateFrame("Frame", "KrowiAF_EventTimeline", UIParent, "ButtonFrameTemplate")
    preferredHeight = addon.Settings.Get("eventReminders.timeline.height")
    frame:SetSize(addon.Settings.Get("eventReminders.timeline.width"), preferredHeight)
    frame:SetResizable(true)
    PlaceFrame()
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", OnDragStop)
    frame:SetTitle(L["Event Timeline"])
    frame:SetPortraitToAsset("Interface\\Icons\\INV_Misc_PocketWatch_01")
    frame:Hide()

    weekText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    weekText:SetPoint("TOPLEFT", 66, -38) -- its right end up to the top bar's buttons, once they are made
    weekText:SetJustifyH("LEFT")
    weekText:SetWordWrap(false)

    -- the top bar's buttons, right to left; the template's OnLeave hides GameTooltip whoever owns it (the Data Manager's
    -- tabs), so none of them keeps it
    local function TopButton(width, anchor, onClick)
        local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        button:SetSize(width, 22)
        if anchor then
            button:SetPoint("RIGHT", anchor, "LEFT", -6, 0)
        else
            button:SetPoint("TOPRIGHT", -10, -32)
        end
        button:SetScript("OnEnter", nil)
        button:SetScript("OnLeave", nil)
        button:SetScript("OnClick", onClick)
        return button
    end
    editButton = TopButton(80, nil, function()
        editMode = not editMode
        for _, lane in ipairs(lanes) do
            PlaceHit(lane.Row)
        end
        Render()
    end)
    untrackedButton = TopButton(160, editButton, function()
        showUntracked = not showUntracked
        addon.Settings.Set("eventReminders.timeline.showUntracked", showUntracked)
        Render()
    end)
    completedButton = TopButton(124, untrackedButton, function()
        hideCompleted = not hideCompleted
        addon.Settings.Set("eventReminders.timeline.hideCompleted", hideCompleted)
        Render()
    end)
    nowButton = TopButton(72, completedButton, function()
        offset = 0
        Draw()
    end)
    nowButton:SetText(L["Timeline Now"])
    FitButton(nowButton, 72)
    weekText:SetPoint("RIGHT", nowButton, "LEFT", -8, 0) -- the Now button's place, shown or not

    body = CreateFrame("Frame", nil, frame.Inset)
    body:SetPoint("TOPLEFT", 8, -6)
    body:SetPoint("BOTTOMRIGHT", -8, 6)

    axis = CreateFrame("Frame", nil, body)
    axis:SetPoint("TOPLEFT", labelWidth, 0)
    axis:SetPoint("TOPRIGHT")
    axis:SetHeight(axisHeight)

    lanesArea = CreateFrame("Frame", nil, body)
    lanesArea:SetPoint("TOPLEFT", 0, -axisHeight)
    lanesArea:SetPoint("TOPRIGHT", 0, -axisHeight)
    lanesArea:SetHeight(#lanes * laneHeight)
    lanesArea.Grid = CreateFrame("Frame", nil, lanesArea)
    lanesArea.Grid:SetAllPoints()
    lanesArea.Grid:SetFrameLevel(lanesArea:GetFrameLevel() + 2)
    lanesArea:EnableMouseWheel(true)
    lanesArea:SetScript("OnMouseWheel", Wheel)
    emptyText = body:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    emptyText:SetPoint("TOP", lanesArea, "TOP", 0, -40)
    emptyText:Hide() -- its text set by Draw

    -- the resize grip; the window's own OnSizeChanged first, which the grip's Init wraps
    frame:SetScript("OnSizeChanged", function(_, _, height)
        if frame.ResizeButton and frame.ResizeButton.isActive then -- the player drags: the height to come back to
            preferredHeight = height
        end
        if frame:IsShown() and not relayoutPending then
            relayoutPending = true
            C_Timer.After(0, Relayout)
        end
    end)
    frame.ResizeButton = CreateFrame("Button", nil, frame, "PanelResizeButtonTemplate")
    frame.ResizeButton:SetPoint("BOTTOMRIGHT", -4, 4)
    frame.ResizeButton:SetFrameLevel(frame:GetFrameLevel() + 600) -- above the border's own levels
    frame.ResizeButton:Init(frame, minFrameWidth, FrameHeight(minLaneHeight), maxFrameWidth, FrameHeight(maxLaneHeight))
    frame.ResizeButton:HookScript("OnMouseUp", SaveFrame) -- after the grip's own, which ends the sizing

    if addon.Util.IsMainline then
        lanes = RetailLanes()
    end
    for _, lane in ipairs(lanes) do
        MakeLane(lane)
    end
    Layout()

    overlay = CreateFrame("Frame", nil, body)
    overlay:SetAllPoints()
    overlay:SetFrameLevel(lanesArea:GetFrameLevel() + 20)
    shade = overlay:CreateTexture(nil, "ARTWORK")
    shade:SetPoint("TOPLEFT", lanesArea, "TOPLEFT", labelWidth, 0)
    shade:SetColorTexture(0, 0, 0, 0.45)
    nowLine = overlay:CreateTexture(nil, "OVERLAY")
    nowLine:SetWidth(2)
    nowLine:SetColorTexture(1, 0.82, 0, 0.95)
    nowLabel = axis:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")

    MakeLegend()

    frame:SetScript("OnShow", function()
        showUntracked = addon.Settings.Get("eventReminders.timeline.showUntracked")
        hideCompleted = addon.Settings.Get("eventReminders.timeline.hideCompleted")
        if editMode then -- Edit is for a short pick: every open starts without it
            editMode = false
            for _, lane in ipairs(lanes) do
                PlaceHit(lane.Row)
            end
        end
        addon.Gui.EventReminderAlertSystem:HoldBack(true) -- the pop-ups wait while the timeline shows the same events
        if addon.Util.IsMainline then -- Blizzard's event scheduler is Retail's
            addon.EventReminders.EventScheduler.EnsureData()
            addon.EventReminders.EventScheduler.KeepOthers() -- Blizzard's scheduled events KAF has no row for, for lanes of their own
        end
        Render()
        ticker = C_Timer.NewTicker(30, Render)
        if addon.Util.IsMainline then -- the Curse Surges' bosses: heard only while the window is shown
            frame:RegisterEvent("VIGNETTES_UPDATED")
            frame:RegisterEvent("PLAYER_ENTERING_WORLD")
        end
    end)
    frame:SetScript("OnEvent", OnEvent)
    frame:SetScript("OnHide", function()
        if ticker then
            ticker:Cancel()
            ticker = nil
        end
        if confirmTimer then
            confirmTimer:Cancel()
            confirmTimer = nil
        end
        if addon.Util.IsMainline then -- as OnShow registers them: Mists has no VIGNETTES_UPDATED, and unregistering it raises
            frame:UnregisterEvent("VIGNETTES_UPDATED")
            frame:UnregisterEvent("PLAYER_ENTERING_WORLD")
        end
        wipe(seenUp) -- closed, the window sees nothing: its next open may come after the player left and came back
        addon.Gui.EventReminderAlertSystem:HoldBack(false) -- the pop-ups that waited show now
    end) -- a bar under the mouse hides its own tooltip in its OnLeave
    frame.CloseButton:SetScript("OnClick", function() frame:Hide() end) -- a plain hide, not the panel manager's HideUIPanel, as every KAF window
    addon.Gui:RegisterFrameForClosing(frame)
end

function timeline.Toggle()
    if not frame then
        Make()
    end
    frame:SetShown(not frame:IsShown())
end

-- The entry points' open: shown, and in front when it was already
function timeline.Open()
    if not frame then
        Make()
    end
    frame:Show()
    frame:Raise()
end

function timeline.IsShown()
    return frame ~= nil and frame:IsShown()
end

-- The options' resets: at once while the window is made, else at its first open, which reads the settings
function timeline.ResetPosition()
    addon.Settings.Reset("eventReminders.timeline.offsetX")
    addon.Settings.Reset("eventReminders.timeline.offsetY")
    if frame then
        PlaceFrame()
    end
end

function timeline.ResetSize()
    addon.Settings.Reset("eventReminders.timeline.width")
    addon.Settings.Reset("eventReminders.timeline.height")
    if frame then
        preferredHeight = addon.Settings.Get("eventReminders.timeline.height")
        frame:SetWidth(addon.Settings.Get("eventReminders.timeline.width"))
        Layout()
        if frame:IsShown() then
            Draw()
        end
    end
end

-- At the feature's start: the slash command, which makes the window when it first opens
function timeline.Load()
    SLASH_KAFTIMELINE1 = "/kaftimeline"
    SlashCmdList.KAFTIMELINE = timeline.Toggle
end

-- [[ For the suites ]] --

-- The timeline suite (Tests/Timeline.lua): a model of the clock and the region in place of the game's; nil for the game
-- again
-- The timeline suite's early end scenario: forgets the surges seen over this session
function timeline.ClearEndedForTest()
    wipe(endedAt)
    wipe(missingSince)
    wipe(seenUp)
end

function timeline.UseSourceForTest(model)
    source = model or game
end

-- What the window holds, for the suite to read and to drive through its frames' own scripts, as the player's clicks do;
-- nil until the window is made. A snapshot: read it again after each change.
function timeline.ReadForTest()
    if not frame then
        return
    end
    return {Frame = frame, Lanes = lanes, Bars = bars, BarCount = barCount, Headers = headers, EditButton = editButton,
        UntrackedButton = untrackedButton, CompletedButton = completedButton, EditMode = editMode, Render = Render,
        FrameHeight = FrameHeight}
end

-- The rows laid out for a window height, as a drag of the grip to it leaves them, without saving it; nil for the
-- remembered height again
function timeline.SetHeightForTest(height)
    preferredHeight = height or addon.Settings.Get("eventReminders.timeline.height")
    Layout()
    Draw()
end

-- Place, size and the two toggles read from the settings again, as the window's first open reads them: the suite puts
-- the player's own back
function timeline.ApplySettingsForTest()
    PlaceFrame()
    frame:SetWidth(addon.Settings.Get("eventReminders.timeline.width"))
    showUntracked = addon.Settings.Get("eventReminders.timeline.showUntracked")
    hideCompleted = addon.Settings.Get("eventReminders.timeline.hideCompleted")
    timeline.SetHeightForTest(nil)
    if frame:IsShown() then
        Render()
    end
end

-- The lanes of the holidays and of the scheduled events KAF has no row for dropped, so the next Render makes them again
-- from what the game lists, not what a fixture listed
function timeline.DropLanesForTest()
    for i = #lanes, 1, -1 do
        local lane = lanes[i]
        if lane.Holiday or schedulerLanes[lane.Name or ""] == lane then
            lane.Row:Hide()
            tremove(lanes, i)
        end
    end
    wipe(schedulerLanes)
    wipe(holidayLanes)
    schedulerLaneCount = 0
    Layout()
end