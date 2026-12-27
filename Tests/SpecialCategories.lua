local _, addon = ...
addon.Tests.SpecialCategories = {}
local special = addon.Tests.SpecialCategories

-- Membership of the Watch List, Excluded and Tracking Achievements categories and the rebuilds their
-- layout options trigger. A scenario adds fake achievements to one of those categories, drives the
-- code paths a user reaches from the layout options (Show Sub Categories, Show Excluded Category, the
-- character-specific reload) and records how one fake achievement sits in the category tree afterwards:
-- where it is placed under the enabled roots, whether every root has it exactly once, how many mirror
-- nodes of its own category chain exist, and whether the back references the achievement keeps
-- (WatchListCategories, ExcludedCategories, or Category/MoreCategories for tracking) all point at live
-- nodes. Recorded is the behaviour of the current code, verified in game (Retail 12.1.0, 2026-09-20, every
-- line identical to the headless run); Target the desired behaviour.
-- The same scenarios run in game (/kaftest special) through the real option setters in Options/Layout.lua,
-- and headlessly (.claude/tools/headless/run-tests.lua) against the real Objects/, Data/SpecialCategories.lua,
-- Data/SpecialCategoryAchievements.lua and SavedVariables/Achievements.lua with the frames stubbed; there
-- the rebuild is the reset-and-reload pair the option setters call, without the frame updates.
--
-- The fakes are three Achievement objects with ids no client has, registered in addon.Data.Achievements
-- for the duration of the run: A and B sit in a three-level category chain of their own (Tab > Expansion >
-- Zone, so a mirrored sub-category tree has three nodes), N has no category, which is how an uncategorized
-- tracking achievement looks. Every scenario starts and ends with the fakes removed from the saved
-- variables and the trees rebuilt, and the in-game run snapshots the player's watched and excluded
-- achievements and the four layout options first and restores them afterwards, so nothing of the
-- player's own state changes. The observation only looks at the fakes, so the player's own watched,
-- excluded and tracking achievements do not show up in the lines.
--
-- Until 101.0 the option setters called two functions that no longer existed (see the changelog), so the
-- in-game side of every rebuild scenario raised a Lua error after emptying the tree. With the reset
-- functions doing only what the old inline loops did (roots emptied, nothing else), 15 of these scenarios
-- fail headlessly with stale or doubled back references (links=stale:N, links=4/2, refs=4/2; checked
-- 2026-09-19 by mutating the two cleanup calls). The two uncategorized-tree scenarios found a second defect
-- while being written: with sub-categories on, the first root's AddAchievement made itself the Category of
-- an uncategorized tracking achievement and the next root then mirrored that root's chain under itself
-- (placed=[.;Achievements/Tracking Achievements] nested=yes); fixed in the same change.

local namePrefix = "KAF Test "
local fakeIds = {A = 999999001, B = 999999002, N = 999999003}
local fakes, fakeCategories

-- Steps: add:<fake> | remove:<fake> (not for tracking) | sub:on|off (Show Sub Categories, rebuilds) |
-- rebuild (the sub-categories setter with its current value) | reload (ReloadWatchedAchievements, the
-- character-specific path, Watch List only) | show:on|off (Show Excluded Category, Excluded only).
-- Observe: the fake whose placement is recorded, A when omitted.
special.Scenarios = {
    -- Watch List
    {Kind = "WatchList", Name = "watch-flat", Steps = {"add:A"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-tree", Steps = {"sub:on", "add:A"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-unwatch-flat", Steps = {"add:A", "remove:A"},
        Recorded = "placed=[-] roots=none perroot=0 testnodes=0 links=none saved=no flag=off"},
    {Kind = "WatchList", Name = "watch-unwatch-tree", Steps = {"sub:on", "add:A", "remove:A"},
        Recorded = "placed=[-] roots=none perroot=0 testnodes=0 links=none saved=no flag=off"}, -- the emptied chain is pruned
    {Kind = "WatchList", Name = "watch-rebuild-tree", Steps = {"sub:on", "add:A", "rebuild"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-rebuild-then-unwatch", Steps = {"sub:on", "add:A", "add:B", "rebuild", "remove:A"}, Observe = "B",
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"}, -- the 100.4 RemoveCategory case: B's chain survives A's unwatch after a rebuild
    {Kind = "WatchList", Name = "watch-sub-off", Steps = {"sub:on", "add:A", "sub:off"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-sub-on-after-flat", Steps = {"add:A", "sub:on"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-reload", Steps = {"sub:on", "add:A", "reload"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    -- Excluded (Show Excluded Category is on unless a step turns it off)
    {Kind = "Excluded", Name = "excluded-flat", Steps = {"add:A"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-tree", Steps = {"sub:on", "add:A"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-include-tree", Steps = {"sub:on", "add:A", "remove:A"},
        Recorded = "placed=[-] roots=none perroot=0 testnodes=0 links=none saved=no flag=off"},
    {Kind = "Excluded", Name = "excluded-rebuild-tree", Steps = {"sub:on", "add:A", "rebuild"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-rebuild-then-include", Steps = {"sub:on", "add:A", "add:B", "rebuild", "remove:A"}, Observe = "B",
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-sub-off", Steps = {"sub:on", "add:A", "sub:off"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-hidden", Steps = {"add:A", "show:off"},
        Recorded = "placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on"}, -- still excluded, only the category is gone
    {Kind = "Excluded", Name = "excluded-hidden-then-shown", Steps = {"add:A", "show:off", "show:on"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-added-while-hidden", Steps = {"show:off", "add:A", "show:on"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- Tracking Achievements
    {Kind = "TrackingAchievements", Name = "tracking-flat", Steps = {"add:A"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=own refs=1/root nested=no"},
    {Kind = "TrackingAchievements", Name = "tracking-tree", Steps = {"sub:on", "add:A"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no"},
    {Kind = "TrackingAchievements", Name = "tracking-uncategorized", Steps = {"add:N"}, Observe = "N",
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=root refs=1/root nested=no"}, -- AddAchievement makes the first root the achievement's Category
    {Kind = "TrackingAchievements", Name = "tracking-rebuild-flat", Steps = {"add:A", "rebuild"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=own refs=1/root nested=no"},
    {Kind = "TrackingAchievements", Name = "tracking-rebuild-tree", Steps = {"sub:on", "add:A", "rebuild"},
        Recorded = "placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no"},
    {Kind = "TrackingAchievements", Name = "tracking-rebuild-uncategorized", Steps = {"add:N", "rebuild"}, Observe = "N",
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=root refs=1/root nested=no"},
    {Kind = "TrackingAchievements", Name = "tracking-uncategorized-tree", Steps = {"sub:on", "add:N"}, Observe = "N",
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=root refs=1/root nested=no"}, -- no category, so nothing to mirror: it stays on the root
    {Kind = "TrackingAchievements", Name = "tracking-rebuild-uncategorized-tree", Steps = {"sub:on", "add:N", "rebuild"}, Observe = "N",
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=root refs=1/root nested=no"}, -- before 101.0 the root, now the achievement's Category, was mirrored under itself
    {Kind = "TrackingAchievements", Name = "tracking-sub-off", Steps = {"sub:on", "add:A", "sub:off"},
        Recorded = "placed=[.] roots=all perroot=1 testnodes=0 category=own refs=1/root nested=no"}
}

-- Time Limited and the calendar (docs/work/2026-12-05-calendar-month-jump): how many of the Time Limited categories (one
-- per tab) hold a fake achievement whose holiday is going on, right after Time Limited's fill at the end of the login
-- load, then once the calendar can be read again and something reads it (a row, a tooltip, the reminders' tick): "at
-- login <n> of <tabs>, later <n> of <tabs>". A timer the fill starts runs before each count, as the next frame would.
-- Each story starts on a fresh holiday cache. calendar-open-at-login: Blizzard's calendar open at the end of the load,
-- then closed. restricted-at-login: the calendar's values secret at the end of the load, as after a login inside a
-- restricted place, then PLAYER_ENTERING_WORLD on leaving. normal-login: the calendar closed and readable. Headless only,
-- on the runner's models of Blizzard's calendar and of the fake's obtainable state (env.Calendar,
-- env.AddHolidayAchievement); SKIP in game, where test code never opens Blizzard's calendar (its OnShow would run tainted)
-- and the game's C_Calendar cannot be swapped for a model. Until 2026-12-05 the fill built the cache with the calendar
-- open (which moved it to today's month: the events suite's CalendarMonth scenarios), "at login 2 of 2, later 2 of 2", and
-- a fill that met secret values never got the holiday back before a reload, "at login 0 of 2, later 0 of 2"; now Time
-- Limited adds it once the cache builds, as Krowi asked on 2026-12-05 ("catch edge").
special.TimeLimitedScenarios = {
    {Name = "time-limited-calendar-open-at-login", Story = "calendar-open-at-login",
        Recorded = "at login 0 of 2, later 2 of 2", Target = "at login 0 of 2, later 2 of 2"},
    {Name = "time-limited-restricted-at-login", Story = "restricted-at-login",
        Recorded = "at login 0 of 2, later 2 of 2", Target = "at login 0 of 2, later 2 of 2"},
    {Name = "time-limited-normal-login", Story = "normal-login",
        Recorded = "at login 2 of 2, later 2 of 2", Target = "at login 2 of 2, later 2 of 2"}
}
local holidayFakeId = 999999004

-- What each kind is made of. Roots: the special category per tab; Enabled: the tab shows that category;
-- ListName: the per-achievement list of mirror nodes (none for tracking, which uses Category/MoreCategories)
local kinds = {
    WatchList = {
        Roots = function() return addon.SpecialCategories.WatchList end,
        Enabled = function(i) return addon.Settings.GetEntry("categories.shownOnTab", "WatchList", i) end,
        SubCategoriesKey = "categories.watchList.showSubCategories",
        ListName = "WatchListCategories",
        Add = function(achievement) addon.WatchAchievement(achievement, false) end,
        Remove = function(achievement) addon.ClearWatchAchievement(achievement, false) end,
        Saved = function(achievement) return addon.SavedVariables.Achievements.Get("Watched")[achievement.Id] ~= nil end,
        Flag = function(achievement) return achievement.IsWatched == true end,
        Fill = function() addon.SpecialCategories.LoadWatchedAchievements() end
    },
    Excluded = {
        Roots = function() return addon.SpecialCategories.Excluded end,
        Enabled = function(i) return addon.Settings.GetEntry("categories.shownOnTab", "Excluded", i) end,
        SubCategoriesKey = "categories.excluded.showSubCategories",
        ListName = "ExcludedCategories",
        Add = function(achievement) addon.ExcludeAchievement(achievement, false) end,
        Remove = function(achievement) addon.IncludeAchievement(achievement, false) end,
        Saved = function(achievement)
            local excluded = addon.SavedVariables.SavedData.Get("ExcludedAchievements")
            return excluded ~= nil and excluded[achievement.Id] ~= nil
        end,
        Flag = function(achievement) return achievement.IsExcluded == true end,
        Fill = function() addon.SpecialCategories.LoadExcludedAchievements() end
    },
    TrackingAchievements = {
        Roots = function() return addon.SpecialCategories.TrackingAchievements end,
        Enabled = function(i) return addon.Settings.GetEntry("categories.shownOnTab", "TrackingAchievements", i) end,
        SubCategoriesKey = "categories.trackingAchievements.showSubCategories",
        Add = function(achievement)
            addon.TrackingAchievements[achievement.Id] = true -- what the cache build records, so the reload finds it
            addon.AddToTrackingAchievementsCategories(achievement, false)
        end,
        Fill = function() addon.SpecialCategories.LoadTrackingAchievements() end
    }
}
special.Kinds = kinds

-- [[ Fakes ]] --

local function CreateFakes()
    local category = addon.Objects.Category
    local tab = category:New(-9990001, namePrefix .. "Tab")
    local expansion = tab:AddCategory(category:New(-9990002, namePrefix .. "Expansion"))
    local zone = expansion:AddCategory(category:New(-9990003, namePrefix .. "Zone"))
    fakeCategories = {tab, expansion, zone}
    fakes = {}
    for key, id in next, fakeIds do
        local achievement = addon.Objects.Achievement:New(id)
        if key ~= "N" then
            zone:AddAchievement(achievement)
        end
        fakes[key] = achievement
        addon.Data.Achievements[id] = achievement
    end
end

local function DestroyFakes()
    for _, id in next, fakeIds do
        addon.Data.Achievements[id] = nil
    end
    fakes, fakeCategories = nil, nil
end

-- Back to the state right after CreateFakes: no flags, no back references, nothing in the saved variables
local function ResetFake(achievement)
    achievement.IsWatched, achievement.IsExcluded = nil, nil
    achievement.WatchListCategories, achievement.ExcludedCategories, achievement.MoreCategories = nil, nil, nil
    achievement.Category = achievement ~= fakes.N and fakeCategories[3] or nil
    addon.SavedVariables.Achievements.DropWatched(achievement.Id)
    addon.SavedVariables.SavedData.Include(achievement.Id)
    addon.TrackingAchievements[achievement.Id] = nil
end

-- [[ Observation: the state of one fake in one kind's trees, as a single line ]] --

local function Strip(name)
    if name:find(namePrefix, 1, true) == 1 then
        return name:sub(#namePrefix + 1)
    end
    return name
end

local function Contains(category, achievement)
    for _, entry in next, category.Achievements or {} do
        if entry == achievement then
            return true
        end
    end
    return false
end

local function FindPlacements(category, achievement, path, found)
    if Contains(category, achievement) then
        tinsert(found, path == "" and "." or path)
    end
    for _, child in next, category.Children or {} do
        FindPlacements(child, achievement, path == "" and Strip(child.Name) or (path .. "/" .. Strip(child.Name)), found)
    end
    return found
end

local function IsWithin(root, node)
    while node do
        if node == root then
            return true
        end
        node = node.Parent
    end
    return false
end

local function CountTestNodes(category) -- mirror nodes of the fakes' own category chain
    local count = 0
    for _, child in next, category.Children or {} do
        if child.Name:find(namePrefix, 1, true) == 1 then
            count = count + 1
        end
        count = count + CountTestNodes(child)
    end
    return count
end

local function HasNestedRoot(root, category) -- a node anywhere below the root carrying the root's own name
    for _, child in next, (category or root).Children or {} do
        if child.Name == root.Name or HasNestedRoot(root, child) then
            return true
        end
    end
    return false
end

local function EnabledRoots(kind)
    local roots = {}
    for i, root in ipairs(kind.Roots()) do
        if kind.Enabled(i) then
            tinsert(roots, root)
        end
    end
    return roots
end

local function Ratio(count, total)
    if count == 0 then
        return "none"
    elseif count == total then
        return "all"
    end
    return ("%d/%d"):format(count, total)
end

function special.Observe(kindName, achievement)
    local kind = kinds[kindName]
    local roots = EnabledRoots(kind)
    local paths, seen = {}, {}
    local placedIn, perRoot, testNodes = 0, 0, 0
    for _, root in ipairs(roots) do
        local found = FindPlacements(root, achievement, "", {})
        if #found > 0 then
            placedIn = placedIn + 1
        end
        perRoot = max(perRoot, #found)
        for _, path in ipairs(found) do
            if not seen[path] then
                seen[path] = true
                tinsert(paths, path)
            end
        end
        testNodes = max(testNodes, CountTestNodes(root))
    end
    sort(paths)
    local text = ("placed=[%s] roots=%s perroot=%d testnodes=%d"):format(#paths > 0 and table.concat(paths, ";") or "-", Ratio(placedIn, #roots), perRoot, testNodes)

    if kind.ListName then
        local list = achievement[kind.ListName]
        local links
        if not list or #list == 0 then
            links = placedIn == 0 and "none" or "missing"
        else
            local stale = 0
            for _, node in ipairs(list) do
                local live = Contains(node, achievement)
                if live then
                    live = false
                    for _, root in ipairs(roots) do
                        if IsWithin(root, node) then
                            live = true
                        end
                    end
                end
                if not live then
                    stale = stale + 1
                end
            end
            if stale > 0 then
                links = "stale:" .. stale
            elseif #list == placedIn then
                links = "ok"
            else
                links = ("%d/%d"):format(#list, placedIn)
            end
        end
        return text .. (" links=%s saved=%s flag=%s"):format(links, kind.Saved(achievement) and "yes" or "no", kind.Flag(achievement) and "on" or "off")
    end

    -- Tracking: AddAchievement wires the node into Category or MoreCategories instead of a list
    local categoryText, refs = "none", 0
    if achievement.Category then
        categoryText = achievement.Category == fakeCategories[3] and "own" or "other"
        for _, root in ipairs(roots) do
            if achievement.Category == root then
                categoryText, refs = "root", 1
            elseif IsWithin(root, achievement.Category) then
                categoryText, refs = "mirror", 1
            end
        end
    end
    for _, node in next, achievement.MoreCategories or {} do
        for _, root in ipairs(roots) do
            if IsWithin(root, node) then
                refs = refs + 1
                break
            end
        end
    end
    local nested = false
    for _, root in ipairs(roots) do
        if HasNestedRoot(root) then
            nested = true
        end
    end
    local refsText = refs == 0 and "none" or (refs == #roots and "1/root" or ("%d/%d"):format(refs, #roots))
    return text .. (" category=%s refs=%s nested=%s"):format(categoryText, refsText, nested and "yes" or "no")
end

-- [[ Scenarios ]] --

-- env: Setup() -> ok[, reason], Teardown(), SetSubCategories(kindName, on) (sets Show Sub Categories and
-- rebuilds), SetExcludedShown(on), Rebuild(kindName) (the sub-categories setter with its current value)
local function RunStep(env, kindName, step)
    local verb, argument = step:match("^(%a+):?(%w*)$")
    local kind = kinds[kindName]
    if verb == "add" then
        kind.Add(fakes[argument])
    elseif verb == "remove" then
        kind.Remove(fakes[argument])
    elseif verb == "sub" then
        env.SetSubCategories(kindName, argument == "on")
    elseif verb == "show" then
        env.SetExcludedShown(argument == "on")
    elseif verb == "rebuild" then
        env.Rebuild(kindName)
    elseif verb == "reload" then
        addon.SpecialCategories.ReloadWatchedAchievements()
    else
        error("unknown step " .. step)
    end
end

-- Fakes out of the saved variables and the flags, then the kind's tree rebuilt without them
local function ResetKind(env, kindName)
    for _, achievement in next, fakes do
        ResetFake(achievement)
    end
    env.SetSubCategories(kindName, false)
    if kindName == "Excluded" then
        env.SetExcludedShown(true)
    end
end

local function RunScenario(env, scenario)
    ResetKind(env, scenario.Kind)
    local ok, err = pcall(function()
        for _, step in ipairs(scenario.Steps) do
            RunStep(env, scenario.Kind, step)
        end
    end)
    local got
    if ok then
        got = special.Observe(scenario.Kind, fakes[scenario.Observe or "A"])
    else
        got = "error: " .. (tostring(err):gsub("^.-:%d+: ", ""))
    end
    pcall(ResetKind, env, scenario.Kind)

    local target = scenario.Target or scenario.Recorded
    local status = got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet = got == target
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("special/%s: %s steps=[%s] observe=%s recorded=[%s] got=[%s] %s"):format(scenario.Name, status, table.concat(scenario.Steps, ","), scenario.Observe or "A", scenario.Recorded, got, targetMet and "target met" or ("target=[%s] open"):format(target))
    }
end

local function CountTimeLimited(achievement)
    local roots, holding = addon.SpecialCategories.TimeLimited, 0
    for _, category in ipairs(roots) do
        for _, listed in ipairs(category.Achievements or {}) do
            if listed == achievement then
                holding = holding + 1
            end
        end
    end
    return ("%d of %d"):format(holding, #roots)
end

-- env.Calendar, env.AddHolidayAchievement, env.RemoveHolidayAchievement: the headless runner's only
local function TellTimeLimitedStory(env, scenario)
    local calendar = env.Calendar
    calendar.Install()
    local holiday
    local ok, got = pcall(function()
        calendar.Fresh()
        holiday = env.AddHolidayAchievement(holidayFakeId, calendar.HolidayId)
        if scenario.Story == "calendar-open-at-login" then
            calendar.Show()
        elseif scenario.Story == "restricted-at-login" then
            calendar.Secret = true
        end
        local tasks = {} -- every list's, as the login load queues them
        addon.SpecialCategories.AddFillTasks(tasks)
        for _, task in ipairs(tasks) do
            task[1](unpack(task, 2))
        end
        calendar.RunTimers()
        local atLogin = CountTimeLimited(holiday)
        if scenario.Story == "calendar-open-at-login" then
            calendar.Hide()
        elseif scenario.Story == "restricted-at-login" then
            calendar.Secret = false
            addon.EventData.ClearCalendarEventsCacheDeferral()
        end
        addon.EventData.GetNextEventOccurance(calendar.HolidayId)
        calendar.RunTimers()
        return ("at login %s, later %s"):format(atLogin, CountTimeLimited(holiday))
    end)
    if holiday then
        env.RemoveHolidayAchievement(holiday)
    end
    calendar.Remove()
    if not ok then
        got = "error: " .. (tostring(got):gsub("^.-:%d+: ", ""))
    end
    local status = got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet = got == scenario.Target
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("special/%s: %s story=%s recorded=[%s] got=[%s] %s"):format(scenario.Name, status, scenario.Story, scenario.Recorded, got, targetMet and "target met" or ("target=[%s] open"):format(scenario.Target))
    }
end

local function RunTimeLimitedScenarios(env, results)
    for _, scenario in ipairs(special.TimeLimitedScenarios) do
        if env.Calendar then
            tinsert(results, TellTimeLimitedStory(env, scenario))
        else
            tinsert(results, {Name = scenario.Name, Status = "SKIP", Line = ("special/%s: SKIP needs a model of Blizzard's calendar: test code never opens it, and the game's C_Calendar cannot be swapped for a model; the headless run has one"):format(scenario.Name)})
        end
    end
end

function special.Run(env)
    local results = {}
    local ready, reason = env.Setup()
    if not ready then
        for _, scenario in ipairs(special.Scenarios) do
            tinsert(results, {Name = scenario.Name, Status = "SKIP", Line = ("special/%s: SKIP %s"):format(scenario.Name, reason)})
        end
        for _, scenario in ipairs(special.TimeLimitedScenarios) do
            tinsert(results, {Name = scenario.Name, Status = "SKIP", Line = ("special/%s: SKIP %s"):format(scenario.Name, reason)})
        end
        return results
    end
    CreateFakes()
    for _, scenario in ipairs(special.Scenarios) do
        tinsert(results, RunScenario(env, scenario))
    end
    DestroyFakes()
    env.Teardown()
    RunTimeLimitedScenarios(env, results)
    return results
end

-- [[ In-game environment: the real option setters, the real frames ]] --

local gameEnv = {}
special.GameEnv = gameEnv
local observations = {}
special.Observations = observations

-- The AceConfig tables Options/Layout.lua injects; their set functions are the code paths under test
local optionPaths = {
    WatchList = "Layout.args.AdjustableCategories.args.WatchList.args.ShowWatchedSubCategories",
    Excluded = "Layout.args.AdjustableCategories.args.Excluded.args.ShowExcludedSubCategories",
    TrackingAchievements = "Layout.args.AdjustableCategories.args.TrackingAchievements.args.ShowTrackingSubCategories",
    ExcludedShow = "Layout.args.AdjustableCategories.args.Excluded.args.Show"
}

local function Option(key)
    return addon.InjectOptions:GetTable(optionPaths[key])
end

local snapshot, frameWasShown

function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    for key in next, optionPaths do
        if not Option(key) then
            return false, "layout option " .. key .. " is not injected"
        end
    end
    frameWasShown = AchievementFrame and AchievementFrame:IsShown()
    KrowiAF_ToggleAchievementFrame("Krowi_AchievementFilter", "Achievements", nil, true) -- the setters do nothing while no tab of the addon is selected
    if not addon.Gui.SelectedTab then
        return false, "could not select the addon's Achievements tab"
    end
    local settings = addon.Settings
    snapshot = {
        Watched = CopyTable(addon.SavedVariables.Achievements.Get("Watched")),
        Excluded = addon.SavedVariables.SavedData.Get("ExcludedAchievements") and CopyTable(addon.SavedVariables.SavedData.Get("ExcludedAchievements")) or nil,
        WatchListSub = settings.Get("categories.watchList.showSubCategories"),
        ExcludedSub = settings.Get("categories.excluded.showSubCategories"),
        ExcludedShow = settings.Get("categories.excluded.show"),
        TrackingSub = settings.Get("categories.trackingAchievements.showSubCategories")
    }
    for kindName, kind in next, kinds do
        tinsert(observations, ("%s: %d of %d tabs enabled"):format(kindName, #EnabledRoots(kind), #kind.Roots()))
    end
    tinsert(observations, "character-specific watch list: " .. tostring(settings.Get("categories.watchList.characterSpecific") == true))
    return true
end

function gameEnv.Teardown()
    addon.SavedVariables.Achievements.RestoreWatched(snapshot.Watched)
    addon.SavedVariables.SavedData.RestoreExcluded(snapshot.Excluded)
    gameEnv.SetSubCategories("WatchList", snapshot.WatchListSub)
    gameEnv.SetSubCategories("TrackingAchievements", snapshot.TrackingSub)
    gameEnv.SetExcludedShown(snapshot.ExcludedShow)
    gameEnv.SetSubCategories("Excluded", snapshot.ExcludedSub)
    snapshot = nil
    if not frameWasShown and AchievementFrame and AchievementFrame:IsShown() then
        AchievementFrame:Hide()
    end
end

function gameEnv.SetSubCategories(kindName, on)
    if kindName == "Excluded" then -- this setter flips the value instead of taking it
        addon.Settings.Set("categories.excluded.showSubCategories", not on)
        Option(kindName).set()
        return
    end
    Option(kindName).set(nil, on)
end

function gameEnv.SetExcludedShown(on)
    Option("ExcludedShow").set(nil, on)
end

function gameEnv.Rebuild(kindName)
    gameEnv.SetSubCategories(kindName, addon.Settings.Get(kinds[kindName].SubCategoriesKey))
end

-- [[ The login load's moments: the real option setters before the load is done ]] --

-- docs/work/2026-12-06-early-categories: a layout option changed in the first seconds after a login or /reload, while
-- the achievement window is open. "gap": before the special categories exist (SpecialCategories:Load); "special" in the
-- steps: after they exist, before the cache is built and the end of the load fills their trees (Data/Data.lua
-- FinishCacheBuild). The line: "error: ..." when a setter raised, else whether the setting was kept, the still-loading
-- lines the option steps printed (how many, and the first one's text), and the fake's place in the kind's trees once the
-- end of the load ran (the special categories made if not yet, the kind's LoadData, the cache built).
-- Steps: save:<fake> (watch or exclude as in the load's first seconds, for tracking what the cache build records; their
-- lines are not counted) | special (the special categories made and their moment triggered) | loaded (the whole end of
-- the load) | pick:<fake> (Watch or Exclude in the right-click menu of a chat link's tooltip) | unpick:<fake> (Unwatch there) | drop:<fake> (off the list again) | add:<fake> (on
-- the list) | taboff, tabon (the first tab's Watch List switched off or on) | all (Include all) | own (Character Specific on) | sub:on|off | show:on|off
-- | ignore:on|off (Watch List's Ignore Filters) (the real setters, as the in-game run above calls them) | profile (a
-- switch to the settings profile "Other", whose values Profile sets, while the window is closed, before the steps).
-- Before: settings set directly first. Window: false for the options opened with the achievement window never opened
-- since the login (addon.Gui.SelectedTab nil, Blizzard_AchievementUI not loaded, the addon's frames not made).
-- Headless only, each on a whole-addon boot of its own (.claude/tools/headless/options-env.lua), which stops where the
-- login load would start; SKIP in game, where the player's own load is long done and its moments cannot be undone.
special.LoadScenarios = {
    {Kind = "WatchList", Name = "gap-watch-sub", Steps = {"save:A", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "TrackingAchievements", Name = "gap-tracking-sub", Steps = {"save:A", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no",
        Target = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no"},
    {Kind = "Excluded", Name = "gap-excluded-sub", Steps = {"save:A", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "gap-excluded-hidden", Steps = {"save:A", "show:off"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on"},
    -- a watch, an exclusion and Include all between the special categories and the end of the cache build
    {Kind = "WatchList", Name = "before-cache-watch", Steps = {"special", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "before-cache-exclude", Steps = {"special", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "before-cache-include-all", Steps = {"save:A", "special", "all"},
        Recorded = "kept=yes lines=1 try again / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 try again / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- an account-wide watch once the list is this character's own: off the list, and its row without the star
    {Kind = "WatchList", Name = "character-specific", Steps = {"save:A", "loaded", "own"},
        Recorded = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=off",
        Target = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=off"},
    -- the options changed once the load is done, with the achievement window never opened since the login
    {Kind = "WatchList", Name = "never-opened-watch-sub", Window = false, Steps = {"save:A", "loaded", "sub:on"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "never-opened-excluded-hidden", Window = false, Steps = {"save:A", "loaded", "show:off"},
        Recorded = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on"},
    {Kind = "WatchList", Name = "never-opened-profile-switch", Window = false, Profile = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "loaded", "profile"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    -- another profile that shows Excluded too, with the window opened before
    {Kind = "Excluded", Name = "excluded-profile-switch", Profile = {["categories.excluded.show"] = true}, Steps = {"save:A", "loaded", "profile"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- the load itself, no window and no frames (docs/work/2026-12-26-login-lists-stop): Show Excluded Category off, and an
    -- achievement without a category while Show Sub Categories is on
    {Kind = "Excluded", Name = "load-excluded-hidden", Window = false, Before = {["categories.excluded.show"] = false}, Steps = {"save:A"},
        Recorded = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on"},
    {Kind = "WatchList", Name = "load-watch-uncategorized-sub", Window = false, Before = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:N"}, Observe = "N",
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "load-excluded-uncategorized-sub", Window = false, Before = {["categories.excluded.showSubCategories"] = true}, Steps = {"save:N"}, Observe = "N",
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- one with a category and one without, sub categories shown: taking either off the list leaves the other listed and saved
    {Kind = "WatchList", Name = "watch-mixed-drop-uncategorized", Window = false, Before = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "save:N", "loaded", "drop:N"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "watch-mixed-drop-categorized", Window = false, Before = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "save:N", "loaded", "drop:A"}, Observe = "N",
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-mixed-drop-uncategorized", Window = false, Before = {["categories.excluded.showSubCategories"] = true}, Steps = {"save:A", "save:N", "loaded", "drop:N"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "excluded-mixed-drop-categorized", Window = false, Before = {["categories.excluded.showSubCategories"] = true}, Steps = {"save:A", "save:N", "loaded", "drop:A"}, Observe = "N",
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- a tab's Watch List switched off without the reload it asks for: that tab's list empties first, the other tabs' watches stay saved
    {Kind = "WatchList", Name = "watch-tab-off-drop", Window = false, Steps = {"tabon", "save:A", "loaded", "taboff", "add:B", "drop:A"}, Observe = "B",
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- a chat link's menu before the achievement window was opened
    {Kind = "WatchList", Name = "never-opened-watch", Window = false, Steps = {"loaded", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "never-opened-exclude", Window = false, Steps = {"loaded", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "gap-excluded-shown", Before = {["categories.excluded.show"] = false}, Steps = {"save:A", "save:B", "show:on"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "gap-watch-sub-window-closed", Window = false, Steps = {"save:A", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "before-cache-watch-sub", Steps = {"save:A", "special", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "TrackingAchievements", Name = "before-cache-tracking-sub", Steps = {"save:A", "special", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no",
        Target = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no"},
    {Kind = "Excluded", Name = "before-cache-excluded-sub", Steps = {"save:A", "special", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "before-cache-excluded-shown", Before = {["categories.excluded.show"] = false}, Steps = {"save:A", "special", "show:on"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "gap-watch-ignore-filters", Steps = {"save:A", "ignore:on"},
        Recorded = "kept=yes lines=1 shows in Watch List / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Watch List / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    -- a profile switch prints nothing (the brief, decided by the session): one click would print a line per tree, and the
    -- end of the load builds the new profile's trees anyway
    {Kind = "WatchList", Name = "gap-profile-switch", Profile = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "profile"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    -- changed after the lists filled and before loaded is said (docs/work/2026-12-27-data-load): filled again
    {Kind = "WatchList", Name = "filled-watch", Steps = {"filling", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "filled-unwatch", Steps = {"save:A", "filling", "unpick:A"},
        Recorded = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=no flag=off",
        Target = "kept=yes lines=0 / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=no flag=off"},
    {Kind = "WatchList", Name = "filled-character-specific", Steps = {"save:A", "filling", "own"},
        Recorded = "kept=yes lines=1 try again / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=off",
        Target = "kept=yes lines=1 try again / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=off"},
    {Kind = "WatchList", Name = "filled-watch-sub-on", Steps = {"save:A", "filling", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Watch List / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "filled-exclude", Steps = {"filling", "pick:A"},
        Recorded = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[.] roots=all perroot=1 testnodes=0 links=ok saved=yes flag=on"},
    {Kind = "Excluded", Name = "filled-exclude-hide", Steps = {"save:A", "filling", "show:off"},
        Recorded = "kept=yes lines=1 shows in Excluded / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on",
        Target = "kept=yes lines=1 shows in Excluded / placed=[-] roots=none perroot=0 testnodes=0 links=none saved=yes flag=on"},
    {Kind = "TrackingAchievements", Name = "filled-tracking-sub-on", Steps = {"save:A", "filling", "sub:on"},
        Recorded = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no",
        Target = "kept=yes lines=1 shows in Tracking Achievements / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 category=own refs=1/root nested=no"},
    {Kind = "WatchList", Name = "filled-profile-switch", Profile = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "filling", "profile"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"},
    {Kind = "WatchList", Name = "before-cache-profile-switch", Profile = {["categories.watchList.showSubCategories"] = true}, Steps = {"save:A", "special", "profile"},
        Recorded = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on",
        Target = "kept=yes lines=0 / placed=[Tab/Expansion/Zone] roots=all perroot=1 testnodes=3 links=ok saved=yes flag=on"}
}

local ignoreFiltersPath = "Layout.args.AdjustableCategories.args.WatchList.args.IgnoreFilters"

local saves = {
    WatchList = function(achievement) addon.WatchAchievement(achievement, false) end,
    Excluded = function(achievement) addon.ExcludeAchievement(achievement, false) end,
    TrackingAchievements = function(achievement) addon.TrackingAchievements[achievement.Id] = true end
}

local picks = {
    WatchList = function(achievement) addon.WatchAchievement(achievement) end,
    Excluded = function(achievement) addon.ExcludeAchievement(achievement) end
}

-- as the row's star and the right-click menu do; kinds' Remove leaves the tree's update out
local unpicks = {
    WatchList = function(achievement) addon.ClearWatchAchievement(achievement) end
}

local function DescribeLine(line)
    if line.Text == addon.L["Still loading change shows in {list}"] then
        return "shows in " .. tostring(line.Vars and line.Vars.list)
    elseif line.Text == addon.L["Still loading try again"] then
        return "try again"
    end
    return "other"
end

-- One scenario on the boot this file was loaded into; the boot is spent afterwards. hooks.OpenWindow: Blizzard's
-- achievement window loaded, as the boot cannot load it
function special.RunLoadScenario(scenario, hooks)
    local loadState, settings = addon.LoadState, addon.Settings
    local lines, counting = {}, false
    loadState.StillLoading = function(text, vars)
        if counting then
            tinsert(lines, {Text = text, Vars = vars})
        end
    end
    for key, value in next, scenario.Before or {} do
        settings.Set(key, value)
    end
    if scenario.Profile then -- made while the window is closed, so making it rebuilds nothing
        settings.SetProfile("options", "Other")
        for key, value in next, scenario.Profile do
            settings.Set(key, value)
        end
        settings.SetProfile("options", "Default")
    end
    if scenario.Window ~= false then
        addon.Gui.SelectedTab = {}
        hooks.OpenWindow()
    else
        hooks.NoFrames()
    end
    CreateFakes()
    local kindName, asked = scenario.Kind, nil
    local function FinishLoad()
        if loadState.IsCacheBuilt() then
            return
        end
        if not loadState.AreSpecialCategoriesLoaded() then
            addon.SpecialCategories:Load()
            loadState.TriggerOnSpecialCategoriesLoaded()
        end
        addon.Data.FillListsAfterWalk(0) -- the real end of the load; headless its clock stands still, so all in one go
        assert(loadState.IsCacheBuilt(), "loaded was not said")
    end
    -- The steps after "filling" run once every list is filled and right before loaded is said (docs/work/2026-12-27-data-load)
    local RunSteps
    local function RunStepsInFilledLoad(first)
        local fillChangedAgain, stepsOk, stepsErr = addon.SpecialCategories.FillChangedAgain, true, nil
        addon.SpecialCategories.FillChangedAgain = function()
            addon.SpecialCategories.FillChangedAgain = fillChangedAgain
            stepsOk, stepsErr = pcall(RunSteps, first)
            counting = false
            fillChangedAgain()
        end
        FinishLoad()
        assert(stepsOk, stepsErr)
    end
    RunSteps = function(first)
        for i = first, #scenario.Steps do
            local step = scenario.Steps[i]
            local verb, argument = step:match("^(%a+):?(%w*)$")
            if verb == "save" then
                saves[kindName](fakes[argument])
            elseif verb == "special" then
                addon.SpecialCategories:Load()
                loadState.TriggerOnSpecialCategoriesLoaded()
            elseif verb == "loaded" then
                FinishLoad()
            elseif verb == "filling" then
                RunStepsInFilledLoad(i + 1)
                return
            elseif verb == "drop" then
                kinds[kindName].Remove(fakes[argument])
            elseif verb == "add" then
                kinds[kindName].Add(fakes[argument])
            elseif verb == "taboff" or verb == "tabon" then
                settings.SetEntry("categories.shownOnTab", kindName, 1, verb == "tabon")
            elseif verb == "pick" then
                picks[kindName](fakes[argument])
            elseif verb == "unpick" then
                unpicks[kindName](fakes[argument])
            elseif verb == "all" then
                counting = true
                addon.InjectOptions:GetTable("Layout.args.AdjustableCategories.args.Excluded.args.IncludeAll").func()
                counting = false
            elseif verb == "own" then
                asked = {"categories.watchList.characterSpecific", true}
                counting = true
                addon.InjectOptions:GetTable("Layout.args.AdjustableCategories.args.WatchList.args.CharacterSpecific").set(nil, true)
                counting = false
            elseif verb == "sub" then
                asked = {kinds[kindName].SubCategoriesKey, argument == "on"}
                counting = true
                gameEnv.SetSubCategories(kindName, argument == "on")
                counting = false
            elseif verb == "show" then
                asked = {"categories.excluded.show", argument == "on"}
                counting = true
                gameEnv.SetExcludedShown(argument == "on")
                counting = false
            elseif verb == "ignore" then
                asked = {"categories.watchList.ignoreFilters", argument == "on"}
                counting = true
                addon.InjectOptions:GetTable(ignoreFiltersPath).set(nil, argument == "on")
                counting = false
            elseif verb == "profile" then
                local key, value = next(scenario.Profile)
                asked = {key, value}
                counting = true
                settings.SetProfile("options", "Other")
                counting = false
            else
                error("unknown step " .. step)
            end
        end
    end
    local ok, err = pcall(RunSteps, 1)
    counting = false
    local got
    if not ok then
        got = "error: " .. (tostring(err):gsub("^.-:%d+: ", ""))
    else
        local kept = asked == nil or settings.Get(asked[1]) == asked[2]
        local said = #lines == 0 and "lines=0" or ("lines=%d %s"):format(#lines, DescribeLine(lines[1]))
        local loaded, problem = pcall(FinishLoad)
        local after = loaded and special.Observe(kindName, fakes[scenario.Observe or "A"]) or ("load error: " .. (tostring(problem):gsub("^.-:%d+: ", "")))
        got = ("kept=%s %s / %s"):format(kept and "yes" or "no", said, after)
    end
    DestroyFakes()
    local target = scenario.Target or scenario.Recorded
    local status = got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet = got == target
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("special/%s: %s steps=[%s] recorded=[%s] got=[%s] %s"):format(scenario.Name, status, table.concat(scenario.Steps, ","), scenario.Recorded, got, targetMet and "target met" or ("target=[%s] open"):format(target))
    }
end

addon.Tests.Suites.special = function()
    wipe(observations)
    local results = special.Run(gameEnv)
    for _, scenario in ipairs(special.LoadScenarios) do
        tinsert(results, {Name = scenario.Name, Status = "SKIP", Line = ("special/%s: SKIP the login load is done in game, and its moments cannot be undone; the headless run boots the addon before it"):format(scenario.Name)})
    end
    return results, observations
end

addon.Tests.Ready.special = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end