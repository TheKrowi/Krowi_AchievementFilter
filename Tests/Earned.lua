local addonName, addon = ...
addon.Tests.Earned = {}
local earned = addon.Tests.Earned

-- What the achievement window recounts when an achievement is earned and the window is then opened on it, the way a
-- click on the achievement's toast does (docs/work/2026-10-25-toast-script-too-long). Blizzard's toast calls
-- AchievementFrame_SelectAchievement, the addon's replacement in Gui/BlizzardOverrides.lua, which selects the
-- achievement through KrowiAF_SelectAchievementFromID (Api/API.lua). An earn used to set one window-wide flag
-- (Data/AchievementCache.lua), and the categories frame's next OnShow recounted every top-level category of the tab it
-- showed: the 7149 rows of the Retail Expansions tab in one script, which the game stopped in combat with "script ran
-- too long". The categories frame recounts per top-level category (GetDisplayCategories in CategoriesFrameMixin.lua),
-- so a scenario records which top-level categories GetAchievementNumbers ran on. It simulates an earn (Earn below)
-- and saves nothing.
-- Recount labels: "whole tab" when every top-level category of the tab that the earn cannot change was recounted,
-- "earned only" when none of those was and the earned achievement's own one was, "none" when neither, and "partly n/m"
-- otherwise. The earn can change the top-level categories above every place the achievement is listed, and the flexible
-- ones (Current Zone, Watch List, ...). Labels, not counts, so the game and
-- headless lines agree while the special categories the options enable differ; the counts go to the observations.
-- The same scenarios run in game (/kaftest earned) against the real window and headlessly
-- (.claude/tools/headless/run-tests.lua) on the real data load, with a model of the window's tab switching.

earned.Achievement = 862 -- Explore Hellfire Peninsula: Expansions > The Burning Crusade > Zones on both clients
earned.EventsAchievement = 605 -- a Lunar Festival achievement: Events > Holidays on both clients

-- Recorded / Target, RecordedClassic / TargetClassic where the clients differ. Each scenario starts with the tabs it uses
-- recounted and showing the earned achievement's top-level category, not the Summary: a shown Summary refreshes on an
-- earn too (KrowiAF_SummaryFrameMixin:OnShow), which earn-select-summary covers. GameOnly: the headless model has no
-- Summary frame, so only the game runs it.
-- Before the fix (verified in game on Retail 12.1.5 and headlessly on both clients, 2026-10-25) the earn scenarios gave
-- "whole tab", earn-other-tab "not recounted" and select-empty-category "selected, whole tab". Since then an earn marks
-- only the top-level categories it can change (addon.MarkEarnedInWindow, category:MarkCountsDirty).
earned.Scenarios = {
    -- Expansions drawn, window closed, 862 earned, then selected as the toast does
    {Name = "earn-select-closed", Recorded = "earned only, selected", Target = "earned only, selected"},
    -- the same with the Expansions Summary selected when the window closed; the before-run (Retail 12.1.5, 2026-10-25)
    -- validated 20686 rows in 273 ms here, out of combat: the Summary's earn refresh recounted the tab a second time
    -- (Update(true) in SummaryFrameMixin.lua)
    {Name = "earn-select-summary", GameOnly = true, Recorded = "earned only, selected", Target = "earned only, selected"},
    -- the window open on Expansions when 862 is earned: the categories frame's refresh one second later
    {Name = "earn-window-open", Recorded = "earned only", Target = "earned only"},
    -- Events and Expansions drawn, window closed, 605 earned, opened on Expansions, then switched to Events: is the
    -- top-level category that holds 605 recounted?
    {Name = "earn-other-tab", Recorded = "recounted", Target = "recounted"},
    -- after selecting 862, every Expansions category is shown when its parent is on the selected category's path and
    -- expanded when it is on the path itself; a guard, held before and after ExpandToCategory became one walk
    {Name = "expand-path-state", Recorded = "matches path rule", Target = "matches path rule"},
    -- every Expansions achievement filtered out, then 862's category selected: is it listed and selected, and what was
    -- recounted on the way?
    {Name = "select-empty-category", Recorded = "selected, none", Target = "selected, none"},
    -- Expansions drawn with Merge Small Categories on, the Events tab open, the threshold lowered, then an achievement of
    -- a small category that merges no more selected: does the category that opens list it? The merge was read before the
    -- recount that undid it (code review of docs/work/2026-12-26-one-place-that-counts: "not selected")
    {Name = "select-unmerged", Recorded = "selected", Target = "selected"},
    -- three frames of a test listen, as those of two windows would: two shown, of which the first errors, and one hidden;
    -- two earns, then the wait ends (docs/work/2026-12-26-change-signal-earn). Until then the first window that showed
    -- took the one mark, and the second stayed old
    -- the same frames all hidden: an earn and a filter start no timer
    {Name = "earn-none-shown", Recorded = "no wait", Target = "no wait"},
    -- a frame that follows an earn and an order, and one that follows an earn: an earn, then another order before its wait
    -- ends, draws both at once and the end of the wait nothing more; an order alone draws the first
    {Name = "earn-then-order", Recorded = "at the order 1 and 1, after the wait 1 and 1, another order 2 and 1", Target = "at the order 1 and 1, after the wait 1 and 1, another order 2 and 1"},
    {Name = "earn-two-windows", Recorded = "first 1, second 1, hidden 0 and missed, again 1", Target = "first 1, second 1, hidden 0 and missed, again 1"},
    -- 862 earned with the window closed, then selected: every Expansions top-level category's counts match a full
    -- recount afterwards. Headlessly the earn really completes 862 (env.SetCompleted), so a place the earn does not mark
    -- shows as a difference; the game cannot complete it, so there the counts only have to stay as they were
    {Name = "earn-counts-match", Recorded = "match", Target = "match"},
    -- the window open on Expansions, its counts made before every achievement was filtered out, as an earn leaves the
    -- counts of a category whose last shown achievement it was; 862 then earned and selected within the second before
    -- the window's earn refresh (code review of 2026-10-25). KrowiAF_SelectCategory read the stale count, then the
    -- recount of the marked top-level category in between changed it, and resetting the always visible marks raised
    -- "attempt to index local 'alwaysVisibleCache'"; it now recounts a marked top-level category first
    {Name = "earn-select-open-hidden", Recorded = "selected", Target = "selected"},
    -- the window opened, as Y does, in the first seconds after a login or reload (docs/work/2026-11-13-window-before-data):
    -- the tabs' categories are loaded (Api/CategoryDataApi.lua) but the special categories are not, since
    -- addon.SpecialCategories:Load runs at the end of the data load (Data/Data.lua RegisterEndOfLoadTasks). The categories
    -- frame's OnShow runs its Update; the scenario calls that Update itself, since in game an error in a script the
    -- frame's Show runs goes to the error handler, not to the caller (seen 2026-11-13: an open through the toggle got
    -- "opened" and a BugGrabber row)
    -- Before the fix (headless on both clients and in game on Retail 12.1.5, 2026-11-13) both gave "error"
    {Name = "open-during-data-load", Recorded = "updated", Target = "updated"},
    -- the Open Current Zone key binding (Bindings.xml) pressed in the same seconds, and the chat line it says; silent until
    -- docs/work/2026-12-06-early-categories (Krowi's decision 2: "try again", as the map button and "Show all results")
    {Name = "current-zone-key-during-data-load", Recorded = "nothing selected, line try again", Target = "nothing selected, line try again"},
    -- the window drawn in that gap, then the end of the load (addon.Data.RecountAfterLoad): do Expansions' top-level
    -- counts match a full recount? Headlessly 862 is completed after the gap's counts, standing for what the load still
    -- changes (the excluded achievements, the cache); the game cannot, so there the counts only have to stay. Code review
    -- of the fix: once the gap's update no longer raised, its counts were kept after the load ("differ in 1" headless)
    {Name = "counts-after-data-load", Recorded = "match", Target = "match"},
    -- 862 watched, and 862 excluded, in the same first seconds, before the special categories exist
    -- (docs/work/2026-12-04-early-login-reads): the choice is saved, and a chat line says it shows once loaded (Krowi's
    -- decisions 2 and 3); the saved choice is put back afterwards. Before the fix both raised ("error")
    {Name = "watch-during-data-load", Recorded = "saved, line shows once loaded", Target = "saved, line shows once loaded"},
    {Name = "exclude-during-data-load", Recorded = "saved, line shows once loaded", Target = "saved, line shows once loaded"},
    -- last: no scenario before it leaves a redraw on its way, for which the next earn, also one of the next suite, would wait
    {Name = "earn-nothing-waiting", Recorded = "one wait", Target = "one wait"}
}

-- [[ How the window hears of an earn ]] --
-- The only places of this suite that name it; the scenarios call these and look at what was recounted and shown

-- What the game's event tells the window, without saving an earn that did not happen
local function Earn(achievementId)
    addon.MarkEarnedInWindow(achievementId)
end

-- The same with the open window's refresh at once instead of a second later
local function EarnAndRefresh(achievementId)
    local wait = addon.Changes.Wait
    addon.Changes.Wait = function(_, redraw) redraw() end
    local ok, problem = pcall(Earn, achievementId)
    addon.Changes.Wait = wait
    if not ok then
        error(problem, 0)
    end
end

-- "raised at <file> line <n>: <message>": an observation in the "<file>:<n>: " form would read as a failing scenario to
-- the unit-tests lint rule, which parses run-tests.lua -check output
local function DescribeError(problem)
    local file, line, message = tostring(problem):match("^(.-):(%d+): (.*)$")
    if not file then
        return "raised: " .. tostring(problem)
    end
    return ("raised at %s line %s: %s"):format(file, line, message)
end

local function TopLevel(category)
    return category:GetTopLevel()
end

-- Runs call(...) with both counters on and puts the real functions back, also when the call raises
local recounted, rows = {}, 0
local function Count(call, ...)
    wipe(recounted)
    rows = 0
    local class, getRow = addon.Objects.Category, addon.GetAchievementNumbers
    local getNumbers = class.GetAchievementNumbers
    class.GetAchievementNumbers = function(self, ...)
        if self.Parent and self.Parent.TabName then
            recounted[self] = true
        end
        return getNumbers(self, ...)
    end
    addon.GetAchievementNumbers = function(...)
        rows = rows + 1
        return getRow(...)
    end
    local ok, result = pcall(call, ...)
    class.GetAchievementNumbers, addon.GetAchievementNumbers = getNumbers, getRow
    if not ok then
        error(result, 0)
    end
    return result
end

local function AddPlaces(set, achievement)
    if achievement.Category then
        set[TopLevel(achievement.Category)] = true
    end
    for _, key in next, {"MoreCategories", "WatchListCategories", "ExcludedCategories"} do
        for _, category in next, achievement[key] or {} do
            set[TopLevel(category)] = true
        end
    end
end

-- The top-level categories an earn of this achievement can change; the counts ignore collapse series, so the next
-- achievement in a series is not among them
local function EarnSet(achievement)
    local set = {}
    AddPlaces(set, achievement)
    for _, tab in next, addon.Tabs do
        for _, category in next, tab.Categories or {} do
            if category.HasFlexibleData then
                set[category] = true
            end
        end
    end
    return set
end

local function RecountLabel(tabName, set, own)
    local others, othersRecounted = 0, 0
    for _, category in next, addon.Tabs[tabName].Categories do
        if not set[category] then
            others = others + 1
            if recounted[category] then
                othersRecounted = othersRecounted + 1
            end
        end
    end
    if others > 0 and othersRecounted == others then
        return "whole tab"
    end
    if othersRecounted > 0 then
        return ("partly %d/%d"):format(othersRecounted, others)
    end
    return own and recounted[own] and "earned only" or "none"
end

local function OpenTab(tabName)
    KrowiAF_ToggleAchievementFrame(addonName, tabName, nil, true)
end

-- The tab shown on the given category (the earned achievement's top-level one unless told otherwise), with every
-- top-level category counted
local function Fresh(achievementId, category)
    local achievement = addon.Data.Achievements[achievementId]
    KrowiAF_SelectCategory(category or TopLevel(achievement.Category))
    KrowiAF_CategoriesFrame:Update(true)
    return achievement
end

local function Summary(tabName)
    for _, category in next, addon.Tabs[tabName].Categories do
        if category.IsSummary then
            return category
        end
    end
end

-- With every achievement filtered out, an always visible Summary keeps the tab's list from coming out empty, which makes
-- the categories frame redraw itself until the stack overflows (spec.md, Found on the way)
local noSummary = "the Expansions tab's Summary is off (Options > Layout > Summary), and the list would come out empty"
local function SummaryShown(tabName)
    local summary = Summary(tabName)
    return summary ~= nil and summary.AlwaysVisible
end

-- Runs call() with every achievement of the selected tab filtered out, then puts the filters back and recounts
local function AllFilteredOut(call)
    local completion = addon.Tabs[addon.Gui.SelectedTab.Index].Filters.Completion
    local completed, notCompleted = completion.Completed, completion.NotCompleted
    completion.Completed, completion.NotCompleted = false, false
    local ok, result = pcall(call)
    completion.Completed, completion.NotCompleted = completed, notCompleted
    KrowiAF_CategoriesFrame:Update(true)
    if not ok then
        error(result, 0)
    end
    return result
end

local function Selected(achievement)
    local category = addon.Gui.SelectedTab and addon.Gui.SelectedTab.SelectedCategory
    for _, key in next, {"Achievements", "MergedAchievements"} do
        for _, listed in next, category and category[key] or {} do
            if listed == achievement then
                return true
            end
        end
    end
    return false
end

-- env: IsRetail(), Setup() -> ok[, reason], CloseWindow(), Select(id) (the toast's call), Teardown(); in game only InGame
-- and Clock(), headlessly only SetCompleted(id, completed)
-- A step returns the line's result, or nil and why it could not run
local steps = {}

-- The window closed on the tab as Fresh left it, the achievement earned, then selected as its toast does
local function SelectAfterEarn(env, notes, name, achievement)
    env.CloseWindow()
    Earn(achievement.Id)
    local started = env.Clock and env.Clock()
    Count(env.Select, achievement.Id)
    tinsert(notes, ("%s: the select validated %d achievement rows"):format(name, rows))
    if started then
        tinsert(notes, ("%s: the select took %.1f ms"):format(name, env.Clock() - started))
    end
    local recount = RecountLabel("Expansions", EarnSet(achievement), TopLevel(achievement.Category))
    return recount .. ", " .. (Selected(achievement) and "selected" or "not selected")
end

steps["earn-select-closed"] = function(env, notes)
    return SelectAfterEarn(env, notes, "earn-select-closed", Fresh(earned.Achievement))
end

steps["earn-select-summary"] = function(env, notes)
    local summary = Summary("Expansions")
    if not (summary and summary.AlwaysVisible) then
        return nil, "the Expansions tab's Summary is off (Options > Layout > Summary)"
    end
    return SelectAfterEarn(env, notes, "earn-select-summary", Fresh(earned.Achievement, summary))
end

steps["earn-window-open"] = function()
    local achievement = Fresh(earned.Achievement)
    Count(EarnAndRefresh, achievement.Id)
    return RecountLabel("Expansions", EarnSet(achievement), TopLevel(achievement.Category))
end

-- A listener without a frame: shown while Shown is set, so once the step is over nothing is ever redrawn for it
local function FakeListener(redraw, ...)
    local fake = {Shown = true, Drawn = 0, ChangeKinds = {"Earned", ...}}
    function fake:IsVisible()
        return self.Shown
    end
    function fake:OnChanged()
        self.Drawn = self.Drawn + 1
        if redraw then
            redraw()
        end
    end
    addon.Changes.Listen(fake)
    return fake
end

earned.StoppedRedraw = "a redraw that stops"

steps["earn-two-windows"] = function(env)
    local waiting = {}
    local wait = addon.Changes.Wait
    addon.Changes.Wait = function(_, redraw) tinsert(waiting, redraw) end
    local function EndWait()
        for _, redraw in ipairs(waiting) do
            redraw()
        end
        wipe(waiting)
    end
    -- the error only headlessly: in game it would reach BugGrabber as one of the addon's own
    local failing, shown, hidden = FakeListener(not env.InGame and function() error(earned.StoppedRedraw) end), FakeListener(), FakeListener()
    hidden.Shown = false
    local ok, result = pcall(function()
        Earn(earned.Achievement)
        Earn(earned.Achievement)
        EndWait()
        local first = ("first %d, second %d, hidden %d and %s"):format(failing.Drawn, shown.Drawn, hidden.Drawn,
            addon.Changes.HasMissed(hidden, "Earned") and not addon.Changes.HasMissed(shown) and "missed" or "not told")
        failing.Drawn = 0
        Earn(earned.Achievement)
        EndWait()
        return ("%s, again %d"):format(first, failing.Drawn)
    end)
    addon.Changes.Wait = wait
    failing.Shown, shown.Shown = false, false
    if not ok then
        error(result, 0)
    end
    return result
end

steps["earn-then-order"] = function()
    local waiting = {}
    local wait = addon.Changes.Wait
    addon.Changes.Wait = function(_, redraw) tinsert(waiting, redraw) end
    local both, earns = FakeListener(nil, "Order"), FakeListener()
    local ok, result = pcall(function()
        Earn(earned.Achievement)
        addon.Changes.Fire("Order")
        local result = ("at the order %d and %d"):format(both.Drawn, earns.Drawn)
        for _, redraw in ipairs(waiting) do
            redraw()
        end
        result = ("%s, after the wait %d and %d"):format(result, both.Drawn, earns.Drawn)
        addon.Changes.Fire("Order")
        return ("%s, another order %d and %d"):format(result, both.Drawn, earns.Drawn)
    end)
    addon.Changes.Wait = wait
    both.Shown, earns.Shown = false, false
    if not ok then
        error(result, 0)
    end
    return result
end

steps["earn-none-shown"] = function(env)
    env.CloseWindow()
    local waits, wait = 0, addon.Changes.Wait
    addon.Changes.Wait = function() waits = waits + 1 end
    local ok, err = pcall(function()
        Earn(earned.Achievement)
        addon.Changes.Fire("Filters")
    end)
    addon.Changes.Wait = wait
    if not ok then
        error(err, 0)
    end
    return waits == 0 and "no wait" or waits .. " waits"
end

steps["earn-nothing-waiting"] = function()
    OpenTab("Expansions")
    local waiting = {}
    local wait = addon.Changes.Wait
    addon.Changes.Wait = function(_, redraw) tinsert(waiting, redraw) end
    local ok, problem = pcall(Earn, earned.Achievement)
    addon.Changes.Wait = wait
    for _, redraw in ipairs(waiting) do
        redraw()
    end
    if not ok then
        error(problem, 0)
    end
    return #waiting == 1 and "one wait" or #waiting .. " waits"
end

steps["earn-other-tab"] = function(env)
    local achievement = Fresh(earned.EventsAchievement)
    Fresh(earned.Achievement)
    env.CloseWindow()
    Earn(achievement.Id)
    OpenTab("Expansions")
    Count(OpenTab, "Events")
    return recounted[TopLevel(achievement.Category)] and "recounted" or "not recounted"
end

steps["expand-path-state"] = function(env, notes)
    Fresh(earned.Achievement)
    env.Select(earned.Achievement)
    local path = {}
    local tree = addon.Gui.SelectedTab.SelectedCategory:GetTree()
    for _, category in next, tree do
        path[category] = true
    end
    local total, mismatches = 0, 0
    local function Check(category)
        total = total + 1
        local shown, expanded = category.NotHidden and true or false, category.NotCollapsed and true or false
        if shown ~= (path[category.Parent] or false) or expanded ~= (path[category] or false) then
            mismatches = mismatches + 1
        end
        for _, child in next, category.Children or {} do
            Check(child)
        end
    end
    for _, category in next, addon.Tabs.Expansions.Categories do
        Check(category)
    end
    tinsert(notes, ("expand-path-state: %d categories checked, %d on the path"):format(total, #tree))
    return mismatches == 0 and "matches path rule" or ("differs in %d of %d"):format(mismatches, total)
end

-- An achievement below category that is listed in a merged category with at least two shown ones
local function FindMerged(category, filters)
    if category.Merged and not category.HasFlexibleData then
        local shown, found = 0, nil
        for _, achievement in next, category.Achievements or {} do
            if achievement.Category == category and not achievement.MoreCategories and addon.Filters.Validate(filters, achievement) == 1 then
                shown, found = shown + 1, achievement
            end
        end
        if shown >= 2 then
            return found
        end
    end
    for _, child in next, category.Children or {} do
        local found = FindMerged(child, filters)
        if found then
            return found
        end
    end
end

steps["select-unmerged"] = function(env, notes)
    local profile, key = addon.Settings.GetObject("filters"), "categories.mergeSmallThreshold"
    local merge, threshold = profile.MergeSmallCategories, addon.Settings.Get(key)
    local ok, result, reason = pcall(function()
        profile.MergeSmallCategories = true
        addon.Settings.Set(key, 10)
        Fresh(earned.Achievement)
        local achievement
        for _, category in next, addon.Tabs.Expansions.Categories do
            achievement = achievement or FindMerged(category, addon.Tabs.Expansions.Filters)
        end
        if not achievement then
            return nil, "no merged category with two shown achievements under these filters"
        end
        tinsert(notes, ("select-unmerged: achievement %d"):format(achievement.Id))
        OpenTab("Events")
        addon.Settings.Set(key, 2)
        addon.Counts.AllChanged() -- as the option does (Options/Layout.lua), which the headless run does not load
        env.Select(achievement.Id)
        return Selected(achievement) and "selected" or "not selected"
    end)
    profile.MergeSmallCategories = merge
    addon.Settings.Set(key, threshold)
    addon.Counts.AllChanged()
    KrowiAF_CategoriesFrame:Update()
    if not ok then
        error(result, 0)
    end
    return result, reason
end

steps["select-empty-category"] = function()
    if not SummaryShown("Expansions") then
        return nil, noSummary
    end
    local achievement = Fresh(earned.Achievement)
    return AllFilteredOut(function()
        KrowiAF_CategoriesFrame:Update(true)
        local category = Count(KrowiAF_SelectCategory, achievement.Category)
        local dataProvider = KrowiAF_CategoriesFrame.ScrollBox:GetDataProvider()
        local shown = dataProvider ~= nil and dataProvider:FindIndex(category) ~= nil
        local selected = addon.Gui.SelectedTab.SelectedCategory == category
        local state = (shown and selected) and "selected" or (shown and "shown, not selected" or "not shown")
        return state .. ", " .. RecountLabel("Expansions", {}, nil)
    end)
end

steps["earn-select-open-hidden"] = function(env)
    if not SummaryShown("Expansions") then
        return nil, noSummary
    end
    local achievement = Fresh(earned.Achievement)
    return AllFilteredOut(function()
        Earn(achievement.Id)
        env.Select(achievement.Id)
        return Selected(achievement) and "selected" or "not selected"
    end)
end

steps["earn-counts-match"] = function(env, notes)
    local achievement = addon.Data.Achievements[earned.Achievement]
    local topLevel = TopLevel(achievement.Category)
    if env.SetCompleted then
        env.SetCompleted(achievement.Id, false)
    end
    Fresh(achievement.Id)
    local completedBefore = topLevel.NumOfCompAch
    env.CloseWindow()
    if env.SetCompleted then
        env.SetCompleted(achievement.Id, true)
    end
    Earn(achievement.Id)
    env.Select(achievement.Id)
    local counts = {}
    for _, category in next, addon.Tabs.Expansions.Categories do
        counts[category] = {category.NumOfAch, category.NumOfCompAch, category.NumOfNotObtAch, category.NumOfFutureAch}
    end
    tinsert(notes, ("earn-counts-match: %s went from %s to %s completed"):format(tostring(topLevel.Name), tostring(completedBefore), tostring(topLevel.NumOfCompAch)))
    KrowiAF_CategoriesFrame:Update(true)
    local differ = 0
    for category, before in next, counts do
        if before[1] ~= category.NumOfAch or before[2] ~= category.NumOfCompAch or before[3] ~= category.NumOfNotObtAch or before[4] ~= category.NumOfFutureAch then
            differ = differ + 1
        end
    end
    return differ == 0 and "match" or ("differ in %d"):format(differ)
end

-- Runs call(...) as in the data load's gap: the special categories not loaded (Data/LoadState.lua) and no Current Zone
-- list yet, both put back afterwards, also when it raises
local function DuringDataLoad(notes, name, call, ...)
    local currentZone = addon.SpecialCategories.CurrentZone
    addon.SpecialCategories.CurrentZone = nil
    local ok, problem = addon.LoadState.WithSpecialCategoriesNotLoaded(call, ...)
    addon.SpecialCategories.CurrentZone = currentZone
    if not ok then
        tinsert(notes, name .. " " .. DescribeError(problem))
    end
    return ok
end

steps["open-during-data-load"] = function(_, notes)
    Fresh(earned.Achievement)
    if not DuringDataLoad(notes, "open-during-data-load", KrowiAF_CategoriesFrame.Update, KrowiAF_CategoriesFrame) then
        return "error"
    end
    return "updated"
end

steps["current-zone-key-during-data-load"] = function(_, notes)
    Fresh(earned.Achievement)
    local selectedBefore = addon.Gui.SelectedTab.SelectedCategory
    local loadState, said = addon.LoadState, nil
    local stillLoading = loadState.StillLoading
    loadState.StillLoading = function(text) said = text end
    local ok = DuringDataLoad(notes, "current-zone-key-during-data-load", KrowiAF_OpenCurrentZone, true)
    loadState.StillLoading = stillLoading
    if not ok then
        return "error"
    end
    local line = said == nil and "none" or said == addon.L["Still loading try again"] and "try again" or "other"
    local selected = addon.Gui.SelectedTab.SelectedCategory == selectedBefore and "nothing selected" or "selected " .. tostring(addon.Gui.SelectedTab.SelectedCategory and addon.Gui.SelectedTab.SelectedCategory.Name)
    return ("%s, line %s"):format(selected, line)
end

steps["counts-after-data-load"] = function(env, notes)
    local achievement = addon.Data.Achievements[earned.Achievement]
    if env.SetCompleted then
        env.SetCompleted(achievement.Id, false)
    end
    Fresh(achievement.Id)
    if not DuringDataLoad(notes, "counts-after-data-load", KrowiAF_CategoriesFrame.Update, KrowiAF_CategoriesFrame, true) then
        return "error"
    end
    if env.SetCompleted then
        env.SetCompleted(achievement.Id, true)
    end
    addon.Data.RecountAfterLoad()
    KrowiAF_CategoriesFrame:Update()
    local counts = {}
    for _, category in next, addon.Tabs.Expansions.Categories do
        counts[category] = {category.NumOfAch, category.NumOfCompAch, category.NumOfNotObtAch, category.NumOfFutureAch}
    end
    KrowiAF_CategoriesFrame:Update(true)
    local differ = 0
    for category, before in next, counts do
        if before[1] ~= category.NumOfAch or before[2] ~= category.NumOfCompAch or before[3] ~= category.NumOfNotObtAch or before[4] ~= category.NumOfFutureAch then
            differ = differ + 1
        end
    end
    return differ == 0 and "match" or ("differ in %d"):format(differ)
end

-- Runs call(achievement, false) as in the data load's gap: the special categories not loaded (Data/LoadState.lua) and
-- the list listName not there yet, both put back afterwards, also when it raises. Returns which chat line it said
-- ("shows once loaded", "try again", "none"), or nil when it raised
local function ChoiceDuringDataLoad(notes, name, listName, call, achievement)
    local loadState = addon.LoadState
    local list = addon.SpecialCategories[listName]
    addon.SpecialCategories[listName] = nil
    local said
    local stillLoading = loadState and loadState.StillLoading
    if loadState then
        loadState.StillLoading = function(text) said = text end
    end
    local ok, problem
    if loadState then
        ok, problem = loadState.WithSpecialCategoriesNotLoaded(call, achievement, false)
    else
        ok, problem = pcall(call, achievement, false)
    end
    if loadState then
        loadState.StillLoading = stillLoading
    end
    addon.SpecialCategories[listName] = list
    if not ok then
        tinsert(notes, name .. " " .. DescribeError(problem))
        return nil
    end
    if said == nil then
        return "none"
    end
    return said == addon.L["Still loading change shows in {list}"] and "shows once loaded" or said == addon.L["Still loading try again"] and "try again" or "other"
end

steps["watch-during-data-load"] = function(_, notes)
    local achievement = addon.Data.Achievements[earned.Achievement]
    if achievement.IsWatched then
        return nil, "862 is on the Watch List; unwatch it first"
    end
    local said = ChoiceDuringDataLoad(notes, "watch-during-data-load", "WatchList", addon.WatchAchievement, achievement)
    local saved = achievement.IsWatched
    achievement:ClearWatch() -- the saved choice back as it was
    if not said then
        return "error"
    end
    return ("%s, line %s"):format(saved and "saved" or "not saved", said)
end

steps["exclude-during-data-load"] = function(_, notes)
    local achievement = addon.Data.Achievements[earned.Achievement]
    if achievement.IsExcluded then
        return nil, "862 is excluded; include it first"
    end
    local said = ChoiceDuringDataLoad(notes, "exclude-during-data-load", "Excluded", addon.ExcludeAchievement, achievement)
    local saved = achievement.IsExcluded
    achievement:Include() -- the saved choice back as it was
    addon.SavedVariables.SavedData.ClearExcluded(true) -- only the empty table, as addon.IncludeAchievement does
    if not said then
        return "error"
    end
    return ("%s, line %s"):format(saved and "saved" or "not saved", said)
end

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line, GameOnly
local function RunScenario(env, observations, scenario, isRetail, ready, reason)
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    local status, targetMet, tail
    if not ready then
        status, tail = "SKIP", reason or "setup failed"
    else
        -- no forced show left over from a select that raised
        for _, id in next, {earned.Achievement, earned.EventsAchievement} do
            addon.Data.Achievements[id].AlwaysVisible = nil
        end
        local ok, got, skipped = pcall(steps[scenario.Name], env, observations)
        if not ok then
            tinsert(observations, scenario.Name .. " " .. DescribeError(got))
            got = "error"
        end
        if got == nil then
            status, tail = "SKIP", skipped
        else
            status = got == recorded and "PASS" or "FAIL"
            targetMet = got == target
            tail = ("got=[%s] target=[%s] %s"):format(got, target, targetMet and "met" or "open")
        end
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = scenario.GameOnly,
        Line = ("earned/%s: %s recorded=[%s] %s"):format(scenario.Name, status, recorded, tail)
    }
end

-- Runs a scenario and then the redraws its earns left waiting, instead of a second later in another scenario or suite,
-- whose own earn would wait for them
local function RunAndEndWaits(...)
    local waiting = {}
    local wait = addon.Changes.Wait
    addon.Changes.Wait = function(_, redraw) tinsert(waiting, redraw) end
    local ok, result = pcall(RunScenario, ...)
    addon.Changes.Wait = wait
    for _, redraw in ipairs(waiting) do
        redraw()
    end
    if not ok then
        error(result, 0)
    end
    return result
end

function earned.Run(env, observations)
    local results = {}
    local isRetail = env.IsRetail()
    local ready, reason = env.Setup()
    for _, scenario in ipairs(earned.Scenarios) do
        if env.InGame or not scenario.GameOnly then
            tinsert(results, RunAndEndWaits(env, observations, scenario, isRetail, ready, reason))
        end
    end
    if ready then
        env.Teardown()
    end
    return results
end

-- [[ In-game environment: the real window, tabs and toast call ]] --

local gameEnv = {InGame = true}
earned.GameEnv = gameEnv
local observations = {}

local tabNames = {"Events", "Expansions"}

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

local snapshot
function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    if not AchievementFrame then
        AchievementFrame_LoadUI()
    end
    local tabs = addon.Gui.Tabs[addonName]
    for _, tabName in next, tabNames do
        local button = tabs and tabs[tabName]
        if not button then
            return false, "no " .. tabName .. " tab"
        end
        if not button:IsShown() then
            return false, "the " .. tabName .. " tab is hidden (Options > Layout > Tabs)"
        end
    end
    for _, id in next, {earned.Achievement, earned.EventsAchievement} do
        local achievement = addon.Data.Achievements[id]
        if not (achievement and achievement.Category) then
            return false, "achievement " .. id .. " has no category"
        end
    end
    snapshot = {
        Shown = AchievementFrame:IsShown(),
        Tracked = {},
        Selected = {}
    }
    local selectedButton = _G["AchievementFrameTab" .. tostring(PanelTemplates_GetSelectedTab(AchievementFrame))]
    for owner, ownerTabs in next, addon.Gui.Tabs do
        for tabName, button in next, ownerTabs do
            if button == selectedButton then
                snapshot.Tab = {owner, tabName} -- restored through the same toggle the scenarios use
            end
        end
    end
    for _, tabName in next, tabNames do
        snapshot.Selected[tabName] = tabs[tabName].SelectedCategory
    end
    for _, id in next, {earned.Achievement, earned.EventsAchievement} do
        snapshot.Tracked[id] = addon.Data.Achievements[id].IsTracked
    end
    tinsert(observations, "window was " .. (snapshot.Shown and ("open on " .. (snapshot.Tab and table.concat(snapshot.Tab, " ") or "an unregistered tab")) or "closed"))
    return true
end

function gameEnv.CloseWindow()
    if AchievementFrame:IsShown() then
        AchievementFrame:Hide()
    end
end

function gameEnv.Select(id)
    AchievementFrame_SelectAchievement(id)
end

gameEnv.Clock = debugprofilestop

-- Each tab gets its selected category back, the way a click selects one, and is recounted, which also clears the marks
-- the scenarios left; other categories the player had expanded stay collapsed
function gameEnv.Teardown()
    for _, tabName in next, tabNames do
        if snapshot.Selected[tabName] then
            KrowiAF_SelectCategory(snapshot.Selected[tabName])
        else
            OpenTab(tabName)
        end
        KrowiAF_CategoriesFrame:Update(true)
    end
    for id, tracked in next, snapshot.Tracked do
        addon.Data.Achievements[id].IsTracked = tracked
    end
    if not snapshot.Shown then
        gameEnv.CloseWindow()
    elseif snapshot.Tab then
        KrowiAF_ToggleAchievementFrame(snapshot.Tab[1], snapshot.Tab[2], nil, true)
    end
    snapshot = nil
end

addon.Tests.Suites.earned = function()
    wipe(observations)
    return earned.Run(gameEnv, observations), observations
end

addon.Tests.Ready.earned = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end