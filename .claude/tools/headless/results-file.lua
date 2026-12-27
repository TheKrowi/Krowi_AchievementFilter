---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- What the achievement window shows, written to a file, so an old and a new build can be compared
-- (docs/work/2026-12-25-facts-progress-results, step 0): the counts, the merged small categories, the category list, the
-- achievement lists in their order, the Summary's bars and latest list, and search hits.
--
--   lua.exe results-file.lua <checkout> -out <file> [-client Retail|Classic] [-only <section>] [-numbers]
--   lua.exe results-file.lua -compare <old file> <new file>
--
-- lua.exe is the kit's vendored Lua 5.1. Run the same copy of this script against both checkouts: it takes the addon's files
-- and options-env.lua from <checkout>, the model from beside itself. A file is written fresh each time and never kept: a data patch changes it.
--
-- The model (what is earned, the date, the window) is window-model.lua's, next to this script.
-- Every tab, and Current Zone, Selected Zone, Tracking and the all-tabs filters (the Watch List), gets filters of its own
-- that differ from the others: with the same filters everywhere a count made under the wrong tab would look right.
--
-- Three kinds of sections, by the first word of the name:
--   drawn   what a player sees. It stays equal through a change that should change nothing.
--   stale   the counts on the category objects against a fresh full count, once every tab was drawn after the change. A line
--           names what kept an old number; none is right.
--   raw     the counts of a tab made with another tab selected, or with none. No player sees these.
-- With -numbers it also prints, per sequence, how often the change and the draw after it asked the game for an achievement
-- (exact, the same on every run) and the milliseconds. -only writes the sections with that text in their name; all of them
-- still run, since each shows the window as the ones before it left it.

local args = arg
local scriptDir = (args[0]:gsub("\\", "/"):match("^(.*)/[^/]*$")) or "."

local function Usage(message)
    io.stderr:write((message and (message .. "\n") or "") .. "usage: lua.exe results-file.lua <checkout> -out <file> [-client Retail|Classic] [-only <section>] [-numbers]\n"
        .. "       lua.exe results-file.lua -compare <old file> <new file>\n")
    os.exit(2)
end

local function ReadFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local text = f:read("*a")
    f:close()
    return text
end

-- [[ Compare ]] --
local function ReadSections(path)
    local text = ReadFile(path) or Usage("cannot read " .. path)
    local sections, order, current = {}, {}, nil
    for line in text:gmatch("[^\n]+") do
        local name = line:match("^## (.+)$")
        if name then
            current = {}
            sections[name] = current
            order[#order + 1] = name
        elseif current then
            current[#current + 1] = line
        end
    end
    return sections, order
end

if args[1] == "-compare" then
    if not args[2] or not args[3] then Usage("-compare needs two files") end
    local old, oldOrder = ReadSections(args[2])
    local new, newOrder = ReadSections(args[3])
    local equal, different = 0, 0
    if #oldOrder == 0 then Usage("no sections in " .. args[2]) end
    for _, name in ipairs(oldOrder) do
        local a, b = old[name], new[name]
        if not b then
            different = different + 1
            print("missing in the new file: " .. name)
        else
            local lines, first = 0, nil
            for i = 1, math.max(#a, #b) do
                if a[i] ~= b[i] then
                    lines = lines + 1
                    first = first or i
                end
            end
            local raised
            for i = 1, #b do raised = raised or b[i]:match("^ERROR .*") end
            if raised then
                different = different + 1
                print("raised: " .. name .. ": " .. raised:sub(1, 220))
            elseif lines == 0 then
                equal = equal + 1
            else
                different = different + 1
                print(("differs: %s, %d lines, first at line %d"):format(name, lines, first))
                print("  old " .. tostring(a[first]):sub(1, 220))
                print("  new " .. tostring(b[first]):sub(1, 220))
            end
        end
    end
    for _, name in ipairs(newOrder) do
        if not old[name] then
            different = different + 1
            print("only in the new file: " .. name)
        end
    end
    print(("%d sections equal, %d differ"):format(equal, different))
    os.exit(different == 0 and 0 or 1)
end

local root, outFile, onlyClient, onlySection, numbers
do
    local i = 1
    while i <= #args do
        local a = args[i]
        if a == "-out" then outFile, i = args[i + 1], i + 2
        elseif a == "-client" then onlyClient, i = args[i + 1], i + 2
        elseif a == "-only" then onlySection, i = args[i + 1], i + 2
        elseif a == "-numbers" then numbers, i = true, i + 1
        elseif not root then root, i = a, i + 1
        else Usage("unknown argument " .. a) end
    end
end
if not root or not outFile then Usage() end
if onlyClient and onlyClient ~= "Retail" and onlyClient ~= "Classic" then Usage("-client is Retail or Classic") end
root = root:gsub("\\", "/"):gsub("/$", "")
local model = assert(loadfile(scriptDir .. "/window-model.lua"))()
local Nothing, Anything, OpenWindow = model.Nothing, model.Anything, model.OpenWindow

os.remove(outFile) -- a run that stops halfway leaves no old file to compare

local failures = 0
local function Problem(text)
    failures = failures + 1
    io.stderr:write("PROBLEM " .. text .. "\n")
end

local function Boot(client, applyFilters)
    return model.Boot(root, client, { Filters = applyFilters, Problem = Problem })
end

-- [[ Filters ]] --

local function Hide(filters, section, ...)
    for i = 1, select("#", ...) do filters[section][(select(i, ...))] = false end
end

-- Filters that differ between every two tables a count can take
local function DistinctFilters(world)
    local profile = world.addon.Settings.GetObject("filters")
    local tabs = profile.Tabs
    Hide(tabs.Achievements, "Completion", "Completed")
    tabs.Achievements.SortBy.Criteria = "Name"
    Hide(tabs.Expansions, "HasReward", "No")
    tabs.Expansions.SortBy.Criteria, tabs.Expansions.SortBy.ReverseSort = "ID", true
    Hide(tabs.Events, "Obtainability", "PastObtainable")
    tabs.Events.SortBy.Criteria = "Completion"
    Hide(tabs.PvP, "Special", "FeatsOfStrength")
    tabs.PvP.Faction.Alliance, tabs.PvP.Faction.Horde = true, true
    tabs.PvP.SortBy.Criteria = "Points"
    Hide(tabs.Specials, "Completion", "NotCompleted")
    tabs.Specials.SortBy.ReverseSort = true
    Hide(profile.CurrentZone, "HasReward", "Yes")
    Hide(profile.SelectedZone, "Special", "FeatsOfStrength")
    profile.SelectedZone.CollapseSeries = false
    Hide(profile.TrackingAchievements, "Completion", "Completed")
    Hide(profile, "Faction", "Neutral")
    profile.Faction.Alliance = true
end

local function EachFilters(world, set)
    local profile = world.addon.Settings.GetObject("filters")
    set(profile)
    for _, name in ipairs({ "CurrentZone", "SelectedZone", "TrackingAchievements" }) do set(profile[name]) end
    for _, tabName in ipairs(world.addon.TabsOrder) do set(profile.Tabs[tabName]) end
end

local filterSets = {
    { Name = "default", Apply = function() end },
    { Name = "distinct", Apply = DistinctFilters },
    { Name = "character-only", Apply = function(world)
        DistinctFilters(world)
        world.addon.Settings.GetObject("filters").EarnedBy = "CharacterOnly"
        world.addon.Settings.Set("categories.watchList.ignoreFilters", false)
    end },
    { Name = "one-faction", Apply = function(world)
        DistinctFilters(world)
        EachFilters(world, function(filters) filters.Faction.Neutral, filters.Faction.Alliance, filters.Faction.Horde = true, false, true end)
        world.addon.Settings.Set("categories.watchList.ignoreFilters", false)
    end },
    { Name = "merge-off", Apply = function(world)
        DistinctFilters(world)
        world.addon.Settings.GetObject("filters").MergeSmallCategories = false
    end },
}

-- [[ What is written ]] --

local function Numbers(category)
    return ("%s/%s/%s/%s%s%s"):format(tostring(category.NumOfAch), tostring(category.NumOfCompAch), tostring(category.NumOfNotObtAch),
        tostring(category.NumOfFutureAch), category.ShowCollapseIcon and " +" or "", category.Merged and " merged" or "")
end

local function EachCategory(tab, func)
    local function Walk(category, path)
        path = path .. ">" .. category.Name
        func(category, path)
        for _, child in ipairs(category.Children or {}) do Walk(child, path) end
    end
    for _, category in ipairs(tab.Categories or {}) do Walk(category, tab.Name) end
end

local function WriteTree(out, tab)
    EachCategory(tab, function(category, path)
        local merged = {}
        for _, from in ipairs(category.MergedCategories or {}) do merged[#merged + 1] = from.Name end
        out[#out + 1] = path .. " " .. Numbers(category) .. (#merged > 0 and " takes in " .. table.concat(merged, ", ") or "")
    end)
end

local function WriteList(out, window)
    local ids = {}
    local provider = window.AchievementsFrame.ScrollBox.provider
    for _, element in ipairs(provider and provider.elements or {}) do
        ids[#ids + 1] = element.HeaderText and "[" .. element.HeaderText .. "]" or tostring(element.Id)
    end
    out[#out + 1] = "list " .. (#ids > 0 and table.concat(ids, " ") or "empty") .. (window.AchievementsFrame.Text.shown and ", text shown" or "")
end

-- What the open window shows now
local function WriteWindow(out, world)
    local window, addon = world.Window, world.addon
    local tab = world.Selection.Tab()
    out[#out + 1] = "tab " .. addon.Gui.SelectedTab.Index .. ", selected " .. (tab.SelectedCategory and tab.SelectedCategory:GetPath() or "nothing")
        .. ", achievement " .. tostring(tab.SelectedAchievement and tab.SelectedAchievement.Id)
    local provider = window.CategoriesFrame.ScrollBox.provider
    for _, category in ipairs(provider and provider.elements or {}) do
        out[#out + 1] = "row " .. category.Level .. " " .. category.Name .. " " .. Numbers(window.CategoriesFrame.ScrollBox.rows[category])
    end
    if window.SummaryFrame.shown then
        local summary = window.SummaryFrame
        local function Bar(bar) return ("%s %s/%s/%s/%s"):format(tostring(bar.Text), tostring(bar.NumOfAch), tostring(bar.NumOfCompAch), tostring(bar.NumOfNotObtAch), tostring(bar.NumOfFutureAch)) end
        out[#out + 1] = "summary total " .. Bar(summary.TotalStatusBar)
        for i = 1, summary.numBars or 0 do out[#out + 1] = "summary bar " .. Bar(summary.bars[i].Button) end
        out[#out + 1] = "summary latest " .. table.concat(summary.latest or {}, " ")
    end
    if window.AchievementsFrame.shown then WriteList(out, window) end
end

-- Every tab drawn once more, then what its objects say against a fresh full count
local function WriteStale(out, world)
    local addon, window = world.addon, world.Window
    for _, name in ipairs(addon.TabsOrder) do window.Tab(name) end
    for _, name in ipairs(addon.TabsOrder) do
        window.Tab(name)
        local before = {}
        EachCategory(addon.Tabs[name], function(category) before[category] = Numbers(category) end)
        for _, category in ipairs(addon.Tabs[name].Categories or {}) do category:GetAchievementNumbers() end
        EachCategory(addon.Tabs[name], function(category, path)
            if before[category] ~= Numbers(category) then
                out[#out + 1] = path .. " kept " .. before[category] .. ", a full count gives " .. Numbers(category)
            end
        end)
    end
    if #out == 0 then out[1] = "none" end
end

-- [[ The sections ]] --

local sections, lines = {}, {}
local function Section(name, write)
    local out = {}
    local ok, err = xpcall(function() write(out) end, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
    if not ok then
        Problem(name .. ": " .. err)
        out[#out + 1] = "ERROR " .. tostring(err):match("[^\n]*")
    end
    if onlySection and not name:find(onlySection, 1, true) then return end -- it still ran: the sections after it show what it left
    sections[#sections + 1] = name
    lines[#lines + 1] = "## " .. name
    for _, line in ipairs(out) do lines[#lines + 1] = (tostring(line):gsub("[\r\n]", " ")) end
end

local queries = { "alpha 1", "#86", "@criterion 10", "golf 4", "description 3", "nothing like this" }

local function WriteSearch(out, world)
    for _, onlyFiltered in ipairs({ false, true }) do
        world.addon.Settings.Set("searchBox.onlySearchFiltered", onlyFiltered)
        for _, query in ipairs(queries) do
            local ids = {}
            for _, achievement in ipairs(world.env.KrowiAF_SearchBoxFrameMixin.GetResults(query)) do ids[#ids + 1] = tostring(achievement.Id) end
            out[#out + 1] = (onlyFiltered and "filtered " or "all ") .. query .. ": " .. table.concat(ids, " ")
        end
    end
end

local function CountTab(tab)
    for _, category in ipairs(tab.Categories or {}) do category:GetAchievementNumbers() end
end

-- The n-th achievement of the tab, in tree order, that fits
local function Pick(world, tabName, n, fits)
    local found
    EachCategory(world.addon.Tabs[tabName], function(category)
        if found or category.HasFlexibleData or category.IsSummary then return end
        for _, achievement in ipairs(category.Achievements or {}) do
            if achievement.Category == category and achievement.Id % 97 ~= 0 and (not fits or fits(achievement)) then
                n = n - 1
                if n == 0 then
                    found = achievement
                    return
                end
            end
        end
    end)
    return assert(found, "no achievement to pick on " .. tabName)
end

local function NotEarned(achievement) return achievement.Id % 3 ~= 0 and not achievement.PreviousAchievements and achievement.Id % 7 ~= 0 end

local function FilterButton(world)
    return setmetatable({ menuBuilder = { KeyIsTrue = function(_, filters, keys) return world.addon.Util.ReadNestedKeys(filters, keys) end } },
        { __index = world.env.KrowiAF_AchievementFrameFilterButtonMixin })
end

local function Earn(world, achievement)
    world.Earned[achievement.Id] = true
    local reads = world.Reads
    world.addon.OnAchievementEarned(achievement.Id) -- Krowi_AchievementFilter.lua, on the game's event
    world.EventReads = world.Reads - reads
end

local function ShowResults(world, query)
    local searchBox = model.TodaysPart(world, "SearchBox", "KrowiAF_SearchBoxFrame", { Results = world.env.KrowiAF_SearchBoxFrameMixin.GetResults(query),
        GetText = function() return query end, ClearFocus = Nothing })
    local previews = { GetParent = function() return searchBox end, Hide = Nothing }
    world.env.KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin.OnClick({ GetParent = function() return previews end })
end

-- A row of the options pages (Options/Layout.lua), by the names it is registered under
local function OptionRow(world, category, row)
    local addon = world.addon
    local page = addon.Options.Registry.Get(addon.Metadata.Prefix .. "_Layout")
    return assert(page.args.AdjustableCategories.args[category].args[row], "no option " .. category .. "." .. row)
end

-- A sequence: Before draws, Change changes (its numbers are taken with the timers after it), After draws
local function DrawAll(world)
    for _, name in ipairs(world.addon.TabsOrder) do world.Window.Tab(name) end
end
local function OpenOn(name)
    return function(world)
        DrawAll(world)
        world.Window.Tab(name)
    end
end
local function ClosedAfter(name)
    return function(world)
        OpenOn(name)(world)
        world.Window.Close()
    end
end
local function ReopenOn(name)
    return function(world) world.Window.Open() world.Window.Tab(name) end
end

local sequences = {
    { Name = "open-cold", Before = Nothing, Change = function(world) world.Window.Tab("Expansions") end },
    { Name = "open-warm", Before = ClosedAfter("Expansions"), Change = function(world) world.Window.Open() end },
    { Name = "tab-switch", Before = OpenOn("Expansions"), Change = function(world) world.Window.Tab("Events") end },
    { Name = "fold-open", Before = OpenOn("Expansions"), Change = function(world)
        for _, category in ipairs(world.addon.Tabs.Expansions.Categories) do
            if category.Children and not category.IsSummary and not category.HasFlexibleData then return world.Window.CategoriesFrame:SelectCategory(category) end
        end
    end },
    { Name = "earn-open", Before = OpenOn("Expansions"), Change = function(world) Earn(world, Pick(world, "Expansions", 40, NotEarned)) end },
    { Name = "earn-list-open", Before = function(world)
        OpenOn("Expansions")(world)
        world.env.KrowiAF_SelectAchievement(Pick(world, "Expansions", 40, NotEarned))
    end, Change = function(world) Earn(world, Pick(world, "Expansions", 40, NotEarned)) end },
    { Name = "earn-closed-select", Before = ClosedAfter("Events"), Change = function(world)
        local achievement = Pick(world, "Expansions", 40, NotEarned)
        Earn(world, achievement)
        world.env.KrowiAF_SelectAchievement(achievement)
    end },
    { Name = "earn-closed-open", Before = ClosedAfter("Expansions"), Change = function(world)
        Earn(world, Pick(world, "Expansions", 40, NotEarned))
        world.Window.Open()
    end },
    { Name = "earn-select-within-second", Before = OpenOn("Expansions"), Change = function(world)
        local achievement = Pick(world, "Expansions", 40, NotEarned)
        Earn(world, achievement)
        world.env.KrowiAF_SelectAchievement(achievement)
    end },
    { Name = "earn-other-tab", Before = OpenOn("Expansions"), Change = function(world) Earn(world, Pick(world, "Events", 5, NotEarned)) end },
    { Name = "filter-own-tab", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnCheckboxSelect(world.addon.Tabs.Expansions.Filters, { "Completion", "Completed" }, true)
    end },
    { Name = "filter-other-tab", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnCheckboxSelect(world.addon.Tabs.Events.Filters, { "Completion", "Completed" }, true)
    end },
    { Name = "filter-all-tabs", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnCheckboxSelect(world.addon.Settings.GetObject("filters"), { "Completion", "Completed" }, true)
    end },
    { Name = "filter-current-zone", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnCheckboxSelect(world.addon.Settings.GetObject("filters").CurrentZone, { "Completion", "Completed" }, true)
    end },
    { Name = "filter-merge", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnCheckboxSelect(world.addon.Settings.GetObject("filters"), { "MergeSmallCategories" })
    end },
    { Name = "filter-earned-by", Before = OpenOn("Expansions"), Change = function(world)
        FilterButton(world):OnRadioSelect(world.addon.Settings.GetObject("filters"), { "EarnedBy" }, "CharacterOnly")
    end },
    { Name = "filter-sort", Before = function(world)
        OpenOn("Expansions")(world)
        world.env.KrowiAF_SelectAchievement(Pick(world, "Expansions", 40))
    end, Change = function(world) FilterButton(world):OnRadioSelect(world.addon.Tabs.Expansions.Filters, { "SortBy", "Criteria" }, "Name", true) end },
    { Name = "exclude", Before = OpenOn("Expansions"), Change = function(world) world.addon.ExcludeAchievement(Pick(world, "Expansions", 40)) end },
    { Name = "exclude-include", Before = function(world)
        OpenOn("Expansions")(world)
        world.addon.ExcludeAchievement(Pick(world, "Expansions", 40))
    end, Change = function(world) world.addon.IncludeAchievement(Pick(world, "Expansions", 40)) end },
    { Name = "watch", Before = OpenOn("Expansions"), Change = function(world) world.addon.WatchAchievement(Pick(world, "Expansions", 40)) end },
    { Name = "watch-clear", Before = function(world)
        OpenOn("Expansions")(world)
        world.addon.WatchAchievement(Pick(world, "Expansions", 40))
    end, Change = function(world) world.addon.ClearWatchAchievement(Pick(world, "Expansions", 40)) end },
    { Name = "watch-closed", Before = ClosedAfter("Expansions"), Change = function(world) world.addon.WatchAchievement(Pick(world, "Events", 3)) end, After = ReopenOn("Expansions") },
    { Name = "watch-clear-all", Before = OpenOn("Expansions"), Change = function(world) OptionRow(world, "WatchList", "ClearAll").func() end },
    { Name = "watch-sub-categories", Before = OpenOn("Expansions"), Change = function(world) OptionRow(world, "WatchList", "ShowWatchedSubCategories").set(nil, true) end },
    { Name = "exclude-hide-category", Before = OpenOn("Expansions"), Change = function(world) OptionRow(world, "Excluded", "Show").set(nil, false) end },
    { Name = "exclude-include-all", Before = OpenOn("Expansions"), Change = function(world) OptionRow(world, "Excluded", "IncludeAll").func() end },
    { Name = "merge-threshold", Before = OpenOn("Expansions"), Change = function(world) world.addon.Settings.Set("categories.mergeSmallThreshold", 2) end },
    { Name = "profile-switch", Before = OpenOn("Expansions"), Change = function(world) world.addon.Settings.SetProfile("filters", "Other") end },
    { Name = "profile-switch-closed", Before = ClosedAfter("Expansions"), Change = function(world) world.addon.Settings.SetProfile("filters", "Other") end, After = ReopenOn("Expansions") },
    { Name = "zone", Before = OpenOn("Expansions"), Change = function(world)
        world.Map = world.Maps[2]
        world.Window.Tab("Events")
    end },
    { Name = "zone-shown", Before = function(world)
        OpenOn("Expansions")(world)
        world.env.KrowiAF_OpenCurrentZone()
    end, Change = function(world)
        world.Map = world.Maps[2]
        world.Window.Close()
        world.Window.Open()
    end },
    { Name = "selected-zone", Before = OpenOn("Expansions"), Change = function(world)
        world.env.KrowiAF_WorldMapButtonMixin.OnClick({ Achievements = world.addon.GetAchievementsInZone(world.Maps[3], true), Text = "Zone" })
    end },
    { Name = "search-results", Before = OpenOn("Events"), Change = function(world) ShowResults(world, "golf 4") end },
    { Name = "search-results-again", Before = function(world)
        OpenOn("Events")(world)
        ShowResults(world, "golf 4")
    end, Change = function(world) ShowResults(world, "alpha 1") end },
}

local function CheckErrors(world, name)
    for i = world.ErrorsBefore + 1, #world.Ctx.Errors do
        Problem(name .. ": " .. world.Ctx.Errors[i])
        lines[#lines + 1] = "ERROR " .. tostring(world.Ctx.Errors[i]):match("[^\r\n]*") -- under the last section, so -compare sees it
    end
    world.ErrorsBefore = #world.Ctx.Errors
end

local numberLines = {}
local function RunClient(client)
    for _, set in ipairs(filterSets) do
        local prefix = client .. " " .. set.Name
        local world = Boot(client, set.Apply)
        local addon = world.addon
        local excluded, watched = 0, 0
        for _, tabName in ipairs({ "Expansions", "Events", "PvP" }) do -- a few on both lists
            for n = 1, 9, 2 do
                addon.WatchAchievement(Pick(world, tabName, n), false)
                addon.ExcludeAchievement(Pick(world, tabName, n * 6), false)
                excluded, watched = excluded + 1, watched + 1
            end
        end
        local window = OpenWindow(world)
        for _, tabName in ipairs(addon.TabsOrder) do
            Section("drawn " .. prefix .. " " .. tabName, function(out)
                window.Tab(tabName)
                WriteWindow(out, world)
                WriteTree(out, addon.Tabs[tabName])
                -- the lists: every special category and each twelfth of the others
                local n = 0
                local chosen = {}
                EachCategory(addon.Tabs[tabName], function(category)
                    if category.IsSummary then return end
                    n = n + 1
                    if category.HasFlexibleData or n % 12 == 0 then chosen[#chosen + 1] = category end
                end)
                for _, category in ipairs(chosen) do
                    world.env.KrowiAF_SelectCategory(category)
                    out[#out + 1] = "category " .. category:GetPath() .. " shows " .. world.Selection.Tab().SelectedCategory:GetPath()
                    WriteList(out, window)
                end
            end)
        end
        Section("drawn " .. prefix .. " search", function(out) WriteSearch(out, world) end)
        Section("stale " .. prefix, function(out) WriteStale(out, world) end)
        for _, selected in ipairs({ "none", "another" }) do
            Section("raw " .. prefix .. " " .. selected .. " selected", function(out)
                for i, tabName in ipairs(addon.TabsOrder) do
                    world.Selection.SetOpen(selected == "another" and addon.TabsOrder[i % #addon.TabsOrder + 1] or nil)
                    CountTab(addon.Tabs[tabName])
                    WriteTree(out, addon.Tabs[tabName])
                end
            end)
        end
        CheckErrors(world, prefix)
    end
    for _, sequence in ipairs(sequences) do
        local name = client .. " sequence " .. sequence.Name
        local world = Boot(client, DistinctFilters)
        OpenWindow(world)
        Section("drawn " .. name, function(out)
            sequence.Before(world)
            world.RunTimers()
            collectgarbage("collect")
            local reads, start = world.Reads, os.clock()
            sequence.Change(world)
            world.RunTimers()
            local line = ("%-46s %7d reads %8.1f ms%s"):format(name, world.Reads - reads, (os.clock() - start) * 1000,
                world.EventReads and ("   in the earn event " .. world.EventReads .. " reads") or "")
            if sequence.After then
                reads = world.Reads
                sequence.After(world)
                line = line .. "   then opening again " .. (world.Reads - reads) .. " reads"
            end
            numberLines[#numberLines + 1] = line
            WriteWindow(out, world)
            for _, tabName in ipairs(world.addon.TabsOrder) do
                world.Window.Tab(tabName)
                WriteWindow(out, world)
            end
        end)
        Section("stale " .. name, function(out) WriteStale(out, world) end)
        CheckErrors(world, name)
    end
end

for _, client in ipairs({ "Retail", "Classic" }) do
    if not onlyClient or onlyClient == client then RunClient(client) end
end

if #sections == 0 then Usage("no section has " .. tostring(onlySection) .. " in its name") end
local f = assert(io.open(outFile, "wb"))
f:write(table.concat(lines, "\n"), "\n")
f:close()
if numbers then
    for _, line in ipairs(numberLines) do print(line) end
end
print(("%d sections, %d lines, %d problems: %s"):format(#sections, #lines, failures, outFile))
os.exit(failures == 0 and 0 or 1)