local _, addon = ...
addon.Slots = {}
local slots = addon.Slots

-- The core's extension points for the features under Features/ (docs/work/2026-11-08-feature-split-poc). A feature adds
-- its entries from its Start, which the registry (Features.lua) runs only while the feature is on, so a feature that is
-- off holds no entry; each entry carries the feature that added it (Owner), which the features suite reads. The core
-- reads the slots and never names a feature. A slot may have a host feature that reads its entries instead (the
-- right-click menu reads AchievementMenu's); the core then reaches the host only through the slot. A part of the core
-- not split into a feature yet may add its entry when its file loads; it has no owner.

local owned = {}
local listOf = {} -- [entry] = the list an owned entry went into, for Drop

local function Add(list, entry)
    entry.Owner = addon.Features and addon.Features.Starting
    if entry.Owner then
        owned[entry.Owner] = owned[entry.Owner] or {}
        tinsert(owned[entry.Owner], entry)
        listOf[entry] = list
    end
    tinsert(list, entry)
    table.sort(list, function(a, b) return (a.Order or 0) < (b.Order or 0) end)
    return entry
end

-- The entries a feature added; empty for a feature that never started
function slots.Owned(name)
    return owned[name] or {}
end

local dataFields -- the achievement data fields' handlers, below

-- Takes every entry a feature added out of its slot again: the registry calls it for a feature whose Start failed, so a
-- feature that counts as not started holds no entry, as one that is off (docs/work/2026-12-06-error-isolation)
function slots.Drop(name)
    for _, entry in ipairs(owned[name] or {}) do
        local list = listOf[entry]
        for i = #list, 1, -1 do
            if list[i] == entry then
                tremove(list, i)
            end
        end
        listOf[entry] = nil
        if entry.Field and dataFields[entry.Field] == entry then
            dataFields[entry.Field] = nil
        end
        if entry.Opener and slots.AchievementMenu.Opener == entry.Opener then
            slots.AchievementMenu.Opener = nil
        end
    end
    owned[name] = nil
end

-- The core's calls into the entries run protected: an entry that raises is reported every time, since its error can
-- depend on one achievement's data, and kept; the others still run (docs/work/2026-12-06-error-isolation). The call
-- and its arguments go through file-level variables, so nothing is allocated per call: the row icons run on every row
-- draw while scrolling.
local callFn, callA, callB, callC, callResult
local function RunCall()
    callResult = callFn(callA, callB, callC)
end

local function ProtectedCall(fn, a, b, c)
    callFn, callA, callB, callC, callResult = fn, a, b, c, nil
    xpcall(RunCall, CallErrorHandler)
    local result = callResult
    callFn, callA, callB, callC, callResult = nil, nil, nil, nil, nil
    return result
end

-- Achievement data fields: the builder (Api/AchievementDataBuilder.lua) writes fields the core does not process itself
-- (the reward ids); KrowiAF.AddAchievementData hands each to the handler added for it, handler(achievementId, value),
-- and drops it when none was
slots.AchievementData = {}
dataFields = {}

function slots.AchievementData.AddField(field, handler)
    local entry = Add({}, {Field = field, Handler = handler})
    dataFields[field] = entry
end

function slots.AchievementData.Handle(field, achievementId, value)
    local entry = dataFields[field]
    if entry then
        entry.Handler(achievementId, value)
    end
end

-- Row icons, on the achievement rows of every window: after the icons the row draws itself, each provider by Order:
-- Set(row, achievement, getIcon), where getIcon(row) hands out a pooled extra icon
-- (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua); a provider keeps what its callbacks need in
-- icon.Data, which the row clears with the icon. Of the row it may use only its Achievement and the frame itself
slots.RowIcons = {Entries = {}}

function slots.RowIcons.Add(entry)
    return Add(slots.RowIcons.Entries, entry)
end

function slots.RowIcons.Set(row, achievement, getIcon)
    for _, entry in ipairs(slots.RowIcons.Entries) do
        ProtectedCall(entry.Set, row, achievement, getIcon)
    end
end

-- Row parts: what a feature adds to an achievement row of the list when the row is made, each by Order:
-- OnLoad(row), from the row's OnLoad (Gui/WindowFrames/AchievementButton/AchievementButton.lua)
slots.RowParts = {Entries = {}}

function slots.RowParts.Add(entry)
    return Add(slots.RowParts.Entries, entry)
end

function slots.RowParts.Load(row)
    for _, entry in ipairs(slots.RowParts.Entries) do
        ProtectedCall(entry.OnLoad, row)
    end
end

-- Row blocks: what a feature shows under the objectives of the selected achievement's row, in every window, each by Order:
-- Display(objectives, achievement, forced), from today's row (DisplayObjectives in
-- Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua) and the modern window's (block:Draw in
-- Features/ModernWindow/Objectives.lua). objectives is each window's own frame: the feature may use its width, makes its
-- block a child of it, places that under it, or hides it, and returns the height the row grows by. One feature has one so far; a second must place itself under the first
slots.RowBlocks = {Entries = {}}

function slots.RowBlocks.Add(entry)
    return Add(slots.RowBlocks.Entries, entry)
end

function slots.RowBlocks.Display(objectives, achievement, forced)
    local height = 0
    for _, entry in ipairs(slots.RowBlocks.Entries) do
        height = height + (ProtectedCall(entry.Display, objectives, achievement, forced) or 0) -- nil from one that raised
    end
    return height
end

-- Row modifiers: a modifier click on an achievement row of the list, after the core's own modifier actions
-- (Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua, ProcessModifiers), each entry by Order:
-- Handle(row), which returns true when it took the click; the first that does ends the walk
slots.RowModifiers = {Entries = {}}

function slots.RowModifiers.Add(entry)
    return Add(slots.RowModifiers.Entries, entry)
end

function slots.RowModifiers.Handle(row)
    for _, entry in ipairs(slots.RowModifiers.Entries) do
        if ProtectedCall(entry.Handle, row) then
            return true
        end
    end
    return false
end

-- The Data Manager's debug logs (docs/work/2026-11-12-event-reminders), each entry by Order: {Name, GetText}, a read-only
-- text read again each time it opens. The name keeps "tabs" from the Data Manager's own window; in debug mode on Retail
-- its section of the options window lists one row per entry, which opens the text in the text window
-- (docs/work/2026-12-05-data-manager). Without an entry the section shows the characters alone
slots.DataManagerTabs = {Entries = {}}

function slots.DataManagerTabs.Add(entry)
    return Add(slots.DataManagerTabs.Entries, entry)
end

-- The minimap icon's modifier clicks (Icon.lua, which the addon compartment's button shares; docs/work/2026-12-05-event-
-- timeline), each entry by Order: {Modifier, Label, Run}. A left click with Modifier held ("Shift", "Ctrl" or "Alt") runs
-- Run instead of opening the achievement window, and the icon's tooltip names it: the modifier, the click, then Label, or
-- what GetLabel() returns for a text that changes.
slots.IconClicks = {Entries = {}}

function slots.IconClicks.Add(entry)
    return Add(slots.IconClicks.Entries, entry)
end

local modifierHeld = { -- looked up at the click, not at load
    Shift = function() return IsShiftKeyDown() end,
    Ctrl = function() return IsControlKeyDown() end,
    Alt = function() return IsAltKeyDown() end,
}

-- The entry whose modifier is held now, or nil
function slots.IconClicks.Find()
    for _, entry in ipairs(slots.IconClicks.Entries) do
        local held = modifierHeld[entry.Modifier]
        if held and held() then
            return entry
        end
    end
end

-- The row of buttons on the achievement window's header (Gui/HeaderButtons.lua; docs/work/2026-12-25-calendar-feature),
-- each entry by Order: Make(header) makes the feature's button when the window loads and returns it. The row places it;
-- a button's OffsetX and OffsetY move it from its place. MakeIn(parent) makes one more for another achievement window
-- (AchievementWindows, below), which places it itself and may be there first; an entry without it has none there
slots.HeaderButtons = {Entries = {}}

function slots.HeaderButtons.Add(entry)
    return Add(slots.HeaderButtons.Entries, entry)
end

function slots.HeaderButtons.Make(entry, header)
    return ProtectedCall(entry.Make, header)
end

function slots.HeaderButtons.MakeIn(entry, parent)
    return entry.MakeIn and ProtectedCall(entry.MakeIn, parent)
end

-- The player's achievement points at the top of each achievement window, a button with a tooltip and no click of its own
-- (Gui/WindowFrames/AchievementFrameHeader.lua): OnClick() is what a click on it does, the entries by Order
slots.PointsClicks = {Entries = {}}

function slots.PointsClicks.Add(entry)
    return Add(slots.PointsClicks.Entries, entry)
end

function slots.PointsClicks.Clicked()
    for _, entry in ipairs(slots.PointsClicks.Entries) do
        ProtectedCall(entry.OnClick)
    end
end

-- What a feature makes on the achievement window outside the row (docs/work/2026-12-25-browsing-history-feature), each
-- entry by Order: Make() makes it when the window loads, after the row of header buttons, and may return a frame, hidden,
-- that the window shows on the addon's own tabs and hides on Blizzard's (Gui/Gui.lua). MakeIn(parent, window) makes and
-- returns one more, with its own size, for another achievement window (its table of Gui/Windows.lua), as HeaderButtons'
slots.TabFrames = {Entries = {}}

function slots.TabFrames.Add(entry)
    return Add(slots.TabFrames.Entries, entry)
end

function slots.TabFrames.Make(entry)
    return ProtectedCall(entry.Make)
end

function slots.TabFrames.MakeIn(entry, parent, window)
    return entry.MakeIn and ProtectedCall(entry.MakeIn, parent, window)
end

-- An achievement selected or let go in the list of one of the addon's tabs, in any achievement window (today's:
-- Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua), each entry by Order: OnSelected(tab, window), what the
-- window's open tab has selected (Gui/Windows.lua): its SelectedCategory and SelectedAchievement, the achievement nil when
-- none is selected
slots.SelectionWatchers = {Entries = {}}

function slots.SelectionWatchers.Add(entry)
    return Add(slots.SelectionWatchers.Entries, entry)
end

function slots.SelectionWatchers.Selected(tab, window)
    for _, entry in ipairs(slots.SelectionWatchers.Entries) do
        ProtectedCall(entry.OnSelected, tab, window)
    end
end

-- An achievement window a feature has beside today's (Gui/Windows.lua, For; docs/work/2026-12-29-modern-window-for-players),
-- each by Order. IsChosen() says whether what opens the achievement window means this one: the first that says so. Then
--   GetWindow()                             its table of Gui/Windows.lua, made when it is not yet
--   HasTab(addonName, tabName)              whether it can show that tab; without names, where it was last
--   IsOpen(tabName)                         whether it is shown on that tab
--   Toggle(tabName, resetView, forceOpen)   as gui:ToggleAchievementFrame does for today's; tabName nil: where it was last
slots.AchievementWindows = {Entries = {}}

function slots.AchievementWindows.Add(entry)
    return Add(slots.AchievementWindows.Entries, entry)
end

-- Nil while it is today's
function slots.AchievementWindows.FindChosen()
    for _, entry in ipairs(slots.AchievementWindows.Entries) do
        if ProtectedCall(entry.IsChosen) then
            return entry
        end
    end
end

-- The windows that move with Make windows movable besides the achievement window (Gui/MovableFrames.lua), each entry by
-- Order: GetFrame() returns the frame, nil while it is not made; Position is its key among the remembered positions
slots.MovableFrames = {Entries = {}}

function slots.MovableFrames.Add(entry)
    return Add(slots.MovableFrames.Entries, entry)
end

-- The achievement tooltip's objectives (Gui/AchievementTooltip/Objectives.lua; docs/work/2026-12-25-transmog-feature), each
-- entry by Order: Handles(achievement) says whether the entry has lines of its own for the achievement, AddLines(achievement)
-- adds them to Krowi_Tooltip under the core's Objectives progress header, in place of the criteria. The first entry that
-- handles the achievement is the only one; the core asks only when the tooltip shows objectives at all
slots.TooltipObjectives = {Entries = {}}

function slots.TooltipObjectives.Add(entry)
    return Add(slots.TooltipObjectives.Entries, entry)
end

function slots.TooltipObjectives.Find(achievement)
    for _, entry in ipairs(slots.TooltipObjectives.Entries) do
        if ProtectedCall(entry.Handles, achievement) then
            return entry
        end
    end
end

function slots.TooltipObjectives.AddLines(entry, achievement)
    ProtectedCall(entry.AddLines, achievement)
end

-- The achievement tooltip's sections after the core's own (Gui/AchievementTooltip/AchievementTooltip.lua), each by Order,
-- in the form of the core's: CheckAdd(self, achievement) says whether it has lines, Add(self, achievement) adds them to
-- Krowi_Tooltip. begin() separates a section from the one before it
slots.TooltipSections = {Entries = {}}

function slots.TooltipSections.Add(entry)
    return Add(slots.TooltipSections.Entries, entry)
end

function slots.TooltipSections.AddLines(achievement, begin)
    for _, entry in ipairs(slots.TooltipSections.Entries) do
        if ProtectedCall(entry.CheckAdd, entry, achievement) then
            begin()
            ProtectedCall(entry.Add, entry, achievement)
        end
    end
end

-- The achievement's right-click menu. Its host, the feature that draws it, sets the opener from its Start and merges
-- Entries by Order with its own sections when it opens; an entry is a section, CheckAdd(achievement, caller) and
-- Add(menu, achievement, menuBuilder, caller), and closes the menu through menuBuilder:Close(). The core opens the menu
-- through Open, which does nothing while no host started, or for an achievement the addon does not register: the openers
-- pass addon.Data.Achievements[id], nil for a guild achievement or a statistic linked in chat
-- (docs/work/2026-11-09-right-click-menu).
slots.AchievementMenu = {Entries = {}}

function slots.AchievementMenu.Add(entry)
    return Add(slots.AchievementMenu.Entries, entry)
end

function slots.AchievementMenu.SetOpener(open)
    Add({}, {Opener = open})
    slots.AchievementMenu.Opener = open
end

function slots.AchievementMenu.Open(caller, achievement)
    local open = slots.AchievementMenu.Opener
    if open and achievement then
        open(caller, achievement)
    end
end