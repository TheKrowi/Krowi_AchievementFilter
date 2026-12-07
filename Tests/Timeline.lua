local addonName, addon = ...
addon.Tests.Timeline = {}
local timelineTests = addon.Tests.Timeline

-- The event timeline (Features/EventReminders/Timeline/Timeline.lua; docs/work/2026-12-05-event-timeline). The scenarios
-- open the real window and read what its lanes, rows, bars and buttons show, through the window's test seam
-- (ReadForTest), and drive it through its frames' own scripts, as the player's clicks do. The clock and the region reach
-- the window, the fixed schedules (Features/EventReminders/Data/EventSchedules.lua) and Blizzard's event scheduler
-- (Features/EventReminders/Data/EventScheduler.lua, on the events suite's fixture plus a scheduled event KAF has no row
-- for) through models in place of the game (UseSourceForTest), so the bars are the same in game and headlessly. Each
-- scenario opens the window anew with every toggle of its lanes on, Show untracked and Hide completed off and the
-- remembered height; the player's own come back after the run.
-- Kind:
--   Lanes: the lanes KAF ships, top to bottom, as "<expansion>:<the event id that names it>"; "none" on Mists, which
--     has the holidays alone
--   LeftOut: whether a lane holds an event of the eight families whose times are not confirmed (Decision 2): Theater
--     Troupe, Dreamsurges, Researchers Under Fire, Fyrakk Assaults, the Primal Storms, Grand Hunts, the covenant and the
--     N'Zoth assaults
--   Bars: the bars of the lane named by Lane: "<n> bars: <kind> <event> <start>..<end>" for the first two by start, in
--     seconds from now, "dim" for an untracked event's
--   Other: the lane after the Curse Surges made for the scheduled event KAF has no row for, its name and its bars
--   Holiday: a holiday going on, through a model of the core's calendar cache that only the headless runner has (SKIP
--     in game: test code cannot put a fixture calendar in place of the game's, and never opens Blizzard's calendar)
--   Untrack: the lane's bars by event before and after its event Event is untracked
--   Edit: in edit mode a click on a bar of Event, on the lane's name, or on the header of Expansion, then a second one
--   ShowUntracked: the lane with every toggle off, then Show untracked clicked twice
--   HideCompleted: Hide completed clicked twice: whether the lanes whose achievements are all earned go and come back
--   Counts: whether each lane's achievement count shows what its categories hold for the character
--   Rows: two lines or one per row at the height that gives each row 36, and a pixel less
--   Toggles: Show untracked and Hide completed set in the settings, edit mode on, the window closed and opened
--   Place: what a drag's end saves
--   Resets: Reset Position and Reset Size after another place and size
--   EntryPoints: the ways to the window of Decision 1 with the feature on: the side buttons' menu entry, the options'
--     three buttons, /kaftimeline, the achievement window's button, the minimap icon's Shift + Left click and its
--     tooltip line
--   Pins: Shift + Left click on Curse Surge bars, the lane's name, a lane without places and in edit mode: the point
--     each would pin, through a stand-in for the guides' waypoint actions (docs/work/2026-12-06-timeline-map-pins)
--   EarlyEnd: a Curse Surge over before its scheduled end, seen on the island by its boss's vignette or by its rewards
--     claimed, through models of the island, the vignette and the clock (docs/work/2026-12-06-curse-surge-early-end)
--   EntryPointsOff: the same with the feature off (headless: a boot with Event reminders off; SKIP in game while on)
-- After the scenarios the game runs steps of its own, the /kevutest way (below).

local now = 1800000100 -- 2027-01-15 08:01:40 UTC: the events suite's Curse Surge fixture's start, plus 100 s
local europe = 3 -- GetCurrentRegion
local untilReset = 417500 -- Europe's weekly reset after now: 2027-01-20 04:00 UTC
local otherPoi = 99001 -- a scheduled event KAF has no row for
local otherName = "Test Rift: Northern Shore"
local poiNames = {[8936] = "Curse Surge: The Looming Mutagenitor", [8937] = "Curse Surge: Siege at the Whispering Marsh",
    [8938] = "Curse Surge: The Broodmother's Nest", [8939] = "Curse Surge: Mlurkkr Massacre", [8940] = "Curse Surge: The Malformed Leviathan",
    [otherPoi] = otherName}
local leftOut = {7943, 7553, 7459, 7471, 7221, 7342, 6989, 6486} -- one event of each family Decision 2 leaves out
local fixedLanes = "11:8936 9:5592 9:5323 9:4987 9:4731 9:7104 7:5964 6:5175"
local windowKeys = {"eventReminders.timeline.offsetX", "eventReminders.timeline.offsetY", "eventReminders.timeline.width",
    "eventReminders.timeline.height", "eventReminders.timeline.showUntracked", "eventReminders.timeline.hideCompleted"}

timelineTests.Scenarios = {
    {Name = "lanes", Kind = "Lanes", RetailOnly = true,
        Recorded = fixedLanes, Target = fixedLanes},
    {Name = "classic-holidays-only", Kind = "Lanes", ClassicOnly = true,
        Recorded = "none", Target = "none"},
    {Name = "left-out", Kind = "LeftOut",
        Recorded = "none of 8", Target = "none of 8"},
    -- a fixed schedule: Siege on Dragonbane Keep, every two hours, Europe's on even hours
    {Name = "bars-schedule", Kind = "Bars", Lane = 7104, RetailOnly = true,
        Recorded = "12 bars: Active 7104 -100..3500, Active 7104 7100..10700", Target = "12 bars: Active 7104 -100..3500, Active 7104 7100..10700"},
    -- a fixed rotation: the Faction Assaults, one zone further each cycle
    {Name = "bars-rotation", Kind = "Bars", Lane = 5964, RetailOnly = true,
        Recorded = "2 bars: Active 5964 -14500..10700, Active 5973 53900..79100", Target = "2 bars: Active 5964 -14500..10700, Active 5973 53900..79100"},
    -- Blizzard's event scheduler: the Curse Surges of the fixture
    {Name = "bars-scheduler", Kind = "Bars", Lane = 8936, RetailOnly = true,
        Recorded = "10 bars: Scheduler 8938 -100..1728, Scheduler 8936 1700..3528", Target = "10 bars: Scheduler 8938 -100..1728, Scheduler 8936 1700..3528"},
    -- the soup's computed times (Features/EventReminders/Data/CustomWidgetEventTimers.lua FeastSchedule)
    {Name = "bars-soup", Kind = "Bars", Lane = 4731, RetailOnly = true,
        Recorded = "17 bars: Active 4731 -3700..-2800, Active 4731 1700..2600", Target = "17 bars: Active 4731 -3700..-2800, Active 4731 1700..2600"},
    {Name = "bars-other", Kind = "Other", RetailOnly = true,
        Recorded = "Test Rift: 4 bars: Scheduler 99001 3500..5300, Scheduler 99001 10700..12500", Target = "Test Rift: 4 bars: Scheduler 99001 3500..5300, Scheduler 99001 10700..12500"},
    {Name = "bars-holiday", Kind = "Holiday",
        Recorded = "the holiday on top under Holidays: 1 bars: Holiday 141 -86400..432000", Target = "the holiday on top under Holidays: 1 bars: Holiday 141 -86400..432000"},
    {Name = "untrack-one", Kind = "Untrack", Lane = 5964, Event = 5964, RetailOnly = true,
        Recorded = "before 5964,5973; 5964 untracked: 5973; the lane shown", Target = "before 5964,5973; 5964 untracked: 5973; the lane shown"},
    {Name = "edit-bar", Kind = "Edit", On = "Bar", Lane = 5964, Event = 5964, RetailOnly = true,
        Recorded = "first click: 5964 off, its bar dim; second click: 5964 on, its bar lit", Target = "first click: 5964 off, its bar dim; second click: 5964 on, its bar lit"},
    {Name = "edit-lane", Kind = "Edit", On = "Lane", Lane = 5964, RetailOnly = true,
        Recorded = "first click: 6 of 6 off; second click: 0 of 6 off", Target = "first click: 6 of 6 off; second click: 0 of 6 off"},
    {Name = "edit-expansion", Kind = "Edit", On = "Expansion", Expansion = 9, RetailOnly = true,
        Recorded = "first click: 5 of 5 off; second click: 0 of 5 off", Target = "first click: 5 of 5 off; second click: 0 of 5 off"},
    {Name = "show-untracked", Kind = "ShowUntracked", Lane = 7104, RetailOnly = true,
        Recorded = "untracked: the lane hidden, the button enabled; Show untracked: the lane shown, 12 of 12 bars dim, saved true; again: the lane hidden, 0 of 0 bars dim, saved false", Target = "untracked: the lane hidden, the button enabled; Show untracked: the lane shown, 12 of 12 bars dim, saved true; again: the lane hidden, 0 of 0 bars dim, saved false"},
    {Name = "hide-completed", Kind = "HideCompleted",
        Recorded = "the completed hidden, the others shown, saved true; again: all shown", Target = "the completed hidden, the others shown, saved true; again: all shown"},
    {Name = "achievement-counts", Kind = "Counts", RetailOnly = true,
        Recorded = "8 of 8 match", Target = "8 of 8 match"},
    {Name = "row-lines", Kind = "Rows", RetailOnly = true,
        Recorded = "at 36 a row: two lines; a pixel less: one line", Target = "at 36 a row: two lines; a pixel less: one line"},
    {Name = "remembered-toggles", Kind = "Toggles",
        Recorded = "Show untracked on, Hide completed on, edit mode off", Target = "Show untracked on, Hide completed on, edit mode off"},
    {Name = "remembered-place", Kind = "Place",
        Recorded = "a drag's end saves the place: yes, the width: yes, the height kept", Target = "a drag's end saves the place: yes, the width: yes, the height kept"},
    {Name = "resets", Kind = "Resets",
        Recorded = "moved and sized: yes; Reset Position: the default place; Reset Size: the default size", Target = "moved and sized: yes; Reset Position: the default place; Reset Size: the default size"},
    -- docs/work/2026-12-06-timeline-map-pins: Shift + Left click on the surge going on (8938) gives its area POI, on one to
    -- come (8936) a map pin at its place, on the lane's name what its second line names, the one going on; a lane without
    -- places (Siege on Dragonbane Keep) and edit mode give none. The lane's name gave the next to start (8936) until Krowi's
    -- look (2026-12-06)
    {Name = "map-pins", Kind = "Pins", RetailOnly = true,
        Recorded = "going on: poi 8938 2512 45.2,28.6 The Broodmother's Nest; to come: pin 2512 26.7,64.8 The Looming Mutagenitor; lane: poi 8938 2512 45.2,28.6 The Broodmother's Nest; no place: none; edit mode: none",
        Target = "going on: poi 8938 2512 45.2,28.6 The Broodmother's Nest; to come: pin 2512 26.7,64.8 The Looming Mutagenitor; lane: poi 8938 2512 45.2,28.6 The Broodmother's Nest; no place: none; edit mode: none"},
    -- docs/work/2026-12-06-curse-surge-early-end: The Broodmother's Nest (8938) going on, 500 s after its start: on the
    -- island with its boss up, then gone, then the island left; away from the island without having seen it; its rewards
    -- claimed; and on the island 200 s after its start, inside the start countdown's margin. The line names the surge it
    -- shows (8938, or 8936, the next); the bars of 8938 lit, faded or checked; the name's Shift click pins. Before the
    -- change every step gave "line 8938, 8938 lit, pin 8938". A boss missing on one check, as on arriving before the
    -- island's vignettes are in, ended the surge for the session until docs/work/2026-12-06-curse-surge-early-end's
    -- follow-up: now it takes two checks 30 s apart (Krowi, 2026-12-06). A surge with its rewards claimed was over and
    -- checked ("claimed: line 8936, 8938 checked, pin 8936") until the probe showed the game sets that flag on every
    -- running occurrence of a surge whose reward the player already has; Krowi: what counts is whether the occurrence is
    -- still on, so the flag says nothing now. Since docs/work/2026-12-07-surge-end-delay a boss the window saw alive
    -- and then misses is gone at once: "boss gone, first check" and "missing again" (after "back") end the surge
    {Name = "early-end", Kind = "EarlyEnd", RetailOnly = true,
        Recorded = "boss up: line 8938, 8938 lit, pin 8938; boss gone, first check: line 8936, 8938 faded+lit, pin 8936; boss gone: line 8936, 8938 faded+lit, pin 8936; left the island: line 8936, 8938 faded+lit, pin 8936; away, not seen: line 8938, 8938 lit, pin 8938; claimed: line 8938, 8938 lit, pin 8938; within 5 min: line 8938, 8938 lit, pin 8938; missing once: line 8938, 8938 lit, pin 8938; back: line 8938, 8938 lit, pin 8938; missing again: line 8936, 8938 faded+lit, pin 8936",
        Target = "boss up: line 8938, 8938 lit, pin 8938; boss gone, first check: line 8936, 8938 faded+lit, pin 8936; boss gone: line 8936, 8938 faded+lit, pin 8936; left the island: line 8936, 8938 faded+lit, pin 8936; away, not seen: line 8938, 8938 lit, pin 8938; claimed: line 8938, 8938 lit, pin 8938; within 5 min: line 8938, 8938 lit, pin 8938; missing once: line 8938, 8938 lit, pin 8938; back: line 8938, 8938 lit, pin 8938; missing again: line 8936, 8938 faded+lit, pin 8936"},
    -- docs/work/2026-12-07-surge-end-delay: how soon the window shows the surge over. Before the change it saw only its
    -- own 30 s draws and ended a surge on a second miss 30 s after the first, so 30 to 60 s after the kill with the
    -- window open. Target (Krowi, 2026-12-07, "(1) At once"): over at once when the window saw the boss alive or the
    -- game lists the island's other vignettes; the 30 s second check only on arriving; an end taken back if the boss shows.
    -- Leaving the island or a loading screen counts as arriving again (the code review, 2026-12-07)
    {Name = "fast-end", Kind = "FastEnd", RetailOnly = true,
        Recorded = "seen up: line 8938, 8938 lit, pin 8938; killed, vignette update: line 8936, 8938 faded+lit, pin 8936; killed, 20 s on: line 8936, 8938 faded+lit, pin 8936; opened after the kill: line 8936, 8938 faded+lit, pin 8936; arriving: line 8938, 8938 lit, pin 8938; arriving, 31 s on: line 8936, 8938 faded+lit, pin 8936; boss back: line 8938, 8938 lit, pin 8938; left the island: line 8938, 8938 lit, pin 8938; back, nothing listed: line 8938, 8938 lit, pin 8938; seen up again: line 8938, 8938 lit, pin 8938; after a loading screen: line 8938, 8938 lit, pin 8938",
        Target = "seen up: line 8938, 8938 lit, pin 8938; killed, vignette update: line 8936, 8938 faded+lit, pin 8936; killed, 20 s on: line 8936, 8938 faded+lit, pin 8936; opened after the kill: line 8936, 8938 faded+lit, pin 8936; arriving: line 8938, 8938 lit, pin 8938; arriving, 31 s on: line 8936, 8938 faded+lit, pin 8936; boss back: line 8938, 8938 lit, pin 8938; left the island: line 8938, 8938 lit, pin 8938; back, nothing listed: line 8938, 8938 lit, pin 8938; seen up again: line 8938, 8938 lit, pin 8938; after a loading screen: line 8938, 8938 lit, pin 8938"},
    -- docs/work/2026-12-07-timeline-vignettes-mists: the window's hide and show scripts, each called under pcall, since
    -- the game hands a script's error to the error handler, not to whoever hid the window. Mists has no
    -- VIGNETTES_UPDATED: the hide script unregistered it on every client, which raised there ("hide: Attempt to
    -- unregister unknown event "VIGNETTES_UPDATED"; show: ok" before the fix)
    {Name = "show-hide", Kind = "ShowHide", RetailOnly = true,
        Recorded = "hide: ok; show: ok", Target = "hide: ok; show: ok"},
    {Name = "show-hide-classic", Kind = "ShowHide", ClassicOnly = true,
        Recorded = "hide: ok; show: ok", Target = "hide: ok; show: ok"},
    {Name = "entry-points", Kind = "EntryPoints",
        Recorded = "menu opens, options three, slash toggles, button made, icon opens, tooltip line", Target = "menu opens, options three, slash toggles, button made, icon opens, tooltip line"},
    {Name = "entry-points-off", Kind = "EntryPointsOff",
        Recorded = "menu no side buttons, options disabled, slash none, button none, icon none, tooltip none", Target = "menu no side buttons, options disabled, slash none, button none, icon none, tooltip none"},
}

-- [[ The models of the game the window and its sources read ]] --

local shiftDown = false -- the map pins' scenario holds Shift
local clockOffset, onIsland, bossUp = 0, false, true -- the early end scenarios move the clock and stand on The Coiled Isle
local othersListed = false -- the fast end scenario: the game lists other vignettes on the island, so its vignettes are in
local timelineSource = {
    Now = function() return now + clockOffset end,
    Region = function() return europe end,
    ShiftDown = function() return shiftDown end,
    OnMap = function(mapId) return onIsland and mapId == 2512 end,
    BossUp = function() return bossUp, othersListed end,
    MapName = function() return "The Coiled Isle" end,
}

local schedulesSource = {
    Region = function() return europe end,
    SecondsUntilWeeklyReset = function() return untilReset end,
    Learned = function() return nil end,
    QuestDone = function() return true end,
    Now = function() return now end,
}

-- The events suite's Curse Surge fixture, and four occurrences of an event KAF has no row for, two hours apart
local schedulerSource = {
    Available = function() return true end,
    HasData = function() return true end,
    GetScheduledEvents = function()
        local list = addon.Tests.Events.Fixture()
        for i = 0, 3 do
            local start = now + 3500 + i * 7200
            tinsert(list, {areaPoiID = otherPoi, eventKey = "timeline-other-" .. i, startTime = start, endTime = start + 1800, duration = 1800})
        end
        return list
    end,
    RequestEvents = function() end,
    InCombat = function() return false end,
    MapShown = function() return false end,
    Now = function() return now end,
    PoiName = function(id) return poiNames[id] end,
    Report = function() end,
}

local function UseModels(on)
    local eventReminders = addon.EventReminders
    eventReminders.Timeline.UseSourceForTest(on and timelineSource or nil)
    eventReminders.EventSchedules.UseSourceForTest(on and schedulesSource or nil)
    eventReminders.EventScheduler.UseSourceForTest(on and schedulerSource or nil)
end

-- [[ Reading the window ]] --

local function State()
    return addon.EventReminders.Timeline.ReadForTest()
end

local function TrackKey(event)
    local eventType = KrowiAF.Enum.EventType
    if event.Type == eventType.Calendar then
        return "eventReminders.calendarEvents"
    elseif event.Type == eventType.Widget then
        return "eventReminders.widgetEvents"
    end
    return "eventReminders.worldEvents"
end

local function SetLaneTracked(lane, value)
    for _, entry in ipairs(lane.Entries) do
        for _, event in ipairs(entry.Events) do
            addon.Settings.SetEntry(TrackKey(event), event.Id, value)
        end
    end
end

local function LaneOf(state, nameId)
    for _, lane in ipairs(state.Lanes) do
        if lane.NameId == nameId then
            return lane
        end
    end
end

local function BarsOf(state, lane)
    local found = {}
    for i = 1, state.BarCount do
        local bar = state.Bars[i]
        if bar.Lane == lane and bar:IsShown() then
            tinsert(found, bar)
        end
    end
    sort(found, function(a, b)
        if a.Start ~= b.Start then
            return a.Start < b.Start
        end
        return (a.EventId or 0) < (b.EventId or 0)
    end)
    return found
end

local function DescribeBars(bars)
    if #bars == 0 then
        return "no bars"
    end
    local parts = {}
    for i = 1, math.min(2, #bars) do
        local bar = bars[i]
        tinsert(parts, ("%s%s %d..%d%s"):format(bar.Kind, bar.EventId and (" " .. bar.EventId) or "", bar.Start - now, bar.End - now,
            bar.On and "" or " dim"))
    end
    return ("%d bars: %s"):format(#bars, table.concat(parts, ", "))
end

-- The events of the lane's bars, each once, in order of their first bar
local function BarEvents(bars)
    local ids, has = {}, {}
    for _, bar in ipairs(bars) do
        local id = bar.EventId or 0
        if not has[id] then
            has[id] = true
            tinsert(ids, tostring(id))
        end
    end
    return #ids > 0 and table.concat(ids, ",") or "none"
end

local function Click(frame, script, button)
    frame:GetScript(script)(frame, button)
end

local function EntriesOff(lanes)
    local off, total = 0, 0
    for _, lane in ipairs(lanes) do
        for _, entry in ipairs(lane.Entries) do
            total = total + 1
            local on = false
            for _, event in ipairs(entry.Events) do
                on = on or addon.Settings.GetEntry(TrackKey(event), event.Id)
            end
            if not on then
                off = off + 1
            end
        end
    end
    return off, total
end

-- The count a lane's row shows, worked out here from its categories: earned of total, without the other faction's and
-- the unearned ones no longer obtainable, each achievement once
local function ExpectedCount(lane)
    local faction = KrowiAF.Enum.Faction[UnitFactionGroup("player")]
    local seen, earned, total = {}, 0, 0
    local function Walk(category)
        for _, achievement in next, category.Achievements or {} do
            if not seen[achievement.Id] then
                seen[achievement.Id] = true
                if not achievement.Faction or achievement.Faction == faction then
                    local _, name, _, completed = GetAchievementInfo(achievement.Id)
                    if name and (completed or achievement:GetObtainableState() ~= "Past") then
                        total = total + 1
                        if completed then
                            earned = earned + 1
                        end
                    end
                end
            end
        end
        for _, child in next, category.Children or {} do
            Walk(child)
        end
    end
    for _, category in ipairs(lane.Categories) do
        Walk(category)
    end
    if total == 0 then
        return ""
    end
    return (earned == total and "|A:common-icon-checkmark:12:12|a " or "") .. earned .. "/" .. total
end

local function OptionsGroup()
    local ok, group = pcall(function()
        return addon.Options.OptionsTable.args.Features.args.EventReminders.args.Settings
    end)
    return ok and group or nil
end

local function OptionsButtons(group)
    local ok, buttons = pcall(function() return group.args.Timeline.args.Window.args end)
    return ok and buttons or nil
end

-- The side buttons' menu section that adds Open Event Timeline, through a menu builder that only records
local function MenuOpener()
    for _, section in next, addon.Gui.EventReminderMenu.Sections do
        local recorded
        local builder = {CreateButtonAndAdd = function(_, _, text, func) if text == addon.L["Open Event Timeline"] then recorded = func end end}
        setmetatable(builder, {__index = function() return function() end end})
        if section:CheckAdd({}) then
            pcall(section.Add, section, {}, {}, builder)
        end
        if recorded then
            return recorded
        end
    end
end

local function IconEntry()
    for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
        if entry.Modifier == "Shift" then
            return entry
        end
    end
end

local function IconTooltipHasLine()
    local lines = {}
    local tooltip = {AddLine = function(_, text) tinsert(lines, tostring(text)) end}
    addon.Icon.SetMoreTooltipContent(tooltip)
    for _, line in ipairs(lines) do
        if line:find(addon.L["Icon Shift Left click"], 1, true) then
            return true
        end
    end
    return false
end

local function DescribeEntryPoints()
    local timeline = addon.EventReminders.Timeline
    local parts = {}
    local opener = MenuOpener()
    tinsert(parts, "menu " .. (not addon.Features.IsStarted("EventReminders") and "no side buttons" or opener == timeline.Open and "opens" or opener and "other" or "none"))
    local group = OptionsGroup()
    local buttons = group and OptionsButtons(group)
    local disabled = group and type(group.disabled) == "function" and group.disabled()
    local all = buttons and buttons.Open and buttons.Open.func == timeline.Open and buttons.ResetPosition and buttons.ResetPosition.func == timeline.ResetPosition
        and buttons.ResetSize and buttons.ResetSize.func == timeline.ResetSize
    tinsert(parts, "options " .. (not all and "none" or disabled and "disabled" or "three"))
    local slash = SlashCmdList.KAFTIMELINE
    tinsert(parts, "slash " .. (slash == timeline.Toggle and "toggles" or type(slash) == "function" and "other" or "none"))
    tinsert(parts, "button " .. (timeline.Button and "made" or "none"))
    local entry = IconEntry()
    tinsert(parts, "icon " .. (entry and entry.Run == timeline.Open and "opens" or entry and "other" or "none"))
    tinsert(parts, "tooltip " .. (IconTooltipHasLine() and "line" or "none"))
    return table.concat(parts, ", ")
end

-- [[ The scenarios ]] --

-- Each scenario's start: the window closed, the models in, every toggle of its lanes on, the two toggles off and the
-- remembered height, then opened, which reads the scheduler through the model and draws at now
local function Prepare()
    local timeline = addon.EventReminders.Timeline
    if timeline.IsShown() then
        timeline.Toggle()
    end
    UseModels(true)
    addon.Settings.Set("eventReminders.timeline.showUntracked", false)
    addon.Settings.Set("eventReminders.timeline.hideCompleted", false)
    timeline.Open()
    local state = State()
    timeline.DropLanesForTest()
    for _, lane in ipairs(state.Lanes) do
        SetLaneTracked(lane, true)
    end
    timeline.SetHeightForTest(nil)
    state.Render()
    return State()
end

local describe = {}

function describe.Lanes(state)
    local parts = {}
    for _, lane in ipairs(state.Lanes) do
        if lane.NameId then
            tinsert(parts, lane.Expansion .. ":" .. lane.NameId)
        end
    end
    return #parts > 0 and table.concat(parts, " ") or "none"
end

function describe.LeftOut(state)
    local found = {}
    for _, id in ipairs(leftOut) do
        for _, lane in ipairs(state.Lanes) do
            if lane.EntryOf[id] or lane.NameId == id then
                tinsert(found, tostring(id))
                break
            end
        end
    end
    return #found == 0 and ("none of " .. #leftOut) or ("lanes for " .. table.concat(found, ","))
end

function describe.Bars(state, scenario)
    local lane = LaneOf(state, scenario.Lane)
    if not lane then
        return "no lane"
    end
    return DescribeBars(BarsOf(state, lane))
end

function describe.Other(state)
    for i, lane in ipairs(state.Lanes) do
        if lane.SchedulerAnchor then
            local other = state.Lanes[i + 1]
            if not other or other.NameId then
                return "no lane after the Curse Surges"
            end
            return ("%s: %s"):format(tostring(other.Title), DescribeBars(BarsOf(state, other)))
        end
    end
    return "no Curse Surges lane"
end

function describe.Holiday(state, _, env)
    local id = env.SetHoliday(now - 86400, now + 5 * 86400)
    local ok, result = pcall(function()
        state.Render()
        state = State()
        local first = state.Lanes[1]
        if not (first and first.Holiday) then
            return "no holiday lane on top"
        end
        return ("%s on top%s: %s"):format(first.Holiday.Id == id and "the holiday" or "another holiday",
            state.Headers.Holidays and state.Headers.Holidays:IsShown() and " under Holidays" or "", DescribeBars(BarsOf(state, first)))
    end)
    env.SetHoliday(nil)
    addon.EventReminders.Timeline.DropLanesForTest()
    if not ok then
        error(result, 0)
    end
    return result
end

function describe.Untrack(state, scenario)
    local lane = LaneOf(state, scenario.Lane)
    local before = BarEvents(BarsOf(state, lane))
    addon.Settings.SetEntry("eventReminders.worldEvents", scenario.Event, false)
    state.Render()
    state = State()
    return ("before %s; %d untracked: %s; the lane %s"):format(before, scenario.Event, BarEvents(BarsOf(state, lane)), lane.Shown and "shown" or "hidden")
end

local function BarOf(state, lane, eventId)
    for _, bar in ipairs(BarsOf(state, lane)) do
        if bar.EventId == eventId then
            return bar
        end
    end
end

function describe.Edit(state, scenario)
    Click(state.EditButton, "OnClick")
    state = State()
    if not state.EditMode then
        return "Edit did not turn edit mode on"
    end
    local parts = {}
    if scenario.On == "Bar" then
        local lane = LaneOf(state, scenario.Lane)
        for pass = 1, 2 do
            local bar = BarOf(state, lane, scenario.Event)
            if not bar then
                tinsert(parts, "no bar of " .. scenario.Event)
                break
            end
            Click(bar, "OnMouseUp", "LeftButton")
            state = State()
            bar = BarOf(state, lane, scenario.Event)
            local on = addon.Settings.GetEntry("eventReminders.worldEvents", scenario.Event)
            tinsert(parts, ("%s click: %d %s, its bar %s"):format(pass == 1 and "first" or "second", scenario.Event, on and "on" or "off",
                not bar and "gone" or bar.On and "lit" or "dim"))
        end
    elseif scenario.On == "Lane" then
        local lane = LaneOf(state, scenario.Lane)
        for pass = 1, 2 do
            Click(lane.Row.Hit, "OnClick", "LeftButton")
            local off, total = EntriesOff({lane})
            tinsert(parts, ("%s click: %d of %d off"):format(pass == 1 and "first" or "second", off, total))
        end
    else
        local group = {}
        for _, lane in ipairs(state.Lanes) do
            if lane.Expansion == scenario.Expansion then
                tinsert(group, lane)
            end
        end
        local header = state.Headers[scenario.Expansion]
        for pass = 1, 2 do
            Click(header, "OnMouseUp", "LeftButton")
            local off, total = EntriesOff(group)
            tinsert(parts, ("%s click: %d of %d off"):format(pass == 1 and "first" or "second", off, total))
        end
    end
    Click(State().EditButton, "OnClick")
    return table.concat(parts, "; ")
end

-- Shift + Left click with the guides' waypoint actions replaced by one that records the point it gets
function describe.Pins(state)
    local waypoint = addon.Gui.Guide.Waypoint
    local getActions = waypoint.GetCurrentActions
    local points = {}
    waypoint.GetCurrentActions = function(point)
        return {{Enabled = true, Text = "", Func = function() tinsert(points, point) end}}
    end
    shiftDown = true
    local function Pinned(frame, script)
        wipe(points)
        local ok, err = pcall(Click, frame, script, "LeftButton")
        if not ok then
            return "error " .. tostring(err)
        end
        local point = points[1]
        if not point then
            return "none"
        end
        return ("%s %d %s,%s %s"):format(point.PoiId and ("poi " .. point.PoiId) or "pin", point.MapId, tostring(point.X), tostring(point.Y), tostring(point.Title))
    end
    local parts = {}
    -- in pcall, so the stand-ins go even when a step errors: left in place, a real Shift click would pin nothing
    local ok, err = pcall(function()
        local surges, siege = LaneOf(state, 8936), LaneOf(state, 7104)
        local bars = surges and BarsOf(state, surges) or {}
        local siegeBar = siege and BarsOf(state, siege)[1]
        if not (bars[2] and siegeBar) then
            tinsert(parts, "no bars to click")
            return
        end
        tinsert(parts, "going on: " .. Pinned(bars[1], "OnMouseUp"))
        tinsert(parts, "to come: " .. Pinned(bars[2], "OnMouseUp"))
        tinsert(parts, "lane: " .. Pinned(surges.Row.Hit, "OnClick"))
        tinsert(parts, "no place: " .. Pinned(siegeBar, "OnMouseUp"))
        Click(state.EditButton, "OnClick")
        local first = Pinned(surges.Row.Hit, "OnClick") -- tracks or untracks the lane's every event
        local second = Pinned(surges.Row.Hit, "OnClick") -- and back
        tinsert(parts, "edit mode: " .. (first == second and first or first .. ", " .. second))
        Click(State().EditButton, "OnClick")
    end)
    shiftDown = false
    waypoint.GetCurrentActions = getActions
    if not ok then
        tinsert(parts, "error " .. tostring(err))
    end
    return table.concat(parts, "; ")
end

-- The surge's state as the window shows it at each step: which surge the lane's line names, the bars of 8938 and where
-- the name's Shift click pins, through the stand-in for the guides' waypoint actions. Look draws first, as the
-- window's ticker does; with drawn it reads what the window shows already (after a vignette update, say)
local function SurgeWatch()
    local waypoint = addon.Gui.Guide.Waypoint
    local getActions = waypoint.GetCurrentActions
    local pinned
    waypoint.GetCurrentActions = function(point)
        return {{Enabled = true, Text = "", Func = function() pinned = point end}}
    end
    local function Surge(text)
        text = tostring(text)
        return text:find("Broodmother", 1, true) and "8938" or text:find("Looming", 1, true) and "8936" or "other"
    end
    local parts = {}
    local watch = {Parts = parts}
    function watch.Look(label, drawn)
        local state = State()
        if not drawn then
            state.Render()
            state = State()
        end
        local lane = LaneOf(state, 8936)
        local bars = {}
        local at = now + clockOffset
        for _, bar in ipairs(BarsOf(state, lane)) do
            if bar.EventId == 8938 and bar.Start <= at and bar.End > at then -- the one going on, not its next 2.5 hours on
                tinsert(bars, bar.Over == "Claimed" and "checked" or bar.Faded and "faded" or "lit")
            end
        end
        sort(bars) -- a split bar's two parts share their start, so their order is the sort's
        pinned = nil
        shiftDown = true
        pcall(Click, lane.Row.Hit, "OnClick", "LeftButton")
        shiftDown = false
        tinsert(parts, ("%s: line %s, 8938 %s, pin %s"):format(label, Surge(lane.Row.Next:GetText()), #bars > 0 and table.concat(bars, "+") or "no bar",
            pinned and Surge(pinned.Title) or "none"))
    end
    function watch.Done()
        waypoint.GetCurrentActions = getActions
    end
    return watch
end

local function ClearEnded()
    local timeline = addon.EventReminders.Timeline
    if timeline.ClearEndedForTest then
        timeline.ClearEndedForTest()
    end
end

function describe.EarlyEnd()
    local scheduler = addon.EventReminders.EventScheduler
    local watch = SurgeWatch()
    local Look, parts = watch.Look, watch.Parts
    local ok, err = pcall(function()
        clockOffset, onIsland, bossUp = 400, true, true
        ClearEnded()
        Look("boss up")
        bossUp = false
        Look("boss gone, first check")
        clockOffset = 430
        Look("boss gone")
        onIsland, bossUp = false, true
        Look("left the island")
        ClearEnded()
        Look("away, not seen")
        local list = addon.Tests.Events.Fixture()
        for _, info in ipairs(list) do
            if info.areaPoiID == 8938 and info.startTime <= now + clockOffset and info.endTime > now + clockOffset then
                info.rewardsClaimed = true
            end
        end
        scheduler.LoadForTest(list)
        Look("claimed")
        scheduler.Reset()
        scheduler.EnsureData()
        clockOffset, onIsland, bossUp = 100, true, false
        Look("within 5 min")
        -- a boss missing once (the island's vignettes not yet in after arriving), then there: no end
        ClearEnded()
        clockOffset, onIsland, bossUp = 400, true, false
        Look("missing once")
        clockOffset, bossUp = 410, true
        Look("back")
        clockOffset, bossUp = 440, false
        Look("missing again")
    end)
    clockOffset, onIsland, bossUp, shiftDown = 0, false, true, false
    watch.Done()
    ClearEnded()
    scheduler.Reset()
    scheduler.EnsureData()
    if not ok then
        tinsert(parts, "error " .. tostring(err))
    end
    return table.concat(parts, "; ")
end

-- docs/work/2026-12-07-surge-end-delay: on the island, The Broodmother's Nest (8938) going on. A vignette update reaches
-- the window as the game's VIGNETTES_UPDATED, through its own OnEvent script, and is read without a draw of the suite's
function describe.FastEnd()
    local watch = SurgeWatch()
    local Look, parts = watch.Look, watch.Parts
    local function VignettesUpdated()
        local frame = State().Frame
        local onEvent = frame:GetScript("OnEvent")
        if onEvent then
            onEvent(frame, "VIGNETTES_UPDATED")
        end
    end
    local ok, err = pcall(function()
        -- the window open while the boss lives, then the boss dies: the game's vignette update
        ClearEnded()
        clockOffset, onIsland, bossUp, othersListed = 400, true, true, false
        Look("seen up")
        bossUp = false
        VignettesUpdated()
        Look("killed, vignette update", true)
        clockOffset = 420
        Look("killed, 20 s on")
        -- the window opened after the kill, the island's other vignettes listed
        ClearEnded()
        clockOffset, bossUp, othersListed = 400, false, true
        Look("opened after the kill")
        -- arriving with the window open, nothing listed yet: one missing check is not enough, 31 s on it is
        ClearEnded()
        clockOffset, bossUp, othersListed = 400, false, false
        Look("arriving")
        clockOffset = 431
        Look("arriving, 31 s on")
        -- the boss shows again after KAF ended its surge: the end is taken back
        bossUp = true
        Look("boss back")
        -- seen alive, then off the island and back before its vignettes are in: arriving again, so no end at once
        onIsland = false
        Look("left the island")
        onIsland, bossUp = true, false
        Look("back, nothing listed")
        -- seen alive, then a loading screen between two checks: arriving again too
        ClearEnded()
        clockOffset, bossUp = 400, true
        Look("seen up again")
        local frame = State().Frame
        local onEvent = frame:GetScript("OnEvent")
        if onEvent then
            onEvent(frame, "PLAYER_ENTERING_WORLD")
        end
        bossUp = false
        Look("after a loading screen")
    end)
    clockOffset, onIsland, bossUp, othersListed, shiftDown = 0, false, true, false, false
    watch.Done()
    ClearEnded()
    if not ok then
        tinsert(parts, "error " .. tostring(err))
    end
    return table.concat(parts, "; ")
end

function describe.ShowUntracked(state, scenario)
    local lane = LaneOf(state, scenario.Lane)
    SetLaneTracked(lane, false)
    state.Render()
    local parts = {"untracked: the lane " .. (lane.Shown and "shown" or "hidden") .. ", the button " .. (State().UntrackedButton:IsEnabled() and "enabled" or "disabled")}
    for pass = 1, 2 do
        Click(State().UntrackedButton, "OnClick")
        state = State()
        local bars = BarsOf(state, lane)
        local dim = 0
        for _, bar in ipairs(bars) do
            if not bar.On then
                dim = dim + 1
            end
        end
        tinsert(parts, ("%s: the lane %s, %d of %d bars dim, saved %s"):format(pass == 1 and "Show untracked" or "again", lane.Shown and "shown" or "hidden",
            dim, #bars, tostring(addon.Settings.Get("eventReminders.timeline.showUntracked"))))
    end
    return table.concat(parts, "; ")
end

function describe.HideCompleted(state, _, _, observations)
    local completed, wrong = {}, {}
    Click(state.CompletedButton, "OnClick")
    state = State()
    for _, lane in ipairs(state.Lanes) do
        if lane.Present ~= false then
            if lane.Completed then
                tinsert(completed, lane.Title)
            end
            if lane.Shown ~= (lane.Tracked and not lane.Completed) then
                tinsert(wrong, lane.Title)
            end
        end
    end
    tinsert(observations, ("hide-completed: lanes with every achievement earned: %s"):format(#completed > 0 and table.concat(completed, ", ") or "none"))
    local first = #wrong == 0 and "the completed hidden, the others shown" or ("wrong: " .. table.concat(wrong, ", "))
    local saved = tostring(addon.Settings.Get("eventReminders.timeline.hideCompleted"))
    Click(state.CompletedButton, "OnClick")
    state = State()
    local hidden = 0
    for _, lane in ipairs(state.Lanes) do
        if lane.Present ~= false and not lane.Shown then
            hidden = hidden + 1
        end
    end
    return ("%s, saved %s; again: %s"):format(first, saved, hidden == 0 and "all shown" or (hidden .. " hidden"))
end

function describe.Counts(state)
    local wrong, count = {}, 0
    for _, lane in ipairs(state.Lanes) do
        if lane.NameId then
            count = count + 1
            local shows, expected = lane.Row.Count:GetText() or "", ExpectedCount(lane)
            if shows ~= expected then
                tinsert(wrong, ("%d shows %q, expected %q"):format(lane.NameId, shows, expected))
            end
        end
    end
    return #wrong == 0 and ("%d of %d match"):format(count, count) or table.concat(wrong, "; ")
end

local function FirstShownRow(state)
    for _, lane in ipairs(state.Lanes) do
        if lane.Shown then
            return lane.Row
        end
    end
end

function describe.Rows(state)
    local timeline = addon.EventReminders.Timeline
    local height = state.FrameHeight(36)
    timeline.SetHeightForTest(height)
    local atFull = FirstShownRow(State())
    local full = atFull and (atFull.Compact and "one line" or "two lines") or "no row"
    timeline.SetHeightForTest(height - 1)
    local atLess = FirstShownRow(State())
    local less = atLess and (atLess.Compact and "one line" or "two lines") or "no row"
    timeline.SetHeightForTest(nil)
    return ("at 36 a row: %s; a pixel less: %s"):format(full, less)
end

function describe.Toggles(state)
    local timeline = addon.EventReminders.Timeline
    addon.Settings.Set("eventReminders.timeline.showUntracked", true)
    addon.Settings.Set("eventReminders.timeline.hideCompleted", true)
    Click(state.EditButton, "OnClick")
    timeline.Toggle()
    timeline.Toggle()
    state = State()
    local L = addon.L
    return ("Show untracked %s, Hide completed %s, edit mode %s"):format(state.UntrackedButton:GetText() == L["Timeline Hide Untracked"] and "on" or "off",
        state.CompletedButton:GetText() == L["Timeline Show Completed"] and "on" or "off", state.EditMode and "on" or "off")
end

local function Round(v)
    return math.floor(v + 0.5)
end

function describe.Place(state)
    local frame = state.Frame
    local left, top, width = frame:GetLeft(), frame:GetTop(), frame:GetWidth()
    if not left or not top then
        return "the window has no place"
    end
    local settings = addon.Settings
    local height = settings.Get("eventReminders.timeline.height") -- the remembered one: lanes coming and going change the window's own
    Click(frame, "OnDragStop")
    local x, y = Round(left + width / 2 - UIParent:GetWidth() / 2), Round(top - UIParent:GetHeight())
    local placeSaved = settings.Get("eventReminders.timeline.offsetX") == x and settings.Get("eventReminders.timeline.offsetY") == y
    return ("a drag's end saves the place: %s, the width: %s, the height %s"):format(placeSaved and "yes" or "no",
        settings.Get("eventReminders.timeline.width") == Round(width) and "yes" or "no",
        settings.Get("eventReminders.timeline.height") == height and "kept" or "changed")
end

function describe.Resets()
    local timeline = addon.EventReminders.Timeline
    local settings, defaults = addon.Settings, timeline.Defaults
    settings.Set("eventReminders.timeline.offsetX", 200)
    settings.Set("eventReminders.timeline.offsetY", -300)
    settings.Set("eventReminders.timeline.width", 1000)
    settings.Set("eventReminders.timeline.height", 700)
    timeline.ApplySettingsForTest() -- what the window's first open reads
    local movedFrame = State().Frame
    local _, _, _, movedX, movedY = movedFrame:GetPoint(1)
    -- rounded: the game snaps a frame to whole screen pixels, so at a UI scale such as 0.65 a width of 1000 reads 1000.4
    local moved = Round(movedFrame:GetWidth()) == 1000 and Round(movedX) == 200 and Round(movedY) == -300
    timeline.ResetPosition()
    timeline.ResetSize()
    local frame = State().Frame
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    local placeBack = point == "TOP" and relativeTo == UIParent and relativePoint == "TOP" and Round(x) == defaults.X and Round(y) == defaults.Y
        and settings.Get("eventReminders.timeline.offsetX") == defaults.X and settings.Get("eventReminders.timeline.offsetY") == defaults.Y
    local sizeBack = Round(frame:GetWidth()) == defaults.Width and settings.Get("eventReminders.timeline.width") == defaults.Width
        and settings.Get("eventReminders.timeline.height") == defaults.Height
    return ("moved and sized: %s; Reset Position: %s; Reset Size: %s"):format(moved and "yes" or "no", placeBack and "the default place" or "elsewhere",
        sizeBack and "the default size" or "another size")
end

function describe.EntryPoints()
    return DescribeEntryPoints()
end

describe.EntryPointsOff = describe.EntryPoints

-- The window shown (Prepare), then its own hide and show scripts called as the game calls them; the game's message
-- without the file and line it names (KrowiAF_EventTimeline:UnregisterEvent(): in game, the file's line headless)
function describe.ShowHide(state)
    local frame = state.Frame
    local parts = {}
    for _, step in ipairs({ {"hide", "OnHide"}, {"show", "OnShow"} }) do
        local ok, err = pcall(frame:GetScript(step[2]), frame)
        local text = ok and "ok" or tostring(err):gsub("^.*: ", "")
        tinsert(parts, step[1] .. ": " .. text)
    end
    return table.concat(parts, "; ")
end

local function RunScenario(env, scenario, observations)
    local got, blocked
    local started = addon.Features.IsStarted("EventReminders")
    if scenario.Kind == "EntryPointsOff" then
        if started then
            blocked = "Event reminders is on: the headless run's boot with it off proves this, and the features suite its absence"
        else
            got = describe.EntryPointsOff()
        end
    elseif not started then
        blocked = "Event reminders is off this session"
    elseif scenario.Kind == "Holiday" and not env.SetHoliday then
        blocked = "needs a fixture calendar, which test code cannot put in place of the game's (and never opens Blizzard's calendar); the headless run has a model"
    elseif not describe[scenario.Kind] then
        blocked = "unknown kind " .. tostring(scenario.Kind)
    else
        local ok, result = pcall(function()
            return describe[scenario.Kind](Prepare(), scenario, env, observations)
        end)
        got = ok and result or ("error: " .. tostring(result))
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
        Line = ("timeline/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, tail)
    }
end

-- The player's own state, read before the run: the window's six settings, whether it shows, and the toggle of every
-- event the client has, not only of the lanes shown now: a holiday can be on or near only at the scenarios' time, and
-- Prepare turns its lane's toggle on too
local function Snapshot()
    local saved = {Settings = {}, Entries = {}}
    for _, key in ipairs(windowKeys) do
        saved.Settings[key] = addon.Settings.Get(key)
    end
    saved.Shown = addon.EventReminders.Timeline.IsShown()
    for _, eventType in next, KrowiAF.Enum.EventType do
        for id, event in next, addon.Data.Events[eventType] or {} do
            tinsert(saved.Entries, {TrackKey(event), id, addon.Settings.GetEntry(TrackKey(event), id)})
        end
    end
    return saved
end

local function Restore(saved)
    local timeline = addon.EventReminders.Timeline
    UseModels(false)
    addon.EventReminders.EventScheduler.EnsureData()
    for _, entry in ipairs(saved.Entries) do
        addon.Settings.SetEntry(entry[1], entry[2], entry[3])
    end
    for key, value in next, saved.Settings do
        addon.Settings.Set(key, value)
    end
    if not State() then
        return
    end
    timeline.DropLanesForTest()
    timeline.ApplySettingsForTest()
    if timeline.IsShown() ~= saved.Shown then
        timeline.Toggle()
    end
end

timelineTests.Snapshot, timelineTests.Restore = Snapshot, Restore

-- env: IsRetail(); the headless runner adds SetHoliday(start, end) (nil to take it away), which returns the holiday's id
function timelineTests.Run(env, observations)
    local isRetail = env.IsRetail()
    local results = {}
    local saved = addon.Features.IsStarted("EventReminders") and Snapshot()
    local ok, err = pcall(function()
        for _, scenario in ipairs(timelineTests.Scenarios) do
            if (isRetail or not scenario.RetailOnly) and not (isRetail and scenario.ClassicOnly) then
                tinsert(results, RunScenario(env, scenario, observations))
            end
        end
    end)
    if saved then
        Restore(saved)
    end
    if not ok then
        error(err, 0)
    end
    return results
end

-- [[ Game only: the steps ]] --

-- After the scenarios the window opens from each entry point of Decision 1, the /kevutest way (Krowi_ExtendedVendorUI):
-- each step closes the window, opens it one way, checks it shows and takes a screenshot under a banner, which
-- Read-GameTests.ps1 pairs with its file. They run at the realm's real time, with no model.
--   open-slash: /kaftimeline's handler; the lanes KAF ships, as the headless run has them
--   open-options: the options' Open Event Timeline
--   open-menu: a side button's menu entry, through a menu builder that only records
--   open-icon: the minimap icon's Shift + Left click, through its slot (test code cannot hold Shift)
--   open-button: the achievement window opened as the minimap icon opens it, then a real click on the timeline button
--   untracked-click (Retail): Siege on Dragonbane Keep's toggles off, then a real click on Show untracked: its lane shows,
--     its bars dim
--   edit-click: a real click on Edit: edit mode on
-- A real click comes from Krowi_ClaudeKit's marker addon (KrowiGameInput.ClickAt, asked once and cleared once it
-- landed) or from the player within mouseWait; without either the step SKIPs and says why. Then the toggles, the
-- window's settings, whether it and the achievement window show go back as they were, and the addon's Lua errors of the
-- session are reported from BugGrabber. Combat stops the run.

local settle, afterShot = 1, 1 -- a state change -> its check and screenshot; a screenshot -> the next step
local mouseWait, pollEvery = 30, 0.25 -- a click step waits this long, looking this often
local clickHold = 1 -- a click the kit made -> when it counts as one that changed nothing

local live -- the run in progress
local runToken = 0 -- bumped by every stop, so a stopped run's timers do nothing
local banner
local steps

local function Add(status, text)
    tinsert(live.Results, {
        Name = "live-" .. live.StepName,
        Status = status,
        GameOnly = true,
        Line = ("timeline/live-%s: %s %s"):format(live.StepName, status, text)
    })
end

local function After(seconds, func)
    local token = runToken
    C_Timer.After(seconds, function()
        if live and token == runToken then
            func()
        end
    end)
end

local function CloseWindow()
    if addon.EventReminders.Timeline.IsShown() then
        addon.EventReminders.Timeline.Toggle()
    end
end

local function Opened(how)
    local shown = addon.EventReminders.Timeline.IsShown()
    Add(shown and "PASS" or "FAIL", ("%s: the window %s"):format(how, shown and "shows" or "does not show"))
end

local function ToggleAchievementWindow()
    local tab = addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.microButtonTab")]
    KrowiAF_ToggleAchievementFrame(tab.AddonName, tab.Name)
end

local function AchievementWindowShown()
    return AchievementFrame ~= nil and AchievementFrame:IsShown()
end

-- The step's one click, asked of the marker once, on the frame Find returns right then
local function AskClick(kit, Find)
    local click = live.Click
    if click.Asked ~= nil or not kit.ClickAt then
        return
    end
    local frame, why = Find()
    if not frame then
        click.Asked, click.Refused = false, why
        return
    end
    click.Asked = kit.ClickAt(frame, 0, 0) and true or false
    if not click.Asked then
        click.Refused = "the marker cannot click there: the frame has no place or lies off the screen"
    end
end

-- Whether a click step may go on to its check: its state holds, the marker refused, or a click it made was heard
-- clickHold ago and changed nothing
local function ClickDone(Holds)
    local click = live.Click
    if Holds() or click.Refused then
        return true
    end
    if click.UpAt and GetTime() - click.UpAt >= clickHold then
        click.Missed = true
        return true
    end
    return false
end

local function ClickLanded(what)
    local click = live.Click
    if click.Refused then
        Add("SKIP", ("%s: %s"):format(what, click.Refused))
        return false
    end
    if click.Missed then
        Add("FAIL", ("%s: the kit's click landed and changed nothing"):format(what))
        return false
    end
    return true
end

local function ClickedBy()
    return live.Click and live.Click.Asked and "the kit's marker" or "the player"
end

local function StartClick()
    live.Click = {}
    pcall(banner.RegisterEvent, banner, "GLOBAL_MOUSE_UP")
end

local function EndMouse()
    if KrowiGameInput then
        KrowiGameInput.Clear()
    end
    pcall(banner.UnregisterEvent, banner, "GLOBAL_MOUSE_UP")
end

local function SiegeLane()
    local state = State()
    return state and LaneOf(state, 7104)
end

steps = {
    {
        Name = "open-slash",
        Text = "/kaftimeline opens the window",
        Run = function()
            CloseWindow()
            SlashCmdList.KAFTIMELINE()
        end,
        Check = function()
            Opened("/kaftimeline")
            local got, expected = describe.Lanes(State()), addon.Util.IsMainline and fixedLanes or "none"
            Add(got == expected and "PASS" or "FAIL", ("the lanes KAF ships, as headless: [%s]"):format(got))
        end
    },
    {
        Name = "open-options",
        Text = "the options' Open Event Timeline opens the window",
        Run = function()
            CloseWindow()
            local buttons = OptionsButtons(OptionsGroup())
            if not (buttons and buttons.Open) then
                return "no Open Event Timeline in the options"
            end
            buttons.Open.func()
        end,
        Check = function() Opened("the options' Open Event Timeline") end
    },
    {
        Name = "open-menu",
        Text = "a side button's menu entry opens the window",
        Run = function()
            CloseWindow()
            local opener = MenuOpener()
            if not opener then
                return "no Open Event Timeline in the side buttons' menu"
            end
            opener()
        end,
        Check = function() Opened("the side buttons' menu entry") end
    },
    {
        Name = "open-icon",
        Text = "the minimap icon's Shift + Left click opens the window",
        Run = function()
            CloseWindow()
            local entry = IconEntry()
            if not entry then
                return "no Shift click in the minimap icon's slot"
            end
            entry.Run()
        end,
        Check = function() Opened("the minimap icon's Shift + Left click") end
    },
    {
        Name = "open-button",
        Text = ("click the timeline button on the achievement window (%d s)"):format(mouseWait),
        Clicks = true,
        Run = function()
            CloseWindow()
            if not AchievementWindowShown() then
                ToggleAchievementWindow()
            end
            local button = addon.EventReminders.Timeline.Button
            if not (button and button:IsVisible()) then
                return "the timeline button is not shown on the achievement window"
            end
            StartClick()
        end,
        Hover = function(kit)
            AskClick(kit, function()
                local button = addon.EventReminders.Timeline.Button
                if not (button and button:IsVisible()) then
                    return nil, "the timeline button is not shown"
                end
                return button
            end)
        end,
        Mouse = function()
            return ClickDone(addon.EventReminders.Timeline.IsShown)
        end,
        Check = function()
            -- a skin may fade the button's regions and leave an empty square (EllesmereUI's Button did)
            local icon = addon.EventReminders.Timeline.Button.Icon
            local iconShown = icon:IsVisible() and icon:GetAlpha() > 0
            Add(iconShown and "PASS" or "FAIL", ("the timeline button's icon %s"):format(iconShown and "shows" or "is hidden or faded"))
            if ClickLanded("the timeline button") then
                Opened(("a click on the achievement window's timeline button (by %s)"):format(ClickedBy()))
            end
        end
    },
    {
        Name = "untracked-click",
        Text = ("Siege on Dragonbane Keep untracked: click Show untracked (%d s)"):format(mouseWait),
        RetailOnly = true,
        Clicks = true,
        Run = function()
            addon.EventReminders.Timeline.Open()
            local lane = SiegeLane()
            if not lane then
                return "no Siege on Dragonbane Keep lane"
            end
            addon.Settings.Set("eventReminders.timeline.showUntracked", false)
            -- the player's Hide completed would keep the lane hidden after the click: its achievements are often all
            -- earned (live-restore puts the setting back)
            addon.Settings.Set("eventReminders.timeline.hideCompleted", false)
            addon.EventReminders.Timeline.ApplySettingsForTest()
            SetLaneTracked(lane, false)
            State().Render()
            if lane.Shown or not State().UntrackedButton:IsEnabled() then
                return "the lane still shows, or Show untracked is off, after its toggles were turned off"
            end
            StartClick()
        end,
        Hover = function(kit)
            AskClick(kit, function()
                local button = State().UntrackedButton
                return button:IsEnabled() and button or nil, "Show untracked is disabled"
            end)
        end,
        Mouse = function()
            return ClickDone(function() return SiegeLane().Shown end)
        end,
        Check = function()
            if not ClickLanded("Show untracked") then
                return
            end
            local state, lane = State(), SiegeLane()
            local bars, dim = BarsOf(state, lane), 0
            for _, bar in ipairs(bars) do
                if not bar.On then
                    dim = dim + 1
                end
            end
            Add(lane.Shown and #bars > 0 and dim == #bars and "PASS" or "FAIL", ("a click on Show untracked (by %s): the lane %s, %d of %d bars dim"):format(
                ClickedBy(), lane.Shown and "shows" or "is hidden", dim, #bars))
        end
    },
    {
        Name = "edit-click",
        Text = ("click Edit (%d s)"):format(mouseWait),
        Clicks = true,
        Run = function()
            addon.EventReminders.Timeline.Open()
            if State().EditMode then
                return "edit mode is on already"
            end
            StartClick()
        end,
        Hover = function(kit)
            AskClick(kit, function() return State().EditButton end)
        end,
        Mouse = function()
            return ClickDone(function() return State().EditMode end)
        end,
        Check = function()
            if ClickLanded("Edit") then
                local state = State()
                Add(state.EditMode and "PASS" or "FAIL", ("a click on Edit (by %s): edit mode %s, the button reads %q"):format(ClickedBy(),
                    state.EditMode and "on" or "off", tostring(state.EditButton:GetText())))
            end
        end
    }
}

-- This addon's Lua errors in this session, also from before the run, as BugGrabber caught them
local function CheckErrors()
    if not (BugGrabber and type(BugGrabber.GetDB) == "function" and type(BugGrabber.GetSessionId) == "function") then
        tinsert(live.Observations, "no BugGrabber, so Lua errors are not checked")
        return
    end
    local session = BugGrabber:GetSessionId()
    local found = 0
    for _, err in ipairs(BugGrabber:GetDB()) do
        if err.session == session and ((type(err.message) == "string" and err.message:find(addonName, 1, true))
            or (type(err.stack) == "string" and err.stack:find(addonName, 1, true))) then
            found = found + 1
            Add("FAIL", ("Lua error x%d: %s"):format(err.counter or 1, tostring(err.message):sub(1, 300)))
        end
    end
    if found == 0 then
        Add("PASS", "no Lua error from this addon this session (BugGrabber)")
    end
end

local function Finish()
    EndMouse()
    banner:UnregisterAllEvents()
    banner:Hide()
    live.StepName = "restore"
    local restored, restoreError = pcall(function()
        local state = State()
        if state and state.EditMode then -- edit-click's; an open window keeps it until its next open
            Click(state.EditButton, "OnClick")
        end
        Restore(live.Saved)
        if AchievementWindowShown() ~= live.AchievementShown then
            ToggleAchievementWindow()
        end
    end)
    Add(restored and "PASS" or "FAIL", restored and "the toggles, the window's settings and the windows shown are as before the run"
        or ("could not put them back: " .. tostring(restoreError)))
    live.StepName = "lua-errors"
    local checked, err = pcall(CheckErrors)
    if not checked then
        Add("FAIL", "test error: " .. tostring(err))
    end
    tinsert(live.Observations, "the run opened and closed the achievement window from addon code: /reload before entering combat")
    local finish, results, observations = live.Finish, live.Results, live.Observations
    live = nil
    finish(results, observations)
end

local function Stop(reason, combatStarted)
    runToken = runToken + 1
    EndMouse()
    banner:Hide()
    if reason then
        tinsert(live.Observations, "stopped: " .. reason)
    end
    if combatStarted or InCombatLockdown() then
        banner:UnregisterAllEvents()
        banner:RegisterEvent("PLAYER_REGEN_ENABLED")
        print("|cFF88CCFFKrowiAF Tests:|r timeline: stopped for combat; your settings go back when it ends")
        return
    end
    Finish()
end

local RunStep

local function Capture()
    local ok, err = pcall(steps[live.StepIndex].Check)
    if not ok then
        Add("FAIL", "test error: " .. tostring(err))
    end
    live.Shot = {Time = date("%Y-%m-%d %H:%M:%S")}
    live.Results[#live.Results].Screenshot = live.Shot
    Screenshot()
    After(afterShot, function()
        RunStep(live.StepIndex + 1)
    end)
end

local function WaitForMouse(step, waited)
    local ok, ready = pcall(step.Mouse)
    if ok and ready then
        EndMouse()
        After(settle, Capture)
        return
    end
    if not ok or waited >= mouseWait then
        EndMouse()
        local why = not KrowiGameInput and "Krowi_ClaudeKit's marker addon (KrowiGameInput) is not loaded, and nobody clicked by hand"
            or "the kit's marker was asked, and no click came"
        Add(ok and "SKIP" or "FAIL", ok and ("waited %d s for the click: %s"):format(mouseWait, why) or ("test error: " .. tostring(ready)))
        After(afterShot, function()
            RunStep(live.StepIndex + 1)
        end)
        return
    end
    if KrowiGameInput and step.Hover then
        local asked, err = pcall(step.Hover, KrowiGameInput)
        if not asked then
            EndMouse()
            Add("FAIL", "test error: " .. tostring(err))
            After(afterShot, function()
                RunStep(live.StepIndex + 1)
            end)
            return
        end
    end
    After(pollEvery, function()
        WaitForMouse(step, waited + pollEvery)
    end)
end

RunStep = function(n)
    local step = steps[n]
    while step and step.RetailOnly and not addon.Util.IsMainline do
        n = n + 1
        step = steps[n]
    end
    if not step then
        Stop()
        return
    end
    live.StepIndex, live.StepName, live.Click = n, step.Name, nil
    banner.Text:SetText(("Krowi's Achievement Filter test %d/%d: %s"):format(n, #steps, step.Text))
    local ok, skip = pcall(step.Run)
    if not ok then
        Add("FAIL", "test error: " .. tostring(skip))
        After(afterShot, function()
            RunStep(n + 1)
        end)
        return
    end
    if skip then
        Add("SKIP", skip)
        RunStep(n + 1)
        return
    end
    if step.Mouse then
        After(pollEvery, function()
            WaitForMouse(step, 0)
        end)
    else
        After(settle, Capture)
    end
end

local function CreateBanner()
    banner = CreateFrame("Frame", nil, UIParent)
    banner:SetFrameStrata("DIALOG")
    banner:SetSize(620, 26)
    banner:SetPoint("TOP", UIParent, "TOP", 0, -8) -- above the timeline, whose top is 41 below the screen's
    local background = banner:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.85)
    banner.Text = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    banner.Text:SetPoint("CENTER")
    banner:SetScript("OnEvent", function(_, event, mouseButton)
        if not live then
            return
        end
        if event == "SCREENSHOT_FAILED" and live.Shot then
            live.Shot.Failed = true
        elseif event == "GLOBAL_MOUSE_UP" then
            local click = live.Click
            if click and click.Asked and not click.UpAt and mouseButton == "LeftButton" then
                click.UpAt = GetTime()
            end
        elseif event == "PLAYER_REGEN_DISABLED" then
            Stop("combat started", true)
        elseif event == "PLAYER_REGEN_ENABLED" then
            Finish()
        end
    end)
    banner:Hide()
end

addon.Tests.Ready.timeline = function()
    if live then
        return false, "the previous timeline run is still going"
    end
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the achievement data is not loaded yet"
    end
    return true
end

local gameEnv = {
    IsRetail = function() return addon.Util.IsMainline end
}

addon.Tests.Async.timeline = true
addon.Tests.Suites.timeline = function(done)
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then -- the timeline button is made once it loads
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end
    local observations = {}
    local results = timelineTests.Run(gameEnv, observations)
    if not addon.Features.IsStarted("EventReminders") or InCombatLockdown() then
        done(results, observations)
        return
    end
    live = {Results = results, Observations = observations, Finish = done, Saved = Snapshot(), AchievementShown = AchievementWindowShown()}
    if not banner then
        CreateBanner()
    end
    banner:RegisterEvent("SCREENSHOT_FAILED")
    banner:RegisterEvent("PLAYER_REGEN_DISABLED")
    banner:Show()
    print(("|cFF88CCFFKrowiAF Tests:|r timeline: %d steps, about %d s; %d click the timeline's buttons through Krowi_ClaudeKit's marker addon, or wait up to %d s each for your click. Your settings go back at the end."):format(
        #steps, #steps * (settle + afterShot), 3, mouseWait))
    RunStep(1)
end