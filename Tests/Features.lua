local addonName, addon = ...
addon.Tests.Features = {}
local features = addon.Tests.Features

-- The features that switch off (docs/work/2026-11-08-feature-split-poc): each feature's state against its switch.
-- - A feature that is off never starts: no frame, no data, no entry in a core slot (Slots.lua), nothing made while its
--   files load. One that is on has them all.
-- - A boot is "off" or "on" by the feature's switch in the profile (on while the profile has none), so a run checks the
--   state it finds: in game the switches of the moment (/kaftest matrix sets them for each step), headlessly
--   (.claude/tools/headless/run-tests.lua) two boots of the whole addon through options-env.lua, one per state.
-- - The file-load check (load) watches every file under Features/ while it loads and runs headlessly only; in game it is
--   a SKIP.
-- - In game the suite also records the addon's memory after a full collect, with no threshold.
-- Tests may name features (the feature-boundary lint rule exempts Tests/); a feature's own checks are listed in Known.
-- Before the registry (until 2026-11-08, verified headlessly) there was no switch default and no registry, and the reward
-- preview's frame was made at file load and its data kept whatever the profile said; Recorded is now the spec's Target.

-- Name: the feature's folder under Features/ and its key in the registry
-- Switch: its switch's key in the settings store, none for a feature that is always on (Features.lua, Register): its
-- checks run in the on state only; Frame: a frame it makes; Data: what its data load keeps
-- Help: the section id of its help page, or a list of them
-- Opener: it hosts the achievement menu (Slots.lua, AchievementMenu.SetOpener); RowPart: it adds a part to the rows
-- (Slots.lua, RowParts); MenuEntry: it adds an entry to the achievement menu (Slots.lua, AchievementMenu); Modifier: a
-- modifier click on a row reaches it (Slots.lua, RowModifiers); AfterDataLoad: it runs after the login data load
-- (Features.lua, AfterDataLoad); Opens: the table whose Open its menu entry and modifier call, so the checks press them
-- with Open recorded instead of opening a window
-- Made: whether any of its unnamed frames exists; AfterAchievementUI: it runs once Blizzard's achievement window has
-- loaded (Features.lua, AfterAchievementUI); DataManagerTab: it adds a tab to the Data Manager (Slots.lua, DataManagerTabs)
-- OwnMenuEntry: it adds an entry to the achievement menu that opens no window of its own, and its place there (Order); Objectives: a stand-in achievement
-- it adds its own objectives lines for (Slots.lua, TooltipObjectives); Processed: how many entries its data files hold and
-- how many achievements the login load gave them to (Features.lua, AddDataKind); DataRetailOnly: only Retail has data files
-- RowIcon: it draws an icon on the achievement rows (Slots.lua, RowIcons), at this Order; RowBlock: it shows a block under
-- the selected row's objectives (Slots.lua, RowBlocks); TooltipSection: it adds a section to the achievement tooltip
-- (Slots.lua, TooltipSections), at this Order; Classic: {[check] = {on = value}}, what a check gives on Classic instead
-- NoSlots: it adds no entry to a core slot; Follows: a frame it made, the frame's method that every change of its switch
-- calls at once, without a reload, and that method's code (the headless frames have no mixin); none while it was never made
-- MenuLinks: the links its menu entry shows, by achievement id: {Link, Criteria}
-- Binding: its key binding (Features.lua, AddBinding), Command and the table whose Toggle the binding calls, or whose
-- function of the name in Method; Binding2: a second one
-- DefaultOff: its switch is off by default; RetailOnly: the .toc loads its files on Retail alone, so other clients have no
-- lines of it; NoHelp: it has no help page
-- HeaderButton: it puts a button on the achievement window's header (Slots.lua, HeaderButtons), at this Order; Movable: it
-- has a window that moves with Make windows movable (Slots.lua, MovableFrames); TabFrame: it makes something on the
-- achievement window outside the header row (Slots.lua, TabFrames); PointsClick: a click on the points does something of
-- it (Slots.lua, PointsClicks); Watcher: it hears of a selected achievement (Slots.lua,
-- SelectionWatchers)
features.Known = {
    {Name = "RewardPreview", Switch = "rewardPreview.enabled", Frame = "KrowiAF_RewardPreview", Help = "rewards",
        Data = function() return addon.Data.RewardPreviewData end},
    {Name = "RightClickMenu", Switch = "rightClickMenu.enabled", Help = "rightclick", Opener = true, RowPart = true},
    {Name = "PopOut", Switch = "popOut.enabled", Help = "popout", MenuEntry = true, Modifier = true, AfterDataLoad = true,
        Opens = function() return addon.Gui.AchievementPopout end},
    -- docs/work/2026-11-12-event-reminders: its switch is the setting reminders always had; the pop-ups' container and the
    -- feature's listener frame are its frames
    {Name = "EventReminders", Switch = "eventReminders.enabled", Help = {"events", "eventlist"}, AfterAchievementUI = true,
        DataManagerTab = true, HeaderButton = 20, Made = function()
            local alerts, own = addon.Gui.EventReminderAlertSystem, addon.EventReminders
            return (alerts and alerts.Holder) ~= nil or (own and own.Listener) ~= nil
        end,
        -- docs/work/2026-12-06-timeline-keybinding: the event timeline's key binding toggles the timeline
        Binding = {Command = "KrowiAF_TOGGLE_EVENT_TIMELINE", Target = function() return addon.EventReminders.Timeline end}},
    -- docs/work/2026-12-05-data-manager: no switch (Krowi, 2026-11-13); it sets the header's points click once the
    -- achievement window loaded, and its help page has no Show me (the section is what it would show)
    {Name = "DataManager", PointsClick = true},
    -- docs/work/2026-12-12-obtainability-report: its entry opens the report window; a switch new in 108, with no old path
    {Name = "ObtainabilityReport", Switch = "obtainabilityReport.enabled", Help = "obtainability", MenuEntry = true,
        Opens = function() return addon.Gui.ObtainabilityReport end},
    -- docs/work/2026-12-25-transmog-feature: a switch new in 108.2, with no old path; the menu suite presses its entry
    {Name = "TransmogSets", Switch = "transmogSets.enabled", Help = "transmogsets", OwnMenuEntry = 60, Objectives = {TransmogSetIds = {}}, DataRetailOnly = true,
        Processed = function()
            local entries, processed = 0, 0
            for _, group in next, KrowiAF.TransmogSetData do
                entries = entries + #group
            end
            for _, achievement in next, addon.Data.Achievements do
                processed = processed + (achievement.TransmogSetIds and 1 or 0)
            end
            return entries, processed
        end},
    -- docs/work/2026-12-25-pet-battle-links: a switch new in 108.2, with no old path
    {Name = "PetBattleLinks", Switch = "petBattleLinks.enabled", Help = "petbattlelinks", OwnMenuEntry = 70,
        MenuLinks = function() return addon.Data.PetBattleLinkData end,
        Processed = function()
            local entries, processed = 0, 0
            for _, group in next, KrowiAF.PetBattleLinkData do
                entries = entries + #group
            end
            for id in next, addon.Data.PetBattleLinkData do
                processed = processed + (type(id) == "number" and 1 or 0) -- the data files' shared addresses have a name
            end
            return entries, processed
        end},
    -- docs/work/2026-12-25-guides-feature: a switch new in 108.2, with no old path; the guide suite checks what it shows.
    -- Its help page has no Show me on Classic, where no guide exists
    {Name = "AchievementGuides", Switch = "guides.enabled", Help = "guides", OwnMenuEntry = 30, RowIcon = 900, RowBlock = true, TooltipSection = 10,
        AfterDataLoad = true, DataRetailOnly = true, Classic = {help = {on = "neither"}},
        Processed = function()
            local entries, processed = 0, 0
            for _, group in next, KrowiAF.GuideData do
                entries = entries + #group
            end
            for _, achievement in next, addon.Data.Achievements do
                processed = processed + (achievement.Guide and 1 or 0)
            end
            return entries, processed
        end},
    -- docs/work/2026-12-25-world-map-button-feature: its switch is the setting the button always had, which also hides and
    -- shows a made button at once
    {Name = "WorldMapButton", Switch = "worldMap.showIcon", Help = "maps", NoSlots = true,
        Made = function() return addon.WorldMapButton.Button ~= nil end,
        Follows = function() return addon.WorldMapButton.Button, "Refresh", KrowiAF_WorldMapButtonMixin.Refresh end},
    -- docs/work/2026-12-25-calendar-feature: a switch new in 108.2, with no old path; its frames exist once the achievement
    -- window has loaded (the escape suite opens them)
    {Name = "AchievementCalendar", Switch = "calendar.enabled", Help = "calendar", HeaderButton = 10, Movable = true},
    -- docs/work/2026-12-25-browsing-history-feature: its switch is the setting that always showed the arrows; they exist once
    -- the achievement window has loaded (the navigation suite selects tabs and presses them)
    {Name = "BrowsingHistory", Switch = "window.trackBrowsingHistory", Help = "browsinghistory", TabFrame = true, Watcher = true,
        Binding = {Command = "KrowiAF_BROWSER_HISTORY_PREV", Target = function() return addon.BrowsingHistory end, Method = "PressPrev"},
        Binding2 = {Command = "KrowiAF_BROWSER_HISTORY_NEXT", Target = function() return addon.BrowsingHistory end, Method = "PressNext"}},
    -- docs/work/2026-12-28-modern-window: off for every player until it has Guild, Statistics and Compare, its switch in
    -- debug mode only and no help page; Retail alone loads its files
    {Name = "ModernWindow", Switch = "modernWindow.enabled", DefaultOff = true, RetailOnly = true, NoHelp = true}
}

-- Check: what is observed; Recorded and Target per boot state; When: the field of Known a feature needs for the check,
-- which makes no line for a feature without it, and Unless the one that makes none for a feature with it (Switch: the checks of a switch, its default, its slot entries and its
-- help's off line, none for a feature that is always on); ReadsData: not for a feature with DataRetailOnly on Classic
features.Scenarios = {
    {Check = "default", When = "Switch", Unless = "DefaultOff", Recorded = {off = "default on", on = "default on"}, Target = {off = "default on", on = "default on"}},
    {Check = "defaultoff", When = "DefaultOff", Recorded = {off = "default off", on = "default off"}, Target = {off = "default off", on = "default off"}},
    {Check = "started", Recorded = {off = "not started", on = "started"}, Target = {off = "not started", on = "started"}},
    {Check = "frame", When = "Frame", Recorded = {off = "none", on = "frame"}, Target = {off = "none", on = "frame"}},
    {Check = "data", When = "Data", Recorded = {off = "none", on = "data"}, Target = {off = "none", on = "data"}},
    {Check = "slots", When = "Switch", Unless = "NoSlots", Recorded = {off = "owns none", on = "owns entries"}, Target = {off = "owns none", on = "owns entries"}},
    -- its switch turned over and back in the session (Known, Follows)
    {Check = "followswitch", When = "Follows", Recorded = {off = "nothing made", on = "hidden, shown"}, Target = {off = "nothing made", on = "hidden, shown"}},
    -- its help page in the options window: Show me while started; while off no Show me and the off line on top
    {Check = "help", When = "Switch", Unless = "NoHelp", Recorded = {off = "off line", on = "show me"}, Target = {off = "off line", on = "show me"}},
    -- the core opens the achievement menu through the slot only while its host is started
    {Check = "opener", When = "Opener", Recorded = {off = "no opener", on = "opener"}, Target = {off = "no opener", on = "opener"}},
    -- the row's parts, such as the menu button, are made only while their feature is started
    {Check = "rowpart", When = "RowPart", Recorded = {off = "no part", on = "part"}, Target = {off = "no part", on = "part"}},
    -- its entry in the achievement menu, its modifier click on a row and its step after the data load, only while started
    -- the entry's button and the modifier click are pressed, Open recorded (WithOpenRecorded)
    {Check = "menuentry", When = "MenuEntry", Recorded = {off = "no entry", on = "entry opens"}, Target = {off = "no entry", on = "entry opens"}},
    -- its icon on a row that has something to show, before the reward preview's; its block under a selected row's
    -- objectives; its section in the tooltip, before the debug lines
    {Check = "rowicon", When = "RowIcon", Recorded = {off = "no icon", on = "icon in place"}, Target = {off = "no icon", on = "icon in place"}},
    {Check = "rowblock", When = "RowBlock", Recorded = {off = "no block", on = "block"}, Target = {off = "no block", on = "block"}},
    {Check = "tooltip", When = "TooltipSection", Recorded = {off = "no section", on = "section in place"}, Target = {off = "no section", on = "section in place"}},
    {Check = "ownmenuentry", When = "OwnMenuEntry", Recorded = {off = "no entry", on = "entry in place"}, Target = {off = "no entry", on = "entry in place"}},
    -- the menu entry of every achievement with links: the site's page on the entry, one line under it per part
    {Check = "menulinks", When = "MenuLinks", Recorded = {off = "no links", on = "every link"}, Target = {off = "no links", on = "every link"}},
    -- its own lines in the achievement tooltip, and its data given to the achievements by the login load, only while started
    {Check = "objectives", When = "Objectives", Recorded = {off = "criteria", on = "own lines"}, Target = {off = "criteria", on = "own lines"}},
    {Check = "processed", When = "Processed", ReadsData = true, Recorded = {off = "none", on = "processed"}, Target = {off = "none", on = "processed"}},
    {Check = "modifier", When = "Modifier", Recorded = {off = "no modifier", on = "modifier opens"}, Target = {off = "no modifier", on = "modifier opens"}},
    {Check = "afterload", When = "AfterDataLoad", Recorded = {off = "not run", on = "ran"}, Target = {off = "not run", on = "ran"}},
    -- its frames without a global name, its step once the achievement window loaded and its Data Manager tab, only while
    -- started
    {Check = "made", When = "Made", Recorded = {off = "none", on = "made"}, Target = {off = "none", on = "made"}},
    {Check = "afterui", When = "AfterAchievementUI", Recorded = {off = "not run", on = "ran"}, Target = {off = "not run", on = "ran"}},
    {Check = "tab", When = "DataManagerTab", Recorded = {off = "no tab", on = "tab"}, Target = {off = "no tab", on = "tab"}},
    -- its button in the achievement window's header row and its window among the movable ones, only while started
    {Check = "headerbutton", When = "HeaderButton", Recorded = {off = "no button", on = "button in place"}, Target = {off = "no button", on = "button in place"}},
    {Check = "movable", When = "Movable", Recorded = {off = "no window", on = "window"}, Target = {off = "no window", on = "window"}},
    -- what it makes on the window outside that row, and its ear for a selected achievement, only while started
    {Check = "pointsclick", When = "PointsClick", Recorded = {off = "no click", on = "one click"}, Target = {off = "no click", on = "one click"}},
    {Check = "tabframe", When = "TabFrame", Recorded = {off = "none", on = "makes one"}, Target = {off = "none", on = "makes one"}},
    {Check = "watcher", When = "Watcher", Recorded = {off = "not told", on = "told"}, Target = {off = "not told", on = "told"}},
    -- its key binding: named whether on or off, since Bindings.xml lists it either way; a press runs it only while started
    {Check = "binding", When = "Binding", Recorded = {off = "named, does nothing", on = "named, runs"}, Target = {off = "named, does nothing", on = "named, runs"}},
    {Check = "binding2", When = "Binding2", Recorded = {off = "named, does nothing", on = "named, runs"}, Target = {off = "named, does nothing", on = "named, runs"}},
    {Check = "load", Recorded = {off = "nothing made", on = "nothing made"}, Target = {off = "nothing made", on = "nothing made"}}
}

-- "on" or "off" by the feature's switch in the current profile; on while the profile has none, and always on for a
-- feature without a switch
function features.State(feature)
    if not feature.Switch then
        return "on"
    end
    local value = addon.Settings.IsLoaded() and addon.Settings.Get(feature.Switch) -- the switch's key
    return value == false and "off" or "on"
end

local observe = {}

function observe.default(feature)
    local declaration = addon.Settings.Declaration(feature.Switch)
    return declaration and declaration.Default == true and "default on" or "no default"
end

function observe.defaultoff(feature)
    local declaration = addon.Settings.Declaration(feature.Switch)
    return declaration and declaration.Default == false and "default off" or "not off by default"
end

function observe.started(feature)
    local registry = addon.Features
    if type(registry) ~= "table" or type(registry.IsStarted) ~= "function" then
        return "no registry"
    end
    return registry.IsStarted(feature.Name) and "started" or "not started"
end

function observe.frame(feature, env)
    return env.Global(feature.Frame) ~= nil and "frame" or "none"
end

function observe.data(feature)
    local data = feature.Data()
    return type(data) == "table" and next(data) ~= nil and "data" or "none"
end

-- An owned entry of the feature's that holds the opener, and the slot's opener itself
function observe.opener(feature)
    local owns = false
    for _, entry in ipairs(addon.Slots.Owned(feature.Name)) do
        owns = owns or entry.Opener ~= nil
    end
    local set = addon.Slots.AchievementMenu.Opener ~= nil
    if owns ~= set then
        return "opener of another owner"
    end
    return set and "opener" or "no opener"
end

function observe.rowpart(feature)
    for _, entry in ipairs(addon.Slots.RowParts.Entries) do
        if entry.Owner == feature.Name then
            return "part"
        end
    end
    return "no part"
end

local function Owns(entries, feature)
    for _, entry in ipairs(entries or {}) do
        if entry.Owner == feature.Name then
            return true
        end
    end
    return false
end

-- Runs fn with the feature's Open recorded instead of opening a window, and the modifier the setting names held
-- (addon.IsCustomModifierKeyDown, the addon's own function; no game global is touched). Returns the achievement Open
-- got, or nil; and whether fn ran without an error. Only Pop Out names an Open (Known, Opens).
local function WithOpenRecorded(feature, fn)
    local target = feature.Opens()
    local isDown, open = addon.IsCustomModifierKeyDown, target.Open
    local setting = addon.Settings.Get("popOut.modifier")
    local opened
    addon.IsCustomModifierKeyDown = function(modifier) return modifier == setting end
    target.Open = function(_, achievement) opened = achievement end
    local ok = pcall(fn)
    addon.IsCustomModifierKeyDown, target.Open = isDown, open
    return opened, ok
end

-- Its entry in the slot, and pressing that entry's button opens the achievement (Features/PopOut/MenuEntry.lua): a
-- stand-in menu builder records the button the entry adds
function observe.menuentry(feature)
    local entry
    for _, candidate in ipairs(addon.Slots.AchievementMenu.Entries) do
        if candidate.Owner == feature.Name then
            entry = candidate
        end
    end
    if not entry then
        return "no entry"
    end
    if not feature.Opens then
        return "entry"
    end
    local achievement, button = {Id = -1}, nil
    local builder = {
        CreateButtonAndAdd = function(_, _, _, onClick) button = button or onClick end,
        Close = function() end
    }
    local opened, ok = WithOpenRecorded(feature, function()
        entry:Add({}, achievement, builder, nil)
        if button then button() end
    end)
    return ok and opened == achievement and "entry opens" or "entry does not open"
end

-- The feature's entry in a slot's list at the Order it says, and before the entries that must follow it
local function InPlace(entries, feature, order, what)
    for i, entry in ipairs(entries) do
        if entry.Owner == feature.Name then
            for j = 1, i - 1 do
                if entries[j].Owner == "RewardPreview" or entries[j].Order == 1000 then
                    return what .. " after another"
                end
            end
            return entry.Order == order and what .. " in place" or what .. " at " .. entry.Order
        end
    end
    return "no " .. what
end

-- Its place, and what it draws on a stand-in row: an icon with its three handlers for an achievement with a guide, none
-- for one without, nor while its setting is off
function observe.rowicon(feature)
    local place = InPlace(addon.Slots.RowIcons.Entries, feature, feature.RowIcon, "icon")
    if place ~= "icon in place" then
        return place
    end
    local function Draw(achievement)
        local icon
        for _, entry in ipairs(addon.Slots.RowIcons.Entries) do
            if entry.Owner == feature.Name then
                entry.Set({}, achievement, function()
                    icon = {Texture = {SetAtlas = function() end}}
                    return icon
                end)
            end
        end
        return icon
    end
    local setting = addon.Settings.Get("guides.icon")
    addon.Settings.Set("guides.icon", true)
    local ok, with = pcall(Draw, {Id = -1, Guide = {}})
    local okWithout, without = pcall(Draw, {Id = -1})
    addon.Settings.Set("guides.icon", false)
    local okOff, off = pcall(Draw, {Id = -1, Guide = {}})
    addon.Settings.Set("guides.icon", setting)
    if not (ok and okWithout and okOff) then
        return "icon raises"
    end
    local complete = with and with.AchievementId == -1 and with.OnEnterCallback and with.OnLeaveCallback and with.OnClickCallback
    return complete and not without and not off and place or "icon drawn wrong"
end

-- How much a selected row grows by a slot answering 40: the row's own code on a row and objectives that only hold sizes
local function GrowthOfSelectedRow()
    local rowBlocks, nothing = addon.Slots.RowBlocks, function() end
    local objectives = {GetWidth = function() return 300 end, GetHeight = function() return 1 end}
    for _, name in ipairs{"SetParent", "SetPoint", "SetHeight", "ResetAll", "DisplayCriteria", "Show"} do
        objectives[name] = nothing
    end
    local row = {Achievement = {Id = -1}, Objectives = objectives, MinExpandedHeight = 48, CollapsedHeight = 48, numLines = 1, MaxDescriptionLinesCollapsed = 1}
    local display = rowBlocks.Display
    rowBlocks.Display = function(frame, achievement)
        return frame == objectives and achievement == row.Achievement and 40 or 0
    end
    local ok, height = pcall(KrowiAF_AchievementButtonMixin.DisplayObjectives, row, true)
    rowBlocks.Display = display
    return ok and height - 48 or height
end

function observe.rowblock(feature)
    if not Owns(addon.Slots.RowBlocks.Entries, feature) then
        return "no block"
    end
    local growth = GrowthOfSelectedRow()
    return growth == 40 and "block" or "row grows by " .. tostring(growth)
end

function observe.tooltip(feature)
    return InPlace(addon.Slots.TooltipSections.Entries, feature, feature.TooltipSection, "section")
end

function observe.ownmenuentry(feature)
    for _, entry in ipairs(addon.Slots.AchievementMenu.Entries) do
        if entry.Owner == feature.Name then
            return entry.Order == feature.OwnMenuEntry and "entry in place" or "entry at " .. entry.Order
        end
    end
    return "no entry"
end

-- A builder that keeps the lines instead of making menus, so the entry's own code runs and nothing shows
local linesBuilder = {}
function linesBuilder:CreateSubmenuButton(_, text, func)
    return {Text = text, Func = func, Lines = {}}
end
function linesBuilder:CreateButtonAndAdd(menu, text, func)
    tinsert(menu.Lines, {Text = text, Func = func})
end
function linesBuilder:AddChildMenu(menu, submenu)
    tinsert(menu.Lines, submenu)
end

-- The page a line opens, with Krowi_PopupDialog_2's ShowExternalLink swapped for the click, so no popup shows
local function ClickedLink(line)
    local popup, link = LibStub("Krowi_PopupDialog_2"), nil
    local show = popup.ShowExternalLink
    popup.ShowExternalLink = function(url) link = url end
    local ok, problem = pcall(line.Func)
    popup.ShowExternalLink = show
    if not ok then
        error(problem, 0)
    end
    return link
end

-- Whether a line and the ones under it differ from the links they were made of: the page each opens, a text on each, and
-- a part that is an achievement of its own with that one's parts
local function DiffersFrom(line, links, allLinks)
    if links.Link and ClickedLink(line) ~= links.Link or #line.Lines ~= #links.Criteria then
        return true
    end
    for i, part in ipairs(links.Criteria) do
        local partLine, children = line.Lines[i], part.Children or {}
        if not partLine.Text or partLine.Text == "" then
            return true
        end
        if type(part.Link) == "number" then
            if DiffersFrom(partLine, allLinks[part.Link], allLinks) then
                return true
            end
        elseif ClickedLink(partLine) ~= part.Link or #partLine.Lines ~= #children then
            return true
        else
            for j, child in ipairs(children) do
                if partLine.Lines[j].Text ~= child.Text or ClickedLink(partLine.Lines[j]) ~= child.Link then
                    return true
                end
            end
        end
    end
    return false
end

-- An achievement whose entry raises counts as wrong, so the run names it instead of skipping the check
function observe.menulinks(feature)
    local entry
    for _, candidate in ipairs(addon.Slots.AchievementMenu.Entries) do
        if candidate.Owner == feature.Name then
            entry = candidate
        end
    end
    local seen, wrong = 0, {}
    for id, links in next, feature.MenuLinks() do
        local achievement = type(id) == "number" and addon.Data.Achievements[id]
        if achievement then
            seen = seen + 1
            local ok, right = pcall(function()
                local root = {Lines = {}}
                if entry and entry:CheckAdd(achievement) then
                    entry:Add(root, achievement, linesBuilder)
                end
                return #root.Lines == 1 and not DiffersFrom(root.Lines[1], links, feature.MenuLinks())
            end)
            if not ok or not right then
                tinsert(wrong, id)
            end
        end
    end
    if seen == 0 then
        return "no links"
    end
    sort(wrong)
    return #wrong == 0 and "every link" or "wrong on " .. table.concat(wrong, ",")
end

function observe.objectives(feature)
    local entry = addon.Slots.TooltipObjectives.Find(feature.Objectives)
    if not entry then
        return "criteria"
    end
    return entry.Owner == feature.Name and "own lines" or "lines of another owner"
end

-- An achievement can stand in more than one entry, so fewer achievements than entries is no fault
function observe.processed(feature)
    local entries, processed = feature.Processed()
    if entries == 0 then
        return "no data files"
    end
    return processed > 0 and "processed" or "none"
end

-- Its entry in the slot, and a modifier click on a row reaching the slot opens the row's achievement
-- (Slots.RowModifiers.Handle, which AchievementButtonMixin.lua's ProcessModifiers calls last)
function observe.modifier(feature)
    local slot = addon.Slots.RowModifiers
    if not slot then
        return "no slot"
    end
    if not Owns(slot.Entries, feature) then
        return "no modifier"
    end
    local row = {Achievement = {Id = -1}}
    local opened, ok = WithOpenRecorded(feature, function() slot.Handle(row) end)
    return ok and opened == row.Achievement and "modifier opens" or "modifier does not open"
end

-- Whether the registry ran the feature's AfterDataLoad; nil before the data load finished
function observe.afterload(feature)
    local registry = addon.Features
    if type(registry.RanAfterDataLoad) ~= "function" then
        return "no phase"
    end
    if not registry.DataHasLoaded() then
        return nil, "the data load has not finished"
    end
    return registry.RanAfterDataLoad(feature.Name) and "ran" or "not run"
end

-- Its key binding (Features.lua, AddBinding): its name for Blizzard's Key Bindings window, and a press through
-- Bindings.xml's KrowiAF_RunBinding, with the target's function recorded instead of run
local function PressBinding(binding)
    local named = _G["BINDING_NAME_" .. binding.Command] ~= nil
    local target, method = binding.Target(), binding.Method or "Toggle"
    local original, pressed = target[method], false
    target[method] = function() pressed = true end
    local ok = pcall(KrowiAF_RunBinding, binding.Command)
    target[method] = original
    return ("%s, %s"):format(named and "named" or "no name", not ok and "raises" or pressed and "runs" or "does nothing")
end

function observe.binding(feature)
    return PressBinding(feature.Binding)
end

function observe.binding2(feature)
    return PressBinding(feature.Binding2)
end

function observe.made(feature)
    return feature.Made() and "made" or "none"
end

-- Whether the registry ran the feature's AfterAchievementUI; nil before Blizzard's achievement window loaded
function observe.afterui(feature)
    local registry = addon.Features
    if type(registry.RanAfterAchievementUI) ~= "function" then
        return "no phase"
    end
    if not registry.AchievementUIHasLoaded() then
        return nil, "the achievement window has not loaded"
    end
    return registry.RanAfterAchievementUI(feature.Name) and "ran" or "not run"
end

function observe.headerbutton(feature)
    for _, entry in ipairs(addon.Slots.HeaderButtons.Entries) do
        if entry.Owner == feature.Name then
            return entry.Order == feature.HeaderButton and "button in place" or "button at " .. tostring(entry.Order)
        end
    end
    return "no button"
end

function observe.movable(feature)
    return Owns(addon.Slots.MovableFrames.Entries, feature) and "window" or "no window"
end

function observe.pointsclick(feature)
    return Owns(addon.Slots.PointsClicks.Entries, feature) and "one click" or "no click"
end

function observe.tabframe(feature)
    return Owns(addon.Slots.TabFrames.Entries, feature) and "makes one" or "none"
end

function observe.watcher(feature)
    return Owns(addon.Slots.SelectionWatchers.Entries, feature) and "told" or "not told"
end

function observe.tab(feature)
    local slot = addon.Slots.DataManagerTabs
    if not slot then
        return "no slot"
    end
    return Owns(slot.Entries, feature) and "tab" or "no tab"
end

function observe.followswitch(feature)
    local frame, method, run = feature.Follows()
    local shown, original = {}, nil
    if frame then
        original = frame[method]
        -- the method itself, with what it does to the frame noted on the way (the headless frames keep no shown state);
        -- without a map open it stops once it has shown the button
        frame[method] = function(self)
            local ownShow, ownHide = rawget(self, "Show"), rawget(self, "Hide")
            local show, hide, did = self.Show, self.Hide, "neither"
            self.Show = function(...) did = "shown" return show(...) end
            self.Hide = function(...) did = "hidden" return hide(...) end
            pcall(run, self)
            self.Show, self.Hide = ownShow, ownHide
            shown[#shown + 1] = did
        end
    end
    local was = addon.Features.GetSwitch(feature.Name)
    local ok, problem = pcall(function()
        addon.Features.SetSwitch(feature.Name, not was)
        addon.Features.SetSwitch(feature.Name, was)
    end)
    if frame then
        frame[method] = original
    end
    if not ok then
        addon.Features.SetSwitch(feature.Name, was)
        error(problem, 0)
    end
    if not feature.Follows() then
        return "nothing made"
    end
    return table.concat(shown, ", ")
end

function observe.slots(feature)
    local slots = addon.Slots
    if type(slots) ~= "table" or type(slots.Owned) ~= "function" then
        return "no slots"
    end
    return #slots.Owned(feature.Name) > 0 and "owns entries" or "owns none"
end

-- Each of its help pages; all must agree, else the first page that differs is named
function observe.help(feature)
    local window = addon.Options.Window
    local title
    for _, registered in ipairs(addon.Features.List()) do
        if registered.Name == feature.Name then
            title = registered.Title
        end
    end
    local ids = type(feature.Help) == "table" and feature.Help or {feature.Help}
    local seen
    for index, id in ipairs(ids) do
        -- The first page is the section with the switch; a later one names that section (Features.lua WireHelp)
        local offLine = title and addon.L[index == 1 and "Feature Off Help" or "Feature Off Help Other Section"]:K_ReplaceVars({feature = title})
        local page = window and window.Help and window.Help[id]
        local got
        if not page then
            got = "no page"
        else
            local first = page.Blocks and page.Blocks[1]
            local hasOffLine = offLine ~= nil and first ~= nil and first.Text == offLine
            local hasShowMe = type(page.ShowMe) == "function" or type(page.ShowMeSecure) == "function"
            if hasShowMe and not hasOffLine then
                got = "show me"
            elseif hasOffLine and not hasShowMe then
                got = "off line"
            else
                got = hasShowMe and "show me and off line" or "neither"
            end
        end
        if seen and got ~= seen then
            return seen .. ", but " .. got .. " on " .. id
        end
        seen = got
    end
    return seen
end

-- env.LoadCalls: { {File, What} } for everything made while a file loaded; only files under Features/<Name>/ count
function observe.load(feature, env)
    if not env.LoadCalls then
        return nil, "headless only: the file load is watched headlessly"
    end
    local prefix = "Features/" .. feature.Name .. "/"
    local made = {}
    for _, call in ipairs(env.LoadCalls) do
        if call.File:sub(1, #prefix) == prefix then
            made[#made + 1] = call.File .. " " .. call.What
        end
    end
    if #made > 0 then
        return "made " .. table.concat(made, ", ")
    end
    return env.HasFeatureFiles and env.HasFeatureFiles(feature.Name) and "nothing made" or "no feature files"
end

-- One check of one feature in its state, as a result line
local function RunCheck(env, feature, scenario, state)
    local name = ("%s/%s-%s"):format(state, feature.Name, scenario.Check)
    local recorded, target = scenario.Recorded[state], scenario.Target[state]
    local own = not addon.Util.IsMainline and feature.Classic and feature.Classic[scenario.Check]
    if own and own[state] then
        recorded, target = own[state], own[state]
    end
    local ok, got, reason = pcall(observe[scenario.Check], feature, env)
    if not ok then
        got, reason = nil, "raised: " .. tostring(got)
    end
    local status, targetMet, tail
    if not got then
        status, tail = "SKIP", reason or "nothing observed"
    else
        status = got == recorded and "PASS" or "FAIL"
        targetMet = got == target
        tail = ("got=[%s] target=[%s] %s"):format(got, target, targetMet and "met" or "open")
    end
    return {
        Name = name,
        Status = status,
        TargetMet = targetMet,
        Line = ("features/%s: %s recorded=[%s] %s"):format(name, status, recorded, tail)
    }
end

-- env: Global(name) -> value; LoadCalls and HasFeatureFiles(name) headlessly; State(feature) overrides the profile's,
-- nil leaving the feature out of the run (headlessly: one without a switch in the boot with the switches off)
-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
function features.Run(env, observations)
    local results = {}
    for _, feature in ipairs(features.Known) do
        local isHere = not feature.RetailOnly or addon.Util.IsMainline
        local state = isHere and features.State(feature)
        if isHere and env.State then state = env.State(feature) end
        if state then
            tinsert(observations, ("%s is %s"):format(feature.Name, state))
            for _, scenario in ipairs(features.Scenarios) do
                if (not scenario.When or feature[scenario.When]) and not (scenario.Unless and feature[scenario.Unless]) and (not scenario.ReadsData or not feature.DataRetailOnly or addon.Util.IsMainline) then
                    tinsert(results, RunCheck(env, feature, scenario, state))
                end
            end
        end
    end
    return results
end

-- In game ------------------------------------------------------------------------------------------------------------

local gameEnv = {}

function gameEnv.Global(name)
    return _G[name]
end

addon.Tests.Ready.features = function()
    if not addon.LoadState.IsCacheBuilt() then -- the reward ids reach the feature during the data load
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Suites.features = function()
    local observations = {}
    local results = features.Run(gameEnv, observations)
    collectgarbage("collect")
    UpdateAddOnMemoryUsage()
    tinsert(observations, ("memory after a full collect: %.0f KB"):format(GetAddOnMemoryUsage(addonName)))
    return results, observations
end