-- [[ Namespaces ]] --
local _, addon = ...
addon.Filters = {}
local filters = addon.Filters

local defaultAchievements = {
    Completion = {
        Completed = true,
        NotCompleted = true,
        AlwaysShowCompleted = false
    },
    Obtainability = {
        PastObtainable = true,
        CurrentObtainable = true,
        FutureObtainable = true
    },
    Faction = {
        Neutral = true,
        Alliance = false,
        Horde = false
    },
    HasReward = {
        Yes = true,
        No = true
    },
    RewardType = { --[[ Dynamically build via InjectDynamicRewardTypeFilters ]] },
    Special = {
        RealmFirst = false,
        FeatsOfStrength = true,
        PvP = true
    },
    CollapseSeries = true,
    Excluded = false,
    Tracking = false,
    SortBy = {
        Criteria = addon.L["Default"],
        ReverseSort = false
    },
    BuildVersion = { --[[ Dynamically build via KrowiAF.InjectDynamicBuildVersionFilters ]] }
}

local defaults = {
    profile = {
        MergeSmallCategories = true,
        EarnedBy = "Account",
        ShowPlaceholders = false
    }
}
-- The filters of a filter profile, one live table (docs/work/2026-11-25-settings-store): its default is filled by
-- InjectDefaults, before anything asks for it
addon.Settings.Declare("filters", {Kind = "object", System = "filters", Default = defaults.profile})

-- [[ Inject Defaults ]] --
local function InjectDynamicRewardTypeFilters()
    for _, rewardType in next, KrowiAF.Enum.RewardType do
        defaultAchievements.RewardType[rewardType] = true
    end
end

local function InjectAchievementDefaults()
    addon.Util.DeepCopyTable(defaultAchievements, defaults.profile)
end

local function InjectCategoryDefaults()
    local dflts = {}
    addon.Util.DeepCopyTable(defaultAchievements, dflts)
    addon.Util.WriteNestedKeys(defaults.profile, {"CurrentZone"}, dflts)
    addon.Util.DeepCopyTable(defaultAchievements, dflts)
    addon.Util.WriteNestedKeys(defaults.profile, {"SelectedZone"}, dflts)
    addon.Util.DeepCopyTable(defaultAchievements, dflts)
    addon.Util.WriteNestedKeys(defaults.profile, {"TrackingAchievements"}, dflts)
    defaults.profile.TrackingAchievements.Tracking = true
end

local function InjectTabDefaults()
    local tabsFilters = {}
    for t, _ in next, addon.Tabs do
        tabsFilters[t] = {}
        addon.Util.DeepCopyTable(defaultAchievements, tabsFilters[t])
    end
    addon.Util.WriteNestedKeys(defaults.profile, {"Tabs"}, tabsFilters)
end

function filters:InjectDefaults()
    KrowiAF.GroupBuildVersions()
    KrowiAF.InjectDynamicBuildVersionFilters(defaultAchievements.BuildVersion)
    InjectDynamicRewardTypeFilters()
    InjectAchievementDefaults()
    InjectCategoryDefaults()
    InjectTabDefaults()
end

local function ResetFactionFilters(tbl)
    addon.Util.WriteNestedKeys(tbl, {"Neutral"}, true)
    addon.Util.WriteNestedKeys(tbl, {"Alliance"}, addon.Faction.IsAlliance)
    addon.Util.WriteNestedKeys(tbl, {"Horde"}, addon.Faction.IsHorde)
end

function filters:ResetFilters()
    if addon.Settings.Get("filtering.resetFactionFilters") then
        local profile = addon.Settings.GetObject("filters")
        ResetFactionFilters(profile.Faction)
        ResetFactionFilters(profile.CurrentZone.Faction)
        ResetFactionFilters(profile.SelectedZone.Faction)
        ResetFactionFilters(profile.TrackingAchievements.Faction)
        for t, _ in next, addon.Tabs do
            ResetFactionFilters(profile.Tabs[t].Faction)
        end
        addon.Counts.AllChanged()
    end
end

-- Once a session, by whichever achievement window opens first: the second would count everything again for nothing
local hasResetForWindow = false
function filters:ResetForWindow()
    if hasResetForWindow then
        return
    end
    hasResetForWindow = true
    self:ResetFilters()
end

-- Every tab's filters on the current filter profile's, everything counted again at its next draw; the search toggles follow
-- that profile too, so the search results are made again (docs/work/2026-11-25-settings-store, requirement 8). The faction
-- filters are reset as at the window's load: a new or reset profile holds the defaults, which show neither faction
function filters:RefreshFilters()
    self:ResetFilters()
    local profile = addon.Settings.GetObject("filters")
    for t, _ in next, addon.Tabs do
        addon.Tabs[t].Filters = profile.Tabs[t]
    end
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    addon.SearchOptions.Changed = true
end

-- Writes one filter; the only place that does once the player changes one. onEveryTab: the filter is one every tab has,
-- so the all-tabs filters write it into each. Without it (Merge Small Categories, Earned By, Show placeholders) it stands
-- above the tabs and changes every count. What the rows are sorted by changes no count
function filters:Set(filterTable, keys, value, onEveryTab)
    addon.Util.WriteNestedKeys(filterTable, keys, value)
    local isOrder = keys[1] == "SortBy"
    if not isOrder then
        if onEveryTab then
            addon.Counts.FiltersChanged(filterTable)
        else
            addon.Counts.AllChanged()
        end
    end
    if onEveryTab and filterTable == addon.Settings.GetObject("filters") then
        for _, tab in next, addon.Tabs do
            addon.Util.WriteNestedKeys(tab.Filters, keys, value)
            if not isOrder then
                addon.Counts.FiltersChanged(tab.Filters)
            end
        end
    end
    addon.Changes.Fire(isOrder and "Order" or "Filters")
end

-- At the options' load (Options/Profiles.lua), once the filters' defaults are in (InjectDefaults)
function filters:Load()
    addon.Settings.OnProfileChanged("filters", function() filters:RefreshFilters() end)

    local profile = addon.Settings.GetObject("filters")
    for t, _ in next, addon.Tabs do
        addon.Tabs[t].Filters = profile.Tabs[t]
    end

    self.Account = addon.L["Account"]
    self.CharacterAccount = (GetCategoryInfo(92)) .. " / " .. self.Account
    self.CharacterOnly = addon.L["Character only"]
end

-- Whether an achievement counts as earned under Earned By, from the game's completed and wasEarnedByMe: Character only
-- takes what this character earned, Account and Character / Account the account's (the latter changes only the rows'
-- look, filters.IsShownAsEarned). The rows' filters, the counts and the Completion
-- sort all ask here (docs/work/2026-12-05-filters-suite)
function filters.IsEarned(completed, wasEarnedByMe)
    if addon.Settings.GetObject("filters").EarnedBy == "CharacterOnly" then
        return wasEarnedByMe and true or false
    end
    return completed
end

-- The same for what a row and a tooltip show, which also call it earned whenever this character earned it. Second: whether
-- the row is colored in half, for an achievement only another character earned under Character / Account
function filters.IsShownAsEarned(completed, wasEarnedByMe)
    local isEarned = (wasEarnedByMe or filters.IsEarned(completed, wasEarnedByMe)) and true or false
    return isEarned, isEarned and not wasEarnedByMe and addon.Settings.GetObject("filters").EarnedBy == "CharacterAccount"
end

-- [[ Validation ]] --
local isCompleted, hasReward, infoPoints -- the game's answer for the achievement the current Validate call checks
local noIgnoreFilters = {} -- read only
local ignoreChain -- whether the current Validate call skips Collapse Chain (rule 11)
local validations = {
    -- 1
    function(_filters, achievement, ignoreFilters) return not _filters.Completion.Completed and isCompleted end,
    -- 2
    function(_filters, achievement, ignoreFilters) return not _filters.Completion.NotCompleted and not isCompleted end,
    -- 3
    function(_filters, achievement, ignoreFilters)
        if _filters.Obtainability.CurrentObtainable then
            return
        end
        local state = achievement:GetObtainableState()
        return state == "Current"
    end,
    -- 4
    function(_filters, achievement, ignoreFilters)
        if _filters.Obtainability.PastObtainable then
            return
        end
        local state = achievement:GetObtainableState()
        return state == "Past"
    end,
    -- 5
    function(_filters, achievement, ignoreFilters)
        if _filters.Obtainability.FutureObtainable then
            return
        end
        local state = achievement:GetObtainableState()
        return state == "Future"
    end,
    -- 6
    function(_filters, achievement, ignoreFilters)
        if not hasReward then
            return
        end

        if not _filters.HasReward.Yes then
            return true
        end

        local rewardType = achievement.RewardType
        if rewardType then
            for _, rType in next, rewardType do
                if _filters.RewardType[rType] then
                    return false
                end
            end
            return true
        end

        return not _filters.RewardType[KrowiAF.Enum.RewardType.NotCategorized]
    end,
    -- 7
    function(_filters, achievement, ignoreFilters) return not _filters.HasReward.No and not hasReward end,
    -- 8
    function(_filters, achievement, ignoreFilters)
        if ignoreFilters.FactionFilter then
            return false
        end
        return not _filters.Faction.Neutral and achievement.Faction == nil
    end,
    -- 9
    function(_filters, achievement, ignoreFilters)
        if ignoreFilters.FactionFilter then
            return false
        end
        return not _filters.Faction.Alliance and achievement.Faction == KrowiAF.Enum.Faction.Alliance
    end,
    -- 10
    function(_filters, achievement, ignoreFilters)
        if ignoreFilters.FactionFilter then
            return false
        end
        return not _filters.Faction.Horde and achievement.Faction == KrowiAF.Enum.Faction.Horde
    end,
    -- 11
    function(_filters, achievement, ignoreFilters)
        if _filters.CollapseSeries and not ignoreChain then
            local _, nextCompleted = addon.GetNextAchievement(achievement)
            if nextCompleted then
                return true
            end
            local prevID = addon.GetPreviousAchievement(achievement.Id)
            if prevID ~= nil then
                local _, _, _, prevCompleted = addon.GetAchievementInfo(prevID)
                if not prevCompleted then
                    return true
                end
            end
        end
        return false
    end,
    -- 12
    function(_filters, achievement, ignoreFilters) return not _filters.Excluded and achievement.IsExcluded end,
    -- 13
    function(_filters, achievement, ignoreFilters)
        if not addon.Settings.Get("advanced.placeholdersFilter") and achievement.DoesNotExist then
            return true
        end
        return not addon.Settings.GetObject("filters").ShowPlaceholders and achievement.DoesNotExist
    end,
    -- 14
    function(_filters, achievement, ignoreFilters) return not _filters.Special.RealmFirst and achievement.IsRealmFirst end,
    -- 15
    function(_filters, achievement, ignoreFilters) return not _filters.Special.FeatsOfStrength and infoPoints == 0 and not achievement.IsRealmFirst and not achievement.IsTracking end,
    -- 16
    function(_filters, achievement, ignoreFilters) return not _filters.Tracking and achievement.IsTracking end,
    -- 17
    function(_filters, achievement, ignoreFilters) return not _filters.Special.PvP and achievement.IsPvP end,
    -- 18
    function(_filters, achievement, ignoreFilters)
        if not achievement.BuildVersion then
            return false
        end
        return not _filters.BuildVersion[achievement.BuildVersion.Id]
    end,
}

-- The verdict: negative = rejected by rule -n, 1 = shown, 2 = always visible, 3 = the filters are ignored, 4 = Always Show
-- Completed. Second, once it read the game: whether the achievement counts as earned under Earned By, so a count asks
-- the game once per achievement (addon.GetAchievementNumbers). isCount: a count takes every step of a chain, and not the
-- mark a followed link puts on an achievement the filters hide (Api/API.lua)
function filters.Validate(_filters, achievement, ignoreFilters, isCount)
    if _filters.Ignore then
        return 3
    end
    if achievement.AlwaysVisible and not isCount then
        return 2
    end
    local _, _, points, completed, _, _, _, _, _, _, rewardText, _, wasEarnedByMe = addon.GetAchievementInfo(achievement.Id)
    isCompleted, hasReward, infoPoints = filters.IsEarned(completed, wasEarnedByMe), rewardText ~= "", points
    ignoreFilters = ignoreFilters or noIgnoreFilters
    -- for this call only: the caller's table (a category's IgnoreFilters) is never written
    ignoreChain = ignoreFilters.CollapsedChainFilter == true or isCount == true
    if _filters.Completion.AlwaysShowCompleted and isCompleted then
        return 4, isCompleted -- Special filter that overwrites the rest
    end
    for i, rule in next, validations do
        if rule(_filters, achievement, ignoreFilters) then -- If true, DO NOT show achievement
            return -i, isCompleted
        end
    end
    return 1, isCompleted
end

-- The Watch List's filters while it ignores them: the all-tabs filters seen through a table that only adds Ignore, so
-- the flag is never written into the saved profile (docs/work/2026-12-05-filters-suite)
local watchListIgnoring = setmetatable({Ignore = true}, {__index = function(_, key)
    return addon.Settings.GetObject("filters")[key]
end})

-- The filters a category is listed and counted with: those of its special list, else those of the tab it is on, whatever tab
-- is open
function filters:GetFilters(category)
    -- The profile is read only where it is needed: a tab's draw asks this for each of its categories
    if category.IsCurrentZone then
        return addon.Settings.GetObject("filters").CurrentZone
    elseif category.IsSelectedZone then
        return addon.Settings.GetObject("filters").SelectedZone
    elseif category.IsWatchList then
        return addon.Settings.Get("categories.watchList.ignoreFilters") and watchListIgnoring or addon.Settings.GetObject("filters")
    elseif category.IsTracking then
        return addon.Settings.GetObject("filters").TrackingAchievements
    end

    local root = category
    while root.Parent do
        root = root.Parent
    end
    local tab = addon.Tabs[root.TabName or ""]
    return tab and tab.Filters or addon.Settings.GetObject("filters")
end

function filters.GetHighestAchievementWhenCollapseSeries(_fliters, achievement)
    if not achievement then
        return
    end

    if _fliters.CollapseSeries then
		local nextAchievement, completed = addon.GetNextAchievement(achievement)
		if nextAchievement and completed then
			local newAchievement
			while nextAchievement and completed do
				newAchievement, completed = addon.GetNextAchievement(nextAchievement)
				if newAchievement and completed then
					nextAchievement = newAchievement
				end
			end
			achievement = nextAchievement
		end
	end

    return achievement
end

local function CompareName(a, b, reverse, default)
    local nameA, nameB = "", ""
    if a then
        nameA = addon.GetAchievmentName(a.Id)
    end
    if b then
        nameB = addon.GetAchievmentName(b.Id)
    end

    if nameA == nil then
        return false
    end
    if nameB == nil then
        return true
    end

    local nameAlower, nameBlower = nameA:lower(), nameB:lower()
    if nameAlower == nameBlower then
        if reverse then
            return default[a] > default[b]
        end
        return default[a] < default[b]
    end

    if reverse then
        return nameAlower > nameBlower
    end
    return nameAlower < nameBlower
end

local function CompareCompletion(a, b, reverse, default)
    local completedA, completedB = false, false
    if a then
        local _, _, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = addon.GetAchievementInfo(a.Id)
        completedA = filters.IsEarned(completed, wasEarnedByMe) and true or false
    end
    if b then
        local _, _, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = addon.GetAchievementInfo(b.Id)
        completedB = filters.IsEarned(completed, wasEarnedByMe) and true or false
    end

    if completedA == completedB then
        if reverse then
            return default[a] > default[b]
        end
        return default[a] < default[b]
    end

    if reverse then
        return completedB
    end
    return completedA
end

local function CompareId(a, b, reverse, default)
    if reverse then
        return a.Id > b.Id
    end
    return a.Id < b.Id
end

local function ComparePoints(a, b, reverse, default)
    local pointsA, pointsB = false, false
    if a then
        pointsA = select(3, addon.GetAchievementInfo(a.Id))
        if addon.GetPreviousAchievement(a.Id) and pointsA > 0 then
            pointsA = addon.GetSeriesPoints(a.Id)
        end
    end
    if b then
        pointsB = select(3, addon.GetAchievementInfo(b.Id))
        if addon.GetPreviousAchievement(b.Id) and pointsB > 0 then
            pointsB = addon.GetSeriesPoints(b.Id)
        end
    end

    if pointsA == pointsB then
        if reverse then
            return default[a] > default[b]
        end
        return default[a] < default[b]
    end

    if reverse then
        return pointsA > pointsB
    end
    return pointsA < pointsB
end

-- category: the one whose list this is
function filters:Sort(achievements, defaultOrder, category)
	local filters2 = self:GetFilters(category)
	local criteria = filters2.SortBy.Criteria
	local reverse = filters2.SortBy.ReverseSort

    local sortFunc
    if criteria == "Name" then
        sortFunc = CompareName
	elseif criteria == "Completion" then
        sortFunc = CompareCompletion
	elseif criteria == "ID" then
        sortFunc = CompareId
	elseif criteria == "Points" then
        sortFunc = ComparePoints
	else -- criteria == "Default"
        if reverse then
			local tmpTbl = {}
			for i = #achievements, 1, -1 do
				tinsert(tmpTbl, achievements[i])
			end
			return tmpTbl
		end
        return achievements
	end

    table.sort(achievements, function(a, b)
        return sortFunc(a, b, reverse, defaultOrder)
    end)
    return achievements
end