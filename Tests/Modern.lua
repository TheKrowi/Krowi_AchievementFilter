local addonName, addon = ...
addon.Tests.Modern = {}
local modern = addon.Tests.Modern
local modernWindow = addon.ModernWindow -- nil on Classic, whose .toc line leaves its files out
local savedData = addon.SavedVariables.SavedData

-- The modern window (docs/work/2026-12-28-modern-window, Features/ModernWindow/): the real window opened and closed the
-- ways a player does, in game and headlessly (.claude/tools/headless/modern-model.lua, where every read of a global only
-- Blizzard_AchievementUI has raises, and every way to load it is counted). The feature is off by default: a run without
-- it is a SKIP per scenario; its state against its switch is the features suite's.

local positionKey = "ModernWindow"

-- Headless: only a model can say it (the screen's size, a drag, the moment before the first opening). Both: with today's
-- window open next to it, after the scenarios without
modern.Scenarios = {
    -- after the login, before anything opened it
    {Name = "not-made-at-login", Headless = true, Recorded = "no frame", Target = "no frame"},
    {Name = "icon-opens", Recorded = "opened", Target = "opened"},
    {Name = "icon-closes", Recorded = "closed", Target = "closed"},
    {Name = "x-closes", Recorded = "closed", Target = "closed"},
    {Name = "escape-closes", Recorded = "closed", Target = "closed"},
    -- opening it must never pull Blizzard's window in
    {Name = "blizzard-not-loaded", Recorded = "not loaded by it", Target = "not loaded by it"},
    -- without a remembered place: 8 beside today's window where that fits, else in the middle
    {Name = "first-place", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-moved", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    -- today's window exists but shows no tab of the addon's, so it is still as narrow as Blizzard makes it
    {Name = "first-place-narrow-today", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-small-screen", Headless = true, Recorded = "in the middle", Target = "in the middle"},
    -- closed somewhere else and opened again, and what a reload would read
    {Name = "place-kept", Recorded = "same place, saved", Target = "same place, saved"},
    {Name = "drag-saves", Headless = true, Recorded = "moved, saved", Target = "moved, saved"},
    -- Make windows movable off; headless, since the setting also rebuilds how today's window moves
    {Name = "not-movable", Headless = true, Recorded = "stays", Target = "stays"},
    -- [[ The categories ]]
    {Name = "category-first", Recorded = "the first one, no Summary", Target = "the first one, no Summary"},
    {Name = "category-row", Recorded = "name and counts, highlighted, next not", Target = "name and counts, highlighted, next not"},
    -- a click folds one open and selects it, one below it is indented, and a second click folds it again
    {Name = "category-click", Recorded = "open and selected, indented, folded and selected", Target = "open and selected, indented, folded and selected"},
    {Name = "category-tooltip", Recorded = "its name and counts", Target = "its name and counts"},
    -- a change redraws it where it was scrolled to
    {Name = "category-scroll-kept", Headless = true, Recorded = "at the same category", Target = "at the same category"},
    -- the selected one is no longer listed, here because the filters hide everything in it
    {Name = "category-gone", Headless = true, Recorded = "the first one", Target = "the first one"},
    -- the data is not loaded yet at the first opening, then it is; and loaded again later
    {Name = "category-not-loaded", Headless = true, Recorded = "empty, then the first one", Target = "empty, then the first one"},
    {Name = "category-loaded-again", Headless = true, Recorded = "the first one, at the top", Target = "the first one, at the top"},
    -- every category folded open in turn, with Merge Small Categories on and off: the list and the counts of today's window
    -- without its Summaries
    {Name = "categories-same", Both = true, Headless = true, Recorded = "every list the same", Target = "every list the same"},
    {Name = "categories-apart", Both = true, Recorded = "neither moved the other", Target = "neither moved the other"},
    -- closed during the change, it shows it at its next opening
    {Name = "categories-changed-closed", Both = true, Headless = true, Recorded = "the same after opening", Target = "the same after opening"}
}

local steps = {}

local function Frame()
    return KrowiAF_ModernWindow
end

-- The entry behind Ctrl + Left click on the minimap icon, pressed as Icon.lua does
local function ClickIcon()
    for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
        if entry.Owner == "ModernWindow" then
            entry.Run()
            return
        end
    end
    error("no icon click", 0)
end

local function State()
    return Frame() and Frame():IsShown() and "opened" or "closed"
end

local function Place()
    return math.floor(Frame():GetLeft() + 0.5), math.floor(Frame():GetTop() - UIParent:GetHeight() + 0.5)
end

local function Saved()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    if position then
        return math.floor(position.X + 0.5), math.floor(position.Y + 0.5)
    end
end

steps["not-made-at-login"] = function(env)
    return env.MadeAtLogin and "a frame" or "no frame"
end

steps["icon-opens"] = function()
    ClickIcon()
    return State()
end

steps["icon-closes"] = function()
    modernWindow.Open()
    ClickIcon()
    return State()
end

steps["x-closes"] = function()
    modernWindow.Open()
    Frame().CloseButton:Click()
    return State()
end

steps["escape-closes"] = function(env)
    modernWindow.Open()
    env.PressEscape()
    return State()
end

steps["blizzard-not-loaded"] = function(env)
    modernWindow.Open()
    Frame():Hide()
    return env.HasLoadedBlizzards() and "loaded" or "not loaded by it"
end

-- The place it takes with today's window at x, on a screen this wide
local function FirstPlace(env, screenWidth, x)
    modernWindow.Open()
    local today = savedData.Get("RememberLastPosition") and savedData.Get("RememberLastPosition").AchievementWindow
    if x then
        savedData.SetPosition("AchievementWindow", {X = x, Y = -50})
    end
    local put = env.WithScreen(screenWidth, function()
        Frame():ResetPosition()
        local left = Frame():GetLeft()
        local todaysRight = (x or 96) + 768 + addon.Settings.Get("window.categoriesFrameWidthOffset") + addon.Settings.Get("window.achievementsFrameWidthOffset")
        if left == (screenWidth - Frame():GetWidth()) / 2 then
            return "in the middle"
        end
        return ("%s today's by %d"):format(left >= todaysRight and "right of" or "over", left - todaysRight)
    end)
    if x then
        savedData.SetPosition("AchievementWindow", today)
    end
    return put
end

steps["first-place"] = function(env)
    return FirstPlace(env, 2133) -- 16:9 at the smallest interface scale
end

steps["first-place-moved"] = function(env)
    return FirstPlace(env, 2133, 20)
end

steps["first-place-narrow-today"] = function(env)
    return env.WithTodaysFrame(20, 768, function()
        return FirstPlace(env, 2133, 20)
    end)
end

steps["first-place-small-screen"] = function(env)
    return FirstPlace(env, 1366)
end

steps["place-kept"] = function()
    modernWindow.Open()
    Frame():ClearAllPoints()
    Frame():SetPoint("TOPLEFT", 40, -60)
    Frame():Hide()
    local savedX, savedY = Saved()
    modernWindow.Open()
    local x, y = Place()
    addon.Gui:SetFrameToLastPosition(Frame(), positionKey) -- as after a reload
    local againX, againY = Place()
    return ("%s, %s"):format(x == 40 and y == -60 and againX == x and againY == y and "same place" or ("at %d %d"):format(x, y),
        savedX == 40 and savedY == -60 and "saved" or "not saved")
end

steps["drag-saves"] = function(env)
    modernWindow.Open()
    local x, y = Place()
    env.Drag(Frame(), 30, -20)
    local newX, newY = Place()
    local savedX, savedY = Saved()
    return ("%s, %s"):format(newX == x + 30 and newY == y - 20 and "moved" or "not moved", savedX == newX and savedY == newY and "saved" or "not saved")
end

steps["not-movable"] = function()
    local movable = addon.Settings.Get("window.movable")
    addon.Settings.Set("window.movable", false)
    local ok, got = pcall(function()
        Frame():Hide()
        modernWindow.Open()
        local x, y = Place()
        Frame():GetScript("OnDragStart")(Frame(), "LeftButton")
        Frame():GetScript("OnDragStop")(Frame())
        local newX, newY = Place()
        return not Frame():IsMovable() and x == newX and y == newY and "stays" or "moves"
    end)
    addon.Settings.Set("window.movable", movable)
    if not ok then
        error(got, 0)
    end
    return got
end

-- [[ The categories ]] --

local function Window()
    return modernWindow.Window
end

local function Listed(categoriesFrame)
    local listed = {}
    local provider = categoriesFrame.ScrollBox:GetDataProvider()
    if provider then
        provider:ForEach(function(category) tinsert(listed, category) end)
    end
    return listed
end

local function Row(category)
    return Window().CategoriesFrame.ScrollBox:FindFrame(category)
end

-- Opens it with nothing folded open, the first category selected
local function StartOver()
    modernWindow.Open()
    local tab = Window().Tab
    tab:Collapse({Level = 1})
    tab.SelectedCategory = nil
    Window().CategoriesFrame:Update()
    return Listed(Window().CategoriesFrame), tab
end

local function IsFirst(category)
    local first = Listed(Window().CategoriesFrame)[1]
    return first ~= nil and category == first
end

-- The first category listed that can be folded open
local function Foldable(listed)
    for _, category in ipairs(listed) do
        if category.ShowCollapseIcon and category.Children and #category.Children > 0 then
            return category
        end
    end
    error("no category folds open with the filters in use", 0)
end

steps["category-first"] = function()
    local listed, tab = StartOver()
    for _, category in ipairs(listed) do
        if category.IsSummary then
            return "a Summary is listed"
        end
    end
    return listed[1] and tab.SelectedCategory == listed[1] and "the first one, no Summary" or "another one"
end

steps["category-row"] = function()
    local listed = StartOver()
    local first, second = Row(listed[1]), Row(listed[2])
    local counts = ("%d/%d"):format(listed[1].NumOfCompAch, listed[1].NumOfAch)
    return ("%s, %s, next %s"):format(first.Label:GetText() == listed[1].Name and first.Count:GetText() == counts and "name and counts" or "other texts",
        first.Selected:IsShown() and "highlighted" or "not highlighted", second.Selected:IsShown() and "too" or "not")
end

steps["category-click"] = function()
    local listed, tab = StartOver()
    local category = Foldable(listed)
    Row(category):Click()
    local child
    for _, other in ipairs(Listed(Window().CategoriesFrame)) do
        child = child or other.Parent == category and other
    end
    local opened = tab:IsExpanded(category) and child and tab.SelectedCategory == category
    local childRow = child and Row(child)
    local indented = childRow and select(4, childRow.Label:GetPoint(1)) > select(4, Row(category).Label:GetPoint(1))
    Row(category):Click()
    return ("%s, %s, %s"):format(opened and "open and selected" or "not open", indented and "indented" or "not indented",
        not tab:IsExpanded(category) and tab.SelectedCategory == category and #Listed(Window().CategoriesFrame) == #listed and "folded and selected" or "not folded")
end

steps["category-tooltip"] = function()
    local category = StartOver()[1]
    local row, show, got = Row(category), addon.Gui.ShowStatusBarTooltip, nil
    addon.Gui.ShowStatusBarTooltip = function(frame) got = frame end
    local ok, problem = pcall(function()
        row:SetTooltipData(category) -- takes the function above
        row:GetScript("OnEnter")(row)
    end)
    addon.Gui.ShowStatusBarTooltip = show
    row:SetTooltipData(category)
    if not ok then
        error(problem, 0)
    end
    return got == row and row.Text == category.Name and row.NumOfAch == category.NumOfAch and row.NumOfCompAch == category.NumOfCompAch and "its name and counts" or "something else"
end

steps["category-scroll-kept"] = function(env)
    local category = Foldable(StartOver())
    Row(category):Click()
    local box = Window().CategoriesFrame.ScrollBox
    local listed = Listed(Window().CategoriesFrame)
    box:ScrollToElementData(listed[4])
    local at = box:GetScrollIndex()
    addon.Changes.Fire("Lists")
    env.World.RunTimers()
    return at > 1 and box:GetScrollIndex() == at and "at the same category" or ("at %d of %d"):format(box:GetScrollIndex(), at)
end

steps["category-gone"] = function(env)
    local listed, tab = StartOver()
    tab.SelectedCategory = {Level = 1} -- one that is not there any more
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    return IsFirst(tab.SelectedCategory) and #listed > 0 and "the first one" or "gone"
end

steps["category-not-loaded"] = function()
    local _, tab = StartOver()
    Frame():Hide()
    local expansions = addon.Tabs.Expansions
    local categories = expansions.Categories
    expansions.Categories, tab.SelectedCategory = nil, nil
    local ok, empty = pcall(function()
        modernWindow.Open()
        return #Listed(Window().CategoriesFrame)
    end)
    expansions.Categories = categories
    if not ok then
        error(empty, 0)
    end
    addon.Changes.Fire("Loaded")
    return ("%s, then %s"):format(empty == 0 and "empty" or "not empty", IsFirst(tab.SelectedCategory) and "the first one" or "none")
end

steps["category-loaded-again"] = function()
    local listed, tab = StartOver()
    Row(listed[3]):Click()
    Window().CategoriesFrame.ScrollBox:ScrollToElementData(listed[3])
    addon.Changes.Fire("Loaded")
    return ("%s, %s"):format(IsFirst(tab.SelectedCategory) and "the first one" or "another one",
        Window().CategoriesFrame.ScrollBox:GetScrollIndex() == 1 and "at the top" or "scrolled")
end

-- How the two lists differ, nil when they do not: today's without its Summaries and what is below them
local function CompareLists()
    local todays, own = {}, Listed(Window().CategoriesFrame)
    for _, category in ipairs(Listed(addon.Windows.Today.CategoriesFrame)) do
        local above = category
        while above and not above.TabName and not above.IsSummary do
            above = above.Parent
        end
        if not (above and above.IsSummary) then
            tinsert(todays, category)
        end
    end
    if #todays ~= #own then
        return ("%d categories, today's %d"):format(#own, #todays)
    end
    for i, category in ipairs(own) do
        if category ~= todays[i] then
            return category.Name .. " in place of " .. todays[i].Name
        end
    end
    return #own == 0 and "both empty" or nil
end

-- Folds the same category open in both, and draws them
local function ExpandInBoth(category)
    for _, window in ipairs{addon.Windows.Today, Window()} do
        window.Tab:ExpandPath(category)
        window.Tab.SelectedCategory = category
        window.CategoriesFrame:Update()
    end
end

steps["categories-same"] = function(env)
    env.OpenToday()
    modernWindow.Open()
    local filters = addon.Settings.GetObject("filters")
    local merge = filters.MergeSmallCategories
    local lists, problem = 0, nil
    local function Walk(categories)
        for _, category in ipairs(categories) do
            if not category.IsSummary and category.Children and #category.Children > 0 then
                ExpandInBoth(category)
                lists, problem = lists + 1, problem or CompareLists()
                Walk(category.Children)
            end
        end
    end
    local ok, err = pcall(function()
        for _, merged in ipairs{true, false} do
            filters.MergeSmallCategories = merged
            addon.Counts.AllChanged()
            Walk(addon.Tabs.Expansions.Categories)
        end
    end)
    filters.MergeSmallCategories = merge
    addon.Counts.AllChanged()
    if not ok then
        error(err, 0)
    end
    tinsert(env.Observations, ("categories-same: %d lists"):format(lists))
    return problem or lists > 20 and "every list the same" or lists .. " lists"
end

steps["categories-apart"] = function(env)
    env.OpenToday()
    local listed, tab = StartOver()
    local today = addon.Windows.Today
    local category = Foldable(listed)
    local selected, count = today.Tab.SelectedCategory, #Listed(today.CategoriesFrame)
    local expanded = today.Tab:IsExpanded(category)
    Row(category):Click()
    local todayMoved = today.Tab.SelectedCategory ~= selected or today.Tab:IsExpanded(category) ~= expanded or #Listed(today.CategoriesFrame) ~= count
    count = #Listed(Window().CategoriesFrame)
    local other = listed[1] == category and listed[2] or listed[1]
    today.CategoriesFrame:SelectCategory(other)
    local modernMoved = tab.SelectedCategory ~= category or #Listed(Window().CategoriesFrame) ~= count
    return todayMoved and "today's moved" or modernMoved and "the modern one moved" or "neither moved the other"
end

steps["categories-changed-closed"] = function(env)
    env.OpenToday()
    local listed = StartOver()
    ExpandInBoth(Foldable(listed))
    Frame():Hide()
    local filters = addon.Settings.GetObject("filters")
    local merge = filters.MergeSmallCategories
    filters.MergeSmallCategories = not merge
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    modernWindow.Open()
    local problem = CompareLists()
    filters.MergeSmallCategories = merge
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    return problem or CompareLists() or "the same after opening"
end

local function RunScenario(env, scenario)
    local ok, got, reason = true, nil, nil
    if not (modernWindow and addon.Features.IsStarted("ModernWindow")) then
        reason = "the modern window is off"
    elseif scenario.Headless and not env.Headless then
        reason = "headless only"
    else
        ok, got = pcall(steps[scenario.Name], env)
        if not ok then
            got = "error " .. tostring(got)
        end
    end
    local status = not got and "SKIP" or got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet
    if got then
        targetMet = got == scenario.Target
        reason = ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("modern/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, reason)
    }
end

-- env: PressEscape(), HasLoadedBlizzards(), Both (the scenarios of that kind, else the others), OpenToday(), Observations; headlessly also Headless, MadeAtLogin, WithScreen(width, func), Drag(frame, x, y),
-- WithTodaysFrame(left, width, func)
function modern.Run(env)
    local results = {}
    for _, scenario in ipairs(modern.Scenarios) do
        if (scenario.Both or false) == (env.Both or false) then
            tinsert(results, RunScenario(env, scenario))
            if Frame() then
                Frame():Hide()
            end
        end
    end
    return results
end

-- In game ------------------------------------------------------------------------------------------------------------

addon.Tests.Ready.modern = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Async.modern = true
addon.Tests.Suites.modern = function(done)
    local wasLoaded = C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI")
    local wasShown = Frame() and Frame():IsShown()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    local observations = {"Blizzard_AchievementUI was " .. (wasLoaded and "loaded" or "not loaded") .. " before the run"}
    local env = {
        Observations = observations,
        PressEscape = addon.Tests.Escape.PressEscape,
        HasLoadedBlizzards = function() return not wasLoaded and C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") end,
        OpenToday = function() KrowiAF_ToggleAchievementFrame(addonName, "Expansions", nil, true) end
    }
    local results = modern.Run(env)
    if not Frame() then
        done(results, observations)
        return
    end
    env.Both = true -- from here on today's window is loaded too
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    local todayWasShown = AchievementFrame:IsShown()
    for _, result in ipairs(modern.Run(env)) do
        tinsert(results, result)
    end
    modernWindow.Open()
    C_Timer.After(0.5, function()
        results[#results].Screenshot = {Time = date("%Y-%m-%d %H:%M:%S")}
        Screenshot()
        C_Timer.After(1, function()
            Frame():Hide()
            if not todayWasShown then
                AchievementFrame:Hide()
            end
            savedData.SetPosition(positionKey, position) -- nil: no place remembered, as before
            addon.Gui:SetFrameToLastPosition(Frame(), positionKey)
            if wasShown then
                modernWindow.Open()
            end
            done(results, observations)
        end)
    end)
end