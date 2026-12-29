---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- The achievement window on a whole-addon load, for results-file.lua and the window suite of run-tests.lua
-- (docs/work/2026-12-25-facts-progress-results): Boot loads the addon through options-env.lua, answers for the game and runs
-- the end of the login load; OpenWindow puts the addon's own frames, tab buttons and Summary on stand-ins.
--
-- The model, all by rule, so two runs of one build are equal byte for byte:
--   earned     every third id is completed, every sixth by this character; every fifth is account wide, every eleventh gives
--              0 points, every fourth a reward, every 97th is unknown to the game
--   chains     an id that divides by 7 follows the id before it, where the data has both
--   extra ids  six ids after the data's last one: three tracking achievements, three in no category
--   the date   options-env.lua's fixed one; the seasons are the newest the data knows, and the calendar is empty
--   settings   every special category on every tab, tracking achievements loaded
-- The window: a frame knows whether it is shown itself (IsShown) apart from whether the window is open, as in the game; OnShow
-- and OnHide run when it becomes visible. What draws a row is left out. A timer runs when the caller says so (RunTimers).

local loadSelection = assert(loadfile((debug.getinfo(1, "S").source:gsub("^@", ""):gsub("\\", "/"):match("^(.*)/") or ".") .. "/selection.lua"))()
local model = {}
-- [[ One boot ]] --

local words = { "Alpha", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel", "India" }

-- The end of the login load as Data/Data.lua registers it, the game's answers modelled, the special categories on every tab
-- options: Env goes to options-env.lua's New; Filters(world) sets filters and settings before the special categories are filled; Problem(text) hears of an error
function model.Boot(root, client, options)
    local optionsEnv = assert(loadfile(root .. "/.claude/tools/headless/options-env.lua"))()
    local Problem = options.Problem
    local ctx = optionsEnv.New(root, client, options.Env)
    local env, addon = ctx.env, ctx.addon
    -- the test write log a headless boot starts swaps the owners' writes for logging ones: stopped, as in play
    if ctx.CheckWrites then ctx.CheckWrites() end
    local world = { Client = client, Ctx = ctx, env = env, addon = addon, Reads = 0, Earned = {}, Timers = {} }

    env.bit = { band = function(a, b)
        local result, place = 0, 1
        while a > 0 and b > 0 do
            if a % 2 == 1 and b % 2 == 1 then result = result + place end
            a, b, place = math.floor(a / 2), math.floor(b / 2), place * 2
        end
        return result
    end }
    local accountFlag, trackingFlag = 0x00020000, 0x00100000
    rawset(env, "ACHIEVEMENT_FLAGS_ACCOUNT", accountFlag)
    rawset(env, "UnitFullName", function() return "Player", "Realm" end)
    rawset(env, "GetClassColor", function() return 1, 1, 1, "ffffffff" end)
    rawset(env, "GetFramerate", function() return 60 end)
    rawset(env.C_CVar, "GetCVar", function() return nil end)
    addon.Faction.IsAlliance, addon.Faction.IsHorde, addon.Faction.IsNeutral = true, false, false

    -- the seasons, the reset and the calendar, as bench-playtime.lua sets them
    local function Newest(kind)
        local newest = 0
        for number in next, (addon.Data.Seasons or {})[kind] or {} do
            if type(number) == "number" and number > newest then newest = number end
        end
        return newest
    end
    local pve, pvp = Newest("PvE Season"), Newest("PvP Season")
    rawset(env.C_MythicPlus, "GetCurrentSeason", function() return pve end)
    rawset(env.C_DateAndTime, "GetSecondsUntilWeeklyReset", function() return 3 * 86400 end)
    rawset(env.C_DateAndTime, "GetCurrentCalendarTime", function() return { year = 2026, month = 10, monthDay = 25, weekday = 1, hour = 12, minute = 0 } end)
    rawset(env.C_Calendar, "GetNumDayEvents", function() return 0 end)
    rawset(env, "GetCVar", function(name) if name == "newMythicPlusSeason" then return tostring(pve) end end)
    rawset(env, "GetCurrentArenaSeason", function() return pvp end)
    rawset(env, "GetPreviousArenaSeason", function() return pvp end)
    rawset(env, "KrowiAF_GetUtcOffsetSeconds", function() return 0 end)

    -- the achievements
    local inData, lastId = {}, 0
    for _, id in ipairs(addon.Data.AchievementIds) do
        inData[id] = true
        if id > lastId then lastId = id end
    end
    local extra = {}
    for i = 1, 6 do extra[lastId + i] = i <= 3 and "tracking" or "uncategorized" end
    rawset(env, "GetAchievementInfo", function(id)
        world.Reads = world.Reads + 1
        if type(id) ~= "number" or not (inData[id] or extra[id]) or id % 97 == 0 and not extra[id] then return nil end
        local mine = world.Earned[id] or id % 6 == 0
        local completed = mine or id % 3 == 0
        local flags = extra[id] == "tracking" and trackingFlag or id % 5 == 0 and accountFlag or 0
        local month, day, year = id % 12 + 1, id % 28 + 1, 10 + id % 15
        if world.Earned[id] then month, day, year = 10, 25, 26 end -- the model's today
        return id, words[id % #words + 1] .. " " .. id, id % 11 == 0 and 0 or 5 * (id % 4 + 1), completed, completed and month or nil,
            completed and day or nil, completed and year or nil, "Description " .. id, flags, 134400,
            id % 4 == 0 and "Reward " .. id or "", false, mine, "", false
    end)
    rawset(env, "GetAchievementNumCriteria", function(id) return (inData[id] or extra[id]) and 1 or 0 end)
    rawset(env, "GetAchievementCriteriaInfo", function(id, index)
        local done = world.Earned[id] or id % 6 == 0
        return "Criterion " .. id .. "/" .. index, 0, done, done and 1 or 0, 1, "", 0, 0, "", 0, true
    end)
    for _, achievement in next, addon.Data.Achievements do achievement.GetCustomCriteria = nil end -- they read quantities the model lacks
    rawset(env, "GetPreviousAchievement", function(id) if id % 7 == 0 and inData[id] and inData[id - 1] then return id - 1 end end)
    rawset(env, "AchievementButton_GetProgressivePoints", function(id) -- as Blizzard's (Blizzard_AchievementUI.lua)
        local points = select(3, env.GetAchievementInfo(id))
        while env.GetPreviousAchievement(id) do
            id = env.GetPreviousAchievement(id)
            points = points + select(3, env.GetAchievementInfo(id))
        end
        return points
    end)
    -- the game's five latest, sorted as SavedVariables/Achievements.lua sorts its own records, so that both name the same five
    rawset(env, "GetLatestCompletedAchievements", function()
        local latest, records = {}, addon.SavedVariables.Achievements.GetEarnedByCharacter(env.UnitGUID("player"))
        table.sort(records, function(a, b) return a.Date > b.Date end)
        for i = 1, math.min(5, #records) do latest[i] = records[i].Id end
        return unpack(latest)
    end)
    -- Blizzard's categories of the Achievements tab: eight, two of them below another
    local blizzardCategories = { 101, 102, 103, 104, 105, 106, 107, 108 }
    rawset(env, "GetCategoryList", function() return blizzardCategories end)
    rawset(env, "GetCategoryInfo", function(id) return "Category " .. tostring(id), (id == 107 or id == 108) and id - 6 or -1, 0 end)
    rawset(env, "GetAchievementCategory", function(id) return blizzardCategories[id % 9 + 1] end) -- one in nine has none
    for id, category in next, addon.Data.Categories do -- named by the game at load time, which the load answers with a stub
        if type(category.Name) ~= "string" then category.Name = "Category " .. tostring(id) end
    end
    rawset(env, "AchievementFrame", false) -- not loaded yet at the end of the login load
    world.Selection = loadSelection(root, env, addon)
    world.Selection.SetOpen(nil)
    addon.Gui.SetAchievementFrameWidth = function() end -- the model has no pixels

    -- the zones: two maps of the data with a good number of achievements, the lowest ids that have them
    local maps = {}
    for id, map in next, addon.Data.Maps do
        if type(map.Achievements) == "table" and #map.Achievements >= 8 then maps[#maps + 1] = id end
    end
    table.sort(maps)
    world.Map, world.Maps = maps[1], maps
    rawset(env.C_Map, "GetBestMapForUnit", function() return world.Map end)
    rawset(env, "GetInstanceInfo", function() return "", "none", 0, "" end)
    rawset(env, "GetDifficultyInfo", function(id) return "Difficulty " .. id end)

    -- timers run when the step says so
    local function NewTimer(delay, func)
        local timer = { Delay = delay, Func = func, Cancel = function(self) self.Func = nil end }
        world.Timers[#world.Timers + 1] = timer
        return timer
    end
    rawset(env.C_Timer, "NewTimer", NewTimer)
    rawset(env.C_Timer, "After", NewTimer)
    function world.RunTimers()
        while #world.Timers > 0 do
            local timer = table.remove(world.Timers, 1)
            if timer.Func then timer.Func(timer) end
        end
    end

    -- the settings, before the special categories are filled
    for _, categoryType in ipairs({ "Summary", "WatchList", "CurrentZone", "SelectedZone", "SearchResults", "TrackingAchievements", "Excluded", "Uncategorized" }) do
        for index in ipairs(addon.TabsOrder) do addon.Settings.SetEntry("categories.shownOnTab", categoryType, index, true) end
    end
    addon.Settings.Set("categories.trackingAchievements.doLoad", true)
    addon.Settings.Set("searchBox.showAllResultsInCategory", true)
    addon.Settings.Set("summary.numAchievements", 5) -- as many as the game's own five: a full list is what the Summary keeps until an earn
    addon.Settings.Set("categories.excluded.show", true)
    if options.Filters then options.Filters(world) end

    local errors = #ctx.Errors
    addon.Data.TemporaryObtainable:Load()
    addon.Data:RegisterEndOfLoadTasks(0)
    local groups = addon.Data.TasksGroups
    while #groups > 0 do
        for _, task in ipairs(table.remove(groups)) do
            local ok, err = pcall(function()
                if type(task) == "function" then task() else task[1](unpack(task, 2, #task)) end
            end)
            if not ok then Problem(client .. ": end-of-load task: " .. tostring(err)) end
        end
    end
    for i = errors + 1, #ctx.Errors do Problem(client .. ": " .. ctx.Errors[i]) end
    assert(addon.LoadState.AreSpecialCategoriesLoaded() and addon.LoadState.IsCacheBuilt(), "the end of the load did not finish")
    world.Timers = {}
    world.ErrorsBefore = #ctx.Errors
    return world
end

-- [[ The window ]] --

local function Nothing() end

-- A stand-in that answers every field and call with itself, for what a bar or a text is told to look like
local function Anything()
    local mt, thing = {}, nil
    thing = setmetatable({}, mt)
    mt.__index = function() return thing end
    mt.__call = function() return thing end
    local zero = function() return 0 end
    mt.__add, mt.__sub, mt.__mul, mt.__div, mt.__unm = zero, zero, zero, zero, zero
    return thing
end

-- A frame of the window: whether the window is open is the window's Shown
local function MakeFrame(window, mixin)
    local function Visible(frame) return window.Shown and frame.shown end
    local frame = { shown = false }
    for key, value in next, mixin or {} do frame[key] = value end
    function frame:IsShown() return self.shown end
    function frame:IsVisible() return Visible(self) end
    function frame:SetShown(shown)
        local before = Visible(self)
        self.shown = shown and true or false
        local after = Visible(self)
        if after and not before and self.OnShow then self:OnShow() end
        if before and not after and self.OnHide then self:OnHide() end
    end
    function frame:Show() self:SetShown(true) end
    function frame:Hide() self:SetShown(false) end
    frame.SetPoint, frame.SetRightPoint = Nothing, Nothing
    frame.GetWidth, frame.GetBottom = function() return 0 end, function() return 0 end
    return frame
end

local function NewScrollBox()
    local box = { ScrollToElementData = Nothing, SetScrollPercentage = Nothing, RecalculateDerivedExtent = Nothing,
        GetScrollPercentage = function() return 0 end, FindFrameElementDataIndex = Nothing, rows = {} }
    -- a row keeps what it was drawn with (KrowiAF_CategoryButtonMixin:SetCategory), whatever its category counts later
    function box:SetDataProvider(provider)
        self.provider, self.rows = provider, {}
        for _, element in ipairs(provider.elements) do
            self.rows[element] = { NumOfAch = element.NumOfAch, NumOfCompAch = element.NumOfCompAch, NumOfNotObtAch = element.NumOfNotObtAch,
                NumOfFutureAch = element.NumOfFutureAch, ShowCollapseIcon = element.ShowCollapseIcon, Merged = element.Merged }
        end
    end
    function box:FindFrame(element) return self.rows[element] end
    function box:GetDataProvider() return self.provider end
    return box
end

-- Makes frame the part of that name of an addon's window, as the window's own frames are (Gui/Windows.lua, AddPart); state is
-- nil on a build from before the windows
local function AsPart(state, name, frame)
    if state then
        rawset(frame, "Window", state)
        state[name] = frame
    end
    return frame
end

-- Makes frame a part of today's window and gives it the global name it has in the game: a build from before
-- docs/work/2026-12-27-window-same-rules, step 4, finds it by that name
function model.TodaysPart(world, name, globalName, frame)
    rawset(world.env, globalName, frame)
    local windows = rawget(world.addon, "Windows")
    return AsPart(windows and windows.Today, name, frame)
end

function model.OpenWindow(world)
    local env, addon = world.env, world.addon
    local window = { Shown = false }
    local frames = {}

    local function NewFrame(name, mixin)
        local frame = model.TodaysPart(world, name, "KrowiAF_" .. name, MakeFrame(window, mixin))
        frames[#frames + 1] = frame
        return frame
    end
    rawset(env, "CreateDataProvider", function()
        local provider = { elements = {} }
        function provider:Insert(element) self.elements[#self.elements + 1] = element end
        function provider:ForEach(func) for _, element in ipairs(self.elements) do func(element) end end
        function provider:FindIndex(element) for index, e in ipairs(self.elements) do if e == element then return index end end end
        return provider
    end)
    local achievementFrame = Anything()
    rawset(achievementFrame, "IsShown", function() return window.Shown end)
    rawset(env, "AchievementFrame", achievementFrame)

    local categoriesFrame = NewFrame("CategoriesFrame", env.KrowiAF_CategoriesFrameMixin)
    categoriesFrame.SetRightPoint = Nothing
    categoriesFrame.ScrollBox = NewScrollBox()
    local achievementsFrame = NewFrame("AchievementsFrame", env.KrowiAF_AchievementsFrameMixin)
    achievementsFrame.ScrollBox = NewScrollBox()
    achievementsFrame.ScrollView = { GetFrames = function() return {} end }
    achievementsFrame.Text = { shown = false, SetText = function(self, text) self.text = text end, Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end }
    achievementsFrame.SelectionBehavior = {
        SelectElementData = function(_, achievement) world.Selection.Tab().SelectedAchievement = achievement end,
        ToggleSelect = function(self, row) self:SelectElementData(row.Achievement) end,
        ClearSelections = Nothing,
    }
    model.TodaysPart(world, "Objectives", "KrowiAF_AchievementsObjectives", Anything())
    local summaryFrame = NewFrame("SummaryFrame", env.KrowiAF_SummaryFrameMixin)
    summaryFrame.Categories = Anything()
    summaryFrame.TotalStatusBar = Anything()
    summaryFrame.bars, summaryFrame.StatusBars = {}, {}
    function summaryFrame:GetAndAlignStatusBar(index)
        local bar = Anything()
        rawset(bar, "Button", {})
        rawset(bar, "Hide", function() rawset(bar, "shown", false) end)
        rawset(bar, "Show", function() rawset(bar, "shown", true) end)
        rawset(bar, "IsShown", function() return rawget(bar, "shown") == true end)
        self.bars[index], self.StatusBars[index], self.numBars = bar, bar, index
        return bar
    end
    summaryFrame.AchievementsFrame = { ScrollBox = NewScrollBox(), Update = function(self, list)
        local provider = env.CreateDataProvider()
        summaryFrame.latest = {}
        for i, id in ipairs(list or {}) do
            summaryFrame.latest[i] = id
            provider:Insert({ Id = id })
        end
        self.ScrollBox:SetDataProvider(provider)
        return 0
    end }
    rawset(env, "AchievementFrame_ShowSubFrame", function(...)
        for _, frame in ipairs(frames) do
            local show = false
            for i = 1, select("#", ...) do show = show or select(i, ...) == frame end
            frame:SetShown(show)
        end
    end)

    for _, frame in ipairs(frames) do addon.Changes.Listen(frame) end -- their OnLoad

    local buttons = {}
    for _, name in ipairs(addon.TabsOrder) do
        local tab = addon.Tabs[name]
        local button = {}
        for key, value in next, env.KrowiAF_AchievementFrameTabMixin do button[key] = value end
        button.Index, button.Categories = name, tab.Categories
        button.FramesToShow = { categoriesFrame }
        buttons[name], tab.Button = button, button
        world.Selection.Tab(name).SelectedCategory = tab.Categories and tab.Categories[1]
    end

    function window.Open()
        if window.Shown then return end
        window.Shown = true
        for _, frame in ipairs(frames) do if frame.shown and frame.OnShow then frame:OnShow() end end
    end
    function window.Close()
        if not window.Shown then return end
        window.Shown = false
        for _, frame in ipairs(frames) do if frame.shown and frame.OnHide then frame:OnHide() end end
    end
    function window.Tab(name) -- AchievementFrameTabButtonFactory's Base_OnClick
        window.Open()
        local button = buttons[name]
        local categories = button:GetCategories()
        local tab = world.Selection.Tab(name)
        if categories and not tab.SelectedCategory then tab.SelectedCategory = categories[1] end
        world.Selection.SetOpen(name)
        button:ShowSubFrames()
    end
    function addon.Gui:ToggleAchievementFrame(_, tabName)
        window.Open()
        if self.SelectedTab ~= buttons[tabName] then window.Tab(tabName) end
    end
    window.Selection = world.Selection
    window.Buttons, window.CategoriesFrame, window.AchievementsFrame, window.SummaryFrame = buttons, categoriesFrame, achievementsFrame, summaryFrame
    world.Window = window
    return window
end

-- [[ Another window ]] --

-- What Blizzard's templates and the game answer while a window's frames are made, there only for load()
local function WithTemplates(env, window, load)
    local game = {
        CreateFrame = function() -- keeps its scripts, so a scenario can click it
            local frame = Anything()
            rawset(frame, "SetScript", function(self, name, script) rawset(self, name, script) end)
            return frame
        end,
        CreateAnchor = Nothing,
        AchievementFrame_ForceUpdate = Nothing,
        hooksecurefunc = Nothing,
        SelectionBehaviorFlags = {},
        SelectionBehaviorMixin = { Event = {} },
        CreateScrollBoxListLinearView = function()
            local view = Anything()
            rawset(view, "SetElementFactory", function(self, factory) rawset(self, "factory", factory) end)
            rawset(view, "SetElementInitializer", function(self, _, initialize) rawset(self, "initialize", initialize) end)
            rawset(view, "GetFrames", function() return {} end)
            return view
        end,
        ScrollUtil = {
            InitScrollBoxListWithScrollBar = Nothing, AddResizableChildrenBehavior = Nothing, AddManagedScrollBarVisibilityBehavior = Nothing,
            -- one row selected at a time, told as Blizzard's behaviour tells it; what is selected is kept per window here,
            -- the mark on the achievement is a step of its own (step 8 of docs/work/2026-12-25-facts-progress-results)
            AddSelectionBehavior = function()
                local behavior = {}
                function behavior:RegisterCallback(_, callback, owner) self.callback, self.owner = callback, owner end
                function behavior:SelectElementData(element)
                    self:ClearSelections()
                    window.Selected.Achievement, element.selected = element, true
                    self.callback(self.owner, element, true)
                end
                function behavior:ToggleSelect(row) self:SelectElementData(row.Achievement) end
                function behavior:ClearSelections()
                    local element = window.Selected.Achievement
                    if not element then return end
                    window.Selected.Achievement, element.selected = nil, false
                    self.callback(self.owner, element, false)
                end
                return behavior
            end
        }
    }
    local before = {}
    for name, value in next, game do before[name] = rawget(env, name) rawset(env, name, value) end
    local ok, problem = pcall(load)
    for name in next, game do rawset(env, name, before[name]) end
    assert(ok, problem)
end
-- One more window next to the first, open, for the windows suite of run-tests.lua (docs/work/2026-12-27-window-same-rules):
-- the same mixins with their own OnLoad, on stand-ins of its own, and no global name, so nothing of the first is replaced
-- and what one does to the other goes through the addon. Its rows are drawn by the list's own initializer (DrawRow).
function model.AnotherWindow(world)
    local env, addon = world.env, world.addon
    local window = { Shown = true, Selected = {} }
    local categories, achievements, summary = MakeFrame(window, env.KrowiAF_CategoriesFrameMixin), MakeFrame(window, env.KrowiAF_AchievementsFrameMixin),
        MakeFrame(window, env.KrowiAF_SummaryFrameMixin)
    window.CategoriesFrame, window.AchievementsFrame, window.SummaryFrame = categories, achievements, summary
    window.State = addon.Windows.New(function() window.Draw() end, function(_, name)
        if not window.State.Tab or window.State.Tab.Name ~= name then window.Tab(name) end
    end)
    AsPart(window.State, "CategoriesFrame", categories)
    AsPart(window.State, "AchievementsFrame", achievements)
    AsPart(window.State, "SummaryFrame", summary)
    AsPart(window.State, "Objectives", Anything())

    categories.ScrollBox, categories.ScrollBar = NewScrollBox(), {}
    achievements.ScrollBox, achievements.ScrollBar = NewScrollBox(), {}
    achievements.Text = { SetText = Nothing, Show = Nothing, Hide = Nothing }
    summary.Categories = Anything()
    summary.AchievementsFrame = { ScrollBox = NewScrollBox(), ScrollBar = {}, Update = function() return 0 end }
    local lib = addon.ProgressBarLib
    local getNew = lib.GetNew
    lib.GetNew = function()
        local bar = Anything()
        rawset(bar, "GetName", function() return "Bar" end)
        rawset(bar, "Fill", {})
        return bar
    end
    WithTemplates(env, window, function()
        categories:OnLoad()
        achievements:OnLoad()
        summary:OnLoad()
        window.Bar = summary:GetStatusBar(1)
    end)
    lib.GetNew = getNew
    achievements.DummyFrame = { CollapsedHeight = 0 }
    achievements.ScrollBox.FindFrame = Nothing -- the selected row is out of view

    function window.Draw()
        categories:Update()
        achievements:ForceUpdate()
    end
    -- what a click on a tab of its own does; the window has no tab buttons
    function window.Tab(name)
        window.State:OpenTab(name)
        categories.shown, achievements.shown = true, true
        window.Draw()
    end
    -- A row of its achievement list, drawn for the achievement as the scroll box does
    function window.DrawRow(achievement)
        local row = { Update = Nothing, Achievement = achievement }
        achievements.ScrollView.factory(function(_, initialize) initialize(row, achievement) end, achievement)
        return row
    end
    -- the same for a button of its category list, a row of its Summary's latest achievements and one of its search results
    function window.DrawCategory(category)
        local button = { Category = category, SetCategory = Nothing }
        categories.ScrollView.initialize(button, category)
        return button
    end
    local latest = model.SmallList(world, summary)
    function window.DrawLatest(achievement)
        local row = { Achievement = achievement, Update = Nothing }
        latest.ScrollView.initialize(row, achievement)
        return row
    end
    AsPart(window.State, "SearchBox", model.SearchBox(world))
    function window.DrawResult(achievement)
        local row = { Achievement = achievement, SetAchievement = Nothing }
        window.State.SearchBox.ResultsFrame.ScrollView.initialize(row, achievement)
        return row
    end
    return window
end

-- A search box with the real results frame, which it makes in the game (LoadResultsFrame), and its previews
function model.SearchBox(world)
    local box = { Results = {}, GetText = function() return "query" end, ClearFocus = Nothing }
    local results = MakeFrame({ Shown = true }, world.env.KrowiAF_SearchResultsFrameMixin)
    results.ScrollBox, results.ScrollBar = NewScrollBox(), {}
    WithTemplates(world.env, {}, function() results:OnLoad() end)
    box.ResultsFrame, results.SearchBox = results, box
    box.PreviewContainer = { GetParent = function() return box end, Hide = Nothing }
    return box
end

-- A small list as the Summary and the calendar have one: the real light list on a border and a text that know whether
-- they are shown, on the frame it stands on. DrawRow says what the list asks of a row it draws
function model.SmallList(world, parent)
    local list = MakeFrame({ Shown = true }, world.env.KrowiAF_AchievementsFrameLightMixin)
    list.Border, list.EmptyText = MakeFrame({ Shown = true }), MakeFrame({ Shown = true })
    list.ScrollBox, list.ScrollBar = NewScrollBox(), {}
    list.GetHeight = function() return 100 end
    list.GetParent = function() return parent or {} end
    WithTemplates(world.env, {}, function() list:OnLoad() end)
    list.DummyFrame = { CollapsedHeight = 50 }
    function list.DrawRow(achievement)
        local refreshed
        list.ScrollView.initialize({ Update = function(_, _, refresh) refreshed = refresh or false end }, achievement)
        return refreshed
    end
    return list
end

model.Nothing, model.Anything = Nothing, Anything

return model