local _, addon = ...

-- What Blizzard's event scheduler (C_EventScheduler, behind the world map's Events tab) gives an addon, and whether
-- reading it from addon code taints Blizzard's own reminder code (docs/work/2026-10-21-event-scheduler). Game only and
-- all observations, no scenarios: Read-GameTests.ps1 prints them. It changes nothing in the scheduler or in Blizzard's
-- frames.
-- The taint question: Blizzard's EventSchedulerReminderManager handles EVENT_SCHEDULER_UPDATE at all times, through
-- EventRegistry (Blizzard_UIPanels_Game/Mainline/EventScheduler.lua:849), and the event is synchronous
-- (Blizzard_APIDocumentationGenerated/EventSchedulerUIDocumentation.lua). If an addon's read fires it inside the
-- addon's own call, Blizzard's handler runs tainted: its chat announcements, ClearReminder and the timer it keeps. The
-- probe therefore records, for each call, whether its own frame got EVENT_SCHEDULER_UPDATE during the call, and whether
-- the reminder manager's fields are still secure after it.
-- Run it with the world map closed (the Events tab registers the same event while shown), out of combat, as the first
-- suite after a /reload, never after /kaftest worldmap, which opens the map, and /reload after it, since a tainted
-- manager stays tainted. A reminder set on one event in the Events tab beforehand (right-click, Set
-- Reminder) makes Blizzard's handler go past its early return, so the field check means more.
-- Its first lines say where the player stands and what the Curse Surges' map markers show there, for a surge that ends
-- before its scheduled 30 minutes (docs/work/2026-12-06-curse-surge-early-end).

local waitSeconds = 10
local managerFields = {"timer", "warnings", "blockRefresh"}

local function SecureText(ok, isSecure, source)
    if not ok then
        return "unreadable"
    end
    return isSecure and "secure" or ("tainted by " .. tostring(source))
end

local function ObserveManager(observations, label)
    local manager = EventSchedulerReminderManager
    if type(manager) ~= "table" then
        tinsert(observations, label .. ": EventSchedulerReminderManager does not exist on this client")
        return
    end
    local parts = {"global " .. SecureText(pcall(issecurevariable, "EventSchedulerReminderManager"))}
    for _, field in ipairs(managerFields) do
        if rawget(manager, field) == nil then
            tinsert(parts, field .. " unset")
        else
            tinsert(parts, field .. " " .. SecureText(pcall(issecurevariable, manager, field)))
        end
    end
    tinsert(observations, label .. ": reminder manager " .. table.concat(parts, ", "))
end

local function TimeText(t)
    return t and date("%Y-%m-%d %H:%M:%S", t) or "nil"
end

-- The API functions below may return no value at all, which tostring rejects, so each call is wrapped in parentheses
local function PoiText(areaPoiID)
    local poi = C_AreaPoiInfo.GetAreaPOIInfo(nil, areaPoiID)
    return ("poi %s %q, zone %q, map %s"):format(tostring(areaPoiID), tostring(poi and poi.name), tostring((C_EventScheduler.GetEventZoneName(areaPoiID))),
        tostring((C_EventScheduler.GetEventUiMapID(areaPoiID))))
end

local rawLines = 12 -- the first scheduled entries listed as they come; the rest only in the per-POI summary

-- One line per area POI: how often it comes, how long it lasts and how far apart its starts are, which is what a
-- schedule needs; event ids and keys as seen, a key shared by two entries counted once (Blizzard's tab drops duplicates)
local function ObserveScheduledSummary(observations, scheduled)
    local byPoi, order = {}, {}
    for _, info in ipairs(scheduled) do
        local poi = byPoi[info.areaPoiID]
        if not poi then
            poi = {Starts = {}, Durations = {}, EventIds = {}, Keys = {}, Duplicates = 0}
            byPoi[info.areaPoiID] = poi
            tinsert(order, info.areaPoiID)
        end
        poi.EventIds[tostring(info.eventID)] = true
        -- which occurrences say their rewards are claimed: one each, or every one of the event at once, as a daily
        -- lockout would (docs/work/2026-12-06-curse-surge-early-end)
        if info.rewardsClaimed then
            poi.Claimed = (poi.Claimed or 0) + 1
            poi.LastClaimed = math.max(poi.LastClaimed or 0, info.startTime)
            poi.FirstClaimed = math.min(poi.FirstClaimed or info.startTime, info.startTime)
        end
        if poi.Keys[info.eventKey] then
            poi.Duplicates = poi.Duplicates + 1
        else
            poi.Keys[info.eventKey] = true
            tinsert(poi.Starts, info.startTime)
            poi.Durations[tostring(info.duration)] = true
        end
    end
    for _, areaPoiID in ipairs(order) do
        local poi = byPoi[areaPoiID]
        sort(poi.Starts)
        local gaps = {}
        for i = 2, #poi.Starts do
            gaps[tostring(poi.Starts[i] - poi.Starts[i - 1])] = true
        end
        local function Keys(t)
            local list = {}
            for key in next, t do
                tinsert(list, key)
            end
            sort(list)
            return table.concat(list, "/")
        end
        tinsert(observations, ("  summary %s; event ids %s; %d occurrences from %s to %s; durations %s s; gaps between starts %s s; %d duplicate keys; rewards claimed on %d, from %s to %s"):format(
            PoiText(areaPoiID), Keys(poi.EventIds), #poi.Starts, TimeText(poi.Starts[1]), TimeText(poi.Starts[#poi.Starts]), Keys(poi.Durations), Keys(gaps), poi.Duplicates,
            poi.Claimed or 0, TimeText(poi.FirstClaimed), TimeText(poi.LastClaimed)))
    end
end

local function ObserveEvents(observations, label, scheduled, ongoing, countsOnly)
    if not scheduled then
        tinsert(observations, label .. ": GetScheduledEvents returned nothing")
    elseif countsOnly then
        tinsert(observations, ("%s: %d scheduled events"):format(label, #scheduled))
    else
        tinsert(observations, ("%s: %d scheduled events"):format(label, #scheduled))
        for i = 1, math.min(#scheduled, rawLines) do
            local info = scheduled[i]
            tinsert(observations, ("  scheduled %s; eventID %s, key %s; %s to %s (%s s); reminder %s, rewards claimed %s, hide time left %s"):format(
                PoiText(info.areaPoiID), tostring(info.eventID), tostring(info.eventKey), TimeText(info.startTime), TimeText(info.endTime), tostring(info.duration),
                tostring(info.hasReminder), tostring(info.rewardsClaimed), tostring(info.displayInfo and info.displayInfo.hideTimeLeft)))
        end
        ObserveScheduledSummary(observations, scheduled)
    end
    if not ongoing then
        tinsert(observations, label .. ": GetOngoingEvents returned nothing")
    else
        tinsert(observations, ("%s: %d ongoing events"):format(label, #ongoing))
        for _, info in ipairs(ongoing) do
            tinsert(observations, ("  ongoing %s; seconds left %s; rewards claimed %s, hide time left %s"):format(
                PoiText(info.areaPoiID), tostring((C_AreaPoiInfo.GetAreaPOISecondsLeft(info.areaPoiID))), tostring(info.rewardsClaimed),
                tostring(info.displayInfo and info.displayInfo.hideTimeLeft)))
        end
    end
end

local probeFrame -- one frame for every run
local calling -- the label of the scheduler call in progress, so a synchronous EVENT_SCHEDULER_UPDATE is attributed to it
local firedDuring, firedAfter

local function Call(observations, label, func)
    firedDuring[label] = 0
    calling = label
    local ok, result = pcall(func)
    calling = nil
    tinsert(observations, ("%s: %s; EVENT_SCHEDULER_UPDATE fired %d time(s) during the call"):format(label, ok and "returned" or ("errored: " .. tostring(result)), firedDuring[label]))
    return ok and result or nil
end

local running -- a run is waiting for the scheduler's answer

addon.Tests.Ready.scheduler = function()
    if running then
        return false, "the previous scheduler run is still waiting"
    end
    if not C_EventScheduler then
        return false, "this client has no C_EventScheduler"
    end
    if WorldMapFrame and WorldMapFrame:IsShown() then
        return false, "close the world map first: its Events tab handles the same event while shown"
    end
    return true
end

local function StopListening()
    probeFrame:SetScript("OnEvent", nil)
    probeFrame:UnregisterAllEvents()
end

-- Where the player stands and what the five Curse Surges' map markers say there: whether one is over before its scheduled
-- end, and whether that shows away from The Coiled Isle (docs/work/2026-12-06-curse-surge-early-end). Each read in pcall
-- and reported as text only, so a secret value under a map restriction is never compared.
local coiledIsle, curseSurges = 2512, {8936, 8937, 8938, 8939, 8940}

local function ObserveSurges(observations)
    local mapId = C_Map.GetBestMapForUnit("player")
    local info = mapId and C_Map.GetMapInfo(mapId)
    tinsert(observations, ("at %s the player is on map %s %q"):format(TimeText(GetServerTime()), tostring(mapId), tostring(info and info.name)))
    local onMap = {}
    local ok, ids = pcall(C_AreaPoiInfo.GetAreaPOIForMap, coiledIsle)
    if ok and type(ids) == "table" then
        for _, id in ipairs(ids) do
            onMap[id] = true
        end
    end
    tinsert(observations, ("  GetAreaPOIForMap(%d): %s"):format(coiledIsle, ok and type(ids) == "table" and (#ids .. " ids") or "unreadable"))
    -- every marker on the island and its child maps, and every vignette the client knows, by id and name: which of them
    -- is the surge the player sees on the map, and whether it goes at the boss's defeat
    local maps = {coiledIsle}
    local childrenOk, children = pcall(C_Map.GetMapChildrenInfo, coiledIsle, nil, true)
    if childrenOk and type(children) == "table" then
        for _, child in ipairs(children) do
            tinsert(maps, child.mapID)
        end
    end
    for _, map in ipairs(maps) do
        local listOk, list = pcall(C_AreaPoiInfo.GetAreaPOIForMap, map)
        for _, id in ipairs(listOk and type(list) == "table" and list or {}) do
            local poiOk, poi = pcall(C_AreaPoiInfo.GetAreaPOIInfo, map, id)
            local name = poiOk and poi and poi.name
            if name and issecretvalue and issecretvalue(name) then
                name = "(secret)"
            end
            tinsert(observations, ("  map %s area poi %s %q, seconds left %s"):format(tostring(map), tostring(id), tostring(name),
                tostring((select(2, pcall(C_AreaPoiInfo.GetAreaPOISecondsLeft, id))))))
        end
    end
    -- the area's task quests (a surge shows in the objective tracker with its start countdown)
    local questsOk, quests = pcall(C_TaskQuest.GetQuestsOnMap, coiledIsle)
    for _, quest in ipairs(questsOk and type(quests) == "table" and quests or {}) do
        local id = quest.questID or quest.questId
        local titleOk, title = pcall(C_TaskQuest.GetQuestInfoByQuestID, id)
        local logOk, inLog = pcall(C_QuestLog.IsOnQuest, id)
        local activeOk, active = pcall(C_TaskQuest.IsActive, id)
        tinsert(observations, ("  task quest %s %q, on quest %s, active %s, in area %s"):format(tostring(id), tostring(titleOk and title or nil),
            tostring(logOk and inLog), tostring(activeOk and active), tostring(quest.inProgress)))
    end
    local vignettesOk, guids = pcall(C_VignetteInfo.GetVignettes)
    for _, guid in ipairs(vignettesOk and type(guids) == "table" and guids or {}) do
        local infoOk, vignette = pcall(C_VignetteInfo.GetVignetteInfo, guid)
        if infoOk and vignette then
            local name, id = vignette.name, vignette.vignetteID
            if issecretvalue and (issecretvalue(name) or issecretvalue(id)) then
                name, id = "(secret)", "(secret)"
            end
            local posOk, where = pcall(function() -- a secret position errors here, not in the run
                local pos = C_VignetteInfo.GetVignettePosition(guid, coiledIsle)
                return pos and ("%.1f,%.1f"):format(pos.x * 100, pos.y * 100) or "not on the island's map"
            end)
            where = posOk and where or "unreadable"
            tinsert(observations, ("  vignette %s %q at %s"):format(tostring(id), tostring(name), where))
        end
    end
    for _, id in ipairs(curseSurges) do
        local infoOk, poi = pcall(C_AreaPoiInfo.GetAreaPOIInfo, coiledIsle, id)
        local leftOk, left = pcall(C_AreaPoiInfo.GetAreaPOISecondsLeft, id)
        tinsert(observations, ("  surge %d: on the map's list %s, marker %s, seconds left %s"):format(id, tostring(onMap[id] == true),
            not infoOk and "unreadable" or poi == nil and "none" or "shown", not leftOk and "unreadable" or tostring(left)))
    end
end

local function ObserveFirstReads(observations)
    ObserveSurges(observations)
    tinsert(observations, ("can show events %s, has data %s, has saved reminders %s, active continent %q"):format(tostring(C_EventScheduler.CanShowEvents()),
        tostring(C_EventScheduler.HasData()), tostring(C_EventScheduler.HasSavedReminders()), tostring((C_EventScheduler.GetActiveContinentName()))))
    ObserveManager(observations, "before")
    local scheduled = Call(observations, "GetScheduledEvents", C_EventScheduler.GetScheduledEvents)
    local ongoing = Call(observations, "GetOngoingEvents", C_EventScheduler.GetOngoingEvents)
    ObserveManager(observations, "after the reads")
    ObserveEvents(observations, "first read", scheduled, ongoing)
    Call(observations, "RequestEvents", C_EventScheduler.RequestEvents)
    ObserveManager(observations, "after RequestEvents")
end

addon.Tests.Async.scheduler = true
addon.Tests.Suites.scheduler = function(done)
    local observations = {}
    probeFrame = probeFrame or CreateFrame("Frame")
    firedDuring, firedAfter = {}, 0
    probeFrame:RegisterEvent("EVENT_SCHEDULER_UPDATE")
    probeFrame:SetScript("OnEvent", function()
        if calling then
            firedDuring[calling] = firedDuring[calling] + 1
        else
            firedAfter = firedAfter + 1
        end
    end)

    local ok, err = pcall(ObserveFirstReads, observations)
    calling = nil
    if not ok then -- reported, not raised, so the frame stops listening and what was observed is kept
        StopListening()
        tinsert(observations, "the probe errored: " .. tostring(err))
        done({}, observations)
        return
    end

    running = true
    print(("|cFF88CCFFKrowiAF Tests:|r scheduler: waiting %d s for the scheduler's answer"):format(waitSeconds))
    C_Timer.After(waitSeconds, function()
        StopListening()
        tinsert(observations, ("EVENT_SCHEDULER_UPDATE fired %d time(s) in the %d s after the calls"):format(firedAfter, waitSeconds))
        local scheduled = Call(observations, "GetScheduledEvents again", C_EventScheduler.GetScheduledEvents)
        local ongoing = Call(observations, "GetOngoingEvents again", C_EventScheduler.GetOngoingEvents)
        pcall(ObserveEvents, observations, "after the wait", scheduled, ongoing, true)
        ObserveManager(observations, "at the end")
        running = nil
        done({}, observations)
    end)
end