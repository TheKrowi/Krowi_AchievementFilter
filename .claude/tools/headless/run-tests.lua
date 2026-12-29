---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- Headless test runner: evaluates the addon files a suite needs in plain Lua 5.1 with WoW frames
-- and the relevant FrameXML functions modelled, then runs the suite's scenarios from Tests/<Suite>.lua,
-- the same scenarios /kaftest runs in the game against the real frames. Every scenario prints one
-- line, PASS when the code still behaves as the scenario's Recorded field says, so a behaviour change
-- is a diff of the scenario file; Read-GameTests.ps1 diffs the game's lines against these.
--
-- Usage: lua.exe run-tests.lua <repoRoot> [suite] [-client Retail|Classic] [-check]
--   (no flag)  print every scenario line and a summary, for both clients unless -client is given
--   -check     print only "<file>:<line>: <message>" per scenario that does not pass (what Check-Repo.ps1
--              runs as the unit-tests rule); exit 1 when any scenario fails or is skipped
-- Suites: escape (Gui/FramesForClosing.lua), special (Data/SpecialCategoryAchievements.lua, Data/SpecialCategories.lua,
--         SavedVariables/Achievements.lua: Watch List, Excluded and Tracking membership and the rebuilds the
--         layout options trigger; the option setters in Options/Layout.lua run in game, and headlessly only for the
--         login load's moments, each on a whole-addon boot of its own),
--         navigation (Gui/Gui.lua's tab sub frames, the search box and Features/BrowsingHistory/Buttons.lua: which
--         navigation buttons each tab of the achievement window shows, issue #325, and whether the back arrow's
--         tooltip can list an achievement the game does not know; Gui/WindowFrames/AchievementFrameTabButtonFactory/:
--         how often one Blizzard tab click runs the tab factory's update hook), worldmap (Features/WorldMapButton/ with
--         the Krowi_WorldMapButtons library: whether the button stays in front of the Classic map when it resizes; on
--         Retail the strata game rule the map reads when it shows),
--         obtainable (Objects/Achievement.lua's SetTemporaryObtainable and Data/TemporaryObtainable.lua: the record an
--         Obtainable() call stores and the state it gives, on the real data load of client-env.lua), progress
--         (Data/Counts.lua and Gui/Gui.lua: the green, orange and red parts of a progress bar, issue #438,
--         on the real data load of client-env.lua), tooltip
--         (Features/TransmogSets/Tooltip.lua: whether the transmog set progress section of the achievement
--         tooltip finishes in a 12.1.5 environment without the global GetItemInfo; MostProgress.lua: whether the Most
--         progress section shows on an achievement with transmog set data; Gui/BlizzardOverrides.lua: which tooltip a
--         category button of Blizzard's Achievements and Guild tabs shows, issue #300; on Classic, on the real data load,
--         that no achievement has transmog set data and Blizzard's category tooltip function stays Blizzard's), guide
--         (Features/AchievementGuides/ and Gui/Waypoint.lua, the guide's tooltip and
--         right-click menu sections: achievement guides and their waypoints, once their files exist), menu
--         (Features/RightClickMenu/AchievementMenu.lua: whether a "go to" entry for an achievement the addon
--         does not register is greyed out, and whether entries and the title for an id the game does not know can be
--         built and what they say), memory (TaintDiagnostics.lua and Data/EventData.lua with the custom event
--         timers: what the addon's background jobs, the taint probe's sweep and the event-reminder refresh, allocate a
--         minute and keep), events (Data/EventData.lua with Features/EventReminders/Data/EventScheduler.lua and the custom timers, on the real
--         data load: the Curse Surges from Blizzard's event scheduler and the soup on its fixed schedule), schedules
--         (Features/EventReminders/Data/EventSchedules.lua and Features/EventReminders/Data/EventObserver.lua on the real data load: the older expansions' events on
--         their fixed schedules, and what the watcher learns from the POIs), tracking
--         (Gui/WindowFrames/AchievementButton/TrackingSlots.lua: what the Track button does at the tracking cap), options
--         (the options window's model over the real AceConfig tables, on the whole-addon load of options-env.lua), help
--         (Options/Window/Help/: the explanations, pictures and Show me the window's help pane reads, on the same load;
--         and Features/WorldMapButton/ShowMe.lua, the maps page's route, on a load of its own, against models of Blizzard's Settings
--         window, the game menu and the minimap's map button: whether it lays its see-through button while either window
--         is open, docs/work/2026-11-07-settings-panel-taint),
--         earned (Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua with Api/API.lua and
--         Data/AchievementCache.lua on the real data load: what the achievement window recounts when an achievement is
--         earned and then opened in it), plugins (Plugins/ZygorGuidesViewer.lua with Api/PluginsApi.lua and the
--         ADDON_LOADED wiring of Krowi_AchievementFilter.lua: whether Zygor's guide icons are on the addon's rows at the
--         list's first draw, issue #365; on Classic, with Mists' own Zygor on, that the plugin's gate stays shut), popups (Features/EventReminders/AlertSystem.lua and Features/EventReminders/Options.lua on the
--         whole-addon load, against a model of Blizzard's alert frames: where the location options put the pop-ups,
--         whether the game's toasts keep Blizzard's stacking, Show and Hide placeholders, issues #188 and #364; and
--         Features/EventReminders/SideButtonSystem.lua after a Side Button Anchor change, on models of its two anchors), runner
--         (Tests/Tests.lua itself, headless only, docs/work/2026-11-08-test-run-history: how many runs History keeps
--         after a /kaftest run of many entries, also with a run from outside it reporting in between, and after a single
--         run, and that a run puts the suites that need the achievement window's first draw first), features
--         (Features.lua, Slots.lua and every feature under Features/, docs/work/2026-11-08-feature-split-poc: two
--         whole-addon boots through options-env.lua, one with each feature off and one with it on, and whether a
--         feature that is off starts, keeps a frame, data or a slot entry, and whether a feature's files make anything
--         while they load), store (Settings/Store.lua on its own through settings-store.lua,
--         docs/work/2026-11-25-settings-store: declarations, kinds, the two profile systems, WithDefaults, the logout save),
--         filters (Filters.lua, Data/Counts.lua, Gui/AchievementSearch.lua and
--         Gui/WindowFrames/FilterButton/FilterButtonMixin.lua on a whole-addon load, docs/work/2026-12-05-filters-suite: each
--         filter rule, the sorts, the search's matches, Earned By in the counts and the leaks of filter state),
--         merged (Objects/Category.lua's merge and the achievement list's rows,
--         Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua, on a whole-addon load,
--         docs/work/2026-12-24-merged-category-headers: the header above each merged category, sorting, filters, nesting),
--         window (what the achievement window shows after a change, on a whole-addon load with window-model.lua,
--         docs/work/2026-12-25-facts-progress-results: an earn, the filters, the lists, a look, a profile switch, with the
--         window open, closed, on another tab or on the Summary),
--         windows (headless only, docs/work/2026-12-27-window-same-rules: two windows next to each other on that load, and
--         what one changes of what the other has open),
--         isolation (headless only, docs/work/2026-12-06-error-isolation: what one error costs in the login cache walk,
--         the features' start, the row slots, the transmog tooltip, the Defaults button, a computed default and the
--         event scheduler, each on a client of its own, and the places in the achievement window's row of header buttons)
--
-- Retail model is 12.1: the Blizzard_GameMenuEsc handler registry, the UI panel manager (its slots stay
-- empty because the addon shows the achievement window with a plain Show), UISpecialFrames, static
-- popups, the Menu manager (context menus only; legacy dropdowns close without consuming). Classic model
-- is the legacy single ToggleGameMenu chain without the registry. Only globals the game really has are
-- provided, so a call to a Blizzard local shows up here as a nil call. Tests/Escape.lua documents the sources.

local root = ...
assert(root, "usage: run-tests.lua <repoRoot> [suite] [-client Retail|Classic] [-check]")
root = root:gsub("\\", "/"):gsub("/$", "")
local suiteArg, mode, clientArg
local args = { select(2, ...) }
local i = 1
while i <= #args do
    if args[i] == "-check" then mode = "-check"
    elseif args[i] == "-client" then clientArg = args[i + 1] i = i + 1
    else suiteArg = args[i] end
    i = i + 1
end
assert(clientArg == nil or clientArg == "Retail" or clientArg == "Classic", "-client must be Retail or Classic")

local function readFile(path)
    local f = assert(io.open(path, "rb"))
    local s = f:read("*a")
    f:close()
    if s:sub(1, 3) == "\239\187\191" then s = s:sub(4) end
    return s
end

local function findLine(rel, needle)
    local n = 0
    for line in readFile(root .. "/" .. rel):gmatch("[^\n]*\n?") do
        n = n + 1
        if line:find(needle, 1, true) then return n end
        if line == "" then break end
    end
    return 1
end

-------------------------------------------------------------------------------------------------
-- Frame model: Show/Hide with OnShow/OnHide scripts and hooks, like the game's, nothing more. Unlike the game, the
-- scripts run only when the frame's own Show/Hide changes its flag, not when a parent's visibility changes it.
-- Strata as the game has it: a frame that never set one has its parent's, and setting one moves every descendant
-- along (SetFixedFrameStrata, which opts a frame out, is not modelled; levels are not modelled at all).
-------------------------------------------------------------------------------------------------
local Frame = {}
local frameMt = {
    __index = function(self, k)
        local method = Frame[k]
        if method == nil then error(("frame method %s is not modelled by run-tests.lua"):format(tostring(k)), 2) end
        return method
    end,
}
local lenientMt = { __index = Frame } -- for suites whose addon code reads frame fields that are still nil, as the game allows
local function NewFrame(name, parent, lenient)
    local frame = setmetatable({ name = name, parent = parent, shown = false, scripts = {}, hooks = {}, children = {} }, lenient and lenientMt or frameMt)
    local siblings = parent and rawget(parent, "children")
    if siblings then table.insert(siblings, frame) end
    return frame
end
function Frame:RunScript(kind, ...)
    if self.scripts[kind] then self.scripts[kind](self, ...) end
    for _, hook in ipairs(self.hooks[kind] or {}) do hook(self, ...) end
end
function Frame:Show()
    if self.shown then return end
    self.shown = true
    self:RunScript("OnShow")
end
function Frame:Hide()
    if not self.shown then return end
    self.shown = false
    self:RunScript("OnHide")
end
function Frame:IsShown() return self.shown end
function Frame:IsVisible()
    local f = self
    while f do
        if not f.shown then return false end
        f = rawget(f, "parent")
    end
    return true
end
function Frame:SetScript(kind, fn) self.scripts[kind] = fn end
function Frame:GetScript(kind) return self.scripts[kind] end
function Frame:HookScript(kind, fn)
    self.hooks[kind] = self.hooks[kind] or {}
    table.insert(self.hooks[kind], fn)
end
function Frame:GetName() return rawget(self, "name") end -- rawget: a missing field must not trip the unknown-method guard
function Frame:GetParent() return rawget(self, "parent") end
function Frame:RegisterEvent() end
function Frame:UnregisterEvent() end
function Frame:SetOwner() end
function Frame:SetText(text) rawset(self, "_text", text) end
function Frame:GetText() return rawget(self, "_text") end
function Frame:SetShown(shown) if shown then self:Show() else self:Hide() end end
-- Layout and state the suites never assert on: stored where a getter needs it, otherwise ignored
-- Points are recorded, so a suite can read an anchor back the way GetPoint gives it in the game
function Frame:SetPoint(point, relativeTo, ...)
    local points = rawget(self, "_points") or {}
    rawset(self, "_points", points)
    points[#points + 1] = { point, relativeTo, ... }
end
function Frame:ClearAllPoints() rawset(self, "_points", nil) end
function Frame:GetPoint(index)
    local point = (rawget(self, "_points") or {})[index or 1]
    if point then return unpack(point) end
end
function Frame:SetAllPoints() end
function Frame:SetSize(width, height) rawset(self, "_width", width) rawset(self, "_height", height) end
function Frame:SetWidth(width) rawset(self, "_width", width) end
function Frame:SetHeight(height) rawset(self, "_height", height) end
function Frame:GetWidth() return rawget(self, "_width") or 0 end
function Frame:GetHeight() return rawget(self, "_height") or 0 end
function Frame:SetFrameStrata(strata)
    rawset(self, "_strata", strata)
    for _, child in ipairs(rawget(self, "children")) do Frame.SetFrameStrata(child, strata) end -- the engine's move, which runs no Lua hook on the children
end
function Frame:GetFrameStrata()
    local strata, parent = rawget(self, "_strata"), rawget(self, "parent")
    if strata then return strata end
    return parent and parent:GetFrameStrata() or "MEDIUM"
end
function Frame:SetFrameLevel(level) rawset(self, "_level", level) end
function Frame:GetFrameLevel() return rawget(self, "_level") or 0 end
function Frame:SetID(id) rawset(self, "_id", id) end
function Frame:GetID() return rawget(self, "_id") or 0 end
function Frame:Enable() rawset(self, "_disabled", false) end
function Frame:Disable() rawset(self, "_disabled", true) end
function Frame:IsEnabled() return not rawget(self, "_disabled") end
function Frame:EnableMouse() end
function Frame:SetTexture() end
function Frame:SetMaxLetters() end
function Frame:SetEnabled(enabled) rawset(self, "_disabled", not enabled) end
function Frame:SetMotionScriptsWhileDisabled() end
function Frame:SetClampedToScreen() end
function Frame:SetMovable() end
function Frame:StartMoving() end
function Frame:StopMovingOrSizing() end
-- Font strings: one line of 12 pixels and 6 pixels per character, enough for layout code to stack them
function Frame:CreateFontString() local fontString = NewFrame(nil, self, true) fontString.shown = true return fontString end
function Frame:SetJustifyH() end
function Frame:SetWordWrap() end
function Frame:GetStringHeight() return 12 end
function Frame:GetTextWidth() return #(tostring(rawget(self, "_text") or "")) * 6 end
function Frame:GetStringWidth() return self:GetTextWidth() end
function Frame:CreateTexture() local texture = NewFrame(nil, self, true) texture.shown = true return texture end
function Frame:SetAtlas() end
function Frame:SetDesaturated() end
function Frame:SetAlpha(alpha) rawset(self, "_alpha", alpha) end
function Frame:SetHighlightTexture() end
function Frame:SetNormalFontObject() end
function Frame:SetHighlightFontObject() end
function Frame:SetDisabledFontObject() end

local function Stub(name)
    local mt = {}
    mt.__index = function(t, k)
        local child = Stub(name .. "." .. tostring(k))
        rawset(t, k, child)
        return child
    end
    mt.__call = function() return Stub(name .. "()") end
    mt.__tostring = function() return "<stub " .. name .. ">" end
    mt.__concat = function(a, b) return tostring(a) .. tostring(b) end
    return setmetatable({}, mt)
end

-------------------------------------------------------------------------------------------------
-- One client: a sandboxed global environment plus the Blizzard model for that client
-------------------------------------------------------------------------------------------------
local headlessDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
local loadSelection = assert(loadfile(headlessDir .. "/selection.lua"))() -- after a suite made its addon.Tests

local function BuildClient(client)
    local isRetail = client == "Retail"
    local env = {}
    env._G = env
    env.tinsert, env.tremove, env.sort, env.wipe = table.insert, table.remove, table.sort, function(t) for k in pairs(t) do t[k] = nil end return t end
    env.format, env.strupper, env.strlower, env.strsub, env.strfind, env.strmatch, env.gsub = string.format, string.upper, string.lower, string.sub, string.find, string.match, string.gsub
    env.floor, env.ceil, env.abs, env.max, env.min = math.floor, math.ceil, math.abs, math.max, math.min
    -- the game's bit library (the vendored Lua has none) and the achievement flags from Blizzard_FrameXMLBase's Constants.lua,
    -- which every client defines
    env.bit = { band = function(a, b)
        local result, place = 0, 1
        while a > 0 and b > 0 do
            if a % 2 == 1 and b % 2 == 1 then result = result + place end
            a, b, place = math.floor(a / 2), math.floor(b / 2), place * 2
        end
        return result
    end }
    env.ACHIEVEMENT_FLAGS_ACCOUNT, env.EVALUATION_TREE_FLAG_PROGRESS_BAR = 0x00020000, 0x00000001
    env.strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
    env.strsplit = function(sep, s) local out = {} for piece in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = piece end return unpack(out) end
    env.CopyTable = function(t) local r = {} for k, v in pairs(t) do r[k] = type(v) == "table" and env.CopyTable(v) or v end return r end
    local hooks = {}
    env.hooksecurefunc = function(a, b)
        if type(a) == "string" then
            hooks[a] = hooks[a] or {}
            table.insert(hooks[a], b)
            local original = rawget(env, a)
            -- A modelled Blizzard function: the hook runs after it with its arguments, as in the game. A hook on a function
            -- the model does not define is only recorded (the game would error); the escape suite runs those itself
            if type(original) == "function" then
                rawset(env, a, function(...)
                    local results = { original(...) }
                    b(...)
                    return unpack(results)
                end)
            end
        end
    end
    env.securecall = function(f, ...)
        if type(f) == "string" then f = env[f] end
        return f(...)
    end
    env.securecallfunction = function(f, ...) return f(...) end
    -- A suite that loads GUI code sets lenient (fields read while nil return nil), createShown (a new frame is shown,
    -- as in the game; the escape and special suites keep frames hidden until shown) and templates (name -> function
    -- applying the mixin, scripts and children of an XML template the code under test depends on)
    local frameOptions = { lenient = false, createShown = false, templates = {} }
    env.CreateFrame = function(_, name, parent, template)
        local frame = NewFrame(name, parent, frameOptions.lenient)
        frame.shown = frameOptions.createShown
        if name then rawset(env, name, frame) end
        local apply = template and frameOptions.templates[template]
        if apply then apply(frame) end
        return frame
    end
    env.UISpecialFrames = {}
    env.UIParent = NewFrame("UIParent")
    env.UIParent.shown = true
    env.InCombatLockdown = function() return false end
    env.GetBuildInfo = function()
        if isRetail then return "12.1.0", "69587", "Sep 4 2026", 120100 end
        return "5.5.4", "69585", "Sep 4 2026", 50504
    end
    env.date = os.date
    local knownGlobals = { LibStub = true, UnitFactionGroup = true, C_Timer = true, SlashCmdList = true }
    setmetatable(env, {
        __index = function(_, k)
            local base = rawget(_G, k)
            if base ~= nil then return base end
            if type(k) == "string" and (knownGlobals[k] or k:match("^C_%u") or k:match("^[A-Z][A-Z0-9_]+$")) then
                local s = Stub(k)
                rawset(env, k, s)
                return s
            end
            return nil
        end,
    })

    local addon = {
        Metadata = { Title = "Krowi's Achievement Filter", Version = "0.0", Prefix = "KrowiAF" },
        L = setmetatable({}, { __index = function(_, k) return k end }),
        Diagnostics = { DebugEnabled = function() return true end, TraceEnabled = function() return false end, Trace = function() end, Debug = function() end },
        Util = { IsMainline = isRetail, IsModern = isRetail, IsForever = false, IsClassicWithAchievements = not isRetail },
        Tests = { Suites = {}, Ready = {}, Async = {}, FirstDraw = {} },
    }
    setmetatable(addon, { __index = function(t, k)
        -- a real settings store made from the suite's fake old-shaped addon.Options.db (docs/work/2026-11-25-settings-store),
        -- made the first time code asks for it
        local options = rawget(t, "Options")
        if k == "Settings" and type(options) == "table" and type(rawget(options, "db")) == "table" then
            return assert(loadfile(headlessDir .. "/settings-store.lua"))().FromFakeProfile(root, t)
        end
        -- the dropdowns' numbers by name are the real ones (Settings/Enum.lua), never a stub: a stub compares only
        -- with itself, so code and scenarios would agree on values no saved file holds
        if k == "Enum" then
            local chunk = assert(loadstring(readFile(root .. "/Settings/Enum.lua"), "@Settings/Enum.lua"))
            chunk("Krowi_AchievementFilter", t)
            return rawget(t, "Enum")
        end
        local s = Stub("addon." .. tostring(k)) rawset(t, k, s) return s
    end })

    local function loadAddonFile(rel)
        local chunk, err = loadstring(readFile(root .. "/" .. rel), "@" .. rel)
        assert(chunk, err)
        setfenv(chunk, env)
        return chunk("Krowi_AchievementFilter", addon)
    end

    -- --- Blizzard model (sources listed in Tests/Escape.lua) ---------------------------------
    local state = { popup = false, menu = false, dropdown = false }
    local panelSlots = {} -- FramePositionDelegate: area key -> frame, filled only by ShowUIPanel
    local panelKeys = { "left", "center", "right", "doublewide", "fullscreen" }
    local escHandlers = {}
    if isRetail then
        env.GameMenuEscPriority = { Dialog = 1, Menu = 2, Casting = 4, FrameworkPre = 5, Framework = 6, FrameworkPost = 7, AddOn = 8, AddOnPost = 9, AddOnPost2 = 10, World = 11 }
        env.RegisterGameMenuEscHandler = function(priority, handler)
            assert(type(priority) == "number" and type(handler) == "function", "RegisterGameMenuEscHandler(priority, handler)")
            escHandlers[#escHandlers + 1] = { priority = priority, handler = handler }
        end
    end
    env.UIPanelWindows = { AchievementFrame = { area = "doublewide", pushable = 0, xoffset = 80, whileDead = 1 } }
    env.GetUIPanel = function(key) return panelSlots[key] end
    env.ShowUIPanel = function(frame)
        if not frame or frame:IsShown() then return end
        local layout = env.UIPanelWindows[frame:GetName() or ""]
        if layout then panelSlots[layout.area] = frame end
        frame:Show()
    end
    env.HideUIPanel = function(frame)
        if not frame or not frame:IsShown() then return end -- Blizzard's early return: a hidden panel keeps its slot
        local layout = env.UIPanelWindows[frame:GetName() or ""]
        if layout then panelSlots[layout.area] = nil end
        frame:Hide()
    end
    env.StaticPopup_EscapePressed = function()
        if state.popup then
            state.popup = false
            return 1
        end
    end
    local menuManager = {}
    function menuManager:GetOpenMenu() return state.menu and {} or nil end -- a legacy dropdown is not tracked by the manager (verified in game)
    function menuManager:HandleESC()
        if state.menu then
            state.menu = false
            return true
        end
        return false
    end
    function menuManager:CloseMenus() state.menu = false end
    env.Menu = { GetManager = function() return menuManager end }
    env.CloseMenus = function()
        state.dropdown = false -- hides the UIMenus entries and returns nothing
    end
    env.CloseSpecialWindows = function()
        local found
        for _, name in pairs(env.UISpecialFrames) do
            local frame = rawget(env, name)
            if frame and frame:IsShown() then
                frame:Hide()
                found = 1
            end
        end
        return found
    end
    env.CloseWindows = function()
        local found
        for _, key in ipairs(panelKeys) do
            if panelSlots[key] then found = true end
        end
        for _, key in ipairs(panelKeys) do
            env.HideUIPanel(panelSlots[key])
        end
        found = env.securecall("CloseSpecialWindows") or found
        return found
    end
    env.CloseAllWindows = function() return env.CloseWindows() end

    return {
        client = client, isRetail = isRetail, env = env, addon = addon, hooks = hooks, state = state,
        escHandlers = escHandlers, loadAddonFile = loadAddonFile, frames = frameOptions,
    }
end

-- C_AreaPoiInfo.GetAreaPOIInfo([uiMapID], areaPoiID) checks its arguments as the game does: a map that is neither a
-- number nor nil raises "bad argument #1" (a data row's false map did in game, 2026-10-21), so every model of it calls this
local function CheckAreaPoiArgs(mapId, areaPoiId)
    if mapId ~= nil and type(mapId) ~= "number" then
        error("bad argument #1 to 'GetAreaPOIInfo' (number or nil expected, got " .. type(mapId) .. ")", 3)
    end
    if type(areaPoiId) ~= "number" then
        error("bad argument #2 to 'GetAreaPOIInfo' (number expected, got " .. type(areaPoiId) .. ")", 3)
    end
end

-- Blizzard's calendar as Data/EventData.lua reads and moves it, for the calendar stories of the events and special suites
-- (docs/work/2026-12-05-calendar-month-jump). The calendar shows whichever month C_Calendar has selected, which
-- SetAbsMonth and SetMonth move (wow-ui-source Blizzard_Calendar.lua: CalendarFrame_Update reads GetMonthInfo). Today is a
-- fixed day with one holiday on it, HolidayId, going on from yesterday to tomorrow. CalendarFrame exists once
-- Blizzard_Calendar loads (SetLoaded; false, not nil, so no env answers it with a stub), and its Show selects today's
-- month as CalendarFrame_OnShow does. With Secret on, every event's calendarType is a string only the model's
-- canaccessvalue rejects, as on a restricted map (Tests/README.md: a secret keeps its type). C_Timer.After waits for
-- RunTimers. Install puts the model into the env, Remove puts back what was there; Fresh runs Data/EventData.lua again
-- through loadEventData, so a story starts with no cache and no refusal.
local function ModelCalendar(env, addon, loadEventData)
    local today = { year = 2027, month = 1, monthDay = 15, weekday = 6, hour = 12, minute = 0 }
    local now = os.time({ year = today.year, month = today.month, day = today.monthDay, hour = today.hour, min = today.minute })
    local secret = "a secret calendarType"
    -- LaterHolidayId: on 10 April only; NextYearHolidayId: on 3 January next year. A selection costs SelectMs on the model's clock; OnSelect is another addon's code run
    -- by it; the days of BadMonth (its offset from today's) cannot be read
    local model = { HolidayId = 141, LaterHolidayId = 142, NextYearHolidayId = 143, Secret = false }
    local selected, timers, saved, clock
    local frame = { shown = false }
    function frame:IsShown() return self.shown end
    local function Select(month, year)
        selected = { month = month, year = year }
        model.Selections, clock = (model.Selections or 0) + 1, (clock or 0) + (model.SelectMs or 0)
        if model.OnSelect then model.OnSelect() end
    end
    local function CalendarTime(t)
        local d = os.date("*t", t)
        return { year = d.year, month = d.month, monthDay = d.day, hour = d.hour, minute = d.min }
    end
    local function HolidayOn(offset, monthDay)
        if model.BadMonth and model.MonthOffset() == model.BadMonth then error("forced failure in a month") end
        if offset == 0 and selected.year == today.year + 1 and selected.month == 1 and monthDay == 3 then return model.NextYearHolidayId end
        if offset ~= 0 or selected.year ~= today.year then return nil end
        if selected.month == today.month and monthDay == today.monthDay then return model.HolidayId end
        if selected.month == 4 and monthDay == 10 then return model.LaterHolidayId end
    end
    local function NumDayEvents(offset, monthDay) return HolidayOn(offset, monthDay) and 1 or 0 end
    local envNames = { "C_Calendar", "C_DateAndTime", "C_Timer", "CalendarFrame", "canaccessvalue", "GetServerTime", "KrowiAF_GetUtcOffsetSeconds", "debugprofilestop", "CallErrorHandler" }
    function model.Install()
        saved = { env = {}, EventData = rawget(addon, "EventData"), GetSecondsSince = rawget(addon, "GetSecondsSince"),
            GetFrameBudget = rawget(addon, "GetFrameBudget"), HoldLoad = rawget(addon, "HoldLoad") }
        addon.GetFrameBudget = function() return 8 end
        addon.HoldLoad = function(hold) model.IsHeld = hold end -- Data/TaskRunner.lua's
        rawset(env, "debugprofilestop", function() return clock end)
        rawset(env, "CallErrorHandler", function(err) model.Handled = model.Handled + 1 return err end)
        for _, name in ipairs(envNames) do saved.env[name] = rawget(env, name) end
        rawset(env, "C_Calendar", {
            SetAbsMonth = function(month, year) Select(month, year) end,
            SetMonth = function(offset)
                local m = selected.month - 1 + offset
                Select(m % 12 + 1, selected.year + math.floor(m / 12))
            end,
            GetMonthInfo = function() return { month = selected.month, year = selected.year } end,
            GetNumDayEvents = NumDayEvents,
            GetDayEvent = function(offset, monthDay, index)
                if index ~= 1 or NumDayEvents(offset, monthDay) == 0 then return nil end
                return { eventID = HolidayOn(offset, monthDay), calendarType = (model.Secret or model.LaterSecret and HolidayOn(offset, monthDay) == model.LaterHolidayId) and secret or "HOLIDAY", title = "a holiday going on",
                    startTime = CalendarTime(now - 86400), endTime = CalendarTime(now + 86400) }
            end,
        })
        rawset(env, "C_DateAndTime", {
            GetCurrentCalendarTime = function() return { year = today.year, month = today.month, monthDay = today.monthDay, weekday = today.weekday, hour = today.hour, minute = today.minute } end,
            GetServerTimeLocal = function() return now end,
        })
        rawset(env, "C_Timer", { After = function(_, func) timers[#timers + 1] = func end })
        rawset(env, "canaccessvalue", function(value) return value ~= secret end)
        rawset(env, "GetServerTime", function() return now end)
        addon.GetSecondsSince = function(t) -- Globals.lua's
            return os.time({ year = t.year, month = t.month, day = t.monthDay, hour = t.hour, min = t.minute })
        end
    end
    function model.Remove()
        for _, name in ipairs(envNames) do rawset(env, name, saved.env[name]) end
        addon.EventData, addon.GetSecondsSince = saved.EventData, saved.GetSecondsSince
        addon.GetFrameBudget, addon.HoldLoad = saved.GetFrameBudget, saved.HoldLoad
    end
    function model.Fresh()
        timers, model.Secret, frame.shown = {}, false, false
        model.SelectMs, model.OnSelect, model.BadMonth, model.LaterSecret, model.IsHeld, model.Handled, clock = 0, nil, nil, nil, false, 0, 0
        Select(today.month, today.year)
        model.Selections = 0
        model.SetLoaded(true)
        loadEventData()
    end
    function model.SetLoaded(on) rawset(env, "CalendarFrame", on and frame or false) end
    function model.Show() -- the player opens the calendar
        frame.shown = true
        Select(today.month, today.year)
    end
    function model.Hide() frame.shown = false end
    function model.Page(offset) env.C_Calendar.SetMonth(offset) end -- the calendar's arrows (CalendarFrame_OffsetMonth)
    function model.MonthOffset() return (selected.year - today.year) * 12 + selected.month - today.month end
    function model.RunTimers()
        local due = timers
        timers = {}
        for _, func in ipairs(due) do func() end
        return #due > 0
    end
    return model
end

-------------------------------------------------------------------------------------------------
-- Suites: each takes a built client and returns results, the scenario file and observations
-------------------------------------------------------------------------------------------------
local suites = {}

suites.escape = function(c)
    local env, addon, state = c.env, c.addon, c.state
    -- The options window's library is not loaded here: the model gives its name as Krowi_Options 2 does (lib.WindowName),
    -- which Tests/Escape.lua looks the window up by
    local optionsWindowName = "Krowi_Options_2_Window"
    local libMan = Stub("KROWI_LIBMAN")
    rawset(libMan, "GetLibrary", function(_, name)
        if name == "Krowi_Options_2" then return { WindowName = optionsWindowName } end
        return Stub("KROWI_LIBMAN:GetLibrary(" .. tostring(name) .. ")")
    end)
    rawset(env, "KROWI_LIBMAN", libMan)
    local frames = {}
    for key, name in pairs({ Tooltip = "KrowiAF_FloatingAchievementTooltip", Options = optionsWindowName, Text = "KrowiAF_TextFrame", MapVerifier = "KrowiAF_MapVerifierFrame",
        Calendar = "KrowiAF_AchievementCalendarFrame", Achievements = "AchievementFrame", Modern = "KrowiAF_ModernWindow", GameMenu = "GameMenuFrame" }) do
        frames[key] = env.CreateFrame("Frame", name, env.UIParent)
    end
    frames.CalendarSide = env.CreateFrame("Frame", nil, frames.Calendar)
    frames.Calendar.SideFrame = frames.CalendarSide
    frames.OptionsPicture = env.CreateFrame("Frame", nil, frames.Options) -- the options window's lightbox
    frames.Options.Lightbox = frames.OptionsPicture
    -- The reward preview closes with the window its row belongs to (Features/RewardPreview/Window.lua, OnOwnerWindowHide);
    -- the feature counts as started here, as with every feature on
    frames.RewardPreview = env.CreateFrame("Frame", "KrowiAF_RewardPreview", env.UIParent)
    frames.Achievements:HookScript("OnHide", function() frames.RewardPreview:Hide() end)

    c.loadAddonFile("Krowi_AchievementFilter.lua") -- creates KrowiAF_SpecialFrame
    c.loadAddonFile("Gui/Gui.lua")
    c.loadAddonFile("Gui/FramesForClosing.lua")
    c.loadAddonFile("Tests/Escape.lua")
    local escape = addon.Tests.Escape
    for _, key in ipairs(escape.RegisteredKeys) do
        addon.Gui:RegisterFrameForClosing(frames[key])
    end
    local observations = {}
    if c.isRetail then -- registering there taints Blizzard's handler table (see Gui/FramesForClosing.lua); it must stay at 0
        observations[#observations + 1] = "Escape handlers the addon registered with Blizzard_GameMenuEsc: " .. #c.escHandlers
    end

    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.IsShown(key)
        if key == "GameMenu" then return escape.IsGameMenuShown() end
        return frames[key]:IsShown()
    end
    function headless.Show(key)
        frames[key]:Show() -- the achievement window too: the addon's toggle uses a plain Show
        return frames[key]:IsShown()
    end
    function headless.Close(key) frames[key]:Hide() end
    function headless.Arm(branch)
        if state[branch] == nil then return false end
        state[branch] = true
        return true
    end
    function headless.Press()
        escape.PressEscape()
        for _, hook in ipairs(c.hooks.ToggleGameMenu or {}) do hook() end
    end
    function headless.Reset()
        state.popup, state.menu, state.dropdown = false, false, false
        escape.ResetGameMenu()
        for _, key in ipairs(escape.FrameKeys) do frames[key]:Hide() end
        env.KrowiAF_SpecialFrame:Hide()
    end
    return escape.Run(headless), "Tests/Escape.lua", observations
end

-- The real object, special-category and saved-data code with the frames and options stubbed; two tabs, so
-- every special category has two roots. The rebuild is what Options/Layout.lua's DrawSubCategories does
-- (reset, reload) without the frame updates, since the option tables need the whole addon's load and its GUI.
suites.special = function(c)
    local env, addon = c.env, c.addon
    env.UnitGUID = function() return "Player-Test" end
    env.KrowiAF_Achievements = { Watched = {} }
    env.KrowiAF_SavedData = {}
    local noop = function() end
    env.KrowiAF_AchievementsFrame = { ScrollBox = { GetScrollPercentage = function() return 0 end, SetScrollPercentage = noop } }
    addon.Objects = {}
    addon.Gui = { SelectedTab = {} }
    addon.Changes = { Fire = noop } -- no window listens here
    local profile = {
        Categories = {
            WatchList = { ShowSubCategories = false, IgnoreFilters = true, CharacterSpecific = false },
            TrackingAchievements = { ShowSubCategories = false, DoLoad = true },
            Excluded = { Show = true, ShowSubCategories = false },
        },
        AdjustableCategories = { Summary = { true, true }, WatchList = { true, true }, TrackingAchievements = { true, true }, Excluded = { true, true }, Uncategorized = { true, true } },
    }
    addon.Options = { db = { profile = profile } }
    local nextCategoryId = 9000
    addon.Data = { Achievements = {}, Categories = {}, AchievementIds = {}, SavedData = {}, GetNextFreeCategoryId = function()
        nextCategoryId = nextCategoryId + 1
        return nextCategoryId
    end }
    addon.TrackingAchievements, addon.UncategorizedAchievements = {}, {} -- Data/AchievementCache.lua's tables
    c.loadAddonFile("Objects/Achievement.lua")
    c.loadAddonFile("Objects/Category.lua")
    c.loadAddonFile("Data/Counts.lua")
    addon.GetAchievementNumbers = function(_, _, ...) return ... end -- the counts ask the filters, which this suite does not load
    c.loadAddonFile("SavedVariables/Owner.lua")
    c.loadAddonFile("SavedVariables/SavedData.lua")
    c.loadAddonFile("SavedVariables/Achievements.lua")
    c.loadAddonFile("Data/LoadState.lua")
    addon.LoadState.TriggerOnCategoriesLoaded() -- as in game, where the suite runs after the load
    addon.LoadState.TriggerOnSpecialCategoriesLoaded()
    addon.LoadState.TriggerOnCacheBuilt()
    c.loadAddonFile("Data/SpecialCategories.lua")
    c.loadAddonFile("Data/SpecialCategoryAchievements.lua")
    addon.Tabs, addon.TabsOrder = {}, { "Achievements", "Expansions" }
    for _, name in ipairs(addon.TabsOrder) do
        local tab = { Name = name, Text = name } -- as Api/TabDataApi.lua makes a tab
        tab.Category = addon.Objects.Category:New(addon.Data.GetNextFreeCategoryId(), name)
        tab.Category:SetTabName(name)
        addon.Data.Categories[tab.Category.Id] = tab.Category
        addon.Tabs[name] = tab
    end
    addon.SpecialCategories:Load()
    c.loadAddonFile("Tests/SpecialCategories.lua")
    local special = addon.Tests.SpecialCategories

    local resets = { WatchList = addon.ResetWatchListCategories, Excluded = addon.ResetExcludedCategories, TrackingAchievements = addon.ResetTrackingAchievementsCategories }
    local loaders = {
        WatchList = function() addon.SpecialCategories.LoadWatchedAchievements() end,
        Excluded = addon.SpecialCategories.LoadExcludedAchievements,
        TrackingAchievements = addon.SpecialCategories.LoadTrackingAchievements,
    }
    local headless = {}
    function headless.Setup() return true end
    function headless.Teardown() end
    function headless.Rebuild(kind)
        resets[kind]()
        loaders[kind]()
    end
    function headless.SetSubCategories(kind, on) -- "WatchList" is categories.watchList.showSubCategories
        addon.Settings.Set("categories." .. kind:sub(1, 1):lower() .. kind:sub(2) .. ".showSubCategories", on)
        headless.Rebuild(kind)
    end
    function headless.SetExcludedShown(on) -- Options/Layout.lua's ShowExcludedCategory
        addon.Settings.Set("categories.excluded.show", on)
        addon.ResetExcludedCategories()
        if on then addon.SpecialCategories.LoadExcludedAchievements() end
    end
    -- Time Limited's calendar stories: Blizzard's calendar with Data/EventData.lua run again for each, and a fake achievement
    -- of the calendar's holiday. Its obtainable state follows Data/TemporaryObtainable.lua's rule for a holiday (no cached
    -- occurrence reads as Past, docs/obtainability.md) in place of the real file, which needs the whole data load
    headless.Calendar = ModelCalendar(env, addon, function() c.loadAddonFile("Data/EventData.lua") end)
    local holidays = {}
    addon.Data.TemporaryObtainable = { GetObtainableState = function(_, achievement)
        local holidayId = holidays[achievement]
        if holidayId then
            return addon.EventData.GetNextEventOccurance(holidayId) and "Current" or "Past"
        end
    end }
    function headless.AddHolidayAchievement(id, holidayId)
        local achievement = addon.Objects.Achievement:New(id)
        holidays[achievement] = holidayId
        addon.Data.Achievements[id] = achievement
        table.insert(addon.Data.AchievementIds, id)
        return achievement
    end
    function headless.RemoveHolidayAchievement(achievement)
        for _, category in ipairs(addon.SpecialCategories.TimeLimited) do
            category:RemoveAchievement(achievement)
        end
        holidays[achievement] = nil
        addon.Data.Achievements[achievement.Id] = nil
        for i = #addon.Data.AchievementIds, 1, -1 do
            if addon.Data.AchievementIds[i] == achievement.Id then table.remove(addon.Data.AchievementIds, i) end
        end
    end
    local results = special.Run(headless)
    -- The login load's moments (special.LoadScenarios): each scenario on a whole-addon boot of its own, which stops where
    -- the login load would start (the load state not triggered, no special categories), with this file loaded into it.
    -- The frames the setters update are no-ops; the saved variables are the empty ones of a new character
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    for _, scenario in ipairs(special.LoadScenarios) do
        local ctx = optionsEnv.New(root, c.client)
        local bootEnv, bootAddon = ctx.env, ctx.addon
        if #ctx.Errors > 0 then
            results[#results + 1] = { Name = scenario.Name, Status = "FAIL", TargetMet = false, Line = ("special/%s: FAIL boot error: %s"):format(scenario.Name, tostring(ctx.Errors[1])) }
        else
            rawset(bootEnv, "KrowiAF_Achievements", rawget(bootEnv, "KrowiAF_Achievements") or { Watched = {} })
            rawset(bootEnv, "KrowiAF_SavedData", rawget(bootEnv, "KrowiAF_SavedData") or {})
            rawset(bootEnv, "KrowiAF_CategoriesFrame", { Update = noop })
            rawset(bootEnv, "KrowiAF_AchievementsFrame", { ForceUpdate = noop, ScrollBox = { GetScrollPercentage = function() return 0 end, SetScrollPercentage = noop } })
            bootAddon.TrackingAchievements = bootAddon.TrackingAchievements or {}
            bootAddon.Tests = bootAddon.Tests or { Suites = {}, Ready = {}, Async = {} }
            -- Blizzard_AchievementUI loaded once the scenario opens the window (a profile action refreshes the trees only then)
            local windowLoaded = false
            local isLoaded = bootEnv.C_AddOns.IsAddOnLoaded
            rawset(bootEnv.C_AddOns, "IsAddOnLoaded", function(name)
                if name == "Blizzard_AchievementUI" then return windowLoaded end
                return isLoaded(name)
            end)
            bootEnv.IsAddOnLoaded = bootEnv.C_AddOns.IsAddOnLoaded
            local chunk = assert(loadstring(readFile(root .. "/Tests/SpecialCategories.lua"), "@Tests/SpecialCategories.lua"))
            setfenv(chunk, bootEnv)
            chunk("Krowi_AchievementFilter", bootAddon)
            results[#results + 1] = bootAddon.Tests.SpecialCategories.RunLoadScenario(scenario, { OpenWindow = function() windowLoaded = true end, NoFrames = function()
                for _, name in ipairs({ "KrowiAF_CategoriesFrame", "KrowiAF_AchievementsFrame", "KrowiAF_SummaryFrame" }) do rawset(bootEnv, name, false) end
            end })
        end
    end
    return results, "Tests/SpecialCategories.lua", {}
end

-- Krowi_Tooltip as the tooltip sections and the browsing-history arrows use it: lines, owner, and the
-- Krowi_TooltipTextLeft/Right<n> font strings a section may copy. Returns the tooltip and a function giving its left texts.
local function ModelKrowiTooltip(env)
    local lines, owner, shown = {}, nil, false
    local function FontString(text, r, g, b)
        return { GetText = function() return text end, GetTextColor = function() return r or 1, g or 1, b or 1 end }
    end
    local function AddRow(left, right, lr, lg, lb, rr, rg, rb)
        lines[#lines + 1] = left
        rawset(env, "Krowi_TooltipTextLeft" .. #lines, FontString(left, lr, lg, lb))
        rawset(env, "Krowi_TooltipTextRight" .. #lines, FontString(right, rr, rg, rb))
    end
    local krowiTooltip = {}
    function krowiTooltip:SetOwner(frame) owner = frame; lines = {} end -- like GameTooltip:SetOwner, it clears the lines
    function krowiTooltip:GetOwner() return owner end
    function krowiTooltip:SetText(text, r, g, b) lines = {}; AddRow(text, nil, r, g, b) end -- GameTooltip:SetText replaces every line
    function krowiTooltip:AddLine(text, r, g, b) AddRow(text, nil, r, g, b) end
    function krowiTooltip:AddDoubleLine(left, right, lr, lg, lb, rr, rg, rb) AddRow(left, right, lr, lg, lb, rr, rg, rb) end
    function krowiTooltip:NumLines() return #lines end
    function krowiTooltip:Show() shown = true end
    function krowiTooltip:Hide() shown = false end
    function krowiTooltip:IsShown() return shown end
    rawset(env, "Krowi_Tooltip", krowiTooltip)
    return krowiTooltip, function() return lines end
end

-- The real Gui.lua load (gui:LoadWithBlizzard_AchievementUI with its sub-frame hook), tab factory and tab mixin, search
-- box, browsing-history buttons, objectives loader and Gui/BlizzardOverrides.lua's replaced functions and hooks, against a
-- model of Blizzard_AchievementUI's tab switching and PanelTemplates_SetTab (sources in Tests/Navigation.lua). Only the loaders that build frames this suite never looks at are faked; the tabs are
-- selected through the real gui:ToggleAchievementFrame, the path the key bindings and /kaftest use. The history
-- scenarios build the back arrow's tooltip through the real mixin into the Krowi_Tooltip model, on one category and a
-- game that knows no achievement.
suites.navigation = function(c)
    local env, addon, isRetail = c.env, c.addon, c.isRetail
    c.frames.lenient, c.frames.createShown = true, true
    local noop = function() end
    env.PlaySound = noop
    env.CreateFromMixins = function(...)
        local mixed = {}
        for n = 1, select("#", ...) do
            for k, v in pairs((select(n, ...))) do mixed[k] = v end
        end
        return mixed
    end
    rawset(env, "GUILD_ACHIEVEMENTS_TITLE", "Guild Achievements")
    rawset(env, "ACHIEVEMENT_TITLE", "Achievements")

    -- --- Blizzard_AchievementUI model -------------------------------------------------------
    local function NewBlizzardFrame(name, parent) return env.CreateFrame("Frame", name, parent) end
    local achievementFrame = NewBlizzardFrame("AchievementFrame", env.UIParent)
    achievementFrame:Hide() -- hidden="true" until the addon's toggle shows it
    achievementFrame:SetSize(768, 500)
    achievementFrame.numTabs = 3
    achievementFrame.Header = NewBlizzardFrame(nil, achievementFrame)
    achievementFrame.Header.Title = NewBlizzardFrame(nil, achievementFrame.Header)
    achievementFrame.Header.Title:SetText(env.ACHIEVEMENT_TITLE)
    -- Blizzard's categories frame keeps its own width; its edges are fixed numbers of the model (the layout scenarios
    -- measure against KAF's list, anchored on it, so only the differences count)
    local blizzardCategories = NewBlizzardFrame("AchievementFrameCategories", achievementFrame)
    rawset(blizzardCategories, "_modelLeft", 21)
    rawset(blizzardCategories, "_modelRight", 196)
    if isRetail then -- 12.1: the HeaderDetails strip with Back and the Filters frame
        local details = NewBlizzardFrame(nil, achievementFrame)
        achievementFrame.HeaderDetails = details
        details:SetPoint("TOPLEFT", blizzardCategories, "TOPRIGHT", 23, 0) -- Mainline Blizzard_AchievementUI.xml, HeaderDetails
        details:SetPoint("BOTTOMRIGHT", achievementFrame, "TOPRIGHT", -23, -57)
        details.Back = env.CreateFrame("Button", nil, details)
        details.Filters = NewBlizzardFrame(nil, details)
        details.Filters.FilterDropdown = NewBlizzardFrame(nil, details.Filters)
        details.Filters.SearchBox = env.CreateFrame("EditBox", nil, details.Filters)
    else -- the old header: points border, the inset the search box sits in, the global filter dropdown
        achievementFrame.Header.PointBorder = NewBlizzardFrame(nil, achievementFrame.Header)
        achievementFrame.Header.RightDDLInset = NewBlizzardFrame(nil, achievementFrame.Header)
        NewBlizzardFrame("AchievementFrameFilterDropDown", achievementFrame)
    end
    for _, name in ipairs({ "AchievementFrameWaterMark", "AchievementFrameMetalBorderLeft", "AchievementFrameMetalBorderRight" }) do
        NewBlizzardFrame(name, achievementFrame)
    end
    local pages = {}
    for _, name in ipairs({ "AchievementFrameSummary", "AchievementFrameAchievements", "AchievementFrameStats", "AchievementFrameComparison" }) do
        pages[#pages + 1] = NewBlizzardFrame(name, achievementFrame)
        if name ~= "AchievementFrameAchievements" then pages[#pages]:Hide() end
    end
    for tabIndex = 1, 3 do env.CreateFrame("Button", "AchievementFrameTab" .. tabIndex, achievementFrame) end

    env.AchievementFrame_ShowSubFrame = function(...)
        for _, page in ipairs(pages) do
            local show = false
            for n = 1, select("#", ...) do
                if page == select(n, ...) then show = true break end
            end
            page:SetShown(show)
        end
    end
    local guildView = false -- Retail: achievementFunctions == GUILD_ACHIEVEMENT_FUNCTIONS; Classic: IN_GUILD_VIEW
    -- SharedUIPanelTemplates.lua (Mainline :308, Classic :313): every tabbed window's tab switch; the tab buttons it then
    -- updates are not modelled. The addon hooks it on Mists (Gui/BlizzardOverrides.lua) and on Titan (the tab factory)
    env.PanelTemplates_SetTab = function(frame, id) frame.selectedTab = id end
    if isRetail then
        env.AchievementFrame_UpdateTabs = noop -- the tab text offsets; the addon hooks it
    else -- Cata :113: PanelTemplates_Tab_OnClick(_G["AchievementFrameTab"..clickedTab], AchievementFrame), which sets the tab
        env.AchievementFrame_UpdateTabs = function(clickedTab) env.PanelTemplates_SetTab(achievementFrame, clickedTab) end
    end
    if isRetail then
        env.AchievementFrame_RefreshView = function()
            achievementFrame.Header.Title:SetText(guildView and env.GUILD_ACHIEVEMENTS_TITLE or env.ACHIEVEMENT_TITLE)
        end
        env.AchievementFrameBaseTab_OnClick = function(tabIndex)
            env.AchievementFrame_UpdateTabs(tabIndex)
            guildView = tabIndex == 2
            if tabIndex == 3 then
                env.AchievementFrame_ShowSubFrame(env.AchievementFrameStats)
            else -- InitAchievementPage, a category selected rather than the summary
                env.AchievementFrame_ShowSubFrame(env.AchievementFrameAchievements)
                env.AchievementFrame_RefreshView()
            end
            -- AchievementFrame_RefreshBackButton(tabIndex ~= StatisticsCategoryIndex)
            achievementFrame.HeaderDetails.Back:SetShown(tabIndex ~= 3)
        end
    else -- Cata/Blizzard_AchievementUI.lua (Mists): no AchievementFrame_RefreshView; AchievementFrame_ToggleView flips
        -- IN_GUILD_VIEW and the header (:126), tab 1 and 2 toggle into their own look, Statistics leaves it as it is (:166)
        env.AchievementFrame_ToggleView = function()
            guildView = not guildView
            achievementFrame.Header.Title:SetText(guildView and env.GUILD_ACHIEVEMENTS_TITLE or env.ACHIEVEMENT_TITLE)
        end
        env.AchievementFrameBaseTab_OnClick = function(tabIndex)
            env.AchievementFrame_UpdateTabs(tabIndex)
            if (tabIndex == 1 and guildView) or (tabIndex == 2 and not guildView) then
                env.AchievementFrame_ToggleView()
            end
            env.AchievementFrame_ShowSubFrame(tabIndex == 3 and env.AchievementFrameStats or env.AchievementFrameAchievements)
        end
    end
    env.AchievementFrameTab_OnClick = env.AchievementFrameBaseTab_OnClick
    env.PanelTemplates_SetNumTabs = function(frame, numTabs) frame.numTabs = numTabs end
    env.AchievementFrame_SetTabs = noop
    env.AchievementFrame_HideSearchPreview = noop

    -- XML templates of the code under test: mixin, scripts, start state and the children the mixins touch
    c.frames.templates.KrowiAF_AchievementFrameTab_Template = function(frame)
        for k, v in pairs(env.KrowiAF_AchievementFrameTabMixin) do rawset(frame, k, v) end
        rawset(frame, isRetail and "Text" or "text", NewBlizzardFrame(nil, frame)) -- AchievementFrameTabButtonTemplate's label
    end
    c.frames.templates.KrowiAF_SearchBoxFrame_Template = function(frame)
        for k, v in pairs(env.KrowiAF_SearchBoxFrameMixin) do rawset(frame, k, v) end
        frame:SetScript("OnShow", frame.OnShow)
        frame:SetScript("OnHide", frame.OnHide)
        frame.shown = false -- hidden="true"
        for _, key in ipairs({ "OptionsMenuButton", "PreviewContainer", "ResultsFrame" }) do -- built by its OnLoad, which is not run
            rawset(frame, key, env.CreateFrame("Frame", nil, frame))
        end
    end

    -- --- The addon ---------------------------------------------------------------------------
    local profile = { TrackAchievementBrowserHistory = true, ResetViewOnOpen = false, ToggleWindow = true,
        Window = { AchievementFrameHeightOffset = 0, CategoriesFrameWidthOffset = 0, AchievementsFrameWidthOffset = 0 } }
    addon.Options = { db = { profile = profile } }
    addon.BrowsingHistory = {} -- the feature's registration (BrowsingHistory.lua)
    -- The addon's five tabs, as the game has them: the tab factory's hook guard depended on how many it makes
    -- (docs/work/2026-11-13-tab-hooks-once)
    addon.Tabs, addon.TabsOrder = {}, { "Achievements", "Expansions", "Events", "PvP", "Specials" }
    for _, name in ipairs(addon.TabsOrder) do
        addon.Tabs[name] = { Name = name, Text = name, Categories = { {} }, Filters = {} }
    end
    -- Blizzard's meta row height (Mainline :1098 sets 28, Classic/Blizzard_AchievementUI_Shared.lua:348 sets 14), kept out
    -- of the environment's own keys so that every write of it is seen: written = the addon set it, which taints it in game
    local metaRow = { Key = "ACHIEVEMENTBUTTON_METAROWHEIGHT", Value = isRetail and 28 or 14, Written = false }
    do
        local mt = getmetatable(env)
        local index, newindex = mt.__index, mt.__newindex
        mt.__index = function(t, k)
            if k == metaRow.Key then return metaRow.Value end
            return index(t, k)
        end
        mt.__newindex = function(t, k, v)
            if k == metaRow.Key then
                metaRow.Value, metaRow.Written = v, true
                return
            end
            if newindex then return newindex(t, k, v) end
            rawset(t, k, v)
        end
    end
    for _, rel in ipairs({ "Globals.lua", "Data/Counts.lua", "Api/API.lua", "Slots.lua", "Gui/Gui.lua", "Gui/Windows.lua",
        "Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua",
        "Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua",
        "Gui/AchievementSearch.lua", "Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua", "Gui/WindowFrames/Search/Search.lua",
        "Features/BrowsingHistory/Records.lua", "Features/BrowsingHistory/Buttons.lua", "Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua",
        "Gui/BlizzardOverrides.lua" }) do
        c.loadAddonFile(rel)
    end
    local gui = addon.Gui
    local function FakeSubFrame(name, part)
        local frame = env.CreateFrame("Frame", name, achievementFrame)
        addon.Windows.Today:AddPart(part, frame)
        table.insert(gui.SubFrames, frame)
        return frame
    end
    for _, key in ipairs({ "AchievementFrameHeader", "EventReminderSideButtonSystem" }) do
        gui[key] = { Load = noop }
    end
    local rowLoads = 0
    gui.HeaderButtons = { Load = function() rowLoads = rowLoads + 1 end }
    gui.CategoriesFrame = { Load = function() -- CategoriesFrame.lua's anchors and CategoriesFrameMixin:SetRightPoint
        local frame = FakeSubFrame("KrowiAF_CategoriesFrame", "CategoriesFrame")
        frame:SetPoint("TOPLEFT", blizzardCategories, "TOPLEFT", 0, 0)
        frame.SetRightPoint = function(self)
            self:SetPoint("RIGHT", blizzardCategories, "RIGHT", addon.Settings.Get("window.categoriesFrameWidthOffset"), 0)
        end
    end }
    gui.AchievementsFrame = { Load = function() FakeSubFrame("KrowiAF_AchievementsFrame", "AchievementsFrame").Update = noop end }
    gui.SummaryFrame = { Load = function() FakeSubFrame("KrowiAF_SummaryFrame", "SummaryFrame") end }
    gui.FilterButton = { Load = function() FakeSubFrame("KrowiAF_AchievementFrameFilterButton", "FilterButton") end }
    gui.SetFrameToLastPosition, gui.RegisterFrameForClosing = noop, noop -- Gui/MovableFrames.lua, Gui/FramesForClosing.lua
    addon.Slots.TabFrames.Add({ Order = 10, Make = addon.BrowsingHistory.LoadButtons }) -- from the feature's Start
    addon.BrowsingHistory.FollowSwitch()
    gui:LoadWithBlizzard_AchievementUI()
    assert(rowLoads == 1, "the achievement window did not make its row of header buttons once: " .. rowLoads)
    -- Then, as Krowi_AchievementFilter.lua's LoadBlizzard_AchievementUI does, the replaced functions and the hooks; the
    -- hooks the model has no function for are only recorded (env.hooksecurefunc); the filter dropdown they hook is
    -- Gui.lua's alias of the client's own
    -- the saved tab list Api/TabDataApi.lua starts at load (:167), which the replaced AchievementFrame_SetTabs walks
    rawset(env, "KrowiAF_SavedData", { Tabs = {}, TabKeys = {} })
    addon.OverwriteFunctions()
    addon.HookFunctions()

    c.loadAddonFile("Tests/Navigation.lua")
    local navigation = addon.Tests.Navigation
    local headless = {}
    function headless.IsRetail() return isRetail end
    function headless.Setup() return true end
    function headless.Teardown() end
    function headless.Reset() achievementFrame:Hide() end
    function headless.SelectTab(tabKey)
        local addonName, tabName = unpack(navigation.Tabs[tabKey])
        if not (gui.Tabs[addonName] and gui.Tabs[addonName][tabName]) then return false, "no such tab on this client" end
        gui:ToggleAchievementFrame(addonName, tabName, nil, true)
        return true
    end
    function headless.ToggleOption() -- as the feature's switch in the options does
        for _, on in ipairs({ false, true }) do addon.Settings.Set("window.trackBrowsingHistory", on) end
    end
    function headless.GetCategoriesWidthOffset() return addon.Settings.Get("window.categoriesFrameWidthOffset") end
    function headless.SetCategoriesWidthOffset(value) -- what Options/Layout.lua's listener on the setting does
        addon.Settings.Set("window.categoriesFrameWidthOffset", value)
        if gui.SelectedTab then gui:SetAchievementFrameWidth() end
    end
    -- The horizontal place of a frame's LEFT or RIGHT edge, through its points as the game resolves them: the newest point
    -- on that side, else the other side and the width, else the model's fixed edges
    local horizontal = { LEFT = "LEFT", TOPLEFT = "LEFT", BOTTOMLEFT = "LEFT", RIGHT = "RIGHT", TOPRIGHT = "RIGHT", BOTTOMRIGHT = "RIGHT" }
    local function EdgeX(frame, side)
        local fixed = rawget(frame, side == "LEFT" and "_modelLeft" or "_modelRight")
        if fixed then return fixed end
        local points = rawget(frame, "_points") or {}
        for index = #points, 1, -1 do
            local point, relativeTo, relativePoint, x = unpack(points[index])
            if type(relativeTo) == "table" and horizontal[point] == side then
                local base = EdgeX(relativeTo, horizontal[relativePoint or point] or side)
                return base and base + (type(x) == "number" and x or 0)
            end
        end
        local width = frame:GetWidth()
        if width > 0 then
            local other = EdgeX(frame, side == "LEFT" and "RIGHT" or "LEFT")
            return other and (side == "LEFT" and other - width or other + width)
        end
    end
    function headless.ArrowGap()
        local left = EdgeX(env.KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, "LEFT")
        local right = EdgeX(env.KrowiAF_CategoriesFrame, "RIGHT")
        if not left or not right then return nil, "the model cannot place the back arrow or the categories list" end
        return left - right
    end
    function headless.ArrowsInHeader()
        local _, relativeTo = env.KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton:GetPoint(1)
        return relativeTo ~= nil and relativeTo == achievementFrame.Header.PointBorder
    end
    function headless.MetaRowHeight() return metaRow.Value, not metaRow.Written end
    function headless.SetTabOnOtherFrame()
        local otherFrame = env.CreateFrame("Frame")
        otherFrame.numTabs = 0
        env.PanelTemplates_SetTab(otherFrame, 1)
    end
    -- The factory's Titan hook (IsWrathClassic) on this model: a second copy of the factory, loaded with the Wrath flag
    -- set, installs its hooks with its first tab, which the window is then put on as a click on it leaves it. The copy's
    -- hook on PanelTemplates_SetTab stays, so the scenario runs last (Tests/Navigation.lua, WindowScenarios)
    function headless.TitanTabSwitch()
        local util, factory = addon.Util, gui.AchievementFrameTabButtonFactory
        local wasWrath = util.IsWrathClassic
        util.IsWrathClassic = true
        for tabIndex = 1, 2 do -- the Titan path offsets Blizzard's tab labels, Classic's lower-case text field
            local tab = env["AchievementFrameTab" .. tabIndex]
            if not rawget(tab, "text") then rawset(tab, "text", NewBlizzardFrame(nil, tab)) end
        end
        local ok, result = pcall(function()
            c.loadAddonFile("Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua")
            local titanFactory = gui.AchievementFrameTabButtonFactory
            gui.AchievementFrameTabButtonFactory = factory
            local tab = titanFactory:GetNew(addon.TabsOrder[1], "Titan", {}, { {} })
            if not rawget(tab, "Text") then rawset(tab, "Text", NewBlizzardFrame(nil, tab)) end -- the label the factory offsets
            titanFactory:AchievementFrame_UpdateTabs(tab:GetID())
            local selected = gui.SelectedTab
            headless.SetTabOnOtherFrame()
            return selected ~= nil and gui.SelectedTab == selected and "kept" or "cleared"
        end)
        gui.AchievementFrameTabButtonFactory = factory
        util.IsWrathClassic = wasWrath
        if not ok then error(result, 0) end
        return result
    end
    function headless.IsVisible(key)
        if key == "Back" then return achievementFrame.HeaderDetails ~= nil and achievementFrame.HeaderDetails.Back:IsVisible() end
        return env.KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton:IsVisible() or env.KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton:IsVisible()
    end
    local _, tooltipLines = ModelKrowiTooltip(env)
    env.GameTooltip_AddBlankLineToTooltip = function(tooltip) tooltip:AddLine(" ") end
    env.GetAchievementInfo = function() end -- the model's game knows no achievement
    addon.Util.Colors = addon.Util.Colors or { LightGreenRGB = { R = 0.5, G = 1, B = 0.5 }, LightGreyRGB = { R = 0.7, G = 0.7, B = 0.7 } }
    local historyCategoryId, unknownId = 9001, 999998
    local observations = {}
    addon.Data.Achievements = addon.Data.Achievements or {}
    addon.Data.Categories = addon.Data.Categories or {}
    addon.Data.Categories[historyCategoryId] = { Id = historyCategoryId, Name = "Achievements", GetTree = function(self) return { self } end }
    function headless.HistoryTooltipLine() -- gameEnv.HistoryTooltipLine on the model, with a fake id and category
        observations[#observations + 1] = "history-tooltip-unknown-achievement lists " .. unknownId .. ", a fake id the model's game does not know"
        local history = addon.BrowsingHistory.Of(addon.Windows.Today)
        local records, index = history:GetAllRecords(), history:GetCurrentIndex()
        records[#records + 1] = { CategoryId = historyCategoryId, AchievementId = unknownId }
        history.Index = #records
        local built, problem = pcall(env.KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButtonMixin.OnEnter, env.KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton)
        local lines = tooltipLines()
        table.remove(records)
        history.Index = index
        if not built then
            observations[#observations + 1] = "history-tooltip-unknown-achievement " .. navigation.DescribeError(problem)
            return false, problem
        end
        return true, lines[#lines], unknownId
    end
    return navigation.Run(headless), "Tests/Navigation.lua", observations
end

-- The real Krowi_WorldMapButtons library, button mixin and Features/WorldMapButton/Button.lua against a model of the
-- Mists Classic world map (sources in Tests/WorldMap.lua); the suite's own environment then drives the model through
-- the same globals it uses in game. Levels follow the in-game probe of 2026-10-02: map 1, ScrollContainer 2, canvas 3.
suites.worldmap = function(c)
    local env, addon = c.env, c.addon
    c.loadAddonFile("Tests/WorldMap.lua")
    local worldMap = addon.Tests.WorldMap
    local observations = {}
    if c.isRetail then
        -- The game rule WorldMapMixin:OnShow reads (Blizzard_WorldMap.lua:349-352, live): on this model's realm no rule
        -- gives the map a strata, which the game answers as UNKNOWN (GameRulesDocumentation.lua: the return is never nil).
        -- The enum's value is the model's own.
        rawset(env, "Enum", { GameRule = { WorldMapFrameStrata = 1 } })
        rawset(env, "C_GameRules", { GetGameRuleAsFrameStrata = function(rule)
            assert(rule == env.Enum.GameRule.WorldMapFrameStrata, "GetGameRuleAsFrameStrata(): not the world map's rule")
            return "UNKNOWN"
        end })
        return worldMap.Run(worldMap.GameEnv, observations), "Tests/WorldMap.lua", observations
    end
    c.frames.lenient = true -- the library reads WorldMapFrame.overlayFrames, which Mists does have but the model leaves nil

    -- hooksecurefunc on a table method, as the library (OnMapChanged) and the button (SetFrameStrata) use it: the hook
    -- runs after the original with its arguments; kept to this suite so the others keep their model
    local hookGlobal = env.hooksecurefunc
    env.hooksecurefunc = function(target, name, hook)
        if type(target) ~= "table" then return hookGlobal(target, name) end
        local original = target[name]
        assert(type(original) == "function", "hooksecurefunc(): " .. tostring(name) .. " is not a function")
        rawset(target, name, function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end)
    end
    local libraries = {}
    rawset(env, "LibStub", setmetatable({ NewLibrary = function(_, major)
        libraries[major] = {}
        return libraries[major]
    end }, { __call = function(_, major) return libraries[major] end }))
    local cvars = { miniWorldMap = "1" }
    env.GetCVar = function(name) return cvars[name] end
    env.GetCVarBool = function(name) return cvars[name] == "1" end
    env.SetCVar = function(name, value) cvars[name] = tostring(value) end
    env.C_AddOns = { IsAddOnLoaded = function() return false end }

    -- --- Blizzard_WorldMap model (Cata/Blizzard_WorldMap.lua and Wrath/QuestLogOwnerMixin.lua, classic branch) ---------
    local map = env.CreateFrame("Frame", "WorldMapFrame", env.UIParent)
    map:SetFrameStrata("MEDIUM") -- MapCanvasFrameTemplate
    map:SetFrameLevel(1)
    map.ScrollContainer = env.CreateFrame("ScrollFrame", nil, map)
    map.ScrollContainer:SetFrameLevel(2)
    map.ScrollContainer.Child = env.CreateFrame("Frame", nil, map.ScrollContainer)
    map.ScrollContainer.Child:SetFrameLevel(3)
    function map:GetCanvasContainer() return self.ScrollContainer end
    function map:OnMapChanged() end -- the library hooks it; opening the map in the model sets no map
    function map:IsMaximized() return rawget(self, "isMaximized") end
    function map:SynchronizeDisplayState() self:SetFrameStrata(self:IsMaximized() and "FULLSCREEN" or "MEDIUM") end
    function map:Maximize()
        self.isMaximized = true
        self:SynchronizeDisplayState()
    end
    function map:Minimize()
        self.isMaximized = false
        self:SynchronizeDisplayState()
    end
    function map:SetDisplayState(maximized) -- only a size change calls Maximize or Minimize
        env.ShowUIPanel(self)
        if maximized and not self:IsMaximized() then
            self:Maximize()
        elseif not maximized and self:IsMaximized() then
            self:Minimize()
        end
    end
    function map:HandleUserActionMaximizeSelf()
        env.SetCVar("miniWorldMap", 0)
        self:SetDisplayState(true)
    end
    function map:HandleUserActionMinimizeSelf()
        env.SetCVar("miniWorldMap", 1)
        self:SetDisplayState(false)
    end
    function map:HandleUserActionToggleSelf()
        if self:IsShown() then
            env.HideUIPanel(self) -- closing a maximized map that should be small reopens it small; the suite never does that
        else
            self:SetDisplayState(not env.GetCVarBool("miniWorldMap"))
        end
    end
    map.MaximizeMinimizeFrame = {
        Maximize = function() map:HandleUserActionMaximizeSelf() end,
        Minimize = function() map:HandleUserActionMinimizeSelf() end,
    }
    map:SetScript("OnShow", function(self) -- WorldMapMixin:OnShow brings the size in line with the CVar
        local miniWorldMap = env.GetCVarBool("miniWorldMap")
        if miniWorldMap ~= self:IsMaximized() then
            if miniWorldMap then self.MaximizeMinimizeFrame.Minimize() else self.MaximizeMinimizeFrame.Maximize() end
        end
    end)
    env.ToggleWorldMap = function() map:HandleUserActionToggleSelf() end

    -- --- The addon ---------------------------------------------------------------------------
    c.frames.templates.KrowiAF_WorldMapButton_Template = function(frame)
        for k, v in pairs(env.KrowiAF_WorldMapButtonMixin) do rawset(frame, k, v) end
        frame:SetFrameStrata("HIGH")
    end
    addon.WorldMapButton = {} -- the feature's registration (WorldMapButton.lua)
    c.loadAddonFile("Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua")
    c.loadAddonFile("Features/WorldMapButton/ButtonMixin.lua")
    c.loadAddonFile("Features/WorldMapButton/Button.lua")
    addon.WorldMapButton.LoadButton() -- from the feature's Start
    return worldMap.Run(worldMap.GameEnv, observations), "Tests/WorldMap.lua", observations
end

-- A stand-in achievement's GetEarnedState (Objects/Achievement.lua): not earned or earned, not account-wide
local function NotEarned() return false, false end
local function Earned() return true, false end

-- A copy of AchievementTooltip:ShowTooltip (Gui/AchievementTooltip/AchievementTooltip.lua): every registered section that
-- wants the achievement adds its lines, then the features' (Slots.lua, TooltipSections)
local function ModelShowTooltip(addon, krowiTooltip)
    function addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement)
        krowiTooltip:SetOwner(anchor, "ANCHOR_BOTTOMRIGHT", 0, anchor:GetHeight())
        for _, section in next, self.Sections do
            if section:CheckAdd(achievement) then
                section:Add(achievement)
            end
        end
        addon.Slots.TooltipSections.AddLines(achievement, function() end)
        krowiTooltip:Show()
    end
end

-- A modelled transmog set's description: none for the four sets of Never Bothered, Anyway, as the live client answers
-- (Retail 12.1.7, 2026-12-24), an empty one from a million up, ids no client has, and the given one for every other set
local function ModelSetDescription(setId, description)
    if setId >= 3055 and setId <= 3058 then return nil end
    return setId >= 1000000 and "" or description
end

-- Starts the Transmog Sets feature (Features/TransmogSets/) on a client of the models: its real files that need no
-- options window, registered with a stand-in registry, and its Start, which adds its entries to the real Slots.lua, loaded
-- first; every set counts as usable
local function StartTransmogSets(client)
    local addon = client.addon
    client.loadAddonFile("Slots.lua")
    local definition
    addon.Features = { Register = function(def) definition = def end }
    for _, file in ipairs({ "TransmogSets", "Tooltip", "MenuEntry" }) do client.loadAddonFile("Features/TransmogSets/" .. file .. ".lua") end
    addon.TransmogSets.GetUsableSets = function(setIds) return setIds end
    addon.Features.Starting = definition.Name
    definition.Start()
    addon.Features.Starting = nil
end

-- A row of the achievement list with the real mixin: its frames and their methods take every call and give 0, and the
-- fields the mixin keeps on the row are nil until it sets them
local function StandInRow(env, fontHeight)
    local child = setmetatable({}, { __call = function() return 0 end })
    getmetatable(child).__index = function() return child end
    local kept = { Completed = true, Compact = true, Achievement = true }
    return setmetatable({ FontHeight = fontHeight }, { __index = function(_, key)
        if env.KrowiAF_AchievementButtonMixin[key] then return env.KrowiAF_AchievementButtonMixin[key] end
        if key:find("^%u") and not kept[key] then return child end
    end })
end

-- Whether an achievement counts as earned, on rows and in tooltips (tooltip.RunEarned), on both clients: the whole addon of
-- window-model.lua, so its real sections and its real row mixin, which draws on a stand-in that takes every call. The rows'
-- few reads of a frame give 0; only what the mixin keeps on the row itself is looked at
local function RunEarnedState(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local model = assert(loadfile(scriptDir .. "/window-model.lua"))()
    local results = {}
    local function Problem(text)
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "tooltip/load: FAIL " .. text }
    end
    local world = model.Boot(root, c.client, { Problem = Problem })
    local env, addon = world.env, world.addon
    local krowiTooltip, getLines = ModelKrowiTooltip(env)
    env.ACCOUNT_WIDE_ACHIEVEMENT, env.ACCOUNT_WIDE_ACHIEVEMENT_COMPLETED = "Account-wide", "Account-wide, completed"
    addon.Tests = { Suites = {}, Ready = {}, Async = {} }
    local chunk = assert(loadstring(readFile(root .. "/Tests/Tooltip.lua"), "@Tests/Tooltip.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)

    local env_ = {}
    function env_.Row() return StandInRow(env, 10) end
    local anchor = { GetHeight = function() return 0 end }
    function env_.ShowAchievement(achievement) addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement) end
    function env_.HideTooltip() krowiTooltip:Hide() end
    function env_.Lines() return getLines() end
    function env_.MostProgressText() return addon.L["Most progress"] end
    function env_.ProgressText() return addon.L["Objectives progress"] end
    local errorAt = #world.Ctx.Errors
    for _, result in ipairs(addon.Tests.Tooltip.RunEarned(env_)) do results[#results + 1] = result end
    for i = errorAt + 1, #world.Ctx.Errors do Problem(world.Ctx.Errors[i]) end
    return results
end

local function WithEarnedState(c, results)
    for _, result in ipairs(RunEarnedState(c)) do results[#results + 1] = result end
    return results
end

-- The real Gui/AchievementTooltip/Objectives.lua with Features/TransmogSets/Tooltip.lua in its slot, behind a copy of AchievementTooltip:ShowTooltip, against a model of
-- Krowi_Tooltip and the transmog and item APIs: one fake set of two items, both in the item cache, so the section runs
-- without yielding. Like 12.1.5 the environment has no global GetItemInfo, only C_Item.GetItemInfo. And the real
-- Gui/BlizzardOverrides.lua against a model of GameTooltip, the addon's progress-bar tooltip and Blizzard's category
-- tooltip (sources in Tests/Tooltip.lua).
-- Classic runs the suite's own reads (GameEnv.TransmogSetCount and CategoryTooltipGlobal) on the real data load of
-- client-env.lua, with the real Gui/BlizzardOverrides.lua over a model of Blizzard's category tooltip function
-- (Blizzard_AchievementUI_Shared.lua:227, classic branch) and of issecurevariable for it: secure while it is that
-- function, else tainted by the addon, as the game names it on Retail ("replaced by Krowi_AchievementFilter", 2026-11-08).
suites.tooltip = function(c)
    local observations = {}
    if not c.isRetail then
        local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
        local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
        local ctx = clientEnv.New(root, c.client)
        local failures = {}
        local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
        ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
        ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
        assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
        local env, addon = ctx.env, ctx.addon
        local blizzardTooltip = function() end -- what it draws is not looked at
        rawset(env, "AchievementFrameCategory_StatusBarTooltip", blizzardTooltip)
        rawset(env, "issecurevariable", function(name)
            local value = rawget(env, name)
            if name == "AchievementFrameCategory_StatusBarTooltip" and value ~= nil and value ~= blizzardTooltip then
                return false, "Krowi_AchievementFilter"
            end
            return true
        end)
        addon.Tests = { Suites = {}, Ready = {}, Async = {}, FirstDraw = {} }
        for _, rel in ipairs({ "Gui/BlizzardOverrides.lua", "Tests/Tooltip.lua" }) do
            local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
            setfenv(chunk, env)
            chunk("Krowi_AchievementFilter", addon)
        end
        addon.OverwriteFunctions() -- in game at Blizzard_AchievementUI's ADDON_LOADED
        local suite = addon.Tests.Tooltip
        local headless = { TransmogSetCount = suite.GameEnv.TransmogSetCount, CategoryTooltipGlobal = suite.GameEnv.CategoryTooltipGlobal }
        function headless.IsRetail() return false end
        return WithEarnedState(c, suite.Run(headless, observations)), "Tests/Tooltip.lua", observations
    end
    local env, addon = c.env, c.addon
    c.loadAddonFile("Tests/Tooltip.lua")
    local suite = addon.Tests.Tooltip
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    local krowiTooltip, getLines = ModelKrowiTooltip(env)

    -- --- Transmog and item APIs (C_TransmogSets, C_TransmogCollection, C_Item on 12.1.5) ---------------------------------
    local items = { [101] = "INVTYPE_HEAD", [102] = "INVTYPE_CHEST" } -- item id -> equip slot
    rawset(env, "C_TransmogSets", {
        GetSetInfo = function(setId) return { name = "Set " .. setId, description = ModelSetDescription(setId, "Normal") } end,
        GetSetPrimaryAppearances = function() return { { appearanceID = 1, collected = true }, { appearanceID = 2, collected = false } } end,
    })
    rawset(env, "C_TransmogCollection", {
        GetSourceInfo = function(sourceId) return { itemID = 100 + sourceId, invType = sourceId } end,
    })
    rawset(env, "C_Item", {
        GetItemInfo = function(itemId)
            local equipLoc = items[itemId]
            if not equipLoc then return nil end
            return "Item " .. itemId, nil, 4, 600, 80, "Armor", "Cloth", 1, equipLoc, 0, 0, 4, 1, 1, 11, nil, false
        end,
    })
    env.INVTYPE_HEAD, env.INVTYPE_CHEST = "Head", "Chest"

    -- --- Most progress: no characters saved, so the section writes its header and "No characters found" -------------
    rawset(env, "GetAchievementNumCriteria", function() return 0 end) -- what the in-game run of 2026-10-13 implies for 40469; its observation line shows the count
    rawset(env, "KrowiAF_SavedData", { CharacterList = {} })
    rawset(env, "KrowiAF_Achievements", { NotCompleted = {} })
    -- Libs/Krowi_Util/Colors.lua adds SetColorRed to string. A method call on a string resolves through the host's string
    -- table, not env's, so Setup puts the stub there for one scenario and Teardown takes it out, keeping later suites clean
    local hostSetColorRed

    -- --- The addon -------------------------------------------------------------------------------------------------
    addon.Gui = { AchievementTooltip = { Sections = {} } }
    addon.Options = { db = { profile = { Tooltip = { Achievements = {
        ObjectivesProgress = { Show = true, ShowWhenAchievementCompleted = true },
        MostProgress = { Characters = 1, AlwaysShowRealm = false },
    } } } } }
    addon.Util.Colors = setmetatable({}, { __index = function() return "%s" end })
    StartTransmogSets(c)
    c.loadAddonFile("Gui/AchievementTooltip/Objectives.lua") -- in the order of Gui/AchievementTooltip/Files.xml
    c.loadAddonFile("Gui/AchievementTooltip/MostProgress.lua")
    ModelShowTooltip(addon, krowiTooltip)

    -- --- Blizzard's category tooltip (issue #300): GameTooltip, the addon's progress-bar tooltip, and Blizzard's tooltip
    -- and leave handler of a category button, copied from Blizzard_AchievementUI.lua:777-783 and 618-621. The real
    -- Gui/BlizzardOverrides.lua decides which tooltip a category button's OnEnter reaches.
    local function ModelTooltip()
        local tooltip, owner, shown = {}, nil, false
        function tooltip:SetOwner(frame) owner = frame end
        function tooltip:GetOwner() return owner end
        function tooltip:IsOwned(frame) return owner ~= nil and owner == frame end
        function tooltip:SetMinimumWidth() end
        function tooltip:SetText() end
        function tooltip:Show() shown = true end
        function tooltip:Hide() shown = false end
        function tooltip:IsShown() return shown end
        return tooltip
    end
    local gameTooltip, progressTooltip = ModelTooltip(), ModelTooltip()
    rawset(env, "GameTooltip", gameTooltip)
    rawset(env, "GameTooltip_ShowStatusBar", function() end) -- the bar itself is not looked at
    rawset(env, "AchievementFrameCategory_StatusBarTooltip", function(self)
        gameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        gameTooltip:SetMinimumWidth(128, true)
        gameTooltip:SetText(self.name, 1, 1, 1, nil, true)
        env.GameTooltip_ShowStatusBar(gameTooltip, 0, self.numAchievements, self.numCompleted, self.numCompletedText)
        gameTooltip:Show()
    end)
    rawset(env, "AchievementCategoryTemplateButtonMixin", { OnLeave = function()
        gameTooltip:SetMinimumWidth(0, false)
        gameTooltip:Hide()
    end })
    addon.ProgressBarLib = { GameTooltipWithProgressBar = { Tooltip = progressTooltip,
        Show = function(_, ownerFrame) progressTooltip:SetOwner(ownerFrame) progressTooltip:Show() end,
        Hide = function() progressTooltip:Hide() end } }
    rawset(env, "ExecuteFrameScript", function(frame, kind, ...) frame:RunScript(kind, ...) end) -- the script, then its hooks
    c.loadAddonFile("Gui/BlizzardOverrides.lua")
    addon.OverwriteFunctions() -- in game at Blizzard_AchievementUI's ADDON_LOADED, before its category list first fills
    local categoryButton = env.CreateFrame("Button", nil, env.UIParent)
    categoryButton:Show()
    categoryButton:SetScript("OnLeave", suite.CategoryStandInOnLeave)
    categoryButton.name, categoryButton.numAchievements, categoryButton.numCompleted, categoryButton.numCompletedText = "Test category", 10, 4, "4/10"
    function headless.CategoryButton() return categoryButton end

    local anchor = env.CreateFrame("Frame", nil, env.UIParent)
    function headless.Setup()
        hostSetColorRed = string.SetColorRed
        string.SetColorRed = hostSetColorRed or function(text) return text end
        return true
    end
    function headless.CollectingText() return addon.L["Collecting data"] end
    function headless.ProgressText() return addon.L["Objectives progress"] end
    function headless.MostProgressText() return addon.L["Most progress"] end
    function headless.SetIds(scenario) return scenario.SetIds or { 1 } end
    function headless.Show(scenario)
        local achievement = { Id = scenario.Id, TransmogSetIds = headless.SetIds(scenario), GetEarnedState = NotEarned, GetObtainableState = function() return nil end }
        rawset(anchor, "Achievement", achievement)
        addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement)
        return true
    end
    function headless.Lines() return getLines() end
    function headless.Teardown() string.SetColorRed = hostSetColorRed end
    return WithEarnedState(c, suite.Run(headless, observations)), "Tests/Tooltip.lua", observations
end

-- Achievement guides (docs/work/2026-10-11-achievement-guides): the guide renderer, the waypoint actions and the tooltip
-- and right-click menu sections, each loaded once its file exists, against a model of what they read on a Death Knight
-- in Acherus on Retail. The model holds:
--   - the guides of DataAddons/Retail/07_Legion/GuideData.lua, loaded through the real builder, and 60962's two hidden
--     type-198 criteria, 486 Frost and Death and 487 Roster of Champions, with Tier VII locked, as on the step-0 Death Knight;
--   - the maps the user waypoint allows (Acherus yes, Dalaran no), the Alliance Paladin portal's POI and the names of the
--     three class hall areas the guides name;
--   - the client's creature cache: Archivist Zubashi (97485) and one more NPC known, one NPC whose name is a secret
--     value, one whose tooltip data is a secret table, no other; a scenario can teach it a name or turn one secret;
--   - no TomTom.
-- Until the feature exists no file loads, and every scenario gets "none". Classic runs the faction and waypoint scenarios
-- only, which read nothing from the game.
suites.guide = function(c)
    local env, addon = c.env, c.addon
    c.loadAddonFile("Tests/Guide.lua")
    local suite = addon.Tests.Guide
    local observations = {}
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.Text(key) return addon.L[key] end
    local factions = { Alliance = 1, Horde = 2 } -- KrowiAF.Enum.Faction, Api/AchievementDataApi.lua
    function headless.Faction(name) return factions[name] end
    env.KrowiAF = { Enum = { Faction = factions } }
    -- Libs/Krowi_Util/Strings.lua's ReplaceVars, line for line: "{name}" placeholders from a table, or every placeholder
    -- from one value; a nil value makes it read the string as its {str, vars} table form and fail, as in the game
    string.K_ReplaceVars = function(str, vars)
        if not vars then
            vars = str
            str = vars[1]
        end
        if type(vars) == "table" then
            return (string.gsub(str, "({([^}]+)})", function(whole, key) return vars[key] or whole end))
        end
        return (string.gsub(str, "({([^}]+)})", function() return vars end))
    end

    if c.isRetail then
        -- --- Garrison talents, hidden criteria, currency (values read in game in step 0 of the plan) --------------------
        env.Enum = {
            GarrisonType = { Type_7_0_Garrison = 3 },
            GarrisonTalentAvailability = { Available = 0, Unavailable = 1, UnavailableAnotherIsResearching = 2, UnavailableNotEnoughResources = 3,
                UnavailableNotEnoughGold = 4, UnavailableTierUnavailable = 5, UnavailablePlayerCondition = 6, UnavailableAlreadyHave = 7,
                UnavailableRequiresPrerequisiteTalent = 8 },
            SuperTrackingMapPinType = { AreaPOI = 0, QuestOffer = 1, TaxiNode = 2, DigSite = 3, HousingPlot = 4 },
        }
        local function Talent(id, name)
            return { id = id, name = name, treeID = 128, tier = 6, researched = false, isBeingResearched = false, talentAvailability = 5,
                researchDuration = 86400, researchCurrencyCosts = { { currencyType = 1220, currencyQuantity = 10000 } } }
        end
        local talents = { [486] = Talent(486, "Frost and Death"), [487] = Talent(487, "Roster of Champions") }
        -- The Death Knight tree 128 with Tier I researched, as on Krowi's Death Knight (screenshot, 2026-10-11)
        local tree = { talents = { { id = 1, tier = 0, researched = true }, { id = 2, tier = 0, researched = false } } }
        for tier = 1, 5 do table.insert(tree.talents, { id = 10 + tier, tier = tier, researched = false }) end
        table.insert(tree.talents, talents[486])
        table.insert(tree.talents, talents[487])
        env.C_Garrison = {
            GetTalentInfo = function(id) return talents[id] end,
            GetTalentTreeIDsByClassID = function(_, classId) return classId == 6 and { 128 } or {} end,
            GetTalentTreeInfo = function(treeId) return treeId == 128 and tree or nil end,
        }
        env.SecondsToTime = function(seconds) return seconds == 86400 and "1 Day" or (seconds .. " Sec") end
        env.UnitClass = function() return "Death Knight", "DEATHKNIGHT", 6 end
        env.UnitFactionGroup = function() return "Alliance", "Alliance" end
        -- 60962's criteria are hidden: only countHidden returns them, and one index past the last raises an error
        local hiddenCriteria = { [60962] = { 486, 487 } }
        env.GetAchievementNumCriteria = function() return 0 end
        env.GetAchievementInfo = function(id) return id, "Achievement " .. id, 5, false end -- not completed
        env.GetAchievementCriteriaInfo = function(id, index, countHidden)
            local assets = countHidden and hiddenCriteria[id]
            if not assets or not assets[index] then error("criteria not found", 2) end
            return "", 198, false, 0, 1, nil, 0, assets[index], "0/1", 0, false
        end
        env.C_CurrencyInfo = { GetCurrencyInfo = function(id) return id == 1220 and { name = "Order Resources" } or nil end }
        env.BreakUpLargeNumbers = function(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end

        -- --- Spells, maps, waypoints, POIs, TomTom ------------------------------------------------------------------------
        env.C_Spell = {
            GetSpellName = function(id) return ({ [50977] = "Death Gate" })[id] end,
            GetSpellTexture = function(id) return ({ [50977] = 135766 })[id] end, -- Death Gate's icon file
        }
        local mapNames = { [627] = "Dalaran", [647] = "Acherus: The Ebon Hold", [648] = "Acherus: The Ebon Hold" }
        local userWaypointMaps = { [647] = true, [648] = true } -- /kafwhere, step 0: Acherus allows the map pin, Dalaran refuses it
        -- AreaTable, build 12.1.5.70448 (docs/work/2026-10-21-legendary-research-guides); any other id has no name
        local areaNames = { [7679] = "Acherus: The Ebon Hold", [7846] = "The Dreamgrove", [7877] = "Trueshot Lodge", [8023] = "The Fel Hammer" }
        env.C_Map = {
            GetMapInfo = function(id) return mapNames[id] and { mapID = id, name = mapNames[id] } or nil end,
            GetAreaInfo = function(id) return areaNames[id] end,
            CanSetUserWaypointOnMap = function(id) return userWaypointMaps[id] == true end,
            SetUserWaypoint = function() end,
        }
        env.UiMapPoint = { CreateFromCoordinates = function(id, x, y) return { uiMapID = id, position = { x = x, y = y } } end }
        env.C_SuperTrack = { SetSuperTrackedUserWaypoint = function() end, SetSuperTrackedMapPin = function() end }
        local pois = { [5057] = { areaPoiID = 5057, name = "Sanctum of Light", description = "Portal to the Sanctum of Light, Home of the Silver Hand",
            position = { x = 0.327, y = 0.698 } } } -- a Death Knight would not see it in game; the model keeps one POI to read
        env.C_AreaPoiInfo = { GetAreaPOIInfo = function(mapId, id) CheckAreaPoiArgs(mapId, id) return mapId == 627 and pois[id] or nil end }
        env.C_AddOns = { IsAddOnLoaded = function() return false end }

        -- --- Creature names (docs/work/2026-10-14-guide-npc-names) -------------------------------------------------------
        -- C_TooltipInfo on a unit link answers from the client's creature cache, as Krowi's enUS client did on 2026-10-14:
        -- 97485 is cached, and so is 424246 for npc-name-kept; any other id is not (no lines) until a scenario teaches it
        -- (TeachNpcName below, 424245 for row-npc-name-arrives). One id answers with a name canaccessvalue rejects (a
        -- string, as a secret name is, so only that guard stops it), another with tooltip data canaccesstable rejects and
        -- that errors when indexed, as a secret table does. The ids the client is asked for can be logged. Taught and
        -- hidden names are not undone by Teardown, so each scenario that changes the cache uses an id of its own.
        local secretName, secretNpcId = "<secret name>", 424242
        local secretData = setmetatable({}, { __index = function() error("attempt to index a secret table", 2) end })
        local secretTableNpcId = 424243
        local creatureNames = { [97485] = "Archivist Zubashi", [secretNpcId] = secretName, [424246] = "Kept Name" }
        local queries
        env.C_TooltipInfo = { GetHyperlink = function(link)
            local id = tonumber(link:match("^unit:Creature%-0%-0%-0%-0%-(%d+)%-"))
            if queries and id then queries[#queries + 1] = id end
            if id == secretTableNpcId then return secretData end
            local name = creatureNames[id]
            return { lines = name and { { leftText = name } } or {} }
        end }
        env.canaccessvalue = function(value) return value ~= secretName end
        env.canaccesstable = function(t) return t ~= secretData end
        function headless.SecretNpcId(kind) return kind == "table" and secretTableNpcId or secretNpcId end
        -- The cache changing under the addon (docs/work/2026-10-14-guide-row-npc-name): the client learns a name, or a
        -- name it gave turns into a secret value
        function headless.TeachNpcName(npcId, name) creatureNames[npcId] = name end
        function headless.HideNpcName(npcId) creatureNames[npcId] = secretName end
        -- Starts logging the client's creature queries; the function it returns stops and gives the ids asked, sorted
        function headless.LogNpcQueries()
            queries = {}
            return function()
                local ids = queries
                queries = nil
                table.sort(ids)
                return ids
            end
        end
    else
        env.C_Map = { GetMapInfo = function() return nil end } -- Classic has none of the Legion maps the scenarios name
    end

    -- --- The addon -------------------------------------------------------------------------------------------------
    -- The real enUS strings, through the addon's own text table (Localization/Locale.lua), so the observed lines read
    -- as the game shows them
    env.KrowiAF.PluginsApi = { LoadPluginLocalization = function() end }
    c.loadAddonFile("Localization/Locale.lua")
    c.loadAddonFile("Localization/enUS.lua")
    c.frames.lenient = true -- the guide frames keep their pools in fields that start out nil, as the game allows
    addon.Gui = { AchievementTooltip = { Sections = {} },
        RegisterFrameForClosing = function() end } -- Gui/FramesForClosing.lua, which the escape suite covers
    addon.Options = { db = { profile = { Achievements = { Guide = { Tooltip = true, RightClickMenu = true, Icon = true, ExpandedRow = false,
        ActionStyle = 1, WaypointProvider = 1 } } } } } -- Options/Defaults.lua
    local loaded = {}
    -- Gui/SidePanels.lua first: the side panel chain the panel scenarios read. The feature's files that need no options
    -- window, registered with a stand-in registry; its Start adds its entries to the real slots below
    local definition
    addon.Features = { Register = function(def) definition = def end }
    local feature = "Features/AchievementGuides/"
    for _, rel in ipairs({ "Gui/SidePanels.lua", "Gui/Waypoint.lua", "Slots.lua", feature .. "AchievementGuides.lua", feature .. "Steps.lua",
        feature .. "Content.lua", feature .. "Panel.lua", feature .. "RowIcon.lua", feature .. "Tooltip.lua", feature .. "MenuEntry.lua" }) do
        local f = io.open(root .. "/" .. rel, "rb")
        if f then
            f:close()
            c.loadAddonFile(rel)
            loaded[#loaded + 1] = rel
        end
    end
    if #loaded == 0 then table.insert(observations, "none of the guide files exists yet") end
    addon.AchievementGuides.FollowSettings = function() end -- Options.lua, which the settings suite covers
    addon.Features.Starting = definition.Name
    definition.Start()
    addon.Features.Starting = nil
    local krowiTooltip, getLines = ModelKrowiTooltip(env)
    ModelShowTooltip(addon, krowiTooltip)

    -- The guides as the data registers them, so the login warm-up reads the same NPCs here as in game. Each builder entry
    -- is {id, steps}, which the data loader hands to KrowiAF.AddGuideData; the model takes the id and steps directly
    for _, rel in ipairs({ "Api/GuideDataApi.lua", "Api/GuideDataBuilder.lua", "DataAddons/Retail/07_Legion/GuideData.lua" }) do
        c.loadAddonFile(rel)
    end
    local achievements = { [11223] = { Id = 11223 } }
    for _, entry in ipairs(env.KrowiAF.GuideData.Legion) do
        achievements[entry[1]] = { Id = entry[1], Guide = entry[2] }
    end
    function headless.Achievement(id) return achievements[id] end
    function headless.Achievements() return achievements end
    local savedOptions
    function headless.SetOptions(options)
        savedOptions = {}
        for field, value in pairs(options or {}) do
            local key = "guides." .. field:sub(1, 1):lower() .. field:sub(2) -- "ExpandedRow" is guides.expandedRow
            savedOptions[key] = { Value = addon.Settings.Get(key) }
            addon.Settings.Set(key, value)
        end
    end
    local anchor = env.CreateFrame("Frame", nil, env.UIParent)
    local objectives = env.CreateFrame("Frame", nil, env.UIParent)
    objectives:SetSize(400, 20)
    local row = env.CreateFrame("Frame") -- no parent: the panel walks up to the row's window, and the model's UIParent is strict
    local otherRow, standIn = env.CreateFrame("Frame"), env.CreateFrame("Frame")
    function headless.Anchor() return row end
    function headless.OtherRow() return otherRow end
    function headless.StandIn() return standIn end
    function headless.Objectives() return objectives end
    function headless.TooltipLines(achievement)
        rawset(anchor, "Achievement", achievement)
        addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement)
        return getLines()
    end
    function headless.Teardown()
        for key, saved in pairs(savedOptions or {}) do addon.Settings.Set(key, saved.Value) end
        savedOptions = nil
    end
    return suite.Run(headless, observations), "Tests/Guide.lua", observations
end

-- The real Features/RightClickMenu/AchievementMenu.lua and Globals.lua against a model of addon.MenuBuilder that
-- keeps the one rule this suite is about: CreateButtonAndAdd disables an entry only when its fourth argument, isEnabled,
-- is false (Libs/Krowi_Menu/Krowi_MenuBuilder.lua, CreateSubmenuButton on Retail and on Classic). The model's game knows
-- 6 and the fake missing id; the model's data registers 6 and the fake placeholder; the fake unknown id is in neither
-- (sources in Tests/Menu.lua). Of the section files only Features/RightClickMenu/WowheadLink.lua is loaded, for the Wowhead
-- link's scenario, so a whole menu is its title, the Wowhead entry and the plugin entries, of which the model has none.
-- Features/ObtainabilityReport/Report.lua is loaded for the report scenario; its menu entry is not.
suites.menu = function(c)
    local env, addon = c.env, c.addon
    loadSelection(root, c.env, c.addon)
    c.loadAddonFile("Tests/Menu.lua")
    local suite = addon.Tests.Menu
    local observations = {}

    local ids = { missing = 999999, unknown = 999998, placeholder = 999997 }
    local known = { [6] = true, [ids.missing] = true }
    env.GetAchievementInfo = function(id)
        if known[id] then return id, "Achievement " .. id end
    end
    c.loadAddonFile("Globals.lua")

    local builder = {}
    function builder:New() return self end
    function builder:Close() end
    function builder:CreateTitle(menu, text)
        menu.Entries[#menu.Entries + 1] = { Text = text, IsTitle = true }
    end
    function builder:CreateButtonAndAdd(menu, text, func, isEnabled)
        local entry = { Text = text, Func = func, Enabled = isEnabled ~= false }
        menu.Entries[#menu.Entries + 1] = entry
        return entry
    end
    addon.MenuBuilder = builder
    addon.Gui = { RightClickMenu = {} }
    addon.Data = { Achievements = { [6] = { Id = 6 }, [ids.placeholder] = { Id = ids.placeholder, DoesNotExist = true } } }
    env.KrowiAF = { PluginsApi = { AddAchievementRightClickMenuItems = function() end } }
    c.loadAddonFile("Slots.lua") -- the features' menu entries the menu merges with its own sections; none started here
    c.loadAddonFile("Features/RightClickMenu/AchievementMenu.lua")
    c.loadAddonFile("Features/RightClickMenu/RowButton.lua") -- the row button's art the picture scenario reads
    -- The Wowhead section, the one section file loaded (its entry comes after the title, which the menu scenarios read):
    -- the right-click menu's enum of Wowhead tabs (Features/RightClickMenu/RightClickMenu.lua), the two settings at their
    -- defaults (Features/RightClickMenu/Options.lua), an English client, the Mists flag on the Classic model, and one
    -- Krowi_PopupDialog_2 for the section and the scenario, which swaps its ShowExternalLink
    addon.Gui.RightClickMenu.Enum = { WowheadTab = { None = 1, CriteriaOf = 2, Guides = 3, News = 4, Comments = 5, Screenshots = 6 } }
    local wowheadSettings = { ["rightClickMenu.wowheadLink.addLocale"] = true, ["rightClickMenu.wowheadLink.addRelatedTab"] = 1 }
    local settings = addon.Settings
    addon.Settings = setmetatable({ Get = function(key)
        if wowheadSettings[key] ~= nil then return wowheadSettings[key] end
        return settings.Get(key)
    end }, { __index = settings })
    rawset(env, "GetLocale", function() return "enUS" end)
    addon.Util.IsMistsClassic = not c.isRetail
    local popupDialog, libStub = { ShowExternalLink = function() end }, env.LibStub
    rawset(env, "LibStub", function(name, ...)
        if name == "Krowi_PopupDialog_2" then return popupDialog end
        return libStub(name, ...)
    end)
    c.loadAddonFile("Features/RightClickMenu/WowheadLink.lua")
    -- Report Obtainability's report functions (Features/ObtainabilityReport/Report.lua; docs/work/2026-12-12-obtainability-report),
    -- the one file of that feature loaded: the model's build, and a character and realm whose names the report must leave out
    rawset(env, "GetBuildInfo", function() return c.isRetail and "12.1.7" or "5.5.4", "70000" end)
    rawset(env, "UnitName", function() return "Krowitest" end)
    rawset(env, "GetRealmName", function() return "Testrealm" end)
    addon.Metadata = addon.Metadata or { Version = "0.0" }
    c.loadAddonFile("Features/ObtainabilityReport/Report.lua")
    local achievementMenu = addon.Gui.RightClickMenu.AchievementMenu
    achievementMenu.Create() -- the builder, as the feature's Start makes it (Features/RightClickMenu/RightClickMenu.lua)

    -- The game files the model's clients load a picture from: each has its own quest tracker button art, and Mists lacks
    -- Retail's (file id nil in game, Mists 5.5.4, 2026-11-09)
    local pictures = {
        Retail = { ["Interface\\Buttons\\QuestTrackerButtons"] = true },
        Classic = { ["Interface\\Buttons\\UI-Panel-QuestHideButton"] = true, ["Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight"] = true }
    }

    local notes = {
        missing = "a fake id the model's game knows and its data does not hold",
        unknown = "a fake id neither the model's game nor its data holds",
        placeholder = "a fake id the model's data registers as a placeholder and its game does not know"
    }
    local headless = {}
    function headless.Find(kind)
        return ids[kind], ids[kind] .. ", " .. notes[kind]
    end
    function headless.Build(id)
        local rootMenu = { Entries = {} }
        achievementMenu:AddGoToAchievementLine(rootMenu, id)
        return rootMenu
    end
    function headless.BuildMenu(id)
        local rootMenu = { Entries = {} }
        achievementMenu:CreateMenu(rootMenu, addon.Data.Achievements[id])
        return rootMenu
    end
    -- Through the real Slots.lua's Open, with the opener swapped for a build as in game (Tests/Menu.lua, gameEnv.Open)
    function headless.Open(id)
        local slot = addon.Slots.AchievementMenu
        local opener, opened = slot.Opener, false
        slot.Opener = function(_, achievement)
            opened = true
            achievementMenu:CreateMenu({ Entries = {} }, achievement)
        end
        local ok, problem = pcall(slot.Open, nil, addon.Data.Achievements[id])
        slot.Opener = opener
        if not ok then error(problem, 0) end
        return opened and "menu" or "no menu"
    end
    function headless.ReadEntry(rootMenu)
        local entry = rootMenu.Entries[1]
        if not entry then return nil, "the root menu got no entry" end
        return entry.Enabled, entry.Text
    end
    function headless.ReadTitle(rootMenu)
        local entry = rootMenu.Entries[1]
        return entry and entry.Text
    end
    function headless.HasPicture(file)
        local loaded = pictures[c.client][file] == true
        return loaded, loaded and "in the model's files" or "not in the model's files"
    end

    -- The Transmog Sets entry (docs/work/2026-12-06-transmog-sets-taint): the real Features/TransmogSets/TransmogSets.lua
    -- (which sets the character can use), MenuEntry.lua, Options.lua (for the settings' defaults) and Plugins/BetterWardrobe.lua against a model of what a click reaches:
    -- Blizzard_Collections, which LoadAddOn loads and announces with ADDON_LOADED before it returns, as the game does;
    -- WardrobeCollectionFrame, whose fields record any write; BetterWardrobe's frame; the chat frame; Blizzard's
    -- LinkUtil.FormatLink (Blizzard_SharedXML/LinkUtil.lua:69, both trees); a store of the settings
    local clicked, frameWritten, collectionsLoaded, betterWardrobeLoaded
    local wardrobeMethods = {}
    function wardrobeMethods:OpenTransmogLink(link)
        if link:match("^transmogset:%d+$") then clicked = "journal" end
    end
    local function NewWardrobeFrame()
        return setmetatable({}, {
            __index = wardrobeMethods,
            __newindex = function(t, k, v) frameWritten = true; rawset(t, k, v) end
        })
    end
    env.BetterWardrobeCollectionFrame = {
        OpenTransmogLink = function(_, link)
            if link:match("^transmogset:%d+$") then clicked = "betterwardrobe" end
        end
    }
    env.DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, text)
            clicked = type(text) == "string" and text:find("|Htransmogset:%d+|h") and "link" or "print"
        end
    }
    env.LinkTypes = { TransmogSet = "transmogset" }
    env.LinkUtil = {
        FormatLink = function(linkType, text, ...)
            local link = table.concat({ ("|H%s"):format(linkType), ... }, ":")
            return text and link .. ("|h%s|h"):format(text) or link .. "|h"
        end
    }
    env.UnitClass = function() return "Death Knight", "DEATHKNIGHT", 6 end
    env.UnitFactionGroup = function() return "Horde" end
    env.C_TransmogSets = {
        GetSetInfo = function(setId)
            return { setID = setId, name = "Set " .. setId, description = ModelSetDescription(setId, "Mythic"), classMask = 4095 }
        end
    }
    local plugins = {}
    env.KrowiAF.PluginsApi.Plugins = plugins
    function env.KrowiAF.PluginsApi:RegisterPlugin(name, plugin) plugins[name] = plugin end
    function env.KrowiAF.PluginsApi:RegisterEvent() end
    env.C_AddOns = {
        IsAddOnLoaded = function(name)
            if name == "Blizzard_Collections" then return collectionsLoaded end
            if name == "BetterWardrobe" then return betterWardrobeLoaded end
            return false
        end,
        LoadAddOn = function(name)
            if name ~= "Blizzard_Collections" or collectionsLoaded then return end
            collectionsLoaded = true
            env.WardrobeCollectionFrame = NewWardrobeFrame()
            for _, plugin in pairs(plugins) do
                if plugin.OnEvent then plugin:OnEvent("ADDON_LOADED", name) end
            end
        end
    }
    -- The settings: the feature's defaults as Options.lua declares them, for the
    -- Transmog Sets keys only, with the scenario's value on top; every other key as the Wowhead model above gives it
    local defaults
    local features, injectOptions = addon.Features, addon.InjectOptions
    addon.Features = { Register = function() end, AddOptions = function(_, options) defaults = options.Defaults end }
    addon.InjectOptions = { AdjustedWidth = function() end }
    for _, file in ipairs({ "TransmogSets", "MenuEntry", "Options" }) do c.loadAddonFile("Features/TransmogSets/" .. file .. ".lua") end
    addon.Features, addon.InjectOptions = features, injectOptions
    local settingValues, wowheadModel = {}, addon.Settings
    local function IsTransmogKey(key) return key:match("^rightClickMenu%.transmogSets%.") ~= nil end
    addon.Settings = setmetatable({
        Get = function(key)
            if not IsTransmogKey(key) then return wowheadModel.Get(key) end
            local value = settingValues[key]
            if value == nil then return defaults[key] end
            return value
        end,
        Set = function(key, value) settingValues[key] = value end,
        Declaration = function(key) return defaults[key] ~= nil and { Default = defaults[key] } or nil end
    }, { __index = wowheadModel })
    function builder:CreateSubmenuButton(_, text) return { Text = text, Entries = {} } end
    function builder:AddChildMenu(menu, child) menu.Submenu = child end
    local transmogSection = addon.TransmogSets.MenuEntry
    c.loadAddonFile("Plugins/BetterWardrobe.lua")
    local transmogAchievement = { Id = 999996, TransmogSetIds = { 2001 } }
    function headless.SetIds(scenario)
        return type(scenario.SetText) == "table" and scenario.SetText or transmogAchievement.TransmogSetIds
    end
    function headless.SetTexts(setIds)
        local root, texts = { Entries = {} }, {}
        transmogSection:Add(root, { TransmogSetIds = setIds }, builder)
        for _, entry in ipairs(root.Submenu.Entries) do table.insert(texts, entry.Text) end
        return texts
    end
    function headless.Click(kind)
        clicked, frameWritten, collectionsLoaded, env.WardrobeCollectionFrame = nil, false, false, nil
        betterWardrobeLoaded = kind == "betterwardrobe"
        if kind == "link" then settingValues["rightClickMenu.transmogSets.openJournal"] = false end
        if type(plugins.BetterWardrobe.Load) == "function" then -- at the addon's ADDON_LOADED (PluginsApi:LoadPlugins),
            plugins.BetterWardrobe:Load()                       -- before Blizzard_Collections loads
        end
        local root = { Entries = {} }
        transmogSection:Add(root, transmogAchievement, builder)
        local entry = root.Submenu and root.Submenu.Entries[1]
        if not entry then return nil, "the Transmog Sets submenu got no entry" end
        local inject = rawget(string, "KAF_InjectAddonName") -- Krowi_Util's string method, not loaded here
        string.KAF_InjectAddonName = inject or function(s) return (s:gsub("{addonName}", "Krowi's Achievement Filter")) end
        local ok, problem = pcall(entry.Func)
        string.KAF_InjectAddonName = inject
        settingValues["rightClickMenu.transmogSets.openJournal"] = nil
        if not ok then error(problem, 0) end
        local got = clicked or "nothing"
        if frameWritten then got = got .. " blizzard-frame-written" end
        return got, ("clicked %s of a fake achievement with set 2001"):format(entry.Text)
    end
    return suite.Run(headless, observations), "Tests/Menu.lua", observations
end

-- The row's Track button when the game's tracking changed after the row was drawn (headless only: in game the row hears of
-- it at once; docs/work/2026-12-27-progress-one-writer): the real row mixin on a stand-in row, against a game that tracks
-- one achievement or none
local function RunToggle(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local model = assert(loadfile(scriptDir .. "/window-model.lua"))()
    local results = {}
    local world = model.Boot(root, c.client, { Problem = function(text)
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "tracking/load: FAIL " .. text }
    end })
    local env, addon = world.env, world.addon
    local tracked, calls
    local function IsTracked() return tracked end
    local function Track() tracked = true calls[#calls + 1] = "track" end
    local function Untrack() tracked = false calls[#calls + 1] = "untrack" end
    if c.isRetail then -- its old names exist only once Blizzard's window has loaded, so the row may not need them
        rawset(env, "C_ContentTracking", { IsTracking = IsTracked, StartTracking = Track, StopTracking = Untrack,
            GetTrackedIDs = function() return tracked and { 1 } or {} end })
        rawset(env, "securecall", function(func, ...) return func(...) end)
        for _, name in ipairs({ "IsTrackedAchievement", "AddTrackedAchievement", "RemoveTrackedAchievement", "GetNumTrackedAchievements" }) do
            rawset(env, name, function() error(name .. " needs Blizzard's achievement window") end)
        end
    else
        rawset(env, "IsTrackedAchievement", IsTracked)
        rawset(env, "AddTrackedAchievement", Track)
        rawset(env, "RemoveTrackedAchievement", Untrack)
        rawset(env, "GetNumTrackedAchievements", function() return tracked and 1 or 0 end)
    end
    rawset(env, "WatchFrame_Update", function() end)
    env.MAX_TRACKED_ACHIEVEMENTS = 10
    local id
    for _, achievementId in ipairs(addon.Data.AchievementIds) do
        if achievementId % 3 ~= 0 and achievementId % 97 ~= 0 then id = achievementId break end -- not earned in the model
    end
    for _, case in ipairs({
        { Name = "untracked-row", Drawn = false, Now = false, Target = "track, check on" },
        { Name = "tracked-row", Drawn = true, Now = true, Target = "untrack, check off" },
        { Name = "tracked-elsewhere", Drawn = false, Now = true, Target = "untrack, check off" },
        { Name = "untracked-elsewhere", Drawn = true, Now = false, Target = "track, check on" },
    }) do
        local row = StandInRow(env, 10)
        local checked
        row.Tracked = { Show = function() end, Hide = function() end, SetChecked = function(_, on) checked = on end, GetChecked = function() return checked end }
        tracked, calls = case.Drawn, {}
        row:SetAchievement(addon.Data.Achievements[id], true)
        tracked = case.Now
        row:ToggleTracking()
        local got = table.concat(calls, " and ") .. ", check " .. (checked and "on" or "off")
        local status = got == case.Target and "PASS" or "FAIL"
        results[#results + 1] = { Name = "toggle-asks-game-" .. case.Name, Status = status, TargetMet = status == "PASS",
            Line = ("tracking/toggle-asks-game-%s: %s got=[%s] target=[%s]"):format(case.Name, status, got, case.Target) }
    end
    return results
end

-- The real Gui/WindowFrames/AchievementButton/TrackingSlots.lua, against the model of the game's
-- tracking that Tests/Tracking.lua swaps in, the same model in game, so the lines of both runs match. The error texts
-- are plain strings, which the lines never show.
suites.tracking = function(c)
    local addon, env = c.addon, c.env
    env.ERR_ACHIEVEMENT_WATCH_COMPLETED = "This achievement has already been completed."
    env.ACHIEVEMENT_WATCH_TOO_MANY = "You may only track %d achievements at a time."
    addon.Gui = {}
    addon.Objects = {}
    addon.Metadata = { Title = "Krowi's Achievement Filter" }
    addon.L = setmetatable({}, { __index = function(_, key) return key end })
    c.loadAddonFile("Gui/WindowFrames/AchievementButton/TrackingSlots.lua")
    c.loadAddonFile("Tests/Tracking.lua")
    local results = addon.Tests.Tracking.Run()
    for _, result in ipairs(RunToggle(c)) do results[#results + 1] = result end
    return results, "Tests/Tracking.lua", {}
end

-- The real TaintDiagnostics.lua against a model of what its sweep reads: a GameTooltip with about as many string keys as
-- the 12.1 tooltip carries (16 TooltipDataHandlerMixin methods, about 80 tooltip data accessors from
-- Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua, the template's fields and children), a widget container with
-- about as many as UIWidgetContainerMixin's, and issecurevariable reporting three of them insecure: the sweep reports
-- those once, on the run the scenarios do not count, and skips them on every run after.
-- And the real Features/EventReminders/Data/CustomWidgetEventTimers.lua, Features/EventReminders/Data/CustomWorldEventTimers.lua and Data/EventData.lua, the reads of
-- the event-reminder refresh, against a model of the calendar, POI and widget APIs: a POI or widget that is there
-- returns a new table of the size of the real one (AreaPOIInfo, TextWithStateWidgetVisualizationInfo, 20-odd fields),
-- one that is not returns nothing; the calendar holds one holiday going on and one starting in three days. The world and
-- widget events are real ids, so their real custom timers apply. Three states:
--   "refresh", what the game run of 2026-10-19 found: Theater Troupe's widget 6264 there with the POIs of its five
--     events (7943, 8076-8079) not on their map; no other POI or widget there; plus a Curse Surge going on, from a model
--     of Blizzard's event scheduler (Features/EventReminders/Data/EventScheduler.lua), and the soup on its fixed schedule
--   "poi-on-map": a world event on the POI's own timer going on (9001, a fake id), and Dreamsurges: Thaldraszus (7553,
--     widget 4993) outside its zone, its POI on the map and its widget not there; both POIs asked on every refresh
--   "widget-active": a widget-timed event going on in its zone, Researchers Under Fire: Titan Lockdown (7459), its POI and
--     widget 4814 there
-- The bytes are counted with the collector stopped (sources in Tests/Memory.lua).
suites.memory = function(c)
    local env, addon = c.env, c.addon
    local tooltip, widgetContainer = {}, {}
    for n = 1, 120 do tooltip["Method" .. n] = function() end end
    for n = 1, 20 do tooltip["Field" .. n] = n end
    for n = 1, 50 do widgetContainer["Widget" .. n] = function() end end
    tooltip.widgetContainer = widgetContainer
    env.GameTooltip = tooltip
    local insecure = { Field1 = true, Field2 = true, Widget1 = true }
    env.issecurevariable = function(_, key)
        if key == nil then return true end -- a global name: GameTooltip, UIWidgetManager
        if insecure[key] then return false, "SomeAddOn" end
        return true
    end

    local poiPresent, poiSecondsLeft, widgetPresent = {}, {}, {}
    local function NewPoiInfo(id)
        return { areaPoiID = id, position = { x = 0.5, y = 0.5 }, name = "POI " .. id, description = "", textureIndex = 0,
            widgetSetID = 0, atlasName = "", uiTextureKit = "", shouldGlow = false, factionID = 0, isPrimaryMapForPOI = true,
            isAlwaysOnFlightmap = false, addPaddingAboveTooltipWidgets = false, highlightWorldQuestsOnHover = false,
            highlightVignettesOnHover = false, isCurrentEvent = true, linkedUiMapID = 0, tooltipWidgetSet = 0, iconWidgetSet = 0 }
    end
    local function NewTextWithStateInfo()
        return { shownState = 1, enabledState = 1, text = "12 min 30 sec", tooltip = "", textSizeType = 0, fontType = 0,
            bottomPadding = 0, tooltipLoc = 0, hAlign = 0, widgetSizeSetting = 0, textureKit = "", frameTextureKit = "",
            hasTimer = true, orderIndex = 0, widgetTag = "", inAnimType = 0, outAnimType = 0, widgetScale = 0,
            layoutDirection = 0, modelSceneLayer = 0, scriptedAnimationEffectID = 0 }
    end
    env.C_AreaPoiInfo = {
        GetAreaPOISecondsLeft = function(id) return poiSecondsLeft[id] end,
        GetAreaPOIInfo = function(mapId, id) CheckAreaPoiArgs(mapId, id) if poiPresent[id] then return NewPoiInfo(id) end end,
    }
    env.C_UIWidgetManager = {
        GetTextWithStateWidgetVisualizationInfo = function(id) if widgetPresent[id] then return NewTextWithStateInfo() end end,
    }
    env.MINUTES_ABBR, env.SECONDS_ABBR = "%d min", "%d sec"
    env.D_MINUTES, env.D_SECONDS = "%d |4minute:minutes;", "%d |4second:seconds;"
    env.GetServerTime, env.time = os.time, os.time
    -- one watched family for Features/EventReminders/Data/EventObserver.lua: the model's POIs 9001 and 7553, on their own state for each job
    env.KrowiAF = { Enum = { EventType = { Calendar = 1, Widget = 2, World = 3 }, EventSource = { Scheduler = 1, FixedSchedule = 2 } },
        EventSchedules = { Watched = { Interval = 7200, Window = { 0, 7200 }, Variants = { 9001, 7553 }, Observe = true } } }
    env.KrowiAF_SavedData = {}
    env.GetCurrentRegion = function() return 3 end
    env.InCombatLockdown = function() return false end
    local now = os.time()

    -- Blizzard's event scheduler: a Curse Surge going on now and one every 2.5 hours for three days, as the game lists
    -- them (Tests/Scheduler.lua); Features/EventReminders/Data/EventScheduler.lua reads it on the run the scenarios do not count
    env.C_EventScheduler = {
        HasData = function() return true end,
        RequestEvents = function() end,
        GetScheduledEvents = function()
            local list = {}
            for n = 0, 28 do
                local start = now - 100 + n * 9000
                list[#list + 1] = { areaPoiID = 8938, eventID = 45, eventKey = "model" .. n, startTime = start, endTime = start + 1828, duration = 1800 }
                -- a scheduled event KAF has no row for, which reads keep once the event timeline asked (KeepOthers)
                list[#list + 1] = { areaPoiID = 99001, eventID = 99, eventKey = "other" .. n, startTime = start + 3600, endTime = start + 5400, duration = 1800 }
            end
            return list
        end,
    }

    -- The calendar: today's month view holds a holiday that started yesterday and ends tomorrow, and one that starts in
    -- three days; the cache Data/EventData.lua builds from it is filled on the run the scenarios do not count
    local function CalendarTime(t)
        local d = os.date("*t", t)
        return { year = d.year, month = d.month, monthDay = d.day, weekday = d.wday, hour = d.hour, minute = d.min }
    end
    local today = os.date("*t", now)
    local holidays = {
        { eventID = 141, calendarType = "HOLIDAY", title = "a holiday going on", startTime = now - 86400, endTime = now + 86400 },
        { eventID = 181, calendarType = "HOLIDAY", title = "a holiday in three days", startTime = now + 3 * 86400, endTime = now + 4 * 86400 },
    }
    env.C_DateAndTime = {
        GetCurrentCalendarTime = function() return { year = today.year, month = today.month, monthDay = today.day } end,
        GetServerTimeLocal = function() return now end,
    }
    env.debugprofilestop = function() return 0 end -- the calendar read's clock (Data/EventData.lua)
    env.C_Calendar = {
        SetAbsMonth = function() end,
        SetMonth = function() end,
        GetNumDayEvents = function(_, monthDay) return monthDay == today.day and #holidays or 0 end,
        GetDayEvent = function(_, _, index)
            local holiday = holidays[index]
            return holiday and { eventID = holiday.eventID, calendarType = holiday.calendarType, title = holiday.title,
                startTime = CalendarTime(holiday.startTime), endTime = CalendarTime(holiday.endTime) }
        end,
    }
    addon.GetSecondsSince = function(t) -- Globals.lua's, which this suite does not load
        return os.time({ year = t.year, month = t.month, day = t.monthDay, hour = t.hour, min = t.minute })
    end

    local calendarEvents, worldEvents, widgetEvents, enabledCalendar, enabledWorld, enabledWidget = {}, {}, {}, {}, {}, {}
    local function AddEvent(events, enabled, id, name)
        events[id] = { Id = id, Name = name, MapId = 2248 }
        enabled[id] = true
    end
    AddEvent(calendarEvents, enabledCalendar, 141, "a holiday going on")
    AddEvent(calendarEvents, enabledCalendar, 181, "a holiday in three days")
    for _, id in ipairs({ 7943, 8076, 8077, 8078, 8079 }) do AddEvent(worldEvents, enabledWorld, id, "Theater Troupe") end
    AddEvent(worldEvents, enabledWorld, 7459, "Researchers Under Fire: Titan Lockdown")
    AddEvent(worldEvents, enabledWorld, 7553, "Dreamsurges: Thaldraszus")
    AddEvent(worldEvents, enabledWorld, 9001, "a world event on the POI's own timer")
    AddEvent(widgetEvents, enabledWidget, 4731, "Community Feast")
    worldEvents[8938] = { Id = 8938, Name = "Curse Surges", Source = 1 } -- from the event scheduler model above; Event:New makes a row's false map nil
    enabledWorld[8938] = true
    addon.Data = { Events = { [1] = calendarEvents, [2] = widgetEvents, [3] = worldEvents } }
    addon.LoadState = { AreCategoriesLoaded = function() return true end, AreSpecialCategoriesLoaded = function() return true end, IsCacheBuilt = function() return true end } -- the login load done (Data/LoadState.lua)
    addon.Options = { db = { profile = { EnableTaintDiagnostics = true, EventReminders = { Enabled = true, RefreshInterval = 60,
        CalendarEvents = enabledCalendar, WidgetEvents = enabledWidget, WorldEvents = enabledWorld, UpcomingCalendarEvents = { Enabled = true, Days = 7 } } } } }
    local function SetState(state)
        poiPresent, poiSecondsLeft, widgetPresent = {}, {}, {}
        if state == "refresh" then
            widgetPresent[6264] = true
        elseif state == "poi-on-map" then
            poiPresent[9001], poiSecondsLeft[9001] = true, 1800
            poiPresent[7553] = true
        elseif state == "widget-active" then
            poiPresent[7459], widgetPresent[4814] = true, true
        end
    end

    addon.EventReminders = addon.EventReminders or {} -- the feature's table, which its registration file makes
    -- the saved variables' owners first: the watcher and the taint probe keep their records through them
    for _, rel in ipairs({ "SavedVariables/Owner.lua", "SavedVariables/SavedData.lua", "SavedVariables/Achievements.lua", "SavedVariables/DebugTable.lua",
        "TaintDiagnostics.lua", "Data/EventData.lua", "Features/EventReminders/Data/CustomWidgetEventTimers.lua", "Features/EventReminders/Data/CustomWorldEventTimers.lua",
        "Features/EventReminders/Data/EventScheduler.lua", "Features/EventReminders/Data/EventSchedules.lua", "Features/EventReminders/Data/EventObserver.lua",
        "Features/EventReminders/Data/EventData.lua", "Tests/Memory.lua" }) do
        c.loadAddonFile(rel)
    end
    local suite = addon.Tests.Memory
    local probe = addon.Diagnostics.TaintProbe

    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.Jobs(name)
        if name == "SchedulerUpdate" then
            return { Call = addon.EventReminders.EventScheduler.OnSchedulerUpdate, PerMinute = 60 }
        elseif name == "ObserverRun" then
            SetState("poi-on-map") -- a watched POI up, which the uncounted first run takes in
            return { Call = addon.EventReminders.EventObserver.RunOnce, PerMinute = 60 / 300 }
        elseif name == "TaintSweep" then
            return { Call = probe.SweepOnce, PerMinute = probe.SweepsPerMinute }
        elseif name == "EventRefresh" or name == "EventRefreshNoPoiOnMap" then
            SetState("refresh")
            return { Call = suite.RefreshEvents, PerMinute = 60 }
        elseif name == "EventRefreshPoiOnMap" then
            SetState("poi-on-map")
            return { Call = suite.RefreshEvents, PerMinute = 60 }
        elseif name == "ActiveWidgetTimers" then
            SetState("widget-active")
            local event = worldEvents[7459]
            return { Call = function() addon.EventReminders.EventData.GetWorldEventDetails(event) end, PerMinute = 60 }
        elseif name == "EventRefreshAfterTimeline" or name == "SchedulerReadAfterTimeline" then
            -- what the event timeline's open asks of the scheduler (the window itself is not loaded here)
            addon.EventReminders.EventScheduler.KeepOthers()
            if name == "EventRefreshAfterTimeline" then
                SetState("refresh")
                return { Call = suite.RefreshEvents, PerMinute = 60 }
            end
            return { Call = addon.EventReminders.EventScheduler.ReadForTest, PerMinute = 1 }
        end
        return nil, "no job " .. tostring(name)
    end
    headless.Allocated = suite.AllocatedByCounting
    local observations = {}
    return suite.Run(headless, observations), "Tests/Memory.lua", observations
end

-- The real data load of client-env.lua, then the event runtime on top (Features/EventReminders/Data/CustomWidgetEventTimers.lua,
-- Features/EventReminders/Data/CustomWorldEventTimers.lua, Features/EventReminders/Data/EventScheduler.lua once it exists, Data/EventData.lua, and
-- Features/EventReminders/AlertSystem.lua for the date line and chat scenarios) against a model of what it reads: C_EventScheduler returning the suite's own fixture, C_AreaPoiInfo knowing the Curse Surges' English names and
-- no POI on a map unless a scenario puts one there (SetPoi), no widget anywhere (as outside the Azure Span), the open
-- world, the region Europe and every event toggle on. The scenarios pass their own times, so the clock is not modelled
-- (sources in Tests/Events.lua).
suites.events = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
    local ctx = clientEnv.New(root, c.client)
    local failures = {}
    local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
    ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
    ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
    assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
    local env, addon = ctx.env, ctx.addon
    local poiNames = { [8936] = "Curse Surge: The Looming Mutagenitor", [8937] = "Curse Surge: Siege at the Whispering Marsh",
        [8938] = "Curse Surge: The Broodmother's Nest", [8939] = "Curse Surge: Mlurkkr Massacre", [8940] = "Curse Surge: The Malformed Leviathan" }
    local pois = {} -- [areaPoiID] = { MapId, SecondsLeft }: the POIs a scenario put on a map (SetPoi)
    env.C_AreaPoiInfo = {
        GetAreaPOIInfo = function(mapId, id)
            CheckAreaPoiArgs(mapId, id)
            if mapId == nil and poiNames[id] then return { areaPoiID = id, name = poiNames[id] } end
            if mapId ~= nil and pois[id] and pois[id].MapId == mapId then return { areaPoiID = id } end
        end,
        GetAreaPOISecondsLeft = function(id) return pois[id] and pois[id].SecondsLeft end,
    }
    env.C_UIWidgetManager = { GetTextWithStateWidgetVisualizationInfo = function() return nil end }
    env.C_EventScheduler = {
        HasData = function() return true end,
        RequestEvents = function() end,
        GetScheduledEvents = function() return addon.Tests.Events.Fixture() end,
    }
    env.GetServerTime, env.time, env.date = os.time, os.time, os.date
    env.GetLocale = function() return "enUS" end -- the date line scenarios switch the names on themselves
    -- Globals.lua's day and month names, with the enUS strings the data load's localization stub does not give
    addon.MonthNames = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
    addon.WeekdayNames = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
    env.GetCurrentRegion = function() return 3 end
    env.InCombatLockdown = function() return false end
    env.GetInstanceInfo = function() return "Azeroth", "none", 0 end -- the open world: difficulty 0
    env.KrowiAF_SavedData = {} -- else the KrowiAF_ stub answers every record with a stub, which reads as shown
    env.mod = math.fmod
    env.DAYS_ABBR, env.HOURS_ABBR, env.MINUTES_ABBR, env.SECONDS_ABBR = "%d days", "%d hr", "%d min", "%d sec"
    env.D_MINUTES, env.D_SECONDS = "%d |4minute:minutes;", "%d |4second:seconds;"
    -- a client has a type's toggles only when it has events of that type, as the game's option defaults do: Classic has
    -- neither world nor widget event toggles
    local allOn = setmetatable({}, { __index = function() return true end })
    addon.Options = { db = { profile = { EventReminders = { Enabled = true, RefreshInterval = 60, CalendarEvents = allOn,
        WidgetEvents = c.isRetail and allOn or nil, WorldEvents = c.isRetail and allOn or nil,
        UpcomingCalendarEvents = { Enabled = true, Days = 14 },
        DateTimeFormat = { StartTimeAndEndTime = "%d/%m/%Y %R" }, TimeDisplay = { Line1 = 1, Line2 = 3 }, Compact = false } } } } -- Features/EventReminders/Options.lua
    addon.Tests = { Suites = {}, Ready = {}, Async = {} }
    addon.LoadState = { AreCategoriesLoaded = function() return true end, AreSpecialCategoriesLoaded = function() return true end, IsCacheBuilt = function() return true end } -- the login load done, the cache built (Data/LoadState.lua)
    addon.EventReminders = addon.EventReminders or {} -- the feature's table, which its registration file makes
    for _, rel in ipairs({ "Data/EventData.lua", "Features/EventReminders/Data/CustomWidgetEventTimers.lua", "Features/EventReminders/Data/CustomWorldEventTimers.lua",
        "Features/EventReminders/Data/EventScheduler.lua", "Features/EventReminders/Data/EventData.lua", "Features/EventReminders/AlertSystem.lua", "Tests/Events.lua" }) do
        -- readFile raises on a missing file: a move must never leave the suite green on nothing
        -- (docs/work/2026-11-12-event-reminders)
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    local suite = addon.Tests.Events
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.Region() return env.GetCurrentRegion() end
    function headless.PoiName(id) return poiNames[id] end
    function headless.SetPoi(id, mapId, secondsLeft) pois[id] = mapId and { MapId = mapId, SecondsLeft = secondsLeft } or nil end
    -- Blizzard's calendar for the CalendarMonth stories, each on Data/EventData.lua run again
    headless.Calendar = ModelCalendar(env, addon, function()
        local chunk = assert(loadstring(readFile(root .. "/Data/EventData.lua"), "@Data/EventData.lua"))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end)
    function headless.Restore()
        addon.EventReminders.EventScheduler.Reset()
        addon.EventReminders.EventScheduler.EnsureData()
    end
    local observations = {}
    return suite.Run(headless, observations), "Tests/Events.lua", observations
end

-- The real data load of client-env.lua, then the event runtime with the fixed schedules on top
-- (Features/EventReminders/Data/CustomWidgetEventTimers.lua, Features/EventReminders/Data/CustomWorldEventTimers.lua, Features/EventReminders/Data/EventSchedules.lua and Features/EventReminders/Data/EventObserver.lua
-- once they exist, Data/EventData.lua) against a model of what it reads: no POI and no widget unless a scenario sets
-- them (SetPoiState), no POI on any map, the region Europe and every event toggle on. The scenarios swap their own clock,
-- region and weekly reset into the schedules, and their own POI model into the watcher (sources in Tests/Schedules.lua).
suites.schedules = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
    local ctx = clientEnv.New(root, c.client)
    local failures = {}
    local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
    ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
    ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
    assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
    local env, addon = ctx.env, ctx.addon
    local poiLeft, widgetText, poiMap = {}, {}, {}
    env.C_AreaPoiInfo = {
        -- a POI is on the map a scenario gives it, and on no other: Researchers Under Fire's is not on 2133
        GetAreaPOIInfo = function(mapId, id) CheckAreaPoiArgs(mapId, id) if mapId ~= nil and poiMap[id] == mapId then return { areaPoiID = id } end end,
        GetAreaPOISecondsLeft = function(id) return poiLeft[id] end,
    }
    env.C_UIWidgetManager = { GetTextWithStateWidgetVisualizationInfo = function(id) return widgetText[id] and { text = widgetText[id] } or nil end }
    env.C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 302400 end }
    env.GetServerTime, env.time, env.date = os.time, os.time, os.date -- client-env stubs date for the load; the watcher's log formats it
    env.C_QuestLog = { IsQuestFlaggedCompleted = function() return true end }
    env.GetCurrentRegion = function() return 3 end
    env.InCombatLockdown = function() return false end
    env.MINUTES_ABBR, env.SECONDS_ABBR = "%d min", "%d sec"
    env.D_MINUTES, env.D_SECONDS = "%d |4minute:minutes;", "%d |4second:seconds;"
    env.KrowiAF_SavedData = {}
    local allOn = setmetatable({}, { __index = function() return true end })
    addon.Options = { db = { profile = { EventReminders = { Enabled = true, RefreshInterval = 60, CalendarEvents = allOn,
        WidgetEvents = c.isRetail and allOn or nil, WorldEvents = c.isRetail and allOn or nil,
        UpcomingCalendarEvents = { Enabled = true, Days = 14 } } } } }
    addon.Tests = { Suites = {}, Ready = {}, Async = {} }
    addon.LoadState = { AreCategoriesLoaded = function() return true end, AreSpecialCategoriesLoaded = function() return true end, IsCacheBuilt = function() return true end } -- the login load done (Data/LoadState.lua)
    addon.EventReminders = addon.EventReminders or {} -- the feature's table, which its registration file makes
    for _, rel in ipairs({ "Data/EventData.lua", "Features/EventReminders/Data/CustomWidgetEventTimers.lua", "Features/EventReminders/Data/CustomWorldEventTimers.lua",
        "Features/EventReminders/Data/EventScheduler.lua", "Features/EventReminders/Data/EventSchedules.lua", "Features/EventReminders/Data/EventObserver.lua",
        "Features/EventReminders/Data/EventData.lua", "Settings/Migrations.lua", "Tests/Schedules.lua" }) do
        -- readFile raises on a missing file: a move must never leave the suite green on nothing
        -- (docs/work/2026-11-12-event-reminders)
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.PoiUp() return false end
    function headless.SetPoiState(pois, widgets, maps)
        poiLeft, widgetText, poiMap = pois or {}, widgets or {}, maps or {}
        return true
    end
    local observations = {}
    return addon.Tests.Schedules.Run(headless, observations), "Tests/Schedules.lua", observations
end

-- The real data load of client-env.lua (the one load-data.lua checks), then Data/TemporaryObtainable.lua on top,
-- which the load itself does not need. The suite drives the addon's own objects, so the game and this run share
-- every line of it; only the clock is set here, which client-env leaves as a stub because nothing reads it at load.
suites.obtainable = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
    local ctx = clientEnv.New(root, c.client)
    local failures = {}
    local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
    ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
    ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
    assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
    local env, addon = ctx.env, ctx.addon
    env.time, env.GetServerTime = os.time, os.time
    env.KrowiAF_GetUtcOffsetSeconds = function() return 0 end
    addon.Tests = { Suites = {}, Ready = {} }
    for _, rel in ipairs({ "Data/TemporaryObtainable.lua", "Tests/Obtainable.lua" }) do
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    return addon.Tests.Obtainable.Run(), "Tests/Obtainable.lua", {}
end

-- The parts of a progress bar (issue #438): the real data load of client-env.lua, then the files that count and draw the
-- bar (Globals.lua, Filters.lua, Data/TemporaryObtainable.lua, Gui/Gui.lua) on top. The addon's progress-bar tooltip is
-- the one call Gui.ShowStatusBarTooltip makes, recorded as the in-game bar holds it; the colours are Krowi_Util's, from
-- Blizzard's QuestDifficultyColors. The settings are a real store on the defaults. The Summary is game only.
suites.progress = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
    local ctx = clientEnv.New(root, c.client)
    local failures = {}
    local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
    ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
    ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
    assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
    local env, addon = ctx.env, ctx.addon
    env.time, env.GetServerTime = os.time, os.time
    env.KrowiAF_GetUtcOffsetSeconds = function() return 0 end
    env.GetAchievementInfo = function() return nil end -- every id unknown to the game: the addon's placeholder, not earned
    addon.Options = { db = { profile = {} } } -- a real settings store on the defaults (client-env.lua)
    local colours = { -- Libs/Krowi_Util/Colors.lua on QuestDifficultyColors standard, verydifficult and impossible
        GreenRGB = { R = 0.25, G = 0.75, B = 0.25 }, OrangeRGB = { R = 1, G = 0.5, B = 0.25 }, RedRGB = { R = 1, G = 0.1, B = 0.1 },
        Green = "|cff40bf40%s|r", Orange = "|cffff8040%s|r", Red = "|cffff1919%s|r",
    }
    function colours.RemoveColor(text)
        if not text then return end
        return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end
    addon.Util.Colors = colours
    -- the two line texts as Localization/enUS.lua has them (client-env's addon.L gives the key back)
    local enUS = readFile(root .. "/Localization/enUS.lua")
    for _, key in ipairs({ "Progress Earned Later", "Progress No Longer Earned" }) do
        rawset(addon.L, key, assert(enUS:match('L%["' .. key .. '"%] = "(.-)"'), key .. " is not in enUS.lua"))
    end
    local bar
    addon.ProgressBarLib = { GameTooltipWithProgressBar = {
        Show = function(_, _, _, _, min, max, v1, v2, v3, v4, c1, c2, c3, c4, text)
            bar = { Min = min, Max = max, Values = { v1, v2, v3, v4 }, Colors = { c1, c2, c3, c4 }, Text = text, Lines = {} }
        end,
        Hide = function() end,
        Tooltip = { Show = function() end },
    } }
    env.GameTooltip_AddBlankLineToTooltip = function() end
    env.GameTooltip_AddColoredLine = function(_, text, color) table.insert(bar.Lines, { Text = text, R = color.r, G = color.g, B = color.b }) end
    env.CreateColor = function(r, g, b) return { r = r, g = g, b = b } end
    addon.Tests = { Suites = {}, Ready = {} }
    for _, rel in ipairs({ "Globals.lua", "Data/Counts.lua", "Filters.lua", "Data/TemporaryObtainable.lua", "Gui/Gui.lua", "Tests/Progress.lua" }) do
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    -- Libs/Krowi_Util/Strings.lua adds K_ReplaceVars to string. A method call on a string resolves through the host's
    -- string table, not env's, so Setup puts a stand-in there and Teardown takes it out, keeping later suites clean
    local hostReplaceVars
    function headless.Setup()
        if not addon.Data.BuildVersions["040003"] then return false, "build version 040003 is not registered" end
        hostReplaceVars = string.K_ReplaceVars
        string.K_ReplaceVars = function(text, vars)
            return (text:gsub("{(%w+)}", function(name) return vars[name] ~= nil and tostring(vars[name]) or nil end))
        end
        return true
    end
    function headless.TooltipOwner() return {} end
    function headless.StatusBarTooltip() return bar end
    function headless.Teardown() string.K_ReplaceVars = hostReplaceVars end
    return addon.Tests.Progress.Run(headless), "Tests/Progress.lua", {}
end

-- The filter rules, the sorts and the search (docs/work/2026-12-05-filters-suite): a whole-addon load of its own
-- (options-env.lua New), so the settings the scenarios set and put back reach no other suite. The game's achievement
-- info for the real ids is modelled: each has the name "Achievement <id>" and one criterion "Criterion <id>/1", none is
-- earned or part of a chain. A load error is a FAIL line of its own.
suites.filters = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local ctx = optionsEnv.New(root, c.client)
    local env, addon = ctx.env, ctx.addon
    local results = {}
    for _, err in ipairs(ctx.Errors) do
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "filters/load: FAIL " .. err }
    end
    -- the names and descriptions made once and kept, as the game's interned strings, so a scenario that counts garbage
    -- counts the addon's own (count-garbage, sort-garbage)
    local names, descriptions = {}, {}
    env.GetAchievementInfo = function(id)
        if addon.Data.Achievements[id] then
            names[id] = names[id] or ("Achievement " .. id)
            descriptions[id] = descriptions[id] or ("Description " .. id)
            return id, names[id], 10, false, nil, nil, nil, descriptions[id], 0, 134400, "", false, false, "", false
        end
    end
    env.GetAchievementNumCriteria = function(id) return addon.Data.Achievements[id] and 1 or 0 end
    env.GetAchievementCriteriaInfo = function(id, index) return "Criterion " .. id .. "/" .. index end
    env.GetPreviousAchievement = function() return nil end
    -- the custom criteria read the game's quantities, which the model does not have: their achievements get the
    -- modelled criterion too
    for _, achievement in next, addon.Data.Achievements do achievement.GetCustomCriteria = nil end
    env.KrowiAF_GetUtcOffsetSeconds = function() return 0 end -- Data/EventData.lua's reads the server time, a stub here
    addon.Tests = { Suites = {}, Ready = {}, Async = {} } -- the suite runs here in one go through Run; in game one scenario a frame
    loadSelection(root, env, addon)
    local chunk = assert(loadstring(readFile(root .. "/Tests/Filters.lua"), "@Tests/Filters.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.Setup()
        if not addon.Data.BuildVersions["040003"] then return false, "build version 040003 is not registered" end
        return true
    end
    function headless.Teardown() end
    for _, result in ipairs(addon.Tests.Filters.Run(headless)) do results[#results + 1] = result end
    return results, "Tests/Filters.lua", {}
end

-- The headers over merged small categories in the achievement list (docs/work/2026-12-24-merged-category-headers): a
-- whole-addon load of its own (options-env.lua New) with the real Objects/Category.lua and AchievementsFrameMixin.lua;
-- the data provider is modelled and every real id is an achievement nobody earned. A load error is a FAIL line of its own.
suites.merged = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local ctx = optionsEnv.New(root, c.client)
    local env, addon = ctx.env, ctx.addon
    local results = {}
    for _, err in ipairs(ctx.Errors) do
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "merged/load: FAIL " .. err }
    end
    env.GetAchievementInfo = function(id)
        if addon.Data.Achievements[id] then
            return id, "Achievement " .. id, 10, false, nil, nil, nil, "", 0, 134400, "", false, false, "", false
        end
    end
    env.GetPreviousAchievement = function() return nil end
    env.KrowiAF_GetUtcOffsetSeconds = function() return 0 end
    -- no seasons or calendar in the model: real-tree's lists do not depend on what can be earned now
    addon.Data.TemporaryObtainable.GetObtainableState = function() return nil end
    env.CreateDataProvider = function()
        local provider = { elements = {} }
        function provider:Insert(element) table.insert(self.elements, element) end
        function provider:ForEach(func) for _, element in ipairs(self.elements) do func(element) end end
        return provider
    end
    addon.Tests = { Suites = {}, Ready = {}, Async = {} }
    loadSelection(root, env, addon)
    local chunk = assert(loadstring(readFile(root .. "/Tests/Merged.lua"), "@Tests/Merged.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    local observations = {}
    for _, result in ipairs(addon.Tests.Merged.Run({}, observations)) do results[#results + 1] = result end
    return results, "Tests/Merged.lua", observations
end

-- The modern window (Tests/Modern.lua, docs/work/2026-12-28-modern-window) on two whole-addon boots of window-model.lua
-- with its switch on and its frames from modern-model.lua: one without Blizzard's achievement window, and one with today's
-- window next to it, for the scenarios marked Both. Classic loads none of its files
suites.modern = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local windowModel = assert(loadfile(scriptDir .. "/window-model.lua"))()
    local model = assert(loadfile(scriptDir .. "/modern-model.lua"))()
    if not c.isRetail then return {}, "Tests/Modern.lua", { "Retail only" } end
    local results = {}
    local observations = {}
    local function RunWorld(both)
        local menus
        local world = windowModel.Boot(root, c.client, {
            Env = { BeforeLoad = function(bootEnv, bootAddon)
                menus = model.Menus(bootEnv)
                local load = bootAddon.Settings.Load
                bootAddon.Settings.Load = function(...)
                    load(...)
                    bootAddon.Settings.Set("modernWindow.enabled", true)
                end
                -- a tab of another addon, as one that injects into this one registers it
                local KrowiAF, isLoaded = bootEnv.KrowiAF, bootEnv.C_AddOns.IsAddOnLoaded
                rawset(bootEnv.C_AddOns, "IsAddOnLoaded", function(name) return name == "Krowi_TestPlugin" or isLoaded(name) end)
                KrowiAF.TabData.TestPlugin = { { "Krowi_TestPlugin", "Test plugin", "TestPlugin", "Test plugin", nil, true } }
                KrowiAF.CategoryData.TestPlugin = { 990001, "Test plugin", { TabName = "TestPlugin" },
                    { 990002, "First", { 6, 7, 8, 9, 10 } }, { 990003, "Second", { 11, 12, 13, 14, 15, 16 }, { 990004, "Below", { 17, 18, 19 } } } }
            end },
            Problem = function(text) results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "modern/load: FAIL " .. text } end
        })
        local env, addon = world.env, world.addon
        local madeAtLogin = rawget(env, "KrowiAF_ModernWindow") ~= nil
        local today = both and windowModel.OpenWindow(world)
        local frames, statistics, guild = model.New(env), model.Statistics(env), model.Guild(env)
        local compare = model.Compare(env, frames.Fire)
        local withKey = model.Tracking(env, frames.Fire)
        if not both then rawset(env, "AchievementFrame", nil) end
        local loads = both and {} or model.WithoutBlizzardsAchievementUI(env, root)
        local blizzardsTabs = { Guild = 2, Statistics = 3 }
        if both then -- going to one of Blizzard's tabs, which the model has no frames for
            local toggle = addon.Gui.ToggleAchievementFrame
            function addon.Gui:ToggleAchievementFrame(tabAddonName, name, ...)
                if tabAddonName ~= "Blizzard_AchievementUI" then return toggle(self, tabAddonName, name, ...) end
                env.AchievementFrame.selectedTab = blizzardsTabs[name] or 1
            end
        end
        addon.Tests = { Suites = {}, Ready = {}, Async = {} }
        loadSelection(root, env, addon)
        local chunk = assert(loadstring(readFile(root .. "/Tests/Modern.lua"), "@Tests/Modern.lua"))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
        for _, result in ipairs(addon.Tests.Modern.Run({
            Headless = true,
            Both = both,
            Today = today,
            World = world,
            Fire = frames.Fire,
            WithKey = withKey, -- a key held down
            SetCombat = function(inCombat) rawset(env, "InCombatLockdown", function() return inCombat end) end,
            Links = guild.Links, -- put in the chat
            GetFocused = function() return model.Focused end, -- the achievement the game was told is open
            GetHeaderButton = function() -- today's row of header buttons is not modelled
                return addon.ModernWindow.HeaderButton or addon.ModernWindow.LoadHeaderButton(frames.UIParent)
            end,
            GetTodaysFilterButton = function()
                local button = setmetatable({ SetupMenu = function() end }, { __index = env.KrowiAF_AchievementFrameFilterButtonMixin })
                button:MakeMenuBuilder()
                return button
            end,
            Earn = function(achievement)
                world.Earned[achievement.Id] = true
                addon.OnAchievementEarned(achievement.Id)
                world.RunTimers()
            end,
            UndoEarn = function(achievement)
                world.Earned[achievement.Id] = nil
                addon.Counts.AllChanged()
                addon.Changes.Fire("Earned")
                world.RunTimers()
            end,
            MadeAtLogin = madeAtLogin,
            Observations = observations,
            OpenToday = function(tabName) today.Tab(tabName or "Expansions") end,
            Statistics = statistics,
            Guild = guild,
            Compare = compare,
            Menus = menus,
            -- Blizzard's own functions as the addon replaces them, on a frame that only knows whether it is shown.
            -- blizzards: Toggle, Select, Frame, and Original, the ids that reached Blizzard's own select
            WithBlizzards = function(func)
                local names = { "AchievementFrame", "AchievementFrame_SetTabs", "AchievementFrame_SelectAchievement", "AchievementFrame_ToggleAchievementFrame",
                    "AchievementFrame_DisplayComparison", "AchievementFrameTab_OnClick", "AchievementFrameBaseTab_OnClick", "AchievementFrameComparison", "AchievementFrameCategory_StatusBarTooltip",
                    "AchievementFrame_UpdateAndSelectCategory", "hooksecurefunc", "AchievementMicroButton" }
                local before = {}
                for _, name in ipairs(names) do before[name] = rawget(env, name) end
                local blizzards = { Original = {}, Frame = { shown = false } }
                local frame = blizzards.Frame
                function frame:IsShown() return self.shown end
                function frame:Show() self.shown = true end
                function frame:Hide() self.shown = false end
                rawset(env, "AchievementFrame", frame)
                rawset(env, "AchievementFrameComparison", { Hide = function() end })
                rawset(env, "AchievementFrameBaseTab_OnClick", function(id) frame.selectedTab = id end)
                rawset(env, "AchievementFrame_SelectAchievement", function(id) if frame.shown then table.insert(blizzards.Original, id) end end)
                rawset(env, "AchievementFrame_UpdateAndSelectCategory", function(id) blizzards.Category = id end)
                rawset(env, "hooksecurefunc", function(name, hook) -- as the game: the original first
                    local original = rawget(env, name)
                    rawset(env, name, function(...) original(...) hook(...) end)
                end)
                local micro = { IsPressed = true }
                function micro:SetScript(_, script) self.Click = script end
                function micro:SetNormal() self.IsPressed = false end
                rawset(env, "AchievementMicroButton", micro)
                addon.ChangeAchievementMicroButtonOnClick()
                blizzards.MicroButton = micro
                pcall(addon.OverwriteFunctions) -- the hooks after the functions it replaces need Blizzard's window
                rawset(env, "AchievementFrame_SetTabs", function() end)
                blizzards.Toggle, blizzards.Select = env.AchievementFrame_ToggleAchievementFrame, env.AchievementFrame_SelectAchievement
                local ok, got = pcall(func, blizzards)
                for _, name in ipairs(names) do rawset(env, name, before[name]) end
                if not ok then error(got, 0) end
                return got
            end,
            -- without a name the one the modern window does not have
            OpenBlizzardsTab = function(name)
                world.Selection.SetOpen(nil)
                addon.Gui.Tabs.Blizzard_AchievementUI = {}
                for tabName, id in pairs(blizzardsTabs) do
                    addon.Gui.Tabs.Blizzard_AchievementUI[tabName] = { GetID = function() return id end }
                end
                env.AchievementFrame.selectedTab = blizzardsTabs[name] or 1
            end,
            GetBlizzardsTab = function() return ({ [2] = "Guild", [3] = "Statistics" })[env.AchievementFrame.selectedTab] end,
            Pause = frames.Update, NextFrame = function() end,
            WithPoints = function(points, func) -- {Own, Account, Guild}: the character's, as the login load added them up, and what the game says
                local names = { "GetTotalAchievementPoints", "BreakUpLargeNumbers" }
                local before = {}
                for _, name in ipairs(names) do before[name] = rawget(env, name) end
                rawset(env, "GetTotalAchievementPoints", function(isGuild) return isGuild and points.Guild or points.Account end)
                rawset(env, "BreakUpLargeNumbers", function(number)
                    local text = tostring(number):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
                    return text
                end)
                local characters = addon.SavedVariables.SavedData.Table("CharacterList")
                local guid = env.UnitGUID("player")
                local character = characters[guid]
                characters[guid] = setmetatable({}, { __index = function(_, key) if key == "Points" then return points.Own end return character and character[key] end })
                local ok, got = pcall(func)
                characters[guid] = character
                for _, name in ipairs(names) do rawset(env, name, before[name]) end
                if not ok then error(got, 0) end
                return got
            end,
            WithSlowGame = function(func) -- each look at the clock takes 3 ms more
                local clock, stop = 0, env.debugprofilestop
                rawset(env, "debugprofilestop", function() clock = clock + 3 return clock end)
                local ok, got = pcall(func)
                rawset(env, "debugprofilestop", stop)
                if not ok then error(got, 0) end
                return got
            end,
            PressEscape = addon.OnEscapePressed, -- the addon's own part of the press; the escape suite has the whole chain
            HasLoadedBlizzards = function() return #loads > 0 end,
            WithScreen = function(width, func)
                frames.Resize(width, 1200)
                local ok, got = pcall(func)
                frames.Resize(1600, 1200)
                if not ok then error(got, 0) end
                return got
            end,
            Drag = function(frame, x, y) frame:Drag(x, y) end,
            WithTodaysFrame = function(left, width, func)
                local today = frames.New("Frame", "AchievementFrame", frames.UIParent)
                today:SetSize(width, 500)
                today:SetPoint("TOPLEFT", left, -50)
                rawset(env, "AchievementFrame", today)
                local ok, got = pcall(func)
                rawset(env, "AchievementFrame", nil)
                if not ok then error(got, 0) end
                return got
            end
        })) do
            results[#results + 1] = result
        end
    end
    RunWorld(false)
    RunWorld(true)
    return results, "Tests/Modern.lua", observations
end

-- What the achievement window shows after a change, with the window open, closed or on another tab
-- (docs/work/2026-12-25-facts-progress-results): the whole addon with the window modelled by window-model.lua, which
-- results-file.lua shares; an earn really completes the achievement here.
suites.window = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local model = assert(loadfile(scriptDir .. "/window-model.lua"))()
    local results = {}
    local world = model.Boot(root, c.client, { Problem = function(text)
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "window/load: FAIL " .. text }
    end })
    local env, addon = world.env, world.addon
    local window = model.OpenWindow(world)
    addon.Tests = { Suites = {}, Ready = {}, Async = {} } -- the suite runs here in one go through Run; in game one scenario a frame
    loadSelection(root, env, addon)
    local chunk = assert(loadstring(readFile(root .. "/Tests/Window.lua"), "@Tests/Window.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    local headless = {}
    function headless.Setup() return true end
    headless.Close = window.Close
    function headless.EarnUnseen(achievement) world.Earned[achievement.Id] = true end
    function headless.Earn(achievement)
        world.Earned[achievement.Id] = true
        addon.OnAchievementEarned(achievement.Id) -- Krowi_AchievementFilter.lua, on the game's event
    end
    function headless.UndoEarn(achievement) world.Earned[achievement.Id] = nil end
    function headless.Teardown() end
    local errorAt = #world.Ctx.Errors
    for _, result in ipairs(addon.Tests.Window.Run(headless)) do results[#results + 1] = result end
    for i = errorAt + 1, #world.Ctx.Errors do
        results[#results + 1] = { Name = "errorhandler", Status = "FAIL", TargetMet = false, Line = "window/errorhandler: FAIL " .. world.Ctx.Errors[i] }
    end
    return results, "Tests/Window.lua", {}
end

-- Two windows next to each other (docs/work/2026-12-27-window-same-rules): the first is window-model.lua's OpenWindow, the
-- others its AnotherWindow. One does something, then the first is drawn again: does it still show what it had open?
--   kept     it shows what it had
--   changed  it shows something else, because the addon keeps that state once for every window
-- The comment on each says which step of the brief closes it.
local windowsScenarios = {
    {Name = "tab", Recorded = "kept", Target = "kept"}, -- step 2: the other opens another tab
    {Name = "category", Recorded = "kept", Target = "kept"}, -- step 2: the other selects a category of the same tab
    {Name = "row", Recorded = "kept", Target = "kept"}, -- step 2: the other has the same category open and selects another achievement in it
    -- step 4 as well: the other opens the category with a click first, which clears the selection of the first by name
    {Name = "achievement", Recorded = "kept", Target = "kept"},
    {Name = "open-tab", Recorded = "agree", Target = "agree"}, -- step 2: today's window and its tab button name the same tab, whatever the other does
    {Name = "watchers", Recorded = "told, with the other window", Target = "told, with the other window"}, -- the other selects an achievement; the browsing history has one for each window (docs/work/2026-12-29-modern-window-for-players)
    {Name = "folds", Recorded = "kept", Target = "kept"}, -- step 3: the other folds a category open
    {Name = "folds-let-go", Recorded = "none kept", Target = "none kept"}, -- step 3: a hundred categories made, folded open in a closed window and removed; what it still holds
    {Name = "added-below-open", Recorded = "listed", Target = "listed"}, -- step 3: a sub category added below a category that is open, as Show Sub Categories does on the Watch List; before, hidden until the list was folded and opened
    {Name = "shown-path", Recorded = "only while selecting", Target = "only while selecting"}, -- step 3: a category with nothing to show, listed for its own selection
    {Name = "parts", Recorded = "left alone", Target = "left alone"}, -- step 4: the other selects a category; is the first's list drawn?
    -- step 4: a click in the other window, by the frame that is clicked, and the window that goes to what was clicked. A
    -- frame without a window asks the first, so one that never learned its own shows here and nowhere else
    {Name = "category-click", Recorded = "goes there in the other", Target = "goes there in the other"},
    {Name = "summary-click", Recorded = "goes there in the other", Target = "goes there in the other"}, -- a bar of the Summary
    {Name = "latest-click", Recorded = "goes there in the other", Target = "goes there in the other"}, -- a row of the Summary's latest achievements
    {Name = "calendar-click", Recorded = "goes there in the first", Target = "goes there in the first"}, -- the same small list, on a frame of no window
    {Name = "objectives-click", Recorded = "goes there in the other", Target = "goes there in the other"}, -- an achievement among the objectives of a row
    {Name = "preview-click", Recorded = "goes there in the other", Target = "goes there in the other"}, -- the search box's previews, its results, and all of them as a category
    {Name = "result-click", Recorded = "goes there in the other", Target = "goes there in the other"},
    {Name = "all-results-click", Recorded = "goes there in the other", Target = "goes there in the other"},
    {Name = "row-click", Recorded = "selected in the other", Target = "selected in the other"}, -- a row of the achievement list
    {Name = "row-hover", Recorded = "in the other", Target = "in the other"}, -- the list that keeps the row under the mouse
    {Name = "row-objectives", Recorded = "the other's", Target = "the other's"}, -- the frame a selected row shows its objectives in
    {Name = "side-panel", Recorded = "the other", Target = "the other"}, -- the list a panel beside a row closes with
    {Name = "merged-names", Recorded = "kept", Target = "kept"}, -- step 1: the other makes a list; the merged category's name on a row of the first
    {Name = "row-under-mouse", Recorded = "kept", Target = "kept"}, -- step 1: the mouse was on a row of the other; the tooltip of the first's row
    {Name = "summary-bars", Recorded = "kept", Target = "kept"}, -- step 1: both ask for the first bar of their Summary
    -- step 1: the Summary's small list next to the calendar's, which never has a border: the borders once the Summary's was
    -- empty and has an achievement again, and whether its rows are still drawn anew after the calendar's list was made
    {Name = "list-border", Recorded = "summary shown, calendar hidden", Target = "summary shown, calendar hidden"},
    {Name = "list-redraw", Recorded = "kept", Target = "kept"},
    -- steps 2 and 3: an achievement of each window's category is excluded, then both are drawn; the window clicked last is named
    -- docs/work/2026-12-28-modern-window: the first has Current Zone open, the other a usual category. Go to's lines in the
    -- right-click menu of a row of the first, of the other, and of a frame of no window
    {Name = "menu-of-a-row", Recorded = "first: own category, other: none, no window: own category", Target = "first: own category, other: none, no window: own category"},
    -- a Pop Out asked for before Blizzard's achievement window has loaded: its templates need it
    {Name = "popout-loads-blizzards", Recorded = "loaded first", Target = "loaded first"},
    {Name = "follow-first", Recorded = "first right, other right", Target = "first right, other right"},
    {Name = "follow-other", Recorded = "first right, other right", Target = "first right, other right"},
}

suites.windows = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local model = assert(loadfile(scriptDir .. "/window-model.lua"))()
    local results = {}
    local world = model.Boot(root, c.client, { Problem = function(text)
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "windows/load: FAIL " .. text }
    end })
    local env, addon = world.env, world.addon
    local first = model.OpenWindow(world)
    local other, third = model.AnotherWindow(world), model.AnotherWindow(world)
    local home, elsewhere = "Expansions", "Events"
    addon.Changes.Wait = function(_, redraw) redraw() end

    local function Ids(window)
        local ids = {}
        for _, element in ipairs(window.AchievementsFrame.ScrollBox:GetDataProvider().elements) do ids[#ids + 1] = tostring(element.HeaderText or element.Id) end
        return ids
    end
    local function Categories(window)
        local paths = {}
        for _, category in ipairs(window.CategoriesFrame.ScrollBox:GetDataProvider().elements) do paths[#paths + 1] = category:GetPath() end
        return table.concat(paths, "\n")
    end
    -- the first window's own selection, which its model keeps on the addon's selected tab
    local shownSelection
    local selection = first.AchievementsFrame.SelectionBehavior
    local select = selection.SelectElementData
    function selection:SelectElementData(achievement)
        shownSelection = achievement
        select(self, achievement)
    end
    local function Look()
        shownSelection = nil
        first.CategoriesFrame:Update()
        first.AchievementsFrame:ForceUpdate()
        return { Categories = Categories(first), List = table.concat(Ids(first), " "), Achievement = shownSelection }
    end

    -- two categories of the tab with achievements of their own, each below another top category, and one with others merged into it
    env.KrowiAF_ToggleAchievementFrame("Krowi_AchievementFilter", home, nil, true)
    local x, y, merged
    local function Walk(categories, top)
        for _, category in ipairs(categories or {}) do
            if not category.HasFlexibleData and not category.IsSummary then
                addon.Counts.Refresh(category)
                if not merged and category.MergedCategories and #category.MergedCategories > 0 and category.NumOfAch > 0 then merged = category end
                if not category.Children and not category.Merged and (category.NumOfAch or 0) >= 15 then
                    if not x then x = category
                    elseif not y and (top or category) ~= x:GetTopLevel() then y = category end
                end
                Walk(category.Children, top or category)
            end
        end
    end
    Walk(addon.Tabs[home].Categories)
    assert(x and y and merged, "no categories to test with")

    -- Another window opens a category of the tab, as Api/API.lua does it for the first
    local function Select(window, category)
        window.Tab(home)
        window.CategoriesFrame:ExpandToCategory(category)
        window.CategoriesFrame:Update()
        window.CategoriesFrame:ShowSubFrame(category)
    end
    local function Fresh()
        for _, window in ipairs({ other, third }) do
            window.State.Tab, window.State.Tabs = nil, {}
            window.Selected.Achievement = nil
            window.CategoriesFrame.shown, window.AchievementsFrame.shown = false, false
        end
        first.Tab(elsewhere)
        env.KrowiAF_SelectCategory(x)
        first.Selection.Tab(home).SelectedAchievement = nil
    end
    local function Achievements(window)
        local list = {}
        for _, element in ipairs(window.AchievementsFrame.ScrollBox:GetDataProvider().elements) do
            if element.Id then list[#list + 1] = element end
        end
        return list
    end
    -- Whether the first window shows after act() what it showed before, in the parts asked for
    local function Compare(act, ...)
        local before = Look()
        act()
        local after = Look()
        for _, part in ipairs({ ... }) do
            if before[part] ~= after[part] then return "changed" end
        end
        return "kept"
    end
    local function Follow(last)
        local lists, excluded = {}, {}
        Select(other, y)
        other.Draw()
        lists[other], excluded[other] = Ids(other), Achievements(other)[1]
        first.Tab(home)
        env.KrowiAF_SelectCategory(x)
        lists[first], excluded[first] = Ids(first), Achievements(first)[1]
        if last == other then other.Tab(home) end
        addon.ExcludeAchievement(excluded[first])
        addon.ExcludeAchievement(excluded[other])
        local function Right(window)
            local want = {}
            for _, id in ipairs(lists[window]) do
                if id ~= tostring(excluded[window].Id) then want[#want + 1] = id end
            end
            return table.concat(want, " ") == table.concat(Ids(window), " ") and "right" or "wrong"
        end
        local got = ("first %s, other %s"):format(Right(first), Right(other))
        addon.IncludeAchievement(excluded[first])
        addon.IncludeAchievement(excluded[other])
        return got
    end

    local steps = {
        tab = function()
            return Compare(function() other.Tab(elsewhere) end, "Categories", "List")
        end,
        category = function()
            return Compare(function() Select(other, y) end, "List")
        end,
        row = function()
            first.AchievementsFrame.SelectionBehavior:SelectElementData(Achievements(first)[1])
            return Compare(function()
                other.Tab(home)
                other.CategoriesFrame:ExpandToCategory(x)
                other.Draw()
                other.AchievementsFrame.SelectionBehavior:SelectElementData(Achievements(other)[2])
                assert(other.State.Tab.SelectedAchievement == Achievements(other)[2], "the other window selected nothing")
            end, "Achievement")
        end,
        achievement = function()
            first.AchievementsFrame.SelectionBehavior:SelectElementData(Achievements(first)[1])
            return Compare(function()
                Select(other, x)
                other.Draw()
                other.AchievementsFrame.SelectionBehavior:SelectElementData(Achievements(other)[2])
            end, "Achievement")
        end,
        folds = function()
            return Compare(function()
                other.Tab(home)
                other.CategoriesFrame:SelectCategory(y:GetTopLevel())
            end, "Categories")
        end,
        ["folds-let-go"] = function()
            other.Tab(home)
            local top = y:GetTopLevel()
            for i = 1, 100 do
                local category = top:AddCategory(addon.Objects.Category:New(-1000 - i, "Made " .. i))
                other.State.Tab.Expanded[category] = true -- not Expand, which folds the one before
                top:RemoveCategory(category)
            end
            collectgarbage()
            collectgarbage()
            local kept = 0
            for category in next, other.State.Tab.Expanded do
                if category.Id < -1000 then kept = kept + 1 end
            end
            return kept == 0 and "none kept" or kept .. " kept"
        end,
        ["added-below-open"] = function()
            env.KrowiAF_SelectCategory(y)
            local top = y:GetTopLevel()
            local added = top:AddCategory(addon.Objects.Category:New(-3000, "Added"))
            added:SetAlwaysVisible(nil)
            added.Achievements = { y.Achievements[1] }
            top:MarkCountsDirty()
            first.CategoriesFrame:Update()
            local listed = false
            for _, element in ipairs(first.CategoriesFrame.ScrollBox:GetDataProvider().elements) do listed = listed or element == added end
            top:RemoveCategory(added)
            top:MarkCountsDirty()
            return listed and "listed" or "hidden"
        end,
        ["shown-path"] = function()
            local top = y:GetTopLevel()
            local empty = top:AddCategory(addon.Objects.Category:New(-2000, "Empty"))
            local function Listed()
                for _, element in ipairs(first.CategoriesFrame.ScrollBox:GetDataProvider().elements) do
                    if element == empty then return true end
                end
                return false
            end
            local listed
            local ok, problem = pcall(function()
                env.KrowiAF_SelectCategory(empty)
                listed = Listed()
                first.CategoriesFrame:Update()
            end)
            local after = Listed()
            top:RemoveCategory(empty)
            assert(ok, problem)
            return listed and not after and "only while selecting" or ("selecting %s, after %s"):format(tostring(listed), tostring(after))
        end,
        parts = function()
            local before = first.AchievementsFrame.ScrollBox:GetDataProvider()
            Select(other, y)
            return first.AchievementsFrame.ScrollBox:GetDataProvider() == before and "left alone" or "drawn by the other"
        end,
        ["merged-names"] = function()
            Select(other, merged)
            other.Draw()
            local list = Achievements(other)
            local achievement = list[#list] -- the merged ones come after the category's own
            local name = other.DrawRow(achievement).MergedCategory
            assert(name, "the row of a merged achievement has no name of its category")
            third.Tab(elsewhere)
            return other.DrawRow(achievement).MergedCategory == name and "kept" or "changed"
        end,
        ["row-under-mouse"] = function()
            local shown = 0
            Select(other, y)
            other.Draw()
            assert(#Achievements(other) > 0, "no rows for the mouse to be on")
            other.AchievementsFrame:SetHighlightedButton({ ShowTooltip = function() shown = shown + 1 end })
            third.AchievementsFrame:SetHighlightedButton({ ShowTooltip = model.Nothing })
            third.AchievementsFrame:ClearHighlightedButton()
            other.AchievementsFrame:Update()
            other.AchievementsFrame:ClearHighlightedButton()
            return shown == 1 and "kept" or "changed"
        end,
        ["list-border"] = function()
            local summary, calendar = model.SmallList(world), model.SmallList(world)
            local ids = { x.Achievements[1].Id }
            summary:Update(ids, true)
            calendar:AlwaysHideBorder()
            calendar:Update(ids)
            summary:Update({}, true)
            summary:Update(ids, true)
            local function State(list) return list.Border:IsShown() and "shown" or "hidden" end
            return ("summary %s, calendar %s"):format(State(summary), State(calendar))
        end,
        ["list-redraw"] = function()
            local summary, calendar = model.SmallList(world), model.SmallList(world)
            local achievement = x.Achievements[1]
            summary:Update({ achievement.Id }, true)
            local before = summary.DrawRow(achievement)
            calendar:Update({ achievement.Id })
            return before and summary.DrawRow(achievement) == before and "kept" or "changed"
        end,
        ["open-tab"] = function()
            local agree = true
            local function Look()
                local tab = addon.Windows.Today.Tab
                local button = addon.Gui.SelectedTab
                agree = agree and (button and button.Index) == (tab and tab.Name)
            end
            for _, act in ipairs({ function() first.Tab(elsewhere) end, function() env.KrowiAF_SelectCategory(x) end, function() other.Tab(elsewhere) end }) do
                act()
                Look()
            end
            return agree and addon.Windows.Today.Tab.Name == home and other.State.Tab.Name == elsewhere and "agree" or "differ"
        end,
        watchers = function()
            local told = {}
            local entries = addon.Slots.SelectionWatchers.Entries
            addon.Slots.SelectionWatchers.Entries = { { OnSelected = function(_, window) told[#told + 1] = window end } }
            local ok, problem = pcall(function()
                Select(other, x)
                other.Draw()
                other.AchievementsFrame.ScrollBox.FindFrame = function() return { Update = model.Nothing, GetHeight = function() return 0 end } end
                rawset(env, "SetFocusedAchievement", model.Nothing)
                other.AchievementsFrame.SelectionBehavior:SelectElementData(Achievements(other)[1])
            end)
            other.AchievementsFrame.ScrollBox.FindFrame = model.Nothing
            addon.Slots.SelectionWatchers.Entries = entries
            assert(ok, problem)
            assert(other.State.Tab.SelectedAchievement, "the other window selected nothing")
            return #told == 0 and "not told" or told[#told] == other.State and "told, with the other window" or "told of another window"
        end,
        ["summary-bars"] = function() return other.Bar ~= third.Bar and "kept" or "changed" end,
        ["menu-of-a-row"] = function()
            local goTo
            for _, section in ipairs(addon.Gui.RightClickMenu.AchievementMenu.Sections) do goTo = goTo or section.Sections and section end
            Select(other, y)
            local achievement -- one Go to has nothing else to say about
            for _, candidate in ipairs(x.Achievements) do
                if candidate.Category == x and not goTo:CheckAdd(candidate, { Window = other.State }) then achievement = candidate break end
            end
            assert(achievement, "every achievement of the category has another line in Go to")
            local function Lines(caller)
                if not goTo:CheckAdd(achievement, caller) then return "none" end
                local titles = {}
                local builder = setmetatable({ CreateTitle = function(_, _, text) titles[#titles + 1] = text end }, { __index = function() return model.Nothing end })
                goTo:Add({}, achievement, builder, caller)
                return #titles == 1 and titles[1] == x:GetPath() and "own category" or table.concat(titles, ", ")
            end
            local add = addon.Gui.RightClickMenu.AchievementMenu.AddGoToAchievementLine
            addon.Gui.RightClickMenu.AchievementMenu.AddGoToAchievementLine = model.Nothing
            x.IsCurrentZone = true
            local ok, got = pcall(function()
                return ("first: %s, other: %s, no window: %s"):format(Lines({ Window = addon.Windows.Today }), Lines({ Window = other.State }), Lines({}))
            end)
            x.IsCurrentZone = nil
            addon.Gui.RightClickMenu.AchievementMenu.AddGoToAchievementLine = add
            return ok and got or error(got, 0)
        end,
        ["popout-loads-blizzards"] = function()
            local load = rawget(env.C_AddOns, "LoadAddOn")
            rawset(env.C_AddOns, "LoadAddOn", function(name) error("loads " .. name, 0) end) -- stops there: no popout to make in the model
            local _, got = pcall(addon.Gui.AchievementPopout.Open, addon.Gui.AchievementPopout, x.Achievements[1])
            rawset(env.C_AddOns, "LoadAddOn", load)
            return got == "loads Blizzard_AchievementUI" and "loaded first" or tostring(got)
        end,
        ["follow-first"] = function() return Follow(first) end,
        ["follow-other"] = function() return Follow(other) end,
    }
    -- The window that has the category open after act(), which is not told which one it should be
    local function GoesTo(act, category)
        Select(other, x)
        act()
        local function Open(state) return state and state.SelectedCategory == category end
        local inFirst, inOther = Open(first.Selection.Tab()), Open(other.State.Tab)
        if inFirst == inOther then return inFirst and "goes there in both" or "goes nowhere" end
        return inFirst and "goes there in the first" or "goes there in the other"
    end
    local ofY
    for _, achievement in ipairs(y.Achievements) do ofY = ofY or achievement.Category == y and achievement end
    rawset(env, "IsModifierKeyDown", function() return false end)
    local mainBox = model.TodaysPart(world, "SearchBox", "KrowiAF_SearchBoxFrame", model.SearchBox(world))
    rawset(env, "KrowiAF_SearchResultsFrame", mainBox.ResultsFrame)
    local function ChildOf(parent, child)
        child.GetParent = function() return parent end
        return child
    end
    local clicks = {
        ["summary-click"] = function()
            local button = other.Bar.Button
            button.Category = y
            button.OnClick(button)
        end,
        ["latest-click"] = function() env.KrowiAF_AchievementButtonLightMixin.OnClick(other.DrawLatest(ofY), "LeftButton") end,
        ["calendar-click"] = function()
            local row = { Achievement = ofY, Update = model.Nothing }
            model.SmallList(world).ScrollView.initialize(row, ofY)
            env.KrowiAF_AchievementButtonLightMixin.OnClick(row, "LeftButton")
        end,
        ["objectives-click"] = function()
            env.KrowiAF_AchievementsObjectivesOtherAchievementMixin.OnClick(ChildOf(other.State.Objectives, { Id = ofY.Id }), "LeftButton")
        end,
        ["preview-click"] = function()
            env.KrowiAF_SearchPreviewButtonMixin.OnClick(ChildOf(other.State.SearchBox.PreviewContainer, { Achievement = ofY }))
        end,
        ["result-click"] = function() env.KrowiAF_SearchResultsButtonMixin.OnClick(other.DrawResult(ofY)) end
    }
    for name, click in next, clicks do
        steps[name] = function() return GoesTo(click, y) end
    end
    steps["category-click"] = function() -- a top category, which both windows list
        local top = y:GetTopLevel()
        return GoesTo(function() env.KrowiAF_CategoryButtonMixin.OnClick(other.DrawCategory(top)) end, top)
    end
    steps["all-results-click"] = function()
        Select(other, x)
        mainBox.Results, other.State.SearchBox.Results = { ofY }, { ofY }
        env.KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin.OnClick(ChildOf(other.State.SearchBox.PreviewContainer, {}))
        local function Open(state) return state.SelectedCategory.Name == addon.L["Search Results"] .. " (query)" end
        local inFirst, inOther = Open(first.Selection.Tab()), Open(other.State.Tab)
        if inFirst == inOther then return inFirst and "goes there in both" or "goes nowhere" end
        return inFirst and "goes there in the first" or "goes there in the other"
    end
    steps["row-click"] = function()
        Select(other, y)
        env.KrowiAF_SelectCategory(y)
        env.KrowiAF_AchievementButtonMixin.OnClick(other.DrawRow(ofY), "LeftButton")
        local inFirst, inOther = first.Selection.Tab().SelectedAchievement == ofY, other.State.Tab.SelectedAchievement == ofY
        if inFirst == inOther then return inFirst and "selected in both" or "not selected" end
        return inFirst and "selected in the first" or "selected in the other"
    end
    steps["row-hover"] = function()
        Select(other, y)
        local row = other.DrawRow(ofY)
        row.ShowTooltip, row.Highlight = model.Nothing, { Show = model.Nothing }
        first.AchievementsFrame:ClearHighlightedButton()
        other.AchievementsFrame:ClearHighlightedButton()
        env.KrowiAF_AchievementButtonMixin.OnEnter(row)
        local got = other.AchievementsFrame.HighlightedButton == row and "in the other" or first.AchievementsFrame.HighlightedButton == row and "in the first" or "nowhere"
        first.AchievementsFrame:ClearHighlightedButton()
        other.AchievementsFrame:ClearHighlightedButton()
        return got
    end
    -- objectives that are being laid out answer with the height of the last time, which here says whose they are
    steps["row-objectives"] = function()
        local row = other.DrawRow(ofY)
        rawset(env.KrowiAF_AchievementsObjectives, "LastHeight", "the first's")
        rawset(other.State.Objectives, "LastHeight", "the other's")
        return env.KrowiAF_AchievementButtonMixin.DisplayObjectives(row)
    end
    steps["side-panel"] = function()
        local list = addon.Gui.GetOwnerWindow(ChildOf(other.AchievementsFrame, other.DrawRow(ofY)))
        return list == other.AchievementsFrame and "the other" or list == first.AchievementsFrame and "the first" or "no window"
    end
    local errorAt = #world.Ctx.Errors
    for _, scenario in ipairs(windowsScenarios) do
        local ok, got = pcall(function()
            Fresh()
            return steps[scenario.Name]()
        end)
        if not ok then got = "error " .. tostring(got) end
        local status, targetMet = got == scenario.Recorded and "PASS" or "FAIL", got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("windows/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    for i = errorAt + 1, #world.Ctx.Errors do
        results[#results + 1] = { Name = "errorhandler", Status = "FAIL", TargetMet = false, Line = "windows/errorhandler: FAIL " .. world.Ctx.Errors[i] }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end
-- What reached the error handler of the shared options load (ctx.Errors) after the given count, as FAIL lines of the
-- suite that ran then: Krowi_Options 2 sends an addon's errors there and goes on (docs/work/2026-11-05-contract-and-errors
-- in Krowi_Options), so without these lines such an error would pass unseen. options and help share the load
-- (options-env.Get), so each counts from its own start.
local function HandlerErrors(ctx, from, suite, results)
    for errorAt = from + 1, #ctx.Errors do
        results[#results + 1] = { Name = "errorhandler", Status = "FAIL", TargetMet = false, Line = suite .. "/errorhandler: FAIL " .. ctx.Errors[errorAt] }
    end
end

-- The whole addon loaded the way the game loads it (options-env.lua), so the options window's model reads the real
-- AceConfig tables with every injection and plugin. A load or step error of that load is a FAIL line of its own: a
-- regression suite must not pass while options are missing.
suites.options = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local ctx = optionsEnv.Get(root, c.client)
    local results = {}
    for errorAt = 1, ctx.LoadErrorCount do
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "options/load: FAIL " .. ctx.Errors[errorAt] }
    end
    local loaded = #ctx.Errors
    local env, addon = ctx.env, ctx.addon
    addon.Tests = addon.Tests or { Suites = {}, Ready = {}, Async = {} }
    addon.Tests.NewInstall = ctx.NewInstall -- what the load, as a new install, did to Y (y-on-new-install)
    local chunk = assert(loadstring(readFile(root .. "/Tests/Options.lua"), "@Tests/Options.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    for _, r in ipairs(addon.Tests.Options.Run()) do results[#results + 1] = r end
    local observations = addon.Tests.Options.Observations()
    HandlerErrors(ctx, loaded, "options", results)
    return results, "Tests/Options.lua", observations
end

-- A frame of the map route's model below: the frame model above with the methods it lacks, and, as in the game, nil for
-- a field nobody set, so the route's own fields (Owner, Close, ReleasePending) and its probes for a method a client
-- lacks (HasAnyForbiddenAspects) read as they do there; calling a method neither has errors at the route's line
local function MapRouteFrame(name, parent, methods)
    local frame = NewFrame(name, parent)
    return setmetatable(frame, { __index = function(_, k) return methods[k] or Frame[k] end })
end

-- The Maps help's map route (Features/WorldMapButton/ShowMe.lua, docs/work/2026-11-07-settings-panel-taint) on a whole-addon
-- load of its own (options-env.lua's New), so the shared load stays as the other scenarios read it. Its models are
-- installed before ShowMe.lua runs again on that load and wires its page, so whatever it hooks finds them:
--   SettingsPanel and GameMenuFrame: Blizzard's Settings window and the game menu, shown and hidden only through
--     SetWindows, which runs their OnShow and OnHide scripts and hooks as the game does (Settings hides before the menu
--     shows, as closing Settings goes back to the menu); nothing else of them is modelled
--   the minimap's map button the route clicks through (Retail: MinimapCluster.ZoneTextButton, Mists:
--     MiniMapWorldMapButton): not forbidden, visible, an OnClick, no access constraints
--   UnitAffectingCombat false (the load's stub would answer truthy), UIParent at scale 1
--   CreateFrame from SecureActionButtonTemplate: the see-through secure button, kept so Laid can read it
--   the owner, the pane's Show me button: placed (left 100, bottom 50, 120 x 22, scale 1) and shown
-- Laid: the secure button exists, is shown and placed (ReleaseMapButton hides it and clears its points).
local function MapRouteModel(optionsEnv, client, isRetail)
    local ctx = optionsEnv.New(root, client)
    local env, addon = ctx.env, ctx.addon
    local uiParent = MapRouteFrame("UIParent", nil, { GetEffectiveScale = function() return 1 end })
    uiParent.shown = true
    rawset(env, "UIParent", uiParent)
    rawset(env, "UnitAffectingCombat", function() return false end)
    local settingsPanel = MapRouteFrame("SettingsPanel", nil, {})
    local gameMenu = MapRouteFrame("GameMenuFrame", nil, {})
    rawset(env, "SettingsPanel", settingsPanel)
    rawset(env, "GameMenuFrame", gameMenu)
    local delegateName = isRetail and "MinimapCluster.ZoneTextButton" or "MiniMapWorldMapButton"
    local delegate = MapRouteFrame(isRetail and nil or delegateName, nil, {
        IsForbidden = function() return false end,
        HasAccessConstraints = function() return false end,
        HasAnyForbiddenAspects = function() return false end,
        GetDebugName = function() return delegateName end,
    })
    delegate.shown = true
    delegate:SetScript("OnClick", function() end)
    if isRetail then
        rawset(env, "MinimapCluster", { ZoneTextButton = delegate })
    else
        rawset(env, "MiniMapWorldMapButton", delegate)
    end
    local secure
    -- Where SetPoint placed it, for the route's debug line: PlaceOver sets one point on UIParent with x and y
    local function Placed(frame)
        local _, _, _, x, y = frame:GetPoint(1)
        return x, y
    end
    local secureMethods = {
        SetAttribute = function(self, key, value) rawset(self, "_attr_" .. tostring(key), value) end,
        GetAttribute = function(self, key) return rawget(self, "_attr_" .. tostring(key)) end,
        RegisterForClicks = function() end,
        UnregisterAllEvents = function() end,
        GetLeft = function(self) return (Placed(self)) end,
        GetBottom = function(self) return select(2, Placed(self)) end,
        GetEffectiveScale = function() return 1 end,
        GetDebugName = function() return "the map route's secure button" end,
        CreateTexture = function(self)
            local texture = MapRouteFrame(nil, self, { SetColorTexture = function() end })
            texture.shown = true
            return texture
        end,
    }
    local createFrame = env.CreateFrame
    rawset(env, "CreateFrame", function(kind, name, parent, template)
        if template == "SecureActionButtonTemplate" then
            secure = MapRouteFrame(name, parent, secureMethods)
            return secure
        end
        return createFrame(kind, name, parent, template)
    end)
    local chunk = assert(loadstring(readFile(root .. "/Features/WorldMapButton/ShowMe.lua"), "@Features/WorldMapButton/ShowMe.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    addon.WorldMapButton.AttachShowMe(addon.Options.Window.Help.maps) -- as the registry does for the started feature
    local owner = MapRouteFrame(nil, nil, {
        GetLeft = function() return 100 end,
        GetBottom = function() return 50 end,
        GetEffectiveScale = function() return 1 end,
        LockHighlight = function() end,
        UnlockHighlight = function() end,
        GetDebugName = function() return "the pane's Show me button" end,
    })
    owner.shown = true
    owner:SetSize(120, 22)
    local route = { Ctx = ctx, ErrorsBefore = #ctx.Errors, Owner = owner }
    route.Maps = addon.Options.Window.Help.maps
    function route.Close() end
    function route.SetWindows(settingsShown, menuShown)
        if not settingsShown then settingsPanel:Hide() end
        if not menuShown then gameMenu:Hide() end
        if settingsShown then settingsPanel:Show() end
        if menuShown then gameMenu:Show() end
    end
    function route.Laid()
        return secure ~= nil and secure:IsShown() and secure:GetPoint(1) ~= nil
    end
    return route
end

-- The help pane's content on the same whole-addon load. Here the runner can also look for each picture's file, which
-- the game cannot; a load error is the options suite's to report. headless.MapRoute builds the map route's model above
-- for the scenario that needs Blizzard's windows shown and hidden (map-showme-under-settings, headless only); an error
-- its load sends to the error handler during the scenarios is a FAIL line too.
suites.help = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local ctx = optionsEnv.Get(root, c.client)
    local before = #ctx.Errors
    local env, addon = ctx.env, ctx.addon
    addon.Tests = addon.Tests or { Suites = {}, Ready = {} }
    addon.Tests.FileExists = function(path)
        local rel = path:gsub("\\", "/"):gsub("^Interface/AddOns/Krowi_AchievementFilter/", "")
        local f = io.open(root .. "/" .. rel, "rb")
        if f then f:close() end
        return f ~= nil
    end
    local route
    local headless = {}
    function headless.MapRoute()
        route = route or MapRouteModel(optionsEnv, c.client, c.isRetail)
        return route
    end
    local chunk = assert(loadstring(readFile(root .. "/Tests/Help.lua"), "@Tests/Help.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    local results, observations = addon.Tests.Help.Run(headless), addon.Tests.Help.Observations()
    HandlerErrors(ctx, before, "help", results)
    if route then
        HandlerErrors(route.Ctx, route.ErrorsBefore, "help", results)
    end
    return results, "Tests/Help.lua", observations
end

-- The real data load of client-env.lua with Api/API.lua's select path, then the window's counting on top: Globals.lua,
-- Filters.lua (its defaults through a model of AceDB's New, which fills a profile from its defaults),
-- Data/SpecialCategories.lua (each tab's special top-level categories), Data/AchievementCache.lua
-- (addon.MarkEarnedInWindow) and Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua. Modelled (sources in
-- Tests/Earned.lua and Gui/Gui.lua): the window's tab switching by its effect on the categories frame, which shows with
-- the window when one of the addon's tabs is selected and is hidden and shown again by a tab switch
-- (gui:ToggleAchievementFrame, the tab's ShowSubFrames through the AchievementFrame_ShowSubFrame hook); the scroll box and
-- data provider; GetAchievementInfo (every registered id exists, every third one and the scenarios' two are completed);
-- no obtainable states and no current zone, which the counts read but the recount labels do not depend on.
suites.earned = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local clientEnv = assert(loadfile(scriptDir .. "/client-env.lua"))()
    local ctx = clientEnv.New(root, c.client)
    local failures = {}
    local function fail(label) return function(_, err) failures[#failures + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
    ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
    ctx:RunPipeline{ StepError = fail("step"), TaskError = fail("task") }
    assert(#failures == 0, "data load failed (run load-data.lua): " .. tostring(failures[1]))
    local env, addon = ctx.env, ctx.addon
    local completed = { [862] = true, [605] = true }
    env.GetAchievementInfo = function(id)
        if not addon.Data.Achievements[id] then return nil end
        local done = completed[id] or id % 3 == 0
        return id, "Achievement " .. id, 10, done, nil, nil, nil, "", 0, 0, "", false, done, "", false
    end
    env.GetPreviousAchievement = function() return nil end
    env.C_Map = { GetBestMapForUnit = function() return nil end }
    env.LibStub = function(name)
        assert(name == "AceDB-3.0", "LibStub " .. tostring(name) .. " is not modelled")
        return { New = function(_, _, defaults) return { profile = env.CopyTable(defaults.profile), RegisterCallback = function() end } end }
    end
    local util = addon.Util -- the Krowi_Util functions the loaded files call, as Libs/Krowi_Util/Krowi_Util.lua has them
    function util.DeepCopyTable(src, dest)
        for k, v in pairs(src) do
            if type(v) == "table" then dest[k] = {} util.DeepCopyTable(v, dest[k]) else dest[k] = v end
        end
    end
    function util.WriteNestedKeys(tbl, keys, value)
        local prev, last
        for _, k in ipairs(keys) do
            last, prev, tbl = k, tbl, tbl[k]
            if tbl == nil then tbl = {} prev[k] = tbl end
        end
        prev[last] = value
    end
    function util.TableFindKeyByValue(t, value) for k, v in next, t do if v == value then return k end end end
    function util.ConcatTables(t1, t2) if t2 then for _, e in next, t2 do table.insert(t1, e) end end return t1 end
    function util.DelayFunction(_, _, func, ...) func(...) end -- the earn refresh runs at once instead of a second later
    addon.Data.TemporaryObtainable = { GetObtainableState = function() return nil end }
    -- SavedVariables/Achievements.lua's SetWatched, by its effect on the achievement, and SavedData's Exclude, Include and ClearExcluded,
    -- which change only the saved table (not modelled)
    addon.SavedVariables = {
        Achievements = { SetWatched = function(achievement, isWatched)
            achievement.IsWatched = (isWatched or isWatched == nil) or nil
        end },
        SavedData = { Exclude = function() end, Include = function() end, ClearExcluded = function() end },
    }
    addon.Options = { db = { profile = { -- Options/Defaults.lua, the keys these files read
        Achievements = { EnableTabPriority = false },
        Categories = { WatchList = { IgnoreFilters = true } },
        Window = { MergeSmallCategoriesThreshold = 10, CategoriesFrameWidthOffset = 0 },
        ShowPlaceholdersFilter = false,
        -- Data/SpecialCategories.lua InjectDynamicOptions: on by default for the Summary on every tab and for every special
        -- category on the Specials tab; the always visible Summary keeps an all filtered tab's list from being empty
        AdjustableCategories = setmetatable({}, { __index = function(t, categoryType)
            local byTab = setmetatable({}, { __index = function(_, index) return categoryType == "Summary" or addon.TabsOrder[index] == "Specials" end })
            rawset(t, categoryType, byTab)
            return byTab
        end }),
    } } }
    addon.Tests = { Suites = {}, Ready = {} }
    for _, rel in ipairs({ "Globals.lua", "Data/Counts.lua", "Data/Changes.lua", "Filters.lua", "Data/LoadState.lua", "Data/SpecialCategories.lua", "Data/SpecialCategoryAchievements.lua",
        "Data/AchievementCache.lua", "Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua", "Tests/Earned.lua" }) do
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    addon.Filters:InjectDefaults()
    addon.Filters:Load()
    addon.SpecialCategories:Load()
    -- the load's moments as the end of the login load triggers them (Data/Data.lua), for the code that asks
    addon.LoadState.TriggerOnCategoriesLoaded()
    addon.LoadState.TriggerOnSpecialCategoriesLoaded()
    addon.LoadState.TriggerOnCacheBuilt()

    local function AddFrame(name)
        local frame = NewFrame(name, nil, true)
        rawset(env, name, frame)
        return frame
    end
    AddFrame("AchievementFrameCategories")
    AddFrame("AchievementFrameCategoriesBG")
    AddFrame("AchievementFrameWaterMark")
    AddFrame("KrowiAF_SummaryFrame")
    local achievementsFrame = AddFrame("KrowiAF_AchievementsFrame")
    for _, method in ipairs({ "ClearFullSelection", "Update", "ForceUpdate", "ShowAchievement" }) do achievementsFrame[method] = function() end end
    -- no rows here: the window's SelectAchievement ends at the list's ShowAchievement
    local categoriesFrame = AddFrame("KrowiAF_CategoriesFrame")
    for k, v in pairs(env.KrowiAF_CategoriesFrameMixin) do categoriesFrame[k] = v end
    categoriesFrame:SetScript("OnShow", categoriesFrame.OnShow)
    categoriesFrame:SetScript("OnHide", categoriesFrame.OnHide)
    addon.Changes.Listen(categoriesFrame) -- its OnLoad
    local dataProvider
    categoriesFrame.ScrollBox = {
        SetDataProvider = function(_, provider) dataProvider = provider end,
        GetDataProvider = function() return dataProvider end,
        ScrollToElementData = function() end,
        SetScrollPercentage = function() end,
    }
    env.CreateDataProvider = function()
        local provider = { elements = {} }
        function provider:Insert(element) table.insert(self.elements, element) end
        function provider:FindIndex(element) for index, e in ipairs(self.elements) do if e == element then return index end end end
        return provider
    end

    local window = { Shown = false }
    local buttons = {}
    for name, tab in pairs(addon.Tabs) do
        local button = { Index = name }
        function button:GetCategories() return addon.Tabs[self.Index].Categories end
        function button:ShowSubFrames() categoriesFrame:Hide() categoriesFrame:Show() end
        buttons[name], tab.Button = button, button
    end
    env.AchievementFrame = { Header = { Points = { SetText = function() end } } }
    addon.Gui = {}
    local selection = loadSelection(root, env, addon)
    for _, name in ipairs({ "CategoriesFrame", "AchievementsFrame", "SummaryFrame" }) do addon.Windows.Today:AddPart(name, env["KrowiAF_" .. name]) end
    for name, tab in pairs(addon.Tabs) do selection.Tab(name).SelectedCategory = tab.Categories and tab.Categories[1] end
    function addon.Gui:ToggleAchievementFrame(_, tabName)
        if not window.Shown then
            window.Shown = true
            if self.SelectedTab then categoriesFrame:Show() end
        end
        local button = buttons[tabName]
        if self.SelectedTab ~= button then
            selection.SetOpen(tabName)
            button:ShowSubFrames()
        end
    end

    local headless = {}
    function headless.IsRetail() return c.isRetail end
    function headless.Setup() return true end
    function headless.CloseWindow()
        window.Shown = false
        categoriesFrame:Hide()
    end
    function headless.Select(id) env.KrowiAF_SelectAchievementFromID(id) end -- what the addon's AchievementFrame_SelectAchievement calls for a known achievement
    function headless.SetCompleted(id, done) completed[id] = done end -- a real earn, which the game cannot fake
    function headless.Teardown() end
    local observations = {}
    -- a redraw that stops reaches the error handler (Data/Changes.lua); the scenario's own is expected, any other fails
    local handled = {}
    env.CallErrorHandler = function(err)
        if not tostring(err):find(addon.Tests.Earned.StoppedRedraw, 1, true) then handled[#handled + 1] = tostring(err) end
        return err
    end
    local results = addon.Tests.Earned.Run(headless, observations)
    for _, err in ipairs(handled) do
        results[#results + 1] = { Name = "errorhandler", Status = "FAIL", TargetMet = false, Line = "earned/errorhandler: FAIL " .. err }
    end
    return results, "Tests/Earned.lua", observations
end

-- The Zygor Guides Viewer plugin (Plugins/ZygorGuidesViewer.lua), the plugin API (Api/PluginsApi.lua) and the addon's
-- ADDON_LOADED wiring (Krowi_AchievementFilter.lua) real; everything else that wiring calls is the runner's addon stub.
-- Against a model of:
--   Zygor 9.6's achievement module (Code-Retail/Achievement.lua): IconSetup fills AvailGuides and makes the icon pool
--     Zygor shares (CreateFramePool, Blizzard_SharedXMLBase/Pools.lua), ScheduleTimer runs on a later frame, and
--     Zygor's own post-hook on ToggleAchievementFrame runs IconSetup
--   Blizzard's ToggleAchievementFrame (Blizzard_AchievementUI_Bootstrap.lua): it loads Blizzard_AchievementUI, whose
--     ADDON_LOADED reaches the plugin API's event frame first, while the addon has not made its list yet (the order of
--     two event frames is not defined), then the addon's handler, which makes the list; the window then shows Blizzard's
--     own tab
--   the addon's window: a click on one of its tabs, or its toggle, draws the list inside the call, as ShowSubFrames
--     does: the list shows, its rows get their achievements and its ScrollBox updates (the data provider, the scroll);
--     the selected row grows, so the list updates once more on a later frame (ScrollUtil.AddResizableChildrenBehavior,
--     which AchievementsFrameMixin.lua adds, queues a full update when a row changes size; in game, 2026-10-26, a hook
--     put in after the toggle got the icons drawn that way)
suites.plugins = function(c)
    local env, addon = c.env, c.addon
    if not c.isRetail then
        -- Mists with its own Zygor on, the case the plugin's gate must tell apart: ZygorGuidesViewerClassicTBC loaded, Retail's
        -- ZygorGuidesViewer not, and ZGV.Achievement as its Code-MOP/Achievement.lua sets it (an empty AvailGuides and an
        -- IconSetup, so only the addon's name keeps the gate shut). The real plugin API and plugin answer.
        env.C_AddOns = { IsAddOnLoaded = function(name) return name == "ZygorGuidesViewerClassicTBC" end }
        env.ZGV = { Achievement = { Icons = {}, AvailGuides = {}, IconSetup = function() end } }
        env.KrowiAF = {}
        c.loadAddonFile("Api/PluginsApi.lua")
        c.loadAddonFile("Plugins/ZygorGuidesViewer.lua")
        c.loadAddonFile("Tests/Plugins.lua")
        local results, observations = nil, {}
        addon.Tests.Plugins.Run(addon.Tests.Plugins.GameEnv, observations, function(r) results = r end)
        return results, "Tests/Plugins.lua", observations
    end
    c.frames.lenient = true -- the plugin reads row fields that can be nil, as the game allows
    local hookFunction = env.hooksecurefunc -- the shared model only records hooks on a table's method; Zygor's plugin needs them
    env.hooksecurefunc = function(target, key, hook)
        if type(target) ~= "table" then
            return hookFunction(target, key)
        end
        local original = target[key]
        target[key] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end
    local timers = {}
    local function RunTimers()
        while #timers > 0 do table.remove(timers, 1)() end
    end

    env.CreateFramePool = function(_, _, template)
        local active, free = {}, {}
        return {
            Acquire = function()
                local icon = table.remove(free) or env.CreateFrame("Button", nil, nil, template)
                icon.SetParent = function(self, parent) rawset(self, "parent", parent) end
                active[icon] = true
                return icon
            end,
            ReleaseAll = function()
                for icon in pairs(active) do
                    icon:Hide()
                    free[#free + 1] = icon
                end
                active = {}
            end,
            EnumerateActive = function() return pairs(active) end,
        }
    end
    env.C_AddOns = { IsAddOnLoaded = function(name) return name == "ZygorGuidesViewer" end } -- Retail's Zygor, the one the plugin serves
    local guides = { [40622] = true, [40623] = true } -- the achievements with a Zygor guide in the model
    env.ZGV = {
        Achievement = {
            AvailGuides = {},
            IconSetup = function(self)
                if self.loaded then return end
                for id in pairs(guides) do self.AvailGuides[id] = { title = "Guide " .. id } end
                env.ZGV.SearchIconPool = env.ZGV.SearchIconPool or env.CreateFramePool("BUTTON", nil, "ZygorSearchButton")
                self.loaded = true
            end,
        },
        ScheduleTimer = function(_, fn) timers[#timers + 1] = fn end,
        L = { achieveframe_button = "Click to load the guide for the '%s' achievement." },
    }

    env.KrowiAF = {}
    local createFrame, pluginEvents = env.CreateFrame, nil
    env.CreateFrame = function(...) -- the plugin API's event frame is a local of its file
        local frame = createFrame(...)
        pluginEvents = pluginEvents or frame
        return frame
    end
    c.loadAddonFile("Api/PluginsApi.lua")
    env.CreateFrame = createFrame
    c.loadAddonFile("Plugins/ZygorGuidesViewer.lua")
    c.loadAddonFile("Krowi_AchievementFilter.lua")
    c.loadAddonFile("Tests/Plugins.lua")

    local list, rows = nil, {}
    local function LoadAchievementUI()
        if env.AchievementFrame then return end
        pluginEvents:RunScript("OnEvent", "ADDON_LOADED", "Blizzard_AchievementUI")
        local window = env.CreateFrame("Frame", "AchievementFrame", env.UIParent)
        list = env.CreateFrame("Frame", "KrowiAF_AchievementsFrame", window) -- what the addon's LoadWithBlizzard_AchievementUI makes
        list.ScrollBox = { Update = function() end }
        list.ScrollView = { frames = rows, GetFrames = function(self) return self.frames end }
        for n = 1, 6 do
            local row = env.CreateFrame("Button", nil, list)
            row.Header = row:CreateFontString()
            row.Shield = env.CreateFrame("Frame", nil, row)
            row.shown = true
            rows[n] = row
        end
        rows[7] = env.CreateFrame("Frame", nil, list) -- a merged category's header: no achievement, Header or Shield
        rows[7].IsHeader = true
        rows[7].shown = true
        env.KrowiAF_SpecialFrame:RunScript("OnEvent", "ADDON_LOADED", "Blizzard_AchievementUI")
    end
    local function DrawList(picked)
        list:Show()
        for n, row in ipairs(rows) do
            if not row.IsHeader then
                local id = n == 3 and picked.Id or 100 + n
                row.Achievement = { Id = id }
                row.Header:SetText("Achievement " .. id)
            end
        end
        list.ScrollBox:Update() -- the new data provider
        list.ScrollBox:Update() -- the scroll to the selected achievement
        timers[#timers + 1] = function() list.ScrollBox:Update() end -- the full update the grown row queued
    end
    env.ToggleAchievementFrame = function()
        LoadAchievementUI()
        env.AchievementFrame:Show() -- on Blizzard's own Achievements tab; the addon's list stays hidden
    end
    local pending
    env.KrowiAF_ToggleAchievementFrame = function()
        LoadAchievementUI()
        env.AchievementFrame:Show()
        DrawList(pending)
    end

    -- Zygor loads after the addon (alphabetically), then its startup hooks Blizzard's toggle
    pluginEvents:RunScript("OnEvent", "ADDON_LOADED", "ZygorGuidesViewer")
    env.KrowiAF_SpecialFrame:RunScript("OnEvent", "ADDON_LOADED", "ZygorGuidesViewer")
    env.hooksecurefunc("ToggleAchievementFrame", function() env.ZGV.Achievement:IconSetup() end)

    local picks = { Expansions = 40622, Achievements = 40623 }
    local headless = {}
    function headless.IsRetail() return true end
    function headless.Setup() return true end
    function headless.OpenWithBlizzardBinding() env.ToggleAchievementFrame() end
    function headless.PickAchievement(tabName) return { Id = picks[tabName] } end
    function headless.ClickTab(_, picked) DrawList(picked) end
    function headless.CloseWindow()
        if env.AchievementFrame then env.AchievementFrame:Hide() end
    end
    function headless.ToggleWithAddonBinding(tabName, picked)
        pending = picked
        env.KrowiAF_ToggleAchievementFrame("Krowi_AchievementFilter", tabName)
    end
    function headless.After(_, fn)
        RunTimers()
        fn()
    end
    function headless.Teardown() end
    local results, observations = nil, {}
    addon.Tests.Plugins.Run(headless, observations, function(r) results = r end)
    return results, "Tests/Plugins.lua", observations
end

-------------------------------------------------------------------------------------------------
-- Blizzard's alert frames, for the popups suite: AlertContainerMixin, the queued and externally anchored sub-systems,
-- the frame pool and AlertFrame itself, after Blizzard_FrameXML/Mainline/AlertFrames.lua and Classic/AlertFrames.lua
-- (wow-ui-source) and Blizzard_SharedXMLBase/Pools.lua. Left out: coalescing, animations (an alert stays shown until
-- it is hidden), justification, the full-screen frame. Frames keep their points as the game does, one per anchor point,
-- so a SetPoint on a point already set moves it. Retail's login wait (EventUtil.ContinueAfterAllEvents, the last flag a
-- frame later through C_Timer.After) and Classic's (VARIABLES_LOADED and PLAYER_ENTERING_WORLD through OnEvent) are both
-- released by FireLogin, which a suite calls after the addon's load, as the game fires them after ADDON_LOADED.
-------------------------------------------------------------------------------------------------
local function InstallAlertModel(env, isRetail)
    local model = { Blizzard = {}, LoginCallbacks = {}, EventFrames = {} }

    local ModelFrame = {}
    -- the child regions of the addon's alert template (Features/EventReminders/AlertFrame/AlertFrame.xml) that its mixin
    -- touches; calls on them do nothing. Any other field the code reads is nil, as on a frame the game has not given it
    local templateRegions = { Icon = true, Name = true, Unlocked = true, Background = true, glow = true, shine = true }
    local modelFrameMt = { __index = function(self, k)
        local method = ModelFrame[k]
        if method ~= nil then return method end
        local mixin = rawget(self, "_mixin")
        if not mixin then return nil end
        if mixin[k] ~= nil then return mixin[k] end
        if not templateRegions[k] then return nil end
        local child = Stub(tostring(rawget(self, "_name")) .. "." .. tostring(k))
        rawset(self, k, child)
        return child
    end }
    local function NewModelFrame(name, parent)
        return setmetatable({ _name = name, _parent = parent, _shown = false, _points = {}, _scripts = {}, _events = {} }, modelFrameMt)
    end
    model.NewFrame = NewModelFrame
    function ModelFrame:GetName() return rawget(self, "_name") end
    function ModelFrame:GetParent() return rawget(self, "_parent") end
    function ModelFrame:SetParent(parent) rawset(self, "_parent", parent) end
    -- whether frame hangs, through any of its points, on target
    local function DependsOn(frame, target, seen)
        if frame == target then return true end
        local points = type(frame) == "table" and rawget(frame, "_points")
        if not points or seen[frame] then return false end
        seen[frame] = true
        for _, p in ipairs(points) do
            if DependsOn(p[2], target, seen) then return true end
        end
        return false
    end
    function ModelFrame:SetPoint(point, relativeTo, relativePoint, x, y)
        if type(relativeTo) == "number" then relativeTo, relativePoint, x, y = nil, nil, relativeTo, relativePoint end
        relativeTo = relativeTo or rawget(self, "_parent")
        if relativeTo and DependsOn(relativeTo, self, {}) then
            error("Cannot anchor to a region dependent on it", 2) -- as the game refuses a loop
        end
        local entry = { point, relativeTo, relativePoint or point, x or 0, y or 0 }
        local points = rawget(self, "_points")
        for index, existing in ipairs(points) do
            if existing[1] == point then points[index] = entry return end
        end
        points[#points + 1] = entry
    end
    function ModelFrame:SetAllPoints(relativeTo)
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", relativeTo, "TOPLEFT", 0, 0)
        self:SetPoint("BOTTOMRIGHT", relativeTo, "BOTTOMRIGHT", 0, 0)
    end
    function ModelFrame:ClearAllPoints() rawset(self, "_points", {}) end
    function ModelFrame:GetNumPoints() return #rawget(self, "_points") end
    function ModelFrame:GetPoint(index)
        local p = rawget(self, "_points")[index or 1]
        if p then return p[1], p[2], p[3], p[4], p[5] end
    end
    function ModelFrame:Show()
        if rawget(self, "_shown") then return end
        rawset(self, "_shown", true)
        if self._scripts.OnShow then self._scripts.OnShow(self) end
    end
    function ModelFrame:Hide()
        if not rawget(self, "_shown") then return end
        rawset(self, "_shown", false)
        if self._scripts.OnHide then self._scripts.OnHide(self) end
    end
    function ModelFrame:IsShown() return rawget(self, "_shown") end
    function ModelFrame:SetShown(shown) if shown then self:Show() else self:Hide() end end
    function ModelFrame:SetScript(kind, fn) self._scripts[kind] = fn end
    function ModelFrame:GetScript(kind) return self._scripts[kind] end
    function ModelFrame:HookScript(kind, fn)
        local before = self._scripts[kind]
        self._scripts[kind] = function(...) if before then before(...) end fn(...) end
    end
    function ModelFrame:RegisterEvent(event) self._events[event] = true model.EventFrames[self] = true end
    function ModelFrame:UnregisterEvent(event) self._events[event] = nil end
    function ModelFrame:SetSize(width, height) rawset(self, "_width", width) rawset(self, "_height", height) end
    function ModelFrame:GetHeight() return rawget(self, "_height") or 0 end
    function ModelFrame:GetWidth() return rawget(self, "_width") or 0 end
    function ModelFrame:SetFrameStrata(strata) rawset(self, "_strata", strata) end
    function ModelFrame:IsMouseOver() return false end
    function ModelFrame:SetAlertContainer(container) rawset(self, "_container", container) end -- the ContainedAlertFrame intrinsic
    function ModelFrame:GetAlertContainer() return rawget(self, "_container") end

    local UIParent = NewModelFrame("UIParent")
    UIParent._shown = true
    rawset(env, "UIParent", UIParent)
    rawset(env, "CreateFrame", function(_, name, parent)
        local frame = NewModelFrame(name, parent)
        if name then rawset(env, name, frame) end
        return frame
    end)

    -- Pools.lua: Acquire, Release (reset, then reclaim), EnumerateActive (pairs over the active objects)
    function env.Pool_HideAndClearAnchors(_, region)
        region:Hide()
        region:ClearAllPoints()
    end
    -- The game's pools enumerate with pairs, so their order can change from one pass to the next (a rehash when an object
    -- is added); the model keeps the order the objects came in, and model.Reversed turns it around for a scenario
    function env.CreateFramePool(_, parent, template, resetFunc)
        local pool = { activeObjects = {}, inactiveObjects = {}, activeObjectCount = 0, order = {} }
        function pool:Acquire()
            local object = table.remove(self.inactiveObjects)
            local new = object == nil
            if new then
                object = NewModelFrame(nil, parent)
                rawset(object, "_mixin", template and model.Templates[template])
                object:SetSize(300, template and model.TemplateHeights[template] or 64)
                resetFunc(self, object, new)
            end
            self.activeObjects[object] = true
            self.activeObjectCount = self.activeObjectCount + 1
            table.insert(self.order, object)
            return object, new
        end
        function pool:Release(object)
            local active = self.activeObjects[object] ~= nil
            if active then
                resetFunc(self, object)
                table.insert(self.inactiveObjects, object)
                self.activeObjects[object] = nil
                self.activeObjectCount = self.activeObjectCount - 1
                for index, o in ipairs(self.order) do
                    if o == object then table.remove(self.order, index) break end
                end
            end
            return active
        end
        function pool:EnumerateActive()
            local list, n = {}, #self.order
            for index = 1, n do list[index] = self.order[model.Reversed and n + 1 - index or index] end
            local index = 0
            return function()
                index = index + 1
                if list[index] then return list[index], true end
            end
        end
        function pool:GetNumActive() return self.activeObjectCount end
        return pool
    end
    -- the toast heights of AlertFrameSystems.xml's templates the model uses; the addon's own come from its XML (64 otherwise)
    model.TemplateHeights = { AchievementAlertFrameTemplate = 88, LootWonAlertFrameTemplate = 96 }
    model.Templates = {} -- template name -> the mixin its frames get; the addon's alert templates use its alert frame mixin
    setmetatable(model.Templates, { __index = function(_, name)
        if type(name) == "string" and name:match("^KrowiAF_EventReminderAlertFrame") then return rawget(env, "KrowiAF_EventReminderAlertFrameMixin") end
    end })

    function env.AlertFrame_ShowNewAlert(frame) frame:Show() end

    local Contained = {}
    function Contained:OnLoad(containedAlertFrame) self:ContainFrame(containedAlertFrame) end
    function Contained:ContainFrame(containedAlertFrame) containedAlertFrame:SetAlertContainer(self:GetAlertContainer()) end
    function Contained:SetAlertContainer(alertContainer) self.alertContainer = alertContainer end
    function Contained:GetAlertContainer() return self.alertContainer end

    local External = env.Mixin({}, Contained)
    function External:OnLoad(anchorFrame)
        Contained.OnLoad(self, anchorFrame)
        self.anchorFrame = anchorFrame
    end
    function External:AdjustAnchors(relativeAlert)
        if self.anchorFrame:IsShown() then return self.anchorFrame end
        return relativeAlert
    end
    function External:CheckQueuedAlerts() end

    local Queue = env.Mixin({}, Contained)
    function env.OnPooledAlertFrameQueueReset(framePool, frame)
        env.Pool_HideAndClearAnchors(framePool, frame)
        if frame.queue and not frame.queue:CheckQueuedAlerts() then
            frame.queue:GetAlertContainer():UpdateAnchors()
        end
    end
    function env.OnPooledAlertFrameQueueHide(frame) frame.queue:OnFrameHide(frame) end
    function Queue:OnLoad(alertFrameTemplate, setUpFunction, maxAlerts, maxQueue)
        self.alertFramePool = env.CreateFramePool("ContainedAlertFrame", UIParent, alertFrameTemplate, env.OnPooledAlertFrameQueueReset)
        self.setUpFunction = setUpFunction
        self.maxAlerts = maxAlerts or 2
        self.maxQueue = maxQueue or 6
    end
    function Queue:SetAlwaysReplace(alwaysReplace) self.alwaysReplace = alwaysReplace end
    function Queue:ShouldAlwaysReplace() return self.alwaysReplace end
    function Queue:OnFrameHide(frame)
        self.alertFramePool:Release(frame)
        if frame.OnRelease then frame:OnRelease() end
    end
    function Queue:AddAlert(...)
        if self:CanShowMore() then
            self:ShowAlert(...)
            return true
        elseif self:CanQueueMore() then
            self:QueueAlert(...)
            return true
        end
        return false
    end
    function Queue:ShowAlert(...)
        local alertFrame, isNew = self.alertFramePool:Acquire()
        if isNew then
            self:ContainFrame(alertFrame)
            alertFrame.queue = self
            alertFrame:SetScript("OnHide", env.OnPooledAlertFrameQueueHide)
        end
        if self.setUpFunction then
            local result = self.setUpFunction(alertFrame, ...)
            if result == false then
                self.alertFramePool:Release(alertFrame)
                return false
            end
        end
        self:GetAlertContainer():AddAlertFrame(alertFrame)
        return true
    end
    function Queue:CreateQueuedData(...)
        local data = { ... }
        data.numElements = select("#", ...)
        return data
    end
    function Queue:QueueAlert(...)
        self.queuedAlerts = self.queuedAlerts or {}
        local index = self:ShouldAlwaysReplace() and 1 or #self.queuedAlerts + 1
        self.queuedAlerts[index] = self:CreateQueuedData(...)
    end
    function Queue:GetNumVisibleAlerts() return self.alertFramePool:GetNumActive() end
    function Queue:GetNumQueuedAlerts() return self.queuedAlerts and #self.queuedAlerts or 0 end
    function Queue:CanShowMore()
        if self:GetAlertContainer():AreAlertsEnabled() then
            if self:ShouldAlwaysReplace() or self:GetNumVisibleAlerts() < self.maxAlerts then
                if not self.canShowMoreConditionFunc or self.canShowMoreConditionFunc() then
                    return true
                end
            end
        end
        return false
    end
    function Queue:CanQueueMore() return self:ShouldAlwaysReplace() or self:GetNumQueuedAlerts() < self.maxQueue end
    function Queue:CheckQueuedAlerts()
        if self:CanShowMore() and self:GetNumQueuedAlerts() > 0 then
            local queuedAlertData = table.remove(self.queuedAlerts, 1)
            return self:ShowAlert(unpack(queuedAlertData, 1, queuedAlertData.numElements))
        end
        return false
    end
    function Queue:AdjustAnchors(relativeAlert)
        for alertFrame in self.alertFramePool:EnumerateActive() do
            alertFrame:SetPoint("BOTTOM", relativeAlert, "TOP", 0, 10)
            relativeAlert = alertFrame
        end
        return relativeAlert
    end
    function Queue:SetCanShowMoreConditionFunc(func) self.canShowMoreConditionFunc = func end

    local Container = {}
    function Container:OnLoad()
        self.alertFrameSubSystems = {}
        if isRetail then
            self.reasonsToBlockLeftClickingAlerts = {}
            self.fullscreenFrame = UIParent
            self.fullscreenStrata = "FULLSCREEN_DIALOG"
            self.baseAnchorFrame = self
            self.shouldQueueAlertsFlags = { playerEnteredWorld = false, variablesLoaded = false, firstFrameRendered = false }
            model.LoginCallbacks[#model.LoginCallbacks + 1] = function()
                self:SetEnabledFlag("playerEnteredWorld", true)
                self:SetEnabledFlag("variablesLoaded", true)
                self:SetEnabledFlag("firstFrameRendered", true) -- the game sets this one a frame later
            end
        else
            self.shouldQueueAlertsFlags = { playerEnteredWorld = false, variablesLoaded = false }
            self:RegisterEvent("PLAYER_ENTERING_WORLD")
            self:RegisterEvent("VARIABLES_LOADED")
        end
    end
    if not isRetail then
        function Container:OnEvent(event)
            if event == "PLAYER_ENTERING_WORLD" then
                self:UnregisterEvent("PLAYER_ENTERING_WORLD")
                self:SetEnabledFlag("playerEnteredWorld", true)
            elseif event == "VARIABLES_LOADED" then
                self:UnregisterEvent("VARIABLES_LOADED")
                self:SetEnabledFlag("variablesLoaded", true)
            end
        end
    end
    function Container:SetEnabledFlag(flagName, enabled)
        local wereAlertsEnabled = self:AreAlertsEnabled()
        self.shouldQueueAlertsFlags[flagName] = enabled
        local areAlertsEnabled = self:AreAlertsEnabled()
        if areAlertsEnabled and wereAlertsEnabled ~= areAlertsEnabled then
            for _, alertFrameSubSystem in ipairs(self.alertFrameSubSystems) do
                alertFrameSubSystem:CheckQueuedAlerts()
            end
        end
    end
    function Container:SetAlertsEnabled(enabled, reason) self:SetEnabledFlag(reason, enabled) end
    function Container:AreAlertsEnabled()
        for _, flagValue in pairs(self.shouldQueueAlertsFlags) do
            if not flagValue then return false end
        end
        return true
    end
    if isRetail then
        function Container:BlockLeftClickingAlerts(reason) self.reasonsToBlockLeftClickingAlerts[reason] = true end
        function Container:UnblockLeftClickingAlerts(reason) self.reasonsToBlockLeftClickingAlerts[reason] = nil end
        function Container:IsLeftClickingAlertsBlocked() return next(self.reasonsToBlockLeftClickingAlerts) ~= nil end
        function Container:SetBaseAnchorFrame(frame) self.baseAnchorFrame = frame or self end
        function Container:ResetBaseAnchorFrame() self.baseAnchorFrame = self end
    end
    function Container:CreateSubSystem(subSystemMixin, ...)
        local subSystem = env.CreateFromMixins(subSystemMixin)
        subSystem:SetAlertContainer(self)
        subSystem:OnLoad(...)
        return subSystem
    end
    function Container:AddExternallyAnchoredSubSystem(anchorFrame)
        return self:AddAlertFrameSubSystem(self:CreateSubSystem(External, anchorFrame))
    end
    function Container:CreateQueuedSubSystem(alertFrameTemplate, setUpFunction, maxAlerts, maxQueue)
        return self:CreateSubSystem(Queue, alertFrameTemplate, setUpFunction, maxAlerts, maxQueue)
    end
    function Container:AddQueuedAlertFrameSubSystem(alertFrameTemplate, setUpFunction, maxAlerts, maxQueue)
        return self:AddAlertFrameSubSystem(self:CreateQueuedSubSystem(alertFrameTemplate, setUpFunction, maxAlerts, maxQueue))
    end
    function Container:AddAlertFrameSubSystem(alertFrameSubSystem)
        self.alertFrameSubSystems[#self.alertFrameSubSystems + 1] = alertFrameSubSystem
        self:SetSubSystemAnchorPriority(alertFrameSubSystem, 1000 + #self.alertFrameSubSystems * 10)
        return alertFrameSubSystem
    end
    function Container:SetSubSystemAnchorPriority(alertFrameSubSystem, priority)
        alertFrameSubSystem.anchorPriority = priority
        self.anchorPrioritiesDirty = true
    end
    function Container:CleanAnchorPriorities()
        if self.anchorPrioritiesDirty then
            self.anchorPrioritiesDirty = nil
            table.sort(self.alertFrameSubSystems, function(left, right) return left.anchorPriority < right.anchorPriority end)
        end
    end
    function Container:UpdateAnchors()
        self:CleanAnchorPriorities()
        local relativeFrame = isRetail and self.baseAnchorFrame or self
        for _, alertFrameSubSystem in ipairs(self.alertFrameSubSystems) do
            local resultFrame = alertFrameSubSystem:AdjustAnchors(relativeFrame)
            if not isRetail or not resultFrame or not resultFrame.IsInDefaultPosition or resultFrame:IsInDefaultPosition() then
                relativeFrame = resultFrame
            end
        end
    end
    function Container:AddAlertFrame(frame)
        self:UpdateAnchors()
        if isRetail then
            frame:SetParent(self.fullscreenFrame)
            frame:SetFrameStrata(self.fullscreenStrata)
        end
        env.AlertFrame_ShowNewAlert(frame)
    end

    rawset(env, "ContainedAlertSubSystemMixin", Contained)
    rawset(env, "AlertFrameExternallyAnchoredMixin", External)
    rawset(env, "AlertFrameQueueMixin", Queue)
    rawset(env, "AlertContainerMixin", Container)
    for _, mixin in ipairs({ Contained, External, Queue, Container }) do
        for _, fn in pairs(mixin) do model.Blizzard[fn] = true end
    end

    -- issecurevariable: Blizzard's own functions are secure, anything else was written by this addon (the model has
    -- no other addon unless a scenario installs one, whose functions it marks in model.OtherAddon)
    model.OtherAddon = {}
    rawset(env, "issecurevariable", function(t, k)
        local value = rawget(t, k)
        if value == nil or model.Blizzard[value] then return true end
        return false, model.OtherAddon[value] and "OtherAddon" or "Krowi_AchievementFilter"
    end)
    -- hooksecurefunc as the game runs it: the original first, then the hook with the same arguments
    rawset(env, "hooksecurefunc", function(a, b, c)
        local t, key, hook = a, b, c
        if type(a) == "string" then t, key, hook = env, a, b end
        local original = t[key]
        t[key] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
        if t ~= env then model.Blizzard[t[key]] = model.Blizzard[original] end -- the wrapper stays as secure as what it wraps
    end)

    -- AlertFrame with two of Blizzard's queued systems (achievements, loot) and, on Retail, the loot rolls anchored
    -- externally (Mainline/GroupLootFrame.lua:9)
    function model.NewAlertFrame()
        local alertFrame = NewModelFrame("AlertFrame", UIParent)
        env.Mixin(alertFrame, Container)
        alertFrame:SetSize(10, 10)
        alertFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 128)
        alertFrame:OnLoad()
        if not isRetail then alertFrame:SetScript("OnEvent", alertFrame.OnEvent) end
        model.AchievementSystem = alertFrame:AddQueuedAlertFrameSubSystem("AchievementAlertFrameTemplate", nil, 2, 6)
        model.LootSystem = alertFrame:AddQueuedAlertFrameSubSystem("LootWonAlertFrameTemplate", nil, 2, 6)
        if isRetail then
            model.GroupLootContainer = NewModelFrame("GroupLootContainer", UIParent)
            alertFrame:AddExternallyAnchoredSubSystem(model.GroupLootContainer)
        end
        rawset(env, "AlertFrame", alertFrame)
        return alertFrame
    end
    function model.FireLogin()
        local callbacks = model.LoginCallbacks
        model.LoginCallbacks = {}
        for _, callback in ipairs(callbacks) do callback() end
        for _, event in ipairs({ "VARIABLES_LOADED", "PLAYER_ENTERING_WORLD" }) do
            for frame in pairs(model.EventFrames) do
                local onEvent = frame._scripts.OnEvent
                if frame._events[event] and onEvent then onEvent(frame, event) end
            end
        end
    end
    return model
end

-- The event reminder pop-ups on the whole-addon load of options-env.lua, a load of the suite's own, against the alert
-- model above (sources in Tests/PopUps.lua). The pop-ups' and the side buttons' own Load run for real, called in the
-- order the feature's Start calls them (Features/EventReminders/EventReminders.lua; the rest of Start, its listener and
-- its Data Manager tab, is the features suite's), with the side buttons on models of their anchors (below).
suites.popups = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local ctx = optionsEnv.New(root, c.client)
    local env, addon = ctx.env, ctx.addon
    local results = {}
    for _, err in ipairs(ctx.Errors) do
        results[#results + 1] = { Name = "load", Status = "FAIL", TargetMet = false, Line = "popups/load: FAIL " .. err }
    end
    local model = InstallAlertModel(env, c.isRetail)
    rawset(env, "KrowiAF_SavedData", rawget(env, "KrowiAF_SavedData") or {})
    local gui = addon.Gui
    gui.FloatingAchievementTooltip = { Load = function() end }
    addon.Tests = addon.Tests or { Suites = {}, Ready = {}, Async = {} }
    local function RunFile(rel)
        local chunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    RunFile("Tests/PopUps.lua")

    -- The side buttons (Features/EventReminders/SideButtonSystem.lua) run for real, on models of their two anchors: the world
    -- map, there from the login, and the achievement window, there once Blizzard_AchievementUI loads
    -- (LoadAchievementUI). A side button template gives its frame the side button's mixins and OnShow
    -- (Features/EventReminders/SideButton/SideButton.xml). Unlike the game, the model runs a frame's OnShow only on its own
    -- Show, not when its parent shows, so the scenarios check the state behind the side buttons' error (a button shown
    -- with no event), not the error itself.
    RunFile("Features/EventReminders/AlertFrame/AlertFrameMixin.lua")
    RunFile("Features/EventReminders/SideButton/SideButtonMixin.lua")
    local sideButtonMixin = env.Mixin({}, rawget(env, "KrowiAF_EventReminderAlertFrameMixin"), rawget(env, "KrowiAF_EventReminderSideButtonMixin"))
    local createFrame = env.CreateFrame
    rawset(env, "CreateFrame", function(kind, name, parent, template)
        local frame = createFrame(kind, name, parent, template)
        if type(template) == "string" and template:match("^KrowiAF_EventReminderSideButton_") then
            rawset(frame, "_mixin", sideButtonMixin)
            frame:SetScript("OnShow", sideButtonMixin.OnShow)
        end
        return frame
    end)
    local loadedAtLogin -- what the side buttons' Load answered at the feature's Start, as AfterAchievementUI reads it
    -- No event going on, for the side buttons' own refresh, which reads the active events (Data/EventData.lua): an
    -- empty calendar, no POI on any map and no widget, as in the events suite
    env.C_Calendar.GetNumDayEvents = function() return 0 end
    env.C_AreaPoiInfo.GetAreaPOIInfo = function() return nil end
    env.C_AreaPoiInfo.GetAreaPOISecondsLeft = function() return nil end
    env.C_UIWidgetManager.GetTextWithStateWidgetVisualizationInfo = function() return nil end
    env.C_DateAndTime.GetCurrentCalendarTime = function() return { year = 2026, month = 10, monthDay = 25, weekday = 1, hour = 21, minute = 30 } end
    env.C_DateAndTime.GetServerTimeLocal = function() return env.GetServerTime() end

    local headless = { Model = model }
    function headless.IsRetail() return c.isRetail end
    -- A login with the current profile: a fresh AlertFrame, the alert system's and the side buttons' files run again
    -- (fresh module tables), a fresh world map and no achievement window yet, prepare (another addon, say) before the
    -- addon's GUI load, then the login events. The achievement window is false, not nil, because the env answers an
    -- unknown global with a stub.
    function headless.Reload(prepare)
        model.NewAlertFrame()
        env.CreateFrame("Frame", "WorldMapFrame", env.UIParent)
        rawset(env, "AchievementFrame", false)
        if prepare then prepare(env, model) end
        RunFile("Features/EventReminders/AlertSystem.lua")
        RunFile("Features/EventReminders/SideButtonSystem.lua")
        local sideButtons = gui.EventReminderSideButtonSystem
        local load = sideButtons.Load
        sideButtons.Load = function(...)
            loadedAtLogin = load(...)
            return loadedAtLogin
        end
        -- what the feature's Start loads of these two (Features/EventReminders/EventReminders.lua)
        gui.EventReminderAlertSystem:Load()
        sideButtons:Load()
        sideButtons.Load = load
        model.FireLogin()
        return true
    end
    -- Blizzard_AchievementUI loading: the window's model, then what the feature's AfterAchievementUI does for the side
    -- buttons (Load again only when it did not hook its anchor yet)
    function headless.LoadAchievementUI()
        if rawget(env, "AchievementFrame") then return end
        env.CreateFrame("Frame", "AchievementFrame", env.UIParent)
        local sideButtons = gui.EventReminderSideButtonSystem
        local loaded = sideButtons.Loaded
        if loaded == nil then loaded = loadedAtLogin end
        if not loaded then sideButtons:Load() end
    end
    function headless.OpenAnchor(name) env[name]:Show() end
    function headless.CloseAnchor(name)
        local frame = rawget(env, name)
        if frame then frame:Hide() end
    end
    function headless.ShowGameToast(loot) -- an achievement toast (a loot one with loot); returns the newest frame
        local system = loot and model.LootSystem or model.AchievementSystem
        system:AddAlert()
        return system.alertFramePool.order[#system.alertFramePool.order]
    end
    function headless.HideGameToasts()
        model.Reversed = false
        for _, system in ipairs({ model.AchievementSystem, model.LootSystem }) do
            local frames = {}
            for frame in system.alertFramePool:EnumerateActive() do frames[#frames + 1] = frame end
            for _, frame in ipairs(frames) do frame:Hide() end
        end
    end
    function headless.ReorderGameToasts() model.Reversed = not model.Reversed end -- as the game's pairs() order can change
    function headless.HoldGameAlerts(held) env.AlertFrame:SetAlertsEnabled(not held, "splashFrame") end
    headless.Reload()
    local observations = {}
    for _, r in ipairs(addon.Tests.PopUps.Run(headless, observations)) do results[#results + 1] = r end
    return results, "Tests/PopUps.lua", observations
end

-- What one error costs (docs/work/2026-12-06-error-isolation, rows 41-43 of docs/codebase-analysis.md): the login cache
-- walk (Data/AchievementCache.lua), the start of the features (Features.lua) and the core's calls into their slot entries
-- (Slots.lua), and the transmog lines of the achievement tooltip (Features/TransmogSets/Tooltip.lua).
-- Headless only: none of these can be made to fail in game without changing code. Each scenario builds a client of its
-- own. Recorded was the code at f35c4534 and is set to Target as each row is fixed; Target is the signed brief's option.
local isolationScenarios = {
    -- ids 1 to 3, the walk's work for id 2 raises: the ids the walk reached, the error handler's calls, the finish calls
    {Name = "cache-error-one-id", Recorded = "seen=1,2,3 handler=1 finish=1", Target = "seen=1,2,3 handler=1 finish=1"},
    -- the same walk with every id raising (a fault that is not one id's data): one report, not one per id
    {Name = "cache-error-every-id", Recorded = "seen=1,2,3 handler=1 finish=1", Target = "seen=1,2,3 handler=1 finish=1"},
    -- features A, B and C; B's Start adds a row part, then raises: whether B counts as started, the entries it still
    -- owns, the row parts in the slot, and whether C started
    {Name = "feature-start-fails-halfway", Recorded = "started=no owned=0 rowparts=0 next=yes", Target = "started=no owned=0 rowparts=0 next=yes"},
    -- reading B's switch raises: whether the error left StartAll (and so the rest of ADDON_LOADED), the handler's calls,
    -- and whether C started
    {Name = "feature-switch-read-error", Recorded = "escaped=no handler=1 next=yes", Target = "escaped=no handler=1 next=yes"},
    -- the first line of the help page of a feature whose switch is on and whose Start raised
    {Name = "feature-help-after-failed-start", Recorded = "line=Feature Failed Help", Target = "line=Feature Failed Help"},
    -- two row parts, the first raises when a row is made: whether the second ran, whether the error left the row's
    -- OnLoad, and the handler's calls
    {Name = "row-part-error", Recorded = "second=yes escaped=no handler=1", Target = "second=yes escaped=no handler=1"},
    -- the same with two row icon providers when a row draws its icons (Slots.RowIcons.Set, the loop that was in the icon
    -- factory)
    {Name = "row-icon-error", Recorded = "second=yes escaped=no handler=1", Target = "second=yes escaped=no handler=1"},
    -- the blocks under a selected row's objectives (docs/work/2026-12-25-guides-feature): one that raises between two of
    -- 10 and 5 high, and the slot without an entry: the height the row grows by, and the handler's calls
    {Name = "row-block-error", Recorded = "height=15 handler=1 / no entry: height=0", Target = "height=15 handler=1 / no entry: height=0"},
    -- the tooltip's sections of the features: one whose check raises, one that raises while it adds, one without lines and
    -- one with: the lines and the handler's calls
    {Name = "tooltip-section-error", Recorded = "core,blank,blank,later handler=2", Target = "core,blank,blank,later handler=2"},
    -- two row modifiers, the first raises and the second takes the click: what the click's walk returns, whether the
    -- second ran, and the handler's calls
    {Name = "row-modifier-error", Recorded = "took=true second=yes handler=1", Target = "took=true second=yes handler=1"},
    -- the transmog section on a set whose primary appearances the client does not return (MayReturnNothing): the
    -- handler's calls, whether GET_ITEM_INFO_RECEIVED stays registered, and what the next item event resumes
    {Name = "transmog-unknown-set", Recorded = "handler=0 registered=no next=none", Target = "handler=0 registered=no next=none"},
    -- the same section when the set's lookup itself raises: the error reaches the handler and the event is released
    {Name = "transmog-error", Recorded = "handler=1 registered=no next=none", Target = "handler=1 registered=no next=none"},
    -- the tooltip's Objectives section with an entry in its slot (docs/work/2026-12-25-transmog-feature): the entry's own
    -- lines for the achievement it handles, the criteria for another one and without an entry
    {Name = "objectives-slot", Recorded = "own: Objectives progress,own lines handler=0 / other: Objectives progress,criteria handler=0 / no entry: Objectives progress,criteria handler=0",
        Target = "own: Objectives progress,own lines handler=0 / other: Objectives progress,criteria handler=0 / no entry: Objectives progress,criteria handler=0"},
    -- the section's own checks come before the slot: no lines on an achievement that can no longer be earned, with
    -- Objectives progress off, or on a completed one unless its setting is on
    {Name = "objectives-slot-gates", Recorded = "past:  handler=0 / off:  handler=0 / completed:  handler=0 / completed shown: Objectives progress,own lines handler=0",
        Target = "past:  handler=0 / off:  handler=0 / completed:  handler=0 / completed shown: Objectives progress,own lines handler=0"},
    -- the transmog lines when none of the achievement's sets suits the character: the two red lines, no lookup
    {Name = "transmog-no-usable-set", Recorded = "Objectives progress / This achievement can't be earned by this character. / This character's class has no transmog set that meet the requirements.",
        Target = "Objectives progress / This achievement can't be earned by this character. / This character's class has no transmog set that meet the requirements."},
    -- the transmog lines while the client still loads the sets' items (docs/work/2026-12-25-transmog-tooltip-place): the
    -- tooltip at first and after the items came, with a later section under the lines. On an achievement's row, on a
    -- button that carries only the achievement's id (the small buttons of a meta achievement), and with two items that
    -- come one by one
    {Name = "transmog-late-items", Recorded = "Objectives progress,Collecting data,Later > Objectives progress,Head,Chest,Later registered=no",
        Target = "Objectives progress,Collecting data,Later > Objectives progress,Head,Chest,Later registered=no"},
    {Name = "transmog-late-items-id-button", Recorded = "Objectives progress,Collecting data,Later > Objectives progress,Head,Chest,Later registered=no",
        Target = "Objectives progress,Collecting data,Later > Objectives progress,Head,Chest,Later registered=no"},
    {Name = "transmog-late-items-in-turn", Recorded = "Objectives progress,Collecting data,Later > Objectives progress,Collecting data,Later registered=yes > Objectives progress,Head,Chest,Later registered=no",
        Target = "Objectives progress,Collecting data,Later > Objectives progress,Collecting data,Later registered=yes > Objectives progress,Head,Chest,Later registered=no"},
    -- the items come when the tooltip has moved on: hidden, another frame's, the same row with an achievement without sets
    -- or with other text. It stays as it is and the lookup stops
    {Name = "transmog-late-items-moved-on", Recorded = "hidden: Objectives progress,Collecting data,Later registered=no / other frame: Other,Collecting data,Other registered=no / same row: Later registered=no / other text: Other,Other,Other registered=no",
        Target = "hidden: Objectives progress,Collecting data,Later registered=no / other frame: Other,Collecting data,Other registered=no / same row: Later registered=no / other text: Other,Other,Other registered=no"},
    -- an entry that raises when asked leaves the criteria, one that raises while adding leaves the header; both reported
    {Name = "objectives-slot-error", Recorded = "asked: Objectives progress,criteria handler=1 / lines: Objectives progress handler=1",
        Target = "asked: Objectives progress,criteria handler=1 / lines: Objectives progress handler=1"},
    -- a section's Defaults button over four rows: the first's reset raises, the second's check raises, the third's reload
    -- check raises, the fourth needs a reload: the rows reset, the reload answer (or whether an error left it), the
    -- handler's calls (Options/Window/Model.lua ResetSection)
    {Name = "defaults-reset-error", Recorded = "done=3,4 reload=yes handler=3", Target = "done=3,4 reload=yes handler=3"},
    -- an option whose get raises with the settings at their defaults, asked twice: whether it has a default, the debug
    -- lines (Options/Window/Source.lua ComputeDefault)
    {Name = "computed-default-error", Recorded = "default=no debug=1", Target = "default=no debug=1"},
    -- a read of Blizzard's event scheduler whose call raises: what the read returns, the debug lines
    -- (Features/EventReminders/Data/EventScheduler.lua CallScheduler)
    {Name = "scheduler-call-error", Recorded = "read=false debug=1", Target = "read=false debug=1"},
    -- the achievement window's row of header buttons (docs/work/2026-12-25-calendar-feature), on Retail's interface | on
    -- Classic's, where the second goes right of the search box: both, by Order and not by who came first; the first one's
    -- feature off; the first moved by its settings; a skin's own places; the first one's Make raises
    {Name = "header-row", Recorded = "a LEFT>points RIGHT 3,-4 / b LEFT>a RIGHT 0,0 handler=0 | a LEFT>points RIGHT 3,-4 / b LEFT>search RIGHT 2,0 handler=0",
        Target = "a LEFT>points RIGHT 3,-4 / b LEFT>a RIGHT 0,0 handler=0 | a LEFT>points RIGHT 3,-4 / b LEFT>search RIGHT 2,0 handler=0"},
    {Name = "header-row-one-off", Recorded = "b LEFT>points RIGHT 0,0 handler=0 | b LEFT>points RIGHT 0,0 handler=0",
        Target = "b LEFT>points RIGHT 0,0 handler=0 | b LEFT>points RIGHT 0,0 handler=0"},
    {Name = "header-row-moved", Recorded = "a LEFT>points RIGHT 7,8 / b LEFT>a RIGHT 0,0 handler=0 | a LEFT>points RIGHT 7,8 / b LEFT>search RIGHT 2,0 handler=0",
        Target = "a LEFT>points RIGHT 7,8 / b LEFT>a RIGHT 0,0 handler=0 | a LEFT>points RIGHT 7,8 / b LEFT>search RIGHT 2,0 handler=0"},
    {Name = "header-row-skin", Recorded = "a RIGHT>search LEFT -4,0 / b RIGHT>a LEFT -4,0 handler=0 | a RIGHT>search LEFT -4,0 / b RIGHT>a LEFT -4,0 handler=0",
        Target = "a RIGHT>search LEFT -4,0 / b RIGHT>a LEFT -4,0 handler=0 | a RIGHT>search LEFT -4,0 / b RIGHT>a LEFT -4,0 handler=0"},
    {Name = "header-row-error", Recorded = "b LEFT>points RIGHT 0,0 handler=1 | b LEFT>points RIGHT 0,0 handler=1",
        Target = "b LEFT>points RIGHT 0,0 handler=1 | b LEFT>points RIGHT 0,0 handler=1"},
    -- the browsing history (docs/work/2026-12-25-browsing-history-feature): achievements 1, 2 and 3 selected, then its key
    -- bindings pressed, back four times and forward once: the achievements they select, and where the history stands;
    -- pressed before the window's load; with the switch turned off, where a selection is not recorded either
    {Name = "history-walk", Recorded = "selected=2,1,2 at=2/3 back=on forward=on", Target = "selected=2,1,2 at=2/3 back=on forward=on"},
    {Name = "history-before-window", Recorded = "selected= at=0/0", Target = "selected= at=0/0"},
    {Name = "history-switched-off", Recorded = "selected= at=3/3 hidden", Target = "selected= at=3/3 hidden"},
    -- a watcher that raises leaves the next one its turn
    -- the switch back on in the session: the arrows show and the next selection is recorded, the one meanwhile is not
    {Name = "history-switched-on-again", Recorded = "selected=1 at=1/2 shown", Target = "selected=1 at=1/2 shown"},
    -- turned off between the login and the window's load
    {Name = "history-off-before-window", Recorded = "selected= at=0/0 hidden", Target = "selected= at=0/0 hidden"},
    {Name = "history-show-me", Recorded = "on: load,select,tooltip,ready / off: nothing / no arrows: load,nothing", Target = "on: load,select,tooltip,ready / off: nothing / no arrows: load,nothing"},
    {Name = "watcher-error", Recorded = "told=tab handler=1", Target = "told=tab handler=1"},
    -- the features' frames on the window's own tabs: one that raises costs only itself
    {Name = "tab-frame-error", Recorded = "made=b handler=1", Target = "made=b handler=1"},
}

suites.isolation = function(c)
    -- The achievement window's header row (Gui/HeaderButtons.lua) over the real slot, on an interface like Retail's
    -- (modern) or Classic's: entries by name, Order, offsets or an error; act(row, buttons, frames) runs once it is made.
    -- Each button's place as "name point>the frame it hangs on point x,y", and the errors reported
    local function HeaderRow(modern, entries, act)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local handled, buttons, made = 0, {}, {}
        env.CallErrorHandler = function(err) handled = handled + 1 return err end
        local frames = { points = { Name = "points" }, search = { Name = "search" } }
        env.AchievementFrame = { Header = { PointBorder = frames.points } }
        addon.Windows = { Today = { SearchBox = frames.search } }
        addon.Util.IsModern = modern
        addon.Gui = {}
        client.loadAddonFile("Slots.lua")
        client.loadAddonFile("Gui/HeaderButtons.lua")
        for _, given in ipairs(entries) do
            addon.Slots.HeaderButtons.Add({ Order = given.Order, Make = function(header)
                assert(header == env.AchievementFrame.Header, "not the window's header")
                if given.Raises then error("forced failure making " .. given.Name) end
                local button = { Name = given.Name, OffsetX = given.X, OffsetY = given.Y }
                function button:ClearAllPoints() self.Point = nil end
                function button:SetPoint(point, relativeTo, relativePoint, x, y)
                    assert(not self.Point, "a second point on " .. self.Name)
                    self.Point = ("%s %s>%s %s %d,%d"):format(self.Name, point, relativeTo.Name, relativePoint, x, y)
                end
                buttons[given.Name] = button
                made[#made + 1] = button
                return button
            end })
        end
        addon.Gui.HeaderButtons.Load()
        if act then act(addon.Gui.HeaderButtons, buttons, frames) end
        local places = {}
        for i, button in ipairs(made) do places[i] = button.Point or button.Name .. " nowhere" end
        return ("%s handler=%d"):format(table.concat(places, " / "), handled)
    end

    local function Cache(failAt)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local r = { seen = {}, handled = 0, finished = 0 }
        env.UnitGUID = function() return "Player-1-00000001" end
        env.C_CVar = { GetCVar = function() return nil end }
        env.GetFramerate = function() return 60 end
        env.debugprofilestop = function() return 0 end
        env.debugstack = function() return "stack" end
        env.CallErrorHandler = function(err) r.handled = r.handled + 1 return err end
        addon.Diagnostics = { Trace = function() end, Debug = function() end }
        addon.SavedVariables = { SavedData = { Upsert = function() return {} end, ResetPoints = function() end } }
        addon.Data = {
            SortAchievementIds = function() end,
            Achievements = {},
            AchievementIds = { 1, 2, 3 },
        }
        -- the id's work fails at the game's read; a statistic, so the walk's work for an id that reads ends there
        env.GetAchievementInfo = function(id)
            if id > 3 then return nil end -- no achievement: the gap grows until the walk ends
            r.seen[#r.seen + 1] = id
            if failAt(id) then error("forced failure for id " .. id) end
            return id, "Name " .. id, 10, false, nil, nil, nil, "", 0, 134400, "", false, false, "", true
        end
        client.loadAddonFile("Data/TaskRunner.lua")
        client.loadAddonFile("Data/AchievementCache.lua")
        addon.BuildCacheAsync(function() r.finished = r.finished + 1 end)
        return ("seen=%s handler=%d finish=%d"):format(table.concat(r.seen, ","), r.handled, r.finished)
    end

    -- Slots.lua and Features.lua on a client of their own, with features A, B and C registered in that order
    local function Registry(b)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local r = { client = client, env = env, addon = addon, handled = 0, ran = {} }
        env.CallErrorHandler = function(err) r.handled = r.handled + 1 return err end
        addon.L = setmetatable({}, { __index = function(_, k) return k end })
        addon.Settings = {
            Declare = function() end,
            IsLoaded = function() return true end,
            Get = function(key)
                if key == "b.enabled" and b.SwitchRaises then error("forced failure reading b's switch") end
                return true
            end,
        }
        addon.LoadState = { ContinueOnSpecialCategoriesLoaded = function() end }
        addon.Options = { OptionsTable = { args = {} }, OptionsTables = {}, Registry = {},
            Window = { Help = {}, HelpScenes = {}, HelpBlocks = { Text = function(text) return text end }, ShowMeKit = {} } }
        addon.Metadata = { Prefix = "KrowiAF" }
        client.loadAddonFile("Slots.lua")
        client.loadAddonFile("Features.lua")
        local features = addon.Features
        features.Register({ Name = "A", Title = "A", Switch = "a.enabled", Start = function() r.ran[#r.ran + 1] = "A" end })
        features.Register({ Name = "B", Title = "B", Switch = "b.enabled", Start = function()
            addon.Slots.RowParts.Add({ Order = 1, OnLoad = function() end })
            if b.StartRaises then error("forced failure in b's Start") end
        end })
        features.Register({ Name = "C", Title = "C", Switch = "c.enabled", Start = function() r.ran[#r.ran + 1] = "C" end })
        if b.Help then features.AddHelp("B", { Id = "BHelp", Title = "B", Blocks = {} }) end
        local replaceVars = rawget(string, "K_ReplaceVars") -- Krowi_Util's string method, not loaded here
        string.K_ReplaceVars = replaceVars or function(s) return s end
        r.escaped = not pcall(features.StartAll)
        string.K_ReplaceVars = replaceVars
        return r
    end

    local function Transmog(getPrimary, usable)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local r = { handled = 0 }
        env.debugstack = function() return "stack" end
        local helper
        env.CreateFrame = function()
            local events, scripts = {}, {}
            helper = {
                RegisterEvent = function(_, event) events[event] = true end,
                UnregisterEvent = function(_, event) events[event] = nil end,
                IsEventRegistered = function(_, event) return events[event] == true end,
                SetScript = function(_, kind, fn) scripts[kind] = fn end,
                Fire = function(self, event) return scripts.OnEvent(self, event) end,
            }
            return helper
        end
        env.CallErrorHandler = function(err) r.handled = r.handled + 1 return err end
        local owner = { Achievement = { Id = 1 }, GetHeight = function() return 0 end }
        local function NoOp() end
        r.lines = {}
        env.Krowi_Tooltip = { AddLine = function(_, text) r.lines[#r.lines + 1] = text end, AddDoubleLine = NoOp, GetOwner = function() return owner end, SetOwner = NoOp,
            NumLines = function() return 0 end, Show = NoOp }
        env.C_TransmogSets = { GetSetInfo = function() return { description = "Set" } end, GetSetPrimaryAppearances = getPrimary or function() return nil end }
        addon.L = setmetatable({}, { __index = function(_, k) return k end })
        addon.Gui = { AchievementTooltip = { Sections = {} } }
        StartTransmogSets(client)
        if usable then
            addon.TransmogSets.GetUsableSets = function() return usable end
            addon.Util.Colors = { Red = "%s" }
        end
        client.loadAddonFile("Gui/AchievementTooltip/Objectives.lua")
        local section = addon.Gui.AchievementTooltip.Sections[1]
        local achievement = { TransmogSetIds = { 100 }, GetObtainableState = function() return "Current" end }
        section:CheckAdd(achievement)
        section:Add(achievement)
        if usable then return table.concat(r.lines, " / ") end
        local registered = helper:IsEventRegistered("GET_ITEM_INFO_RECEIVED")
        -- what the next item event resumes: the section's handler resumes its coroutine without looking at the answer
        local resumed = "none"
        local resume = coroutine.resume
        coroutine.resume = function(co, ...)
            resumed = coroutine.status(co)
            return resume(co, ...)
        end
        local ok = pcall(helper.Fire, helper, "GET_ITEM_INFO_RECEIVED")
        coroutine.resume = resume
        assert(ok, "the item event raised")
        return ("handler=%d registered=%s next=%s"):format(r.handled, registered and "yes" or "no", resumed)
    end

    -- The achievement tooltip over the real transmog lines, a set of a head and a chest the client does not have yet, and
    -- one later section. known: the items the client learns per item event; idOnly: the tooltip's owner carries the
    -- achievement's id and not the achievement; moveOn(tooltip, owner, show): what happens before the items come
    local function LateTransmog(known, idOnly, moveOn)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local events, onEvent = {}, nil
        env.CreateFrame = function()
            return {
                RegisterEvent = function(_, event) events[event] = true end,
                UnregisterEvent = function(_, event) events[event] = nil end,
                SetScript = function(_, _, fn) onEvent = fn end,
            }
        end
        local slots, items = { "INVTYPE_HEAD", "INVTYPE_CHEST" }, {}
        env.INVTYPE_HEAD, env.INVTYPE_CHEST = "Head", "Chest"
        env.C_TransmogSets = {
            GetSetInfo = function() return { description = "Normal" } end,
            GetSetPrimaryAppearances = function() return { { appearanceID = 1 }, { appearanceID = 2 } } end,
        }
        env.C_TransmogCollection = { GetSourceInfo = function(id) return { itemID = id, invType = id } end }
        env.C_Item = { GetItemInfo = function(id)
            if items[id] then return "Item", nil, 4, 600, 80, "Armor", "Cloth", 1, slots[id] end
        end }
        addon.L = setmetatable({}, { __index = function(_, k) return k end })
        addon.Util.Colors = setmetatable({}, { __index = function() return "%s" end })
        addon.Gui = { AchievementTooltip = { Sections = {} } }
        addon.GetAchievementNumCriteria = function() return 0 end
        StartTransmogSets(client)
        client.loadAddonFile("Gui/AchievementTooltip/Objectives.lua")
        table.insert(addon.Gui.AchievementTooltip.Sections, {
            CheckAdd = function() return true end,
            Add = function() env.Krowi_Tooltip:AddLine("Later") end,
        })
        local krowiTooltip, getLines = ModelKrowiTooltip(env)
        ModelShowTooltip(addon, krowiTooltip)
        local function Lines()
            local texts = {}
            for i, text in ipairs(getLines()) do texts[i] = text:match("^|T13681[45]:0|t|T:1:8|t(%a+):") or text end
            return table.concat(texts, ",")
        end
        local owner = { GetHeight = function() return 0 end }
        local function Show(achievement)
            achievement.GetObtainableState = function() return "Current" end
            owner.Id = achievement.Id
            if not idOnly then owner.Achievement = achievement end
            addon.Gui.AchievementTooltip:ShowTooltip(owner, achievement)
        end
        Show({ Id = 1, TransmogSetIds = { 100 } })
        local answers = { Lines() }
        if moveOn then
            moveOn(krowiTooltip, owner, Show)
            answers = {}
        end
        for _, id in ipairs(known) do
            for item = 1, id do items[item] = true end
            if events.GET_ITEM_INFO_RECEIVED then onEvent(nil, "GET_ITEM_INFO_RECEIVED") end
            answers[#answers + 1] = ("%s registered=%s"):format(Lines(), events.GET_ITEM_INFO_RECEIVED and "yes" or "no")
        end
        return table.concat(answers, " > ")
    end

    -- The tooltip's Objectives section (Gui/AchievementTooltip/Objectives.lua) over the real slot with the entry given, for
    -- an achievement of three criteria: the header, the entry's own lines or the criteria, and the errors reported
    local function Objectives(entry, achievement, settings)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local handled, lines = 0, {}
        env.CallErrorHandler = function(err) handled = handled + 1 return err end
        env.Krowi_Tooltip = { AddLine = function(_, text) lines[#lines + 1] = text end }
        addon.L = setmetatable({}, { __index = function(_, k) return k end })
        addon.Gui = { AchievementTooltip = { Sections = {}, AddCriteria = function() lines[#lines + 1] = "criteria" end } }
        addon.GetAchievementNumCriteria = function() return 3 end
        client.loadAddonFile("Slots.lua")
        if entry then
            local addLines = entry.AddLines
            addon.Slots.TooltipObjectives.Add({ Order = 1, Handles = entry.Handles, AddLines = addLines and function(a)
                addLines(a)
                lines[#lines + 1] = "own lines"
            end })
        end
        client.loadAddonFile("Gui/AchievementTooltip/Objectives.lua")
        achievement.GetObtainableState = achievement.GetObtainableState or function() return "Current" end
        if settings then
            local get = addon.Settings.Get
            addon.Settings.Get = function(key)
                if settings[key] ~= nil then return settings[key] end
                return get(key)
            end
        end
        local section = addon.Gui.AchievementTooltip.Sections[1]
        achievement.GetEarnedState = achievement.GetEarnedState or NotEarned
        if section:CheckAdd(achievement) then section:Add(achievement) end
        return ("%s handler=%d"):format(table.concat(lines, ","), handled)
    end

    local reads = {
        ["cache-error-one-id"] = function() return Cache(function(id) return id == 2 end) end,
        ["cache-error-every-id"] = function() return Cache(function() return true end) end,
        ["feature-start-fails-halfway"] = function()
            local r = Registry({ StartRaises = true })
            local features, slots = r.addon.Features, r.addon.Slots
            return ("started=%s owned=%d rowparts=%d next=%s"):format(features.IsStarted("B") and "yes" or "no",
                #slots.Owned("B"), #slots.RowParts.Entries, features.IsStarted("C") and "yes" or "no")
        end,
        ["feature-switch-read-error"] = function()
            local r = Registry({ SwitchRaises = true })
            return ("escaped=%s handler=%d next=%s"):format(r.escaped and "yes" or "no", r.handled,
                r.addon.Features.IsStarted("C") and "yes" or "no")
        end,
        ["feature-help-after-failed-start"] = function()
            local r = Registry({ StartRaises = true, Help = true })
            return "line=" .. tostring(r.addon.Options.Window.Help.BHelp.Blocks[1])
        end,
        ["row-part-error"] = function()
            local r = Registry({})
            local slots = r.addon.Slots
            local second = false
            slots.RowParts.Add({ Order = 1, OnLoad = function() error("forced failure in a row part") end })
            slots.RowParts.Add({ Order = 2, OnLoad = function() second = true end })
            r.handled = 0
            local escaped = not pcall(slots.RowParts.Load, {})
            return ("second=%s escaped=%s handler=%d"):format(second and "yes" or "no", escaped and "yes" or "no", r.handled)
        end,
        ["row-icon-error"] = function()
            local r = Registry({})
            local slots = r.addon.Slots
            local second = false
            slots.RowIcons.Add({ Order = 1, Set = function() error("forced failure in a row icon") end })
            slots.RowIcons.Add({ Order = 2, Set = function() second = true end })
            r.handled = 0
            local escaped = not pcall(slots.RowIcons.Set, {}, {}, function() end)
            return ("second=%s escaped=%s handler=%d"):format(second and "yes" or "no", escaped and "yes" or "no", r.handled)
        end,
        ["row-block-error"] = function()
            local r = Registry({})
            local slots = r.addon.Slots
            local empty = slots.RowBlocks.Display({}, {}, false)
            slots.RowBlocks.Add({ Order = 1, Display = function() return 10 end })
            slots.RowBlocks.Add({ Order = 2, Display = function() error("forced failure in a row block") end })
            slots.RowBlocks.Add({ Order = 3, Display = function() return 5 end })
            r.handled = 0
            return ("height=%d handler=%d / no entry: height=%d"):format(slots.RowBlocks.Display({}, {}, false), r.handled, empty)
        end,
        ["tooltip-section-error"] = function()
            local r = Registry({})
            local env, slots = r.client.env, r.addon.Slots
            local lines = {}
            env.Krowi_Tooltip = { NumLines = function() return #lines end, SetOwner = function() end, Show = function() end }
            env.GameTooltip_AddBlankLineToTooltip = function() lines[#lines + 1] = "blank" end
            local function Yes() return true end
            r.addon.Gui = {}
            r.client.loadAddonFile("Gui/AchievementTooltip/AchievementTooltip.lua")
            table.insert(r.addon.Gui.AchievementTooltip.Sections, { CheckAdd = Yes, Add = function() lines[#lines + 1] = "core" end })
            slots.TooltipSections.Add({ Order = 1, CheckAdd = function() error("forced failure in a section's check") end, Add = function() end })
            slots.TooltipSections.Add({ Order = 2, CheckAdd = Yes, Add = function() error("forced failure in a section") end })
            slots.TooltipSections.Add({ Order = 3, CheckAdd = function() return false end, Add = function() lines[#lines + 1] = "none" end })
            slots.TooltipSections.Add({ Order = 4, CheckAdd = Yes, Add = function() lines[#lines + 1] = "later" end })
            r.handled = 0
            r.addon.Gui.AchievementTooltip:ShowTooltip({ GetHeight = function() return 0 end }, {})
            return ("%s handler=%d"):format(table.concat(lines, ","), r.handled)
        end,
        ["row-modifier-error"] = function()
            local r = Registry({})
            local slots = r.addon.Slots
            local second = false
            slots.RowModifiers.Add({ Order = 1, Handle = function() error("forced failure in a row modifier") end })
            slots.RowModifiers.Add({ Order = 2, Handle = function() second = true return true end })
            r.handled = 0
            local ok, took = pcall(slots.RowModifiers.Handle, {})
            return ("took=%s second=%s handler=%d"):format(ok and tostring(took) or "error", second and "yes" or "no", r.handled)
        end,
        ["objectives-slot"] = function()
            local own = { Order = 1, Handles = function(achievement) return achievement.Own end, AddLines = function() end }
            return ("own: %s / other: %s / no entry: %s"):format(Objectives(own, { Own = true }), Objectives(own, {}), Objectives(nil, { Own = true }))
        end,
        ["objectives-slot-gates"] = function()
            local own = { Handles = function() return true end, AddLines = function() end }
            local show, completed = "tooltips.objectivesProgress.show", "tooltips.objectivesProgress.showWhenAchievementCompleted"
            return ("past: %s / off: %s / completed: %s / completed shown: %s"):format(
                Objectives(own, { GetObtainableState = function() return "Past" end }, { [show] = true }), Objectives(own, {}, { [show] = false }),
                Objectives(own, { GetEarnedState = Earned }, { [show] = true, [completed] = false }),
                Objectives(own, { GetEarnedState = Earned }, { [show] = true, [completed] = true }))
        end,
        ["transmog-no-usable-set"] = function() return Transmog(nil, {}) end,
        ["objectives-slot-error"] = function()
            local function Raise() error("forced failure in an objectives entry") end
            return ("asked: %s / lines: %s"):format(Objectives({ Handles = Raise }, {}), Objectives({ Handles = function() return true end, AddLines = Raise }, {}))
        end,
        ["transmog-late-items"] = function() return LateTransmog({ 2 }) end,
        ["transmog-late-items-id-button"] = function() return LateTransmog({ 2 }, true) end,
        ["transmog-late-items-in-turn"] = function() return LateTransmog({ 1, 2 }) end,
        ["transmog-late-items-moved-on"] = function()
            return ("hidden: %s / other frame: %s / same row: %s / other text: %s"):format(
                LateTransmog({ 2 }, false, function(tooltip) tooltip:Hide() end),
                LateTransmog({ 2 }, false, function(tooltip)
                    tooltip:SetOwner({ GetHeight = function() return 0 end })
                    for _, text in ipairs({ "Other", "Collecting data", "Other" }) do tooltip:AddLine(text) end
                end),
                LateTransmog({ 2 }, false, function(_, _, show) show({ Id = 2 }) end),
                LateTransmog({ 2 }, false, function(tooltip)
                    tooltip:SetText("Other")
                    for _ = 1, 2 do tooltip:AddLine("Other") end
                end))
        end,
        ["transmog-unknown-set"] = function() return Transmog() end,
        ["transmog-error"] = function() return Transmog(function() error("forced failure in the set lookup") end) end,
        ["defaults-reset-error"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            local handled, done = 0, {}
            env.CallErrorHandler = function(err) handled = handled + 1 return err end
            local function Option(id, t)
                return { Id = id, Node = {}, Type = "toggle", Entry = {},
                    CanSet = function() return true end,
                    IsChanged = function() if t.Changed == "raise" then error("forced failure in a check") end return true end,
                    Reset = function() if t.Reset == "raise" then error("forced failure in a reset") end done[#done + 1] = id end,
                    GetNeedsReload = function() if t.Reload == "raise" then error("forced failure in a reload check") end return t.Reload == true end }
            end
            local rows = { Option(1, { Reset = "raise" }), Option(2, { Changed = "raise" }), Option(3, { Reload = "raise" }), Option(4, { Reload = true }) }
            local elements = {}
            for i, option in ipairs(rows) do elements[i] = { Option = option } end
            addon.Options = { Window = { Source = { Section = function() return {} end, Elements = function() return elements end } } }
            client.loadAddonFile("Options/Window/Model.lua")
            local ok, reload = pcall(addon.Options.Window.Model.ResetSection, "Section")
            local doneText = {}
            for i, id in ipairs(done) do doneText[i] = tostring(id) end
            return ("done=%s reload=%s handler=%d"):format(table.concat(doneText, ","), ok and (reload and "yes" or "no") or "escaped", handled)
        end,
        ["computed-default-error"] = function()
            local client = BuildClient(c.client)
            local addon = client.addon
            local debug = 0
            addon.Diagnostics = { Debug = function() debug = debug + 1 end }
            addon.Settings = { WithDefaults = function(fn, ...)
                local ok, a, b = pcall(fn, ...)
                if not ok then error(a, 0) end
                return true, a, b
            end }
            addon.Options = { Window = {} }
            client.loadAddonFile("Options/Window/Source.lua")
            local option = setmetatable({ Id = "Test.args.Option", Type = "toggle", Entry = {},
                Chain = { { get = function() error("forced failure in a get") end, set = function() end } } }, addon.Options.Window.OptionMixin)
            local hasDefault = option:GetDefault()
            option:GetDefault()
            return ("default=%s debug=%d"):format(hasDefault and "yes" or "no", debug)
        end,
        ["scheduler-call-error"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            local debug = 0
            addon.Diagnostics = { Debug = function() debug = debug + 1 end }
            env.KrowiAF = env.KrowiAF or {}
            env.KrowiAF.Enum = { EventType = { World = 1 }, EventSource = { Scheduler = 2 } }
            addon.EventReminders = {}
            addon.LoadState = { AreSpecialCategoriesLoaded = function() return true end }
            addon.Data = { Events = { [1] = { [100] = { Source = 2 } } } }
            client.loadAddonFile("Features/EventReminders/Data/EventScheduler.lua")
            local scheduler = addon.EventReminders.EventScheduler
            local function No() return false end
            scheduler.UseSourceForTest({ Available = function() return true end, HasData = function() return true end,
                GetScheduledEvents = function() error("forced failure in the scheduler") end, RequestEvents = function() end,
                InCombat = No, MapShown = No, Now = function() return 0 end, PoiName = function() end, Report = function() end })
            local read = scheduler.ReadForTest()
            scheduler.UseSourceForTest(nil)
            return ("read=%s debug=%d"):format(tostring(read), debug)
        end,
    }
    local first, second = { Name = "a", Order = 10, X = 3, Y = -4 }, { Name = "b", Order = 20 }
    local function BothInterfaces(...) return HeaderRow(true, ...) .. " | " .. HeaderRow(false, ...) end
    reads["header-row"] = function() return BothInterfaces({ second, first }) end
    reads["header-row-one-off"] = function() return BothInterfaces({ second }) end
    reads["header-row-moved"] = function()
        return BothInterfaces({ first, second }, function(row, buttons)
            buttons.a.OffsetX, buttons.a.OffsetY = 7, 8
            row.Layout()
        end)
    end
    reads["header-row-skin"] = function()
        return BothInterfaces({ first, second }, function(row, _, frames)
            row.SetPlace(function(button, previous) button:SetPoint("RIGHT", previous or frames.search, "LEFT", -4, 0) end)
        end)
    end
    -- The browsing history's records and arrows over the real slots, fed by the achievement list's own selection handler;
    -- act(feature, pick, set, client) drives them; also returns today's window's history
    local function History(act)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local on, listener, selected = true, nil, {}
        env.CreateFromMixins = env.CreateFromMixins or function(mixin)
            local copy = {}
            for k, v in pairs(mixin) do copy[k] = v end
            return copy
        end
        env.Krowi_Tooltip = { GetOwner = function() end }
        addon.Settings = { Get = function() return on end, OnChange = function(_, fn) listener = fn end }
        addon.Util.DelayFunction = function(_, _, fn) fn() end
        addon.Data = { Categories = { [5] = { Id = 5 } }, Achievements = {} }
        for id = 1, 3 do addon.Data.Achievements[id] = { Id = id } end
        addon.BrowsingHistory = {}
        client.loadAddonFile("Slots.lua")
        client.loadAddonFile("Features/BrowsingHistory/Records.lua")
        client.loadAddonFile("Features/BrowsingHistory/Buttons.lua")
        local feature, slots = addon.BrowsingHistory, addon.Slots
        feature.FollowSwitch()
        slots.SelectionWatchers.Add({ OnSelected = feature.OnSelected })
        -- the real list, for the handler it gives its selection behavior
        local function Stub() return setmetatable({ CollapsedHeight = 1 }, { __index = function() return function() return 1 end end }) end
        local select
        env.CreateScrollBoxListLinearView, env.CreateAnchor, env.hooksecurefunc, env.SetFocusedAchievement = Stub, Stub, Stub, Stub
        env.SelectionBehaviorFlags, env.SelectionBehaviorMixin = {}, { Event = {} }
        env.ScrollUtil = setmetatable({ AddSelectionBehavior = function()
            return { RegisterCallback = function(_, _, handler, list) select = function(achievement) handler(list, achievement, true) end end }
        end }, { __index = function() return Stub end })
        env.CreateFrame = Stub
        client.loadAddonFile("Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua")
        env.KrowiAF_AchievementsFrameMixin.OnLoad({ ScrollBox = { FindFrame = Stub }, ScrollBar = {} })
        addon.Gui = {}
        loadSelection(root, env, addon).SetOpen({ SelectedCategory = addon.Data.Categories[5] })
        local function Pick(id)
            local achievement = addon.Data.Achievements[id]
            achievement.selected = true
            select(achievement)
        end
        function addon.Windows.Today:SelectAchievementWithCategory(achievement) -- selects it in the window, which tells the watchers
            selected[#selected + 1] = achievement.Id
            Pick(achievement.Id)
        end
        env.AchievementFrame = { Header = { PointBorder = {} }, IsShown = function() return true end, GetFrameLevel = function() return 1 end }
        env.CreateFrame = function(_, name)
            local button = { shown = true, enabled = true }
            for k, v in pairs(env[name .. "Mixin"]) do button[k] = v end
            button.HistoryOffset = name:find("Prev") and -1 or 1 -- Buttons.xml's key value
            function button:SetPoint() end
            function button:SetShown(shown) self.shown = shown end
            function button:SetEnabled(enabled) self.enabled = enabled end
            function button:IsEnabled() return self.enabled end
            return button
        end
        act(feature, Pick, function(value) on = value listener() end, client)
        local history = feature.Of(addon.Windows.Today)
        return ("selected=%s at=%d/%d"):format(table.concat(selected, ","), history:GetCurrentIndex(), history:GetMaxIndex()), history
    end
    reads["history-walk"] = function()
        local got, history = History(function(h, pick)
            h.LoadButtons()
            for id = 1, 3 do pick(id) end
            for _ = 1, 4 do h.PressPrev() end
            h.PressNext()
        end)
        return ("%s back=%s forward=%s"):format(got, history.PrevButton.enabled and "on" or "off", history.NextButton.enabled and "on" or "off")
    end
    reads["history-before-window"] = function()
        return (History(function(h) h.PressPrev() h.PressNext() end))
    end
    reads["history-switched-off"] = function()
        local got, history = History(function(h, pick, set)
            h.LoadButtons()
            for id = 1, 3 do pick(id) end
            set(false)
            pick(1)
            h.PressPrev()
        end)
        return got .. ((history.PrevButton.shown or history.NextButton.shown) and " shown" or " hidden")
    end
    reads["history-switched-on-again"] = function()
        local got, history = History(function(h, pick, set)
            h.LoadButtons()
            pick(1)
            set(false)
            pick(2)
            set(true)
            pick(3)
            h.PressPrev()
        end)
        return got .. ((history.PrevButton.shown and history.NextButton.shown) and " shown" or " hidden")
    end
    reads["history-off-before-window"] = function()
        local got, history = History(function(h, _, set)
            set(false)
            h.LoadButtons()
        end)
        return got .. ((history.PrevButton.shown or history.NextButton.shown) and " shown" or " hidden")
    end
    -- What the help page's Show me does: the scene over a kit that records it, the arrows made at the window's load or not
    reads["history-show-me"] = function()
        local function Show(on, made)
            local did = {}
            History(function(h, _, set, client)
                local addon = client.addon
                local function Did(what) did[#did + 1] = what end
                local scene
                addon.L = setmetatable({}, { __index = function() return setmetatable({}, { __index = function() return function() end end }) end })
                addon.Features = { AddHelp = function(_, help) scene = help.Scene end }
                addon.Options = { Window = { HelpBlocks = { Blocks = Stub, Text = Stub, Term = Stub }, ShowMeKit = {
                    LoadAchievementUI = function()
                        Did("load")
                        if made then h.LoadButtons() h.Of(addon.Windows.Today).PrevButton.OnEnter = function() Did("tooltip") end end
                    end,
                    PickAchievement = function() return 1 end,
                    ShowAchievement = function(_, fn) Did("select") fn() end,
                    Ready = function(ready, shown) Did(shown.Button == h.Of(addon.Windows.Today).PrevButton and "ready" or "ready without the arrow") end,
                } } }
                client.env.C_Timer = { After = function(_, fn) fn() end }
                client.loadAddonFile("Features/BrowsingHistory/Help.lua")
                set(on)
                if scene() == false then Did("nothing") end
            end)
            return table.concat(did, ",")
        end
        return ("on: %s / off: %s / no arrows: %s"):format(Show(true, true), Show(false, true), Show(true, false))
    end
    local function SlotClient()
        local client = BuildClient(c.client)
        local handled = { Count = 0 }
        client.env.CallErrorHandler = function(err) handled.Count = handled.Count + 1 return err end
        client.loadAddonFile("Slots.lua")
        return client, handled
    end
    reads["watcher-error"] = function()
        local client, handled = SlotClient()
        local slot, told = client.addon.Slots.SelectionWatchers, "none"
        slot.Add({ Order = 1, OnSelected = function() error("forced failure in a watcher") end })
        slot.Add({ Order = 2, OnSelected = function(tab) told = tab end })
        slot.Selected("tab")
        return ("told=%s handler=%d"):format(told, handled.Count)
    end
    reads["tab-frame-error"] = function()
        local client, handled = SlotClient()
        local slot, made = client.addon.Slots.TabFrames, {}
        slot.Add({ Order = 1, Make = function() error("forced failure making a frame") end })
        slot.Add({ Order = 2, Make = function() return "b" end })
        for _, entry in ipairs(slot.Entries) do made[#made + 1] = slot.Make(entry) end
        return ("made=%s handler=%d"):format(table.concat(made, ","), handled.Count)
    end
    reads["header-row-error"] = function() return BothInterfaces({ { Name = "a", Order = 10, Raises = true }, second }) end
    local results = {}
    for _, scenario in ipairs(isolationScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("isolation/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The three skins on the achievement window's header row (docs/work/2026-12-25-calendar-feature), Retail only as GW2_UI's
-- and EllesmereUI's skins are: a whole-addon boot with a stand-in of the skin addon that answers everything, the plugin
-- loaded over it and the window's load run, with the calendar on and off. Got: where the row's buttons hang, whether the
-- calendar's two place options are greyed with the skin's note, whether the calendar's button was dressed, and an error;
-- and the browsing history's arrows it dressed, with that feature on and off as the calendar is
local skinRowScenarios = {
    { Skin = "ElvUI", On = "calendar TOPRIGHT>search TOPLEFT -6,-3 / timeline RIGHT>calendar LEFT -4,0 greyed noted dressed arrows=back,forward", Off = "timeline TOPRIGHT>search TOPLEFT -6,-3 usable plain untouched arrows=" },
    { Skin = "GW2_UI", On = "calendar RIGHT>close LEFT -5,0 / timeline RIGHT>calendar LEFT -4,0 greyed noted dressed arrows=back,forward", Off = "timeline RIGHT>close LEFT -5,0 usable plain untouched arrows=" },
    { Skin = "EllesmereUI", On = "calendar LEFT>points RIGHT 0,0 / timeline LEFT>calendar RIGHT 0,0 greyed noted dressed arrows=back,forward", Off = "timeline LEFT>points RIGHT 0,0 usable plain untouched arrows=" },
}

local function SkinRows(optionsEnv, client)
    local function Row(skinName, on)
        local ctx = optionsEnv.New(root, client, { BeforeLoad = function(_, bootAddon)
            local load = bootAddon.Settings.Load
            bootAddon.Settings.Load = function(...)
                load(...)
                bootAddon.Settings.Set("calendar.enabled", on)
                bootAddon.Settings.Set("window.trackBrowsingHistory", on)
            end
        end })
        assert(#ctx.Errors == 0, "load error: " .. tostring(ctx.Errors[1]))
        local env, addon = ctx.env, ctx.addon
        local names = {} -- [frame] = its name in the line
        local function Named(global, name)
            rawset(env, global, env["SkinStandIn" .. name]) -- an unknown global answers with a stub
            names[env[global]] = name
        end
        -- the addon's own frames answer everything too; the calendar's are there only while it is on
        local meta = getmetatable(env)
        local index = meta.__index
        meta.__index = function(t, k)
            local value = index(t, k)
            -- not a saved variable's; a name built from a stand-in's own starts with "<stub"
            if value == nil and type(k) == "string" and (k:find("^KrowiAF_%a+Frame") or k == "KrowiAF_AchievementsObjectives" or k:find("^<stub")) and (on or not (k:find("Calendar") or k:find("BrowsingHistory"))) then
                value = t["SkinStandIn" .. k]
                rawset(t, k, value)
            end
            return value
        end
        Named("AchievementFrame", "window")
        Named("KrowiAF_SearchBoxFrame", "search")
        Named("AchievementFrameCloseButton", "close")
        if on then
            Named("KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton", "back")
            Named("KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton", "forward")
        end
        names[env.AchievementFrame.Header.PointBorder] = "points"
        rawset(env, "hooksecurefunc", function(target, method, hook)
            if type(target) ~= "table" then return end
            local original = target[method]
            rawset(target, method, function(...)
                original(...)
                hook(...)
            end)
        end)
        -- the skin addon
        rawset(env.C_AddOns, "IsAddOnLoaded", function(name) return name == skinName end)
        rawset(env.C_AddOns, "GetAddOnMetadata", function() return "@project-version@" end)
        local dressed = false
        local function Button(_, button) dressed = dressed or names[button] == "calendar" end
        local arrows = {}
        local function Arrow(button)
            local name = button == nil and "none" or names[button]
            if name and not arrows[name] then -- EllesmereUI's skin applies at its registration and at the window's load
                arrows[name] = true
                arrows[#arrows + 1] = name
            end
        end
        local engine = env.SkinStandInEngine
        if skinName == "ElvUI" then
            rawset(engine, "GetModule", function(_, name)
                local module = env["SkinStandIn" .. name]
                rawset(module, "HandleButton", Button)
                rawset(module, "HandleNextPrevButton", function(_, button) Arrow(button) end)
                return module
            end)
            rawset(env, "ElvUI", { engine })
        elseif skinName == "GW2_UI" then
            rawset(env, "GW2_ADDON", engine)
            rawset(engine, "HandleNextPrevButton", Arrow)
        else
            rawset(engine, "Button", function(button) Button(nil, button) end)
            rawset(engine, "PageButton", Arrow)
            rawset(engine, "GetAccentColor", function() return 1, 1, 1 end)
            rawset(env, "EllesmereUI", { RegisterSkin = function(_, apply) apply(engine) end, GetBlizzWindowStyle = function() return "flat" end })
        end
        -- the row's buttons, made by two entries in place of the features' own
        local buttons = {}
        for _, entry in ipairs(addon.Slots.HeaderButtons.Entries) do
            local name = entry.Order == 10 and "calendar" or "timeline"
            entry.Make = function()
                local button = env["SkinStandIn" .. name .. "Button"]
                names[button] = name
                local function SetPoint(self, point, relativeTo, relativePoint, x, y)
                    self.Place = ("%s %s>%s %s %d,%d"):format(name, point, names[relativeTo] or "?", relativePoint, x, y)
                end
                rawset(button, "OffsetX", 0)
                rawset(button, "OffsetY", 0)
                rawset(button, "SetPoint", SetPoint)
                rawset(button, "Point", SetPoint)
                rawset(button, "GwStripTextures", function(self) Button(nil, self) end)
                buttons[#buttons + 1] = button
                if name == "calendar" then
                    rawset(env, "KrowiAF_AchievementFrameCalendarButton", button)
                else
                    addon.EventReminders.Timeline.Button = button
                end
                return button
            end
        end
        rawset(addon.Gui, "LoadWithBlizzard_AchievementUI", function() addon.Gui.HeaderButtons.Load() end)
        env.KrowiAF.PluginsApi.Plugins[skinName]:Load()
        addon.Gui:LoadWithBlizzard_AchievementUI()
        local places = {}
        for i, button in ipairs(buttons) do places[i] = rawget(button, "Place") or "nowhere" end
        local options = env.KrowiAF_GetOptions.GetTable(addon.Metadata.Prefix .. "_Features", "args.AchievementCalendar.args.Settings.args.Button.args")
        local note = options[skinName .. "Comment"]
        local greyed = options.OffsetX.disabled == true and options.OffsetY.disabled == true
        return ("%s %s %s %s arrows=%s"):format(table.concat(places, " / "), greyed and "greyed" or "usable", note and "noted" or "plain", dressed and "dressed" or "untouched", table.concat(arrows, ","))
    end
    local results = {}
    for _, scenario in ipairs(skinRowScenarios) do
        for _, on in ipairs({ true, false }) do
            local target = on and scenario.On or scenario.Off
            local ok, got = pcall(Row, scenario.Skin, on)
            if not ok then got = "error: " .. tostring(got) end
            local name = ("header-row-%s-%s"):format(scenario.Skin, on and "on" or "off")
            results[#results + 1] = { Name = name, Status = got == target and "PASS" or "FAIL", TargetMet = got == target,
                Line = ("features/%s: %s got=[%s] target=[%s]"):format(name, got == target and "PASS" or "FAIL", got, target) }
        end
    end
    return results
end

-- The features that switch off (Tests/Features.lua, docs/work/2026-11-08-feature-split-poc): per state a whole-addon boot
-- of its own through options-env.lua with every known feature's switch set to it in the profile, every top-level XML frame
-- made where its file loads, and what each file makes while it loads watched. Load errors are FAIL lines, as in options.
suites.features = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local results, observations = {}, {}
    local function HasFeatureFiles(name)
        local f = io.open(root .. "/Features/" .. name .. "/Files.xml", "rb")
        if f then f:close() end
        return f ~= nil
    end
    -- "off" and "on" set every switch alike; the others turn off one of the features that share the achievement menu, and
    -- check those only (docs/work/2026-12-25-transmog-feature, docs/work/2026-12-25-pet-battle-links,
    -- docs/work/2026-12-25-guides-feature)
    local sharesMenu = { RightClickMenu = true, TransmogSets = true, PetBattleLinks = true, AchievementGuides = true }
    for _, boot in ipairs({ { State = "off" }, { State = "on" }, { State = "on", Without = "RightClickMenu" }, { State = "on", Without = "TransmogSets" },
        { State = "on", Without = "PetBattleLinks" }, { State = "on", Without = "AchievementGuides" } }) do
        local state = boot.State
        local function IsOn(feature) return state == "on" and feature.Name ~= boot.Without end
        -- The known features come from the suite file itself, read once outside the boot for their switch paths
        local known = {}
        do
            local probe = { Tests = { Suites = {}, Ready = {} }, Data = {} }
            local chunk = assert(loadstring(readFile(root .. "/Tests/Features.lua"), "@Tests/Features.lua"))
            setfenv(chunk, setmetatable({ tinsert = table.insert }, { __index = _G }))
            chunk("Krowi_AchievementFilter", probe)
            known = probe.Tests.Features.Known
        end
        -- the boot's options profile as a player's old file held it: each switch at its old path (the rename table
        -- reversed), which the migration moves to its key
        local oldPathOf = {}
        for path, key in next, assert(loadfile(scriptDir .. "/settings-store.lua"))().Runner(root).Renames.Values do oldPathOf[key] = path end
        local profile = {}
        local newSwitches = {} -- [key] = value: the switches newer than the settings store, which no old path names
        for _, feature in ipairs(known) do
            if feature.RetailOnly and not c.isRetail then -- no switch there
            elseif feature.Switch and not oldPathOf[feature.Switch] then
                newSwitches[feature.Switch] = IsOn(feature)
            elseif feature.Switch then -- a feature without one is always on
                local segments = {}
                for segment in oldPathOf[feature.Switch]:gmatch("[^%.]+") do segments[#segments + 1] = segment end
                local tbl = profile
                for depth = 1, #segments - 1 do
                    tbl[segments[depth]] = tbl[segments[depth]] or {}
                    tbl = tbl[segments[depth]]
                end
                tbl[segments[#segments]] = IsOn(feature)
            end
        end
        local loadCalls = {}
        -- the new switches go into the store as it loads, after the migrations and before the features start
        local function BeforeLoad(_, bootAddon)
            local load = bootAddon.Settings.Load
            bootAddon.Settings.Load = function(...)
                load(...)
                for key, value in next, newSwitches do bootAddon.Settings.Set(key, value) end
            end
        end
        local ctx = optionsEnv.New(root, c.client, { Profile = profile, XmlFrames = true, BeforeLoad = BeforeLoad,
            Watch = function(file, what) loadCalls[#loadCalls + 1] = { File = file, What = what } end })
        for _, err in ipairs(ctx.Errors) do
            results[#results + 1] = { Name = state .. "/load-error", Status = "FAIL", TargetMet = false, Line = ("features/%s/load-error: FAIL %s"):format(state, err) }
        end
        local env, addon = ctx.env, ctx.addon
        addon.Tests = addon.Tests or { Suites = {}, Ready = {}, Async = {} }
        local chunk = assert(loadstring(readFile(root .. "/Tests/Features.lua"), "@Tests/Features.lua"))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
        local runEnv = {
            Global = function(name) return rawget(env, name) end,
            LoadCalls = loadCalls,
            HasFeatureFiles = HasFeatureFiles,
            -- a feature without a switch is on in both boots: checked once, in the boot with the switches on
            State = function(feature)
                -- the reward preview's icon and side panel stand beside the guides'
                if boot.Without then return (sharesMenu[feature.Name] or boot.Without == "AchievementGuides" and feature.Name == "RewardPreview") and (IsOn(feature) and "on" or "off") or nil end
                return (feature.Switch or state == "on") and state or nil
            end
        }
        for _, r in ipairs(addon.Tests.Features.Run(runEnv, observations)) do
            if boot.Without then
                r.Name = "without-" .. boot.Without .. "/" .. r.Name
                r.Line = r.Line:gsub("^features/", "features/without-" .. boot.Without .. "/")
            end
            results[#results + 1] = r
        end
    end
    if c.isRetail then
        for _, r in ipairs(SkinRows(optionsEnv, c.client)) do results[#results + 1] = r end
    end
    return results, "Tests/Features.lua", observations
end

-- The event timeline (Tests/Timeline.lua, docs/work/2026-12-05-event-timeline): the whole addon booted the way the game
-- loads it (options-env.lua's New), with Event reminders on, off, and on with Achievement guides off, on the real data load and settings
-- store. The window (Features/EventReminders/Timeline/Timeline.lua and Button.lua) is made on frames that keep what it
-- sets (text, size, points, shown, scripts, the window's place against a 1600 by 1200 screen); a method the model lacks
-- raises. Models in place of the game: the tooltip, the pixel scale, the weekly reset, the tracked achievements (none),
-- the achievement window's header, and the core's calendar cache, which answers only for the
-- holiday a scenario puts on (SetHoliday). The side buttons' refresh and the pop-ups' hold are left out (the popups suite
-- covers the hold). The achievements of Siege on Dragonbane Keep's categories read as earned, so a lane is complete.
-- The scheduler's names come from the suite's model (options-env.lua stubs them out for the options), so its file runs
-- again. The off boot runs entry-points-off alone; the on boot every other scenario.
-- Events and script errors as the game has them (docs/work/2026-12-07-timeline-vignettes-mists): RegisterEvent and
-- UnregisterEvent raise the game's message for an event the client does not know, and Show and Hide run the frame's
-- script protected, as the game hands a script's error to the error handler and goes on; the errors are kept in
-- scriptErrors, which the suite reports.
local retailOnlyEvents = { VIGNETTES_UPDATED = true } -- Mists' 5.5.x API docs list no vignette event
local function TimelineFrameModel(env, isRetail, scriptErrors)
    local Frame = {}
    local mt = { __index = Frame }
    local ui
    local function New(kind, name, parent, template)
        local f = setmetatable({ _kind = kind, _name = name, _parent = parent, _scripts = {}, _points = {}, _shown = true, _w = 0, _h = 0 }, mt)
        if template == "ButtonFrameTemplate" then
            f.Inset = New("Frame", nil, f)
            f.CloseButton = New("Button", nil, f)
        end
        return f
    end
    local noop = function() end
    for _, method in ipairs({ "SetResizable", "SetFrameStrata", "SetToplevel", "SetClampedToScreen", "SetMovable", "EnableMouse",
        "RegisterForDrag", "SetTitle", "SetPortraitToAsset", "SetJustifyH", "SetWordWrap", "SetShadowOffset", "SetAllPoints",
        "EnableMouseWheel", "SetColorTexture", "SetTexture", "SetTexCoord", "SetAtlas", "SetDesaturated", "SetAlpha",
        "RegisterForClicks", "SetResizeBounds", "StartMoving", "StopMovingOrSizing", "SetHighlightTexture", "SetNormalTexture",
        "SetPushedTexture", "AddMaskTexture", "RemoveMaskTexture", "SetBlendMode", "SetUserPlaced", "Raise" }) do
        Frame[method] = noop
    end
    function Frame:RegisterEvent(event)
        if retailOnlyEvents[event] and not isRetail then error(('Attempt to register unknown event "%s"'):format(event), 2) end
    end
    function Frame:UnregisterEvent(event)
        if retailOnlyEvents[event] and not isRetail then error(('Attempt to unregister unknown event "%s"'):format(event), 2) end
    end
    local function RunScript(self, kind)
        local script = self._scripts[kind]
        if not script then return end
        local ok, err = pcall(script, self)
        if not ok then scriptErrors[#scriptErrors + 1] = tostring(err) end
    end
    function Frame:SetSize(w, h) self._w, self._h = w, h end
    function Frame:SetWidth(w) self._w = w end
    function Frame:SetHeight(h) self._h = h end
    function Frame:GetWidth() return self._w end
    function Frame:GetHeight() return self._h end
    function Frame:SetFrameLevel(level) self._level = level end
    function Frame:GetFrameLevel() return self._level or 1 end
    function Frame:GetEffectiveScale() return 1 end
    function Frame:ClearAllPoints() self._points = {} end
    function Frame:SetPoint(point, relativeTo, relativePoint, x, y)
        if type(relativeTo) == "number" then relativeTo, relativePoint, x, y = self._parent, point, relativeTo, relativePoint end
        table.insert(self._points, { point, relativeTo or self._parent, relativePoint or point, x or 0, y or 0 })
    end
    function Frame:GetPoint(index)
        local p = self._points[index or 1]
        if p then return p[1], p[2], p[3], p[4], p[5] end
    end
    -- The window's place: its top centre against the screen's top centre, as Timeline.lua anchors it
    function Frame:GetLeft()
        local p = self._points[1]
        if p and p[1] == "TOP" and p[2] == ui and p[3] == "TOP" then return ui._w / 2 + p[4] - self._w / 2 end
    end
    function Frame:GetTop()
        local p = self._points[1]
        if p and p[1] == "TOP" and p[2] == ui and p[3] == "TOP" then return ui._h + p[5] end
    end
    function Frame:SetScript(kind, fn) self._scripts[kind] = fn end
    function Frame:GetScript(kind) return self._scripts[kind] end
    function Frame:HookScript(kind, fn)
        local old = self._scripts[kind]
        self._scripts[kind] = function(...) if old then old(...) end fn(...) end
    end
    function Frame:SetText(text) self._text = text end
    function Frame:GetText() return self._text end
    function Frame:SetTextColor(r, g, b) self._color = { r, g, b } end
    function Frame:GetTextColor() local c = self._color or { 1, 1, 1 } return c[1], c[2], c[3], 1 end
    function Frame:GetStringWidth() return #(tostring(self._text or "")) * 6 end
    function Frame:GetTextWidth() return #(tostring(self._text or "")) * 7 end
    function Frame:CreateFontString() return New("FontString", nil, self) end
    function Frame:CreateTexture() return New("Texture", nil, self) end
    function Frame:CreateMaskTexture() return New("MaskTexture", nil, self) end
    function Frame:IsShown() return self._shown end
    function Frame:Show()
        local was = self._shown
        self._shown = true
        if not was then RunScript(self, "OnShow") end
    end
    function Frame:Hide()
        local was = self._shown
        self._shown = false
        if was then RunScript(self, "OnHide") end
    end
    function Frame:SetShown(shown) if shown then self:Show() else self:Hide() end end
    function Frame:SetEnabled(enabled) self._disabled = not enabled end
    function Frame:IsEnabled() return not self._disabled end
    function Frame:Init() end -- PanelResizeButtonMixin's; its limits are fields the window sets
    ui = New("Frame", "UIParent")
    ui._w, ui._h = 1600, 1200
    env.UIParent = ui
    env.CreateFrame = function(kind, name, parent, template)
        local f = New(kind, name, parent, template)
        if type(name) == "string" then rawset(env, name, f) end
        return f
    end
    return New
end

suites.timeline = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local oldPathOf = {}
    for path, key in next, assert(loadfile(scriptDir .. "/settings-store.lua"))().Runner(root).Renames.Values do oldPathOf[key] = path end
    local results, observations = {}, {}
    -- "on without guides": Event reminders on and Achievement guides off, whose waypoints the pins no longer need
    -- (docs/work/2026-12-25-guides-feature); it keeps the pins' line only
    for _, boot in ipairs({ { State = "on" }, { State = "off" }, { State = "on", WithoutGuides = true } }) do
        local state, withoutGuides = boot.State, boot.WithoutGuides
        -- the switch at its old path in the boot's profile, which the migration moves to its key (as the features suite)
        local profile, tbl, segments = {}, nil, {}
        for segment in assert(oldPathOf["eventReminders.enabled"], "no old path for eventReminders.enabled"):gmatch("[^%.]+") do segments[#segments + 1] = segment end
        tbl = profile
        for depth = 1, #segments - 1 do
            tbl[segments[depth]] = tbl[segments[depth]] or {}
            tbl = tbl[segments[depth]]
        end
        tbl[segments[#segments]] = state == "on"
        local ctx = optionsEnv.New(root, c.client, { Profile = profile, BeforeLoad = withoutGuides and function(_, bootAddon)
            local load = bootAddon.Settings.Load
            bootAddon.Settings.Load = function(...)
                load(...)
                bootAddon.Settings.Set("guides.enabled", false)
            end
        end or nil })
        for _, err in ipairs(ctx.Errors) do
            results[#results + 1] = { Name = state .. "/load-error", Status = "FAIL", TargetMet = false, Line = ("timeline/%s/load-error: FAIL %s"):format(state, err) }
        end
        assert(ctx.addon.Features.IsStarted("AchievementGuides") == not withoutGuides, "the guides' switch did not reach the boot")
        local env, addon = ctx.env, ctx.addon
        local scriptErrors = {}
        local New = TimelineFrameModel(env, c.isRetail, scriptErrors)
        local owner
        env.GameTooltip = {
            SetOwner = function(_, frame) owner = frame end, IsOwned = function(_, frame) return owner == frame end,
            SetText = function() end, AddLine = function() end, Show = function() end, Hide = function() owner = nil end,
        }
        env.PixelUtil = { GetPixelToUIUnitFactor = function() return 1 end }
        env.C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 417500 end }
        env.SecondsToTime = function(seconds) return tostring(seconds) .. " s" end
        env.C_AreaPoiInfo = { GetAreaPOIInfo = function() return nil end }
        env.MenuResponse = { Refresh = 2 }
        env.C_ContentTracking = { GetTrackedIDs = function() return {} end }
        rawset(env.Enum, "ContentTrackingType", { Achievement = 2 })
        rawset(env, "GetTrackedAchievements", c.isRetail and false or function() end)

        local achievementFrame = New("Frame", "AchievementFrame")
        achievementFrame.Header = New("Frame", nil, achievementFrame)
        rawset(env, "AchievementFrame", achievementFrame)
        -- the scheduler's own names, which options-env.lua stubbed out
        local chunk = assert(loadstring(readFile(root .. "/Features/EventReminders/Data/EventScheduler.lua"), "@Features/EventReminders/Data/EventScheduler.lua"))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
        -- the login load done: the boot runs its tasks but not the load's end, which marks the special categories made
        addon.LoadState.AreSpecialCategoriesLoaded = function() return true end
        if addon.Gui.EventReminderSideButtonSystem then addon.Gui.EventReminderSideButtonSystem.Refresh = function() end end
        if addon.Gui.EventReminderAlertSystem then addon.Gui.EventReminderAlertSystem.HoldBack = function() end end
        -- the core's calendar cache: only the holiday a scenario puts on
        local holiday, holidayId
        for id in next, addon.Data.Events[env.KrowiAF.Enum.EventType.Calendar] do
            if not holidayId or id < holidayId then holidayId = id end
        end
        addon.EventData.GetNextEventOccurance = function(id)
            if holiday and id == holidayId then return holiday end
        end
        -- Siege on Dragonbane Keep's achievements earned
        local earned = {}
        local siege = c.isRetail and addon.Data.Events[env.KrowiAF.Enum.EventType.World][7104]
        local function Earn(category)
            for _, achievement in next, category.Achievements or {} do earned[achievement.Id] = true end
            for _, child in next, category.Children or {} do Earn(child) end
        end
        if siege and siege.Category then Earn(siege.Category) end
        env.GetAchievementInfo = function(id) return id, "Achievement " .. tostring(id), 10, earned[id] == true end
        if state == "on" and addon.Features.IsStarted("EventReminders") then
            addon.EventReminders.Timeline.LoadButton(achievementFrame.Header) -- the window's header row makes it (Gui/HeaderButtons.lua)
        end
        addon.Tests = addon.Tests or { Suites = {}, Ready = {}, Async = {} }
        for _, rel in ipairs({ "Tests/Events.lua", "Tests/Timeline.lua" }) do
            local testChunk = assert(loadstring(readFile(root .. "/" .. rel), "@" .. rel))
            setfenv(testChunk, env)
            testChunk("Krowi_AchievementFilter", addon)
        end
        local runEnv = {
            IsRetail = function() return c.isRetail end,
            SetHoliday = function(startTime, endTime)
                holiday = startTime and { StartTime = startTime, EndTime = endTime } or nil
                return holidayId
            end,
        }
        local ok, got = pcall(addon.Tests.Timeline.Run, runEnv, observations)
        if not ok then
            results[#results + 1] = { Name = state .. "/run-error", Status = "FAIL", TargetMet = false, Line = ("timeline/%s/run-error: FAIL %s"):format(state, tostring(got)) }
        else
            for _, r in ipairs(got) do
                if withoutGuides then
                    if r.Name == "map-pins" then
                        r.Name = "without-guides/" .. r.Name
                        r.Line = r.Line:gsub("^timeline/", "timeline/without-guides/")
                        results[#results + 1] = r
                    end
                elseif (r.Name == "entry-points-off") == (state == "off") then
                    results[#results + 1] = r
                end
            end
        end
        -- the game's live-lua-errors step, which BugGrabber feeds there: a FAIL line for the errors of the window's scripts
        local seen, distinct = {}, {}
        for _, err in ipairs(scriptErrors) do
            local text = err:gsub("^.-:%d+: ", "")
            if not seen[text] then seen[text] = true distinct[#distinct + 1] = text end
        end
        if #scriptErrors > 0 then
            results[#results + 1] = { Name = state .. "/script-errors", Status = "FAIL", TargetMet = false,
                Line = ("timeline/%s/script-errors: FAIL %d (%s)"):format(state, #scriptErrors, table.concat(distinct, "; ")) }
        else
            observations[#observations + 1] = state .. ": script errors: none"
        end
    end
    return results, "Tests/Timeline.lua", observations
end

-- The in-game runner itself, headless only (docs/work/2026-11-08-test-run-history): Tests/Tests.lua in an environment of
-- its own with the few game calls it makes stubbed, driven through /kaftest with fake suites that each pass one check.
-- Its frames draw nothing, its timers run once the command returns, there is no kit marker (KrowiGameInput) and debug mode
-- is on. The scenarios run in order on the same History.
local runnerScenarios = {
    -- a /kaftest run of 12 entries, from an empty History: how many runs History holds once the run's summary is up
    {Name = "run-of-12-keeps-12", Recorded = "12", Target = "12"},
    -- then one /kaftest <suite> on its own: how many runs History holds after it
    {Name = "single-run-trims-to-10", Recorded = "10", Target = "10"},
    -- /kaftest run a, p, b, with p marked as needing the achievement window's first draw: the order the suites ran in
    {Name = "first-draw-first", Recorded = "p,a,b", Target = "p,a,b"},
    -- a /kaftest run of 12 other entries, History full from the runs above, while a run from outside it reports in
    -- between (as a /kaftest login run 5 s after the reload can): how many of the 12 runs History holds after the summary
    {Name = "outside-run-keeps-all", Recorded = "12", Target = "12"},
    -- a /kaftest login run set, then PLAYER_ENTERING_WORLD as a zone change (neither login nor reload) and as a reload,
    -- through the frame Tests.lua listens on (docs/work/2026-11-25-unused-ace): the suites each one ran
    {Name = "login-run-on-reload", Recorded = "zone=[] reload=[a]", Target = "zone=[] reload=[a]"},
    -- /kaftest matrix narrowed to some steps and suites (docs/work/2026-12-12-affected-suites), with two features that
    -- switch (F1, F2) and one that does not (DM): the plan it sets
    {Name = "matrix-narrowed", Recorded = "steps=all-on,F1-alone suites=a,b narrowed=yes", Target = "steps=all-on,F1-alone suites=a,b narrowed=yes"},
    -- a narrowed plan with one step, run through the reload it asks for: the suites the step ran, and which record the end
    -- wrote (Last is the whole run's, which the release gate reads)
    {Name = "matrix-narrowed-across-reload", Recorded = "ran=a,b last=none narrowed=all-off", Target = "ran=a,b last=none narrowed=all-off"},
    -- refused, nothing set: an unknown step, an unknown suite, a probe as a suite, a suite list without steps, a second |,
    -- a list that reduces to nothing
    {Name = "matrix-refused", Recorded = "nope=none |nope=none |scheduler=none |a=none ||=none ,=none", Target = "nope=none |nope=none |scheduler=none |a=none ||=none ,=none"},
    -- a name given twice counts once
    {Name = "matrix-repeated-name", Recorded = "steps=all-on suites=a narrowed=yes", Target = "steps=all-on suites=a narrowed=yes"},
    -- no arguments: the whole matrix, as before
    {Name = "matrix-no-arguments", Recorded = "steps=all-on,all-off,F1-alone,F2-alone suites=all narrowed=no", Target = "steps=all-on,all-off,F1-alone,F2-alone suites=all narrowed=no"},
    -- every step and every suite named: recorded as a whole run
    {Name = "matrix-every-name-is-whole", Recorded = "narrowed=no", Target = "narrowed=no"},
    -- a plan saved before narrowing existed (no Narrowed field), run to its end: the record it writes
    {Name = "matrix-old-plan-is-whole", Recorded = "last=all-on narrowed=none", Target = "last=all-on narrowed=none"},
}

suites.runner = function(c)
    local function NoDrawFrame() -- every method does nothing; the summary panel reads only its text's height
        return setmetatable({}, { __index = function(_, method)
            if method == "GetStringHeight" then return function() return 12 end end
            if method == "CreateTexture" or method == "CreateFontString" then return function() return NoDrawFrame() end end
            return function() end
        end })
    end
    local timers = {}
    -- A frame that keeps the events it registers and its OnEvent script, so Fire can call it as the game would
    local eventFrames = {}
    local function EventFrame()
        local frame, events = NoDrawFrame(), {}
        rawset(frame, "RegisterEvent", function(_, event) events[event] = true end)
        rawset(frame, "SetScript", function(_, name, fn) if name == "OnEvent" then events.OnEvent = fn end end)
        eventFrames[#eventFrames + 1] = { Frame = frame, Events = events }
        return frame
    end
    local function Fire(event, ...)
        for _, f in ipairs(eventFrames) do
            if f.Events[event] and f.Events.OnEvent then f.Events.OnEvent(f.Frame, event, ...) end
        end
    end
    -- Lua's own library falls through; every other global is nil unless stubbed here, so KrowiAF_DebugTable starts empty
    local env = setmetatable({
        CreateFrame = function() return EventFrame() end,
        UIParent = NoDrawFrame(),
        C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end },
        date = os.date,
        GetBuildInfo = c.env.GetBuildInfo,
        Screenshot = function() end,
        strsplit = c.env.strsplit,
        strtrim = c.env.strtrim,
        tinsert = table.insert,
        tremove = table.remove,
        sort = table.sort,
        InCombatLockdown = function() return false end,
        CopyTable = c.env.CopyTable,
        print = function() end,
        SlashCmdList = {},
        CallErrorHandler = function(err) return err end,
        debugstack = function() return "stack" end,
        UnitName = function() return "Tester" end,
        GetRealmName = function() return "Realm" end,
    }, { __index = _G })
    -- the feature registry as the matrix reads it: two features that switch and one that does not
    local switches = { F1 = true, F2 = true }
    local featureList = { { Name = "F1", Switch = "f1" }, { Name = "F2", Switch = "f2" }, { Name = "DM" } }
    -- the write check around each suite (Tests/SavedWrites.lua) as a clean check: this suite is about the run's history
    local addon = {
        Diagnostics = { DebugEnabled = function() return true end },
        Options = { db = { profile = {} } },
        Metadata = { Version = "0.0" },
        Features = {
            List = function() return featureList end,
            GetSwitch = function(name) return switches[name] end,
            SetSwitch = function(name, on) switches[name] = on end,
        },
        Settings = { Set = function() end },
        -- the debug table's owner on the rig's own KrowiAF_DebugTable, which starts empty (SavedVariables/DebugTable.lua)
        SavedVariables = { StopWriteLog = function() end, DebugTable = {
            Get = function(key) return env.KrowiAF_DebugTable and env.KrowiAF_DebugTable[key] end,
            Table = function(key)
                env.KrowiAF_DebugTable = env.KrowiAF_DebugTable or {}
                env.KrowiAF_DebugTable[key] = env.KrowiAF_DebugTable[key] or {}
                return env.KrowiAF_DebugTable[key]
            end,
            Set = function(key, value)
                env.KrowiAF_DebugTable = env.KrowiAF_DebugTable or {}
                env.KrowiAF_DebugTable[key] = value
            end,
        } },
        SavedWrites = {
            Start = function() return { Log = { Paths = {} }, Before = {} } end,
            Check = function() return { Unlogged = {}, Pending = {}, PendingKeys = {}, Covered = 0 } end,
            Report = function() return nil, "saved-writes: clean" end,
        },
    }
    local chunk = assert(loadstring(readFile(root .. "/Tests/Tests.lua"), "@Tests/Tests.lua"))
    setfenv(chunk, env)
    chunk("Krowi_AchievementFilter", addon)
    local tests = addon.Tests
    local order = {}
    local function FakeSuite(name)
        tests.Suites[name] = function()
            order[#order + 1] = name
            return { { Name = "check", Status = "PASS", Line = name .. "/check: PASS" } }, {}
        end
    end
    for n = 1, 12 do FakeSuite("s" .. n) end
    FakeSuite("a")
    FakeSuite("p")
    FakeSuite("b")
    for n = 1, 12 do FakeSuite("t" .. n) end
    FakeSuite("x")
    FakeSuite("scheduler") -- a probe (Tests.lua's tests.Probes): never a matrix suite
    local t6 = tests.Suites.t6
    tests.Suites.t6 = function() -- x, from outside the run, reports first
        tests.Run("x")
        return t6()
    end
    local function Command(text) -- what typing the command does, then the timers it started, the summary's among them
        env.SlashCmdList.KAFTEST(text)
        while #timers > 0 do table.remove(timers, 1)() end
    end
    local function Kept()
        return tostring(#env.KrowiAF_DebugTable.Tests.History)
    end
    local function RunTimers() while #timers > 0 do table.remove(timers, 1)() end end
    local function Matrix()
        local saved = env.KrowiAF_DebugTable.Tests
        saved.Matrix = saved.Matrix or {}
        return saved.Matrix
    end
    local function AllMatrixSuites()
        local names = {}
        for name in pairs(tests.Suites) do if not tests.Probes[name] then names[#names + 1] = name end end
        table.sort(names)
        return names
    end
    local function DescribePlan()
        local plan = Matrix().Pending
        if not plan then return "none" end
        local steps = {}
        for i, step in ipairs(plan.Steps) do steps[i] = step.Name end
        local suites = #plan.Suites == #AllMatrixSuites() and "all" or table.concat(plan.Suites, ",")
        return ("steps=%s suites=%s narrowed=%s"):format(table.concat(steps, ","), suites, plan.Narrowed and "yes" or "no")
    end
    local function StopMatrix()
        if Matrix().Pending then Command("matrix stop") end
    end
    local function RunPlanToEnd()
        for _ = 1, 10 do
            if not Matrix().Pending then return end
            Fire("PLAYER_ENTERING_WORLD", false, true)
            RunTimers()
        end
    end
    local function RecordSteps(record)
        if not record then return "none" end
        local names = {}
        for i, step in ipairs(record.Steps) do names[i] = step.Name end
        return table.concat(names, ",")
    end
    local reads = {
        ["run-of-12-keeps-12"] = function()
            local entries = {}
            for n = 1, 12 do entries[n] = "s" .. n end
            Command("run " .. table.concat(entries, ", "))
            return Kept()
        end,
        ["single-run-trims-to-10"] = function()
            Command("s1")
            return Kept()
        end,
        ["first-draw-first"] = function()
            tests.FirstDraw.p = true -- Tests.lua's own table: without it the scenario fails
            order = {}
            Command("run a, p, b")
            return table.concat(order, ",")
        end,
        ["outside-run-keeps-all"] = function()
            local entries = {}
            for n = 1, 12 do entries[n] = "t" .. n end
            Command("run " .. table.concat(entries, ", "))
            local kept = 0
            for _, run in ipairs(env.KrowiAF_DebugTable.Tests.History) do
                if run.Suite:match("^t%d+$") then kept = kept + 1 end
            end
            return tostring(kept)
        end,
        ["login-run-on-reload"] = function()
            local saved = env.KrowiAF_DebugTable.Tests
            saved.RunOnLogin = "a"
            local function RunTimers() while #timers > 0 do table.remove(timers, 1)() end end
            order = {}
            Fire("PLAYER_ENTERING_WORLD", false, false)
            RunTimers()
            local zone = table.concat(order, ",")
            order = {}
            Fire("PLAYER_ENTERING_WORLD", false, true)
            RunTimers()
            saved.RunOnLogin = nil
            return ("zone=[%s] reload=[%s]"):format(zone, table.concat(order, ","))
        end,
        ["matrix-narrowed"] = function()
            Command("matrix all-on, F1-alone | b, a")
            local got = DescribePlan()
            StopMatrix()
            return got
        end,
        ["matrix-narrowed-across-reload"] = function()
            Matrix().Last, Matrix().LastNarrowed = nil, nil
            Command("matrix all-off | b, a")
            order = {}
            Fire("PLAYER_ENTERING_WORLD", false, true)
            RunTimers()
            local ran = table.concat(order, ",")
            StopMatrix()
            return ("ran=%s last=%s narrowed=%s"):format(ran, RecordSteps(Matrix().Last), RecordSteps(Matrix().LastNarrowed))
        end,
        ["matrix-refused"] = function()
            local got = {}
            for _, case in ipairs({ { "nope", "nope" }, { "|nope", "all-on | nope" }, { "|scheduler", "all-on | scheduler" },
                { "|a", "| a" }, { "||", "all-on | a | b" }, { ",", "," } }) do
                Command("matrix " .. case[2])
                got[#got + 1] = case[1] .. "=" .. (Matrix().Pending and "set" or "none")
                StopMatrix()
            end
            return table.concat(got, " ")
        end,
        ["matrix-repeated-name"] = function()
            Command("matrix all-on, all-on | a, a")
            local got = DescribePlan()
            StopMatrix()
            return got
        end,
        ["matrix-no-arguments"] = function()
            Command("matrix")
            local got = DescribePlan()
            StopMatrix()
            return got
        end,
        ["matrix-every-name-is-whole"] = function()
            Command("matrix all-on, all-off, F1-alone, F2-alone | " .. table.concat(AllMatrixSuites(), ", "))
            local got = DescribePlan():match("narrowed=%a+") or DescribePlan()
            StopMatrix()
            return got
        end,
        ["matrix-old-plan-is-whole"] = function()
            Matrix().Last, Matrix().LastNarrowed = nil, nil
            Command("matrix all-on | a")
            if Matrix().Pending then Matrix().Pending.Narrowed = nil end
            RunPlanToEnd()
            StopMatrix()
            return ("last=%s narrowed=%s"):format(RecordSteps(Matrix().Last), RecordSteps(Matrix().LastNarrowed))
        end,
    }
    local results = {}
    for _, scenario in ipairs(runnerScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("runner/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The login data load when one piece of it fails (docs/work/337-handynotes-categories): the runner (Data/TaskRunner.lua),
-- what it records (Data/LoadDiagnostics.lua), the category build per tab tree (Api/CategoryDataApi.lua, Data/Data.lua),
-- the text of a tab without categories (Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua) and the
-- achievement cache's coroutine (Data/AchievementCache.lua). Headless only: a real login cannot be made to fail without
-- changing data. Each scenario builds a client of its own, since the runner keeps its place in a file-level variable.
local loaderScenarios = {
    -- groups A (its second task raises, in a timer slice), B and C: the tasks that ran, the finish callback's calls, and
    -- the errors that left the slice they ran in
    {Name = "task-error-later-groups", Recorded = "ran=a1,a3,b1,c1 finish=1 escaped=0", Target = "ran=a1,a3,b1,c1 finish=1 escaped=0"},
    -- the same load: the error handler's calls and what the load recorded
    {Name = "task-error-reported", Recorded = "handler=1 recorded=TaskFailed@Test A", Target = "handler=1 recorded=TaskFailed@Test A"},
    -- the failing task in the load's first slice, which runs inside the PLAYER_LOGIN handler: the handler's next step
    {Name = "task-error-first-slice", Recorded = "after=yes ran=a1,a3,b1,c1", Target = "after=yes ran=a1,a3,b1,c1"},
    -- one table of groups (docs/work/2026-12-27-data-load), every task over the budget, so a frame each: a group added by the
    -- run's last task, a second start while it runs, and a run started after it ended
    {Name = "groups-added-and-second-run", Recorded = "ran=a1,b1,b2 then c1,c2 finish=1,1", Target = "ran=a1,b1,b2 then c1,c2 finish=1,1"},
    -- a group added, with its start, after the last task and before the frame that would end the run
    {Name = "group-added-after-last-task", Recorded = "ran=a1,b1,b2 finish=1", Target = "ran=a1,b1,b2 finish=1"},
    -- the tasks a frame does with nothing over the budget: o has its frame to itself, p would but has nothing to do; then
    -- the same with the load held for two frames
    {Name = "task-with-own-frame", Recorded = "frames a1,a2 | o | a3,p,a4", Target = "frames a1,a2 | o | a3,p,a4"},
    {Name = "load-held", Recorded = "frames - | - | a1,a2 | o | a3,p,a4", Target = "frames - | - | a1,a2 | o | a3,p,a4"},
    -- held in a frame that is long by itself, as right after a login: the load goes on in it
    {Name = "load-held-in-long-frames", Recorded = "frames a1,a2 | o | a3,p,a4", Target = "frames a1,a2 | o | a3,p,a4"},
    -- held in frames of 20 ms, slower than the target but not long: the load waits
    {Name = "load-held-in-slower-frames", Recorded = "frames - | - | a1,a2 | o | a3,p,a4", Target = "frames - | - | a1,a2 | o | a3,p,a4"},
    -- a task whose question for a frame of its own raises: reported, and the load goes on, the task included
    {Name = "own-frame-question-raises", Recorded = "frames a1,o,a2 handler=1", Target = "frames a1,o,a2 handler=1"},
    -- a run started at the end of other work of the same frame, 8 of the 8.3 ms spent: what still fits is one task
    {Name = "run-in-rest-of-frame", Recorded = "frames a1 | a2,o,a3", Target = "frames a1 | a2,o,a3"},
    -- a task that can pause (12 steps of 1 ms), after another in the same frame; then one that raises after a pause
    {Name = "task-that-pauses", Recorded = "frames a1,p1,p2,p3,p4,p5,p6,p7,p8 | p9,p10,p11,p12,a2", Target = "frames a1,p1,p2,p3,p4,p5,p6,p7,p8 | p9,p10,p11,p12,a2"},
    {Name = "pausing-task-that-raises", Recorded = "frames p1,p2,p3,p4,p5,p6,p7,p8,p9 | p10,p1,p2,a1 handler=1 recorded=TaskFailed@Test P", Target = "frames p1,p2,p3,p4,p5,p6,p7,p8,p9 | p10,p1,p2,a1 handler=1 recorded=TaskFailed@Test P"},
    -- the same with an error handler that raises itself
    {Name = "pausing-task-handler-raises", Recorded = "frames p1,a1", Target = "frames p1,a1"},
    -- whether the features' start gets a frame of its own: without saved Pop Outs, with one, with one but not kept, with
    -- one while Pop Out is off
    {Name = "pop-outs-own-frame", Recorded = "none=no saved=yes not kept=no off=no", Target = "none=no saved=yes not kept=no off=no"},
    -- the view reset in a window whose tab button was made before the tab had its categories: the category it goes to
    {Name = "reset-view-after-early-window", Recorded = "first, search cleared", Target = "first, search cleared"},
    -- the task that starts the walk hands it when the load's work in this frame began
    {Name = "walk-gets-slice-start", Recorded = "given", Target = "given"},
    -- a tree, then a plugin's, that names a tab nobody registered: the other tabs keep their categories
    {Name = "tree-with-unknown-tab", Recorded = "Achievements=yes Expansions=yes Events=yes PvP=yes Specials=yes; plugin tabs=6/6", Target = "Achievements=yes Expansions=yes Events=yes PvP=yes Specials=yes; plugin tabs=6/6"},
    -- an achievement selected while its category has no tab yet, while the tab's tree is being made, and after a load
    -- whose step for that tab failed; and whether Blizzard's own function takes it, during the load and after that one
    {Name = "select-during-load", Recorded = "still loading, still loading, nothing; Blizzard's own=no,yes", Target = "still loading, still loading, nothing; Blizzard's own=no,yes"},
    -- the real data load and Blizzard's tab, paused wherever it can and not at all: whether every category, tab and chain
    -- is the same, in order, with another walk sorting the ids while Blizzard's tab pauses; the tabs seen before their
    -- tree was done, and in how many steps Blizzard's categories came
    {Name = "load-paused-everywhere", Recorded = "same=yes pauses in trees=yes in blizzard=yes shown early=0 blizzard steps=1", Target = "same=yes pauses in trees=yes in blizzard=yes shown early=0 blizzard steps=1"},
    -- a tree that raises halfway, then the next: the tab keeps what its tree had made, as before trees could pause
    {Name = "category-tree-error-halfway", Recorded = "PvP=1 Specials=yes", Target = "PvP=1 Specials=yes"},
    -- the walk started 5 ms into a frame: the ids it has read by the end of its start, of that frame and of the next, at
    -- 1 ms an id, and the slice the second sort falls in
    {Name = "walk-in-rest-of-frame", Recorded = "ids=4 then 4 then 13 sorts=1 then 2", Target = "ids=4 then 4 then 13 sorts=1 then 2"},
    -- the achievement walk while the load is held: the ids three frames read, then the time its finish hands on
    {Name = "walk-held", Recorded = "read=0 then finished, frame time given", Target = "read=0 then finished, frame time given"},
    -- the same in frames that are long by themselves: it goes on
    {Name = "walk-held-in-long-frames", Recorded = "read=yes", Target = "read=yes"},
    -- the lists after the walk on the whole addon, every batch longer than a frame and the ids in another order at
    -- each frame, as another walk leaves them: the frames that read the calendar, the most months selected in one and whether one had
    -- other work; the ids each list holds once, of those it should; and that loaded came once and last
    {Name = "lists-over-frames", Recorded = "calendar=13 frames, 2 selections, alone tracking=250/250 recent=all limited=all loaded=1, last",
        Target = "calendar=13 frames, 2 selections, alone tracking=250/250 recent=all limited=all loaded=1, last"},
    -- a login with Event reminders on: the frames of its calendar read, the passes and whether the calendar was read by then
    {Name = "reminders-after-calendar-read", Recorded = "frames=13 active=read upcoming=read held=no", Target = "frames=13 active=read upcoming=read held=no"},
    -- the lists after the walk on the whole addon (options-env.lua): one that raises and one whose tasks cannot be made;
    -- the lists that filled, how often loaded was said and the errors handed over
    {Name = "list-that-fails", Recorded = "filled=Excluded loaded=1 errors=2", Target = "filled=Excluded loaded=1 errors=2"},
    -- three groups without an error: the order and one finish, unchanged by the fix
    {Name = "no-error-same-order", Recorded = "ran=a1,a2,b1,c1 finish=1 escaped=0 handler=0", Target = "ran=a1,a2,b1,c1 finish=1 escaped=0 handler=0"},
    -- How much of the load one frame takes: half a frame at targetFPS, else at the actual frame rate, else at 60 (#568),
    -- and within what the game's own slider for the target allows, 8 to 200 FPS.
    -- Written <targetFPS>/<frame rate>=<tasks or ids of 1 ms in the first slice>
    {Name = "slice-data-load", Recorded = "60/30=9 30/60=17 0/30=17 0/120=5 0/0=9 nil/30=17 nil/0=9 0/1=63 1/60=63 0/1000=3", Target = "60/30=9 30/60=17 0/30=17 0/120=5 0/0=9 nil/30=17 nil/0=9 0/1=63 1/60=63 0/1000=3"},
    {Name = "slice-cache-walk", Recorded = "60/30=9 30/60=17 0/30=17 0/120=5 0/0=9 nil/30=17 nil/0=9 0/1=63 1/60=63 0/1000=3", Target = "60/30=9 30/60=17 0/30=17 0/120=5 0/0=9 nil/30=17 nil/0=9 0/1=63 1/60=63 0/1000=3"},
    -- The kinds of data (docs/work/2026-12-24-one-data-loader, Data/DataLoader.lua): the order they load in, and what is
    -- wrong in a description: a field missing, an owner that is neither the core nor a feature, a table or function
    -- KrowiAF lacks, a registry of data files no kind describes
    {Name = "kinds-described", Recorded = "Achievement,CustomCriteria,Category,Event,Tooltip,Zone,Guide,TransmogSet,PetBattleLink wrong=none",
        Target = "Achievement,CustomCriteria,Category,Event,Tooltip,Zone,Guide,TransmogSet,PetBattleLink wrong=none"},
    -- a feature's kind (docs/work/2026-12-25-transmog-feature, Features.AddDataKind) beside a core kind, the feature
    -- started or not: the groups queued, and the achievements of the real load with their transmog sets while it is off
    {Name = "kind-of-a-feature", Recorded = "started=Achievement,TransmogSet not started=Achievement with sets=0",
        Target = "started=Achievement,TransmogSet not started=Achievement with sets=0"},
    -- another addon's calls of the pet battle links' three functions (docs/work/2026-12-25-pet-battle-links), the feature
    -- started or not: the parts achievement 6 has a link for, and whether a call raised
    {Name = "links-from-a-plugin", Recorded = "started=2 raised=no not started=none raised=no", Target = "started=2 raised=no not started=none raised=no"},
    -- another addon's calls of the guides' two functions (docs/work/2026-12-25-guides-feature), the feature started or not:
    -- its own AddGuideData for achievement 6, an entry of the builder put into the table before the login load, for 7,
    -- and whether the first raised
    {Name = "guide-from-a-plugin", Recorded = "started=6,7 raised=no not started=none raised=no", Target = "started=6,7 raised=no not started=none raised=no"},
    -- c refers to a and b, b to a, described as c, d, b, a
    {Name = "kinds-order", Recorded = "a,b,c,d", Target = "a,b,c,d"},
    {Name = "kinds-bad-reference", Recorded = "a refers to x, which is not described; b refers to a, which refers back to it; c refers to a, which refers back to it; a refers to a, which refers back to it; a is described twice",
        Target = "a refers to x, which is not described; b refers to a, which refers back to it; c refers to a, which refers back to it; a refers to a, which refers back to it; a is described twice"},
    -- the real data load with the PvP tree replaced by an injection whose target key does not exist: which tabs have
    -- categories
    {Name = "category-tree-error", Recorded = "Achievements=yes Expansions=yes Events=yes PvP=no Specials=yes",
        Target = "Achievements=yes Expansions=yes Events=yes PvP=no Specials=yes"},
    -- the real data load with seven plugin trees, one an injection whose target key does not exist: how many of the six
    -- good ones made their category, and how many of the five tabs have categories
    {Name = "plugin-tree-error", Recorded = "plugins=6/6 tabs=5", Target = "plugins=6/6 tabs=5"},
    -- the text of a tab without categories while the load runs and once it has finished
    {Name = "window-text-after-failure", Recorded = "before=Categories not loaded after=Categories failed to load", Target = "before=Categories not loaded after=Categories failed to load"},
    -- the cache's work raises: the error handler's calls and the finish callbacks' calls
    {Name = "cache-error", Recorded = "handler=1 finish=1", Target = "handler=1 finish=1"},
    -- The load state (docs/work/2026-12-04-early-login-reads, Data/LoadState.lua): before its Trigger, a function waiting
    -- and the question; after it, a late ContinueOn, a second Trigger, and a waiting function that errors among others
    {Name = "load-state", Recorded = "before=no waited=1 late=1 twice=1 handler=1 others=2", Target = "before=no waited=1 late=1 twice=1 handler=1 others=2"},
    -- the end of the load with the Specials tree failed (seen in game at #337's look gate, 2026-12-04): whether
    -- SpecialCategories:Load runs, and which tabs get their special categories
    {Name = "special-categories-tab-without-tree", Recorded = "load=ok summary=Achievements,Expansions,Events,PvP", Target = "load=ok summary=Achievements,Expansions,Events,PvP"},
    -- the world map button clicked before the special categories exist: the map hidden, the chat line
    {Name = "map-button-during-data-load", Recorded = "hidden=0 line=Still loading try again", Target = "hidden=0 line=Still loading try again"},
    -- "show all results" (as a category) clicked before the special categories exist
    {Name = "search-all-during-data-load", Recorded = "line=Still loading try again preview=open", Target = "line=Still loading try again preview=open"},
    -- Up and Down in the search box before anything was searched, so without results (an error on each key before the
    -- fix), then with the preview open: the preview's calls
    {Name = "search-arrows-without-results", Recorded = "before=none after=previous 3,next 3", Target = "before=none after=previous 3,next 3"},
    -- the window open, then a tab without categories selected (the frame already shown, so no OnShow): the text shown,
    -- and whether the categories list still holds the tab before's categories
    {Name = "tab-switch-without-categories", Recorded = "text=Categories failed to load list=cleared", Target = "text=Categories failed to load list=cleared"},
    -- "Required for" (docs/work/2026-12-05-required-for): achievement 1, a criterion of achievement 2, asked for the
    -- achievements it is required for. Before the fix, asked while the login's cache walk ran, it was stored empty and
    -- stayed so until /reload ("during=0 after=0", row 40 of docs/codebase-analysis.md, found in the 2026-12-04 deep
    -- dive; reproduced headlessly, no client was available on 2026-12-05). It now reads only a finished walk's list
    {Name = "required-for-during-walk", Recorded = "during=0 after=1", Target = "during=0 after=1"},
    -- asked before the login starts the walk: whether the question started it ("walk=started after=0" before the fix),
    -- and the answer once the walk is done
    {Name = "required-for-before-walk", Recorded = "walk=not started after=1", Target = "walk=not started after=1"},
    -- asked while the Data Manager walks again (Ignore unticked for the logged-in character), the login's walk done:
    -- "during=0 after=0" before the fix; it now reads the walk that finished before
    {Name = "required-for-during-rebuild", Recorded = "during=1 after=1", Target = "during=1 after=1"},
    -- asked only after the walk: right before the fix too
    {Name = "required-for-after-walk", Recorded = "after=1", Target = "after=1"},
}

suites.loader = function(c)
    local tabNames = { "Achievements", "Expansions", "Events", "PvP", "Specials" }
    -- A tree whose parse raises the way a plugin's injection with a mistyped target key does (Api/CategoryDataApi.lua)
    local function BadTree() return { _v2 = true, _injection = true, TargetId = "LoaderTestNoSuchKey" } end

    local function Runner(stepClock)
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local r = { env = env, addon = addon, timers = {}, handled = {}, ran = {}, finished = 0, escaped = 0 }
        local clock = 0
        env.C_Timer = { After = function(_, fn) r.timers[#r.timers + 1] = fn end }
        env.GetTickTime = function() return 1 / 60 end
        env.debugprofilestop = function() if stepClock then clock = clock + 1000 end return clock end -- every task over the budget
        env.GetFramerate = function() return 60 end
        env.C_CVar = { GetCVar = function() return nil end }
        env.CallErrorHandler = function(err) r.handled[#r.handled + 1] = tostring(err) return err end
        addon.Data = {}
        client.loadAddonFile("Data/LoadDiagnostics.lua")
        client.loadAddonFile("Data/TaskRunner.lua")
        function r.Task(name) return function() r.ran[#r.ran + 1] = name end end
        function r.Fail(name) return function() error("forced failure in " .. name) end end
        function r.Group(source, ...) return { { addon.Data.LoadDiagnostics.SetSource, "Test", source }, ... } end
        function r.Groups() -- registered as Data.lua does, each in front, so A runs first
            return { r.Group("C", r.Task("c1")), r.Group("B", r.Task("b1")), r.Group("A", r.Task("a1"), r.Fail("a2"), r.Task("a3")) }
        end
        function r.Start(groups) addon.StartTasksGroups(groups, function() r.finished = r.finished + 1 end) end
        function r.Drain()
            while #r.timers > 0 do
                if not pcall(table.remove(r.timers, 1)) then r.escaped = r.escaped + 1 end
            end
        end
        function r.Load(groups)
            if not pcall(r.Start, groups) then r.escaped = r.escaped + 1 end
            r.Drain()
        end
        return r
    end

    local function DataLoad(prepare, hooks)
        local clientEnv = assert(loadfile(headlessDir .. "/client-env.lua"))()
        local ctx = clientEnv.New(root, c.client)
        local loadErrors = {}
        local function fail(label) return function(_, err) loadErrors[#loadErrors + 1] = label .. ": " .. tostring(type(err) == "table" and err.msg or err) end end
        ctx:LoadFiles{ ParseError = fail("parse"), RuntimeError = fail("load") }
        assert(#loadErrors == 0, "data files failed to load (run load-data.lua): " .. tostring(loadErrors[1]))
        ctx.env.CallErrorHandler = function(err) return err end
        prepare(ctx:KrowiAF(), ctx.addon)
        if hooks and hooks.NoRun then -- queued as the login does, for the caller to run
            ctx:KrowiAF().LoadTabs()
            ctx:KrowiAF().CreateBuildVersions()
            ctx.addon.DataLoader.QueueTasks("Login")
            return ctx
        end
        ctx:RunPipeline(hooks or {})
        return ctx
    end
    -- The first slice of a load whose every piece of work takes 1 ms, per targetFPS and actual frame rate
    local function Slices(load)
        local parts = {}
        for _, case in ipairs({ { "60", 30 }, { "30", 60 }, { "0", 30 }, { "0", 120 }, { "0", 0 }, { nil, 30 }, { nil, 0 }, { "0", 1 }, { "1", 60 }, { "0", 1000 } }) do
            local client = BuildClient(c.client)
            local env, clock = client.env, 0
            env.C_CVar = { GetCVar = function(name) if name == "targetFPS" then return case[1] end end }
            env.GetFramerate = function() return case[2] end
            env.debugprofilestop = function() return clock end
            env.debugstack = function() return "stack" end
            env.CallErrorHandler = function(err) return err end
            local ok, whole = pcall(load, env, client, function() clock = clock + 1 end)
            parts[#parts + 1] = ("%s/%d=%s"):format(tostring(case[1]), case[2], not ok and "error" or whole and "all" or tostring(clock))
        end
        return table.concat(parts, " ")
    end
    local function TabsWithCategories(ctx)
        local parts = {}
        for _, name in ipairs(tabNames) do
            local tab = ctx.addon.Tabs and ctx.addon.Tabs[name]
            parts[#parts + 1] = name .. "=" .. (tab == nil and "-" or (tab.Categories and "yes" or "no"))
        end
        return table.concat(parts, " ")
    end
    -- The achievement cache's walk (Data/AchievementCache.lua) over two achievements, 1 a criterion (type 8) of 2, and
    -- GetRequiredForIds (Objects/Achievement.lua) on the real load state. Every achievement runs over the walk's time
    -- budget, so it yields after each one and its helper frame's OnUpdate resumes it, as each frame does in the game;
    -- the login's walk triggers the load state at its end the way Data/Data.lua does
    local function RequiredForWalk()
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        local clock, frames = 0, {}
        env.UnitGUID = function() return "Player-1-00000001" end
        env.C_CVar = { GetCVar = function() return nil end }
        env.GetFramerate = function() return 60 end
        env.GetTickTime = function() return 1 / 60 end
        env.debugprofilestop = function() clock = clock + 1000 return clock end
        env.CallErrorHandler = function(err) return err end
        env.GetAchievementNumCriteria = function(id) return id == 2 and 1 or 0 end
        env.GetAchievementCriteriaInfo = function(id) if id == 2 then return "Achievement 1", 8, false, 0, 1, "", 0, 1 end end
        local createFrame = env.CreateFrame
        env.CreateFrame = function(...) local frame = createFrame(...) frames[#frames + 1] = frame return frame end
        env.GetAchievementInfo = function(id)
            if id == 1 or id == 2 then -- account-wide, not earned
                return id, "Achievement " .. id, 10, false, nil, nil, nil, "", 0x00020000, 134400, "", false, false, "", false
            end
            -- nil: an id the game does not know
        end
        addon.Data = { Achievements = {}, AchievementIds = { 1, 2 }, SortAchievementIds = function() end,
            AddAchievementIfNil = function(id) return false, addon.Data.Achievements[id] end,
            SavedData = { CharacterData = { Upsert = function() return {} end }, AchievementData = { IgnoreAchievement = function() return false end } } }
        addon.Objects = {}
        client.loadAddonFile("Data/LoadState.lua")
        client.loadAddonFile("Data/TaskRunner.lua")
        client.loadAddonFile("Data/AchievementCache.lua")
        client.loadAddonFile("Objects/Achievement.lua")
        local helper = frames[1]
        local w = { env = env, addon = addon }
        function w.Frame() helper:GetScript("OnUpdate")(helper) end
        function w.Started() return helper:GetScript("OnUpdate") ~= nil end
        function w.StartLogin() addon.BuildCacheAsync(function() addon.LoadState.TriggerOnCacheBuilt() end) end
        function w.StartRebuild() addon.ResetCache() addon.BuildCacheAsync(function() end) end -- the Data Manager's (Features/DataManager/Characters.lua)
        function w.Finish()
            local steps = 0
            while w.Started() do
                helper:GetScript("OnUpdate")(helper)
                steps = steps + 1
                assert(steps < 100000, "the walk does not end")
            end
        end
        function w.Ask() -- a new achievement object each time, as one hovered for the first time
            local achievement = addon.Objects.Achievement:New(1)
            addon.Data.Achievements[1] = achievement
            return #achievement:GetRequiredForIds(), achievement
        end
        return w
    end

    -- Frames of a run whose tasks take 1 ms each: the names each frame ran
    local function Frames(prepare)
        local r = Runner()
        local clock, frame = 0, {}
        r.env.debugprofilestop = function() return clock end
        local function Task(name) return function() clock = clock + 1 frame[#frame + 1] = name end end
        local own = true
        local function A3() own = false Task("a3")() end
        local function WantsOwn() return own end
        local tasks = { Task = Task, Task("a1"), Task("a2"), { Task("o"), OwnSlice = WantsOwn }, A3, { Task("p"), OwnSlice = WantsOwn }, Task("a4") }
        local parts = {}
        local function EndFrame() parts[#parts + 1] = #frame > 0 and table.concat(frame, ",") or "-" frame = {} end
        prepare(r, tasks, function() return clock end)
        EndFrame()
        while #r.timers > 0 do
            table.remove(r.timers, 1)()
            EndFrame()
            if #parts == 2 then r.addon.HoldLoad(false) end
        end
        return "frames " .. table.concat(parts, " | ")
    end

    -- The tasks of the end of the load, registered as the login does
    local function EndOfLoad(data)
        local registered = setmetatable({ TasksGroups = {} }, { __index = data })
        data.RegisterEndOfLoadTasks(registered, 0)
        return registered.TasksGroups[1]
    end

    -- A task's function of so many steps, able to pause after each; raises = in its last
    local function Pausing(r, Task, steps, raises)
        return function()
            for i = 1, steps do
                Task("p" .. i)()
                if raises and i == steps then error("forced failure after a pause") end
                r.addon.PauseLoad()
            end
        end
    end

    -- The whole addon (options-env.lua) with the special lists made and a clock of its own: selecting a month takes 4 ms
    local function BootForLists(savedVariables)
        local ctx = assert(loadfile(headlessDir .. "/options-env.lua"))().New(root, c.client, { SavedVariables = savedVariables })
        assert(#ctx.Errors == 0, "boot error: " .. tostring(ctx.Errors[1]))
        local env, addon = ctx.env, ctx.addon
        local b = { env = env, addon = addon, loaded = 0 }
        local clock, timers, selections, hasWork, frames, most, alone = 0, {}, 0, false, 0, 0, true
        rawset(env, "KrowiAF_Achievements", rawget(env, "KrowiAF_Achievements") or { Watched = {} })
        rawset(env, "KrowiAF_SavedData", rawget(env, "KrowiAF_SavedData") or {})
        rawset(env, "CallErrorHandler", function(err) error(err, 0) end)
        rawset(env, "debugprofilestop", function() return clock end)
        rawset(env, "C_Timer", { After = function(_, func) timers[#timers + 1] = func end })
        rawset(env.C_Calendar, "SetAbsMonth", function() clock, selections = clock + 4, selections + 1 end)
        addon.SpecialCategories:Load()
        addon.LoadState.TriggerOnSpecialCategoriesLoaded()
        addon.LoadState.ContinueOnCacheBuilt(function() b.loaded = b.loaded + 1 end)
        function b.Work(ms) clock, hasWork = clock + ms, true end
        local function EndFrame()
            if selections > 0 then
                frames, most = frames + 1, math.max(most, selections)
                alone = alone and not hasWork
            end
            selections, hasWork = 0, false
        end
        function b.RunFrames(before)
            EndFrame()
            for _ = 1, 10000 do
                if #timers == 0 then return end
                if before then before() end
                local due = timers
                timers = {}
                for _, func in ipairs(due) do func() end
                EndFrame()
            end
            error("the frames do not end")
        end
        function b.Fill(before) addon.Data.FillListsAfterWalk(0, clock) b.RunFrames(before) end
        function b.CalendarFrames() return frames end
        function b.TellCalendar() return ("%d frames, %d selections, %s"):format(frames, most, alone and "alone" or "with other work") end
        return b
    end

    local reads = {
        ["groups-added-and-second-run"] = function()
            local r = Runner(true)
            local groups = {}
            local function Start() r.Start(groups) end
            groups[1] = { r.Task("a1"), function() groups[1] = { r.Task("b1"), r.Task("b2") } Start() end }
            Start()
            r.Drain()
            local first, finished = table.concat(r.ran, ","), r.finished
            r.ran = {}
            groups[1] = { r.Task("c1"), r.Task("c2") }
            Start()
            r.Drain()
            return ("ran=%s then %s finish=%d,%d"):format(first, table.concat(r.ran, ","), finished, r.finished - finished)
        end,
        ["group-added-after-last-task"] = function()
            local r = Runner(true)
            local groups = { { r.Task("a1") } }
            r.Start(groups)
            groups[1] = { r.Task("b1"), r.Task("b2") }
            r.Start(groups)
            r.Drain()
            return ("ran=%s finish=%d"):format(table.concat(r.ran, ","), r.finished)
        end,
        ["walk-held"] = function()
            local w = RequiredForWalk()
            local read, given = 0, nil
            local info = w.env.GetAchievementInfo
            w.addon.BuildCacheAsync(function(_, sliceStart) given = sliceStart end)
            w.env.GetAchievementInfo = function(id) read = read + 1 return info(id) end
            w.addon.HoldLoad(true)
            for _ = 1, 3 do w.Frame() end
            local whileHeld = read
            w.addon.HoldLoad(false)
            w.Finish()
            return ("read=%d then %s, frame time %s"):format(whileHeld, read > 0 and "finished" or "nothing read", type(given) == "number" and "given" or "missing")
        end,
        ["walk-held-in-long-frames"] = function()
            local w = RequiredForWalk()
            local read = 0
            local info = w.env.GetAchievementInfo
            w.addon.BuildCacheAsync(function() end)
            w.env.GetAchievementInfo = function(id) read = read + 1 return info(id) end
            w.env.GetTickTime = function() return 0.026 end
            w.addon.HoldLoad(true)
            for _ = 1, 3 do w.Frame() end
            return "read=" .. (read > 0 and "yes" or "no")
        end,
        ["lists-over-frames"] = function()
            local b = BootForLists()
            local env, addon = b.env, b.addon
            local ids = addon.Data.AchievementIds
            local isSorted = true
            local function Reorder() -- a walk adds ids at the end, out of order; the next one sorts them
                if isSorted then
                    for _ = 1, 700 do table.insert(ids, (table.remove(ids, 1))) end
                else
                    addon.Data.SortAchievementIds()
                end
                isSorted = not isSorted
            end
            Reorder()
            local tracked, isLast = 0, "last"
            addon.TrackingAchievements = {}
            for i = 1, 250 do addon.TrackingAchievements[ids[i * 3]] = true end
            local version
            for _, id in ipairs(ids) do version = version or addon.Data.Achievements[id].BuildVersion end
            env.KrowiAF.GetBuildVersionId = function() return version.Id end
            for _, id in ipairs(ids) do addon.Data.Achievements[id].BuildVersion = version end
            addon.Data.TemporaryObtainable.GetObtainableState = function() b.Work(0.1) return "Current" end
            local lists = {}
            for _, name in ipairs({ "TrackingAchievements", "RecentlyAdded", "TimeLimited" }) do
                local category = addon.SpecialCategories[name][#addon.TabsOrder]
                local add, held = category.AddAchievement, { Num = 0, Twice = 0 }
                lists[name] = held
                category.AddAchievement = function(self, achievement)
                    b.Work(0.1)
                    if b.loaded > 0 then isLast = "not last" end
                    if held[achievement] then held.Twice = held.Twice + 1 end
                    held[achievement], held.Num = true, held.Num + (held[achievement] and 0 or 1)
                    return add(self, achievement)
                end
            end
            b.Fill(Reorder)
            for id in pairs(addon.TrackingAchievements) do if lists.TrackingAchievements[addon.Data.Achievements[id]] then tracked = tracked + 1 end end
            local function All(list) return list.Num == #ids and list.Twice == 0 and "all" or ("%d of %d, %d twice"):format(list.Num, #ids, list.Twice) end
            return ("calendar=%s tracking=%d/250 recent=%s limited=%s loaded=%d, %s"):format(b.TellCalendar(), tracked, All(lists.RecentlyAdded), All(lists.TimeLimited), b.loaded, isLast)
        end,
        ["reminders-after-calendar-read"] = function()
            local b = BootForLists()
            local env, addon = b.env, b.addon
            local read = {}
            local function Pass(name) return function() read[name] = addon.EventData.IsCalendarEventsCacheBuilt() and "read" or "not read" end end
            -- the registration file once more, with its pop-ups and windows left out and the listener it makes caught
            local onEvent, feature
            local listener = setmetatable({ SetScript = function(_, _, func) onEvent = func end }, { __index = function() return function() end end })
            local view = setmetatable({ Slots = Stub("Slots"), Features = { Register = function(def) feature = def end }, Gui = {
                EventReminderAlertSystem = { Load = function() end, Triggers = addon.Gui.EventReminderAlertSystem.Triggers,
                    ShowActiveEventsOnPlayerEnteringWorld = Pass("active"), ShowUpcomingCalendarEventsOnPlayerEnteringWorld = Pass("upcoming") },
                EventReminderSideButtonSystem = { Load = function() end } } }, { __index = addon })
            local chunk = assert(loadstring(readFile(root .. "/Features/EventReminders/EventReminders.lua"), "@Features/EventReminders/EventReminders.lua"))
            setfenv(chunk, setmetatable({ CreateFrame = function() return listener end }, { __index = env }))
            chunk("Krowi_AchievementFilter", view)
            for _, name in ipairs({ "EventScheduler", "EventObserver", "Timeline", "EventData" }) do view.EventReminders[name] = Stub(name) end
            feature.Start()
            onEvent(listener, "PLAYER_ENTERING_WORLD", true, false)
            b.RunFrames()
            return ("frames=%d active=%s upcoming=%s held=%s"):format(b.CalendarFrames(), tostring(read.active), tostring(read.upcoming), addon.IsLoadHeld() and "yes" or "no")
        end,
        ["task-that-pauses"] = function()
            return Frames(function(r, tasks)
                r.Start({ { tasks[1], { Pausing(r, tasks.Task, 12), CanPause = true }, tasks[2] } })
            end)
        end,
        ["pausing-task-that-raises"] = function()
            local runner
            local frames = Frames(function(r, tasks)
                runner = r
                r.env.debugstack = function() return "stack" end
                r.addon.Data.LoadDiagnostics.SetSource("Test", "P")
                r.Start({ { { Pausing(r, tasks.Task, 10, true), CanPause = true }, { Pausing(r, tasks.Task, 2), CanPause = true }, tasks[1] } })
            end)
            local entry = (runner.addon.Data.LoadDiagnostics.Entries or {})[1]
            return ("%s handler=%d recorded=%s"):format(frames, #runner.handled, entry and entry.Kind .. "@" .. runner.addon.Data.LoadDiagnostics.SourceToString(entry.Source) or "nothing")
        end,
        ["pausing-task-handler-raises"] = function()
            return Frames(function(r, tasks)
                r.env.debugstack = function() return "stack" end
                r.env.CallErrorHandler = function() error("the handler itself") end
                r.Start({ { { Pausing(r, tasks.Task, 1, true), CanPause = true }, tasks[1] } })
            end)
        end,
        ["pop-outs-own-frame"] = function()
            local addon
            local function Own()
                for _, task in ipairs(EndOfLoad(addon.Data)) do
                    if type(task) == "table" and task[1] == addon.LoadState.TriggerOnSpecialCategoriesLoaded then
                        return task.OwnSlice and task.OwnSlice() and "yes" or "no"
                    end
                end
                return "no task"
            end
            addon = BootForLists({ KrowiAF_Settings = { Version = 3, Account = {},
                Options = { Profiles = { Default = { ["popOut.enabled"] = false } }, ProfileOf = { ["Player - Realm"] = "Default" } },
                Filters = { Profiles = { Default = {} }, ProfileOf = { ["Player - Realm"] = "Default" } } } }).addon
            addon.SavedVariables.SavedData.Table("AchievementPopouts")[6] = {}
            local off = Own()
            addon = BootForLists().addon
            local popouts = addon.SavedVariables.SavedData.Table("AchievementPopouts")
            for id in pairs(popouts) do popouts[id] = nil end
            local none = Own()
            popouts[6] = {}
            local saved = Own()
            addon.Settings.Set("popOut.persistAcrossSessions", false)
            return ("none=%s saved=%s not kept=%s off=%s"):format(none, saved, Own(), off)
        end,
        ["reset-view-after-early-window"] = function()
            local b = BootForLists()
            local env, gui = b.env, b.addon.Gui
            local function Nothing() end
            rawset(env, "C_AddOns", setmetatable({ IsAddOnLoaded = function() return true end }, { __index = env.C_AddOns }))
            rawset(env, "AchievementFrameComparison", { Hide = Nothing })
            rawset(env, "AchievementFrame", { IsShown = function() return false end, Show = Nothing })
            for _, name in ipairs({ "AchievementFrame_SetTabs", "AchievementFrame_HideSearchPreview", "AchievementFrameBaseTab_OnClick" }) do rawset(env, name, Nothing) end
            local cleared = "search kept"
            b.addon.Windows.Today:AddPart("SearchBox", { SetText = function(_, text) cleared = text == "" and "search cleared" or "search kept" end })
            local selected = "nothing"
            function b.addon.Windows.Today:SelectCategory(category) selected = category end
            local button = { GetCategories = function() return { "first", "second" } end }
            button.Select = function() gui.SelectedTab = button end
            gui.Tabs = { Test = { Tab = button } }
            gui:ToggleAchievementFrame("Test", "Tab", true)
            return tostring(selected) .. ", " .. cleared
        end,
        ["walk-gets-slice-start"] = function()
            local ctx = DataLoad(function() end, { NoRun = true })
            local given
            ctx.addon.GetSliceStart = function() return 42 end
            ctx.addon.BuildCacheAsync = function(_, _, sliceStart) given = sliceStart end
            local tasks = EndOfLoad(ctx.addon.Data)
            local task = tasks[#tasks]
            task[1](task[2])
            return given == 42 and "given" or "missing"
        end,
        ["tree-with-unknown-tab"] = function()
            local bad = { _v2 = true, Name = "bad", TabName = "NoSuchTab" }
            local ctx = DataLoad(function(KrowiAF) table.insert(KrowiAF.CategoryData.Expansions.Children or KrowiAF.CategoryData.Expansions, bad) end)
            local core = TabsWithCategories(ctx)
            local names = {}
            local plugins = DataLoad(function(KrowiAF, addon)
                KrowiAF.CategoryData.LoaderTestPluginBad = bad
                for n = 1, 6 do
                    names[n] = "LoaderTestTab" .. n
                    KrowiAF.CategoryData[names[n]] = { _v2 = true, Name = names[n], TabName = names[n] }
                end
                local loadTabs = KrowiAF.LoadTabs
                KrowiAF.LoadTabs = function() loadTabs() for _, name in ipairs(names) do addon.Tabs[name] = {} end end
            end)
            local filled = 0
            for _, name in ipairs(names) do if plugins.addon.Tabs[name].Categories then filled = filled + 1 end end
            return ("%s; plugin tabs=%d/6"):format(core, filled)
        end,
        ["select-during-load"] = function()
            local b = BootForLists()
            local addon, said = b.addon, "nothing"
            addon.LoadState.StillLoading = function(text) said = text == addon.L["Still loading try again"] and "still loading" or "other" end
            local category = addon.Objects.Category:New(1, "being made")
            local function Select()
                said = "nothing"
                local ok, err = pcall(b.env.KrowiAF_SelectAchievement, { Id = 1, Category = category })
                return ok and said or tostring(err)
            end
            local function DuringLoad(func) return select(2, addon.LoadState.WithSpecialCategoriesNotLoaded(func)) end
            local withoutTab = DuringLoad(Select)
            category:SetTabName("Expansions")
            local categories = addon.Tabs.Expansions.Categories
            addon.Tabs.Expansions.Categories = nil
            local beingMade, afterFailure = DuringLoad(Select), Select()
            local original, env = "no", b.env
            rawset(env, "AchievementFrame_SelectAchievement", function() original = "yes" end)
            addon.Data.Achievements[1] = { Id = 1, Category = category }
            pcall(addon.OverwriteFunctions) -- the hooks after the functions it replaces need Blizzard's window, which is not modelled
            local function SelectAsBlizzard() original = "no" env.AchievementFrame_SelectAchievement(1) return original end
            rawset(env, "KrowiAF_SelectAchievementFromID", function() end)
            local during, after = DuringLoad(SelectAsBlizzard), SelectAsBlizzard()
            addon.Tabs.Expansions.Categories = categories
            return ("%s, %s, %s; Blizzard's own=%s,%s"):format(withoutTab, beingMade, afterFailure, during, after)
        end,
        ["load-paused-everywhere"] = function()
            local function Load(isPaused)
                local isSorting, done, early, steps, frame, pauses = false, {}, {}, 0, 0, {}
                local ctx = DataLoad(function() end, { NoRun = true })
                local env, addon = ctx.env, ctx.addon
                local data, clock, timers = addon.Data, 0, {}
                local runner = assert(loadstring(readFile(root .. "/Data/TaskRunner.lua"), "@Data/TaskRunner.lua"))
                setfenv(runner, env)("Krowi_AchievementFilter", addon)
                env.C_Timer = { After = function(_, func) timers[#timers + 1] = func end }
                env.debugprofilestop = function() if isPaused then clock = clock + 1000 end return clock end
                local pauseLoad = addon.PauseLoad
                addon.PauseLoad = function()
                    local before = frame
                    pauseLoad()
                    if frame ~= before then pauses[isSorting and "Blizzard" or "Trees"] = true end
                end
                env.C_CVar = { GetCVar = function() return nil end }
                env.GetFramerate = function() return 60 end
                env.CallErrorHandler = function(err) error(err, 0) end
                env.debugstack = function() return "stack" end
                local ids = { 101, 102, 103, 104, 105, 106, 107, 108 }
                env.GetCategoryList = function() isSorting = true return ids end
                for _, group in ipairs(data.TasksGroups) do
                    for _, task in ipairs(group) do
                        if type(task) == "table" and task[1] == ctx:KrowiAF().CreateCategoryTree then
                            task[1] = function(name) ctx:KrowiAF().CreateCategoryTree(name) done[name] = true end
                        end
                    end
                end
                env.GetCategoryInfo = function(id) return "Category " .. id, id > 106 and id - 6 or -1 end
                env.GetAchievementCategory = function(id) return ids[id % 9 + 1] end
                addon.GetPreviousAchievement = function(id) if id % 7 == 0 and data.Achievements[id - 1] then return id - 1 end end
                addon.GetFirstAchievementId = function(id) return addon.GetPreviousAchievement(id) or id end
                addon.Settings.Get = function() return true end
                for _, task in ipairs(EndOfLoad(data)) do
                    if task == data.LoadBlizzardTabAchievements or type(task) == "table" and task[1] == data.LoadBlizzardTabAchievements then
                        table.insert(data.TasksGroups, 1, { task })
                    end
                end
                local function Count(category)
                    local n = #(category.Achievements or {})
                    for _, child in ipairs(category.Children or {}) do n = n + 1 + Count(child) end
                    return n
                end
                local function Look()
                    for _, name in ipairs(tabNames) do
                        if (addon.Tabs[name].Category or addon.Tabs[name].Categories) and not done[name] then early[name] = true end
                    end
                end
                addon.StartTasksGroups(data.TasksGroups)
                Look()
                local blizzard = nil
                while #timers > 0 do
                    frame = frame + 1
                    if isSorting then data.SortAchievementIds() end
                    table.remove(timers, 1)()
                    Look()
                    local now = Count(addon.Tabs.Achievements.Category or {})
                    if isSorting and now ~= blizzard then steps = steps + 1 end
                    blizzard = now
                end
                local lines = {}
                local function Dump(category, path)
                    local parts = {}
                    for _, achievement in ipairs(category.Achievements or {}) do parts[#parts + 1] = achievement.Id end
                    lines[#lines + 1] = table.concat({ path, category.Id, tostring(category.Name), category.Level, table.concat(parts, ",") }, "|")
                    for i, child in ipairs(category.Children or {}) do
                        assert(child.Parent == category, "a child without its parent")
                        Dump(child, path .. "/" .. i)
                    end
                end
                for _, name in ipairs(tabNames) do
                    Dump(addon.Tabs[name].Category, name)
                end
                data.SortAchievementIds()
                for _, id in ipairs(data.AchievementIds) do
                    local achievement, nexts = data.Achievements[id], {}
                    for nextId in pairs(achievement.NextAchievements or {}) do nexts[#nexts + 1] = nextId end
                    table.sort(nexts)
                    lines[#lines + 1] = id .. ">" .. table.concat(nexts, ",") .. ":" .. tostring(achievement.Category and achievement.Category.Id) .. ":" .. #(achievement.MoreCategories or {})
                end
                local numEarly = 0
                for _ in pairs(early) do numEarly = numEarly + 1 end
                return table.concat(lines, "\n"), pauses, numEarly, steps
            end
            local atOnce = Load(false)
            local inPieces, pauses, early, steps = Load(true)
            return ("same=%s pauses in trees=%s in blizzard=%s shown early=%d blizzard steps=%d"):format(atOnce == inPieces and "yes" or "no", pauses.Trees and "yes" or "no", pauses.Blizzard and "yes" or "no", early, steps)
        end,
        ["category-tree-error-halfway"] = function()
            local ctx = DataLoad(function(KrowiAF)
                KrowiAF.CategoryData.PvP = { _v2 = true, Name = "PvP", TabName = "PvP", Children = { { _v2 = true, Name = "whole" }, BadTree() } }
            end)
            local tabs = ctx.addon.Tabs
            return ("PvP=%s Specials=%s"):format(tabs.PvP.Categories and #tabs.PvP.Categories or "none", tabs.Specials.Categories and "yes" or "no")
        end,
        ["walk-in-rest-of-frame"] = function()
            local client = BuildClient(c.client)
            local env, addon, frames, clock, ids, sorts = client.env, client.addon, {}, 5, 0, 0
            local createFrame = env.CreateFrame
            env.CreateFrame = function(...) local frame = createFrame(...) frames[#frames + 1] = frame return frame end
            env.UnitGUID = function() return "Player-1-00000001" end
            env.debugprofilestop = function() return clock end
            env.GetFramerate = function() return 60 end
            env.C_CVar = { GetCVar = function() return nil end }
            env.GetAchievementInfo = function() clock, ids = clock + 1, ids + 1 end
            addon.Data = { SortAchievementIds = function() sorts = sorts + 1 end, Achievements = {}, AchievementIds = { 1 } }
            addon.SavedVariables = { SavedData = { Upsert = function() end, ResetPoints = function() end } }
            client.loadAddonFile("Data/TaskRunner.lua")
            client.loadAddonFile("Data/AchievementCache.lua")
            addon.BuildCacheAsync(function() end, function() end, 0)
            local first, before = ids, sorts
            frames[1]:GetScript("OnUpdate")(frames[1]) -- still the frame the walk started in
            local sameFrame = ids
            frames[1]:GetScript("OnUpdate")(frames[1])
            return ("ids=%d then %d then %d sorts=%d then %d"):format(first, sameFrame, ids, before, sorts)
        end,
        ["task-with-own-frame"] = function() return Frames(function(r, tasks) r.Start({ tasks }) end) end,
        ["load-held"] = function() return Frames(function(r, tasks) r.addon.HoldLoad(true) r.Start({ tasks }) end) end,
        ["load-held-in-long-frames"] = function()
            return Frames(function(r, tasks)
                r.env.GetTickTime = function() return 0.026 end
                r.addon.HoldLoad(true)
                r.Start({ tasks })
            end)
        end,
        ["load-held-in-slower-frames"] = function()
            return Frames(function(r, tasks)
                r.env.GetTickTime = function() return 0.020 end
                r.addon.HoldLoad(true)
                r.Start({ tasks })
            end)
        end,
        ["own-frame-question-raises"] = function()
            local handled = 0
            local frames = Frames(function(r, tasks)
                r.env.CallErrorHandler = function(err) handled = handled + 1 return err end
                r.Start({ { tasks[1], { tasks.Task("o"), OwnSlice = function() error("forced failure") end }, tasks[2] } })
            end)
            return ("%s handler=%d"):format(frames, handled)
        end,
        ["run-in-rest-of-frame"] = function()
            return Frames(function(r, tasks, Now)
                table.remove(tasks) table.remove(tasks)
                tasks[3].OwnSlice = nil
                r.addon.StartTasksGroups({ tasks }, nil, nil, Now() - 8)
            end)
        end,
        ["list-that-fails"] = function()
            local ctx = assert(loadfile(headlessDir .. "/options-env.lua"))().New(root, c.client)
            local env, addon = ctx.env, ctx.addon
            assert(#ctx.Errors == 0, "boot error: " .. tostring(ctx.Errors[1]))
            local handled, loaded = 0, 0
            rawset(env, "CallErrorHandler", function(err) handled = handled + 1 return err end)
            rawset(env, "KrowiAF_Achievements", rawget(env, "KrowiAF_Achievements") or { Watched = {} })
            rawset(env, "KrowiAF_SavedData", rawget(env, "KrowiAF_SavedData") or {})
            addon.SpecialCategories:Load()
            addon.LoadState.TriggerOnSpecialCategoriesLoaded()
            addon.LoadState.ContinueOnCacheBuilt(function() loaded = loaded + 1 end)
            addon.Data.TemporaryObtainable.GetObtainableState = function() end -- this boot has no PvP season to ask for
            local id = addon.Data.AchievementIds[1]
            addon.TrackingAchievements = {} -- two batches: the second does nothing after the error of the first
            for i = 1, 150 do addon.TrackingAchievements[addon.Data.AchievementIds[i]] = true end
            addon.AddToTrackingAchievementsCategories = function() error("forced failure in a list") end
            env.KrowiAF.GetBuildVersionId = function() error("forced failure making a list's tasks") end
            addon.Data.Achievements[id]:Exclude()
            addon.Data.FillListsAfterWalk(0)
            local filled = {}
            for _, name in ipairs({ "WatchList", "TrackingAchievements", "Excluded", "Uncategorized", "RecentlyAdded" }) do
                local category = addon.SpecialCategories[name][#addon.TabsOrder] -- the Specials tab, where the lists show by default
                if (category.Achievements and #category.Achievements > 0) or (category.Children and #category.Children > 0) then filled[#filled + 1] = name end
            end
            return ("filled=%s loaded=%d errors=%d"):format(table.concat(filled, ","), loaded, handled)
        end,
        ["required-for-during-walk"] = function()
            local w = RequiredForWalk()
            w.StartLogin()
            assert(w.Started(), "the walk ended in its first slice")
            local during, achievement = w.Ask()
            w.Finish()
            return ("during=%d after=%d"):format(during, #achievement:GetRequiredForIds())
        end,
        ["required-for-before-walk"] = function()
            local w = RequiredForWalk()
            local _, achievement = w.Ask()
            local started = w.Started()
            w.Finish()
            w.StartLogin()
            w.Finish()
            return ("walk=%s after=%d"):format(started and "started" or "not started", #achievement:GetRequiredForIds())
        end,
        ["required-for-during-rebuild"] = function()
            local w = RequiredForWalk()
            w.StartLogin()
            w.Finish()
            w.StartRebuild()
            assert(w.Started(), "the rebuild ended in its first slice")
            local during, achievement = w.Ask()
            w.Finish()
            return ("during=%d after=%d"):format(during, #achievement:GetRequiredForIds())
        end,
        ["required-for-after-walk"] = function()
            local w = RequiredForWalk()
            w.StartLogin()
            w.Finish()
            return ("after=%d"):format((w.Ask()))
        end,
        ["task-error-later-groups"] = function()
            local r = Runner(true)
            r.Load(r.Groups())
            return ("ran=%s finish=%d escaped=%d"):format(table.concat(r.ran, ","), r.finished, r.escaped)
        end,
        ["task-error-reported"] = function()
            local r = Runner(true)
            r.Load(r.Groups())
            local diagnostics = r.addon.Data.LoadDiagnostics
            local recorded = {}
            for _, entry in ipairs(diagnostics.Entries) do
                recorded[#recorded + 1] = entry.Kind .. "@" .. diagnostics.SourceToString(entry.Source)
            end
            return ("handler=%d recorded=%s"):format(#r.handled, #recorded > 0 and table.concat(recorded, ",") or "none")
        end,
        ["task-error-first-slice"] = function()
            local r = Runner(false) -- the whole load fits the first slice
            local after = false
            local function OnPlayerLogin() -- Krowi_AchievementFilter.lua: the load starts, then the handler's next steps
                r.Start(r.Groups())
                after = true
            end
            pcall(OnPlayerLogin) -- the game calls an event handler as a protected call
            r.Drain()
            return ("after=%s ran=%s"):format(after and "yes" or "no", table.concat(r.ran, ","))
        end,
        ["no-error-same-order"] = function()
            local r = Runner(true)
            r.Load({ r.Group("C", r.Task("c1")), r.Group("B", r.Task("b1")), r.Group("A", r.Task("a1"), r.Task("a2")) })
            return ("ran=%s finish=%d escaped=%d handler=%d"):format(table.concat(r.ran, ","), r.finished, r.escaped, #r.handled)
        end,
        ["kinds-described"] = function()
            local ctx = DataLoad(function() end)
            local KrowiAF, dataLoader = ctx:KrowiAF(), ctx.addon.DataLoader
            local names, wrong, described = {}, {}, { TabData = true, BuildVersionData = true, SeasonData = true } -- not of the login load's groups
            for _, kind in ipairs(dataLoader.GetOrder(dataLoader.Kinds)) do
                names[#names + 1] = kind.Name:gsub("Data$", "")
                described[kind.Name] = true
                local owned = kind.Owner == "Core" or io.open(root .. "/Features/" .. tostring(kind.Owner) .. "/Files.xml")
                if type(owned) == "userdata" then owned:close() end
                if not (owned and kind.Title and kind.Needed == "Login" and type(kind.RefersTo) == "table" and type(KrowiAF[kind.Name]) == "table"
                    and (kind.AddEntry == nil or type(KrowiAF[kind.AddEntry]) == "function")) then
                    wrong[#wrong + 1] = kind.Name
                end
            end
            for name, value in pairs(KrowiAF) do
                if type(value) == "table" and tostring(name):match("Data$") and not described[name] then wrong[#wrong + 1] = name end
            end
            table.sort(wrong)
            return ("%s wrong=%s"):format(table.concat(names, ","), #wrong > 0 and table.concat(wrong, ",") or "none")
        end,
        ["kind-of-a-feature"] = function()
            local function Load(started)
                local seen, names, setSource = {}, {}, nil
                local ctx = DataLoad(function(KrowiAF, addon)
                    addon.Features.IsStarted = function() return started end
                    setSource = addon.Data.LoadDiagnostics.SetSource
                    KrowiAF.TransmogSetData.LoaderTest = { { KrowiAF.AddTransmogSetData, 6, { 1 } } } -- Classic has no sets of its own
                end, { BeforeGroup = function(tasks)
                    for _, task in ipairs(tasks) do
                        if type(task) == "table" and task[1] == setSource then seen[task[2]] = true end
                    end
                end })
                for _, name in ipairs({ "AchievementData", "TransmogSetData" }) do
                    if seen[name] then names[#names + 1] = (name:gsub("Data$", "")) end
                end
                if not started then ctx:KrowiAF().AddTransmogSetData(6, { 1 }) end -- a plugin's own call
                local withSets = 0
                for _, achievement in pairs(ctx.addon.Data.Achievements) do if achievement.TransmogSetIds then withSets = withSets + 1 end end
                return table.concat(names, ","), withSets
            end
            local on = Load(true)
            local off, withSets = Load(false)
            return ("started=%s not started=%s with sets=%d"):format(on, off, withSets)
        end,
        ["links-from-a-plugin"] = function()
            local function Call(started)
                local ctx = DataLoad(function(_, addon) addon.Features.IsStarted = function() return started end end)
                local KrowiAF = ctx:KrowiAF()
                local ok = pcall(function()
                    KrowiAF.AddPetBattleLinkData(6, "a", { { 1, "b" } })
                    KrowiAF.AddPetBattleLinkDatum(6, 2, "c")
                    KrowiAF.AddCriteriumChildren(6, 1, { { "d", "Child" } })
                end)
                local links = ctx.addon.Data.PetBattleLinkData[6]
                return ("%s raised=%s"):format(links and #links.Criteria or "none", ok and "no" or "yes")
            end
            return ("started=%s not started=%s"):format(Call(true), Call(false))
        end,
        ["guide-from-a-plugin"] = function()
            local function Call(started)
                local ctx = DataLoad(function(KrowiAF, addon)
                    addon.Features.IsStarted = function() return started end
                    KrowiAF.GuideData.LoaderTest = { KrowiAF.Guide(7):Travel(1, 2) }
                end)
                local ok = pcall(ctx:KrowiAF().AddGuideData, 6, { { Type = "Tip" } })
                local with = {}
                for _, id in ipairs({ 6, 7 }) do
                    if ctx.addon.Data.Achievements[id].Guide then with[#with + 1] = id end
                end
                return ("%s raised=%s"):format(#with > 0 and table.concat(with, ",") or "none", ok and "no" or "yes")
            end
            return ("started=%s not started=%s"):format(Call(true), Call(false))
        end,
        ["kinds-order"] = function()
            local client = BuildClient(c.client)
            client.addon.Features = { DataKinds = {} }
            client.loadAddonFile("Data/DataLoader.lua")
            local names = {}
            for _, kind in ipairs(client.addon.DataLoader.GetOrder({ { Name = "c", RefersTo = { "a", "b" } }, { Name = "d", RefersTo = {} },
                { Name = "b", RefersTo = { "a" } }, { Name = "a", RefersTo = {} } })) do
                names[#names + 1] = kind.Name
            end
            return table.concat(names, ",")
        end,
        ["kinds-bad-reference"] = function()
            local client = BuildClient(c.client)
            client.addon.Features = { DataKinds = {} }
            client.loadAddonFile("Data/DataLoader.lua")
            local problems = {}
            for _, kinds in ipairs({ { { Name = "a", RefersTo = { "x" } } }, { { Name = "a", RefersTo = { "b" } }, { Name = "b", RefersTo = { "a" } } },
                { { Name = "a", RefersTo = { "b" } }, { Name = "b", RefersTo = { "c" } }, { Name = "c", RefersTo = { "a" } } }, { { Name = "a", RefersTo = { "a" } } },
                { { Name = "a", RefersTo = {} }, { Name = "a", RefersTo = {} } } }) do
                local ok, err = pcall(client.addon.DataLoader.GetOrder, kinds)
                problems[#problems + 1] = ok and "no error" or (tostring(err):gsub("^.-:%d+: ", ""))
            end
            return table.concat(problems, "; ")
        end,
        ["category-tree-error"] = function()
            local ctx = DataLoad(function(KrowiAF) KrowiAF.CategoryData.PvP = BadTree() end)
            return TabsWithCategories(ctx)
        end,
        ["plugin-tree-error"] = function()
            local ctx = DataLoad(function(KrowiAF) -- plugins are walked in table order, so six good ones around the bad one
                KrowiAF.CategoryData.LoaderTestPluginBad = BadTree()
                for n = 1, 6 do
                    KrowiAF.CategoryData["LoaderTestPlugin" .. n] = { _v2 = true, Name = "Loader test plugin " .. n }
                end
            end)
            local made = 0
            for _, category in pairs(ctx.addon.Data.Categories) do
                if tostring(category.Name):match("^Loader test plugin %d$") then made = made + 1 end
            end
            local tabs = 0
            for _, name in ipairs(tabNames) do
                if ctx.addon.Tabs[name] and ctx.addon.Tabs[name].Categories then tabs = tabs + 1 end
            end
            return ("plugins=%d/6 tabs=%d"):format(made, tabs)
        end,
        ["window-text-after-failure"] = function()
            local client = BuildClient(c.client)
            local addon = client.addon
            addon.Data = {}
            client.loadAddonFile("Data/LoadState.lua")
            client.env.CreateDataProvider = function() return { Insert = function() end } end
            addon.Changes = { HasMissed = function() return false end }
            addon.Gui = {}
            loadSelection(root, client.env, addon).SetOpen({ GetCategories = function() return nil end })
            client.loadAddonFile("Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua")
            local shown
            local function NoOp() end
            local frame = { RegisterEvent = NoOp, ForceUpdate = NoOp, ScrollBox = { SetDataProvider = NoOp }, Text = { Hide = NoOp, Show = NoOp, SetText = function(_, text) shown = text end } }
            local inject = rawget(string, "KAF_InjectAddonName") -- Krowi_Util's string method, not loaded here
            string.KAF_InjectAddonName = inject or function(s) return s end
            local ok, err = pcall(function()
                client.env.KrowiAF_AchievementsFrameMixin.OnShow(frame)
                local before = shown
                addon.LoadState.TriggerOnCategoriesLoaded()
                client.env.KrowiAF_AchievementsFrameMixin.OnShow(frame)
                shown = ("before=%s after=%s"):format(tostring(before), tostring(shown))
            end)
            string.KAF_InjectAddonName = inject
            assert(ok, err)
            return shown
        end,
        ["slice-data-load"] = function()
            return Slices(function(env, client, Tick)
                env.C_Timer = { After = function() end } -- the next slice, never run
                client.addon.Data = {}
                client.loadAddonFile("Data/LoadDiagnostics.lua")
                client.loadAddonFile("Data/TaskRunner.lua")
                local tasks = {}
                for i = 1, 100 do tasks[i] = Tick end
                local whole = client.addon.StartTasksGroups({ tasks })
                return whole
            end)
        end,
        ["slice-cache-walk"] = function()
            return Slices(function(env, client, Tick)
                env.UnitGUID = function() return "Player-1-00000001" end
                env.GetAchievementInfo = function() Tick() end -- no id is known: the walk ends after its largest gap
                local whole = false
                client.addon.Data = { SortAchievementIds = function() end, Achievements = {}, AchievementIds = { 1 } }
                client.addon.SavedVariables = { SavedData = { Upsert = function() end, ResetPoints = function() end } }
                client.loadAddonFile("Data/TaskRunner.lua")
                client.loadAddonFile("Data/AchievementCache.lua")
                client.addon.BuildCacheAsync(function() whole = true end, function() end)
                return whole
            end)
        end,
        ["cache-error"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            local handled, finished = 0, 0
            env.UnitGUID = function() return "Player-1-00000001" end
            env.C_CVar = { GetCVar = function() return nil end }
            env.GetFramerate = function() return 60 end
            env.debugprofilestop = function() return 0 end
            env.debugstack = function() return "stack" end
            env.CallErrorHandler = function(err) handled = handled + 1 return err end
            addon.Data = { SavedData = { CharacterData = { Upsert = function() return {} end } }, SortAchievementIds = function() end, AchievementIds = { 1 } }
            env.GetAchievementInfo = function() error("forced failure in the cache") end
            client.loadAddonFile("Data/TaskRunner.lua")
            client.loadAddonFile("Data/AchievementCache.lua")
            addon.BuildCacheAsync(function() finished = finished + 1 end)
            return ("handler=%d finish=%d"):format(handled, finished)
        end,
        ["load-state"] = function()
            local client = BuildClient(c.client)
            local handled = 0
            client.env.CallErrorHandler = function(err) handled = handled + 1 return err end
            client.loadAddonFile("Data/LoadState.lua")
            local loadState = client.addon.LoadState
            local waited, late, others = 0, 0, 0
            loadState.ContinueOnSpecialCategoriesLoaded(function() waited = waited + 1 end)
            loadState.ContinueOnSpecialCategoriesLoaded(function() error("forced failure in a waiting function") end)
            loadState.ContinueOnSpecialCategoriesLoaded(function() others = others + 1 end)
            local before = loadState.AreSpecialCategoriesLoaded()
            loadState.TriggerOnSpecialCategoriesLoaded()
            loadState.TriggerOnSpecialCategoriesLoaded()
            loadState.ContinueOnSpecialCategoriesLoaded(function() late = late + 1 end)
            loadState.ContinueOnSpecialCategoriesLoaded(function() others = others + 1 end)
            return ("before=%s waited=%d late=%d twice=%d handler=%d others=%d"):format(before and "yes" or "no", waited, late,
                waited, handled, others)
        end,
        ["special-categories-tab-without-tree"] = function()
            local ctx = DataLoad(function(KrowiAF) KrowiAF.CategoryData.Specials = BadTree() end)
            local env, addon = ctx.env, ctx.addon
            local chunk = assert(loadstring(readFile(root .. "/Data/SpecialCategories.lua"), "@Data/SpecialCategories.lua"))
            setfenv(chunk, env)
            chunk("Krowi_AchievementFilter", addon)
            addon.Settings = { GetEntry = function() return true end }
            if not pcall(addon.SpecialCategories.Load, addon.SpecialCategories) then
                return "error"
            end
            local tabs = {}
            for _, name in ipairs(tabNames) do
                local summary = addon.SpecialCategories.Summary
                local tabRoot = addon.Tabs[name] and addon.Tabs[name].Category
                for _, category in ipairs(tabRoot and summary or {}) do
                    if category.Parent == tabRoot then
                        tabs[#tabs + 1] = name
                        break
                    end
                end
            end
            return "load=ok summary=" .. table.concat(tabs, ",")
        end,
        ["map-button-during-data-load"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            local hidden, line = 0, "none"
            env.HideUIPanel = function() hidden = hidden + 1 end
            env.WorldMapFrame = {}
            client.loadAddonFile("Data/LoadState.lua")
            if addon.LoadState then addon.LoadState.StillLoading = function(text) line = text end end
            addon.L = setmetatable({}, { __index = function(_, k) return k end })
            addon.SpecialCategories = {}
            client.loadAddonFile("Features/WorldMapButton/ButtonMixin.lua")
            local button = { Achievements = { {} }, Text = "Zone" }
            if not pcall(env.KrowiAF_WorldMapButtonMixin.OnClick, button) then
                return "error"
            end
            return ("hidden=%d line=%s"):format(hidden, line)
        end,
        ["search-all-during-data-load"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            local line, previewHidden = "none", false
            client.loadAddonFile("Data/LoadState.lua")
            if addon.LoadState then addon.LoadState.StillLoading = function(text) line = text end end
            addon.L = setmetatable({}, { __index = function(_, k) return k end })
            addon.Settings = { Get = function(key) return key == "searchBox.showAllResultsInCategory" end }
            addon.SpecialCategories = {}
            local function NoOp() end
            env.KrowiAF_SearchPreviewButtonMixin = {}
            env.CreateFromMixins = function(...) local t = {} for _, m in ipairs({...}) do for k, v in pairs(m) do t[k] = v end end return t end
            local searchBox = { Results = { {} }, GetText = function() return "query" end, ClearFocus = NoOp }
            env.PlaySound, env.SOUNDKIT = NoOp, { IG_MAINMENU_OPTION_CHECKBOX_ON = 0 }
            client.loadAddonFile("Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua")
            local previews = { GetParent = function() return searchBox end, Hide = function() previewHidden = true end }
            local button = { GetParent = function() return previews end }
            if not pcall(env.KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin.OnClick, button) then
                return "error"
            end
            return ("line=%s preview=%s"):format(line, previewHidden and "closed" or "open")
        end,
        ["search-arrows-without-results"] = function()
            local client = BuildClient(c.client)
            client.loadAddonFile("Gui/AchievementSearch.lua") client.loadAddonFile("Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua")
            local calls, shown = {}, false
            local preview = { IsShown = function() return shown end,
                SelectPrevious = function(_, count) calls[#calls + 1] = "previous " .. count end,
                SelectNext = function(_, count) calls[#calls + 1] = "next " .. count end }
            local box = { PreviewContainer = preview }
            local function PressBoth()
                calls = {}
                for _, key in ipairs({ "UP", "DOWN" }) do
                    if not pcall(client.env.KrowiAF_SearchBoxFrameMixin.OnKeyDown, box, key) then
                        calls[#calls + 1] = "error"
                    end
                end
                return #calls > 0 and table.concat(calls, ",") or "none"
            end
            local before = PressBoth()
            box.Results, shown = { {}, {}, {} }, true
            return ("before=%s after=%s"):format(before, PressBoth())
        end,
        ["tab-switch-without-categories"] = function()
            local client = BuildClient(c.client)
            local env, addon = client.env, client.addon
            client.loadAddonFile("Data/LoadState.lua")
            if addon.LoadState then addon.LoadState.TriggerOnCategoriesLoaded() end
            addon.Data = { GetCurrentZoneAchievements = function() end }
            addon.L = setmetatable({}, { __index = function(_, k) return k end })
            local tab = { Filters = {}, GetCategories = function() return nil end }
            addon.Gui = {}
            loadSelection(root, env, addon).SetOpen(tab)
            env.CreateDataProvider = function() return { Insert = function() end, Empty = true } end
            local inject = rawget(string, "KAF_InjectAddonName")
            string.KAF_InjectAddonName = inject or function(s) return s end
            client.loadAddonFile("Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua")
            client.loadAddonFile("Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua")
            local shown = "This category has no achievements" -- what the tab before left
            local function NoOp() end
            local achievements = { RegisterEvent = NoOp, ForceUpdate = NoOp, ScrollBox = { SetDataProvider = NoOp },
                Text = { Hide = NoOp, Show = NoOp, SetText = function(_, text) shown = text end } }
            local provider = "the tab before's"
            local categoriesFrame = { ScrollBox = { SetDataProvider = function(_, p) provider = p end } }
            local ok, err = pcall(function()
                env.KrowiAF_CategoriesFrameMixin.Update(categoriesFrame)
                env.KrowiAF_AchievementsFrameMixin.Update(achievements)
            end)
            string.KAF_InjectAddonName = inject
            assert(ok, err)
            return ("text=%s list=%s"):format(shown, provider == "the tab before's" and "kept" or "cleared")
        end,
    }
    local results = {}
    for _, scenario in ipairs(loaderScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local recorded = (c.client == "Classic" and scenario.RecordedClassic) or scenario.Recorded
        local target = (c.client == "Classic" and scenario.TargetClassic) or scenario.Target
        local status = got == recorded and "PASS" or "FAIL"
        local targetMet = got == target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("loader/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, recorded, got, target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- A table on one line, keys sorted (numbers before strings), for the settings and store suites' lines
local function KeyOrder(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return ta < tb end
    return a < b
end
local function Compact(v)
    if type(v) == "string" then return ("%q"):format(v) end
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in next, v do keys[#keys + 1] = k end
    table.sort(keys, KeyOrder)
    local parts = {}
    for _, k in ipairs(keys) do
        local name = (type(k) == "string" and k:match("^[%a_][%w_]*$")) and k or ("[" .. Compact(k) .. "]")
        parts[#parts + 1] = name .. "=" .. Compact(v[k])
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

-- The saved-settings proof, headless only (docs/work/2026-11-25-leave-aceconfig), each scenario on a whole-addon load of
-- its own, recorded on the code before AceConfig went. A change to the options must keep every line, or say why it moves.
-- None of it runs in game: saved-keys-unchanged sets every option, and a script the game cuts short between a set and its
-- put-back ("script ran too long", Retail, 2026-11-25, on a 7 MB saved file) leaves a player's setting changed. In game,
-- Compare-SavedSettings.ps1 checks a player's files instead, touching nothing.
-- The event timeline spike (spike/2026-12-05-event-timeline) took six Retail toggles out with their events, the
-- lead-up phases: Siege on Dragonbane Keep's Gathering (7267), the soup's Next (4729), Superbloom's Next (5157), the
-- Archives' Next and Soon (5584, 5585) and Time Rift's Next (4992). The frozen old files still hold them, so the Retail
-- counts below miss them: 12 values in the two profiles, 6 options, 6 map defaults.
local settingsScenarios = {
    -- the old file (fixtures/settings-baseline-<client>.lua, write-settings-fixture.lua): the values each option reads in
    -- the profiles Default and Second, and the filter and search values, against those it was written with
    {Name = "old-file-same-values", Recorded = "default=0 second=0 filters=0 search=0 missing=12",
        Target = "default=0 second=0 filters=0 search=0 missing=12",
        RecordedClassic = "default=0 second=0 filters=0 search=0 missing=0",
        TargetClassic = "default=0 second=0 filters=0 search=0 missing=0"},
    -- the next login on what the logout save wrote, with the migrations done (Version 2): every option, filter, search
    -- toggle and sort list still reads as the old build read it, and nothing migrates again
    {Name = "second-login", Recorded = "default=0 second=0 filters=0 search=0 missing=12 sort=3,2,4,5,1 migrated-again=no", Target = "default=0 second=0 filters=0 search=0 missing=12 sort=3,2,4,5,1 migrated-again=no",
        RecordedClassic = "default=0 second=0 filters=0 search=0 missing=0 sort=3,2,4,5,1 migrated-again=no", TargetClassic = "default=0 second=0 filters=0 search=0 missing=0 sort=3,2,4,5,1 migrated-again=no"},
    -- the two profile systems on the settings store (docs/work/2026-11-25-settings-store, requirements 6-8): an options
    -- profile switch moves the options and fires the change events of the values that differ, keeps the filter profile and
    -- the account values; a filter profile switch re-points every tab's filters, makes the search results stale (the
    -- search toggles follow it) and keeps the options profile
    {Name = "profile-switch", Recorded = "options-switch=yes events=2 filters-kept=yes account-kept=yes filters-follow=yes search-stale=yes options-kept=yes", Target = "options-switch=yes events=2 filters-kept=yes account-kept=yes filters-follow=yes search-stale=yes options-kept=yes"},
    -- the old file's sort lists, saved by AceDB with holes, come back whole from its migrated store
    {Name = "sort-lists", Recorded = "old-holes=1 list=3,2,4,5,1 length=5", Target = "old-holes=1 list=3,2,4,5,1 length=5"},
    -- the migration runs with debug info on in the old file and diagnostics not loaded yet, without an error; its log waits
    {Name = "runner-quiet", Recorded = "errors=0 log=yes debug=on", Target = "errors=0 log=yes debug=on"},
    -- the logout save: a value set back to its default is not saved, a filter changed is saved as its difference only
    {Name = "sparse-save", Recorded = "compact=absent filters={MergeSmallCategories=false}", Target = "compact=absent filters={MergeSmallCategories=false}"},
    -- a new install's saved settings after the boot and the logout save: what the boot itself sets, and Version 3 (with
    -- clearing on since plan step 12: a new install has nothing to migrate, so it is current at once)
    {Name = "first-install-boot",
        Recorded = 'saved={Account={},Filters={ProfileOf={},Profiles={Default={}}},Options={ProfileOf={},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}',
        Target = 'saved={Account={},Filters={ProfileOf={},Profiles={Default={}}},Options={ProfileOf={},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}'},
    -- the micro button's tab and the first tab (docs/work/2026-12-09-tabs-every-profile): a new install's profile, a new
    -- profile and a reset one all start with KAF's Achievements tab, as the first-run swap gave only the profile that was
    -- active then
    {Name = "tabs-new-profile", Recorded = "install: micro=KAF/Achievements first=KAF/Achievements / new: micro=KAF/Achievements first=KAF/Achievements / reset: micro=KAF/Achievements first=KAF/Achievements", Target = "install: micro=KAF/Achievements first=KAF/Achievements / new: micro=KAF/Achievements first=KAF/Achievements / reset: micro=KAF/Achievements first=KAF/Achievements"},
    -- a file from before that change (Version 4) with three options profiles: the one that got the first-run swap, one
    -- that never touched the tabs and one with the micro button set by hand; each keeps what it showed (D1 B)
    {Name = "tabs-existing-profiles", Recorded = "Default: micro=KAF/Achievements first=KAF/Achievements / Untouched: micro=Blizzard/Achievements first=Blizzard/Achievements / ByHand: micro=KAF/Expansions first=Blizzard/Achievements", Target = "Default: micro=KAF/Achievements first=KAF/Achievements / Untouched: micro=Blizzard/Achievements first=Blizzard/Achievements / ByHand: micro=KAF/Expansions first=Blizzard/Achievements"},
    -- the rename table (Settings/Renames.lua, generate-renames.lua; docs/work/2026-11-25-settings-store): every path an
    -- option of the old code writes (fixtures/settings-option-paths-<client>.lua), every leaf of the old defaults
    -- (settings-old-defaults-<client>.lua) and every options value of the old file (settings-baseline-<client>.lua)
    -- has a row, and no two old paths share a key. Read from frozen fixtures only, so it holds once the old code is gone.
    {Name = "renames-cover", Recorded = "option-paths=422 defaults=414 fixture=737 no-row=0 shared=0",
        Target = "option-paths=422 defaults=414 fixture=737 no-row=0 shared=0",
        RecordedClassic = "option-paths=271 defaults=263 fixture=435 no-row=0 shared=0",
        TargetClassic = "option-paths=271 defaults=263 fixture=435 no-row=0 shared=0"},
    -- for every option of the old code, the keys this build's row writes in KrowiAF_Settings when set are the keys the
    -- rename table gives its old paths: a row and a rename that disagree (two swapped keys) fail here, before the game.
    -- Until the rows name keys (plan step 7) no option writes KrowiAF_Settings. The Data Manager window's two options went
    -- with it (docs/work/2026-12-05-data-manager): retired, not missing. The six lead-up toggles went with their events
    -- (docs/work/2026-12-05-event-timeline): missing on Retail.
    {Name = "renames-by-option", Recorded = "options=359 match=351 differ=0 none=0 missing=6 retired=2",
        Target = "options=359 match=351 differ=0 none=0 missing=6 retired=2",
        RecordedClassic = "options=255 match=253 differ=0 none=0 missing=0 retired=2",
        TargetClassic = "options=255 match=253 differ=0 none=0 missing=0 retired=2"},
    -- every declaration's default equals the old default at its old path (requirement 5), by the rename table, on a
    -- whole-addon boot (the store not loaded yet, so a read gives the declared default): every leaf of the old defaults
    -- (settings-old-defaults-<client>.lua: values, map entries, objects), the filters and search objects; no old
    -- default undeclared and no declared value without an old default; the two of the Data Manager's old window are retired
    -- (docs/work/2026-12-05-data-manager); the six lead-up toggles' map defaults differ on Retail, their events gone, and
    -- the event timeline's six settings are new, its window's place, size and two toggles, which the old code never had
    -- (docs/work/2026-12-05-event-timeline); Open Collections Journal is new too (docs/work/2026-12-06-transmog-sets-taint), and
    -- Transmog Sets' switch (docs/work/2026-12-25-transmog-feature) and Pet Battle Links' (docs/work/2026-12-25-pet-battle-links),
    -- and the merged categories' header style and alignment (docs/work/2026-12-25-category-header-styles); on Retail the modern
    -- window's switch (docs/work/2026-12-28-modern-window)
    {Name = "defaults-unchanged", Recorded = "values=181 map-entries=220 object-fields=11 differ=9 (EventReminders.WidgetEvents.4729, EventReminders.WidgetEvents.4992, EventReminders.WidgetEvents.5157) missing=0 retired=2 new=16 (calendar.enabled, categories.mergedHeaderAlignment, categories.mergedHeaderStyle) filters=same search=same",
        Target = "values=181 map-entries=220 object-fields=11 differ=9 (EventReminders.WidgetEvents.4729, EventReminders.WidgetEvents.4992, EventReminders.WidgetEvents.5157) missing=0 retired=2 new=16 (calendar.enabled, categories.mergedHeaderAlignment, categories.mergedHeaderStyle) filters=same search=same",
        RecordedClassic = "values=181 map-entries=69 object-fields=11 differ=3 (MicroButtonTab, Tabs.Blizzard_AchievementUI.Achievements.Order, Tabs.Krowi_AchievementFilter.Achievements.Order) missing=0 retired=2 new=14 (calendar.enabled, categories.mergedHeaderAlignment, categories.mergedHeaderStyle) filters=same search=same",
        TargetClassic = "values=181 map-entries=69 object-fields=11 differ=3 (MicroButtonTab, Tabs.Blizzard_AchievementUI.Achievements.Order, Tabs.Krowi_AchievementFilter.Achievements.Order) missing=0 retired=2 new=14 (calendar.enabled, categories.mergedHeaderAlignment, categories.mergedHeaderStyle) filters=same search=same"},
    -- every option that stores a value, set to another value through its own set, reads that value back through its
    -- own get, and is put back: a row whose get names another key than its set writes (a swapped key) fails here, where
    -- saved-keys-unchanged sees only the writes (docs/work/2026-11-25-settings-store, plan step 7); two rows fewer since the
    -- Data Manager's window and its two settings went (docs/work/2026-12-05-data-manager), six fewer on Retail since the
    -- lead-up toggles went (docs/work/2026-12-05-event-timeline), one more for Open Collections Journal
    -- (docs/work/2026-12-06-transmog-sets-taint), one for Transmog Sets' switch (docs/work/2026-12-25-transmog-feature) and
    -- one for Pet Battle Links' (docs/work/2026-12-25-pet-battle-links), two for the merged categories' headers
    -- (docs/work/2026-12-25-category-header-styles), one more on Retail for the modern window's switch
    -- (docs/work/2026-12-28-modern-window)
    {Name = "rows-round-trip", Recorded = "options=361 back=361 differ=0", Target = "options=361 back=361 differ=0",
        RecordedClassic = "options=261 back=261 differ=0", TargetClassic = "options=261 back=261 differ=0"},
    -- Migration 1 (Settings/Migrations.lua and Check.lua, run alone on plain tables; requirements 11-15). Clearing is on
    -- in these scenarios unless one says otherwise; the build itself keeps it off until plan step 11.
    -- the old file migrates: the check passes again against a fresh copy, every profile is kept, the old variables go
    {Name = "migrate-fixture", Recorded = "result=migrated version=5 records=946 failures=0 retired=3 not-carried=5 profiles=Default,Second filter-profiles=Default profile-of={} cleared=3",
        Target = "result=migrated version=5 records=946 failures=0 retired=3 not-carried=5 profiles=Default,Second filter-profiles=Default profile-of={} cleared=3",
        RecordedClassic = "result=migrated version=5 records=567 failures=0 retired=3 not-carried=5 profiles=Default,Second filter-profiles=Default profile-of={} cleared=3",
        TargetClassic = "result=migrated version=5 records=567 failures=0 retired=3 not-carried=5 profiles=Default,Second filter-profiles=Default profile-of={} cleared=3"},
    -- a second load changes nothing; with clearing off every load builds the same store again and keeps the old tables
    {Name = "migrate-twice", Recorded = "first=migrated second=current unchanged=yes dry=migrated/migrated rebuilt-same=yes version=none old=kept",
        Target = "first=migrated second=current unchanged=yes dry=migrated/migrated rebuilt-same=yes version=none old=kept"},
    -- two planted dropped values: nothing cleared, Version 0, the failing records kept, the new store in use; the same
    -- version waits; a new one moves the failed values again, keeps the one the player set since, and clears on a pass
    {Name = "migrate-fails", Recorded = "first=failed version=0 failing=3 old=kept in-use=yes second=waiting third=migrated moved=yes kept=yes second-profile=moved/- version=5 cleared=yes failed-record=gone",
        Target = "first=failed version=0 failing=3 old=kept in-use=yes second=waiting third=migrated moved=yes kept=yes second-profile=moved/- version=5 cleared=yes failed-record=gone"},
    -- the retry after a failed check keeps what the player changed since inside a live table (the code review's probe,
    -- 2026-11-27): the move drops the minimap position, a sort place and a filter; the player then drags the icon,
    -- swaps the sort and changes the filter, and logs out; the fix release's retry leaves all three as the player set them
    {Name = "retry-keeps-live-changes", Recorded = "first=failed third=migrated minimap=222 earned-by=CharacterAccount priority=2,1,4,5,1", Target = "first=failed third=migrated minimap=222 earned-by=CharacterAccount priority=2,1,4,5,1"},
    -- an error midway through the build: no new store in place, the old tables kept, the failure recorded; an error in
    -- the check: the store as built is used, every value is retried after the next update
    {Name = "migrate-errors", Recorded = "result=error store=none old=kept recorded=yes stack=yes check-error=failed/all/kept/in-use",
        Target = "result=error store=none old=kept recorded=yes stack=yes check-error=failed/all/kept/in-use"},
    -- an old value with no row (an option removed in the past) is not carried, is logged, and does not fail the check
    -- a value in the old variables that the migration does not read (an AceDB global section, a search profile other
    -- than Default) fails the check, so the old tables are not cleared with it in them
    {Name = "unread-blocks-clear", Recorded = "result=failed unread=KrowiAF_Options.global.Something,KrowiAF_SearchOptions.profiles.Other.SearchIds old=kept version=nil",
        Target = "result=failed unread=KrowiAF_Options.global.Something,KrowiAF_SearchOptions.profiles.Other.SearchIds old=kept version=nil"},
    {Name = "dead-key", Recorded = "result=migrated logged=yes carried=no", Target = "result=migrated logged=yes carried=no"},
    -- the Legion Assaults merge (Tests/Schedules.lua's merge scenarios, now migration 1's step 1) on a pre-104 file, and
    -- nothing for a file that ran it: per profile 5175 on or off and the zone toggles left; the check passes on both
    {Name = "legion-assaults",
        Recorded = "pre-104: Active on; AllOff off; Azsuna on; Others on; Untouched on (migrated) / ran-before: Active on, 3 left; AllOff off, 3 left; Azsuna off; Others on, 1 left; Untouched on (migrated)",
        Target = "pre-104: Active on; AllOff off; Azsuna on; Others on; Untouched on (migrated) / ran-before: Active on, 3 left; AllOff off, 3 left; Azsuna off; Others on, 1 left; Untouched on (migrated)"},
    -- a new install: no old variables, no KrowiAF_Settings: an empty store, Version 3 (every migration)
    {Name = "first-install", Recorded = "result=migrated settings={Account={},Filters={ProfileOf={},Profiles={}},Options={ProfileOf={},Profiles={}},Version=5}",
        Target = "result=migrated settings={Account={},Filters={ProfileOf={},Profiles={}},Options={ProfileOf={},Profiles={}},Version=5}"},
    -- the DataIntegrityManager's other steps, in place: a character's missing name and realm from its GUID, the dead
    -- keys and the old alert copy out, on Retail the account-wide achievements out of the character records, and its
    -- marks (Build, Version, Fixes, Verifications) only with the clear
    {Name = "saved-data-steps",
        Recorded = "migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/nil not-completed=3 saved-data=CharacterList,NextCharacterId,Tabs,Version / clearing off: migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/y not-completed=3 saved-data=Build,CharacterList,Fixes,Tabs,Verifications,Version",
        Target = "migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/nil not-completed=3 saved-data=CharacterList,NextCharacterId,Tabs,Version / clearing off: migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/y not-completed=3 saved-data=Build,CharacterList,Fixes,Tabs,Verifications,Version",
        RecordedClassic = "migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/nil not-completed=1,3 saved-data=CharacterList,NextCharacterId,Tabs,Version / clearing off: migrated names=Krowi/1234 0FEDCBA/5678 earned-by=x/y not-completed=1,3 saved-data=Build,CharacterList,Fixes,Tabs,Version",
        TargetClassic = "migrated names=Krowi/1234 0FEDCBA/5678 earned-by=nil/nil not-completed=1,3 saved-data=CharacterList,NextCharacterId,Tabs,Version / clearing off: migrated names=Krowi/1234 0FEDCBA/5678 earned-by=x/y not-completed=1,3 saved-data=Build,CharacterList,Fixes,Tabs,Version"},
    -- Migration 2 (docs/work/2026-12-05-data-manager): the Data Manager's own window is gone, so its remembered position
    -- and its list's scroll speed leave every options profile, the account values and KrowiAF_SavedData's positions; on
    -- a store at Version 1, again on its result (nothing changes), and on the old file right after migration 1 moved
    -- the two old values in
    {Name = "drop-data-manager-window",
        Recorded = "store: migrated version=5 held=0/0/0 calendar=true positions=Calendar logged=yes / again: current unchanged=yes / old file: migrated version=5 held=0/0",
        Target = "store: migrated version=5 held=0/0/0 calendar=true positions=Calendar logged=yes / again: current unchanged=yes / old file: migrated version=5 held=0/0"},
    -- Migration 3 (docs/work/2026-12-05-filters-suite): the filters' working flags Refresh and Ignore leave every filter
    -- profile (the all-tabs filters, the three special categories', each tab's) while every real filter stays (a table
    -- left empty stays too: the logout save writes the profile's difference again); on a store
    -- at Version 2 with two profiles, again on its result (nothing changes), and on a profile without filters
    {Name = "drop-filter-flags",
        Recorded = "store: migrated version=5 left=0 kept=CurrentZone,EarnedBy,Faction,Tabs,TrackingAchievements logged=yes / again: current unchanged=yes / no filters: migrated version=5",
        Target = "store: migrated version=5 left=0 kept=CurrentZone,EarnedBy,Faction,Tabs,TrackingAchievements logged=yes / again: current unchanged=yes / no filters: migrated version=5"},
    -- A later migration that errors (docs/work/2026-12-07-migration-runner): migration 2 on a store at Version 1 whose
    -- account values error when read. The chain stops there (Version 1, migration 3 not run: the filter flag stays), its
    -- failure is in MigrationFailed with its step and the error with a stack, without Touched and without the chat line's
    -- cue; the next load, the values readable again, runs 2 and 3 and the record goes
    {Name = "migrate-step-errors",
        Recorded = "first=error version=1 record=step=2 planted=yes stack=yes touched=no chat=no step3=not-run / again: migrated version=5 record=none",
        Target = "first=error version=1 record=step=2 planted=yes stack=yes touched=no chat=no step3=not-run / again: migrated version=5 record=none"},
    -- A fourth migration is one entry at the end of the list: on a store at Version 3 it runs once and sets Version 4
    {Name = "migrate-added-step", Recorded = "result=migrated version=6 ran=1 again=current ran=1",
        Target = "result=migrated version=6 ran=1 again=current ran=1"},
    -- A settings-profile action and the achievement window (docs/work/2026-12-05-profile-switch), on a whole-addon boot
    -- with the window's frames as recorders: of the 29 settings whose row does frame work, how many a switch, a Copy From
    -- and a Reset Profile apply to the window when the value differs (the rest waited for a /reload or the next redraw);
    -- and Remember Position turned off by those actions leaves the window where it is (Krowi, 2026-12-06): only its row
    -- resets the account-wide place
    {Name = "profile-switch-window", Recorded = "switch=29/29 copy=29/29 reset=29/29 position-resets=0", Target = "switch=29/29 copy=29/29 reset=29/29 position-resets=0"},
    -- a switch between two profiles that hold the same values: no frame work beyond the profile's own refreshes, so
    -- nothing recentres or redraws for nothing
    {Name = "profile-switch-same", Recorded = "extra=0", Target = "extra=0"},
    -- each of the 29 differing, switched, copied and reset before Blizzard's achievement window loads (right after a
    -- /reload): no error and no load of the window; and a new profile's first weekday: the game's while Blizzard_Calendar
    -- is loaded, else the -1 of its default until the next login, since a profile action never loads Blizzard_Calendar
    -- (calendar-loads)
    {Name = "profile-switch-before-load", Recorded = "errors=0 loads=0 weekday=-1/1 calendar-loads=0", Target = "errors=0 loads=0 weekday=-1/1 calendar-loads=0"},
    -- the first weekday a login leaves in a profile without one, the achievement calendar on and off
    -- (docs/work/2026-12-25-calendar-feature)
    {Name = "calendar-login-weekday", Recorded = "on=1 off=-1", Target = "on=1 off=-1"},
    -- Open Collections Journal saved as off before it moved to the Transmog Sets section
    -- (docs/work/2026-12-25-transmog-feature), with that feature on and off: started/the value, and what its row reads
    {Name = "moved-choice-kept", Recorded = "on=true/false rows=false off=false/false rows=false",
        Target = "on=true/false rows=false off=false/false rows=false"},
    -- KrowiAF_SavedData's owner (docs/work/2026-12-07-saveddata-owner). A file shaped like the census of 2026-12-07 (every
    -- key today's code writes, a key nobody ever reads, one migration 1 deletes and one no version knows) on a current
    -- store, booted and logout-saved: the table the logout leaves, recorded on the code before the owner, so the owner
    -- changes nothing in it (the Pop Out's dated log lines as their count)
    {Name = "saveddata-boot-same",
        Recorded = [==[{AchievementPopouts={},CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}},DebugTable={[1]=1},EventObservations={[3]={}},ExcludedAchievements={[6]=true},FirstTimeSetUp={AchievementTabsSwitched=true},LastPopoutPosition={AchievementId=6,Point="CENTER",RelativePoint="CENTER",X=0,Y=0},Mystery=1,NextCharacterId=2,OptionsWindow={Seen={General="107.0"}},RememberLastPosition={Calendar={X=10,Y=-20}},TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1}]==],
        Target = [==[{AchievementPopouts={},CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}},DebugTable={[1]=1},EventObservations={[3]={}},ExcludedAchievements={[6]=true},FirstTimeSetUp={AchievementTabsSwitched=true},LastPopoutPosition={AchievementId=6,Point="CENTER",RelativePoint="CENTER",X=0,Y=0},Mystery=1,NextCharacterId=2,OptionsWindow={Seen={General="107.0"}},RememberLastPosition={Calendar={X=10,Y=-20}},TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1}]==]},
    -- the keys the owner declares, with Event reminders and the Pop Out switched off: a feature declares its keys while its
    -- files load, not in Start, so a switched-off feature's data is still known. The 16 live keys; BrowsingHistory, which
    -- today's code only ever sets to nil, is retired
    {Name = "saveddata-declared", Recorded = "started=false/false keys=11 AchievementPopouts,CharacterList,EventObservations,ExcludedAchievements,FirstTimeSetUp,LastPopoutPosition,NextCharacterId,OptionsWindow,RememberLastPosition,TabKeys,Tabs",
        Target = "started=false/false keys=11 AchievementPopouts,CharacterList,EventObservations,ExcludedAchievements,FirstTimeSetUp,LastPopoutPosition,NextCharacterId,OptionsWindow,RememberLastPosition,TabKeys,Tabs"},
    -- the same census file: the debug lines name the key nobody declares and the retired keys still saved, and the logout
    -- leaves them all in place (deleting is a numbered migration's job)
    {Name = "saveddata-undeclared", Recorded = "log=[saved data: keys nothing declares: Mystery | saved data: retired keys still saved: DebugTable] Characters=gone DebugTable=kept Mystery=kept",
        Target = "log=[saved data: keys nothing declares: Mystery | saved data: retired keys still saved: DebugTable] Characters=gone DebugTable=kept Mystery=kept"},
    -- the owner's accessor on a booted addon: an undeclared or retired key is an error; Get of an absent key is nil and
    -- creates nothing; Table creates the live table in place; Set to nil clears it
    {Name = "saveddata-access", Recorded = "undeclared=error/error/error/error absent=nil/nil table=true cleared=nil", Target = "undeclared=error/error/error/error absent=nil/nil table=true cleared=nil"},
}

-- A saved KrowiAF_SavedData shaped like the census of 2026-12-07 (14 files on Krowi's PC, counts only, no values): every
-- key today's code writes with an entry or two, Characters (written by KAF's first versions, read by nothing), DebugTable
-- (one of the keys migration 1 deletes) and Mystery (a key no version knows)
local function CensusSavedData()
    return {
        CharacterList = { ["Player-1-0000000A"] = { Name = "Alt", Realm = "Realm", Class = "MAGE", Faction = 1, Points = 120 } },
        ExcludedAchievements = { [6] = true },
        Tabs = { { AddonName = "Blizzard_AchievementUI", Name = "Achievements", BindingName = "TOGGLEACHIEVEMENT" } },
        TabKeys = { "Blizzard - Achievements" },
        RememberLastPosition = { Calendar = { X = 10, Y = -20 } },
        FirstTimeSetUp = { AchievementTabsSwitched = true },
        OptionsWindow = { Seen = { General = "107.0" } },
        ActiveEventPopUpsShown = {},
        ActiveEventChatMessagesShown = {},
        UpcomingCalendarEventPopUpsShown = {},
        UpcomingCalendarEventChatMessagesShown = {},
        EventObservations = { [3] = {} },
        AchievementPopouts = {},
        LastPopoutPosition = { Point = "CENTER", RelativePoint = "CENTER", X = 0, Y = 0, AchievementId = 6 },
        PopoutHideDebug = { [6] = "stack" },
        PopoutLifecycleLog = { "2026-12-07 10:00:00 Start empty" },
        Characters = { Old = true },
        DebugTable = { 1 },
        Mystery = 1,
    }
end

-- A settings store at the current version, so no migration runs; profile: the Default options profile's values
local function CurrentStore(profile)
    return { Version = 3, Account = {},
        Options = { Profiles = { Default = profile or {} }, ProfileOf = { ["Player - Realm"] = "Default" } },
        Filters = { Profiles = { Default = {} }, ProfileOf = { ["Player - Realm"] = "Default" } } }
end

suites.settings = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local proof = assert(loadfile(scriptDir .. "/settings-proof.lua"))()
    local isRetail = c.client == "Retail"
    local function Boot(opts)
        local ctx = optionsEnv.New(root, c.client, opts)
        assert(#ctx.Errors == 0, "load error: " .. tostring(ctx.Errors[1]))
        return ctx, ctx.addon.Options.Window.Model
    end
    local function Walk(t, keys)
        for _, key in ipairs(keys) do
            if type(t) ~= "table" then return nil end
            t = t[key]
        end
        return t
    end
    -- The current options profile's micro button tab and first tab (the lowest order), by addon and tab name
    local function TabState(addon)
        local s = addon.Settings
        local tabs = addon.SavedVariables.SavedData.Get("Tabs")
        local function Name(tab)
            if not tab then return "none" end
            return (tab.AddonName == "Blizzard_AchievementUI" and "Blizzard" or "KAF") .. "/" .. tab.Name
        end
        local first, firstOrder
        for addonName in s.Entries("tabs.order") do
            for tabName, order in s.Entries("tabs.order", addonName) do
                if not firstOrder or order < firstOrder then first, firstOrder = { AddonName = addonName, Name = tabName }, order end
            end
        end
        return ("micro=%s first=%s"):format(Name(tabs[s.Get("window.microButtonTab")]), Name(first))
    end
    -- The old file (fixtures/settings-baseline-<client>.lua) as a boot reads it, with the mark every file the old code
    -- wrote since 104 holds (the DataIntegrityManager set it at the first load): the fixture writer never ran it, and
    -- without it the migration would merge the Legion Assault toggles
    local function OldFileForBoot()
        local file = scriptDir .. "/fixtures/settings-baseline-" .. c.client
        local saved = assert(loadfile(file .. ".lua"))()
        local values = assert(loadfile(file .. "-values.lua"))()
        saved.KrowiAF_SavedData.Fixes = { MergeLegionAssaultToggles = true }
        return saved, values
    end
    -- The options of the Data Manager's old window (docs/work/2026-12-05-data-manager): the rows went with the window and
    -- migration 2 drops their values, so the frozen fixtures' values for them are read by nothing; retired, as
    -- Categories.Excluded.CharacterSpecific is below
    local retiredOptions = {
        ["Layout.args.Window.args.Movable.args.DataManagerRememberLastPosition"] = true,
        ["Layout.args.Window.args.Movable.args.DataManagerResetPosition"] = true,
        ["Layout.args.DataManager.args.MouseWheelPanScalar.args.MouseWheelPanScalar"] = true,
    }
    -- Rows that moved under a feature since, by the Id the fixtures hold: Achievement guides'
    -- (docs/work/2026-12-25-guides-feature)
    local movedOptions = {}
    for _, name in ipairs({ "Tooltip", "RightClickMenu", "Icon", "MouseoverShow", "ExpandedRow", "ActionStyle", "WaypointProvider" }) do
        movedOptions["Layout.args.Achievements.args.Style.args.Style.args.Guide" .. name] =
            "Features.args.AchievementGuides.args." .. (name == "WaypointProvider" and "" or "Settings.args.") .. "Guide" .. name
    end
    -- the browsing history's (docs/work/2026-12-25-browsing-history-feature)
    movedOptions["Layout.args.Header.args.BrowserHistory.args.Track"] = "Features.args.BrowsingHistory.args.Enabled"
    -- the world map button's (docs/work/2026-12-25-world-map-button-feature)
    movedOptions["General.args.Icon.args.WorldMap.args.ShowWorldMapIcon"] = "Features.args.WorldMapButton.args.Enabled"
    -- the achievement calendar's (docs/work/2026-12-25-calendar-feature)
    for old, new in next, {
        ["Layout.args.Calendar.args.General.args.LockAchievementMonth"] = "LockAchievementMonth",
        ["Layout.args.Calendar.args.General.args.LockMonth"] = "LockMonth",
        ["Layout.args.Calendar.args.Weekdays.args.FirstDayOfTheWeek"] = "FirstDayOfTheWeek",
        ["Layout.args.Calendar.args.SideFrameMouseWheelPanScalar.args.MouseWheelPanScalar"] = "MouseWheelPanScalar",
        ["Layout.args.Header.args.CalendarButton.args.OffsetX"] = "Button.args.OffsetX",
        ["Layout.args.Header.args.CalendarButton.args.OffsetY"] = "Button.args.OffsetY",
        ["Layout.args.Window.args.Movable.args.CalendarRememberLastPosition"] = "RememberLastPosition",
        ["Layout.args.Window.args.Movable.args.CalendarResetPosition"] = "ResetPosition",
    } do movedOptions[old] = "Features.args.AchievementCalendar.args.Settings.args." .. new end
    movedOptions["General.args.Icon.args.WorldMap.args.AddAddonNameToWorldMapIcon"] = "Features.args.WorldMapButton.args.Settings.args.AddAddonNameToWorldMapIcon"
    -- On a booted ctx: every option in both options profiles, every filter and search value, against what the old
    -- build read (the -values fixture), by option Id
    local firstWeekDayOption = "Layout.args.Calendar.args.Weekdays.args.FirstDayOfTheWeek"
    local function SameByOption(values, ctx)
        local byId = {}
        for _, item in ipairs(ctx.addon.Options.Window.Model.Options()) do byId[item.Option.Id] = item.Option end
        local missing = 0
        local function Compare(expected)
            local wrong = 0
            for id, value in next, expected do
                local option = byId[movedOptions[id] or id]
                if retiredOptions[id] then
                    -- retired
                elseif not option then
                    missing = missing + 1
                elseif id == firstWeekDayOption and value == -1 and option:Get() == ctx.env.CALENDAR_FIRST_WEEKDAY then
                    -- a profile without a first weekday: the old build read -1 after a switch, a login gave it the game's;
                    -- a switch now does what the login did (docs/work/2026-12-05-profile-switch)
                elseif option:Get() ~= value then
                    wrong = wrong + 1
                end
            end
            return wrong
        end
        local settings = ctx.addon.Settings
        local default = Compare(values.Options.Default)
        settings.SetProfile("options", "Second")
        local second = Compare(values.Options.Second)
        settings.SetProfile("options", "Default")
        local filters, search = 0, 0
        for _, entry in ipairs(values.Filters) do
            if Walk(settings.GetObject("filters"), entry.Keys) ~= entry.Value then filters = filters + 1 end
        end
        for _, entry in ipairs(values.Search) do
            if Walk(settings.GetObject("search"), entry.Keys) ~= entry.Value then search = search + 1 end
        end
        return ("default=%d second=%d filters=%d search=%d missing=%d"):format(default, second, filters, search, missing)
    end    -- The migration runner alone (settings-store.lua), the old file as plain tables, and the runner's context
    local storeHelper = assert(loadfile(scriptDir .. "/settings-store.lua"))()
    -- The two keys migration 2 drops (the Data Manager's own window went, docs/work/2026-12-05-data-manager). Migration 1
    -- still moves the old file's values into them (Settings/Renames.lua), so a check of its records against the store
    -- both migrations leave counts those records apart, as retired
    local dataManagerWindowKeys = { "window.rememberPosition.dataManager", "dataManager.mouseWheelPanScalar" }
    local function RetiredFailures(check, failures)
        local retired = 0
        for n = #failures, 1, -1 do
            local record, key = failures[n], nil
            if record.Section == "options" and record.Path then
                local _
                _, key = check.Home(record.Path)
            end
            for _, retiredKey in ipairs(dataManagerWindowKeys) do
                if key == retiredKey then
                    retired = retired + 1
                    table.remove(failures, n)
                    break
                end
            end
        end
        return retired
    end
    local function Runner(clear)
        local s = storeHelper.Runner(root)
        s.Migrations.ClearOld = clear
        return s
    end
    local function OldFile()
        local saved = assert(loadfile(scriptDir .. "/fixtures/settings-baseline-" .. c.client .. ".lua"))()
        return { Options = saved.KrowiAF_Options, Filters = saved.KrowiAF_Filters, SearchOptions = saved.KrowiAF_SearchOptions,
            SavedData = saved.KrowiAF_SavedData }
    end
    local function Context(version)
        return { Character = "Player - Realm", AddonVersion = version or "107.0", IsMainline = isRetail,
            IsAccountWide = function() return false end }
    end
    local function Keys(t)
        local keys = {}
        for k in next, t or {} do keys[#keys + 1] = k end
        table.sort(keys, KeyOrder)
        for n, k in ipairs(keys) do keys[n] = tostring(k) end
        return table.concat(keys, ",")
    end
    -- The rename table and the migration's own classifier (Settings/Check.lua's Home: an old options path's home, "value",
    -- "map" or "object", its key, the keys under the map's or object's path, and whether it is of account scope)
    local function Renames()
        local s = storeHelper.Runner(root)
        return s.Renames, s.Check
    end
    local function Split(path)
        local segments = {}
        for segment in path:gmatch("[^%.]+") do segments[#segments + 1] = segment end
        return segments
    end
    -- Where in KrowiAF_Settings the old path's value goes, as SavedKeys writes a path (a profile as *)
    local function NewPath(check, segments)
        local kind, key, rest, account = check.Home(segments)
        if not kind then return nil end
        local base = account and "KrowiAF_Settings.Account." or "KrowiAF_Settings.Options.Profiles.*."
        if kind == "value" then return base .. key end
        return base .. key .. "." .. check.Join(rest)
    end
    -- The profile switch and the achievement window (docs/work/2026-12-05-profile-switch): every setting whose row does
    -- frame work and follows a profile action, with a value other than its default and the name of that work. Remember
    -- Position is not one: its reset stays with its row (Krowi, 2026-12-06; profile-switch-window's position-resets).
    -- The first weekday is measured by what the calendar draws with, since a new profile's -1 is replaced.
    local function WindowKeys(addon)
        local enum = addon.Enum
        return {
            { "window.movable", false, "movable" },
            { "window.categoriesFrameWidthOffset", 100, "width" },
            { "window.achievementsFrameWidthOffset", 100, "width" },
            { "window.achievementFrameHeightOffset", 300, "height" },
            { "window.calendarButton.offsetX", 5, "calendar-button" },
            { "window.calendarButton.offsetY", 5, "calendar-button" },
            { "searchBox.mouseWheelPanScalar", 9, "wheel-search" },
            { "summary.mouseWheelPanScalar", 9, "wheel-summary" },
            { "categories.mouseWheelPanScalar", 9, "wheel-categories" },
            { "achievements.mouseWheelPanScalar", 9, "wheel-achievements" },
            { "calendar.mouseWheelPanScalar", 9, "wheel-calendar" },
            { "categories.indentation", 20, "indentation" },
            { "categories.mergeSmallThreshold", 20, "signal-Filters" },
            { "minimap.showIcon", true, "minimap" },
            { "worldMap.showIcon", false, "worldmap" },
            { "window.trackBrowsingHistory", false, "history" },
            { "achievements.showAllianceFactionIcon", true, "signal-Looks" },
            { "achievements.showHordeFactionIcon", true, "signal-Looks" },
            { "achievements.factionIconAlpha", 0.5, "signal-Looks" },
            { "achievements.showTemporarilyObtainableIcon", false, "signal-Looks" },
            { "achievements.temporarilyObtainableHeaderColors", false, "signal-Looks" },
            { "achievements.showWarbandIcon", false, "signal-Looks" },
            { "achievements.warbandHeaderColor", false, "signal-Looks" },
            { "guides.icon", false, "signal-Looks" },
            { "guides.expandedRow", true, "signal-Looks" },
            { "guides.actionStyle", enum.GuideActionStyle.Links, "signal-Looks" },
            { "guides.waypointProvider", enum.GuideWaypointProvider.MapPin, "signal-Looks" },
            { "summary.numAchievements", 10, "signal-Summary" },
            { "calendar.firstWeekDay", 3, "weekday" },
        }
    end
    -- The window's frames as recorders on a whole-addon boot: each frame work counts a call by its name. Loaded:
    -- Blizzard's achievement window and the addon's frames on it exist (C_AddOns says it is loaded); Unload: they do not
    -- (false, since the env answers an unknown global with a stub), until something loads Blizzard_AchievementUI, which
    -- makes them, as its ADDON_LOADED does in game. What the profile's other refreshes call (the tabs, the header, the
    -- special categories, the micro button) does nothing here.
    local function WindowRig(ctx)
        local env, addon = ctx.env, ctx.addon
        local s = addon.Settings
        local rig = { Counts = {}, Loads = 0 }
        local loaded = false
        local function Count(work) rig.Counts[work] = (rig.Counts[work] or 0) + 1 end
        local function Counter(work) return function() Count(work) end end
        local function Noop() end
        local function Scroll(work, t)
            t = t or {}
            t.ScrollBox = setmetatable({}, { __newindex = function(_, k) if k == "wheelPanScalar" then Count(work) end end })
            t.ScrollBar = {}
            return t
        end
        local frameNames = { "AchievementFrame", "KrowiAF_AchievementCalendarFrame", "KrowiAF_AchievementFrameCalendarButton",
            "KrowiAF_SearchBoxFrame", "KrowiAF_SummaryFrame", "KrowiAF_CategoriesFrame", "KrowiAF_AchievementsFrame" }
        function rig.Load()
            loaded = true
            rawset(env, "AchievementFrame", { ResetPosition = Counter("reset-window"), Header = { PointBorder = {} } })
            rawset(env, "KrowiAF_AchievementCalendarFrame", {
                Update = function() rig.Drawn = s.Get("calendar.firstWeekDay"); Count("weekday") end,
                SideFrame = { AchievementsFrame = Scroll("wheel-calendar") } })
            rawset(env, "KrowiAF_AchievementFrameCalendarButton", {}) -- the header row places it
            rawset(env, "KrowiAF_SearchBoxFrame", { ResultsFrame = Scroll("wheel-search") })
            rawset(env, "KrowiAF_SummaryFrame", { AchievementsFrame = Scroll("wheel-summary"), Update = Noop })
            rawset(env, "KrowiAF_CategoriesFrame", Scroll("wheel-categories", { ScrollView = { Layout = Counter("indentation") } }))
            rawset(env, "KrowiAF_AchievementsFrame", Scroll("wheel-achievements"))
            local history = addon.BrowsingHistory.Of(addon.Windows.Today)
            history.PrevButton, history.NextButton = { SetShown = Counter("history") }, { SetShown = Noop }
            addon.Gui.SelectedTab = { SelectedCategory = {} }
        end
        function rig.Unload()
            loaded = false
            for _, name in ipairs(frameNames) do rawset(env, name, false) end
            local history = addon.BrowsingHistory.Of(addon.Windows.Today)
            history.PrevButton, history.NextButton = nil, nil
            addon.Gui.SelectedTab = nil
        end
        -- Blizzard_Calendar, whose localization gives the game's first weekday: loaded or not as a scenario says
        -- (rig.CalendarLoaded); a load from the addon counts in rig.CalendarLoads
        rig.CalendarLoaded, rig.CalendarLoads = true, 0
        local isLoaded = env.C_AddOns.IsAddOnLoaded
        rawset(env.C_AddOns, "IsAddOnLoaded", function(name)
            if name == "Blizzard_AchievementUI" then return loaded end
            if name == "Blizzard_Calendar" then return rig.CalendarLoaded end
            return isLoaded(name)
        end)
        rawset(env.C_AddOns, "LoadAddOn", function(name)
            if name == "Blizzard_AchievementUI" and not loaded then
                rig.Loads = rig.Loads + 1
                rig.Load()
            elseif name == "Blizzard_Calendar" and not rig.CalendarLoaded then
                rig.CalendarLoads = rig.CalendarLoads + 1
                rig.CalendarLoaded = true
            end
        end)
        env.IsAddOnLoaded = env.C_AddOns.IsAddOnLoaded
        local gui = addon.Gui
        gui.SetAchievementFrameWidth = Counter("width")
        gui.SetAchievementFrameHeight = Counter("height")
        gui.ShowHideTabs = Noop
        gui.AchievementFrameHeader = { AnchorHeader = Noop }
        gui.HeaderButtons.Layout = function() -- counts once the button holds the offsets of the settings
            local button = rawget(env, "KrowiAF_AchievementFrameCalendarButton")
            if button and button.OffsetX == s.Get("window.calendarButton.offsetX")
                and button.OffsetY == s.Get("window.calendarButton.offsetY") then
                Count("calendar-button")
            end
        end
        local savedData = addon.SavedVariables.SavedData
        local setPosition = savedData.SetPosition
        savedData.SetPosition = function(name, ...) -- every way to reset the calendar's place writes it here
            if name == "Calendar" then Count("reset-calendar") end
            return setPosition(name, ...)
        end
        addon.Changes.Fire = function(kind) Count("signal-" .. kind) end -- what the window redraws (Data/Changes.lua)
        addon.WorldMapButton.Button = { Refresh = Counter("worldmap") }
        addon.MakeWindowMovable, addon.MakeWindowStatic = Counter("movable"), Counter("movable")
        addon.Icon = { Show = Counter("minimap"), Hide = Counter("minimap") }
        addon.ChangeAchievementMicroButtonOnClick = Noop
        addon.ResetWatchListCategories, addon.ResetTrackingAchievementsCategories, addon.ResetExcludedCategories = Noop, Noop, Noop
        addon.SpecialCategories.LoadExcludedAchievements, addon.SpecialCategories.LoadTrackingAchievements = Noop, Noop
        addon.SpecialCategories.LoadWatchedAchievements = Noop
        -- The calls fn made, by work, and what the calendar drew with
        function rig.Measure(fn)
            local counts = {}
            rig.Counts, rig.Drawn = counts, nil
            fn()
            rig.Counts = {} -- what runs between two measures counts nowhere
            return counts
        end
        rig.Load()
        return rig
    end
    local reads = {
        ["moved-choice-kept"] = function()
            local key = "rightClickMenu.transmogSets.openJournal"
            local function Read(changes)
                changes[key] = false
                local ctx, model = Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore(changes) } })
                local rows = {}
                for _, item in ipairs(model.Options()) do
                    if tostring(item.Option.Id):find("OpenJournal", 1, true) then rows[#rows + 1] = tostring(item.Option:Get()) end
                end
                return ("%s/%s rows=%s"):format(tostring(ctx.addon.Features.IsStarted("TransmogSets")), tostring(ctx.addon.Settings.Get(key)), table.concat(rows, ","))
            end
            return ("on=%s off=%s"):format(Read({}), Read({ ["transmogSets.enabled"] = false }))
        end,
        ["saveddata-boot-same"] = function()
            local ctx = Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore(), KrowiAF_SavedData = CensusSavedData() } })
            ctx.Logout()
            local after = {} -- a copy, so the write check sees the saved table as the addon left it
            for key, value in pairs(rawget(ctx.env, "KrowiAF_SavedData")) do after[key] = value end
            local log = after.PopoutLifecycleLog
            after.PopoutLifecycleLog = type(log) == "table" and #log or log
            return Compact(after)
        end,
        ["saveddata-declared"] = function()
            local ctx = Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore({ ["eventReminders.enabled"] = false, ["popOut.enabled"] = false }) } })
            local features, owner = ctx.addon.Features, ctx.addon.SavedVariables.SavedData
            local started = tostring(features.IsStarted("EventReminders")) .. "/" .. tostring(features.IsStarted("PopOut"))
            if type(owner) ~= "table" then return "started=" .. started .. " no owner" end
            local keys = {}
            for key in owner.Declared() do keys[#keys + 1] = key end
            table.sort(keys)
            return ("started=%s keys=%d %s"):format(started, #keys, table.concat(keys, ","))
        end,
        ["saveddata-undeclared"] = function()
            local ctx = Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore(), KrowiAF_SavedData = CensusSavedData() } })
            ctx.Logout()
            local owner = ctx.addon.SavedVariables.SavedData
            local log = type(owner) == "table" and table.concat(owner.Log, " | ") or "no owner"
            local after = rawget(ctx.env, "KrowiAF_SavedData")
            local kept = {}
            for _, key in ipairs({ "Characters", "DebugTable", "Mystery" }) do kept[#kept + 1] = key .. "=" .. (after[key] ~= nil and "kept" or "gone") end
            return ("log=[%s] %s"):format(log, table.concat(kept, " "))
        end,
        ["saveddata-access"] = function()
            local ctx = Boot()
            local owner = ctx.addon.SavedVariables.SavedData
            if type(owner) ~= "table" then return "no owner" end
            local sv = rawget(ctx.env, "KrowiAF_SavedData")
            local function Fails(fn, ...) return pcall(fn, ...) and "ok" or "error" end
            local undeclared = Fails(owner.Get, "Nope") .. "/" .. Fails(owner.Table, "Nope") .. "/" .. Fails(owner.Set, "Nope", 1)
                .. "/" .. Fails(owner.Get, "Characters")
            local absent = tostring(owner.Get("LastPopoutPosition")) .. "/" .. tostring(rawget(sv, "LastPopoutPosition"))
            local excluded = owner.Table("ExcludedAchievements")
            excluded[6] = true
            local made = tostring(sv.ExcludedAchievements == excluded and owner.Table("ExcludedAchievements") == excluded)
            owner.Set("ExcludedAchievements", nil)
            return ("undeclared=%s absent=%s table=%s cleared=%s"):format(undeclared, absent, made, tostring(sv.ExcludedAchievements))
        end,
        ["old-file-same-values"] = function()
            local saved, values = OldFileForBoot()
            return SameByOption(values, Boot({ SavedVariables = saved }))
        end,
        ["second-login"] = function()
            local saved, values = OldFileForBoot()
            local first = Boot({ SavedVariables = saved })
            first.Logout()
            local store = rawget(first.env, "KrowiAF_Settings") -- the boot left Version 2: the next login migrates nothing
            local again = Boot({ SavedVariables = { KrowiAF_Settings = store, KrowiAF_SavedData = saved.KrowiAF_SavedData } })
            local priority = again.addon.Settings.GetObject("tooltips.points.sortPriority")
            local parts = {}
            for n = 1, 5 do parts[n] = tostring(priority[n]) end
            return SameByOption(values, again) .. " sort=" .. table.concat(parts, ",") .. " migrated-again=" ..
                (#again.addon.Settings.Migrations.Log == 0 and "no" or "yes")
        end,
        ["profile-switch"] = function()
            local ctx = Boot()
            local addon = ctx.addon
            local s = addon.Settings
            local function Yes(v) return v and "yes" or "no" end
            s.Set("advanced.debugInfo", true) -- account scope: no profile switch moves it
            local events = 0
            s.OnChange("achievements.compact", function() events = events + 1 end)
            s.SetProfile("options", "SettingsTest")
            s.Set("achievements.compact", true) -- this profile's own value: an event
            s.SetProfile("options", "Default") -- the value differs again: an event
            local switched = s.CurrentProfile("options") == "Default" and s.Get("achievements.compact") == false
            local filtersKept = s.CurrentProfile("filters") == "Default"
            local accountKept = s.Get("advanced.debugInfo") == true
            s.DeleteProfile("options", "SettingsTest")
            addon.SearchOptions.Changed = nil
            s.SetProfile("filters", "SettingsTest")
            local follow = true
            for t in next, addon.Tabs do
                if addon.Tabs[t].Filters ~= s.GetObject("filters").Tabs[t] then follow = false end
            end
            local searchStale, optionsKept = addon.SearchOptions.Changed == true, s.CurrentProfile("options") == "Default"
            s.SetProfile("filters", "Default")
            s.DeleteProfile("filters", "SettingsTest")
            s.Set("advanced.debugInfo", false)
            return ("options-switch=%s events=%d filters-kept=%s account-kept=%s filters-follow=%s search-stale=%s options-kept=%s"):format(
                Yes(switched), events, Yes(filtersKept), Yes(accountKept), Yes(follow), Yes(searchStale), Yes(optionsKept))
        end,
        ["sort-lists"] = function()
            local file = scriptDir .. "/fixtures/settings-baseline-" .. c.client
            local saved = assert(loadfile(file .. ".lua"))()
            local sort = saved.KrowiAF_Options.profiles.Default.AchievementPoints.Tooltip.Sort
            local holes = 0
            for n = 1, 5 do if sort.Priority[n] == nil then holes = holes + 1 end end
            local ctx = Boot({ SavedVariables = saved })
            local priority = ctx.addon.Settings.GetObject("tooltips.points.sortPriority")
            local reverse = ctx.addon.Settings.GetObject("tooltips.points.sortReverse")
            local parts = {}
            for n = 1, 5 do parts[n] = tostring(priority[n]) .. (reverse[n] and "r" or "") end
            return ("old-holes=%d list=%s length=%d"):format(holes, table.concat(parts, ","), #priority)
        end,
        ["runner-quiet"] = function()
            local file = scriptDir .. "/fixtures/settings-baseline-" .. c.client
            local saved = assert(loadfile(file .. ".lua"))()
            saved.KrowiAF_Options.profiles.Default.EnableDebugInfo = true
            local ctx = optionsEnv.New(root, c.client, { SavedVariables = saved })
            local log = ctx.addon.Settings.Migrations.Log
            return ("errors=%d log=%s debug=%s"):format(#ctx.Errors, #log > 0 and "yes" or "no",
                ctx.addon.Diagnostics.DebugEnabled() and "on" or "off")
        end,
        ["sparse-save"] = function()
            local ctx = Boot()
            local s = ctx.addon.Settings
            s.Set("achievements.compact", true)
            s.Set("achievements.compact", false) -- back to its default: not saved
            s.GetObject("filters").MergeSmallCategories = false
            ctx.Logout()
            local stored = rawget(ctx.env, "KrowiAF_Settings")
            local options = stored.Options.Profiles.Default or {}
            local filters = (stored.Filters.Profiles.Default or {}).filters
            return ("compact=%s filters=%s"):format(options["achievements.compact"] == nil and "absent" or "saved", Compact(filters))
        end,
        ["first-install-boot"] = function()
            local ctx = Boot()
            ctx.Logout()
            return "saved=" .. Compact(rawget(ctx.env, "KrowiAF_Settings"))
        end,
        ["tabs-new-profile"] = function()
            local ctx = Boot()
            local s = ctx.addon.Settings
            local install = TabState(ctx.addon)
            s.SetProfile("options", "TabsNew")
            local new = TabState(ctx.addon)
            s.Set("window.microButtonTab", 2)
            s.ResetProfile("options")
            local reset = TabState(ctx.addon)
            s.SetProfile("options", "Default")
            s.DeleteProfile("options", "TabsNew")
            return ("install: %s / new: %s / reset: %s"):format(install, new, reset)
        end,
        ["tabs-existing-profiles"] = function()
            local first = Boot()
            first.Logout()
            local store, savedData = rawget(first.env, "KrowiAF_Settings"), rawget(first.env, "KrowiAF_SavedData")
            local index = {}
            for i, tab in ipairs(savedData.Tabs) do index[tab.AddonName .. "/" .. tab.Name] = i end
            local blizzard, kaf = index["Blizzard_AchievementUI/Achievements"], index["Krowi_AchievementFilter/Achievements"]
            store.Version = 4
            store.Options.Profiles = {
                Default = { ["tabs.order"] = { Blizzard_AchievementUI = { Achievements = kaf }, Krowi_AchievementFilter = { Achievements = blizzard } },
                    ["window.microButtonTab"] = kaf },
                Untouched = {},
                ByHand = { ["window.microButtonTab"] = index["Krowi_AchievementFilter/Expansions"] },
            }
            local again = Boot({ SavedVariables = { KrowiAF_Settings = store, KrowiAF_SavedData = savedData,
                KrowiAF_Achievements = rawget(first.env, "KrowiAF_Achievements") } })
            local s, out = again.addon.Settings, {}
            for _, name in ipairs({ "Default", "Untouched", "ByHand" }) do
                s.SetProfile("options", name)
                out[#out + 1] = name .. ": " .. TabState(again.addon)
            end
            return table.concat(out, " / ")
        end,
        ["renames-cover"] = function()
            local renames, check = Renames()
            local counts, noRow, seen = {}, {}, {}
            local function Check(source, segments)
                local path = table.concat(segments, ".")
                if path == "Categories.Excluded.CharacterSpecific" then return end -- an unused default (renames.md, Not carried over)
                counts[source] = (counts[source] or 0) + 1
                if not check.Home(segments) and not seen[path] then
                    seen[path] = true
                    noRow[#noRow + 1] = path
                end
            end
            local function Leaves(t, prefix, source)
                for k, v in next, t do
                    if k ~= "*" and k ~= "**" then
                        local segments = { unpack(prefix) }
                        segments[#segments + 1] = tostring(k)
                        if type(v) == "table" then Leaves(v, segments, source) else Check(source, segments) end
                    end
                end
            end
            for _, paths in next, assert(loadfile(scriptDir .. "/fixtures/settings-option-paths-" .. c.client .. ".lua"))() do
                for _, path in ipairs(paths) do Check("option-paths", Split(path:gsub("^KrowiAF_Options%.profiles%.%*%.", ""))) end
            end
            Leaves(assert(loadfile(scriptDir .. "/fixtures/settings-old-defaults-" .. c.client .. ".lua"))().Options.profile, {}, "defaults")
            for _, profile in next, assert(loadfile(scriptDir .. "/fixtures/settings-baseline-" .. c.client .. ".lua"))().KrowiAF_Options.profiles do
                Leaves(profile, {}, "fixture")
            end
            local byKey, shared = {}, 0
            for _, key in next, renames.Values do
                if byKey[key] then shared = shared + 1 end
                byKey[key] = true
            end
            table.sort(noRow)
            return ("option-paths=%d defaults=%d fixture=%d no-row=%d shared=%d%s"):format(counts["option-paths"] or 0,
                counts.defaults or 0, counts.fixture or 0, #noRow, shared, #noRow > 0 and (" (" .. table.concat(noRow, ", ", 1, math.min(3, #noRow)) .. ")") or "")
        end,
        ["renames-by-option"] = function()
            local _, check = Renames()
            local frozen = assert(loadfile(scriptDir .. "/fixtures/settings-option-paths-" .. c.client .. ".lua"))()
            local ctx, model = Boot()
            local present = {}
            for _, item in ipairs(model.Options()) do present[item.Option.Id] = true end
            local function Save()
                local settings = ctx.addon.Settings
                if settings and settings.IsLoaded() then settings.Save() end
            end
            local _, _, lines = proof.SavedKeys(ctx, { "KrowiAF_Settings" }, Save)
            local written = {}
            for _, line in ipairs(lines) do
                local id, list = line:match("^(.-) => (.*)$")
                written[id] = list
            end
            local count, match, differ, none, missing, retired = 0, 0, 0, 0, 0, 0
            for oldId, paths in next, frozen do
                local id = movedOptions[oldId] or oldId
                count = count + 1
                if retiredOptions[id] then
                    retired = retired + 1
                elseif not present[id] then
                    missing = missing + 1
                else
                    local expected, unique = {}, {}
                    for _, path in ipairs(paths) do
                        local new = NewPath(check, Split(path:gsub("^KrowiAF_Options%.profiles%.%*%.", "")))
                        if new and not unique[new] then
                            unique[new] = true
                            expected[#expected + 1] = new
                        end
                    end
                    table.sort(expected)
                    local got = written[id] or ""
                    if got == "" then
                        none = none + 1
                    elseif got == table.concat(expected, ",") then
                        match = match + 1
                    else
                        differ = differ + 1
                    end
                end
            end
            return ("options=%d match=%d differ=%d none=%d missing=%d retired=%d"):format(count, match, differ, none, missing, retired)
        end,
        ["defaults-unchanged"] = function()
            local ctx = Boot()
            local settings = ctx.addon.Settings
            local check = storeHelper.Runner(root).Check
            local old = assert(loadfile(scriptDir .. "/fixtures/settings-old-defaults-" .. c.client .. ".lua"))()
            local counts = { value = 0, map = 0, object = 0, retired = 0 }
            local differ, missing, seenValue = {}, {}, {}
            -- the old defaults of the Data Manager's old window, whose declarations went with it (retiredOptions above)
            local retiredPaths = { ["DataManager.MouseWheelPanScalar"] = true, ["Window.RememberLastPosition.DataManager"] = true }
            local function Leaves(t, prefix)
                for k, v in next, t do
                    local segments = { unpack(prefix) }
                    segments[#segments + 1] = k
                    if type(v) == "table" then
                        Leaves(v, segments)
                    else
                        local path = check.Join(segments)
                        local kind, key, rest = check.Home(segments)
                        local declaration = key and settings.Declaration(key)
                        if path == "Categories.Excluded.CharacterSpecific" then
                            -- an unused default (renames.md, Not carried over)
                        elseif retiredPaths[path] then
                            counts.retired = counts.retired + 1
                        elseif not declaration then
                            missing[#missing + 1] = path
                        else
                            counts[kind] = counts[kind] + 1
                            local got
                            if kind == "value" then
                                seenValue[key] = true
                                got = declaration.Default
                                if declaration.Type ~= type(v) then got = "type " .. tostring(declaration.Type) end
                            elseif kind == "map" then
                                got = settings.EntryDefault(key, unpack(rest))
                            else
                                got = Walk(declaration.Default, rest)
                            end
                            if got ~= v then differ[#differ + 1] = path end
                        end
                    end
                end
            end
            Leaves(old.Options.profile, {})
            local function Same(a, b)
                if type(a) ~= "table" or type(b) ~= "table" then return a == b end
                for k, v in next, a do if not Same(v, b[k]) then return false end end
                for k in next, b do if a[k] == nil then return false end end
                return true
            end
            local new = {}
            for key, declaration in settings.Declared() do
                if declaration.Kind == "value" and not seenValue[key] then new[#new + 1] = key end
            end
            table.sort(differ)
            table.sort(missing)
            table.sort(new)
            local function List(t) return #t == 0 and "0" or (#t .. " (" .. table.concat(t, ", ", 1, math.min(3, #t)) .. ")") end
            return ("values=%d map-entries=%d object-fields=%d differ=%s missing=%s retired=%d new=%s filters=%s search=%s"):format(
                counts.value, counts.map, counts.object, List(differ), List(missing), counts.retired, List(new),
                Same(settings.Declaration("filters").Default, old.Filters.profile) and "same" or "differ",
                Same(settings.Declaration("search").Default, old.SearchOptions.profile) and "same" or "differ")
        end,
        ["rows-round-trip"] = function()
            local _, model = Boot()
            local count, back, differ = 0, 0, {}
            for _, item in ipairs(model.Options()) do
                local option = item.Option
                if model.Settable(option) then
                    local before = option:Get()
                    local value = model.OtherValue(option, before)
                    if value ~= nil then
                        count = count + 1
                        pcall(option.Set, option, value)
                        local ok, got = pcall(option.Get, option)
                        if ok and got == value then back = back + 1 else differ[#differ + 1] = option.Id end
                        pcall(option.Set, option, before)
                    end
                end
            end
            table.sort(differ)
            return ("options=%d back=%d differ=%s"):format(count, back,
                #differ == 0 and "0" or (#differ .. " (" .. table.concat(differ, ", ", 1, math.min(4, #differ)) .. ")"))
        end,
        ["migrate-fixture"] = function()
            local s = Runner(true)
            local sv = OldFile()
            local result = s.Migrations.Run(sv, Context())
            -- the check again, against a fresh copy of the old file with the Legion Assaults merge applied
            local fresh = OldFile()
            local profiles = fresh.Options.profiles
            s.Migrations.MergeLegionAssaultToggles(profiles, {}, false)
            local old = s.Check.Old(fresh, profiles, Context())
            local records = 0
            s.Check.Records(old, function() records = records + 1 end)
            local failures, notCarried = s.Check.Run(old, sv.Settings)
            local retired = RetiredFailures(s.Check, failures)
            local cleared = (sv.Options == nil and 1 or 0) + (sv.Filters == nil and 1 or 0) + (sv.SearchOptions == nil and 1 or 0)
            return ("result=%s version=%s records=%d failures=%d retired=%d not-carried=%d profiles=%s filter-profiles=%s profile-of=%s cleared=%d"):format(
                result, tostring(sv.Settings.Version), records, #failures, retired, #notCarried, Keys(sv.Settings.Options.Profiles),
                Keys(sv.Settings.Filters.Profiles), Compact(sv.Settings.Options.ProfileOf), cleared)
        end,
        ["migrate-twice"] = function()
            local s = Runner(true)
            local sv = OldFile()
            local first = s.Migrations.Run(sv, Context())
            local before = Compact(sv.Settings)
            local second = s.Migrations.Run(sv, Context())
            local dry = Runner(false)
            local svDry = OldFile()
            local a = dry.Migrations.Run(svDry, Context())
            local built = Compact(svDry.Settings)
            local b = dry.Migrations.Run(svDry, Context())
            return ("first=%s second=%s unchanged=%s dry=%s/%s rebuilt-same=%s version=%s old=%s"):format(first, second,
                Compact(sv.Settings) == before and "yes" or "no", a, b, Compact(svDry.Settings) == built and "yes" or "no",
                svDry.Settings.Version == nil and "none" or tostring(svDry.Settings.Version),
                (svDry.Options and svDry.Filters and svDry.SearchOptions) and "kept" or "cleared")
        end,
        ["migrate-fails"] = function()
            local s = Runner(true)
            local check = s.Check
            -- two value rows of the old Default profile are dropped by a broken move: the first (sorted) that the
            -- second profile holds too, which the player then sets in Default only, and the first that it does not
            local both, defaultOnly = {}, {}
            local profiles = OldFile().Options.profiles
            check.Records(check.Old({}, { Default = profiles.Default }, Context()), function(record)
                if check.Home(record.Path) == "value" then
                    local list = Walk(profiles.Second, record.Path) ~= nil and both or defaultOnly
                    list[#list + 1] = check.Join(record.Path)
                end
            end)
            table.sort(both)
            table.sort(defaultOnly)
            local kept, moved = both[1], defaultOnly[1]
            local realMove = check.Move
            check.Move = function(new, record, value, old)
                local path = record.Section == "options" and check.Join(record.Path)
                if path == kept or path == moved then return end
                return realMove(new, record, value, old)
            end
            local sv = OldFile()
            local first = s.Migrations.Run(sv, Context())
            local failed = sv.Settings.MigrationFailed
            local failing = failed and failed.Paths and #failed.Paths or -1
            local version = sv.Settings.Version or 0
            local oldKept = (sv.Options and sv.Filters and sv.SearchOptions) and "kept" or "cleared"
            local inUse = sv.Settings.Options and sv.Settings.Options.Profiles.Default and "yes" or "no"
            local second = s.Migrations.Run(sv, Context())
            -- the fix release; meanwhile the player set the first value (the store records it in Touched)
            check.Move = realMove
            local _, keptKey = check.Home(Split(kept))
            local _, movedKey = check.Home(Split(moved))
            sv.Settings.Options.Profiles.Default[keptKey] = "player"
            failed.Touched["options:Default:" .. keptKey] = true -- set in Default only: the other profiles are moved again
            local third = s.Migrations.Run(sv, Context("107.1"))
            local default, oldProfiles = sv.Settings.Options.Profiles.Default, OldFile().Options.profiles
            -- the two values in the second profile, which failed there too where it holds them
            local inSecond = {}
            for _, path in ipairs({ kept, moved }) do
                local oldValue = Walk(oldProfiles.Second, Split(path))
                local _, key = check.Home(Split(path))
                inSecond[#inSecond + 1] = oldValue == nil and "-" or (sv.Settings.Options.Profiles.Second[key] == oldValue and "moved" or "lost")
            end
            return ("first=%s version=%d failing=%d old=%s in-use=%s second=%s third=%s moved=%s kept=%s second-profile=%s version=%s cleared=%s failed-record=%s"):format(
                first, version, failing, oldKept, inUse, second, third,
                default[movedKey] == Walk(oldProfiles.Default, Split(moved)) and "yes" or "no",
                default[keptKey] == "player" and "yes" or "no", table.concat(inSecond, "/"), tostring(sv.Settings.Version),
                (sv.Options == nil and sv.Filters == nil and sv.SearchOptions == nil) and "yes" or "no",
                sv.Settings.MigrationFailed == nil and "gone" or "kept")
        end,
        ["retry-keeps-live-changes"] = function()
            local s = Runner(true)
            local check = s.Check
            local dropped = { ["options:Minimap.minimapPos"] = true, ["options:AchievementPoints.Tooltip.Sort.Priority.1"] = true, ["filters:EarnedBy"] = true }
            local realMove = check.Move
            check.Move = function(new, record, value, old)
                if record.Path and dropped[record.Section .. ":" .. check.Join(record.Path)] then return end
                return realMove(new, record, value, old)
            end
            local sv = OldFile()
            sv.Options.profiles.Default.Minimap = { minimapPos = 100 }
            sv.Filters.profiles.Default.EarnedBy = "CharacterOnly"
            local first = s.Migrations.Run(sv, Context())
            -- a session on the store as placed: the player's changes inside the live tables, then the logout save
            local session = storeHelper.New(root, { Saved = sv.Settings, Declarations = {
                ["minimap.icon"] = { Kind = "object", Default = { hide = true } },
                ["tooltips.points.sortPriority"] = { Kind = "object", Default = { 1, 2, 3, 4, 5 } },
                ["filters"] = { Kind = "object", System = "filters", Default = {} },
            } })
            session.Settings.GetObject("minimap.icon").minimapPos = 222
            local priority = session.Settings.GetObject("tooltips.points.sortPriority")
            priority[1], priority[2] = 2, 1
            session.Settings.GetObject("filters").EarnedBy = "CharacterAccount"
            session.Logout()
            check.Move = realMove
            local third = s.Migrations.Run(sv, Context("107.1"))
            local options, filters = sv.Settings.Options.Profiles.Default, sv.Settings.Filters.Profiles.Default
            local list = { 1, 2, 3, 4, 5 }
            for i, v in next, options["tooltips.points.sortPriority"] or {} do list[i] = v end
            return ("first=%s third=%s minimap=%s earned-by=%s priority=%s"):format(first, third,
                tostring((options["minimap.icon"] or {}).minimapPos), tostring((filters.filters or {}).EarnedBy), table.concat(list, ","))
        end,
        ["migrate-errors"] = function()
            local s = Runner(true)
            local calls, realMove = 0, s.Check.Move
            s.Check.Move = function(...)
                calls = calls + 1
                if calls == 100 then error("planted") end
                return realMove(...)
            end
            local sv = OldFile()
            local result = s.Migrations.Run(sv, Context())
            local failed = sv.Settings and sv.Settings.MigrationFailed
            local s2 = Runner(true)
            s2.Check.Run = function() error("planted") end
            local sv2 = OldFile()
            local result2 = s2.Migrations.Run(sv2, Context())
            local failed2 = sv2.Settings.MigrationFailed
            return ("result=%s store=%s old=%s recorded=%s stack=%s check-error=%s/%s/%s/%s"):format(result,
                (sv.Settings and sv.Settings.Options) and "placed" or "none",
                (sv.Options and sv.Filters and sv.SearchOptions) and "kept" or "cleared",
                (failed and failed.Error) and "yes" or "no",
                (failed and tostring(failed.Error):find("stack traceback:", 1, true)) and "yes" or "no", result2, (failed2 and failed2.Paths == nil) and "all" or "some",
                (sv2.Options and sv2.Filters and sv2.SearchOptions) and "kept" or "cleared",
                sv2.Settings.Options and sv2.Settings.Options.Profiles.Default and "in-use" or "none")
        end,
        ["unread-blocks-clear"] = function()
            local s = Runner(true)
            local sv = OldFile()
            sv.Options.global = { Something = true } -- an AceDB section the migration does not read
            sv.SearchOptions.profiles.Other = { SearchIds = false } -- a search profile other than Default
            local result = s.Migrations.Run(sv, Context())
            local failed = sv.Settings.MigrationFailed
            local unread = {}
            for _, record in ipairs(failed and failed.Paths or {}) do
                if record.Section == "unread" then unread[#unread + 1] = record.Variable .. "." .. s.Check.Join(record.Path) end
            end
            table.sort(unread)
            return ("result=%s unread=%s old=%s version=%s"):format(result, table.concat(unread, ","),
                (sv.Options and sv.Filters and sv.SearchOptions) and "kept" or "cleared", tostring(sv.Settings.Version))
        end,
        ["dead-key"] = function()
            local s = Runner(true)
            local sv = OldFile()
            local default = sv.Options.profiles.Default
            default.Achievements = default.Achievements or {}
            default.Achievements.ShowDateCompletedTime = true
            local result = s.Migrations.Run(sv, Context())
            local logged = false
            for _, line in ipairs(s.Migrations.Log) do
                if line:find("no-row: Default.Achievements.ShowDateCompletedTime", 1, true) then logged = true end
            end
            local carried = Compact(sv.Settings):find("ShowDateCompletedTime") ~= nil
            return ("result=%s logged=%s carried=%s"):format(result, logged and "yes" or "no", carried and "yes" or "no")
        end,
        ["legion-assaults"] = function()
            local function Case(fixes)
                local s = Runner(true)
                local sv = { Options = { profiles = {
                    AllOff = { EventReminders = { WorldEvents = { [5175] = false, [5177] = false, [5178] = false, [5210] = false } } },
                    Azsuna = { EventReminders = { WorldEvents = { [5175] = false } } }, -- only Azsuna off: the others were on
                    Others = { EventReminders = { WorldEvents = { [5177] = false } } }, -- Azsuna on, Highmountain off
                    Active = { EventReminders = { WorldEvents = { [5175] = true, [5177] = true, [5178] = true, [5210] = false } } },
                    Untouched = {},
                }, profileKeys = {} }, SavedData = { Fixes = fixes } }
                local result = s.Migrations.Run(sv, Context())
                local parts = {}
                for _, name in ipairs({ "Active", "AllOff", "Azsuna", "Others", "Untouched" }) do
                    local world = sv.Settings.Options.Profiles[name]["eventReminders.worldEvents"] or {}
                    local left = 0
                    for _, id in ipairs({ 5177, 5178, 5210 }) do
                        if world[id] ~= nil then left = left + 1 end
                    end
                    parts[#parts + 1] = ("%s %s%s"):format(name, world[5175] == false and "off" or "on", left > 0 and (", " .. left .. " left") or "")
                end
                return table.concat(parts, "; ") .. " (" .. result .. ")"
            end
            return ("pre-104: %s / ran-before: %s"):format(Case(nil), Case({ MergeLegionAssaultToggles = true }))
        end,
        ["first-install"] = function()
            local s = Runner(true)
            local sv = {}
            local result = s.Migrations.Run(sv, Context())
            return ("result=%s settings=%s"):format(result, Compact(sv.Settings))
        end,
        ["saved-data-steps"] = function()
            local function Case(clear)
                local s = Runner(clear)
                local sv = {
                    SavedData = { AlertSystem = {}, CalendarEventsCache = {}, DebugTable = {}, Build = "11.0", Version = "100.0",
                        Fixes = { MergeLegionAssaultToggles = true }, Tabs = {},
                        CharacterList = { ["Player-1234-0ABCDEF"] = { Name = "Krowi" }, ["Player-5678-0FEDCBA"] = {} } },
                    Achievements = { Completed = { [1] = { EarnedBy = "x" }, [2] = { EarnedBy = "y" } }, NotCompleted = { [1] = {}, [3] = {} } },
                }
                local context = Context()
                context.IsAccountWide = function(id) return id == 1 end
                local result = s.Migrations.Run(sv, context)
                local list = sv.SavedData.CharacterList
                local names = ("%s/%s %s/%s"):format(tostring(list["Player-1234-0ABCDEF"].Name), tostring(list["Player-1234-0ABCDEF"].Realm),
                    tostring(list["Player-5678-0FEDCBA"].Name), tostring(list["Player-5678-0FEDCBA"].Realm))
                local a = sv.Achievements
                local achievements = ("earned-by=%s/%s not-completed=%s"):format(tostring(a.Completed[1].EarnedBy),
                    tostring(a.Completed[2].EarnedBy), Keys(a.NotCompleted))
                return ("%s names=%s %s saved-data=%s"):format(result, names, achievements, Keys(sv.SavedData))
            end
            return Case(true) .. " / clearing off: " .. Case(false)
        end,
        ["drop-data-manager-window"] = function()
            local function Held(t)
                local held = 0
                for _, key in ipairs(dataManagerWindowKeys) do
                    if type(t) == "table" and t[key] ~= nil then held = held + 1 end
                end
                return held
            end
            local function Logged(s)
                for _, line in ipairs(s.Migrations.Log) do
                    if line:find("^migration 2") then return "yes" end
                end
                return "no"
            end
            local s = Runner(true)
            local sv = {
                Settings = { Version = 1, Account = { ["dataManager.mouseWheelPanScalar"] = 5 },
                    Options = { ProfileOf = {}, Profiles = {
                        Default = { ["window.rememberPosition.dataManager"] = true, ["dataManager.mouseWheelPanScalar"] = 10,
                            ["window.rememberPosition.calendar"] = true },
                        Second = { ["dataManager.mouseWheelPanScalar"] = 3 } } },
                    Filters = { ProfileOf = {}, Profiles = {} } },
                SavedData = { RememberLastPosition = { DataManager = { X = 1, Y = 2 }, Calendar = { X = 3, Y = 4 } } },
            }
            local result = s.Migrations.Run(sv, Context())
            local profiles = sv.Settings.Options.Profiles
            local store = ("%s version=%s held=%d/%d/%d calendar=%s positions=%s logged=%s"):format(result,
                tostring(sv.Settings.Version), Held(profiles.Default), Held(profiles.Second), Held(sv.Settings.Account),
                tostring(profiles.Default["window.rememberPosition.calendar"]), Keys(sv.SavedData.RememberLastPosition), Logged(s))
            local before = Compact(sv)
            local again = s.Migrations.Run(sv, Context())
            local twice = ("%s unchanged=%s"):format(again, Compact(sv) == before and "yes" or "no")
            local s2 = Runner(true)
            local old = OldFile()
            local result2 = s2.Migrations.Run(old, Context())
            local p = old.Settings.Options.Profiles
            local file = ("%s version=%s held=%d/%d"):format(result2, tostring(old.Settings.Version), Held(p.Default), Held(p.Second))
            return ("store: %s / again: %s / old file: %s"):format(store, twice, file)
        end,
        ["calendar-login-weekday"] = function()
            local function WeekDay(changes)
                return Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore(changes) } }).addon.Settings.Get("calendar.firstWeekDay")
            end
            return ("on=%s off=%s"):format(WeekDay({}), WeekDay({ ["calendar.enabled"] = false }))
        end,
        ["profile-switch-window"] = function()
            local ctx = Boot()
            local s = ctx.addon.Settings
            local rig = WindowRig(ctx)
            local keys = WindowKeys(ctx.addon)
            -- every profile is visited once before measuring, so what a first visit writes (the first weekday) is in place
            local function Visit(name, entry)
                s.SetProfile("options", name)
                if entry then s.Set(entry[1], entry[2]) end
            end
            Visit("Base")
            Visit("Base2")
            Visit("Scratch")
            -- what a profile action calls when nothing differs: the profile's own refreshes
            local baseline = {}
            baseline.switch = rig.Measure(function() s.SetProfile("options", "Base") end)
            baseline.copy = rig.Measure(function() s.CopyProfile("options", "Base2") end)
            baseline.reset = rig.Measure(function() s.ResetProfile("options") end)
            local function Applied(entry, counts, base)
                if entry[3] == "weekday" then
                    local drawn = rig.Drawn
                    return drawn ~= nil and drawn == s.Get(entry[1]) and drawn >= 1 and drawn <= 7
                end
                return (counts[entry[3]] or 0) > (base[entry[3]] or 0)
            end
            local applied = { switch = 0, copy = 0, reset = 0 }
            for i, entry in ipairs(keys) do
                local name = "Key" .. i
                Visit(name, entry) -- holds the other value
                s.SetProfile("options", "Base")
                if Applied(entry, rig.Measure(function() s.SetProfile("options", name) end), baseline.switch) then
                    applied.switch = applied.switch + 1
                end
                -- Copy From into Scratch, which first holds the defaults
                s.SetProfile("options", "Scratch")
                s.ResetProfile("options")
                if Applied(entry, rig.Measure(function() s.CopyProfile("options", name) end), baseline.copy) then
                    applied.copy = applied.copy + 1
                end
                -- Reset Profile on Scratch holding the other value: back to the default
                s.Set(entry[1], entry[2])
                if Applied(entry, rig.Measure(function() s.ResetProfile("options") end), baseline.reset) then
                    applied.reset = applied.reset + 1
                end
            end
            -- Remember Position turned off by a profile action leaves the window where it is (Krowi, 2026-12-06): only
            -- its row resets the account-wide place. Each action goes from both on to both off.
            local positionKeys = { "window.rememberPosition.achievementWindow", "window.rememberPosition.calendar" }
            local function BothOn()
                for _, key in ipairs(positionKeys) do s.Set(key, true) end
            end
            local resets = 0
            local function CountResets(fn)
                local counts = rig.Measure(fn)
                resets = resets + (counts["reset-window"] or 0) + (counts["reset-calendar"] or 0)
            end
            s.SetProfile("options", "PositionOn")
            BothOn()
            CountResets(function() s.SetProfile("options", "Base") end)
            s.SetProfile("options", "Scratch")
            BothOn()
            CountResets(function() s.CopyProfile("options", "Base") end)
            BothOn()
            CountResets(function() s.ResetProfile("options") end)
            return ("switch=%d/%d copy=%d/%d reset=%d/%d position-resets=%d"):format(applied.switch, #keys, applied.copy, #keys,
                applied.reset, #keys, resets)
        end,
        ["profile-switch-same"] = function()
            local ctx = Boot()
            local s = ctx.addon.Settings
            local rig = WindowRig(ctx)
            local keys = WindowKeys(ctx.addon)
            s.SetProfile("options", "Base")
            s.SetProfile("options", "Base2")
            local baseline = rig.Measure(function() s.SetProfile("options", "Base") end)
            for _, name in ipairs({ "AllA", "AllB" }) do
                s.SetProfile("options", name)
                for _, entry in ipairs(keys) do s.Set(entry[1], entry[2]) end
            end
            local counts = rig.Measure(function() s.SetProfile("options", "AllA") end)
            local extra = 0
            for work, n in next, counts do extra = extra + math.max(0, n - (baseline[work] or 0)) end
            return ("extra=%d"):format(extra)
        end,
        ["profile-switch-before-load"] = function()
            local ctx = Boot()
            local s = ctx.addon.Settings
            local rig = WindowRig(ctx)
            local keys = WindowKeys(ctx.addon)
            local errors, first = 0, nil
            local function Try(fn)
                local ok, err = pcall(fn)
                if not ok then
                    errors = errors + 1
                    first = first or tostring(err)
                end
            end
            -- each setting alone, from a switch right after a /reload: the window not loaded yet
            for i, entry in ipairs(keys) do
                local name = "Key" .. i
                rig.Load() -- the setup runs with the window there, so only the actions below can load it
                s.SetProfile("options", name)
                s.Set(entry[1], entry[2])
                s.SetProfile("options", "Default")
                for _, action in ipairs({
                    function() s.SetProfile("options", name) end,
                    function() s.SetProfile("options", "Default") end,
                    function() s.SetProfile("options", "Scratch"); s.CopyProfile("options", name) end,
                    function() s.ResetProfile("options") end,
                }) do
                    rig.Unload()
                    Try(action)
                end
                s.SetProfile("options", "Default")
            end
            -- a new profile's first weekday, which a login sets from the game's (Features/AchievementCalendar/Button.lua FixFirstWeekDay): with
            -- Blizzard_Calendar not loaded, then loaded; a profile action never loads it
            rig.Unload()
            rig.CalendarLoaded = false
            s.SetProfile("options", "NewProfile")
            local unloaded = s.Get("calendar.firstWeekDay")
            rig.CalendarLoaded = true
            s.SetProfile("options", "NewProfile2")
            local weekday = ("%s/%s"):format(tostring(unloaded), tostring(s.Get("calendar.firstWeekDay")))
            return ("errors=%d loads=%d weekday=%s calendar-loads=%d%s"):format(errors, rig.Loads, weekday, rig.CalendarLoads,
                first and (" first=" .. first) or "")
        end,
        ["drop-filter-flags"] = function()
            -- how many Refresh and Ignore flags a filter profile still holds
            local function Left(f)
                local left = 0
                if type(f) ~= "table" then return left end
                if f.Ignore ~= nil then left = left + 1 end
                if f.Refresh ~= nil then left = left + 1 end
                for _, name in ipairs({ "CurrentZone", "SelectedZone", "TrackingAchievements" }) do
                    if type(f[name]) == "table" and f[name].Refresh ~= nil then left = left + 1 end
                end
                for _, tab in next, f.Tabs or {} do
                    if tab.Refresh ~= nil then left = left + 1 end
                end
                return left
            end
            local function Logged(s)
                for _, line in ipairs(s.Migrations.Log) do
                    if line:find("^migration 3") then return "yes" end
                end
                return "no"
            end
            local function Store(profiles)
                return { Version = 2, Account = {}, Options = { ProfileOf = {}, Profiles = {} },
                    Filters = { ProfileOf = {}, Profiles = profiles } }
            end
            local s = Runner(true)
            local sv = { Settings = Store({
                Default = { filters = { EarnedBy = "CharacterOnly", Ignore = true, Refresh = true,
                    Faction = { Horde = true }, CurrentZone = { Refresh = true }, TrackingAchievements = { Refresh = true },
                    Tabs = { Achievements = { Refresh = true, CollapseSeries = false }, Events = { Refresh = true } } } },
                Second = { filters = { Ignore = false, Tabs = { PvP = { Refresh = true } } } } }) }
            local result = s.Migrations.Run(sv, Context())
            local profiles = sv.Settings.Filters.Profiles
            local store = ("%s version=%s left=%d kept=%s logged=%s"):format(result, tostring(sv.Settings.Version),
                Left(profiles.Default.filters) + Left(profiles.Second.filters), Keys(profiles.Default.filters), Logged(s))
            local before = Compact(sv)
            local again = s.Migrations.Run(sv, Context())
            local twice = ("%s unchanged=%s"):format(again, Compact(sv) == before and "yes" or "no")
            local s2 = Runner(true)
            local bare = { Settings = Store({ Default = {}, Other = { filters = "not a table" } }) }
            local result2 = s2.Migrations.Run(bare, Context())
            return ("store: %s / again: %s / no filters: %s version=%s"):format(store, twice, result2, tostring(bare.Settings.Version))
        end,
        ["migrate-step-errors"] = function()
            local s = Runner(true)
            local broken = setmetatable({}, { __index = function() error("planted") end })
            local sv = { Settings = { Version = 1, Account = broken, Options = { ProfileOf = {}, Profiles = { Default = {} } },
                Filters = { ProfileOf = {}, Profiles = { Default = { filters = { Refresh = true } } } } } }
            local first = s.Migrations.Run(sv, Context())
            local function Record()
                local failed = sv.Settings.MigrationFailed
                if type(failed) ~= "table" then return "none" end
                local err = tostring(failed.Error)
                return ("step=%s planted=%s stack=%s touched=%s"):format(tostring(failed.Step), err:find("planted", 1, true) and "yes" or "no",
                    err:find("stack traceback:", 1, true) and "yes" or "no", failed.Touched == nil and "no" or "yes")
            end
            local line = ("first=%s version=%s record=%s chat=%s step3=%s"):format(first, tostring(sv.Settings.Version), Record(),
                s.Migrations.Failed and "yes" or "no", sv.Settings.Filters.Profiles.Default.filters.Refresh == nil and "ran" or "not-run")
            sv.Settings.Account = {}
            local again = s.Migrations.Run(sv, Context())
            return ("%s / again: %s version=%s record=%s"):format(line, again, tostring(sv.Settings.Version), Record())
        end,
        ["migrate-added-step"] = function()
            local s = Runner(true)
            if type(s.Migrations.Steps) ~= "table" then return "no list" end
            local ran = 0
            s.Migrations.Steps[#s.Migrations.Steps + 1] = { Name = "test step", Run = function() ran = ran + 1; return 0 end }
            local sv = { Settings = { Version = 3, Account = {}, Options = { ProfileOf = {}, Profiles = {} }, Filters = { ProfileOf = {}, Profiles = {} } } }
            local result = s.Migrations.Run(sv, Context())
            local version = sv.Settings.Version
            local again = s.Migrations.Run(sv, Context())
            return ("result=%s version=%s ran=%d again=%s ran=%d"):format(result, tostring(version), ran, again, ran)
        end,
    }
    local results = {}
    for _, scenario in ipairs(settingsScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
        local target = (not isRetail and scenario.TargetClassic) or scenario.Target
        local status = got == recorded and "PASS" or "FAIL"
        local targetMet = got == target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("settings/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, recorded, got, target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The settings store on its own (Settings/Store.lua through settings-store.lua; docs/work/2026-11-25-settings-store,
-- requirements 4, 6-8 and 10), headless only: declarations, the three kinds, the two profile systems, the account
-- scope, change events, WithDefaults and the logout save, each scenario on a fresh store. The same for both clients.
local storeScenarios = {
    -- before Load: Get gives the default and a write is an error; an undeclared key or the wrong kind is an error
    {Name = "store-before-load", Recorded = "get=true loaded=false set=error undeclared=error kind=error",
        Target = "get=true loaded=false set=error undeclared=error kind=error"},
    -- only what differs from a default is saved, false included; the holed sort list comes back whole and is saved
    -- holed again; an object's fields its default lacks (a disabled plugin's tab) survive the logout save
    {Name = "store-sparse-save",
        Recorded = 'saved-false=false bool=false/removed num=absent/7 list=3,2,4,5,1 options={["o.sort"]={Priority={[1]=3,[3]=4,[4]=5,[5]=1}},["v.num"]=7} filters={["f.filters"]={Tabs={A={X=false},Plugin={Z=true}}}}',
        Target = 'saved-false=false bool=false/removed num=absent/7 list=3,2,4,5,1 options={["o.sort"]={Priority={[1]=3,[3]=4,[4]=5,[5]=1}},["v.num"]=7} filters={["f.filters"]={Tabs={A={X=false},Plugin={Z=true}}}}'},
    -- maps: an entry with no default and nothing saved reads nil; a saved entry nobody registered reads and survives;
    -- an entry set to its default leaves the file; Entries lists registered and saved; RemoveEntries drops an addon
    {Name = "store-maps",
        Recorded = "none=nil unregistered=false has=false/true set=false/removed entries=374=true,500=false tabs=KAF=true,Other=true/KAF=true tab=Ach=true removed={[\"m.events\"]={[500]=false}}",
        Target = "none=nil unregistered=false has=false/true set=false/removed entries=374=true,500=false tabs=KAF=true,Other=true/KAF=true tab=Ach=true removed={[\"m.events\"]={[500]=false}}"},
    -- the options profiles: switch, copy, delete, reset; change events for the values that differ, the profile event
    -- each time; the filter profile and the account values do not move; a deleted or reset profile's objects are not
    -- written back by the logout save
    {Name = "store-profiles",
        Recorded = 'x=3,2,3,1 events=4 changed=4 filter-events=0 filters=Default account=true copy-obj=9 reset-obj=1 profiles=Default,Second/Default other=Default delete-active=error delete-missing=error delete-silent=ok options={Default={}}',
        Target = 'x=3,2,3,1 events=4 changed=4 filter-events=0 filters=Default account=true copy-obj=9 reset-obj=1 profiles=Default,Second/Default other=Default delete-active=error delete-missing=error delete-silent=ok options={Default={}}'},
    -- the profiles listed are those that exist and the current one: with Default deleted it is not offered (copy or
    -- delete would raise on it)
    {Name = "store-profile-list", Recorded = "Second", Target = "Second"},
    -- WithDefaults: reads give defaults and fn's own writes, objects are copies of the default, no event, the real
    -- settings untouched after, also when fn errors; whether a setting was read
    {Name = "store-with-defaults", Recorded = "read=true inner=1/9/true/7 after=5/2/false events=0 default=1 error=boom/5 noread=false",
        Target = "read=true inner=1/9/true/7 after=5/2/false events=0 default=1 error=boom/5 noread=false"},
    -- a value's default set at run time (the micro button's tab, a position in the saved tab list; docs/work/2026-12-09-
    -- tabs-every-profile): a saved value stays, a profile without one reads the new default, a value equal to the new
    -- default is not saved and one equal to the old default is
    {Name = "store-set-default", Recorded = 'default=3 second=4 equal=absent old=1 declared=4 saved={Default={["o.x"]=3},Second={["o.x"]=1}}',
        Target = 'default=3 second=4 equal=absent old=1 declared=4 saved={Default={["o.x"]=3},Second={["o.x"]=1}}'},
    -- the logout save is a PLAYER_LOGOUT handler on a frame of its own, made at Load
    {Name = "store-logout", Recorded = "frames=0/1 registered=yes saved={[\"o.obj\"]={N=4}}", Target = "frames=0/1 registered=yes saved={[\"o.obj\"]={N=4}}"},
    -- while a failed migration waits for its retry, every key the player sets is recorded (requirement 15), never
    -- inside WithDefaults
    {Name = "store-touched", Recorded = "touched=account:a.debug=true,options:Default:m.events=true,options:Default:o.x=true,options:Second:*=true,profileOf:options:Tester - Realm=true",
        Target = "touched=account:a.debug=true,options:Default:m.events=true,options:Default:o.x=true,options:Second:*=true,profileOf:options:Tester - Realm=true"},
}

-- One owner per saved variable (docs/work/2026-12-07-saved-data-owners), headless only: each scenario boots the whole
-- addon (options-env.lua) on all eight saved variables shaped like the census of 2026-12-07 (14 files on Krowi's PC,
-- keys and counts only, no values). Recorded on the code before the owners.
local ownersScenarios = {
    -- booted and logout-saved: what the logout leaves in all eight; the owners changed no data in stages 1 and 2, stage 3
    -- converts it (the conversion suite holds the details)
    {Name = "owners-boot-same",
        Recorded = [==[KrowiAF_Achievements={Completed={[6]={EarnedBy={[1]=1767225600},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={[1]=true}},Version=2,Watched={[6]={AccountWide=true},[8]={[1]=true}}} KrowiAF_DebugTable={TaintDiagnostics={Sessions={}},Version=1,Where={[1]={Note="x",Step=1}},jsonString="{}"} KrowiAF_Filters={profileKeys={["Player - Realm"]="Default"},profiles={Default={}}} KrowiAF_MapVerifier={Comments={},Cursor=3,Expansions={},Links={},Maps={[1]=1},NameOverrides={},ParentOverrides={},RangeEnd=9,RangeStart=1,Version=1} KrowiAF_Options={profileKeys={["Player - Realm"]="Default"},profiles={Default={}}} KrowiAF_SavedData={AchievementPopouts={},CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}},DebugTable={[1]=1},EventObservations={[3]={}},ExcludedAchievements={[6]=true},FirstTimeSetUp={AchievementTabsSwitched=true},LastPopoutPosition={AchievementId=6,Point="CENTER",RelativePoint="CENTER",X=0,Y=0},Mystery=1,NextCharacterId=2,OptionsWindow={Seen={General="107.0"}},RememberLastPosition={Calendar={X=10,Y=-20}},TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1} KrowiAF_SearchOptions={profileKeys={["Player - Realm"]="Default"}} KrowiAF_Settings={Account={},Filters={ProfileOf={["Player - Realm"]="Default"},Profiles={Default={}}},Options={ProfileOf={["Player - Realm"]="Default"},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}]==],
        Target = [==[KrowiAF_Achievements={Completed={[6]={EarnedBy={[1]=1767225600},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={[1]=true}},Version=2,Watched={[6]={AccountWide=true},[8]={[1]=true}}} KrowiAF_DebugTable={TaintDiagnostics={Sessions={}},Version=1,Where={[1]={Note="x",Step=1}},jsonString="{}"} KrowiAF_Filters={profileKeys={["Player - Realm"]="Default"},profiles={Default={}}} KrowiAF_MapVerifier={Comments={},Cursor=3,Expansions={},Links={},Maps={[1]=1},NameOverrides={},ParentOverrides={},RangeEnd=9,RangeStart=1,Version=1} KrowiAF_Options={profileKeys={["Player - Realm"]="Default"},profiles={Default={}}} KrowiAF_SavedData={AchievementPopouts={},CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}},DebugTable={[1]=1},EventObservations={[3]={}},ExcludedAchievements={[6]=true},FirstTimeSetUp={AchievementTabsSwitched=true},LastPopoutPosition={AchievementId=6,Point="CENTER",RelativePoint="CENTER",X=0,Y=0},Mystery=1,NextCharacterId=2,OptionsWindow={Seen={General="107.0"}},RememberLastPosition={Calendar={X=10,Y=-20}},TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1} KrowiAF_SearchOptions={profileKeys={["Player - Realm"]="Default"}} KrowiAF_Settings={Account={},Filters={ProfileOf={["Player - Realm"]="Default"},Profiles={Default={}}},Options={ProfileOf={["Player - Realm"]="Default"},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}]==]},
    -- a first install (no saved variables at all) and a file without Watched (4 of the 14 census files): the defaults the
    -- load makes, and that KrowiAF_DebugTable and KrowiAF_MapVerifier are never made for a player
    {Name = "owners-boot-empty",
        Recorded = [==[KrowiAF_Achievements={Completed={},NotCompleted={},Version=2,Watched={}} KrowiAF_DebugTable=nil KrowiAF_Filters=nil KrowiAF_MapVerifier=nil KrowiAF_Options=nil KrowiAF_SavedData={AchievementPopouts={},CharacterList={},FirstTimeSetUp={AchievementTabsSwitched=true},NextCharacterId=1,TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1} KrowiAF_SearchOptions=nil KrowiAF_Settings={Account={},Filters={ProfileOf={},Profiles={Default={}}},Options={ProfileOf={},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}]==],
        Target = [==[KrowiAF_Achievements={Completed={},NotCompleted={},Version=2,Watched={}} KrowiAF_DebugTable=nil KrowiAF_Filters=nil KrowiAF_MapVerifier=nil KrowiAF_Options=nil KrowiAF_SavedData={AchievementPopouts={},CharacterList={},FirstTimeSetUp={AchievementTabsSwitched=true},NextCharacterId=1,TabKeys={[1]="Blizzard - Achievements",[2]="Blizzard - ACHIEVEMENTS_GUILD_TAB",[3]="Blizzard - STATISTICS",[4]="Krowi's |cFF1D92C2Achievement Filter|r - Achievements",[5]="Krowi's |cFF1D92C2Achievement Filter|r - Expansions",[6]="Krowi's |cFF1D92C2Achievement Filter|r - Events",[7]="Krowi's |cFF1D92C2Achievement Filter|r - PLAYER_V_PLAYER",[8]="Krowi's |cFF1D92C2Achievement Filter|r - Specials"},Tabs={[1]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLEACHIEVEMENT",Name="Achievements"},[2]={AddonName="Blizzard_AchievementUI",BindingName="KrowiAF_OPEN_TAB_Guild",Name="Guild"},[3]={AddonName="Blizzard_AchievementUI",BindingName="TOGGLESTATISTICS",Name="Statistics"},[4]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Achievements",Name="Achievements"},[5]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Expansions",Name="Expansions"},[6]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Events",Name="Events"},[7]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_PvP",Name="PvP"},[8]={AddonName="Krowi_AchievementFilter",BindingName="KrowiAF_OPEN_TAB_Specials",Name="Specials"}},Version=1} KrowiAF_SearchOptions=nil KrowiAF_Settings={Account={},Filters={ProfileOf={},Profiles={Default={}}},Options={ProfileOf={},Profiles={Default={["calendar.firstWeekDay"]=1}}},Version=5}]==]},
    {Name = "owners-boot-no-watched",
        Recorded = [==[KrowiAF_Achievements={Completed={[6]={EarnedBy={},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={}},Version=2,Watched={}} CharacterList={}]==],
        Target = [==[KrowiAF_Achievements={Completed={[6]={EarnedBy={},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={}},Version=2,Watched={}} CharacterList={}]==]},
    -- per owner, the keys it declares, Event reminders and the Pop Out switched off (a feature declares its keys while
    -- its files load, so a switched-off feature's data is still known); Legacy names the three old variables. Stage 3:
    -- LastCompleted, the four reminder lists and the two Pop Out logs no longer saved, the registry's counter declared
    {Name = "owners-declared", Recorded = "Achievements=Completed,NotCompleted,Watched DebugTable=Pictures,PicturesRestore,PicturesRestoreProfile,TaintDiagnostics,TestRequest,Tests,Where Legacy=KrowiAF_Filters,KrowiAF_Options,KrowiAF_SearchOptions MapVerifier=Comments,Cursor,Expansions,Links,Maps,NameOverrides,ParentOverrides,RangeEnd,RangeStart SavedData=AchievementPopouts,CharacterList,EventObservations,ExcludedAchievements,FirstTimeSetUp,LastPopoutPosition,NextCharacterId,OptionsWindow,RememberLastPosition,TabKeys,Tabs",
        Target = "Achievements=Completed,NotCompleted,Watched DebugTable=Pictures,PicturesRestore,PicturesRestoreProfile,TaintDiagnostics,TestRequest,Tests,Where Legacy=KrowiAF_Filters,KrowiAF_Options,KrowiAF_SearchOptions MapVerifier=Comments,Cursor,Expansions,Links,Maps,NameOverrides,ParentOverrides,RangeEnd,RangeStart SavedData=AchievementPopouts,CharacterList,EventObservations,ExcludedAchievements,FirstTimeSetUp,LastPopoutPosition,NextCharacterId,OptionsWindow,RememberLastPosition,TabKeys,Tabs"},
    -- the debug report's lines on the census file: keys nothing declares and retired keys still saved, per owner; the
    -- logout leaves them all in place (deleting is a numbered migration's job)
    {Name = "owners-log", Recorded = "DebugTable=[debug table: retired keys still saved: jsonString] SavedData=[saved data: keys nothing declares: Mystery | saved data: retired keys still saved: DebugTable] kept=yes",
        Target = "DebugTable=[debug table: retired keys still saved: jsonString] SavedData=[saved data: keys nothing declares: Mystery | saved data: retired keys still saved: DebugTable] kept=yes"},
    -- the format check per owner (Done when 8): KrowiAF_Achievements without a version is format 1, which waits for the
    -- conversion (a stand-in, stage 3), the owner's own is accepted, a newer
    -- KAF's file detaches the owner, leaves the table as it is and logs it; a number in KrowiAF_SavedData.Version
    -- before migration 1 ran is the old integrity manager's mark, not a format version
    {Name = "owners-format", Recorded = "absent=detached equal=live higher=4/4 runner-version=live/live/live", Target = "absent=detached equal=live higher=4/4 runner-version=live/live/live"},
    -- the test write log (Done when 2): a change made through an owner write is covered; a direct write into a key only
    -- its owner writes and a write into a record the owner handed out for reading are each named (a key another file
    -- owns, such as Tabs, is that file's to write, and the lint's to guard)
    {Name = "write-log-foreign", Recorded = "owner=covered planted=KrowiAF_Achievements.Watched[6],KrowiAF_SavedData.CharacterList[\"Player-1-0000000A\"].Name",
        Target = "owner=covered planted=KrowiAF_Achievements.Watched[6],KrowiAF_SavedData.CharacterList[\"Player-1-0000000A\"].Name"},
}

-- All eight saved variables shaped like the census: KrowiAF_SavedData as CensusSavedData, KrowiAF_Achievements with an
-- earned-by, an account-wide record, progress and a watch, KrowiAF_DebugTable with keys today's code writes and a
-- spike's leftover, KrowiAF_MapVerifier's nine keys, the settings store current and the three old AceDB tables
local function CensusAll()
    local earned = 1767225600
    local main, alt = "Player-1-0000000A", "Player-1-0000000B"
    return {
        KrowiAF_Settings = CurrentStore(),
        KrowiAF_SavedData = CensusSavedData(),
        KrowiAF_Achievements = {
            Completed = { [6] = { FirstCompletedOn = earned, EarnedBy = { [main] = earned } }, [7] = { IsAccountWide = true, FirstCompletedOn = earned } },
            NotCompleted = { [8] = { [main] = {}, [alt] = { 3, 1 } } },
            LastCompleted = { [main] = { 6 } },
            Watched = { [6] = { AccountWide = true }, [8] = { [main] = true } },
        },
        KrowiAF_DebugTable = { Where = { { Note = "x", Step = 1 } }, TaintDiagnostics = { Sessions = {} }, jsonString = "{}" },
        KrowiAF_MapVerifier = { Cursor = 3, RangeStart = 1, RangeEnd = 9, Maps = { [1] = 1 }, NameOverrides = {}, ParentOverrides = {},
            Links = {}, Expansions = {}, Comments = {} },
        KrowiAF_Options = { profileKeys = { ["Player - Realm"] = "Default" }, profiles = { Default = {} } },
        KrowiAF_Filters = { profileKeys = { ["Player - Realm"] = "Default" }, profiles = { Default = {} } },
        KrowiAF_SearchOptions = { profileKeys = { ["Player - Realm"] = "Default" } },
    }
end

local savedVariableNames = { "KrowiAF_Achievements", "KrowiAF_DebugTable", "KrowiAF_Filters", "KrowiAF_MapVerifier",
    "KrowiAF_Options", "KrowiAF_SavedData", "KrowiAF_SearchOptions", "KrowiAF_Settings" }

suites.owners = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local function Boot(opts)
        local ctx = optionsEnv.New(root, c.client, opts)
        assert(#ctx.Errors == 0, "load error: " .. tostring(ctx.Errors[1]))
        return ctx
    end
    -- the owners (addon.SavedVariables.<name>, each a table with Declared), sorted by name; nil before they exist
    local function Owners(ctx)
        local namespace = ctx.addon.SavedVariables
        if type(namespace) ~= "table" then return nil end
        local names = {}
        for name, owner in pairs(namespace) do
            if type(owner) == "table" and type(owner.Declared) == "function" then names[#names + 1] = name end
        end
        table.sort(names)
        return namespace, names
    end
    local function Sorted(iterator, state, init)
        local keys = {}
        for key in iterator, state, init do keys[#keys + 1] = tostring(key) end
        table.sort(keys)
        return table.concat(keys, ",")
    end

    -- every saved variable after a boot on saved and its logout (the Pop Out's dated log lines as their count)
    local function BootAndSave(saved)
        local ctx = Boot({ SavedVariables = saved })
        ctx.Logout()
        local parts = {}
        for _, name in ipairs(savedVariableNames) do
            local after = rawget(ctx.env, name)
            if name == "KrowiAF_SavedData" and type(after) == "table" and type(after.PopoutLifecycleLog) == "table" then
                local copy = {} -- a copy, so the write check sees the saved table as the addon left it
                for key, value in pairs(after) do copy[key] = value end
                copy.PopoutLifecycleLog = #after.PopoutLifecycleLog
                after = copy
            end
            parts[#parts + 1] = name .. "=" .. (after == nil and "nil" or Compact(after))
        end
        return table.concat(parts, " ")
    end

    local reads = {
        ["owners-boot-same"] = function() return BootAndSave(CensusAll()) end,
        ["owners-boot-empty"] = function() return BootAndSave({}) end,
        ["owners-boot-no-watched"] = function()
            local saved = CensusAll()
            saved.KrowiAF_Achievements.Watched = nil
            saved.KrowiAF_SavedData.CharacterList = nil
            local out = BootAndSave(saved)
            return out:match("KrowiAF_Achievements=%b{}") .. " CharacterList=" .. (out:find("CharacterList={}", 1, true) and "{}" or "other")
        end,
        ["owners-declared"] = function()
            local ctx = Boot({ SavedVariables = { KrowiAF_Settings = CurrentStore({ ["eventReminders.enabled"] = false, ["popOut.enabled"] = false }) } })
            local owners, names = Owners(ctx)
            if not owners then return "no owners" end
            local parts = {}
            for _, name in ipairs(names) do parts[#parts + 1] = name .. "=" .. Sorted(owners[name].Declared()) end
            return table.concat(parts, " ")
        end,
        ["owners-log"] = function()
            local ctx = Boot({ SavedVariables = CensusAll() })
            ctx.Logout()
            local owners, names = Owners(ctx)
            if not owners then return "no owners" end
            local parts = {}
            for _, name in ipairs(names) do
                if #owners[name].Log > 0 then parts[#parts + 1] = name .. "=[" .. table.concat(owners[name].Log, " | ") .. "]" end
            end
            local debugTable, savedData = rawget(ctx.env, "KrowiAF_DebugTable"), rawget(ctx.env, "KrowiAF_SavedData")
            local kept = debugTable.jsonString ~= nil and savedData.Mystery ~= nil -- Characters: migration 4 deletes it
            parts[#parts + 1] = "kept=" .. (kept and "yes" or "no")
            return table.concat(parts, " ")
        end,
        ["owners-format"] = function()
            local ctx = Boot({ SavedVariables = CensusAll() })
            ctx.CheckWrites() -- this scenario detaches the owners on purpose: no write check on this boot
            local owners = Owners(ctx)
            if not owners then return "no owners" end
            -- the owner's outcome on a table of its own: detached, the table as it was, the newer-version line written
            local function Try(name, version, settingsVersion)
                local owner = owners[name]
                local t = { Version = version, Tabs = {}, Completed = {}, Cursor = 1 }
                local before, logged = Compact(t), #owner.Log
                owner.Load(t, settingsVersion or 3)
                local newer = false
                for i = logged + 1, #owner.Log do
                    if owner.Log[i]:find("newer", 1, true) then newer = true end
                end
                return owner.Detached and true or false, Compact(t) == before, newer
            end
            local function State(detached) return detached and "detached" or "live" end
            local absent = State(Try("Achievements", nil))
            local equal = State(Try("Achievements", owners.Achievements.FormatVersion))
            local higher = 0
            for _, name in ipairs({ "SavedData", "Achievements", "DebugTable", "MapVerifier" }) do
                local detached, untouched, logged = Try(name, owners[name].FormatVersion + 1)
                if detached and untouched and logged then higher = higher + 1 end
            end
            -- the old integrity manager's mark, a string in 11 of the 14 census files, before and after migration 1
            local runner = State(Try("SavedData", "107.0", 0)) .. "/" .. State(Try("SavedData", 2, 0)) .. "/" .. State(Try("SavedData", "107.0", 3))
            return ("absent=%s equal=%s higher=%d/4 runner-version=%s"):format(absent, equal, higher, runner)
        end,
        ["write-log-foreign"] = function()
            local ctx = Boot({ SavedVariables = CensusAll() })
            ctx.CheckWrites() -- the boot's own check ends here: the scenario runs a check of its own
            local owners = Owners(ctx)
            local chunk = loadfile(root .. "/Tests/SavedWrites.lua")
            if not owners or not chunk then return "no log" end
            setfenv(chunk, ctx.env)
            chunk("Krowi_AchievementFilter", ctx.addon)
            local savedWrites = ctx.addon.SavedWrites
            local session = savedWrites.Start()
            owners.SavedData.AddPoints("Player-1-0000000A", 5)
            local owner = savedWrites.Check(session, { Strict = true })
            session = savedWrites.Start()
            rawget(ctx.env, "KrowiAF_Achievements").Watched[6] = nil
            owners.SavedData.Get("CharacterList")["Player-1-0000000A"].Name = "Planted"
            local planted = savedWrites.Check(session, { Strict = true })
            return ("owner=%s planted=%s"):format(#owner.Unlogged == 0 and "covered" or table.concat(owner.Unlogged, ","),
                table.concat(planted.Unlogged, ","))
        end,
    }
    local results = {}
    for _, scenario in ipairs(ownersScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("owners/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The saved-file conversion (docs/work/2026-12-07-saved-data-owners, stage 3; Settings/Conversion.lua, migration 4):
-- headless only. Whole-addon boots on census-shaped files (the logout's result), forced failures at each step of the
-- conversion, the conversion's own round trip on synthetic and generated broken files, the character registry and the
-- Data Manager's exchange format on the new shape, the format versions and /kafwhere clear.
local conversionScenarios = {
    -- the census file booted and saved: KrowiAF_Achievements by character id, LastCompleted gone, the registry, the
    -- versions stamped, the dropped keys gone; Player-1-0000000B is in NotCompleted only (an orphan), so it goes
    {Name = "convert-census",
        Recorded = [==[Achievements={Completed={[6]={EarnedBy={[1]=1767225600},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={[1]=true}},Version=2,Watched={[6]={AccountWide=true},[8]={[1]=true}}} CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}} next=2 versions=1/2/1/1 settings=5 dropped= standins=none line=no]==],
        Target = [==[Achievements={Completed={[6]={EarnedBy={[1]=1767225600},FirstCompletedOn=1767225600},[7]={FirstCompletedOn=1767225600,IsAccountWide=true}},NotCompleted={[8]={[1]=true}},Version=2,Watched={[6]={AccountWide=true},[8]={[1]=true}}} CharacterList={["Player-1-0000000A"]={Class="MAGE",Faction=1,Id=1,Name="Alt",Points=120,Realm="Realm"}} next=2 versions=1/2/1/1 settings=5 dropped= standins=none line=no]==]},
    -- a first install: both made at the current version, no stand-ins, no line
    {Name = "convert-first-install", Recorded = "versions=1/2/nil/nil settings=5 standins=none line=no",
        Target = "versions=1/2/nil/nil settings=5 standins=none line=no"},
    -- a file whose migration 1 failed under this version and waits for the next update: migration 4 never runs; the
    -- cross-character data stands in (nothing read from or written to the old shape), only the settings line
    {Name = "convert-migration1-waiting", Recorded = "unchanged=yes settings=nil standins=Achievements,SavedData.CharacterList line=no settingsLine=yes",
        Target = "unchanged=yes settings=nil standins=Achievements,SavedData.CharacterList line=no settingsLine=yes"},
    -- a forced failure at each step: the converted keys unchanged byte for byte after the logout, the line, the stand-ins,
    -- the logged-in character's records written and read on the stand-ins, the failure recorded for the retry
    {Name = "convert-fails-at-build", Recorded = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4",
        Target = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4"},
    {Name = "convert-fails-at-compare", Recorded = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4",
        Target = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4"},
    {Name = "convert-fails-at-place", Recorded = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4",
        Target = "unchanged=yes settings=3 standins=Achievements,SavedData.CharacterList line=yes player=ok failed=4"},
    -- the failure, then a load with the fault gone converts and clears the failure record
    {Name = "convert-retries", Recorded = "first=3/yes second=5/no failed=nil", Target = "first=3/yes second=5/no failed=nil"},
    -- a converted file whose settings store is gone (the runner runs every migration again): nothing converted twice,
    -- no failure, the records as they were
    {Name = "convert-twice", Recorded = "settings=5 line=no unchanged=yes", Target = "settings=5 line=no unchanged=yes"},
    -- the stand-in Watch List while the conversion fails (Open questions 10): the account-wide watches and the logged-in
    -- character's, read from the old shape; nothing of them saved
    {Name = "convert-failed-watchlist", Recorded = "watched=6:AccountWide,9:player unchanged=yes", Target = "watched=6:AccountWide,9:player unchanged=yes"},
    -- the conversion's own round trip: converted, converted back and compared entry by entry, empty and absent kept apart
    {Name = "convert-roundtrip-synthetic", Recorded = "classic=ok empty=ok many=ok characters=120 orphans=ok dropped=3 missing-keys=ok pre-migration-1=ok strings=ok skipped=6",
        Target = "classic=ok empty=ok many=ok characters=120 orphans=ok dropped=3 missing-keys=ok pre-migration-1=ok strings=ok skipped=6"},
    -- generated broken data: never raises, every planted entry reported as skipped, the rest equal
    {Name = "convert-roundtrip-broken", Recorded = "variants=200 raised=0 unreported=0 differ=0", Target = "variants=200 raised=0 unreported=0 differ=0"},
    -- the registry: a new character gets the next id; a deleted one leaves no entry and moves no other id; an import of
    -- a known character keeps its id, of a new one takes the next
    {Name = "registry-add", Recorded = "id=3 next=4 others=1,2", Target = "id=3 next=4 others=1,2"},
    {Name = "registry-delete", Recorded = "others=2 left=0", Target = "others=2 left=0"},
    {Name = "registry-import-known", Recorded = "id=2->2 next=3", Target = "id=2->2 next=3"},
    {Name = "registry-import-new", Recorded = "id=3 next=4", Target = "id=3 next=4"},
    -- the Data Manager's exchange format (Done when 11): an export as main writes it imports and exports again equal,
    -- decoded, the lists sorted by id; the record goes out without its Id
    {Name = "export-unchanged", Recorded = "equal=yes id=no", Target = "equal=yes id=no"},
    -- the format version per owner (Done when 8): stamped by the conversion; an owner whose own version is below the one
    -- it reads stands in (SavedData only for the converted keys), a newer one detaches
    {Name = "format-versions", Recorded = "stamped=1/2/1/1 unconverted=CharacterList/Achievements newer=detached/detached",
        Target = "stamped=1/2/1/1 unconverted=CharacterList/Achievements newer=detached/detached"},
    -- /kafwhere clear empties Where in debug mode only
    {Name = "kafwhere-clear", Recorded = "off=1 on=0", Target = "off=1 on=0"},
}

suites.conversion = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local optionsEnv = assert(loadfile(scriptDir .. "/options-env.lua"))()
    local main, alt, third = "Player-1-0000000A", "Player-1-0000000B", "Player-1-0000000C"
    local earned = 1767225600
    -- before: BeforeLoad(env, addon) of the scenario's own, after the fault is set
    local function Boot(saved, fault, before)
        local ctx = optionsEnv.New(root, c.client, { SavedVariables = saved, BeforeLoad = (fault or before) and function(env, addon)
            local conversion = addon.Settings and addon.Settings.Conversion
            if conversion and fault then conversion.Fault = fault end
            if before then before(env, addon) end
        end })
        assert(#ctx.Errors == 0, "load error: " .. tostring(ctx.Errors[1]))
        return ctx
    end
    -- CensusAll with alt in the registry too (two characters, ids 1 and 2 once converted)
    local function TwoCharacters()
        local saved = CensusAll()
        saved.KrowiAF_SavedData.CharacterList[alt] = { Name = "Second", Realm = "Realm", Class = "PRIEST", Faction = 2, Points = 10 }
        saved.KrowiAF_Achievements.Completed[6].EarnedBy[alt] = earned
        saved.KrowiAF_Achievements.Watched[8][alt] = true
        return saved
    end
    local function Raw(ctx, name) return rawget(ctx.env, name) end
    local function Versions(ctx)
        local parts = {}
        for _, name in ipairs({ "KrowiAF_SavedData", "KrowiAF_Achievements", "KrowiAF_DebugTable", "KrowiAF_MapVerifier" }) do
            local t = Raw(ctx, name)
            parts[#parts + 1] = tostring(type(t) == "table" and t.Version or nil)
        end
        return table.concat(parts, "/")
    end
    local function SettingsVersion(ctx)
        local settings = Raw(ctx, "KrowiAF_Settings")
        return tostring(type(settings) == "table" and settings.Version or nil)
    end
    -- which owners stand in: a detached owner, or SavedData's converted keys
    local function StandIns(ctx)
        local owners, names = ctx.addon.SavedVariables, {}
        if owners.Achievements.Detached then names[#names + 1] = "Achievements" end
        if owners.SavedData.Unconverted then names[#names + 1] = "SavedData.CharacterList" end
        return #names > 0 and table.concat(names, ",") or "none"
    end
    local function Line(ctx)
        local migrations = ctx.addon.Settings.Migrations
        return migrations.ConversionFailed and "yes" or "no"
    end
    local function Failed(ctx)
        local settings = Raw(ctx, "KrowiAF_Settings")
        local failed = type(settings) == "table" and settings.MigrationFailed
        return tostring(type(failed) == "table" and failed.Step or nil)
    end
    -- the logged-in character's records through the owners: made, read back, no error
    local function Player(ctx)
        local owners = ctx.addon.SavedVariables
        local ok = pcall(function()
            owners.SavedData.Upsert("Player-1-00000001")
            owners.Achievements.SetNotEarnedBy("Player-1-00000001", 8, false, false)
            owners.Achievements.SetEarnedBy("Player-1-00000001", 6, false, true, 26, 1, 1)
            assert(owners.Achievements.IsEarnedByCharacter("Player-1-00000001", { Id = 6 }))
        end)
        return ok and "ok" or "error"
    end
    local function Converted(ctx)
        return Compact(Raw(ctx, "KrowiAF_Achievements")) .. " " .. Compact(Raw(ctx, "KrowiAF_SavedData").CharacterList)
    end
    local function FailedBoot(fault)
        local saved = CensusAll()
        local before = Compact(saved.KrowiAF_Achievements) .. " " .. Compact(saved.KrowiAF_SavedData.CharacterList)
        local ctx = Boot(saved, fault)
        ctx.CheckWrites() -- a stand-in boot: the write check's copy is of the old tables
        local player = Player(ctx)
        ctx.Logout()
        local unchanged = Converted(ctx) == before
        return ("unchanged=%s settings=%s standins=%s line=%s player=%s failed=%s"):format(unchanged and "yes" or "no",
            SettingsVersion(ctx), StandIns(ctx), Line(ctx), player, Failed(ctx))
    end
    local dropKeys = { "ActiveEventChatMessagesShown", "ActiveEventPopUpsShown", "Characters", "BrowsingHistory", "PopoutHideDebug",
        "PopoutLifecycleLog", "UpcomingCalendarEventChatMessagesShown", "UpcomingCalendarEventPopUpsShown" }
    local function Dropped(savedData)
        local present = {}
        for _, key in ipairs(dropKeys) do
            if savedData[key] ~= nil then present[#present + 1] = key end
        end
        table.sort(present)
        return table.concat(present, ",")
    end
    local function Conversion(ctx) return ctx.addon.Settings.Conversion end
    local function Deep(a, b)
        if type(a) ~= "table" or type(b) ~= "table" then return a == b end
        for k, v in next, a do if not Deep(v, b[k]) then return false end end
        for k in next, b do if a[k] == nil then return false end end
        return true
    end
    -- An export as main writes it, through the real LibSerialize and LibDeflate
    local function ExportText(ctx, data) return ctx.addon.DataManager.EncodeCharacter(data) end
    -- the real serializers (the boot leaves them out) and the game's achievement info: nothing earned, none account-wide
    local function Importable(ctx)
        ctx.addon.GetAchievementInfo = function(id) return id, "Achievement " .. id, 10, false, 1, 1, 26, "", 0 end
        rawset(ctx.env, "date", os.date)
        rawset(ctx.env, "bit", { band = function(a, b) return (a % (2 * b) >= b) and b or 0 end })
        rawset(ctx.env, "ACHIEVEMENT_FLAGS_ACCOUNT", 0x20000)
        for _, file in ipairs({ "Libs/LibDeflate/LibDeflate.lua", "Libs/LibSerialize/LibSerialize.lua" }) do
            local chunk = assert(loadfile(root .. "/" .. file))
            setfenv(chunk, ctx.env)
            chunk()
        end
    end

    local reads = {
        ["convert-census"] = function()
            local ctx = Boot(CensusAll())
            ctx.Logout()
            local savedData = Raw(ctx, "KrowiAF_SavedData")
            return ("Achievements=%s CharacterList=%s next=%s versions=%s settings=%s dropped=%s standins=%s line=%s"):format(
                Compact(Raw(ctx, "KrowiAF_Achievements")), Compact(savedData.CharacterList), tostring(savedData.NextCharacterId),
                Versions(ctx), SettingsVersion(ctx), Dropped(savedData), StandIns(ctx), Line(ctx))
        end,
        ["convert-first-install"] = function()
            local ctx = Boot({})
            ctx.Logout()
            return ("versions=%s settings=%s standins=%s line=%s"):format(Versions(ctx), SettingsVersion(ctx), StandIns(ctx), Line(ctx))
        end,
        ["convert-migration1-waiting"] = function()
            local saved = CensusAll()
            local version = optionsEnv.New(root, c.client, {}).addon.Metadata.Version
            saved.KrowiAF_Settings = { MigrationFailed = { AddonVersion = version, Paths = {}, Touched = {} } }
            local before = Compact(saved.KrowiAF_Achievements) .. " " .. Compact(saved.KrowiAF_SavedData.CharacterList)
            local ctx = Boot(saved)
            ctx.CheckWrites()
            ctx.Logout()
            return ("unchanged=%s settings=%s standins=%s line=%s settingsLine=%s"):format(Converted(ctx) == before and "yes" or "no",
                SettingsVersion(ctx), StandIns(ctx), Line(ctx), ctx.addon.Settings.Migrations.Failed and "yes" or "no")
        end,
        ["convert-fails-at-build"] = function() return FailedBoot("build") end,
        ["convert-fails-at-compare"] = function() return FailedBoot("compare") end,
        ["convert-fails-at-place"] = function() return FailedBoot("place") end,
        ["convert-retries"] = function()
            local first = Boot(CensusAll(), "build")
            first.CheckWrites()
            first.Logout()
            local saved = {}
            for _, name in ipairs(savedVariableNames) do saved[name] = Raw(first, name) end
            local firstState = SettingsVersion(first) .. "/" .. Line(first)
            local second = Boot(saved)
            second.Logout()
            return ("first=%s second=%s/%s failed=%s"):format(firstState, SettingsVersion(second), Line(second), Failed(second))
        end,
        ["convert-twice"] = function()
            local first = Boot(CensusAll())
            first.Logout()
            first.CheckWrites() -- its tables go on into the second boot
            local saved = {}
            for _, name in ipairs(savedVariableNames) do saved[name] = Raw(first, name) end
            local before = Converted(first)
            saved.KrowiAF_Settings = nil
            -- migration 1 runs again, and on Retail asks the game which achievements are account-wide: none here
            local second = Boot(saved, nil, function(env, addon)
                rawset(env, "bit", { band = function(a, b) return (a % (2 * b) >= b) and b or 0 end })
                rawset(env, "ACHIEVEMENT_FLAGS_ACCOUNT", 0x20000)
                addon.GetAchievementInfo = function(id) return id, "", 10, false, 1, 1, 26, "", 0 end
            end)
            second.Logout()
            return ("settings=%s line=%s unchanged=%s"):format(SettingsVersion(second), Line(second), Converted(second) == before and "yes" or "no")
        end,
        ["convert-failed-watchlist"] = function()
            local saved = CensusAll()
            saved.KrowiAF_Achievements.Watched[9] = { ["Player-1-00000001"] = true }
            local before = Compact(saved.KrowiAF_Achievements.Watched)
            local ctx = Boot(saved, "build")
            ctx.CheckWrites()
            local owners = ctx.addon.SavedVariables
            if not owners.Achievements.Detached then return "watched=old" end
            local watched, parts = owners.Achievements.Get("Watched"), {}
            local playerId = owners.SavedData.IdOf("Player-1-00000001")
            for id, entry in pairs(watched) do
                for key in pairs(entry) do parts[#parts + 1] = id .. ":" .. (key == playerId and "player" or tostring(key)) end
            end
            table.sort(parts)
            ctx.Logout()
            return ("watched=%s unchanged=%s"):format(table.concat(parts, ","), Compact(Raw(ctx, "KrowiAF_Achievements").Watched) == before and "yes" or "no")
        end,
        ["convert-roundtrip-synthetic"] = function()
            local ctx = Boot({})
            ctx.CheckWrites()
            local conversion = Conversion(ctx)
            if not conversion then return "no conversion" end
            local function Character(n) return { Name = "C" .. n, Realm = "Realm", Class = "MAGE", Faction = 1, Points = n } end
            local files = {
                empty = { {}, {} },
                ["missing-keys"] = { { CharacterList = { [main] = Character(1) } }, { Completed = { [6] = { FirstCompletedOn = earned } } } },
                ["pre-migration-1"] = { { CharacterList = { [main] = Character(1) }, Version = "107.0", Build = "x", Fixes = {} },
                    { Completed = { [6] = { FirstCompletedOn = earned, EarnedBy = { [main] = earned } } }, NotCompleted = { [8] = { [main] = { 1, false, true } } },
                        LastCompleted = { [main] = { 6 } } } },
                classic = { { CharacterList = { [main] = Character(1), [alt] = Character(2) } },
                    { Completed = { [6] = { FirstCompletedOn = earned, EarnedBy = { [main] = earned, [alt] = earned } }, [7] = { FirstCompletedOn = earned, EarnedBy = {} } },
                        NotCompleted = { [8] = { [main] = {}, [alt] = { 5, true } }, [9] = {} }, Watched = { [6] = { AccountWide = true, [alt] = true }, [10] = {} } } },
            }
            files.strings = { { CharacterList = { [main] = Character(1), [alt] = "x" } },
                { Completed = { [6] = "x", [7] = { FirstCompletedOn = earned, EarnedBy = "x" } }, NotCompleted = { [8] = "x", [9] = { [main] = "x" } }, Watched = "x" } }
            local list, achievements = {}, { Completed = {}, NotCompleted = {}, Watched = {} }
            for n = 1, 120 do
                local guid = ("Player-1-%08X"):format(n)
                list[guid] = Character(n)
                if n % 3 == 0 then achievements.Completed[n] = { FirstCompletedOn = earned, EarnedBy = { [guid] = earned + n } } end
                achievements.NotCompleted[1000 + n % 7] = achievements.NotCompleted[1000 + n % 7] or {}
                achievements.NotCompleted[1000 + n % 7][guid] = n % 2 == 0 and {} or { n, false }
                if n % 10 == 0 then achievements.Watched[n] = { [guid] = true } end
            end
            -- orphans: progress, an earned-by and a watch of a character the registry does not know
            achievements.NotCompleted[1001]["Player-1-FFFFFFFF"] = {}
            achievements.Completed[3].EarnedBy["Player-1-FFFFFFFF"] = earned
            achievements.Watched[10]["Player-1-FFFFFFFF"] = true
            files.many = { { CharacterList = list }, achievements }
            local names, parts = {}, {}
            for name in pairs(files) do names[#names + 1] = name end
            table.sort(names)
            for _, name in ipairs(names) do
                local file = files[name]
                local ok, result = pcall(conversion.RoundTrip, file[1], file[2])
                local state = not ok and "raised" or (#result.Differences == 0 and "ok" or ("differ" .. #result.Differences))
                parts[#parts + 1] = name .. "=" .. state
                if ok and name == "strings" then parts[#parts + 1] = "skipped=" .. #result.Skipped end
                if ok and name == "many" then
                    local n = 0
                    for _ in pairs(result.New.CharacterList) do n = n + 1 end
                    parts[#parts + 1] = "characters=" .. n
                    parts[#parts + 1] = "orphans=" .. (result.Orphans == 3 and "ok" or tostring(result.Orphans))
                    parts[#parts + 1] = "dropped=" .. result.Orphans
                end
            end
            return table.concat(parts, " ")
        end,
        ["convert-roundtrip-broken"] = function()
            local ctx = Boot({})
            ctx.CheckWrites()
            local conversion = Conversion(ctx)
            if not conversion then return "no conversion" end
            local seed = 12345
            local function Random(n)
                seed = (seed * 1103515245 + 12345) % 2147483648
                return seed % n + 1
            end
            -- each variant: a valid file of 5 characters, then 1 to 6 entries broken in one of seven ways
            local plants = {
                function(sv, a, id) a.NotCompleted[id] = "x" end,
                function(sv, a, id, guid) a.NotCompleted[id] = { [guid] = "x" } end,
                function(sv, a, id) a.Completed[id] = "x" end,
                function(sv, a, id) a.Completed[id] = { FirstCompletedOn = earned, EarnedBy = "x" } end,
                function(sv, a, id, guid) a.Completed[id] = { FirstCompletedOn = earned, EarnedBy = { [guid] = "x" } } end,
                function(sv, a, id) a.Watched[id] = "x" end,
                function(sv, a, id, guid) a.NotCompleted[id] = { [guid] = { 1, {} } } end,
            }
            local raised, unreported, differ = 0, 0, 0
            for _ = 1, 200 do
                local list, guids = {}, {}
                for n = 1, 5 do
                    guids[n] = ("Player-1-%08X"):format(n)
                    list[guids[n]] = { Name = "C" .. n }
                end
                local a = { Completed = { [1] = { FirstCompletedOn = earned, EarnedBy = { [guids[1]] = earned } } },
                    NotCompleted = { [2] = { [guids[2]] = {} } }, Watched = { [3] = { AccountWide = true } } }
                local planted = Random(6)
                for p = 1, planted do plants[Random(#plants)]({ CharacterList = list }, a, 100 + p, guids[Random(5)]) end
                local ok, result = pcall(conversion.RoundTrip, { CharacterList = list }, a)
                if not ok then
                    raised = raised + 1
                else
                    if #result.Skipped ~= planted then unreported = unreported + 1 end
                    if #result.Differences > 0 then differ = differ + 1 end
                end
            end
            return ("variants=200 raised=%d unreported=%d differ=%d"):format(raised, unreported, differ)
        end,
        ["registry-add"] = function()
            local ctx = Boot(TwoCharacters())
            local savedData = ctx.addon.SavedVariables.SavedData
            savedData.Upsert(third)
            local list = savedData.Get("CharacterList")
            return ("id=%s next=%s others=%s,%s"):format(tostring(list[third].Id), tostring(Raw(ctx, "KrowiAF_SavedData").NextCharacterId),
                tostring(list[main].Id), tostring(list[alt].Id)):gsub("others=nil,nil", "others=nil")
        end,
        ["registry-delete"] = function()
            local ctx = Boot(TwoCharacters())
            local savedData = ctx.addon.SavedVariables.SavedData
            local mainId = savedData.Get("CharacterList")[main].Id
            ctx.addon.DataManager.Characters.Delete(main)
            -- entries left keyed by the deleted character, by GUID or by its id
            local left = 0
            local a = Raw(ctx, "KrowiAF_Achievements")
            local function Count(t)
                if type(t) ~= "table" then return end
                if t[main] ~= nil or (mainId and t[mainId] ~= nil and t[mainId] ~= false) then left = left + 1 end
            end
            for _, row in pairs(a.NotCompleted) do Count(row) end
            for _, record in pairs(a.Completed) do Count(record.EarnedBy) end
            for _, entry in pairs(a.Watched) do Count(entry) end
            return ("others=%s left=%d"):format(tostring(savedData.Get("CharacterList")[alt].Id), left)
        end,
        ["registry-import-known"] = function()
            local ctx = Boot(TwoCharacters())
            Importable(ctx)
            local savedData = ctx.addon.SavedVariables.SavedData
            local before = savedData.Get("CharacterList")[alt].Id
            local text = ExportText(ctx, { Guid = alt, Character = { Name = "Second", Realm = "Realm" }, Completed = { { Id = 9, Date = earned } },
                NotCompleted = { { Id = 10, Progress = { 2 } } } })
            assert(ctx.addon.DataManager.ImportCharacter(text, true))
            return ("id=%s->%s next=%s"):format(tostring(before), tostring(savedData.Get("CharacterList")[alt].Id),
                tostring(Raw(ctx, "KrowiAF_SavedData").NextCharacterId))
        end,
        ["registry-import-new"] = function()
            local ctx = Boot(TwoCharacters())
            Importable(ctx)
            local savedData = ctx.addon.SavedVariables.SavedData
            local text = ExportText(ctx, { Guid = third, Character = { Name = "Third", Realm = "Realm" }, Completed = { { Id = 9, Date = earned } },
                NotCompleted = { { Id = 10, Progress = { 2 } } } })
            assert(ctx.addon.DataManager.ImportCharacter(text))
            return ("id=%s next=%s"):format(tostring(savedData.Get("CharacterList")[third].Id), tostring(Raw(ctx, "KrowiAF_SavedData").NextCharacterId))
        end,
        ["export-unchanged"] = function()
            local ctx = Boot(TwoCharacters())
            Importable(ctx)
            local data = { Guid = third, Character = { Name = "Third", Realm = "Realm", Class = "MAGE", Faction = 1, Points = 30 },
                Completed = { { Id = 9, Date = os.time({ year = 2026, month = 1, day = 1, hour = 12 }) } },
                NotCompleted = { { Id = 10, Progress = { 2, false } }, { Id = 11, Progress = {} } } }
            assert(ctx.addon.DataManager.ImportCharacter(ExportText(ctx, data)))
            local again = ctx.addon.DataManager.GatherCharacter(third)
            local function Sort(list) table.sort(list, function(x, y) return x.Id < y.Id end) return list end
            Sort(data.Completed); Sort(data.NotCompleted); Sort(again.Completed); Sort(again.NotCompleted)
            return ("equal=%s id=%s"):format(Deep(data, again) and "yes" or "no", again.Character.Id ~= nil and "yes" or "no")
        end,
        ["format-versions"] = function()
            local ctx = Boot(CensusAll())
            ctx.CheckWrites() -- the owners are loaded again by hand below
            local stamped = Versions(ctx)
            local owners = ctx.addon.SavedVariables
            owners.SavedData.Load({ CharacterList = {} }, 4)
            owners.Achievements.Load({ Completed = {} }, 4)
            local unconverted = (owners.SavedData.Unconverted and "CharacterList" or "live") .. "/" .. (owners.Achievements.Detached and "Achievements" or "live")
            owners.SavedData.Load({ Version = 9 }, 4)
            owners.Achievements.Load({ Version = 9 }, 4)
            local newer = (owners.SavedData.Detached and "detached" or "live") .. "/" .. (owners.Achievements.Detached and "detached" or "live")
            return ("stamped=%s unconverted=%s newer=%s"):format(stamped, unconverted, newer)
        end,
        ["kafwhere-clear"] = function()
            local ctx = Boot(CensusAll())
            local slash = rawget(ctx.env, "SlashCmdList").KAFWHERE
            local settings = ctx.addon.Settings
            local function Count()
                local where = Raw(ctx, "KrowiAF_DebugTable").Where
                return where and #where or 0
            end
            settings.Set("advanced.debugInfo", false)
            pcall(slash, "clear")
            local off = Count()
            settings.Set("advanced.debugInfo", true)
            pcall(slash, "clear")
            local on = Count()
            settings.Set("advanced.debugInfo", false)
            return ("off=%d on=%d"):format(off, on)
        end,
    }
    local results = {}
    for _, scenario in ipairs(conversionScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("conversion/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The Data Manager's import (docs/work/2026-12-04-data-manager-import, Features/DataManager/Transfer.lua ImportCharacter):
-- headless only, each scenario on a client of its own with the real LibSerialize and LibDeflate, the saved-data module
-- (SavedVariables/Achievements.lua) and the game's achievement info modelled (nothing earned by the importing
-- character, nothing account-wide). Each line: what the import answered and what it wrote. The game's suite
-- (Tests/DataManager.lua, datamanager) keeps the round trip through the real text window.
local importScenarios = {
    -- text that decodes but is no character export: a character without its achievements, and a number
    {Name = "import-not-an-export", Recorded = "notExport/notExport written=none", Target = "notExport/notExport written=none"},
    -- a character already in the list: the first import, then the same with the player's yes to replace
    {Name = "import-existing-character", Recorded = "exists/imported name=Old Alt->New Alt", Target = "exists/imported name=Old Alt->New Alt"},
    -- the character the player is logged in with
    {Name = "import-own-character", Recorded = "ownCharacter written=none", Target = "ownCharacter written=none"},
    -- an achievement the export says was earned, which the importing character has not earned
    {Name = "import-earned-elsewhere", Recorded = "imported earned=yes", Target = "imported earned=yes"},
}

suites.import = function(c)
    local playerGuid, altGuid = "Player-1-0000PLAY", "Player-1-0000ALT1"
    local function Import()
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        env.UnitGUID = function() return playerGuid end
        env.date, env.time = os.date, os.time
        env.KrowiAF_SavedData = { CharacterList = {} }
        env.KrowiAF_Achievements = { Completed = {}, NotCompleted = {}, Watched = {} }
        addon.Settings = { Get = function() return false end }
        addon.Gui = {}
        addon.DataManager = {}
        addon.Data = { SavedData = {} }
        addon.GetAchievementInfo = function(id) -- not earned here, not account-wide
            return id, "Achievement " .. id, 10, false, 1, 1, 26, "", 0, 134400, "", false, false, "", false, true
        end
        rawset(env, "LibStub", false) -- the model's stand-in for a missing global is a table, which LibStub reads as an older copy
        client.loadAddonFile("Libs/Krowi_Util/Libs/LibStub.lua")
        client.loadAddonFile("Libs/LibDeflate/LibDeflate.lua")
        client.loadAddonFile("Libs/LibSerialize/LibSerialize.lua")
        client.loadAddonFile("SavedVariables/Owner.lua")
        client.loadAddonFile("SavedVariables/SavedData.lua")
        client.loadAddonFile("SavedVariables/Achievements.lua")
        client.loadAddonFile("Features/DataManager/Transfer.lua")
        local dataManager = addon.DataManager
        local r = { env = env }
        function r.Encode(data) return dataManager.EncodeCharacter(data) end
        function r.Export(guid, name, earned)
            return r.Encode({ Guid = guid, Character = { Name = name, Realm = "Test" }, Completed = { { Id = earned or 100, Date = 1767225600 } },
                NotCompleted = { { Id = 200, Progress = { 3 } } } })
        end
        function r.Try(text, replace)
            local ok, answer, reason = pcall(dataManager.ImportCharacter, text, replace)
            if not ok then return "error" end
            if answer then return "imported" end
            return tostring(reason or "refused")
        end
        function r.Written()
            local list = env.KrowiAF_SavedData.CharacterList
            return next(list) and "character" or "none"
        end
        return r
    end

    local reads = {
        ["import-not-an-export"] = function()
            local r = Import()
            local first = r.Try(r.Encode({ Guid = altGuid, Character = { Name = "Alt" } })) -- no achievements in it
            local second = r.Try(r.Encode(42))
            return ("%s/%s written=%s"):format(first, second, r.Written())
        end,
        ["import-existing-character"] = function()
            local r = Import()
            r.env.KrowiAF_SavedData.CharacterList[altGuid] = { Name = "Old Alt", Realm = "Test" }
            local first = r.Try(r.Export(altGuid, "New Alt"))
            r.env.KrowiAF_SavedData.CharacterList[altGuid] = { Name = "Old Alt", Realm = "Test" }
            local second = r.Try(r.Export(altGuid, "New Alt"), true)
            return ("%s/%s name=Old Alt->%s"):format(first, second, r.env.KrowiAF_SavedData.CharacterList[altGuid].Name)
        end,
        ["import-own-character"] = function()
            local r = Import()
            local answer = r.Try(r.Export(playerGuid, "Me"))
            return ("%s written=%s"):format(answer, r.Written())
        end,
        ["import-earned-elsewhere"] = function()
            local r = Import()
            local answer = r.Try(r.Export(altGuid, "Alt", 100))
            local completed = r.env.KrowiAF_Achievements.Completed[100]
            local id = r.env.KrowiAF_SavedData.CharacterList[altGuid].Id -- records are keyed by the registry's id
            return ("%s earned=%s"):format(answer, completed and completed.EarnedBy and completed.EarnedBy[id] and "yes" or "no")
        end,
    }
    local results = {}
    for _, scenario in ipairs(importScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("import/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The login cache walk (Data/AchievementCache.lua) with the real saved-data modules, headless only
-- (docs/work/2026-12-06-foreground-cost): one walk over a model of the game's answers for 11 ids, then the 20,000-id gap
-- past the highest. walk-saved-data records everything the walk writes (earned dates, earned by, progress, points, the
-- criteria list, DoesNotExist, Uncategorized, Tracking), so a change in how the walk reads the game must leave it as it
-- is; earn-saved-data the same for an earn after the walk. walk-garbage: the bytes the walk allocates per id, with the
-- collector stopped, under 16 ("yes") or not; before the fix each id built an info table, a date table, a flags object
-- and, for an id the game does not know, two placeholder strings.
local walkScenarios = {
    {Name = "walk-saved-data",
        Recorded = "completed 1:2024-01-02 account, 2:2025-03-04 me, 3:2025-05-06 -; notCompleted 3:{} 4:{3,true} 9:{} 10:{false}; points 15; criteria 2<10; doesNotExist 8; uncategorized 9; tracking 5",
        Target = "completed 1:2024-01-02 account, 2:2025-03-04 me, 3:2025-05-06 -; notCompleted 3:{} 4:{3,true} 9:{} 10:{false}; points 15; criteria 2<10; doesNotExist 8; uncategorized 9; tracking 5"},
    {Name = "earn-saved-data", Recorded = "4:2025-07-08 me; points 25", Target = "4:2025-07-08 me; points 25"},
    {Name = "walk-garbage", Recorded = "under 16 bytes an id yes", Target = "under 16 bytes an id yes"},
    -- a second walk with nothing changed (a reload, an Ignore unticked): the not-earned slots that hold a table, and how
    -- many of them it made anew (docs/work/2026-12-07-saved-data-owners, stage 3: the walk writes in place)
    {Name = "walk-again-in-place", Recorded = "replaced=0/2", Target = "replaced=0/2"},
}

suites.walk = function(c)
    local guid = "Player-1-0000PLAY"
    -- id: points, completed, date {year - 2000, month, day}, flags, wasEarnedByMe, isGuild, isStatistic, criteria
    -- {completed, quantity, reqQuantity, type, assetId}. 8 is in the data but unknown to the game; 9 is known but not in
    -- the data
    local game = {
        [1] = {Points = 10, Completed = true, Date = {24, 1, 2}, Flags = 0x00020000, Me = true},
        [2] = {Points = 5, Completed = true, Date = {25, 3, 4}, Flags = 0, Me = true},
        [3] = {Points = 10, Completed = true, Date = {25, 5, 6}, Flags = 0},
        [4] = {Points = 10, Flags = 0, Criteria = {{false, 3, 10}, {true, 1, 1}}},
        [5] = {Points = 0, Flags = 0x00100000},
        [6] = {Points = 0, Flags = 0, Statistic = true},
        [7] = {Points = 10, Completed = true, Date = {25, 1, 1}, Flags = 0, Guild = true},
        [9] = {Points = 10, Flags = 0},
        [10] = {Points = 10, Flags = 0, Criteria = {{false, 0, 1, 8, 2}}},
        [11] = {Points = 10, Flags = 0x00020000, Criteria = {{false, 1, 5}}},
    }
    local function Walk()
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        env.UnitGUID = function() return guid end
        env.UnitFullName = function() return "Me", "Realm" end
        env.UnitClass = function() return "Warrior", "WARRIOR", 1 end
        env.UnitFactionGroup = function() return "Horde" end
        env.KrowiAF = { Enum = { Faction = { Horde = 2, Alliance = 1 } } }
        env.C_CVar = { GetCVar = function() return nil end }
        env.GetFramerate = function() return 60 end
        env.debugprofilestop = function() return 0 end -- never past the frame budget: the walk runs in one go
        env.debugstack = function() return "stack" end
        env.CallErrorHandler = function(err) error(err, 0) end
        env.date, env.time = os.date, os.time
        env.SlashCmdList = {}
        env.GetAchievementInfo = function(id)
            local g = game[id]
            if not g then return nil end
            local date = g.Date or {}
            return id, "Name " .. id, g.Points, g.Completed or false, date[2], date[3], date[1], "Description " .. id, g.Flags,
                134400, "", g.Guild or false, g.Me or false, g.Me and "Me" or "", g.Statistic or false
        end
        env.GetAchievementNumCriteria = function(id) return game[id] and game[id].Criteria and #game[id].Criteria or 0 end
        env.GetAchievementCriteriaInfo = function(id, index)
            local criterion = game[id].Criteria[index]
            return "Criterion " .. id .. "/" .. index, criterion[4] or 0, criterion[1], criterion[2], criterion[3], "", 0, criterion[5] or 0
        end
        env.KrowiAF_SavedData = { CharacterList = {} }
        env.KrowiAF_Achievements = { Completed = {}, NotCompleted = {}, Watched = {} }
        addon.L = setmetatable({}, { __index = function(_, k) return k end })
        addon.Enum = { Modifier = { None = 1, Alt = 2, Ctrl = 3, Shift = 4, RightAlt = 5, RightCtrl = 6, RightShift = 7, LeftAlt = 8, LeftCtrl = 9, LeftShift = 10 } }
        addon.Diagnostics = { Trace = function() end, Debug = function() end }
        addon.Settings = { Get = function() return true end }
        addon.Tabs = {}
        local function NewAchievement(id) return { Id = id, MarkCountsDirty = function() end } end
        local achievements, ids = {}, {}
        for _, id in ipairs({ 1, 2, 3, 4, 5, 6, 7, 8, 10, 11 }) do achievements[id] = NewAchievement(id) ids[#ids + 1] = id end
        addon.Data = {
            Achievements = achievements, AchievementIds = ids,
            SortAchievementIds = function() table.sort(ids) end,
            AddAchievementIfNil = function(id)
                if achievements[id] then return false, achievements[id] end
                achievements[id] = NewAchievement(id)
                ids[#ids + 1] = id
                return true, achievements[id]
            end,
            SavedData = {},
        }
        addon.Objects = {}
        client.loadAddonFile("Globals.lua")
        client.loadAddonFile("SavedVariables/Owner.lua")
        client.loadAddonFile("SavedVariables/SavedData.lua")
        client.loadAddonFile("SavedVariables/Achievements.lua")
        client.loadAddonFile("Data/TaskRunner.lua")
        client.loadAddonFile("Data/AchievementCache.lua")
        local r = { env = env, addon = addon }
        function r.Run()
            local criteria
            addon.BuildCacheAsync(function(list) criteria = list end)
            return criteria
        end
        -- the character's key in the records: its id since format 2, its GUID before (the same rig runs on older code)
        function r.Key() return env.KrowiAF_SavedData.CharacterList[guid].Id or guid end
        function r.Dump(criteria)
            local saved = env.KrowiAF_Achievements
            local key = r.Key()
            local function Day(epoch) return os.date("%Y-%m-%d", epoch) end
            local function Keys(t) local k = {} for key in pairs(t) do k[#k + 1] = key end table.sort(k) return k end
            local completed = {}
            for _, id in ipairs(Keys(saved.Completed)) do
                local record = saved.Completed[id]
                local by = record.EarnedBy == nil and "account" or (record.EarnedBy[key] and "me" or "-")
                completed[#completed + 1] = ("%d:%s %s"):format(id, Day(record.FirstCompletedOn), by)
            end
            local notCompleted = {}
            for _, id in ipairs(Keys(saved.NotCompleted)) do
                local slot = saved.NotCompleted[id][key]
                local progress = type(slot) == "table" and slot or {}
                local values = {}
                for i = 1, #progress do values[i] = tostring(progress[i]) end
                notCompleted[#notCompleted + 1] = ("%d:{%s}"):format(id, table.concat(values, ","))
            end
            local links = {}
            for _, link in ipairs(criteria or {}) do links[#links + 1] = link.AchievementId .. "<" .. link.RequiredForId end
            local function Marked(field)
                local marked = {}
                for _, id in ipairs(Keys(achievements)) do if achievements[id][field] then marked[#marked + 1] = id end end
                return table.concat(marked, ",")
            end
            return ("completed %s; notCompleted %s; points %d; criteria %s; doesNotExist %s; uncategorized %s; tracking %s"):format(
                table.concat(completed, ", "), table.concat(notCompleted, " "), env.KrowiAF_SavedData.CharacterList[guid].Points,
                table.concat(links, ","), Marked("DoesNotExist"), Marked("Uncategorized"), Marked("IsTracking"))
        end
        return r
    end

    local reads = {
        ["walk-saved-data"] = function()
            local r = Walk()
            return r.Dump(r.Run())
        end,
        ["earn-saved-data"] = function()
            local r = Walk()
            r.Run()
            game[4].Completed, game[4].Date, game[4].Me = true, {25, 7, 8}, true
            r.addon.OnAchievementEarned(4)
            game[4].Completed, game[4].Date, game[4].Me = nil, nil, nil
            local record = r.env.KrowiAF_Achievements.Completed[4]
            local by = record and record.EarnedBy and record.EarnedBy[r.Key()] and "me" or "-"
            return ("4:%s %s; points %d"):format(record and os.date("%Y-%m-%d", record.FirstCompletedOn) or "none", by,
                r.env.KrowiAF_SavedData.CharacterList[guid].Points)
        end,
        ["walk-again-in-place"] = function()
            local r = Walk()
            r.Run()
            local key, before, tables = r.Key(), {}, 0
            for id, row in pairs(r.env.KrowiAF_Achievements.NotCompleted) do
                if type(row[key]) == "table" then
                    before[id] = row[key]
                    tables = tables + 1
                end
            end
            r.addon.ResetCache()
            r.Run()
            local replaced = 0
            for id, slot in pairs(before) do
                if r.env.KrowiAF_Achievements.NotCompleted[id][key] ~= slot then replaced = replaced + 1 end
            end
            return ("replaced=%d/%d"):format(replaced, tables)
        end,
        ["walk-garbage"] = function()
            local r = Walk()
            collectgarbage("collect")
            collectgarbage("stop")
            local before = collectgarbage("count")
            r.Run()
            local after = collectgarbage("count")
            collectgarbage("restart")
            local walked = 11 + 20000
            return ("under 16 bytes an id %s"):format((after - before) * 1024 / walked < 16 and "yes" or "no")
        end,
    }
    local results = {}
    for _, scenario in ipairs(walkScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("walk/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-- The Data Manager's characters (docs/work/2026-12-05-data-manager, Features/DataManager/Characters.lua): headless only, each
-- scenario on a client of its own with the saved-data modules and the sort comparer, three characters in the list and an
-- alt with an earned date and progress. Recorded first held the window's behaviour (commit 81a3d890), now the fixed one.
local charactersScenarios = {
    -- Ignore ticked on an alt (row 35, decision 2C): what stays of its earned dates, its progress and its points
    {Name = "ignore-wipes", Recorded = "earned=kept progress=deleted points=500", Target = "earned=kept progress=deleted points=500"},
    -- a click on the Delete column's title, then a character deleted (row 39): how many the list still shows
    {Name = "list-after-delete", Recorded = "listed=2", Target = "listed=2"},
    -- a click on the Name column's title, then two refreshes (row 39): the order after each
    {Name = "sort-kept", Recorded = "Alt,Main,Twink/Alt,Main,Twink/Alt,Main,Twink", Target = "Alt,Main,Twink/Alt,Main,Twink/Alt,Main,Twink"},
    -- the logged-in character's row: whether it offers Delete, after which the header's points error until a login
    {Name = "delete-own-character", Recorded = "no delete", Target = "no delete"},
}

suites.characters = function(c)
    local playerGuid, altGuid, twinkGuid = "Player-1-0000MAIN", "Player-1-0000ALT1", "Player-1-0000TWNK"
    local function Characters()
        local client = BuildClient(c.client)
        local env, addon = client.env, client.addon
        env.UnitGUID = function() return playerGuid end
        -- the saved format since stage 3 of docs/work/2026-12-07-saved-data-owners: records keyed by the registry's ids
        env.KrowiAF_SavedData = { Version = 1, NextCharacterId = 4, CharacterList = {
            [playerGuid] = { Id = 1, Name = "Main", Realm = "Test", Class = "PALADIN", Faction = 1, Points = 900 },
            [altGuid] = { Id = 2, Name = "Alt", Realm = "Test", Class = "MAGE", Faction = 1, Points = 500 },
            [twinkGuid] = { Id = 3, Name = "Twink", Realm = "Test", Class = "ROGUE", Faction = 2, Points = 100 },
        } }
        env.KrowiAF_Achievements = { Version = 2, Completed = { [100] = { FirstCompletedOn = 1, EarnedBy = { [2] = 1767225600 } } },
            NotCompleted = { [200] = { false, { 3 } } }, Watched = {} }
        addon.Objects = {}
        addon.Gui = {}
        addon.DataManager = {}
        addon.Data = { SavedData = {} }
        addon.ResetCache, addon.BuildCacheAsync = function() end, function() end
        client.loadAddonFile("Objects/CompareFunc.lua")
        client.loadAddonFile("SavedVariables/Owner.lua")
        client.loadAddonFile("SavedVariables/SavedData.lua")
        client.loadAddonFile("SavedVariables/Achievements.lua")
        addon.DataManager = {}
        client.loadAddonFile("Features/DataManager/Characters.lua")
        addon.SavedVariables.SavedData.RebuildIds()
        return addon.DataManager.Characters, env
    end
    local function Names(list)
        local names = {}
        for i, character in ipairs(list or {}) do names[i] = character.Name end
        return table.concat(names, ",")
    end

    local reads = {
        ["ignore-wipes"] = function()
            local characters, env = Characters()
            characters.SetIgnored(altGuid, true)
            local earned = env.KrowiAF_Achievements.Completed[100].EarnedBy[2]
            local progress = env.KrowiAF_Achievements.NotCompleted[200][2]
            return ("earned=%s progress=%s points=%s"):format(earned and "kept" or "deleted", progress and "kept" or "deleted",
                tostring(env.KrowiAF_SavedData.CharacterList[altGuid].Points))
        end,
        ["list-after-delete"] = function()
            local characters = Characters()
            characters.Sorted()
            characters.Sorted("DeleteCharacter")
            characters.Delete(twinkGuid)
            return ("listed=%d"):format(#(characters.Sorted() or {}))
        end,
        ["sort-kept"] = function()
            local characters = Characters()
            local first = Names(characters.Sorted("Name"))
            local second = Names(characters.Sorted())
            local third = Names(characters.Sorted())
            return ("%s/%s/%s"):format(first, second, third)
        end,
        ["delete-own-character"] = function()
            local characters = Characters()
            return characters.CanDelete(playerGuid) and "delete offered" or "no delete"
        end,
    }
    local results = {}
    for _, scenario in ipairs(charactersScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("characters/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

suites.store = function(c)
    local scriptDir = ((arg and arg[0]) or ""):gsub("\\", "/"):match("^(.*)/") or "."
    local store = assert(loadfile(scriptDir .. "/settings-store.lua"))()
    local function List(iterator, state, init)
        local keys, values = {}, {}
        for k, v in iterator, state, init do
            keys[#keys + 1] = k
            values[k] = v
        end
        table.sort(keys, KeyOrder)
        for n, k in ipairs(keys) do keys[n] = tostring(k) .. "=" .. tostring(values[k]) end
        return table.concat(keys, ",")
    end
    local function Fails(fn, ...) return pcall(fn, ...) and "ok" or "error" end
    local reads = {
        ["store-before-load"] = function()
            local s = store.New(root, { Declarations = { ["a.flag"] = { Default = true }, ["a.map"] = { Kind = "map" } } })
            local settings = s.Settings
            return ("get=%s loaded=%s set=%s undeclared=%s kind=%s"):format(tostring(settings.Get("a.flag")),
                tostring(settings.IsLoaded()), Fails(settings.Set, "a.flag", false), Fails(settings.Get, "a.nope"),
                Fails(settings.Get, "a.map"))
        end,
        ["store-sparse-save"] = function()
            local saved = {
                Options = { Profiles = { Default = { ["v.flag"] = false, ["o.sort"] = { Priority = { [1] = 3, [3] = 4, [4] = 5, [5] = 1 } } } } },
                Filters = { Profiles = { Default = { ["f.filters"] = { Tabs = { Plugin = { Z = true } } } } } },
            }
            local s = store.New(root, { Saved = saved, Declarations = {
                ["v.flag"] = { Default = true }, ["v.bool"] = { Default = true }, ["v.num"] = { Default = 5 },
                ["o.sort"] = { Kind = "object", Default = { Priority = { 1, 2, 3, 4, 5 }, Reverse = { true, false, false, false, false } } },
                ["f.filters"] = { Kind = "object", System = "filters", Default = { Tabs = { A = { X = true, Y = false } } } },
            } })
            local settings, profile = s.Settings, saved.Options.Profiles.Default
            local savedFalse = tostring(settings.Get("v.flag"))
            settings.Set("v.flag", true) -- back to its default: removed
            settings.Set("v.bool", false)
            local bool = tostring(profile["v.bool"])
            settings.Set("v.bool", true)
            bool = bool .. "/" .. (profile["v.bool"] == nil and "removed" or tostring(profile["v.bool"]))
            settings.Set("v.num", 5)
            local num = profile["v.num"] == nil and "absent" or tostring(profile["v.num"])
            settings.Set("v.num", 7)
            num = num .. "/" .. tostring(profile["v.num"])
            local list = table.concat(settings.GetObject("o.sort").Priority, ",")
            settings.GetObject("f.filters").Tabs.A.X = false
            s.Logout()
            return ("saved-false=%s bool=%s num=%s list=%s options=%s filters=%s"):format(savedFalse, bool, num, list,
                Compact(profile), Compact(saved.Filters.Profiles.Default))
        end,
        ["store-maps"] = function()
            local saved = { Options = { Profiles = { Default = { ["m.events"] = { [500] = false }, ["m.tabs"] = { Other = { T = false } } } } } }
            local s = store.New(root, { Saved = saved, Declarations = {
                ["m.events"] = { Kind = "map" }, ["m.tabs"] = { Kind = "map", Depth = 2 },
            } })
            local settings, profile = s.Settings, saved.Options.Profiles.Default
            settings.RegisterEntryDefault("m.events", 374, true)
            settings.RegisterEntryDefault("m.tabs", "KAF", "Ach", true)
            local none = tostring(settings.GetEntry("m.events", 999))
            local unregistered = tostring(settings.GetEntry("m.events", 500))
            local has = tostring(settings.HasEntry("m.events", 999)) .. "/" .. tostring(settings.HasEntry("m.events", 500))
            settings.SetEntry("m.events", 374, false)
            local set = tostring(profile["m.events"][374])
            settings.SetEntry("m.events", 374, true)
            set = set .. "/" .. (profile["m.events"][374] == nil and "removed" or "kept")
            local entries = List(settings.Entries("m.events"))
            local tabs = List(settings.Entries("m.tabs"))
            local tab = List(settings.Entries("m.tabs", "KAF"))
            settings.RemoveEntries("m.tabs", "Other")
            tabs = tabs .. "/" .. List(settings.Entries("m.tabs"))
            s.Logout()
            return ("none=%s unregistered=%s has=%s set=%s entries=%s tabs=%s tab=%s removed=%s"):format(none,
                unregistered, has, set, entries, tabs, tab, Compact(profile))
        end,
        ["store-profiles"] = function()
            local saved = {
                Options = { Profiles = { Default = { ["o.x"] = 2 }, Second = { ["o.x"] = 3 } },
                    ProfileOf = { ["Other - Realm"] = "Second" } },
            }
            local s = store.New(root, { Saved = saved, Declarations = {
                ["o.x"] = { Default = 1 }, ["f.y"] = { Default = "a", System = "filters" },
                ["acc.debug"] = { Default = false, Scope = "account" }, ["o.obj"] = { Kind = "object", Default = { N = 1 } },
            } })
            local settings = s.Settings
            local events, changed, filterEvents = 0, 0, 0
            settings.OnChange("o.x", function() events = events + 1 end)
            settings.OnChange("f.y", function() filterEvents = filterEvents + 1 end)
            settings.OnProfileChanged("options", function() changed = changed + 1 end)
            settings.Set("acc.debug", true)
            local x = {}
            settings.SetProfile("options", "Second")
            x[#x + 1] = settings.Get("o.x")
            settings.GetObject("o.obj").N = 9
            settings.SetProfile("options", "Default")
            x[#x + 1] = settings.Get("o.x")
            local profiles = table.concat(settings.Profiles("options"), ",")
            settings.CopyProfile("options", "Second")
            x[#x + 1] = settings.Get("o.x")
            local copyObj = settings.GetObject("o.obj").N
            settings.DeleteProfile("options", "Second")
            profiles = profiles .. "/" .. table.concat(settings.Profiles("options"), ",")
            settings.ResetProfile("options")
            x[#x + 1] = settings.Get("o.x")
            local resetObj = settings.GetObject("o.obj").N
            settings.Set("o.x", 1) -- no change: no event
            local deleteActive = Fails(settings.DeleteProfile, "options", "Default")
            local deleteMissing = Fails(settings.DeleteProfile, "options", "Nope")
            local deleteSilent = Fails(settings.DeleteProfile, "options", "Nope", true)
            s.Logout()
            return ("x=%s events=%d changed=%d filter-events=%d filters=%s account=%s copy-obj=%d reset-obj=%d profiles=%s other=%s delete-active=%s delete-missing=%s delete-silent=%s options=%s"):format(
                table.concat(x, ","), events, changed, filterEvents, settings.CurrentProfile("filters"),
                tostring(settings.Get("acc.debug")), copyObj, resetObj, profiles,
                saved.Options.ProfileOf["Other - Realm"] or "Default", deleteActive, deleteMissing, deleteSilent,
                Compact(saved.Options.Profiles))
        end,
        ["store-set-default"] = function()
            local saved = { Options = { Profiles = { Default = { ["o.x"] = 3 }, Second = {} } } }
            local s = store.New(root, { Saved = saved, Declarations = { ["o.x"] = { Default = 1 } } })
            local settings = s.Settings
            if not settings.SetDefault then return "no SetDefault" end
            settings.SetDefault("o.x", 4)
            local default = settings.Get("o.x")
            settings.SetProfile("options", "Second")
            local second = settings.Get("o.x")
            settings.Set("o.x", 4)
            local equal = saved.Options.Profiles.Second["o.x"] == nil and "absent" or "saved"
            settings.Set("o.x", 1)
            s.Logout()
            return ("default=%s second=%s equal=%s old=%s declared=%s saved=%s"):format(tostring(default), tostring(second),
                equal, tostring(saved.Options.Profiles.Second["o.x"]), tostring(settings.Declaration("o.x").Default),
                Compact(saved.Options.Profiles))
        end,
        ["store-profile-list"] = function()
            local saved = { Options = { Profiles = { Second = {} }, ProfileOf = { ["Tester - Realm"] = "Second" } } }
            local s = store.New(root, { Saved = saved, Declarations = { ["o.x"] = { Default = 1 } } })
            return table.concat(s.Settings.Profiles("options"), ",")
        end,
        ["store-with-defaults"] = function()
            local saved = { Options = { Profiles = { Default = { ["o.x"] = 5, ["m.e"] = { [1] = false }, ["o.obj"] = { A = { B = 2 } } } } } }
            local s = store.New(root, { Saved = saved, Declarations = {
                ["o.x"] = { Default = 1 }, ["m.e"] = { Kind = "map" }, ["o.obj"] = { Kind = "object", Default = { A = { B = 1 } } },
            } })
            local settings = s.Settings
            settings.RegisterEntryDefault("m.e", 1, true)
            local events = 0
            settings.OnChange("o.x", function() events = events + 1 end)
            local read, inner = settings.WithDefaults(function()
                local v = settings.Get("o.x")
                settings.Set("o.x", 9)
                local v2 = settings.Get("o.x")
                local obj = settings.GetObject("o.obj")
                local e = settings.GetEntry("m.e", 1)
                settings.SetEntry("m.e", 1, false)
                obj.A.B = 7
                return v .. "/" .. v2 .. "/" .. tostring(e) .. "/" .. settings.GetObject("o.obj").A.B
            end)
            local after = settings.Get("o.x") .. "/" .. settings.GetObject("o.obj").A.B .. "/" .. tostring(settings.GetEntry("m.e", 1))
            local ok, err = pcall(settings.WithDefaults, function()
                settings.Set("o.x", 8)
                error("boom", 0)
            end)
            local errorText = (ok and "none" or tostring(err)) .. "/" .. settings.Get("o.x")
            local noRead = settings.WithDefaults(function() return 1 end)
            return ("read=%s inner=%s after=%s events=%d default=%d error=%s noread=%s"):format(tostring(read), inner,
                after, events, settings.Declaration("o.obj").Default.A.B, errorText, tostring(noRead))
        end,
        ["store-logout"] = function()
            local s = store.New(root, { Declarations = { ["o.obj"] = { Kind = "object", Default = { N = 1 } } } })
            local before = #s.Frames
            local saved = {}
            s.Settings.Load(saved, "Tester - Realm")
            s.Settings.GetObject("o.obj").N = 4
            s.Logout()
            local frame = s.Frames[1]
            return ("frames=%d/%d registered=%s saved=%s"):format(before, #s.Frames,
                (frame and frame.Events.PLAYER_LOGOUT) and "yes" or "no", Compact(saved.Options.Profiles.Default))
        end,
        ["store-touched"] = function()
            local saved = { MigrationFailed = { Touched = {} } }
            local s = store.New(root, { Saved = saved, Declarations = {
                ["o.x"] = { Default = 1 }, ["o.y"] = { Default = 1 }, ["m.events"] = { Kind = "map" },
                ["a.debug"] = { Default = false, Scope = "account" },
            } })
            local settings = s.Settings
            settings.Set("o.x", 2)
            settings.SetEntry("m.events", 3, true)
            settings.Set("a.debug", true)
            settings.WithDefaults(function() settings.Set("o.y", 2) end)
            settings.SetProfile("options", "Second")
            settings.ResetProfile("options")
            return "touched=" .. List(next, saved.MigrationFailed.Touched)
        end,
    }
    local results = {}
    for _, scenario in ipairs(storeScenarios) do
        local ok, got = pcall(reads[scenario.Name])
        if not ok then got = "error: " .. tostring(got) end
        local status = got == scenario.Recorded and "PASS" or "FAIL"
        local targetMet = got == scenario.Target
        results[#results + 1] = { Name = scenario.Name, Status = status, TargetMet = targetMet,
            Line = ("store/%s: %s recorded=[%s] got=[%s] target=[%s] %s"):format(scenario.Name, status, scenario.Recorded, got, scenario.Target, targetMet and "met" or "open") }
    end
    return results, ".claude/tools/headless/run-tests.lua", {}
end

-------------------------------------------------------------------------------------------------
-- Run
-------------------------------------------------------------------------------------------------
local names = {}
if suiteArg then
    assert(suites[suiteArg], "unknown suite " .. tostring(suiteArg))
    names = { suiteArg }
else
    for name in pairs(suites) do names[#names + 1] = name end
    table.sort(names)
end
local clients = clientArg and { clientArg } or { "Retail", "Classic" }

local exitCode = 0
for _, client in ipairs(clients) do
    for _, name in ipairs(names) do
        local boots = {}
        rawset(_G, "KrowiAF_HeadlessBoots", boots) -- every whole-addon boot the suite makes (options-env.lua)
        local results, scenarioFile, observations = suites[name](BuildClient(client))
        rawset(_G, "KrowiAF_HeadlessBoots", nil)
        -- the test write check on each of them (Tests/SavedWrites.lua): one FAIL line per suite naming the paths that
        -- changed without an owner write, and an observation with the pending keys
        local unlogged, pendingKeys, covered = {}, {}, 0
        for _, ctx in ipairs(boots) do
            local ok, result = pcall(ctx.CheckWrites)
            if not ok then
                unlogged[#unlogged + 1] = "check error: " .. tostring(result)
            elseif result then
                for _, path in ipairs(result.Unlogged) do unlogged[#unlogged + 1] = path end
                for key in pairs(result.PendingKeys) do pendingKeys[key] = true end
                covered = covered + result.Covered
            end
        end
        if #boots > 0 then
            observations = observations or {}
            local keys = {}
            for key in pairs(pendingKeys) do keys[#keys + 1] = key end
            table.sort(keys)
            observations[#observations + 1] = ("saved-writes: %d boots, %d changed through owner writes; written directly, pending: %s"):format(#boots, covered, #keys > 0 and table.concat(keys, ", ") or "none")
            if #unlogged > 0 then
                local seen, list = {}, {}
                for _, path in ipairs(unlogged) do if not seen[path] then seen[path] = true list[#list + 1] = path end end
                table.sort(list)
                results[#results + 1] = { Name = "saved-writes", Status = "FAIL",
                    Line = ("%s/saved-writes: FAIL changed without an owner write: %s"):format(name, table.concat(list, ", ")) }
            end
        end
        local counts, open = { PASS = 0, FAIL = 0, SKIP = 0 }, 0
        for _, r in ipairs(results) do
            counts[r.Status] = counts[r.Status] + 1
            if r.TargetMet == false then open = open + 1 end
            if mode == "-check" then
                if r.Status ~= "PASS" then
                    io.stdout:write(("%s:%d: %s: %s (a deliberate change updates the scenario's Recorded field)\n"):format(scenarioFile, findLine(scenarioFile, 'Name = "' .. r.Name .. '"'), client, r.Line))
                end
            else
                io.stdout:write(r.Line, "\n")
            end
        end
        io.stdout:write(("run-tests: %s (%s): %d passed, %d failed, %d skipped; %d open against the target behaviour\n"):format(name, client, counts.PASS, counts.FAIL, counts.SKIP, open))
        for _, observation in ipairs(observations or {}) do io.stdout:write("observed: ", observation, "\n") end
        if counts.FAIL > 0 or counts.SKIP > 0 then exitCode = 1 end
    end
end
os.exit(exitCode)