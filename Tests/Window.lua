local addonName, addon = ...
addon.Tests.Window = {}
local windowSuite = addon.Tests.Window

-- What the achievement window shows after something changed, with the window open on it, closed, or on another tab
-- (docs/work/2026-12-25-facts-progress-results, step 0). Each scenario makes one kind of change the way the player or the
-- game makes it, then compares what the window shows with what it shows after a full recount and a new list. It names no
-- "refresh later" mark and no frame's own event, so it stays as it is while those go.
-- Each runs on a filter profile of its own with the default filters, made and deleted within the scenario, so the lines do
-- not depend on the player's filters; the category it opens is the first of the Expansions tab with enough achievements
-- that one more or less does not merge it away (Pick below).
-- <kind>-<where>, the change made with the window on that category:
--   shown    the window is open: do the category list and the achievement list show the change, and were they drawn again?
--   closed   the window is closed, then opened again: the same, and was anything counted while it was closed?
--   other    the window is open, then switched to the Events tab: does that tab's category list show the change?
--   summary  the window is open, then the Summary is selected: do its total bar and its latest achievements
--            show the change?
--   zone     the window is open, with the achievement on the tab's Selected Zone too: does the category list show the change?
--   onsummary  the Summary is selected when the change is made: does it show the change, and were its rows drawn again?
--   list     the window is open on a category with others merged into it, and only the achievement list is redrawn: does it
--            show the change, though the category list, which counts the merges, was not redrawn before it?
--   apart    the window is open with an achievement selected, and a second list, in a window of the test's own, selects
--            another one: does each show the objectives of its own (docs/work/2026-12-27-window-same-rules, step 4)?
-- "right" when the window equals its full recount, "old" when it does not. A look changes no count and no list, so its
-- scenarios say with "redrawn" whether the rows were drawn again. In game an earn completes nothing, so there its
-- scenarios only say that the counts stay and the window is drawn again; the headless run completes the achievement.
-- The same scenarios run in game (/kaftest window) on the real window and headlessly (.claude/tools/headless/run-tests.lua)
-- on the real data load with a model of the window (.claude/tools/headless/window-model.lua). In game the suite also
-- measures what the player waits for (Measure below); the times are observations.

local home, other = "Expansions", "Events"

-- Each: Recorded, and Target where it is not what the code does today. HeadlessOnly: the game cannot earn an achievement for
-- a test, so what the end of the load missed exists only in the headless run; and no list of the player's own is
-- emptied or loaded again for one. GameOnly: it is about the game's own frames, and the windows suite has the model's
-- version. NeedsDifference: skipped where the change
-- leaves the Events tab as it was, since whether that tab shows Current Zone, and with what, depends on the options and
-- on where the character stands
windowSuite.Scenarios = {
    -- first: an earn put back stays among the session's latest, and a list of another length is always made again
    {Name = "earn-summary", Recorded = "right"},
    {Name = "earn-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "earn-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "earn-other", Recorded = "right"},
    {Name = "filter-tab-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "filter-tab-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "filter-tab-other", Recorded = "right"},
    {Name = "filter-tab-summary", Recorded = "right"},
    {Name = "filter-merge-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "filter-merge-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "filter-merge-other", Recorded = "right"},
    {Name = "filter-merge-summary", Recorded = "right"},
    {Name = "filter-zone-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "filter-zone-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "filter-zone-other", Recorded = "right", NeedsDifference = true},
    {Name = "filter-zone-summary", Recorded = "right"},
    {Name = "filter-earned-by-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "filter-earned-by-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "filter-earned-by-other", Recorded = "right"},
    {Name = "filter-earned-by-summary", Recorded = "right"},
    {Name = "exclude-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "exclude-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "exclude-other", Recorded = "right"},
    {Name = "exclude-summary", Recorded = "right"},
    {Name = "watch-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "watch-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "watch-other", Recorded = "right"},
    {Name = "watch-summary", Recorded = "right"},
    {Name = "look-shown", Recorded = "right, categories kept, list redrawn"},
    {Name = "look-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "look-onsummary", Recorded = "right, rows redrawn"},
    {Name = "latest-onsummary", Recorded = "right, rows redrawn"},
    {Name = "latest-summary", Recorded = "right"},
    {Name = "latest-shown", Recorded = "right, categories kept, list kept"}, -- a redraw would scroll the list to its top
    {Name = "width-shown", Recorded = "right, categories kept, list kept"},
    {Name = "width-onsummary", Recorded = "right, rows redrawn"},
    {Name = "threshold-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "threshold-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "threshold-other", Recorded = "right"},
    {Name = "threshold-list", Recorded = "right"},
    {Name = "threshold-unmerged-shown", Recorded = "right, categories kept, list kept"}, -- no category merges, so none can change
    {Name = "loaded-closed", Recorded = "right, list redrawn, nothing counted while closed", HeadlessOnly = true},
    {Name = "loaded-other", Recorded = "right", HeadlessOnly = true},
    {Name = "loaded-summary", Recorded = "right", HeadlessOnly = true},
    {Name = "profile-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "profile-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "profile-other", Recorded = "right"},
    {Name = "profile-summary", Recorded = "right"},
    {Name = "unmerge-list", Recorded = "right", Target = "right"},
    -- the achievement also on Selected Zone, a list the achievement does not know of
    {Name = "exclude-zone", Recorded = "right", HeadlessOnly = true},
    {Name = "earn-zone", Recorded = "right", HeadlessOnly = true},
    -- the layout options that make a list again, with the window open beside the options
    {Name = "watch-tree-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "watch-tree-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "watch-tree-other", Recorded = "right"},
    {Name = "excluded-tree-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "excluded-hide-shown", Recorded = "right, categories redrawn, list redrawn"},
    {Name = "excluded-hide-closed", Recorded = "right, list redrawn, nothing counted while closed"},
    {Name = "excluded-hide-other", Recorded = "right"},
    -- the tab starts over at its Summary, which hides the list
    {Name = "watch-reload-shown", Recorded = "right, categories redrawn, list kept", HeadlessOnly = true},
    {Name = "watch-reload-closed", Recorded = "right, list redrawn, nothing counted while closed", HeadlessOnly = true},
    {Name = "clear-all-shown", Recorded = "right, categories redrawn, list redrawn", HeadlessOnly = true},
    {Name = "clear-all-closed", Recorded = "right, list redrawn, nothing counted while closed", HeadlessOnly = true},
    {Name = "include-all-shown", Recorded = "right, categories redrawn, list redrawn", HeadlessOnly = true},
    {Name = "include-all-closed", Recorded = "right, list redrawn, nothing counted while closed", HeadlessOnly = true},
    {Name = "include-all-other", Recorded = "right", HeadlessOnly = true},
    {Name = "objectives-apart", Recorded = "each its own, then the first's alone", GameOnly = true}
}

-- [[ What the window shows ]] --

local function Elements(frame)
    local provider = frame.ScrollBox:GetDataProvider()
    local elements = {}
    if provider then
        provider:ForEach(function(element) tinsert(elements, element) end)
    end
    return elements, provider
end

local function CategoryTexts()
    local texts = {}
    for _, category in ipairs((Elements(KrowiAF_CategoriesFrame))) do
        local row = KrowiAF_CategoriesFrame.ScrollBox:FindFrame(category) or category -- the drawn row keeps the counts it was drawn with; one out of view has none
        tinsert(texts, table.concat({tostring(category.Name), tostring(row.NumOfAch), tostring(row.NumOfCompAch),
            tostring(row.NumOfNotObtAch), tostring(row.NumOfFutureAch), tostring(category.ShowCollapseIcon)}, "/")) -- the arrow is on the category only
    end
    return table.concat(texts, "\n")
end

local function Shown()
    local texts = {CategoryTexts()}
    if KrowiAF_AchievementsFrame:IsShown() then
        for _, element in ipairs((Elements(KrowiAF_AchievementsFrame))) do
            tinsert(texts, tostring(element.HeaderText or element.Id))
        end
    end
    if KrowiAF_SummaryFrame:IsShown() then
        local total = KrowiAF_SummaryFrame.TotalStatusBar
        tinsert(texts, table.concat({"total", tostring(total.NumOfAch), tostring(total.NumOfCompAch), tostring(total.NumOfFutureAch),
            tostring(total.NumOfNotObtAch)}, "/"))
        for _, achievement in ipairs((Elements(KrowiAF_SummaryFrame.AchievementsFrame))) do
            tinsert(texts, "latest " .. tostring(achievement.Id))
        end
    end
    return table.concat(texts, "\n")
end

local function FullRecount()
    KrowiAF_CategoriesFrame:Update(true)
    KrowiAF_AchievementsFrame:ForceUpdate()
    if KrowiAF_SummaryFrame:IsShown() then
        addon.SavedVariables.Achievements.RefreshLastCompleted(UnitGUID("player"))
        KrowiAF_SummaryFrame:Update()
    end
end

local function RightOrOld()
    local shown = Shown()
    FullRecount()
    return shown == Shown() and "right" or "old"
end

-- The achievement list alone: its rows and the headers of the merged categories
local function ListTexts()
    local texts = {}
    for _, element in ipairs((Elements(KrowiAF_AchievementsFrame))) do
        tinsert(texts, tostring(element.HeaderText or element.Id))
    end
    return table.concat(texts, "\n")
end

local function OpenTab(tabName)
    KrowiAF_ToggleAchievementFrame(addonName, tabName, nil, true)
end

-- The category and the achievement the scenarios work on: one nobody has earned yet, where there is one. Picked again for
-- each run (Setup): the player can watch or exclude it in between, and undoing a scenario would take that away
local minimum = 15
local picked
local function Pick()
    if picked then
        return picked
    end
    local function Walk(categories)
        for _, category in ipairs(categories or {}) do
            if not category.HasFlexibleData and not category.IsSummary then
                if not category.Children and not category.Merged and #(category.Achievements or {}) >= minimum and (category.NumOfAch or 0) >= minimum then
                    return category
                end
                local found = Walk(category.Children)
                if found then
                    return found
                end
            end
        end
    end
    local category = assert(Walk(addon.Tabs[home].Categories), "no category of the " .. home .. " tab has " .. minimum .. " achievements")
    local filters = addon.Tabs[home].Filters
    local fallback
    for _, achievement in ipairs(category.Achievements) do
        if achievement.Category == category and not achievement.IsExcluded and not achievement.IsWatched
            and addon.Filters.Validate(filters, achievement) == 1 then
            local _, _, _, completed = addon.GetAchievementInfo(achievement.Id)
            if not completed then
                picked = {Category = category, Achievement = achievement}
                return picked
            end
            fallback = fallback or achievement
        end
    end
    picked = {Category = category, Achievement = assert(fallback, "every achievement of " .. category:GetPath() .. " is excluded or watched")}
    return picked
end

-- The window open on the picked category, everything on that tab and on the other one counted
local function Fresh()
    OpenTab(other)
    FullRecount()
    OpenTab(home)
    FullRecount()
    KrowiAF_SelectCategory(Pick().Category)
    FullRecount()
end

local function Summary()
    for _, category in next, addon.Tabs[home].Categories do
        if category.IsSummary and category.AlwaysVisible then
            return category
        end
    end
end

-- Runs call(...) and returns how many times an achievement was counted during it
local function CountRows(call, ...)
    local rows, getRow = 0, addon.GetAchievementNumbers
    addon.GetAchievementNumbers = function(...)
        rows = rows + 1
        return getRow(...)
    end
    local ok, problem = pcall(call, ...)
    addon.GetAchievementNumbers = getRow
    if not ok then
        error(problem, 0)
    end
    return rows
end

-- [[ The changes ]] --

-- The filter button's own code, without its menu
local function FilterButton()
    return setmetatable({menuBuilder = {KeyIsTrue = function(_, filters, keys) return addon.Util.ReadNestedKeys(filters, keys) end}},
        {__index = KrowiAF_AchievementFrameFilterButtonMixin})
end

local function Toggle(getFilters, keys, checkTabs)
    local function Click()
        FilterButton():OnCheckboxSelect(getFilters(), keys, checkTabs)
    end
    return {Do = Click, Undo = Click}
end

local function Profile()
    return addon.Settings.GetObject("filters")
end

local testProfile, secondProfile = "KAF window test", "KAF window test 2"

local function SetProfile(name)
    addon.Settings.SetProfile("filters", name)
end

local function ToggleLook()
    addon.Settings.Set("achievements.showWarbandIcon", not addon.Settings.Get("achievements.showWarbandIcon"))
end

-- An option given another value, and its own again
local function SetOption(key, change)
    local before
    return {
        Do = function()
            before = addon.Settings.Get(key)
            addon.Settings.Set(key, change(before))
        end,
        Undo = function() addon.Settings.Set(key, before) end
    }
end

-- A layout option of a special category that makes its list again (Options/Layout.lua), with the picked achievement on the
-- list; row is the name the option is registered under, key the setting of a checkbox, which Do and Undo each switch
local function ListOption(category, row, key)
    local isWatchList = category == "WatchList"
    local add, remove = isWatchList and "WatchAchievement" or "ExcludeAchievement", isWatchList and "ClearWatchAchievement" or "IncludeAchievement"
    local function Click()
        local option = addon.InjectOptions:GetTable(("Layout.args.AdjustableCategories.args.%s.args.%s"):format(category, row))
        if key then
            option.set(nil, not addon.Settings.Get(key))
        else
            option.func()
        end
    end
    return {
        Prepare = function() addon[add](Pick().Achievement, false) end,
        Do = Click,
        Undo = function()
            if key then
                Click()
            end
            addon[remove](Pick().Achievement, false)
        end
    }
end

local threshold = SetOption("categories.mergeSmallThreshold", function() return 40 end)

-- Do(env) makes the change as the player or the game does, Undo(env) puts it back; Prepare() runs before the window is drawn
local changes = {
    earn = {
        Do = function(env) env.Earn(Pick().Achievement) end,
        Undo = function(env) env.UndoEarn(Pick().Achievement) end
    },
    ["filter-tab"] = Toggle(function() return addon.Tabs[home].Filters end, {"HasReward", "Yes"}, true),
    ["filter-merge"] = Toggle(Profile, {"MergeSmallCategories"}),
    ["filter-earned-by"] = {
        Do = function() FilterButton():OnRadioSelect(Profile(), {"EarnedBy"}, "CharacterOnly") end,
        Undo = function() FilterButton():OnRadioSelect(Profile(), {"EarnedBy"}, "Account") end
    },
    ["filter-zone"] = Toggle(function() return Profile().CurrentZone end, {"HasReward", "No"}, true),
    profile = {
        Prepare = function()
            SetProfile(secondProfile)
            for _, tabName in ipairs({home, other}) do
                Profile().Tabs[tabName].HasReward.Yes = false
            end
            SetProfile(testProfile)
        end,
        Do = function() SetProfile(secondProfile) end,
        Undo = function() SetProfile(testProfile) end
    },
    exclude = {
        Do = function() addon.ExcludeAchievement(Pick().Achievement) end,
        Undo = function() addon.IncludeAchievement(Pick().Achievement) end
    },
    watch = {
        Do = function() addon.WatchAchievement(Pick().Achievement) end,
        Undo = function() addon.ClearWatchAchievement(Pick().Achievement) end
    },
    look = {Do = ToggleLook, Undo = ToggleLook},
    latest = SetOption("summary.numAchievements", function(value) return value == 4 and 5 or 4 end),
    width = SetOption("window.achievementsFrameWidthOffset", function(value) return value + 10 end),
    threshold = threshold,
    objectives = {
        Do = function() KrowiAF_SelectAchievementWithCategory(Pick().Achievement, Pick().Category) end,
        Undo = function() KrowiAF_AchievementsFrame:ClearFullSelection() end
    },
    ["threshold-unmerged"] = {Prepare = function() Profile().MergeSmallCategories = false end, Do = threshold.Do, Undo = threshold.Undo},
    unmerge = {
        Do = function()
            Profile().MergeSmallCategories = false
            addon.Counts.AllChanged()
            KrowiAF_AchievementsFrame:ForceUpdate()
        end,
        Undo = function() end -- the profile goes with the scenario
    },
    ["watch-tree"] = ListOption("WatchList", "ShowWatchedSubCategories", "categories.watchList.showSubCategories"),
    ["excluded-tree"] = ListOption("Excluded", "ShowExcludedSubCategories", "categories.excluded.showSubCategories"),
    ["excluded-hide"] = ListOption("Excluded", "Show", "categories.excluded.show"),
    ["watch-reload"] = ListOption("WatchList", "CopyAccountWideToCharacter"),
    ["clear-all"] = ListOption("WatchList", "ClearAll"),
    ["include-all"] = ListOption("Excluded", "IncludeAll"),
    -- the end of the login load: something was earned that no event told the window of
    loaded = {
        Do = function(env)
            env.EarnUnseen(Pick().Achievement)
            addon.Data.RecountAfterLoad()
        end,
        Undo = function(env) env.UndoEarn(Pick().Achievement) end
    }
}

-- [[ Where the window is ]] --

local function Redrawn(before, after)
    return before ~= after and "redrawn" or "kept"
end

-- A category that lists an achievement of one merged into it
local function WithMerged(categories)
    for _, category in ipairs(categories or {}) do
        for _, merged in ipairs(not category.HasFlexibleData and category.MergedCategories or {}) do
            for _, achievement in ipairs(merged.Achievements or {}) do
                if addon.Filters.Validate(addon.Tabs[home].Filters, achievement) > 0 then
                    return category
                end
            end
        end
        local found = WithMerged(category.Children)
        if found then
            return found
        end
    end
end

-- A list with a window and an objectives frame of its own, beside today's. Made once a session, since a frame cannot be
-- removed and its load hooks and listens for good; hidden, it draws nothing
local secondList
local function SecondList()
    if secondList then
        return secondList
    end
    local window = addon.Windows.New(function() end, function(self, tabName) self:OpenTab(tabName) end)
    local list = CreateFrame("Frame", "KrowiAF_WindowTestAchievementsFrame", UIParent, "KrowiAF_AchievementsFrame_Template")
    list:SetSize(540, 400)
    list:SetPoint("CENTER")
    window:AddPart("AchievementsFrame", list)
    window:AddPart("Objectives", CreateFrame("Frame", "KrowiAF_WindowTestObjectives", nil, "KrowiAF_AchievementsObjectives_Template"))
    secondList = list
    return list
end

-- A category that lists something and not the picked achievement: which one is selected is still marked on the achievement
local function OtherCategory(categories)
    for _, category in ipairs(categories or {}) do
        if not category.HasFlexibleData and not category.IsSummary and not category.Children and not category.Merged
            and category ~= Pick().Category and (category.NumOfAch or 0) > 0 and not tContains(category.Achievements or {}, Pick().Achievement) then
            return category
        end
        local found = OtherCategory(category.Children)
        if found then
            return found
        end
    end
end

local function ShowsObjectivesOf(objectives, achievement)
    local row = objectives:GetParent()
    return objectives:IsVisible() and objectives.Id == achievement.Id and row and row.Achievement == achievement and row.Window.Objectives == objectives
end

-- Each: runs change() and returns the line's result, or nil and why it could not run
local places = {
    apart = function(_, change)
        local category = OtherCategory(addon.Tabs[home].Categories)
        if not category then
            return nil, "no second category of the " .. home .. " tab lists an achievement"
        end
        change()
        local list, first = SecondList(), Pick().Achievement
        local window = list.Window
        local ok, got = pcall(function()
            window:OpenTab(home)
            window.Tab.SelectedCategory = category
            list:Show()
            list:ForceUpdate()
            local second
            for _, element in ipairs((Elements(list))) do
                second = second or not element.HeaderText and element or nil
            end
            local function Click()
                list.ScrollBox:FindFrame(second):OnClick("LeftButton", nil, true)
            end
            Click()
            local each = ShowsObjectivesOf(KrowiAF_AchievementsObjectives, first) and ShowsObjectivesOf(window.Objectives, second)
            Click()
            local alone = ShowsObjectivesOf(KrowiAF_AchievementsObjectives, first) and not window.Objectives:IsVisible()
            return ("%s, then %s"):format(each and "each its own" or "mixed", alone and "the first's alone" or "not the first's alone")
        end)
        list:ClearFullSelection()
        list:Hide()
        window:OpenTab(nil)
        if not ok then
            error(got, 0)
        end
        return got
    end,
    shown = function(_, change)
        local _, categories = Elements(KrowiAF_CategoriesFrame)
        local _, list = Elements(KrowiAF_AchievementsFrame)
        change()
        local _, categoriesAfter = Elements(KrowiAF_CategoriesFrame)
        local _, listAfter = Elements(KrowiAF_AchievementsFrame)
        return ("%s, categories %s, list %s"):format(RightOrOld(), Redrawn(categories, categoriesAfter), Redrawn(list, listAfter))
    end,
    closed = function(env, change)
        env.Close()
        local _, list = Elements(KrowiAF_AchievementsFrame)
        local rows = CountRows(change)
        OpenTab(home)
        local _, listAfter = Elements(KrowiAF_AchievementsFrame)
        return ("%s, list %s, %s while closed"):format(RightOrOld(), Redrawn(list, listAfter), rows == 0 and "nothing counted" or "counted")
    end,
    other = function(_, change, scenario)
        OpenTab(other)
        local before = Shown()
        OpenTab(home)
        change()
        OpenTab(other)
        local got = RightOrOld() -- leaves the tab fully recounted
        if scenario.NeedsDifference and Shown() == before then
            return nil, "the change leaves the " .. other .. " tab as it was here, so an old number cannot show"
        end
        return got
    end,
    list = function(_, change)
        local category = WithMerged(addon.Tabs[home].Categories)
        if not category then
            return nil, "no category of the " .. home .. " tab lists an achievement of one merged into it"
        end
        KrowiAF_SelectCategory(category)
        change()
        local got = ListTexts()
        FullRecount()
        return got == ListTexts() and "right" or "old"
    end,
    zone = function(_, change)
        KrowiAF_WorldMapButtonMixin.OnClick({Achievements = {Pick().Achievement}, Text = "Zone"})
        KrowiAF_SelectCategory(Pick().Category)
        change()
        return RightOrOld()
    end,
    onsummary = function(_, change)
        local summary = Summary()
        if not summary then
            return nil, "the Expansions tab's Summary is off (Options > Layout > Summary)"
        end
        KrowiAF_SelectCategory(summary)
        FullRecount()
        local _, latest = Elements(KrowiAF_SummaryFrame.AchievementsFrame)
        change()
        local _, latestAfter = Elements(KrowiAF_SummaryFrame.AchievementsFrame)
        return ("%s, rows %s"):format(RightOrOld(), Redrawn(latest, latestAfter))
    end,
    summary = function(_, change)
        local summary = Summary()
        if not summary then
            return nil, "the Expansions tab's Summary is off (Options > Layout > Summary)"
        end
        KrowiAF_SelectCategory(summary) -- drawn once before the change, so it has something old to keep
        KrowiAF_SelectCategory(Pick().Category)
        change()
        KrowiAF_SelectCategory(summary)
        return RightOrOld()
    end
}

-- Runs call(...) with every delayed refresh at once, so the scenario reads the window after it
local function WithoutDelays(call, ...)
    local delay, wait = addon.Util.DelayFunction, addon.Changes.Wait
    addon.Util.DelayFunction = function(_, _, func, ...) func(...) end
    addon.Changes.Wait = function(_, redraw) redraw() end
    local results = {pcall(call, ...)}
    addon.Util.DelayFunction, addon.Changes.Wait = delay, wait
    if not results[1] then
        error(results[2], 0)
    end
    return results[2], results[3]
end

local function RunStep(env, scenario)
    local kind, place = scenario.Name:match("^(.*)%-(%a+)$")
    local change = changes[kind]
    local profileBefore = addon.Settings.CurrentProfile("filters")
    -- off for the scenario: the switches would set the faction filters of the player's own profile again
    local resetFactions = addon.Settings.Get("filtering.resetFactionFilters")
    addon.Settings.Set("filtering.resetFactionFilters", false)
    local changed
    local ok, got, skipped = pcall(WithoutDelays, function()
        SetProfile(testProfile)
        if change.Prepare then
            change.Prepare()
        end
        Fresh()
        return places[place](env, function()
            changed = true
            change.Do(env)
        end, scenario)
    end)
    local undone, problem = pcall(WithoutDelays, function()
        if changed then
            change.Undo(env)
        end
    end)
    WithoutDelays(SetProfile, profileBefore) -- no redraw on its way into the next scenario, which would wait for it
    for _, name in ipairs({testProfile, secondProfile}) do -- also after a scenario that stopped before its change
        addon.Settings.DeleteProfile("filters", name, true)
    end
    addon.Settings.Set("filtering.resetFactionFilters", resetFactions)
    if not ok or not undone then
        error(ok and problem or got, 0)
    end
    return got, skipped
end

-- [[ Run ]] --

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario, ready, reason)
    local recorded, target = scenario.Recorded, scenario.Target or scenario.Recorded
    local status, targetMet, tail
    if not ready then
        status, tail = "SKIP", reason or "setup failed"
    else
        local ok, got, skipped = pcall(RunStep, env, scenario)
        if not ok then
            got = "error " .. tostring(got)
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
        Line = ("window/%s: %s recorded=[%s] %s"):format(scenario.Name, status, tostring(recorded), tail)
    }
end

-- env: Setup() -> ok[, reason], Close(), Earn(achievement) with the game's event, EarnUnseen(achievement) without it,
-- UndoEarn(achievement), Teardown()
function windowSuite.Run(env)
    local results = {}
    local ready, reason = env.Setup()
    for _, scenario in ipairs(windowSuite.Scenarios) do
        if not scenario.GameOnly then
            tinsert(results, RunScenario(env, scenario, ready, reason)) -- in game RunInFrames runs them, without the HeadlessOnly ones
        end
    end
    if ready then
        env.Teardown()
    end
    return results
end

-- [[ In-game environment: the real window ]] --

local gameEnv = {}
local observations = {}

local snapshot
function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    local current = addon.Settings.CurrentProfile("filters")
    if current == testProfile or current == secondProfile then
        return false, "the filter profile in use is the test's own, '" .. current .. "'"
    end
    if addon.Settings.Get("window.resetViewOnOpen") then
        return false, "Reset View on Open is on, which leaves no category to open again"
    end
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    local tabs = addon.Gui.Tabs[addonName]
    for _, tabName in ipairs({home, other}) do
        local button = tabs and tabs[tabName]
        if not (button and button:IsShown()) then
            return false, "the " .. tabName .. " tab is hidden (Options > Layout > Tabs)"
        end
    end
    picked = nil
    snapshot = {Shown = AchievementFrame:IsShown(), Selected = {}}
    local selectedButton = _G["AchievementFrameTab" .. tostring(PanelTemplates_GetSelectedTab(AchievementFrame))]
    for owner, ownerTabs in next, addon.Gui.Tabs do
        for tabName, button in next, ownerTabs do
            if button == selectedButton then
                snapshot.Tab = {owner, tabName}
            end
        end
    end
    for _, tabName in ipairs({home, other}) do
        snapshot.Selected[tabName] = addon.Tests.Selection.Tab(tabName).SelectedCategory
    end
    return true
end

function gameEnv.Close()
    if AchievementFrame:IsShown() then
        AchievementFrame:Hide()
    end
end

-- What the game's event does, without saving an earn that did not happen
function gameEnv.Earn(achievement)
    addon.MarkEarnedInWindow(achievement.Id)
end

function gameEnv.EarnUnseen()
end

function gameEnv.UndoEarn()
end

function gameEnv.Teardown()
    for _, tabName in ipairs({other, home}) do
        if snapshot.Selected[tabName] then
            KrowiAF_SelectCategory(snapshot.Selected[tabName])
        else
            OpenTab(tabName)
        end
        FullRecount()
    end
    if snapshot.Tab then
        KrowiAF_ToggleAchievementFrame(snapshot.Tab[1], snapshot.Tab[2], nil, true)
    end
    if not snapshot.Shown then
        gameEnv.Close()
    end
    snapshot = nil
end

-- [[ What the player waits for ]] --

local function EveryTabToCount()
    gameEnv.Close()
    addon.Counts.AllChanged()
end

-- Each: Before() untimed, Act() timed; the changes' own Undo puts them back
local measures = {
    {Name = "open the window, everything to count", Before = EveryTabToCount, Act = function() OpenTab(home) end},
    {Name = "open the window, nothing changed", Before = gameEnv.Close, Act = function() OpenTab(home) end},
    {Name = "switch to another tab, nothing changed", Before = function() end, Act = function() OpenTab(other) end},
    {Name = "fold a category open", Before = function()
        KrowiAF_SelectCategory(Pick().Category:GetTopLevel()) -- opens it
        KrowiAF_CategoriesFrame:SelectCategory(Pick().Category:GetTopLevel()) -- and closes it
    end, Act = function() KrowiAF_CategoriesFrame:SelectCategory(Pick().Category:GetTopLevel()) end, Grows = true},
    {Name = "a filter click", Before = function() end, Act = changes["filter-tab"].Do, After = changes["filter-tab"].Undo},
    {Name = "exclude an achievement", Before = function() end, Act = changes.exclude.Do, After = changes.exclude.Undo},
    {Name = "watch an achievement", Before = function() end, Act = changes.watch.Do, After = changes.watch.Undo},
    {Name = "an earn, the window open", Before = function() end, Act = function() gameEnv.Earn(Pick().Achievement) end, After = function() gameEnv.UndoEarn(Pick().Achievement) end},
    {Name = "what an earn tells the closed window", Before = gameEnv.Close, Act = function() gameEnv.Earn(Pick().Achievement) end, After = function() gameEnv.UndoEarn(Pick().Achievement) end}
}

local rounds = 5
local function Measure(measure)
    WithoutDelays(function()
        local times, rows = {}, nil
        for round = 0, rounds do -- the first round fills caches and gives the rows; the others are timed
            Fresh()
            measure.Before()
            local listed = #(Elements(KrowiAF_CategoriesFrame))
            local ok, problem = pcall(function()
                if round == 0 then
                    rows = CountRows(measure.Act)
                else
                    local started = debugprofilestop()
                    measure.Act()
                    times[round] = debugprofilestop() - started
                end
            end)
            if measure.After then -- also after an error: it puts the player's filter or list back
                measure.After()
            end
            if not ok then
                error(problem, 0)
            end
            assert(not measure.Grows or #(Elements(KrowiAF_CategoriesFrame)) > listed, "it did not show more categories")
        end
        sort(times)
        tinsert(observations, ("%s: %d achievements counted, %.1f ms (middle of %d, %.1f to %.1f)"):format(measure.Name, rows,
            times[math.ceil(rounds / 2)], rounds, times[1], times[rounds]))
    end)
end

-- One scenario or measure a frame, so no script holds them all: one the game cuts short ("script ran too long") would
-- leave the player's setting changed. Combat, where that limit is much lower, skips what is left; the window goes back when
-- it ends
local function RunInFrames(done)
    local results = {}
    local ready, reason = gameEnv.Setup()
    local index = 0
    local scenarios = {}
    for _, scenario in ipairs(windowSuite.Scenarios) do
        if not scenario.HeadlessOnly then
            tinsert(scenarios, scenario)
        end
    end
    wipe(observations)
    local fighting
    local function Finish()
        if ready and InCombatLockdown() then
            C_Timer.After(1, Finish)
            return
        end
        if ready then
            gameEnv.Teardown()
        end
        done(results, observations)
    end
    local function Next()
        index = index + 1
        local scenario = scenarios[index]
        local measure = ready and measures[index - #scenarios]
        fighting = fighting or InCombatLockdown()
        if fighting and scenario then
            tinsert(results, RunScenario(gameEnv, scenario, false, "combat started"))
        elseif fighting then
            tinsert(observations, "stopped: combat started")
            Finish()
            return
        elseif scenario then
            tinsert(results, RunScenario(gameEnv, scenario, ready, reason))
        elseif measure then
            local ok, problem = pcall(Measure, measure)
            if not ok then
                tinsert(observations, measure.Name .. " raised " .. tostring(problem))
            end
        else
            Finish()
            return
        end
        C_Timer.After(0, Next)
    end
    C_Timer.After(0, Next)
end

addon.Tests.Ready.window = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Async.window = true
addon.Tests.Suites.window = RunInFrames