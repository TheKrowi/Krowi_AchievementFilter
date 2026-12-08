local _, addon = ...
addon.Gui.EventReminderAlertSystem = {}
local eventReminderAlertSystem = addon.Gui.EventReminderAlertSystem

-- Which reminders were shown this session, by event id, until the event ends or starts. Emptied at every login and
-- reload anyway, so they live in memory only (docs/work/2026-12-07-saved-data-owners, Decision 7; saved until then)
local shown = {
    ActiveEventPopUpsShown = {},
    ActiveEventChatMessagesShown = {},
    UpcomingCalendarEventPopUpsShown = {},
    UpcomingCalendarEventChatMessagesShown = {},
}
eventReminderAlertSystem.Shown = shown -- the events suite's chat passes clear their test events from it

-- Whether each kind's login pass (ShowActiveEventsOnPlayerEnteringWorld, ShowUpcomingCalendarEventsOnPlayerEnteringWorld)
-- ran this session; the events suite's login stories put it back to before the pass and restore it
local loginPassRan = {Active = false, Upcoming = false}
eventReminderAlertSystem.LoginPassRan = loginPassRan

-- Where the pop-ups live (issue #188, docs/work/188-event-reminder-popups). They are a queued alert system in an alert
-- container of the addon's own, the holder, so Blizzard's AlertFrame never holds or calls the addon's code. Position
-- applies to:
--   Every alert: AlertFrame goes to the offsets, a post-hook on its UpdateAnchors restacks the game's toasts by the grow
--     direction and spacing, and the holder hangs at the end of that stack, so the pop-ups continue it
--   Only event reminders: the holder alone goes to the offsets; the game's toasts stay where the game puts them
-- An addon that places the game's alerts (ElvUI, GW2_UI, EllesmereUI's mover, Dominos Roll's Alerts bar) wins: once
-- AlertFrame is anywhere else than where Blizzard or the addon put it, the addon stops placing and restacking, and new
-- pop-ups go to a queued system in AlertFrame, so that addon stacks them with its toasts.
local enum = addon.EventReminders.Enum
local everyAlert = enum.PopUpsAppliesTo.EveryAlert
local line1, line2 = enum.TimeDisplayLine1, enum.TimeDisplayLine2
local blizzardX, blizzardY = 0, 128 -- AlertFrame's anchor on UIParent (Mainline and Classic AlertFrames.xml)
local blizzardSpacing = 10 -- AlertFrameQueueMixin:AdjustAnchors (Mainline/AlertFrames.lua:243-248)
local placedX, placedY -- where the addon put AlertFrame under Every alert; nil while it is where Blizzard put it
local restacked -- the game's toasts showing carry points of the addon's, not Blizzard's

-- One pop-up setting (Options.lua): "growDirection" is eventReminders.popUps.growDirection
local function PopUp(field)
    return addon.Settings.Get("eventReminders.popUps." .. field)
end

-- A reminder's trigger (on login, on a reload or when an event starts; as pop-ups or chat lines; for active or upcoming
-- events): each field the key of its setting, or a fixed value (Tests/Events.lua). Built once here, so the refresh reads
-- them without making a table (docs/work/2026-11-25-settings-store).
local function TriggerOn(trigger, field)
    local value = trigger[field]
    if type(value) == "string" then
        return addon.Settings.Get(value)
    end
    return value
end

local triggers = {}
for _, channel in ipairs({"popUps", "chatMessages"}) do
    for _, when in ipairs({"onLogin", "onReload", "onEventStart"}) do
        local prefix = "eventReminders." .. channel .. "." .. when
        triggers[channel .. "." .. when] = {Show = prefix .. ".show", ShowInInstances = prefix .. ".showInInstances",
            ShowOnlyWhenTimeDataIsAvailable = prefix .. ".showOnlyWhenTimeDataIsAvailable"}
        triggers[channel .. "." .. when .. "Upcoming"] = {Show = prefix .. "Upcoming.show", ShowInInstances = prefix .. "Upcoming.showInInstances"}
    end
end
eventReminderAlertSystem.Triggers = triggers

-- Growing up an alert's bottom hangs on the previous one's top, growing down its top on the previous one's bottom
local function GrowPoints()
    if PopUp("growDirection") == enum.PopUpsGrowDirection.Up then
        return "BOTTOM", "TOP", PopUp("spacing")
    end
    return "TOP", "BOTTOM", -PopUp("spacing")
end

-- The plugins' skins hook this one (Plugins/ElvUI.lua, GW2_UI, EllesmereUI), so it reaches pop-ups in either system
function eventReminderAlertSystem.SetUpAlert(frame, event, duration)
    frame:SetEvent(event)
    frame.duration = duration
end

local function SetUp(frame, event, duration)
    eventReminderAlertSystem.SetUpAlert(frame, event, duration)
end

-- The holder's own stacking, on the addon's own system
local function AdjustAnchors(self, relativeAlert)
    local point, relativePoint, offset = GrowPoints()
    for alertFrame in self.alertFramePool:EnumerateActive() do
        alertFrame:ClearAllPoints()
        alertFrame:SetPoint(point, relativeAlert, relativePoint, 0, offset)
        relativeAlert = alertFrame
    end
    return relativeAlert
end

-- Blizzard's alert systems walked as AlertContainerMixin:UpdateAnchors walks them (Mainline/AlertFrames.lua:410-418);
-- returns the frame the next alert hangs on. Given a point, the queued systems' toasts are anchored again, each on the
-- chain's last frame that is no toast (AlertFrame, or the loot rolls or talking head while shown), as far from it as the
-- toasts before it take. No toast hangs on another: Blizzard's next pass anchors toast on toast without clearing the
-- points it does not set, and its pools enumerate with pairs(), whose order can change, so a toast kept on another could
-- close a loop, which SetPoint refuses with an error in that pass. Reads Blizzard's tables, writes none.
local function WalkAlertFrame(point, relativePoint, offset)
    local relativeFrame = AlertFrame.baseAnchorFrame or AlertFrame
    local base, distance = relativeFrame, 0
    local direction = point == "TOP" and -1 or 1
    for _, subSystem in ipairs(AlertFrame.alertFrameSubSystems) do
        local resultFrame = relativeFrame
        if subSystem.alertFramePool then
            for alertFrame in subSystem.alertFramePool:EnumerateActive() do
                if point then
                    distance = distance + offset
                    alertFrame:ClearAllPoints()
                    alertFrame:SetPoint(point, base, relativePoint, 0, distance)
                    distance = distance + direction * alertFrame:GetHeight()
                end
                resultFrame = alertFrame
            end
        elseif subSystem.anchorFrame and subSystem.anchorFrame:IsShown() then
            resultFrame = subSystem.anchorFrame
        end
        if not resultFrame.IsInDefaultPosition or resultFrame:IsInDefaultPosition() then
            if resultFrame == subSystem.anchorFrame then
                base, distance = resultFrame, 0
            end
            relativeFrame = resultFrame
        end
    end
    return relativeFrame
end

-- The game's alerts back as Blizzard has them: the toasts showing stacked Blizzard's way when the addon had stacked
-- them otherwise, so none keeps a point of the addon's beside the one Blizzard's next pass sets, and, when it moves,
-- AlertFrame back on its own spot
local function GiveBack(moveAlertFrame)
    if restacked then
        WalkAlertFrame("BOTTOM", "TOP", blizzardSpacing)
        restacked = false
    end
    if moveAlertFrame then
        AlertFrame:ClearAllPoints()
        AlertFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", blizzardX, blizzardY)
    end
    placedX, placedY = nil, nil
end

-- GetPoint gives secret values when the frame hangs in a chain with secret anchoring (SecretWhenAnchoringSecret in
-- SimpleScriptRegionResizingAPIDocumentation.lua); only another addon could hang AlertFrame there, so that is not here
local function IsAt(frame, x, y)
    if frame:GetNumPoints() ~= 1 then
        return false
    end
    local point, relativeTo, relativePoint, frameX, frameY = frame:GetPoint(1)
    if issecretvalue and (issecretvalue(point) or issecretvalue(relativeTo) or issecretvalue(relativePoint)
        or issecretvalue(frameX) or issecretvalue(frameY)) then
        return false
    end
    return point == "BOTTOM" and relativeTo == UIParent and relativePoint == "BOTTOM"
        and floor(frameX + 0.5) == floor(x + 0.5) and floor(frameY + 0.5) == floor(y + 0.5)
end

-- Another addon places the game's alerts once AlertFrame is anywhere else than where Blizzard or the addon put it; the
-- addon then follows it for the rest of the session
function eventReminderAlertSystem:IsFollowing()
    if self.Following then
        return true
    end
    if not self.Holder or IsAt(AlertFrame, placedX or blizzardX, placedY or blizzardY) then
        return false
    end
    self.Following = true
    if placedX then
        GiveBack(false)
    end
    -- the pop-ups showing stay in the holder until they fade, on the options' spot rather than on a toast whose pool
    -- hands it out again
    self.Holder:ClearAllPoints()
    self.Holder:SetPoint("BOTTOM", UIParent, "BOTTOM", PopUp("offsetX"), PopUp("offsetY"))
    return true
end

-- The post-hook on AlertFrame:UpdateAnchors, once per alert: under Every alert the toasts restacked by the grow
-- direction and spacing when they differ from Blizzard's (and once more on the way back to Blizzard's, so no toast keeps
-- the addon's points), then the holder at the end of the stack, its edge on the last frame's, so the first pop-up sits
-- where the next toast would. Allocates nothing.
local function Restack()
    local system = eventReminderAlertSystem
    if system.AppliesTo ~= everyAlert or system:IsFollowing() then
        return
    end
    local point, relativePoint, offset = GrowPoints()
    local blizzards = point == "BOTTOM" and offset == blizzardSpacing
    if blizzards and not restacked then
        point = nil
    end
    restacked = not blizzards
    local last = WalkAlertFrame(point, relativePoint, offset)
    local edge = relativePoint -- growing up the pop-ups start at the last frame's top, growing down at its bottom
    system.Holder:ClearAllPoints()
    system.Holder:SetPoint(edge, last, edge, 0, 0)
end

-- Places the pop-ups (and under Every alert the game's alerts) by the options: at load, from the location options'
-- setters and after a profile switch, reset or copy
function eventReminderAlertSystem:ApplyLocation()
    local holder = self.Holder
    if not holder or self:IsFollowing() then
        return
    end
    local offsetX, offsetY = PopUp("offsetX"), PopUp("offsetY")
    self.AppliesTo = PopUp("appliesTo")
    if self.AppliesTo == everyAlert then
        AlertFrame:ClearAllPoints()
        AlertFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", offsetX, offsetY)
        placedX, placedY = offsetX, offsetY
        if self:IsFollowing() then -- EllesmereUI's mover puts its own spot back inside SetPoint
            return
        end
        Restack()
    else
        if placedX then
            GiveBack(true)
        end
        holder:ClearAllPoints()
        holder:SetPoint("BOTTOM", UIParent, "BOTTOM", offsetX, offsetY)
    end
    holder:UpdateAnchors()
end

function eventReminderAlertSystem:Load()
    if not addon.Settings.Get("eventReminders.enabled") then
        return
    end

    -- At ADDON_LOADED, before the login events AlertContainerMixin:OnLoad waits for (Mainline/AlertFrames.lua:259-283)
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(10, 10) -- AlertFrame's size, so pop-ups at the same offsets sit where they always did
    Mixin(holder, AlertContainerMixin)
    holder:OnLoad()
    if holder.OnEvent then -- Classic's container waits for its login events through OnEvent (Classic/AlertFrames.lua:256-275)
        holder:SetScript("OnEvent", holder.OnEvent)
    end
    self.Holder = holder
    self.Template = "KrowiAF_EventReminderAlertFrame_" .. (addon.Settings.Get("eventReminders.compact") and "Small" or "Normal") .. "_Template"
    self.SubSystem = holder:AddQueuedAlertFrameSubSystem(self.Template, SetUp, PopUp("maxAlerts"), 100)
    self.SubSystem.AdjustAnchors = AdjustAnchors

    -- The pop-ups wait while the game holds its own alerts back (the What's New splash, the Runeforge craft)
    hooksecurefunc(AlertFrame, "SetAlertsEnabled", function(_, enabled, reason)
        holder:SetAlertsEnabled(enabled, reason)
    end)
    hooksecurefunc(AlertFrame, "UpdateAnchors", Restack)
    if AlertFrame.SetBaseAnchorFrame then -- Retail: the Trading Post and the Shop hang the alerts on their own frames
        hooksecurefunc(AlertFrame, "SetBaseAnchorFrame", Restack)
        hooksecurefunc(AlertFrame, "ResetBaseAnchorFrame", Restack)
    end
    self:ApplyLocation()
end

-- The system new pop-ups go to: the holder's, or while following another addon one in AlertFrame, made once
function eventReminderAlertSystem:GetActiveSubSystem()
    if not self:IsFollowing() then
        return self.SubSystem
    end
    if not self.FollowSubSystem then
        self.FollowSubSystem = AlertFrame:AddQueuedAlertFrameSubSystem(self.Template, SetUp, PopUp("maxAlerts"), 100)
    end
    return self.FollowSubSystem
end

function eventReminderAlertSystem:AddAlert(event, duration)
    if not self.SubSystem then
        return false
    end

    return self:GetActiveSubSystem():AddAlert(event, duration)
end

-- The pop-ups showing, in both systems, for Show me and the pictures run
function eventReminderAlertSystem:EnumerateAlerts()
    local frames = {}
    for _, subSystem in next, {self.SubSystem, self.FollowSubSystem} do
        for frame in subSystem.alertFramePool:EnumerateActive() do
            frames[#frames + 1] = frame
        end
    end
    return ipairs(frames)
end

-- Every pop-up of the addon's, showing and waiting, real reminders included (Hide placeholders, issue #364); the game's
-- own toasts stay
function eventReminderAlertSystem:HideAlerts()
    for _, subSystem in next, {self.SubSystem, self.FollowSubSystem} do
        subSystem.queuedAlerts = nil
    end
    for _, frame in self:EnumerateAlerts() do -- a list taken first, since hiding releases a frame from its pool
        frame:Hide()
    end
end

-- While the event timeline is open (Timeline/Timeline.lua) the pop-ups stay out of its way, since it shows the same
-- events (Krowi, 2026-12-05): the ones showing go, and new ones wait in the holder's queue until it closes. Pop-ups that
-- follow another addon in AlertFrame only go; the game's own container is never told to wait.
function eventReminderAlertSystem:HoldBack(hold)
    if not self.Holder then
        return
    end
    self.Holder:SetAlertsEnabled(not hold, "KrowiAF_EventTimeline") -- first, so a pop-up hidden below lets no queued one in
    if hold then
        for _, frame in self:EnumerateAlerts() do -- a list taken first, since hiding releases a frame from its pool
            frame:Hide()
        end
    end
end

-- Placeholder reminders on copies of the player's enabled events, so the real ones keep their details, and only while
-- one more can show, so none waits, also not while the game holds its alerts back (issue #364). worldFirst: the event
-- list's Show me starts with the world events, the reminders' with the calendar ones. Returns how many it showed.
local placeholderTypes = {
    {Type = "Calendar", On = "eventReminders.calendarEvents"},
    {Type = "Widget", On = "eventReminders.widgetEvents"},
    {Type = "World", On = "eventReminders.worldEvents"}
}

function eventReminderAlertSystem:ShowPlaceholders(worldFirst, duration)
    if not self.SubSystem then -- no alert container: the feature did not start (Features.lua), which greys the buttons that call this
        return 0
    end
    local subSystem = self:GetActiveSubSystem()
    local shown, endTime = 0, GetServerTime() + 2 * 60 * 60
    local first, last, step = 1, #placeholderTypes, 1
    if worldFirst then
        first, last, step = last, first, -1
    end
    for i = first, last, step do
        local eventType = placeholderTypes[i]
        for _, event in next, addon.Data.Events[KrowiAF.Enum.EventType[eventType.Type]] or {} do
            if addon.Settings.GetEntry(eventType.On, event.Id) and event.Category and subSystem:CanShowMore() then
                local name = event.Name or event.Category.Name or addon.L["Placeholder"]
                local placeholder = setmetatable({EventDetails = {Name = name, EndTime = endTime}}, {__index = event})
                if self:AddAlert(placeholder, duration) then
                    shown = shown + 1
                end
            end
        end
    end
    return shown
end

local gameLocale = GetLocale()
if gameLocale == "enGB" then
	gameLocale = "enUS"
end

-- The C library's date names the days and months in English, so other clients get the addon's own names; a field read
-- on every call, so the events suite (Tests/Events.lua) can run that path on an English client
eventReminderAlertSystem.LocalizeDateNames = gameLocale ~= "enUS"

-- The first three characters of a name, as %a and %b write them; string.sub counts bytes and would cut a two-byte letter
-- of a Cyrillic, Spanish or French name in half. A shorter name, such as koKR's months, stays whole
local firstThreeCharacters = "^" .. ("[%z\1-\127\194-\244][\128-\191]*"):rep(3)
local function Abbreviate(name)
    return name:match(firstThreeCharacters) or name
end

-- time: the moment the line shows, whose day and month the names are
local function LocalizeDateFormat(time)
    local dateFormat = addon.Settings.Get("eventReminders.dateTimeFormat.startTimeAndEndTime")
    if not eventReminderAlertSystem.LocalizeDateNames then
        return dateFormat
    end
    local hasB = dateFormat:find("%B", 1, true) ~= nil
    local hasb = dateFormat:find("%b", 1, true) ~= nil
    local hasA = dateFormat:find("%A", 1, true) ~= nil
    local hasa = dateFormat:find("%a", 1, true) ~= nil
    if hasB or hasb or hasA or hasa then
        local dateTable = date("*t", time)
        if hasB then
            dateFormat = dateFormat:gsub("%%B", addon.MonthNames[dateTable.month])
        end
        if hasb then
            dateFormat = dateFormat:gsub("%%b", Abbreviate(addon.MonthNames[dateTable.month]))
        end
        if hasA then
            dateFormat = dateFormat:gsub("%%A", addon.WeekdayNames[dateTable.wday])
        end
        if hasa then
            dateFormat = dateFormat:gsub("%%a", Abbreviate(addon.WeekdayNames[dateTable.wday]))
        end
    end
    return dateFormat
end

-- The date format and the names always describe the same moment
local function FormatDate(time)
    return tostring(date(LocalizeDateFormat(time), time))
end

local function GetSecondsLeftFormattedText(secondsLeft)
    local days = floor(secondsLeft / 86400)
    local hours = floor(mod(secondsLeft, 86400) / 3600)
    local minutes = floor(mod(secondsLeft, 3600) / 60)
    local seconds = floor(mod(secondsLeft, 60))
    local timeLeft = days > 0 and format(DAYS_ABBR, days) or ""
    timeLeft = timeLeft .. (days > 0 and " " or "") .. (hours > 0 and format(HOURS_ABBR, hours) or "")
    timeLeft = timeLeft .. (hours > 0 and " " or "") .. (minutes > 0 and format(MINUTES_ABBR, minutes) or "")
    timeLeft = timeLeft .. (minutes > 0 and " " or "") .. (seconds > 0 and format(SECONDS_ABBR, seconds) or "")
    return timeLeft
end

function eventReminderAlertSystem:GetRuntimeText(event, chat)
    local runtime, timeLeft

    if event.EventDetails == nil or event.EventDetails.EndTime == nil then
        if event.MapId then
            event.EventDetails = addon.EventReminders.EventData.GetWorldEventDetails(event)
            if event.EventDetails == nil or event.EventDetails.EndTime == nil then
                return addon.L["No time data available"], ""
            end
        else
            return addon.L["No time data available"], ""
        end
    end

    if addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.TimeLeft or addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.TimeLeft or chat then
        local secondsLeft = event.EventDetails.EndTime - GetServerTime()
        timeLeft = GetSecondsLeftFormattedText(secondsLeft)
    end

    if chat then
        return timeLeft
    end

    if addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.EndTime then
        runtime = FormatDate(event.EventDetails.EndTime)
    elseif addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.TimeLeft then
        runtime = timeLeft
    end

    if addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.None or addon.Settings.Get("eventReminders.compact") then
        return runtime
    elseif addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.EndTime then
        return runtime .. "\n" .. FormatDate(event.EventDetails.EndTime)
    elseif addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.TimeLeft then
        return runtime .. "\n" .. timeLeft
    end

    return runtime
end

function eventReminderAlertSystem:GetUpcomingText(event)
    local runtime, timeLeft

    if addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.TimeLeft or addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.TimeLeft then
        local secondsLeft = event.UpcomingEventDetails.StartTime - GetServerTime()
        timeLeft = GetSecondsLeftFormattedText(secondsLeft)
    end

    -- Line 1's End Time shows when an upcoming event starts: the frame puts "In" before it, and the time left counts to
    -- the start (issue #247). Line 2's, with no "In" before it, shows when it ends
    if addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.EndTime then
        runtime = FormatDate(event.UpcomingEventDetails.StartTime)
    elseif addon.Settings.Get("eventReminders.timeDisplay.line1") == line1.TimeLeft then
        runtime = timeLeft
    end

    if addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.None or addon.Settings.Get("eventReminders.compact") then
        return runtime
    elseif addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.EndTime then
        return runtime .. "\n" .. FormatDate(event.UpcomingEventDetails.EndTime)
    elseif addon.Settings.Get("eventReminders.timeDisplay.line2") == line2.TimeLeft then
        return runtime .. "\n" .. timeLeft
    end

    return runtime
end

local placeholderEpoch = 9999999999
local function ShowActiveEventPopUp(self, event, canShow, canShowWithTimeDataOnly, currentTime)
    if not canShow then
        return
    end
    if shown.ActiveEventPopUpsShown[event.Id] then
        if shown.ActiveEventPopUpsShown[event.Id] == placeholderEpoch then
            shown.ActiveEventPopUpsShown[event.Id] = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        end
        return
    end
    if not canShowWithTimeDataOnly or (canShowWithTimeDataOnly and event.EventDetails and event.EventDetails.EndTime) then
        shown.ActiveEventPopUpsShown[event.Id] = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        if shown.ActiveEventPopUpsShown[event.Id] >= currentTime then
            if not self:AddAlert(event, addon.Settings.Get("eventReminders.popUps.fadeDelay")) then
                shown.ActiveEventPopUpsShown[event.Id] = nil
            end
        end
    end
end

-- The chat reminders print through this field, read on every call, so the events suite (Tests/Events.lua) can count
-- their lines
eventReminderAlertSystem.Print = function(...)
    print(...)
end

local printOnceActiveEvents
local function ShowActiveEventChatMessage(self, event, canShow, canShowWithTimeDataOnly, currentTime)
    if not canShow then
        return
    end
    if shown.ActiveEventChatMessagesShown[event.Id] then
        if shown.ActiveEventChatMessagesShown[event.Id] == placeholderEpoch then
            shown.ActiveEventChatMessagesShown[event.Id] = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        end
        return
    end
    if not canShowWithTimeDataOnly or (canShowWithTimeDataOnly and event.EventDetails and event.EventDetails.EndTime) then
        local endTime = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        if endTime < currentTime then
            -- Ended, though its source still lists it: no line and no record, which the same refresh would drop again; a
            -- header printed for it came back on every refresh (docs/work/2026-10-28-active-events-chat-repeat)
            return
        end
        shown.ActiveEventChatMessagesShown[event.Id] = endTime
        local runtime = self:GetRuntimeText(event, true) -- before the header, so an error leaves no header without a line
        if not printOnceActiveEvents then
            self.Print(addon.Metadata.Title, "-", addon.L["Active events"] .. ":")
            printOnceActiveEvents = true
        end
        self.Print("    -", event.EventDetails and event.EventDetails.Name or addon.L["Collecting data"], "(" .. runtime .. ")")
    end
end

function eventReminderAlertSystem:ShowActiveEvents(popUpsOptions, chatMessagesOptions, currentTime, activeEvents)
    local isInInstance = (select(3, GetInstanceInfo())) ~= 0
    local canShowPopUps = TriggerOn(popUpsOptions, "Show") and (not isInInstance or (TriggerOn(popUpsOptions, "ShowInInstances") and isInInstance))
    local canShowChatMessages = TriggerOn(chatMessagesOptions, "Show") and (not isInInstance or (TriggerOn(chatMessagesOptions, "ShowInInstances") and isInInstance))
    local canShowPopUpsWithTimeDataOnly = TriggerOn(popUpsOptions, "ShowOnlyWhenTimeDataIsAvailable")
    local canShowChatMessagesWithTimeDataOnly = TriggerOn(chatMessagesOptions, "ShowOnlyWhenTimeDataIsAvailable")

    if not canShowPopUps and not canShowChatMessages then
        return
    end

    activeEvents = activeEvents or addon.EventReminders.EventData.GetActiveEvents(true)
    printOnceActiveEvents = nil -- also after a pass an error stopped
    for _, event in next, activeEvents do
        ShowActiveEventPopUp(self, event, canShowPopUps, canShowPopUpsWithTimeDataOnly, currentTime)
        ShowActiveEventChatMessage(self, event, canShowChatMessages, canShowChatMessagesWithTimeDataOnly, currentTime)
    end
    printOnceActiveEvents = nil

    return true
end

local function ShowUpcomingCalendarEventPopUp(self, event, canShow, currentTime)
    if not canShow then
        return
    end
    if shown.UpcomingCalendarEventPopUpsShown[event.Id] then
        return
    end
    local occurrence = addon.EventData.GetNextEventOccurance(event.Id)
    if not (occurrence and occurrence.StartTime) then
        return
    end
    shown.UpcomingCalendarEventPopUpsShown[event.Id] = occurrence.StartTime
    if shown.UpcomingCalendarEventPopUpsShown[event.Id] < currentTime + (addon.Settings.Get("eventReminders.upcomingCalendarEvents.days") * 24 * 60 * 60) then
        if not self:AddAlert(event, addon.Settings.Get("eventReminders.popUps.fadeDelay")) then
            shown.UpcomingCalendarEventPopUpsShown[event.Id] = nil
        end
    end
end

local printOnceUpcomingCalendarEvents
local function ShowUpcomingCalendarEventChatMessage(self, event, canShow, currentTime)
    if not canShow then
        return
    end
    if shown.UpcomingCalendarEventChatMessagesShown[event.Id] then
        return
    end
    if not printOnceUpcomingCalendarEvents then
        self.Print(addon.Metadata.Title, "-", addon.L["Upcoming Calendar Events"] .. ":")
        printOnceUpcomingCalendarEvents = true
    end
    local occurrence = addon.EventData.GetNextEventOccurance(event.Id)
    if not (occurrence and occurrence.StartTime) then
        return
    end
    shown.UpcomingCalendarEventChatMessagesShown[event.Id] = occurrence.StartTime
    if shown.UpcomingCalendarEventChatMessagesShown[event.Id] < currentTime + (addon.Settings.Get("eventReminders.upcomingCalendarEvents.days") * 24 * 60 * 60) then
        self.Print("    -", occurrence.Name, "(In " .. GetSecondsLeftFormattedText(occurrence.StartTime - currentTime) .. ")")
    end
end

function eventReminderAlertSystem:ShowUpcomingCalendarEvents(popUpsOptions, chatMessagesOptions, currentTime, upcomingCalendarEvents)
    if not addon.Settings.Get("eventReminders.upcomingCalendarEvents.enabled") then
        return
    end

    local isInInstance = (select(3, GetInstanceInfo())) ~= 0
    local canShowPopUps = TriggerOn(popUpsOptions, "Show") and (not isInInstance or (TriggerOn(popUpsOptions, "ShowInInstances") and isInInstance))
    local canShowChatMessages = TriggerOn(chatMessagesOptions, "Show") and (not isInInstance or (TriggerOn(chatMessagesOptions, "ShowInInstances") and isInInstance))

    if not canShowPopUps and not canShowChatMessages then
        return
    end

    upcomingCalendarEvents = upcomingCalendarEvents or addon.EventReminders.EventData.GetUpcomingCalendarEvents()
    for _, event in next, upcomingCalendarEvents do
        ShowUpcomingCalendarEventPopUp(self, event, canShowPopUps, currentTime)
        ShowUpcomingCalendarEventChatMessage(self, event, canShowChatMessages, currentTime)
    end
    printOnceUpcomingCalendarEvents = nil

    return true
end

local refreshCallbacks = {}

local refreshTicker
local lastRefreshInterval

local refreshStartReasons = {
    Alerts = false,
    Callbacks = false
}

local function GetRefreshInterval()
    local interval = addon.Settings.Get("eventReminders.refreshInterval")
    if not interval or interval < 1 then
        interval = 1
    end
    return interval
end

local function CancelRefreshTicker()
    if refreshTicker then
        refreshTicker:Cancel()
        refreshTicker = nil
        lastRefreshInterval = nil
    end
end

local function ForgetEnded(records, currentTime)
    for id, endTime in next, records do
        if endTime < currentTime then
            records[id] = nil
        end
    end
end

-- The records of the active events' reminders whose event has ended, dropped on every refresh; the events suite runs
-- the same step (Tests/Events.lua)
function eventReminderAlertSystem:ForgetEndedReminders(currentTime)
    ForgetEnded(shown.ActiveEventPopUpsShown, currentTime)
    ForgetEnded(shown.ActiveEventChatMessagesShown, currentTime)
end

-- The refresh's "When an event starts" reminders and the clean-up after them; the events suite runs it on its own
-- events (Tests/Events.lua, the login stories). Without lists, each kind reads its events itself. A kind reminds nothing
-- until its login pass ran: the side buttons start the refresh as soon as their window shows, and a refresh within the
-- login delays reminded every running event, which the login pass then reminded again
-- (docs/work/2026-12-08-event-reminder-lists).
function eventReminderAlertSystem:RemindOnRefresh(currentTime, activeEvents, upcomingCalendarEvents)
    if loginPassRan.Active then
        self:ShowActiveEvents(triggers["popUps.onEventStart"], triggers["chatMessages.onEventStart"], currentTime, activeEvents)
    end
    if loginPassRan.Upcoming then
        self:ShowUpcomingCalendarEvents(triggers["popUps.onEventStartUpcoming"], triggers["chatMessages.onEventStartUpcoming"], currentTime, upcomingCalendarEvents)
    end
    self:ForgetEndedReminders(currentTime)
end

local Refresh
local function EnsureRefreshTicker(self)
    local interval = GetRefreshInterval()
    if refreshTicker and lastRefreshInterval == interval then
        return
    end

    CancelRefreshTicker()
    lastRefreshInterval = interval
    refreshTicker = C_Timer.NewTicker(interval, function()
        Refresh(self)
    end)
end

local function UpdateRefreshTickerState(self)
    if refreshStartReasons.Alerts or refreshStartReasons.Callbacks then
        EnsureRefreshTicker(self)
    else
        CancelRefreshTicker()
    end
end

function Refresh(self)
    -- If the user changed the interval in options, reschedule the ticker.
    EnsureRefreshTicker(self)

    local hasCallbacks = next(refreshCallbacks) ~= nil
    local refreshedActiveEvents
    local refreshedUpcomingCalendarEvents
    if hasCallbacks then
        refreshedActiveEvents = addon.EventReminders.EventData.GetActiveEvents(true)
        if addon.Settings.Get("eventReminders.upcomingCalendarEvents.enabled") then
            refreshedUpcomingCalendarEvents = addon.EventReminders.EventData.GetUpcomingCalendarEvents()
        end
    end

    local currentTime = GetServerTime() -- the realm's clock, which the events' sources use
    self:RemindOnRefresh(currentTime, refreshedActiveEvents, refreshedUpcomingCalendarEvents)

    for _, callback in next, refreshCallbacks do
        local ok, err = pcall(callback, currentTime, refreshedActiveEvents, refreshedUpcomingCalendarEvents)
        if not ok then
            geterrorhandler()(err)
        end
    end
end

local function StartRefresh(self, reason)
    if reason then
        refreshStartReasons[reason] = true
    end

    UpdateRefreshTickerState(self)
end

function eventReminderAlertSystem:StartRefreshTicker()
    if not addon.Settings.Get("eventReminders.enabled") then
        return
    end
    StartRefresh(self, "Callbacks")
end

function eventReminderAlertSystem:RegisterOnRefresh(key, callback)
    if not key or not callback then
        return
    end
    refreshCallbacks[key] = callback
    -- Ensure the ticker is running if something depends on it.
    self:StartRefreshTicker()
end

function eventReminderAlertSystem:UnregisterOnRefresh(key)
    if not key then
        return
    end
    refreshCallbacks[key] = nil

    if next(refreshCallbacks) == nil then
        refreshStartReasons.Callbacks = false
        UpdateRefreshTickerState(self)
    end
end

-- The login passes, after their delays (EventReminders.lua). Given a list (the events suite's login stories), a pass
-- reads its events from it instead of the game.
function eventReminderAlertSystem:ShowActiveEventsOnPlayerEnteringWorld(popUpsOptions, chatMessagesOptions, activeEvents)
    if not addon.Settings.Get("eventReminders.enabled") then
        return
    end
    loginPassRan.Active = true -- also when it shows nothing below: the refresh may remind from now on

    wipe(shown.ActiveEventPopUpsShown)
    wipe(shown.ActiveEventChatMessagesShown)

    local currentTime = GetServerTime()

    if popUpsOptions and not TriggerOn(popUpsOptions, "Show") then
        for _, event in next, activeEvents or addon.EventReminders.EventData.GetActiveEvents(true) do
            shown.ActiveEventPopUpsShown[event.Id] = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        end
    end
    if chatMessagesOptions and not TriggerOn(chatMessagesOptions, "Show") then
        for _, event in next, activeEvents or addon.EventReminders.EventData.GetActiveEvents(true) do
            shown.ActiveEventChatMessagesShown[event.Id] = event.EventDetails and event.EventDetails.EndTime or placeholderEpoch
        end
    end

    if not self:ShowActiveEvents(popUpsOptions, chatMessagesOptions, currentTime, activeEvents) then
        return
    end

    StartRefresh(self, "Alerts")
end

function eventReminderAlertSystem:ShowUpcomingCalendarEventsOnPlayerEnteringWorld(popUpsOptions, chatMessagesOptions, upcomingCalendarEvents)
    if not addon.Settings.Get("eventReminders.enabled") then
        return
    end
    -- Also with Upcoming Holidays off: switched on later this session, the refresh reminds each holiday once, as Krowi
    -- chose on 2026-12-08 (docs/work/2026-12-08-event-reminder-lists, Decision 1)
    loginPassRan.Upcoming = true
    if not addon.Settings.Get("eventReminders.upcomingCalendarEvents.enabled") then
        return
    end

    wipe(shown.UpcomingCalendarEventPopUpsShown)
    wipe(shown.UpcomingCalendarEventChatMessagesShown)

    local currentTime = GetServerTime()

    if popUpsOptions and not TriggerOn(popUpsOptions, "Show") then
        for _, event in next, upcomingCalendarEvents or addon.EventReminders.EventData.GetUpcomingCalendarEvents() do
            local occurrence = addon.EventData.GetNextEventOccurance(event.Id)
            if occurrence and occurrence.StartTime then
                shown.UpcomingCalendarEventPopUpsShown[event.Id] = occurrence.StartTime
            end
        end
    end
    if chatMessagesOptions and not TriggerOn(chatMessagesOptions, "Show") then
        for _, event in next, upcomingCalendarEvents or addon.EventReminders.EventData.GetUpcomingCalendarEvents() do
            local occurrence = addon.EventData.GetNextEventOccurance(event.Id)
            if occurrence and occurrence.StartTime then
                shown.UpcomingCalendarEventChatMessagesShown[event.Id] = occurrence.StartTime
            end
        end
    end

    if not self:ShowUpcomingCalendarEvents(popUpsOptions, chatMessagesOptions, currentTime, upcomingCalendarEvents) then
        return
    end

    StartRefresh(self, "Alerts")
end