local addonName, addon = ...
addon.Tests.PopUps = {}
local popUps = addon.Tests.PopUps

-- The event reminder pop-ups and Blizzard's alert frame (issues #188 and #364, docs/work/188-event-reminder-popups):
-- where the location options put the pop-ups, whether the addon changes how the game's own toasts stack, whether it
-- follows another addon that places the game's alerts, and what Show placeholders and Hide placeholders do. Also the
-- event reminder side buttons after a Side Button Anchor change (docs/work/2026-11-04-side-button-anchor). Every
-- scenario goes through the options' own setters (Features/EventReminders/Options.lua) and puts back what it changed; it hides
-- and dequeues only the addon's own pop-ups, so a run also clears the reminders showing at the time.
--
-- In game (/kaftest popups) the scenarios read the real AlertFrame; headlessly (.claude/tools/headless/run-tests.lua)
-- they read a model of Blizzard's alert container, queue and frame pool (Blizzard_FrameXML/Mainline/AlertFrames.lua,
-- Classic/AlertFrames.lua). The headless env can also load the addon again (Reload), show one of the game's toasts and
-- hold the game's alerts back, which the game cannot do from addon code without tainting Blizzard's alerts, so those
-- scenarios SKIP in game. After the scenarios the game run shows the placeholders and hides them, each step with a
-- banner and a screenshot, then reports the addon's Lua errors of the session from BugGrabber.

-- The feature's settings below the pages (Features.lua: Features.<Name>.Settings, docs/work/2026-11-12-event-reminders)
local location = "Features.EventReminders.Settings.PopUps.Location."

local function System()
    return addon.Gui.EventReminderAlertSystem
end

-- An option as the player's click reaches it: its node in the AceConfig tables, by its path below the pages
local function Node(path)
    local node = addon.Options.OptionsTable
    for key in path:gmatch("[^%.]+") do
        node = node and node.args and node.args[key]
    end
    return node
end

local function SetOption(path, value)
    Node(path).set(nil, value)
end

local function GetOption(path)
    return Node(path).get()
end

local subSystems = {}
local function KafSubSystems()
    wipe(subSystems)
    local system = System()
    subSystems[#subSystems + 1] = system.SubSystem
    subSystems[#subSystems + 1] = system.FollowSubSystem
    return subSystems
end

local function IsKaf(subSystem)
    local system = System()
    return subSystem == system.SubSystem or subSystem == system.FollowSubSystem
end

local function Count()
    local shown, queued = 0, 0
    for _, subSystem in ipairs(KafSubSystems()) do
        shown = shown + subSystem:GetNumVisibleAlerts()
        queued = queued + subSystem:GetNumQueuedAlerts()
    end
    return shown, queued
end

local function FirstPopUp()
    for _, subSystem in ipairs(KafSubSystems()) do
        for frame in subSystem.alertFramePool:EnumerateActive() do
            return frame
        end
    end
end

-- The suite's own cleanup: empties the addon's queues and hides its pop-ups, as a right click hides one
local function ClearPopUps()
    local frames = {}
    for _, subSystem in ipairs(KafSubSystems()) do
        subSystem.queuedAlerts = nil
        for frame in subSystem.alertFramePool:EnumerateActive() do
            frames[#frames + 1] = frame
        end
    end
    for _, frame in ipairs(frames) do
        frame:Hide()
    end
end

-- The most pop-ups at a time, 2 for a scenario, on every system of the addon's that exists
local function SetMaxAlerts(max)
    local before = {}
    for _, subSystem in ipairs(KafSubSystems()) do
        before[subSystem] = subSystem.maxAlerts
        subSystem.maxAlerts = max
    end
    return before
end

local function RestoreMaxAlerts(before)
    for subSystem, max in next, before do
        subSystem.maxAlerts = max
    end
end

local function CalendarEvents()
    return addon.Data.Events[KrowiAF.Enum.EventType.Calendar] or {}
end

local function SaveDetails()
    local saved = {}
    for id, event in next, CalendarEvents() do
        saved[id] = event.EventDetails or false
    end
    return saved
end

local function RestoreDetails(saved)
    for id, event in next, CalendarEvents() do
        if saved[id] ~= nil then
            event.EventDetails = saved[id] or nil
        end
    end
end

local function RealEvent()
    for _, event in next, CalendarEvents() do
        if event.Category then
            return event
        end
    end
end

-- A frame's first anchor and how many it has, to tell whether something moved it
local function Anchor(frame)
    if not frame then
        return "none"
    end
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    local relative = relativeTo == UIParent and "UIParent" or (relativeTo and relativeTo:GetName()) or tostring(relativeTo)
    return ("%s %s %s %d %d #%d"):format(tostring(point), tostring(relative), tostring(relativePoint), floor((x or 0) + 0.5), floor((y or 0) + 0.5), frame:GetNumPoints())
end

-- The last frame of an anchor chain before UIParent: where a pop-up really hangs
local function AnchorRoot(frame)
    for _ = 1, 50 do
        local _, relativeTo = frame:GetPoint(1)
        if not relativeTo or relativeTo == UIParent then
            return frame
        end
        frame = relativeTo
    end
end

local function WhatMoves(change)
    local system = System()
    local alertFrameBefore, holderBefore = Anchor(AlertFrame), Anchor(system.Holder)
    change()
    local moved = {}
    if Anchor(AlertFrame) ~= alertFrameBefore then
        moved[#moved + 1] = "Blizzard's alert frame"
    end
    if Anchor(system.Holder) ~= holderBefore then
        moved[#moved + 1] = "the holder"
    end
    return #moved == 0 and "nothing" or table.concat(moved, " and ")
end

-- What a change of the Y offset moves, through its setter, then the offset back
local function NudgeOffset()
    local offsetY = GetOption(location .. "OffsetY")
    local moves = WhatMoves(function()
        SetOption(location .. "OffsetY", offsetY + 1)
    end)
    SetOption(location .. "OffsetY", offsetY)
    return moves
end

-- Who wrote the stacking function of each of Blizzard's own queued alert systems: Blizzard (secure), the addon, another
local function ToastOwners()
    local owners, labels = {}, {}
    for _, subSystem in ipairs(AlertFrame.alertFrameSubSystems) do
        if subSystem.alertFramePool and not IsKaf(subSystem) then
            local secure, taintedBy = issecurevariable(subSystem, "AdjustAnchors")
            local owner = secure and "Blizzard's" or taintedBy == addonName and "KAF's" or "another addon's"
            if not owners[owner] then
                owners[owner] = true
                labels[#labels + 1] = owner
            end
        end
    end
    table.sort(labels)
    return #labels == 0 and "none" or table.concat(labels, " and ")
end

-- [[ The side buttons ]] --
-- The event reminder side buttons and their Side Button Anchor (docs/work/2026-11-04-side-button-anchor): in game on
-- the real achievement window, which the scenarios open and close the addon's own way (Tests/Escape.lua), never the
-- world map; headlessly on the runner's models of both

local sideButtonsAnchor = "Features.EventReminders.Settings.General.Style.SideButtonsAnchor"
local achievementWindow = addon.EventReminders.Enum.SideButtonsAnchor.AchievementWindow -- the option's values
local worldMap = addon.EventReminders.Enum.SideButtonsAnchor.WorldMap

local function SideButtonSystem()
    return addon.Gui.EventReminderSideButtonSystem
end

-- The side buttons made so far, by the names SideButtonSystem.lua gives them
local function SideButtons()
    local buttons = {}
    while _G["KrowiAF_AchievementFrameSideButton" .. (#buttons + 1)] do
        buttons[#buttons + 1] = _G["KrowiAF_AchievementFrameSideButton" .. (#buttons + 1)]
    end
    return buttons
end

-- An active event that is never registered, so its button reads only its own times
local function TestEvent()
    local now = GetServerTime()
    return {Id = "kaftest-side-button", Icon = 134400, EventDetails = {Name = "Test", StartTime = now - 60, EndTime = now + 600}}
end

local function OpenWindow(env)
    if env.OpenAnchor then
        env.LoadAchievementUI()
        env.OpenAnchor("AchievementFrame")
    else
        KrowiAF_ToggleAchievementFrame(addonName, "Achievements", nil, true) -- the addon's own path: a plain Show
    end
end

local function CloseWindow(env)
    if env.CloseAnchor then
        env.CloseAnchor("AchievementFrame")
    elseif AchievementFrame then
        AchievementFrame:Hide()
    end
end

-- How often the side buttons refresh while func runs
local function CountRefreshes(func)
    local system = SideButtonSystem()
    local refresh, count = system.Refresh, 0
    system.Refresh = function(...)
        count = count + 1
        return refresh(...)
    end
    local ok, err = pcall(func)
    system.Refresh = refresh
    if not ok then
        error(err, 0)
    end
    return count
end

local function Times(count)
    return count == 0 and "none" or count == 1 and "one" or "more than one"
end

-- Runs observe with the achievement window closed, then puts the anchor and the window back as they were
local function SideButtonScenario(env, observe)
    -- the feature not started this session (Features.lua), or switched off since (the reminders-off scenario)
    if not (addon.Features.IsStarted("EventReminders") and addon.Settings.Get("eventReminders.enabled")) then
        return nil, "event reminders are off"
    end
    local anchor = GetOption(sideButtonsAnchor)
    local wasOpen = AchievementFrame and AchievementFrame:IsShown()
    CloseWindow(env)
    local ok, got = pcall(observe)
    CloseWindow(env)
    SetOption(sideButtonsAnchor, anchor)
    if wasOpen then
        OpenWindow(env)
    end
    if not ok then
        error(got, 0)
    end
    return got
end

-- Observe(env) returns the line's value, or nil and why it cannot run here
popUps.Scenarios = {
    {Name = "toast-anchoring",
        Observe = function()
            return ToastOwners()
        end,
        Recorded = "Blizzard's",
        Target = "Blizzard's"},
    {Name = "offset-change",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            return NudgeOffset()
        end,
        Recorded = "Blizzard's alert frame",
        Target = "Blizzard's alert frame"},
    {Name = "only-reminders",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            local appliesTo = Node(location .. "AppliesTo")
            if not appliesTo then
                return "no such setting"
            end
            local before = appliesTo.get()
            appliesTo.set(nil, addon.EventReminders.Enum.PopUpsAppliesTo.EventReminders)
            local moves = NudgeOffset()
            appliesTo.set(nil, before)
            return moves
        end,
        Recorded = "the holder",
        Target = "the holder"},
    {Name = "placeholders",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            ClearPopUps()
            local saved, maxAlerts = SaveDetails(), SetMaxAlerts(2)
            Node(location .. "ShowPlaceholder").func()
            local shown, queued = Count()
            ClearPopUps()
            RestoreMaxAlerts(maxAlerts)
            RestoreDetails(saved)
            return ("shown %d, queued %d"):format(shown, queued)
        end,
        Recorded = "shown 2, queued 0",
        Target = "shown 2, queued 0",
        RecordedClassic = "shown 2, queued 0",
        TargetClassic = "shown 2, queued 0"},
    {Name = "placeholder-details",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            ClearPopUps()
            local saved = SaveDetails()
            Node(location .. "ShowPlaceholder").func()
            local changed = 0
            for id, event in next, CalendarEvents() do
                if (event.EventDetails or false) ~= saved[id] then
                    changed = changed + 1
                end
            end
            ClearPopUps()
            RestoreDetails(saved)
            return changed > 0 and "changed" or "unchanged"
        end,
        Recorded = "unchanged",
        Target = "unchanged"},
    {Name = "hide",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            local hide = Node(location .. "HidePlaceholder")
            if not hide then
                return "no Hide"
            end
            ClearPopUps()
            local saved, maxAlerts = SaveDetails(), SetMaxAlerts(2)
            Node(location .. "ShowPlaceholder").func()
            System():AddAlert(RealEvent(), 60)
            hide.func()
            local shown, queued = Count()
            ClearPopUps()
            RestoreMaxAlerts(maxAlerts)
            RestoreDetails(saved)
            return ("%d showing, %d waiting"):format(shown, queued)
        end,
        Recorded = "0 showing, 0 waiting",
        Target = "0 showing, 0 waiting"},
    -- While the event timeline shows, the pop-ups wait (docs/work/2026-12-05-event-timeline, the alert system's
    -- HoldBack): those showing are hidden, new ones queue, and once it closes the queue shows again, as Blizzard's
    -- container shows a queue when its alerts are enabled again (AlertFrames.lua SetEnabledFlag)
    {Name = "timeline-hold",
        Observe = function()
            if not System().SubSystem then
                return nil, "event reminders were off at login"
            end
            ClearPopUps()
            local saved, maxAlerts = SaveDetails(), SetMaxAlerts(2)
            -- copies of a real event with details of their own, as the placeholders are made, which never queue (issue #364)
            local function AddCopy()
                local copy = setmetatable({EventDetails = {Name = "Test", EndTime = GetServerTime() + 7200}}, {__index = RealEvent()})
                System():AddAlert(copy, 60)
            end
            local ok, result = pcall(function()
                AddCopy()
                AddCopy()
                local before = Count()
                System():HoldBack(true)
                local held = Count()
                AddCopy()
                AddCopy()
                local addedShown, addedQueued = Count()
                System():HoldBack(false)
                local afterShown, afterQueued = Count()
                return ("showing %d; held: %d showing; two more: %d showing, %d waiting; let go: %d showing, %d waiting"):format(before, held,
                    addedShown, addedQueued, afterShown, afterQueued)
            end)
            System():HoldBack(false)
            ClearPopUps()
            RestoreMaxAlerts(maxAlerts)
            RestoreDetails(saved)
            if not ok then
                error(result, 0)
            end
            return result
        end,
        Recorded = "showing 2; held: 0 showing; two more: 0 showing, 2 waiting; let go: 1 showing, 1 waiting",
        Target = "showing 2; held: 0 showing; two more: 0 showing, 2 waiting; let go: 1 showing, 1 waiting"},
    {Name = "every-alert-grow-down",
        Observe = function(env)
            if not env.ShowGameToast then
                return nil, "headless only: shows one of the game's toasts"
            end
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Down)
            local toast = env.ShowGameToast()
            local point, relativeTo, relativePoint = toast:GetPoint(1)
            local where = relativeTo ~= AlertFrame and "elsewhere"
                or point == "TOP" and relativePoint == "BOTTOM" and "below the alert frame"
                or point == "BOTTOM" and relativePoint == "TOP" and "above the alert frame"
                or "elsewhere"
            env.HideGameToasts()
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Up)
            return where
        end,
        Recorded = "below the alert frame",
        Target = "below the alert frame"},
    -- Back to growing up while a toast shows, then another toast: the first must not keep the addon's top point beside
    -- the bottom point Blizzard's pass gives it, which would stretch it
    {Name = "every-alert-grow-back",
        Observe = function(env)
            if not env.ShowGameToast then
                return nil, "headless only: shows one of the game's toasts"
            end
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Down)
            local toast = env.ShowGameToast()
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Up)
            env.ShowGameToast()
            local point, relativeTo, relativePoint = toast:GetPoint(1)
            local where = relativeTo == AlertFrame and point == "BOTTOM" and relativePoint == "TOP" and "above the alert frame" or "elsewhere"
            local points = toast:GetNumPoints()
            env.HideGameToasts()
            return ("%d point%s, %s"):format(points, points == 1 and "" or "s", where)
        end,
        Recorded = "1 point, above the alert frame",
        Target = "1 point, above the alert frame"},
    -- Growing down, two toasts whose order in their pool changes before the next pass, as the game's pairs() order can:
    -- Blizzard's pass anchors toast to toast without clearing, so a toast that kept a point on another would close a loop,
    -- which SetPoint refuses with an error inside Blizzard's pass
    {Name = "every-alert-reorder",
        Observe = function(env)
            if not env.ShowGameToast then
                return nil, "headless only: shows the game's toasts in an order it picks"
            end
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Down)
            env.ShowGameToast()
            env.ShowGameToast()
            env.ReorderGameToasts()
            local ok = pcall(env.ShowGameToast, true)
            env.HideGameToasts()
            SetOption(location .. "GrowDirection", addon.EventReminders.Enum.PopUpsGrowDirection.Up)
            return ok and "no loop" or "loop"
        end,
        Recorded = "no loop",
        Target = "no loop"},
    -- Another addon that loads before this one hooks AlertFrame:UpdateAnchors first, then on its first pass places the
    -- alerts and stacks the toasts downward (as GW2_UI does): the addon must leave that stack alone when it starts to
    -- follow, and a pop-up showing then must not hang on a toast that goes away
    {Name = "follow-switch",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: loads the addon again with another addon"
            end
            local function Restack()
                AlertFrame:ClearAllPoints()
                AlertFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
                local relative = AlertFrame
                for _, subSystem in ipairs(AlertFrame.alertFrameSubSystems) do
                    if subSystem.alertFramePool and not IsKaf(subSystem) then
                        for frame in subSystem.alertFramePool:EnumerateActive() do
                            frame:ClearAllPoints()
                            frame:SetPoint("TOP", relative, "BOTTOM", 0, -5)
                            relative = frame
                        end
                    end
                end
            end
            local active = false
            env.Reload(function(_, model)
                model.OtherAddon[Restack] = true
                hooksecurefunc(AlertFrame, "UpdateAnchors", function()
                    if active then
                        Restack()
                    end
                end)
            end)
            local toast = env.ShowGameToast()
            System():AddAlert(RealEvent(), 60) -- a pop-up hung on the toast
            active = true
            env.ShowGameToast(true) -- the other addon's first pass
            local point = toast:GetPoint(1)
            local stack = point == "TOP" and "toasts left to the other addon" or "toasts restacked"
            env.HideGameToasts()
            -- a released toast keeps the point Blizzard's pass gave it while still active, and its pool hands it out again
            local _, holderOn = System().Holder:GetPoint(1)
            local holder = holderOn == UIParent and "holder placed" or "holder on a hidden toast"
            ClearPopUps()
            env.Reload()
            return stack .. ", " .. holder
        end,
        Recorded = "toasts left to the other addon, holder placed",
        Target = "toasts left to the other addon, holder placed"},
    -- Show placeholders while the game holds its alerts back: none may wait to show later
    {Name = "placeholders-while-held",
        Observe = function(env)
            if not env.HoldGameAlerts then
                return nil, "headless only: holds the game's alerts back"
            end
            ClearPopUps()
            local saved, maxAlerts = SaveDetails(), SetMaxAlerts(2)
            env.HoldGameAlerts(true)
            Node(location .. "ShowPlaceholder").func()
            local shown, queued = Count()
            ClearPopUps()
            env.HoldGameAlerts(false)
            RestoreMaxAlerts(maxAlerts)
            RestoreDetails(saved)
            return ("shown %d, queued %d"):format(shown, queued)
        end,
        Recorded = "shown 0, queued 0",
        Target = "shown 0, queued 0"},
    {Name = "every-alert-chain",
        Observe = function(env)
            if not env.ShowGameToast then
                return nil, "headless only: shows one of the game's toasts"
            end
            local toast = env.ShowGameToast()
            System():AddAlert(RealEvent(), 60)
            local frame = FirstPopUp()
            local holder = System().Holder
            repeat
                local _, relativeTo = frame:GetPoint(1)
                frame = relativeTo
            until frame ~= holder
            local on = frame == toast and "on the toast" or frame == AlertFrame and "on the alert frame" or "elsewhere"
            ClearPopUps()
            env.HideGameToasts()
            return on
        end,
        Recorded = "on the toast",
        Target = "on the toast"},
    {Name = "game-holds-alerts",
        Observe = function(env)
            if not env.HoldGameAlerts then
                return nil, "headless only: holds the game's alerts back"
            end
            ClearPopUps()
            env.HoldGameAlerts(true)
            System():AddAlert(RealEvent(), 60)
            local shownHeld, queuedHeld = Count()
            env.HoldGameAlerts(false)
            local shownAfter = Count()
            ClearPopUps()
            return (shownHeld == 0 and queuedHeld == 1 and "waits" or "shows") .. (shownAfter == 1 and ", then shows" or ", then stays queued")
        end,
        Recorded = "waits, then shows",
        Target = "waits, then shows"},
    {Name = "profile-switch",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: switches the profile"
            end
            local settings = addon.Settings
            local current = settings.CurrentProfile("options")
            local test = "KrowiAF_Tests_PopUps"
            settings.SetProfile("options", test)
            settings.Set("eventReminders.popUps.offsetY", 400) -- this profile's own position, as a player's saved one
            settings.SetProfile("options", current)
            local before = Anchor(AlertFrame) .. Anchor(System().Holder)
            settings.SetProfile("options", test)
            local after = Anchor(AlertFrame) .. Anchor(System().Holder)
            settings.SetProfile("options", current)
            settings.DeleteProfile("options", test, true)
            return after ~= before and "moves" or "stays"
        end,
        -- moved at once until 106; since then every options-profile action ends with the reload prompt and the pop-ups
        -- move after the reload (Krowi, 2026-11-12, docs/work/2026-11-12-event-reminders requirement 13)
        Recorded = "stays",
        Target = "stays"},
    -- A load with another addon placing the game's alerts at load and after every alert, as Dominos Roll's Alerts bar does
    -- (Dominos_Roll/alertsBar.lua): an offset change, then a pop-up
    {Name = "other-addon",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: loads the addon again with another addon"
            end
            env.Reload(function(_, model)
                local function Pin()
                    AlertFrame:ClearAllPoints()
                    AlertFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
                end
                model.OtherAddon[Pin] = true
                Pin()
                hooksecurefunc(AlertFrame, "UpdateAnchors", Pin)
            end)
            local otherSpot = "TOP UIParent TOP 0 -100 #1"
            local offsetY = GetOption(location .. "OffsetY")
            local before = Anchor(AlertFrame)
            SetOption(location .. "OffsetY", offsetY + 50)
            local moved = Anchor(AlertFrame) ~= before and "alert frame moved" or "nothing moved"
            local disabled = Node(location .. "OffsetY").disabled
            if type(disabled) == "function" then
                disabled = disabled()
            end
            local greyed = disabled and "options greyed" or "options open"
            System():AddAlert(RealEvent(), 60)
            local root = AnchorRoot(FirstPopUp())
            local with = root == AlertFrame and Anchor(AlertFrame) == otherSpot and "pop-up with the other addon" or "pop-up elsewhere"
            ClearPopUps()
            SetOption(location .. "OffsetY", offsetY)
            env.Reload()
            return moved .. ", " .. greyed .. ", " .. with
        end,
        Recorded = "nothing moved, options greyed, pop-up with the other addon",
        Target = "nothing moved, options greyed, pop-up with the other addon"},
    {Name = "reminders-off",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: loads the addon again with event reminders off"
            end
            addon.Settings.Set("eventReminders.enabled", false)
            env.Reload()
            local owners = ToastOwners()
            addon.Settings.Set("eventReminders.enabled", true)
            env.Reload()
            return owners
        end,
        Recorded = "Blizzard's",
        Target = "Blizzard's"},
    -- A button that showed an event on the achievement window, then a switch to the world map: the buttons still shown
    -- with no event. In game each one gives "attempt to index field 'Event'" when the world map opens
    -- (AlertFrameMixin.lua:59, seen on Retail 12.1.5 on 2026-10-25, x7).
    {Name = "side-buttons-anchor-switch",
        Observe = function(env)
            return SideButtonScenario(env, function()
                SetOption(sideButtonsAnchor, achievementWindow)
                OpenWindow(env)
                SideButtonSystem():Refresh({TestEvent()}, {})
                CloseWindow(env)
                SetOption(sideButtonsAnchor, worldMap)
                local withoutEvent = 0
                for _, button in ipairs(SideButtons()) do
                    if button:IsShown() and not button.Event then
                        withoutEvent = withoutEvent + 1
                    end
                end
                return tostring(withoutEvent)
            end)
        end,
        Recorded = "0",
        Target = "0"},
    -- A switch to the world map and back, then the achievement window opens: how often its buttons refresh
    {Name = "side-buttons-switch-back",
        Observe = function(env)
            return SideButtonScenario(env, function()
                SetOption(sideButtonsAnchor, achievementWindow)
                SetOption(sideButtonsAnchor, worldMap)
                SetOption(sideButtonsAnchor, achievementWindow)
                return Times(CountRefreshes(function()
                    OpenWindow(env)
                end))
            end)
        end,
        Recorded = "one",
        Target = "one"},
    -- The buttons on the world map while the achievement window is open, then a switch to the achievement window:
    -- whether they come onto it at once
    {Name = "side-buttons-switch-while-open",
        Observe = function(env)
            return SideButtonScenario(env, function()
                SetOption(sideButtonsAnchor, worldMap)
                OpenWindow(env)
                local count = CountRefreshes(function()
                    SetOption(sideButtonsAnchor, achievementWindow)
                end)
                return count > 0 and "yes" or "no"
            end)
        end,
        Recorded = "yes",
        Target = "yes"},
    -- The achievement window open with the buttons on it, a switch to the world map, then the achievement window closes:
    -- whether that close takes away the buttons' refresh, which stops their countdown on the world map while it is open
    {Name = "side-buttons-old-anchor-closes",
        Observe = function(env)
            return SideButtonScenario(env, function()
                SetOption(sideButtonsAnchor, achievementWindow)
                OpenWindow(env)
                SetOption(sideButtonsAnchor, worldMap)
                local alertSystem = addon.Gui.EventReminderAlertSystem
                local unregister, removed = alertSystem.UnregisterOnRefresh, false
                alertSystem.UnregisterOnRefresh = function(self, key, ...)
                    removed = removed or key == "SideButtonSystem"
                    return unregister(self, key, ...)
                end
                local ok, err = pcall(CloseWindow, env)
                alertSystem.UnregisterOnRefresh = unregister
                if not ok then
                    error(err, 0)
                end
                return removed and "the close removes it" or "the close leaves it"
            end)
        end,
        Recorded = "the close leaves it",
        Target = "the close leaves it"},
    -- A login with the buttons on the world map, a switch to the achievement window before it loads, then its load and
    -- first opening: how often the buttons refresh on it
    {Name = "side-buttons-before-achievement-ui",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: logs in again before the achievement window loads"
            end
            local anchor = addon.Settings.Get("eventReminders.sideButtonsAnchor")
            addon.Settings.Set("eventReminders.sideButtonsAnchor", worldMap)
            env.Reload()
            local ok, got = pcall(function()
                SetOption(sideButtonsAnchor, achievementWindow)
                env.LoadAchievementUI()
                return Times(CountRefreshes(function()
                    env.OpenAnchor("AchievementFrame")
                end))
            end)
            env.CloseAnchor("AchievementFrame")
            addon.Settings.Set("eventReminders.sideButtonsAnchor", anchor)
            env.Reload()
            if not ok then
                error(got, 0)
            end
            return got
        end,
        Recorded = "one",
        Target = "one"},
    -- The achievement window open with the buttons on it, a switch to a profile with the buttons on the world map, then
    -- the achievement window closes: whether the buttons' refresh stops, with no window left to show them
    {Name = "side-buttons-profile-switch",
        Observe = function(env)
            if not env.Reload then
                return nil, "headless only: switches the profile"
            end
            return SideButtonScenario(env, function()
                local settings = addon.Settings
                local current = settings.CurrentProfile("options")
                local test = "KrowiAF_Tests_SideButtons"
                SetOption(sideButtonsAnchor, achievementWindow)
                settings.SetProfile("options", test)
                settings.Set("eventReminders.sideButtonsAnchor", worldMap) -- this profile's own anchor, as a player's saved one
                settings.SetProfile("options", current)
                OpenWindow(env)
                local alertSystem = addon.Gui.EventReminderAlertSystem
                local unregister, removed = alertSystem.UnregisterOnRefresh, false
                alertSystem.UnregisterOnRefresh = function(self, key, ...)
                    removed = removed or key == "SideButtonSystem"
                    return unregister(self, key, ...)
                end
                local ok, err = pcall(function()
                    settings.SetProfile("options", test)
                    CloseWindow(env)
                end)
                alertSystem.UnregisterOnRefresh = unregister
                settings.SetProfile("options", current)
                settings.DeleteProfile("options", test, true)
                if not ok then
                    error(err, 0)
                end
                return removed and "stops" or "keeps running"
            end)
        end,
        Recorded = "stops",
        Target = "stops"},
}

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario)
    local ok, got, why = pcall(scenario.Observe, env)
    local isRetail = addon.Util.IsMainline
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    if not ok then
        return {Name = scenario.Name, Status = "FAIL", TargetMet = false, Line = ("popups/%s: FAIL error=[%s]"):format(scenario.Name, tostring(got))}
    end
    if got == nil then
        return {Name = scenario.Name, Status = "SKIP", Line = ("popups/%s: SKIP %s"):format(scenario.Name, tostring(why))}
    end
    local status = got == recorded and "PASS" or "FAIL"
    local targetMet = got == target
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("popups/%s: %s got=[%s] target=[%s] %s"):format(scenario.Name, status, got, target, targetMet and "met" or "open")
    }
end

-- env: the headless runner's model, or the game's ({InGame = true}); observations: where the alert frame is, and
-- whether the addon follows another addon that places it
function popUps.Run(env, observations)
    if observations then
        tinsert(observations, "alert frame anchor at the start: " .. Anchor(AlertFrame))
    end
    local results = {}
    for _, scenario in ipairs(popUps.Scenarios) do
        tinsert(results, RunScenario(env, scenario))
    end
    if observations then
        local system = System()
        tinsert(observations, "follows another addon: " .. (system.IsFollowing and (system:IsFollowing() and "yes" or "no") or "no such check"))
    end
    return results
end

-- [[ Game only: the pop-ups on screen ]] --

-- After the scenarios the run shows the placeholders and hides them, the /kevutest way (Krowi_ExtendedVendorUI): each
-- step names itself in a banner, does what the option's button does, checks the pop-ups and takes a screenshot, which
-- Read-GameTests.ps1 pairs with its file. The end hides what is left and reports the addon's Lua errors of the session.

local settle = 1 -- a step -> its check and screenshot
local afterShot = 1 -- a screenshot -> the next step
local live -- the run in progress
local runToken = 0 -- bumped by every stop, so a stopped run's timers do nothing
local banner

local function Add(status, text)
    tinsert(live.Results, {
        Name = "live-" .. live.StepName,
        Status = status,
        GameOnly = true,
        Line = ("popups/live-%s: %s %s"):format(live.StepName, status, text)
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

local steps = {
    {Name = "placeholders", Text = "Show placeholders",
        Run = function()
            ClearPopUps()
            Node(location .. "ShowPlaceholder").func()
        end,
        Check = function()
            local shown, queued = Count()
            Add(shown > 0 and "PASS" or "FAIL", ("%d placeholders showing, %d waiting"):format(shown, queued))
        end},
    {Name = "hidden", Text = "Hide placeholders",
        Run = function()
            local hide = Node(location .. "HidePlaceholder")
            if not hide then
                return "no Hide placeholders button yet"
            end
            hide.func()
        end,
        Check = function()
            local shown, queued = Count()
            Add(shown + queued == 0 and "PASS" or "FAIL", ("%d showing, %d waiting"):format(shown, queued))
        end},
}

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
    runToken = runToken + 1
    banner:Hide()
    banner:UnregisterAllEvents()
    pcall(ClearPopUps)
    RestoreDetails(live.SavedDetails)
    live.StepName = "lua-errors"
    local checked, err = pcall(CheckErrors)
    if not checked then
        Add("FAIL", "test error: " .. tostring(err))
    end
    local finish, results, observations = live.Finish, live.Results, live.Observations
    live = nil
    finish(results, observations)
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

RunStep = function(n)
    local step = steps[n]
    if not step then
        Finish()
        return
    end
    live.StepIndex, live.StepName = n, step.Name
    banner.Text:SetText(("Krowi's Achievement Filter test %d/%d: %s"):format(n, #steps, step.Text))
    banner:Show()
    local ok, skip = pcall(step.Run)
    if not ok then
        Add("FAIL", "test error: " .. tostring(skip))
        RunStep(n + 1)
        return
    end
    if skip then
        Add("SKIP", skip)
        RunStep(n + 1)
        return
    end
    After(settle, Capture)
end

local function CreateBanner()
    banner = CreateFrame("Frame", nil, UIParent)
    banner:SetFrameStrata("DIALOG")
    banner:SetSize(620, 26)
    banner:SetPoint("TOP", 0, -120)
    local background = banner:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.85)
    banner.Text = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    banner.Text:SetPoint("CENTER")
    banner:SetScript("OnEvent", function(_, event)
        if not live then
            return
        end
        if event == "SCREENSHOT_FAILED" and live.Shot then
            live.Shot.Failed = true
        elseif event == "PLAYER_REGEN_DISABLED" then
            tinsert(live.Observations, "stopped: combat started")
            Finish()
        end
    end)
    banner:Hide()
end

addon.Tests.Ready.popups = function()
    if live then
        return false, "the previous popups run is still going"
    end
    if not addon.LoadState.IsCacheBuilt() then -- the placeholders are built from the event data
        return false, "the achievement data is not loaded yet"
    end
    -- the feature not started this session (Features.lua): the run skips instead of waiting for pop-ups that never come
    if not addon.Features.IsStarted("EventReminders") then
        return true
    end
    if not System().SubSystem then
        return false, "event reminders were off at login; turn them on and /reload"
    end
    return true
end

addon.Tests.Async.popups = true
addon.Tests.Suites.popups = function(done)
    local observations = {}
    live = {
        Results = popUps.Run({InGame = true}, observations),
        Observations = observations,
        Finish = done,
        SavedDetails = SaveDetails()
    }
    if not addon.Features.IsStarted("EventReminders") then
        live.StepName = "steps"
        Add("SKIP", "event reminders are off this session")
        local results = live.Results
        live = nil
        done(results, observations)
        return
    end
    if not banner then
        CreateBanner()
    end
    banner:RegisterEvent("SCREENSHOT_FAILED")
    banner:RegisterEvent("PLAYER_REGEN_DISABLED")
    print(("|cFF88CCFFKrowiAF Tests:|r popups: %d steps, about %d s; it hides the event reminders showing now"):format(#steps, #steps * (settle + afterShot)))
    RunStep(1)
end