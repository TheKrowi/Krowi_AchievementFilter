local _, addon = ...

-- Finding achievements by a text, without a frame: every window's search asks here and shows the answer its own way.
addon.Gui.AchievementSearch = {}
local achievementSearch = addon.Gui.AchievementSearch

-- Whether the text is one to search for: as many characters as the player's option asks, or an id with "#"
function achievementSearch.IsLongEnough(text)
    return strlen(text) >= addon.Settings.Get("searchBox.minimumCharactersToSearch") or string.match(text:lower(), "^#") ~= nil
end

local function SearchAchievement(text, achievement, results, excludeExcluded, excludeTracking)
    local id, name, _, _, _, _, _, description, _, _, rewardText, _, _, _, _ = GetAchievementInfo(achievement.Id)
    if not id then
        return
    end
    if (addon.Settings.GetObject("search").SearchIds and string.find(tostring(id), text, 1, true))
            or (addon.Settings.GetObject("search").SearchNames and string.find(name:lower(), text, 1, true))
            or (addon.Settings.GetObject("search").SearchDescriptions and string.find(description:lower(), text, 1, true))
            or (addon.Settings.GetObject("search").SearchRewards and string.find(rewardText:lower(), text, 1, true)) then
        if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
            local value = 1
            if addon.Settings.Get("searchBox.onlySearchFiltered") then
                local category
                if addon.Settings.GetObject("filters").MergeSmallCategories then
                    category = achievement:GetMergedCategory() -- This way we get the parent category
                end
                category = category or achievement.Category
                -- its tab's filters; an achievement in no category, or under a tree without a tab, meets the all-tabs
                -- filters (docs/work/2026-12-05-filters-suite)
                local tree = category and category:GetTree()
                local tab = tree and addon.Tabs[tree[1].TabName]
                local filters = tab and tab.Filters or addon.Settings.GetObject("filters")
                value = addon.Filters.Validate(filters, achievement)
            end
            if value > 0 then
                achievement.Name = name
                tinsert(results, achievement)
            end
        end
    end
end

local function SearchAchievements(text, numAchievementIds, results, excludeExcluded, excludeTracking)
    local achievement
    for i = 1, numAchievementIds do
        achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
        if achievement then
            SearchAchievement(text, achievement, results, excludeExcluded, excludeTracking)
        end
    end
    return results
end

local function SearchAchievementIds(text, numAchievementIds, results, excludeExcluded, excludeTracking, showPlaceholders)
    local achievement
    for i = 1, numAchievementIds do
        achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
        if string.find(tostring(achievement.Id):lower(), string.sub(text, 2), 1, true) then
            if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
                if achievement.DoesNotExist == nil or (showPlaceholders and achievement.DoesNotExist) then
                    tinsert(results, achievement)
                end
            end
        end
    end
    return results
end

-- Each achievement once, in the order first found
local function DistinctTable(tbl)
    local seen, res = {}, {}
    for _, v in ipairs(tbl) do
        if not seen[v] then
            seen[v] = true
            res[#res + 1] = v
        end
    end
    return res
end

-- By the game's name, equal names by id (docs/work/2026-12-05-filters-suite); a name match already holds its name
-- (SearchAchievement), so the game is asked only for the criteria matches'
local function SortByName(results)
    local names = {}
    for _, achievement in next, results do
        local name = achievement.Name
        if not name then
            name = select(2, GetAchievementInfo(achievement.Id))
        end
        names[achievement] = name or ""
    end
    table.sort(results, function(a, b)
        if names[a] == names[b] then
            return a.Id < b.Id
        end
        return names[a] < names[b]
    end)
    return results
end

-- text: the query without the "@" prefix
local criteriaCache
local function SearchCriteria(text, numAchievementIds, results, excludeExcluded, excludeTracking)
    local achievement
    if criteriaCache == nil then
        local cache = {} -- kept only once it is whole: the game can stop a long script halfway in combat
        local numCriteria, criteriaString
        for i = 1, numAchievementIds do
            achievement = addon.Data.Achievements[addon.Data.AchievementIds[i]]
            numCriteria = addon.GetAchievementNumCriteria(achievement.Id)
            for j = 1, numCriteria do -- Build the cache the first time to limit API requests
                criteriaString = addon.GetAchievementCriteriaInfo(achievement.Id, j) or "" -- Custom criteria can resolve to no text
                tinsert(cache, {Achievement = achievement, CriteriaString = criteriaString})
            end
        end
        criteriaCache = cache
    end

    local criteriaString
    for _, criteria in next, criteriaCache do
        achievement, criteriaString = criteria.Achievement, criteria.CriteriaString
        if string.find(criteriaString:lower(), text, 1, true) then
            if not (excludeExcluded and achievement.IsExcluded) and not (excludeTracking and achievement.IsTracking) then
                tinsert(results, achievement)
            end
        end
    end
    return DistinctTable(results)
end

-- The achievements that match a query, in the order they are shown. "#" looks for an id, "@" through the criteria only
function achievementSearch.GetResults(text)
    text = text:lower()
    local results = {}

    local numAchievementIds = #addon.Data.AchievementIds
    local excludeExcluded = addon.Settings.Get("searchBox.excludeExcluded")
    local excludeTracking = not addon.Settings.Get("categories.trackingAchievements.doLoad")
    local showPlaceholders = addon.Settings.Get("advanced.placeholdersFilter") and addon.Settings.GetObject("filters").ShowPlaceholders

    if string.match(text, "^#") then
        results = SearchAchievementIds(text, numAchievementIds, results, excludeExcluded, excludeTracking, showPlaceholders)
    elseif string.match(text, "^@") then
        results = SortByName(SearchCriteria(string.sub(text, 2), numAchievementIds, results, excludeExcluded, excludeTracking))
    else
        results = SearchAchievements(text, numAchievementIds, results, excludeExcluded, excludeTracking)
        if addon.Settings.GetObject("search").SearchCriteria then
            results = SearchCriteria(text, numAchievementIds, results, excludeExcluded, excludeTracking)
        end
        results = SortByName(results)
    end

    return results
end