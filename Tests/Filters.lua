local _, addon = ...
addon.Tests.Filters = {}
local filtersSuite = addon.Tests.Filters

-- The filter rules, the sorts and the search (docs/work/2026-12-05-filters-suite, rows 36, 37, 38, 50 and 56 of
-- docs/codebase-analysis.md).
-- Rules, sorts and counts run on fake achievements: their game info comes from the addon's own GetAchievementInfo,
-- GetAchievmentName and GetPreviousAchievement, wrapped for the step and put back after (never the game's functions).
-- Each step builds its own filter table, every switch open, so the player's filters change nothing; settings and
-- filter fields a step needs are set for the step and put back, also when it errors.
-- The search reads the game's GetAchievementInfo, which no fake reaches, so its steps use a real achievement picked
-- from the data at run time (one with a category under a tab, a name and a criterion with text) and take the query
-- from the game's own name and criterion text; labels hold yes/no and counts, the same in every language.
-- The same scenarios run in game (/kaftest filters) and headlessly (.claude/tools/headless/run-tests.lua) on a
-- whole-addon load, where the game's achievement info is modelled.

local fakeBaseId = 999999300
local fakePatch = "040003"

filtersSuite.Scenarios = {
    -- Filters.Validate on one fake per rule, each rejected only by the rule it names when that rule's switch is off;
    -- "r6b" is rule 6 through a reward type that is off. plain: every switch open; visible: AlwaysVisible; ignore: the
    -- Watch List's Ignore filters; always: Always Show Completed on a completed fake with Completed off
    {Name = "rules",
        Recorded = "plain 1, r1 -1, r2 -2, r3 -3, r4 -4, r5 -5, r6 -6, r6b -6, r7 -7, r8 -8, r9 -9, r10 -10, r11 -11, r12 -12, r13 -13, r14 -14, r15 -15, r16 -16, r17 -17, r18 -18, visible 2, ignore 3, always 4",
        Target = "plain 1, r1 -1, r2 -2, r3 -3, r4 -4, r5 -5, r6 -6, r6b -6, r7 -7, r8 -8, r9 -9, r10 -10, r11 -11, r12 -12, r13 -13, r14 -14, r15 -15, r16 -16, r17 -17, r18 -18, visible 2, ignore 3, always 4"},
    -- Filters:Sort on three fakes in the default order 1 2 3: 1 "Charlie" 10 points earned, 2 "alpha" 5 points, 3
    -- "Bravo" 20 points earned
    {Name = "sorts",
        Recorded = "Default 1 2 3, Default reversed 3 2 1, Name 2 3 1, ID 1 2 3, Completion 1 3 2, Points 2 1 3",
        Target = "Default 1 2 3, Default reversed 3 2 1, Name 2 3 1, ID 1 2 3, Completion 1 3 2, Points 2 1 3"},
    -- the points Sort By Points and a row's shield give a series, against Blizzard's own function, over every achievement
    -- (docs/work/2026-12-28-modern-window: the addon's copy works before Blizzard's achievement window has loaded)
    {Name = "series-points", GameOnly = true, Recorded = "as Blizzard's yes", Target = "as Blizzard's yes"},
    -- the real achievement found by its name, by "#" and its id, and by "@" and its first criterion's text
    {Name = "search-matches", Recorded = "name yes, id yes, criteria yes", Target = "name yes, id yes, criteria yes"},
    -- row 36: the same three searches with the achievement excluded and Exclude Excluded achievements on
    {Name = "search-excluded", Recorded = "name no, id no, criteria no", Target = "name no, id no, criteria no"},
    -- row 38: Search Criteria on, the query "~" followed by the criterion's text: the "~" is no prefix, so nothing has it
    {Name = "search-criteria-query", Recorded = "found no", Target = "found no"},
    -- row 38: whether the results come sorted by name, with Search Criteria on (a query of the name's first letter)
    -- and with "@" (a query of the criterion's first letter)
    {Name = "search-order", Recorded = "with criteria yes, at yes", Target = "with criteria yes, at yes"},
    -- row 50: Only search filtered on, the achievement's category taken away for the step: a search for its name
    {Name = "search-uncategorised", Recorded = "ok", Target = "ok"},
    -- row 37: total and earned of three fakes (one earned by this character, one by another, one by nobody) under
    -- Earned By Account, Character only, and Character only through the Watch List's Ignore filters
    {Name = "counts-earned-by",
        Recorded = "account 3/2, character only 3/1, character only ignoring filters 3/1",
        Target = "account 3/2, character only 3/1, character only ignoring filters 3/1"},
    -- row 37: a pick of Earned By in the filter menu: how many tabs then wait for a recount, and whether the
    -- categories, rows and Summary are redrawn
    {Name = "earned-by-recounts", Recorded = "tabs to recount all, change Filters", Target = "tabs to recount all, change Filters"},
    -- D2: Sort By Completion on the same three fakes, default order: by another character, by nobody, by this one
    {Name = "sort-completion-earned-by", Recorded = "account 1 3 2, character only 3 1 2", Target = "account 1 3 2, character only 3 1 2"},
    -- a Sort By pick on the all-tabs filters changes no count: every tab counted, then the pick
    {Name = "sort-pick-recounts-nothing", Recorded = "tabs to recount none, change Order", Target = "tabs to recount none, change Order"},
    -- a new filter profile holds the defaults, which show neither faction: the character's own is on at once with Reset
    -- Faction Filters on, and stays as the profile has it with it off (docs/work/2026-12-26-one-place-that-counts)
    {Name = "profile-new-faction", Recorded = "reset on: own faction shown, reset off: as saved", Target = "reset on: own faction shown, reset off: as saved"},
    -- the later step of a chain, marked always visible while a link to it is followed: a count made then is the usual one
    {Name = "counts-always-visible", Recorded = "plain 2/0, marked 2/0", Target = "plain 2/0, marked 2/0"},
    -- row 50: a category that ignores the faction filter: Collapse Chain on a chain's second step whose first is not
    -- earned, before and after the category's counts ran with that table
    {Name = "ignore-filters-kept", Recorded = "before -11, after -11", Target = "before -11, after -11"},
    -- row 50, D1: after the Watch List asked for its filters with Ignore filters on and every tab was marked for a
    -- recount: what the saved filter profile holds, and whether the Watch List still ignores the filters
    {Name = "saved-flags",
        Recorded = "profile Ignore no, Refresh on no tab, watch list ignores yes",
        Target = "profile Ignore no, Refresh on no tab, watch list ignores yes"},
    -- What a count and a sort cost (docs/work/2026-12-06-foreground-cost), on the first 300 real achievements with every
    -- switch open and the obtainable state left out (it reads seasons and the calendar): how often a count asks the
    -- addon's GetAchievementInfo per listing, and, headless only, the garbage per listing and per sorted row with the
    -- collector stopped. In game the game's own strings add garbage, so there the bytes and milliseconds go to the
    -- observations and the garbage lines SKIP
    {Name = "count-reads-once", Recorded = "once per listing yes", Target = "once per listing yes"},
    {Name = "count-garbage", Recorded = "under 0.1 KB a listing yes", Target = "under 0.1 KB a listing yes"},
    {Name = "sort-garbage", Recorded = "under 16 bytes a row: Completion yes, Points yes",
        Target = "under 16 bytes a row: Completion yes, Points yes"},
}

-- [[ Helpers ]] --

-- Sets each value for the call and puts every one back after, also when the call raises. A value is {Key = <setting>,
-- Value = v} or {Object = tbl, Field = k, Value = v}
local function WithValues(values, call)
    local before = {}
    for i, v in ipairs(values) do
        if v.Key then
            before[i] = addon.Settings.Get(v.Key)
            addon.Settings.Set(v.Key, v.Value)
        else
            before[i] = v.Object[v.Field]
            v.Object[v.Field] = v.Value
        end
    end
    local ok, result = pcall(call)
    for i = #values, 1, -1 do
        local v = values[i]
        if v.Key then
            addon.Settings.Set(v.Key, before[i])
        else
            v.Object[v.Field] = before[i]
        end
    end
    if not ok then
        error(result, 0)
    end
    return result
end

local function YesNo(value)
    return value and "yes" or "no"
end

-- A filter table with every switch open: nothing is rejected by a rule
local function OpenFilters()
    local f = {
        Completion = {Completed = true, NotCompleted = true, AlwaysShowCompleted = false},
        Obtainability = {PastObtainable = true, CurrentObtainable = true, FutureObtainable = true},
        Faction = {Neutral = true, Alliance = true, Horde = true},
        HasReward = {Yes = true, No = true},
        RewardType = {},
        Special = {RealmFirst = true, FeatsOfStrength = true, PvP = true},
        CollapseSeries = false,
        Excluded = true,
        Tracking = true,
        SortBy = {Criteria = "Default", ReverseSort = false},
        BuildVersion = {}
    }
    for _, rewardType in next, KrowiAF.Enum.RewardType do
        f.RewardType[rewardType] = true
    end
    for id in next, addon.Data.BuildVersions do
        f.BuildVersion[id] = true
    end
    return f
end

-- An empty top-level category per tab, which says whether the tab's counts are still right
local probes = {}
local function CountEveryTab()
    for tabName in next, addon.Tabs do
        probes[tabName] = setmetatable({Parent = {TabName = tabName}}, {__index = addon.Objects.Category})
        probes[tabName]:GetAchievementNumbers()
    end
end

local function NeedsCount(tab)
    return not addon.Counts.IsCurrent(probes[tab.Name])
end

local function TabsLabel(count, total)
    if count == 0 then
        return "none"
    elseif count == total then
        return "all"
    end
    return "some"
end

local function CountTabs(test)
    local count, total = 0, 0
    for _, tab in next, addon.Tabs do
        total = total + 1
        if test(tab) then
            count = count + 1
        end
    end
    return count, total
end

-- [[ Fakes ]] --

-- info per fake id: Name, Points, Completed, EarnedByMe, Reward (text)
local fakeInfo, fakePrevious = {}, {}
local function NewFake(index, info, fields)
    local achievement = addon.Objects.Achievement:New(fakeBaseId + index)
    for k, v in next, fields or {} do
        achievement[k] = v
    end
    fakeInfo[achievement.Id] = info or {}
    return achievement
end

-- Runs call() with the fakes' game info given by the addon's own lookups, and puts them back, also when it raises
local function WithFakes(call)
    local getInfo, getName, getPrevious = addon.GetAchievementInfo, addon.GetAchievmentName, addon.GetPreviousAchievement
    addon.GetAchievementInfo = function(id, ...)
        local info = fakeInfo[id]
        if info then
            return id, info.Name or ("Fake " .. id), info.Points or 10, info.Completed and true or false, nil, nil, nil,
                "Fake description", 0, 134400, info.Reward or "", false, info.EarnedByMe and true or false,
                "", false, true
        end
        return getInfo(id, ...)
    end
    addon.GetAchievmentName = function(id, ...)
        local info = fakeInfo[id]
        if info then
            return info.Name or ("Fake " .. id)
        end
        return getName(id, ...)
    end
    addon.GetPreviousAchievement = function(id, ...)
        if fakeInfo[id] then
            return fakePrevious[id]
        end
        return getPrevious(id, ...)
    end
    local ok, result = pcall(call)
    addon.GetAchievementInfo, addon.GetAchievmentName, addon.GetPreviousAchievement = getInfo, getName, getPrevious
    if not ok then
        error(result, 0)
    end
    return result
end

local function TemporaryObtainable(achievement, ...)
    achievement.BuildVersion = addon.Data.BuildVersions[fakePatch] -- not passed to New, which would mark the patch in use
    achievement:SetTemporaryObtainable(...)
    return achievement
end

-- A chain of two fakes, the first not earned: {first, second}
local function Chain(firstIndex)
    local first = NewFake(firstIndex, {Name = "Chain first"})
    local second = NewFake(firstIndex + 1, {Name = "Chain second"})
    first.NextAchievements = {second}
    fakePrevious[second.Id] = first.Id
    return first, second
end

-- Three fakes by who earned them: {another character, nobody, this character}
local function EarnedByFakes(firstIndex)
    return {
        NewFake(firstIndex, {Name = "Earned elsewhere", Completed = true}),
        NewFake(firstIndex + 1, {Name = "Not earned"}),
        NewFake(firstIndex + 2, {Name = "Earned here", Completed = true, EarnedByMe = true})
    }
end

-- [[ The real achievement the search steps use ]] --

local picked
local function CriterionText(id)
    local numCriteria = addon.GetAchievementNumCriteria(id) or 0
    if numCriteria < 1 then
        return
    end
    local text = addon.GetAchievementCriteriaInfo(id, 1)
    if type(text) == "string" and text:match("%S") then
        return text
    end
end

local function Pick()
    if picked then
        return picked
    end
    for _, id in ipairs(addon.Data.AchievementIds) do
        local achievement = addon.Data.Achievements[id]
        local category = achievement and achievement.Category
        local tree = category and category:GetTree()
        if tree and tree[1].TabName and addon.Tabs[tree[1].TabName] and not achievement.IsTracking and not achievement.DoesNotExist
            and not achievement.IsExcluded and not achievement.AlwaysVisible then
            local knownId, name = GetAchievementInfo(id)
            local criterion = knownId and CriterionText(id)
            if criterion and type(name) == "string" and name:match("%S") then
                picked = {Achievement = achievement, Name = name, Criterion = criterion}
                return picked
            end
        end
    end
end

local function Contains(results, achievement)
    for _, result in next, results do
        if result == achievement then
            return true
        end
    end
    return false
end

-- Whether the results are in order of the game's names (case kept, as the name search compares), equal names by id
local function SortedByName(results)
    for i = 2, #results do
        local _, nameA = GetAchievementInfo(results[i - 1].Id)
        local _, nameB = GetAchievementInfo(results[i].Id)
        nameA, nameB = nameA or "", nameB or ""
        if nameB < nameA or (nameA == nameB and results[i].Id < results[i - 1].Id) then
            return false
        end
    end
    return true
end

-- The search toggles a step needs, every other one off, and Only search filtered off
local function SearchValues(criteria, extra)
    local search = addon.Settings.GetObject("search")
    local values = {
        {Object = search, Field = "SearchNames", Value = true},
        {Object = search, Field = "SearchIds", Value = false},
        {Object = search, Field = "SearchDescriptions", Value = false},
        {Object = search, Field = "SearchRewards", Value = false},
        {Object = search, Field = "SearchCriteria", Value = criteria},
        {Key = "searchBox.excludeExcluded", Value = true},
        {Key = "searchBox.onlySearchFiltered", Value = false}
    }
    for _, v in ipairs(extra or {}) do
        tinsert(values, v)
    end
    return values
end

local function Search(text)
    return KrowiAF_SearchBoxFrameMixin.GetResults(text)
end

-- [[ Steps ]] --

local steps = {}

steps["rules"] = function()
    local rewardType = KrowiAF.Enum.RewardType
    local fakes = {
        {Label = "plain", Fake = NewFake(1)},
        {Label = "r1", Fake = NewFake(2, {Completed = true}), Set = function(f) f.Completion.Completed = false end},
        {Label = "r2", Fake = NewFake(3), Set = function(f) f.Completion.NotCompleted = false end},
        {Label = "r3", Fake = TemporaryObtainable(NewFake(4), "From", "Date", {2000, 1, 1}), Set = function(f) f.Obtainability.CurrentObtainable = false end},
        {Label = "r4", Fake = TemporaryObtainable(NewFake(5), "From", "Date", {2000, 1, 1}, "Until", "Date", {2001, 1, 1}), Set = function(f) f.Obtainability.PastObtainable = false end},
        {Label = "r5", Fake = TemporaryObtainable(NewFake(6), "From", "Date", {2099, 1, 1}), Set = function(f) f.Obtainability.FutureObtainable = false end},
        {Label = "r6", Fake = NewFake(7, {Reward = "Reward"}), Set = function(f) f.HasReward.Yes = false end},
        {Label = "r6b", Fake = NewFake(8, {Reward = "Reward"}, {RewardType = {rewardType.Title}}), Set = function(f) f.RewardType[rewardType.Title] = false end},
        {Label = "r7", Fake = NewFake(9), Set = function(f) f.HasReward.No = false end},
        {Label = "r8", Fake = NewFake(10), Set = function(f) f.Faction.Neutral = false end},
        {Label = "r9", Fake = NewFake(11, nil, {Faction = KrowiAF.Enum.Faction.Alliance}), Set = function(f) f.Faction.Alliance = false end},
        {Label = "r10", Fake = NewFake(12, nil, {Faction = KrowiAF.Enum.Faction.Horde}), Set = function(f) f.Faction.Horde = false end},
        {Label = "r11", Fake = select(2, Chain(13)), Set = function(f) f.CollapseSeries = true end},
        {Label = "r12", Fake = NewFake(15, nil, {IsExcluded = true}), Set = function(f) f.Excluded = false end},
        {Label = "r13", Fake = NewFake(16, nil, {DoesNotExist = true})},
        {Label = "r14", Fake = NewFake(17, nil, {IsRealmFirst = true}), Set = function(f) f.Special.RealmFirst = false end},
        {Label = "r15", Fake = NewFake(18, {Points = 0}), Set = function(f) f.Special.FeatsOfStrength = false end},
        {Label = "r16", Fake = NewFake(19, nil, {IsTracking = true}), Set = function(f) f.Tracking = false end},
        {Label = "r17", Fake = NewFake(20, nil, {IsPvP = true}), Set = function(f) f.Special.PvP = false end},
        {Label = "r18", Fake = NewFake(21, nil, {BuildVersion = addon.Data.BuildVersions[fakePatch]}), Set = function(f) f.BuildVersion[addon.Data.BuildVersions[fakePatch].Id] = false end},
        {Label = "visible", Fake = NewFake(22, {Completed = true}, {AlwaysVisible = true}), Set = function(f) f.Completion.Completed = false end},
        {Label = "ignore", Fake = NewFake(23, {Completed = true}), Set = function(f) f.Completion.Completed = false f.Ignore = true end},
        {Label = "always", Fake = NewFake(24, {Completed = true}), Set = function(f) f.Completion.Completed = false f.Completion.AlwaysShowCompleted = true end}
    }
    local values = {
        {Key = "advanced.placeholdersFilter", Value = false},
        {Object = addon.Settings.GetObject("filters"), Field = "EarnedBy", Value = "Account"}
    }
    return WithValues(values, function()
        return WithFakes(function()
            local parts = {}
            for _, case in ipairs(fakes) do
                local f = OpenFilters()
                if case.Set then
                    case.Set(f)
                end
                tinsert(parts, case.Label .. " " .. tostring(addon.Filters.Validate(f, case.Fake)))
            end
            return table.concat(parts, ", ")
        end)
    end)
end

-- The order of the fakes after a sort, by their index in the default order
local function SortLabel(fakes, criteria, reverse)
    local defaultOrder, list = {}, {}
    for index, fake in ipairs(fakes) do
        defaultOrder[fake] = index
        list[index] = fake
    end
    local f = OpenFilters()
    f.SortBy.Criteria, f.SortBy.ReverseSort = criteria, reverse
    local filters = addon.Filters
    local getFilters = filters.GetFilters
    filters.GetFilters = function() return f end
    local ok, sorted = pcall(filters.Sort, filters, list, defaultOrder)
    filters.GetFilters = getFilters
    if not ok then
        error(sorted, 0)
    end
    local order = {}
    for _, fake in ipairs(sorted) do
        tinsert(order, tostring(defaultOrder[fake]))
    end
    return table.concat(order, " ")
end

steps["sorts"] = function()
    local fakes = {
        NewFake(31, {Name = "Charlie", Points = 10, Completed = true}),
        NewFake(32, {Name = "alpha", Points = 5}),
        NewFake(33, {Name = "Bravo", Points = 20, Completed = true})
    }
    return WithValues({{Object = addon.Settings.GetObject("filters"), Field = "EarnedBy", Value = "Account"}}, function()
        return WithFakes(function()
            local parts = {}
            for _, case in ipairs({{"Default", false}, {"Default", true}, {"Name", false}, {"ID", false}, {"Completion", false}, {"Points", false}}) do
                tinsert(parts, case[1] .. (case[2] and " reversed " or " ") .. SortLabel(fakes, case[1], case[2]))
            end
            return table.concat(parts, ", ")
        end)
    end)
end

local function MatchesLabel(pick)
    local achievement = pick.Achievement
    return ("name %s, id %s, criteria %s"):format(
        YesNo(Contains(Search(pick.Name), achievement)),
        YesNo(Contains(Search("#" .. achievement.Id), achievement)),
        YesNo(Contains(Search("@" .. pick.Criterion), achievement)))
end

steps["search-matches"] = function()
    local pick = Pick()
    if not pick then
        return nil, "no achievement with a category, a name and a criterion"
    end
    return WithValues(SearchValues(false), function()
        return MatchesLabel(pick)
    end)
end

steps["search-excluded"] = function()
    local pick = Pick()
    if not pick then
        return nil, "no achievement with a category, a name and a criterion"
    end
    return WithValues(SearchValues(false, {{Object = pick.Achievement, Field = "IsExcluded", Value = true}}), function()
        return MatchesLabel(pick)
    end)
end

steps["search-criteria-query"] = function()
    local pick = Pick()
    if not pick then
        return nil, "no achievement with a category, a name and a criterion"
    end
    return WithValues(SearchValues(true), function()
        return "found " .. YesNo(Contains(Search("~" .. pick.Criterion), pick.Achievement))
    end)
end

steps["search-order"] = function()
    local pick = Pick()
    if not pick then
        return nil, "no achievement with a category, a name and a criterion"
    end
    return WithValues(SearchValues(true), function()
        local withCriteria = Search(pick.Name:sub(1, 1))
        local at = Search("@" .. pick.Criterion:sub(1, 1))
        if #withCriteria < 2 or #at < 2 then
            return nil, "fewer than two results to order"
        end
        return ("with criteria %s, at %s"):format(YesNo(SortedByName(withCriteria)), YesNo(SortedByName(at)))
    end)
end

steps["search-uncategorised"] = function()
    local pick = Pick()
    if not pick then
        return nil, "no achievement with a category, a name and a criterion"
    end
    local values = SearchValues(false, {
        {Key = "searchBox.onlySearchFiltered", Value = true},
        {Object = pick.Achievement, Field = "Category"} -- no Value: the category is nil for the step
    })
    return WithValues(values, function()
        local ok = pcall(Search, pick.Name)
        return ok and "ok" or "error"
    end)
end

local function CountLabel(filters, fakes, ignoreFilters)
    local total, earned = 0, 0
    for _, fake in ipairs(fakes) do
        total, earned = addon.GetAchievementNumbers(filters, fake, total, earned, 0, 0, ignoreFilters)
    end
    return total .. "/" .. earned
end

steps["counts-earned-by"] = function()
    local fakes = EarnedByFakes(41)
    local profile = addon.Settings.GetObject("filters")
    return WithFakes(function()
        local account = WithValues({{Object = profile, Field = "EarnedBy", Value = "Account"}}, function()
            return CountLabel(OpenFilters(), fakes)
        end)
        return WithValues({{Object = profile, Field = "EarnedBy", Value = "CharacterOnly"}}, function()
            local ignoring = OpenFilters()
            ignoring.Ignore = true
            return ("account %s, character only %s, character only ignoring filters %s"):format(account,
                CountLabel(OpenFilters(), fakes), CountLabel(ignoring, fakes))
        end)
    end)
end

-- A click in the filter menu (OnCheckboxSelect, OnRadioSelect) without its menu; returns the kinds of change it told the
-- window of (Data/Changes.lua), which is not redrawn for it: the step puts the value back itself
local function Click(method, ...)
    local button = setmetatable({menuBuilder = {KeyIsTrue = function(_, filters, keys) return addon.Util.ReadNestedKeys(filters, keys) end}},
        {__index = KrowiAF_AchievementFrameFilterButtonMixin})
    local kinds, fire = {}, addon.Changes.Fire
    addon.Changes.Fire = function(kind) tinsert(kinds, kind) end
    local ok, err = pcall(button[method], button, ...)
    addon.Changes.Fire = fire
    if not ok then
        error(err, 0)
    end
    return table.concat(kinds, ", ")
end

steps["earned-by-recounts"] = function()
    local profile = addon.Settings.GetObject("filters")
    local value = profile.EarnedBy == "CharacterOnly" and "Account" or "CharacterOnly"
    return WithValues({{Object = profile, Field = "EarnedBy", Value = profile.EarnedBy}}, function()
        CountEveryTab()
        local ok, told = pcall(Click, "OnRadioSelect", profile, {"EarnedBy"}, value) -- as Earned By's radios call it
        local count, total = CountTabs(NeedsCount)
        addon.Counts.AllChanged() -- the value goes back: no count of this step stays
        if not ok then
            error(told, 0)
        end
        return ("tabs to recount %s, change %s"):format(TabsLabel(count, total), told)
    end)
end

steps["sort-completion-earned-by"] = function()
    local fakes = EarnedByFakes(51)
    local profile = addon.Settings.GetObject("filters")
    return WithFakes(function()
        local account = WithValues({{Object = profile, Field = "EarnedBy", Value = "Account"}}, function()
            return SortLabel(fakes, "Completion", false)
        end)
        return WithValues({{Object = profile, Field = "EarnedBy", Value = "CharacterOnly"}}, function()
            return ("account %s, character only %s"):format(account, SortLabel(fakes, "Completion", false))
        end)
    end)
end

steps["sort-pick-recounts-nothing"] = function()
    local profile = addon.Settings.GetObject("filters")
    -- the pick writes its value into every tab; each tab's own sort is put back after
    local values = {}
    for _, tab in next, addon.Tabs do
        tinsert(values, {Object = tab.Filters.SortBy, Field = "Criteria", Value = tab.Filters.SortBy.Criteria})
    end
    return WithValues(values, function()
        CountEveryTab()
        -- as Sort By's radios call it, on the value the all-tabs filters already hold
        local ok, told = pcall(Click, "OnRadioSelect", profile, {"SortBy", "Criteria"}, profile.SortBy.Criteria, true)
        local count, total = CountTabs(NeedsCount)
        addon.Counts.AllChanged() -- the value goes back: no count of this step stays
        if not ok then
            error(told, 0)
        end
        return ("tabs to recount %s, change %s"):format(TabsLabel(count, total), told)
    end)
end

local testProfile = "KAF filters test"

-- Whether a switch to a new filter profile leaves every filter table showing what the character's own faction does
local function OwnFactionAfterSwitch(reset)
    return WithValues({{Key = "filtering.resetFactionFilters", Value = reset}}, function()
        local before = addon.Settings.CurrentProfile("filters")
        local ok, result = pcall(function()
            addon.Settings.SetProfile("filters", testProfile)
            local profile = addon.Settings.GetObject("filters")
            local tables = {profile, profile.CurrentZone, profile.SelectedZone, profile.TrackingAchievements}
            for _, tab in next, addon.Tabs do
                tinsert(tables, tab.Filters)
            end
            for _, filterTable in ipairs(tables) do
                if filterTable.Faction.Alliance ~= addon.Faction.IsAlliance or filterTable.Faction.Horde ~= addon.Faction.IsHorde then
                    return "as saved"
                end
            end
            return "own faction shown"
        end)
        addon.Settings.Set("filtering.resetFactionFilters", false) -- the switch back leaves the player's own filters alone
        addon.Settings.SetProfile("filters", before)
        addon.Settings.DeleteProfile("filters", testProfile, true)
        if not ok then
            error(result, 0)
        end
        return result
    end)
end

steps["profile-new-faction"] = function()
    if addon.Settings.CurrentProfile("filters") == testProfile then
        return nil, "the filter profile in use is the test's own"
    end
    if not (addon.Faction.IsAlliance or addon.Faction.IsHorde) then
        return nil, "the character has no faction yet"
    end
    return ("reset on: %s, reset off: %s"):format(OwnFactionAfterSwitch(true), OwnFactionAfterSwitch(false))
end

steps["counts-always-visible"] = function()
    local first, second = Chain(65)
    return WithFakes(function()
        local f = OpenFilters()
        f.CollapseSeries = true
        local plain = CountLabel(f, {first, second})
        second.AlwaysVisible = true
        return ("plain %s, marked %s"):format(plain, CountLabel(f, {first, second}))
    end)
end

steps["ignore-filters-kept"] = function()
    local first, second = Chain(61)
    local ignoreFilters = {FactionFilter = true}
    return WithFakes(function()
        local f = OpenFilters()
        f.CollapseSeries = true
        local before = addon.Filters.Validate(f, second, ignoreFilters)
        addon.GetAchievementNumbers(f, first, 0, 0, 0, 0, ignoreFilters) -- a category's count, as Data/Counts.lua makes it
        local after = addon.Filters.Validate(f, second, ignoreFilters)
        return ("before %s, after %s"):format(before, after)
    end)
end

steps["saved-flags"] = function()
    local profile = addon.Settings.GetObject("filters")
    local plain = NewFake(71)
    local watchList = {IsWatchList = true}
    local values = {
        {Key = "categories.watchList.ignoreFilters", Value = true},
        {Object = profile, Field = "Ignore", Value = profile.Ignore},
        {Object = profile, Field = "CollapseSeries", Value = profile.CollapseSeries}
    }
    for _, tab in next, addon.Tabs do
        tinsert(values, {Object = tab.Filters, Field = "CollapseSeries", Value = tab.Filters.CollapseSeries})
    end
    return addon.Tests.Selection.With({Filters = profile.Tabs[next(profile.Tabs)], SelectedCategory = watchList}, function() return WithValues(values, function()
        return WithFakes(function()
            local watchFilters = addon.Filters:GetFilters(watchList)
            local ignores = addon.Filters.Validate(watchFilters, plain) == 3
            local savedIgnore = rawget(profile, "Ignore") ~= nil
            -- a filter of the all-tabs filters, written as the menu does, with the value they already hold
            Click("OnRadioSelect", profile, {"CollapseSeries"}, profile.CollapseSeries, true)
            local count, total = CountTabs(function(tab) return rawget(tab.Filters, "Refresh") ~= nil end)
            return ("profile Ignore %s, Refresh on %s, watch list ignores %s"):format(YesNo(savedIgnore),
                count == 0 and "no tab" or (TabsLabel(count, total) .. " tabs"), YesNo(ignores))
        end)
    end) end)
end

-- [[ Cost of the count and the sorts ]] --

local costRows = 300
local observations = {}

-- The first costRows real achievements in id order, none always visible (those return before any read)
local function RealRows()
    local rows = {}
    for _, id in ipairs(addon.Data.AchievementIds) do
        local achievement = addon.Data.Achievements[id]
        if achievement and not achievement.AlwaysVisible then
            tinsert(rows, achievement)
            if #rows == costRows then
                break
            end
        end
    end
    return rows
end

-- The obtainable state left out for the call: it reads seasons and the calendar, which these lines do not measure
local function WithoutObtainableState(call)
    return WithValues({{Object = addon.Data.TemporaryObtainable, Field = "GetObtainableState", Value = function() end}}, call)
end

local function RunTimes(call, times)
    for _ = 1, times do
        call()
    end
end

-- Bytes and milliseconds of one call, the collector stopped where the client allows it; a first call is not counted, so
-- what the call fills once is not in it
local function Cost(call, times)
    call()
    collectgarbage("collect")
    local stopped = pcall(collectgarbage, "stop")
    local before, started = collectgarbage("count"), debugprofilestop()
    local ok, err = pcall(RunTimes, call, times)
    local elapsed, after = debugprofilestop() - started, collectgarbage("count")
    if stopped then
        collectgarbage("restart")
    end
    if not ok then
        error(err, 0)
    end
    return (after - before) * 1024 / times, elapsed / times
end

local function CountRows(rows, filters)
    for _, achievement in ipairs(rows) do
        addon.GetAchievementNumbers(filters, achievement, 0, 0, 0, 0)
    end
end

steps["count-reads-once"] = function()
    local rows, filters = RealRows(), OpenFilters()
    local getInfo, reads = addon.GetAchievementInfo, 0
    local function Counting(...)
        reads = reads + 1
        return getInfo(...)
    end
    return WithValues({{Object = addon, Field = "GetAchievementInfo", Value = Counting}}, function()
        WithoutObtainableState(function() CountRows(rows, filters) end)
        return "once per listing " .. YesNo(reads == #rows)
    end)
end

steps["count-garbage"] = function(env)
    local rows, filters = RealRows(), OpenFilters()
    local cost = WithoutObtainableState(function()
        return {Cost(function() CountRows(rows, filters) end, 1)}
    end)
    local bytes, milliseconds = cost[1] / #rows, cost[2] / #rows
    tinsert(observations, ("count: %.0f bytes and %.4f ms a listing over %d listings"):format(bytes, milliseconds, #rows))
    if env.InGame then
        return nil, "the game's own strings add garbage in game; the bytes are in the observations"
    end
    return "under 0.1 KB a listing " .. YesNo(bytes < 102.4)
end

-- Bytes and milliseconds per row of one sort of rows by criteria
local function SortCost(rows, criteria)
    local f = OpenFilters()
    f.SortBy.Criteria = criteria
    local defaultOrder, list = {}, {}
    for index, achievement in ipairs(rows) do
        defaultOrder[achievement] = index
        list[index] = achievement
    end
    local filters = addon.Filters
    local cost = WithValues({{Object = filters, Field = "GetFilters", Value = function() return f end}}, function()
        return {Cost(function() filters:Sort(list, defaultOrder) end, 1)}
    end)
    return cost[1] / #rows, cost[2] / #rows
end

steps["series-points"] = function()
    local compared, inSeries, wrong = 0, 0, {}
    for _, id in ipairs(addon.Data.AchievementIds) do
        if GetAchievementInfo(id) then
            compared = compared + 1
            inSeries = inSeries + (GetPreviousAchievement(id) and 1 or 0)
            local theirs = AchievementButton_GetProgressivePoints(id)
            if addon.GetSeriesPoints(id) ~= theirs then
                tinsert(wrong, id)
            end
        end
    end
    tinsert(observations, ("series points: %d achievements compared, %d with one before them, wrong: %s"):format(compared, inSeries, table.concat(wrong, ",")))
    return "as Blizzard's " .. YesNo(inSeries > 0 and #wrong == 0)
end

steps["sort-garbage"] = function(env)
    local rows = RealRows()
    local labels = {}
    for _, criteria in ipairs({"Completion", "Points"}) do
        local bytes, milliseconds = SortCost(rows, criteria)
        tinsert(observations, ("sort by %s: %.0f bytes and %.4f ms a row over %d rows"):format(criteria, bytes, milliseconds, #rows))
        tinsert(labels, criteria .. " " .. YesNo(bytes < 16))
    end
    if env.InGame then
        return nil, "the game's own strings add garbage in game; the bytes are in the observations"
    end
    return "under 16 bytes a row: " .. table.concat(labels, ", ")
end

-- [[ Run ]] --

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario, isRetail, ready, reason)
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    local status, targetMet, tail
    if not ready then
        status, tail = "SKIP", reason or "setup failed"
    else
        local ok, got, skipped = pcall(steps[scenario.Name], env)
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
        Line = ("filters/%s: %s recorded=[%s] %s"):format(scenario.Name, status, recorded, tail)
    }
end

-- env: IsRetail(), Setup() -> ok[, reason], Teardown(); in game only InGame
function filtersSuite.Run(env)
    local results = {}
    local isRetail = env.IsRetail()
    local ready, reason = env.Setup()
    for _, scenario in ipairs(filtersSuite.Scenarios) do
        if env.InGame or not scenario.GameOnly then -- the headless run has no function of Blizzard's
            tinsert(results, RunScenario(env, scenario, isRetail, ready, reason))
        end
    end
    if ready then
        env.Teardown()
    end
    return results
end

-- [[ In-game environment ]] --

local gameEnv = {InGame = true}
filtersSuite.GameEnv = gameEnv

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

-- The data and the cache built, and the achievement window loaded: the filter button's mixin loads with it
function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    if not addon.Data.BuildVersions[fakePatch] then
        return false, "build version " .. fakePatch .. " is not registered on this client"
    end
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    if not KrowiAF_AchievementsFrame then
        return false, "the achievement window did not load"
    end
    return true
end

function gameEnv.Teardown()
end

addon.Tests.Ready.filters = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

-- In game the scenarios run one per frame, so no script holds them all: a script the game cuts short ("script ran too
-- long") between a step's set and its put-back would leave the player's setting changed. The criteria cache, which
-- the first criteria search builds over every achievement, is built first in a frame of its own, with no setting
-- changed
local function RunInFrames(env, done)
    local results = {}
    local isRetail = env.IsRetail()
    local ready, reason = env.Setup()
    local index = 0
    wipe(observations)
    local function Next()
        index = index + 1
        local scenario = filtersSuite.Scenarios[index]
        if not scenario then
            if ready then
                env.Teardown()
            end
            done(results, observations)
            return
        end
        tinsert(results, RunScenario(env, scenario, isRetail, ready, reason))
        C_Timer.After(0, Next)
    end
    C_Timer.After(0, function()
        local pick = ready and Pick()
        if pick then
            pcall(Search, "@" .. pick.Criterion)
        end
        C_Timer.After(0, Next)
    end)
end

addon.Tests.Async.filters = true
addon.Tests.Suites.filters = function(done)
    RunInFrames(gameEnv, done)
end