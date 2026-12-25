local _, addon = ...

-- The one place that counts how many achievements a category has under its filters, and that says whether a count is
-- still right (docs/work/2026-12-26-one-place-that-counts). A category keeps its numbers: counting a tab takes thousands of
-- reads, so it is counted again only after something it depends on changed.
-- Whoever changes something says so here and nothing else: every change takes the next revision, and a count remembers
-- the revision it was made at and the filters it used. Asking changes nothing, so any number of windows can ask.
addon.Counts = {}
local counts = addon.Counts

local revision = 0
local allChangedAt = 0
-- filter table -> the revision of its last change. Beside the tables, which are the saved filter profile's: a field on
-- them was saved (docs/work/2026-12-05-filters-suite). Weak keys: a table of a profile switched away from goes with it
local filtersChangedAt = setmetatable({}, {__mode = "k"})

local function NextRevision()
    revision = revision + 1
    return revision
end

-- Something every count can depend on: a filter above the tabs' own (Earned By, Merge Small Categories), an excluded
-- achievement, the end of the login load
function counts.AllChanged()
    allChangedAt = NextRevision()
end

-- One filter table changed: a tab's, Current Zone's, Selected Zone's, Tracking's or the all-tabs one
function counts.FiltersChanged(filterTable)
    filtersChangedAt[filterTable] = NextRevision()
end

-- What a top-level category lists changed, or what is earned in it (category:MarkCountsDirty finds the top-level one)
function counts.CategoryChanged(category)
    category.CountsChangedAt = NextRevision()
end

-- Whether the numbers of a top-level category, and of everything below it, are still right
function counts.IsCurrent(category)
    local countedAt = category.CountedAt
    if not countedAt then
        return false
    end
    local filterTable = addon.Filters:GetFilters(category)
    return category.CountedWith == filterTable and countedAt >= allChangedAt
        and countedAt >= (filtersChangedAt[filterTable] or 0) and countedAt >= (category.CountsChangedAt or 0)
end

-- Counts a top-level category again if its numbers are not right any more
function counts.Refresh(category)
    if not counts.IsCurrent(category) then
        category:GetAchievementNumbers()
    end
end

-- The four numbers with one achievement added. numOfNotObtAch counts the achievements gone for good (Past),
-- numOfFutureAch those that come back or arrive later (Future)
function addon.GetAchievementNumbers(filterTable, achievement, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, ignoreFilters)
    if achievement.AlwaysVisible then
        return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
    end
    local filters = addon.Filters
    local verdict, earned = filters.Validate(filterTable, achievement, ignoreFilters, true) -- If set to false we lag the game
    if verdict > 0 then
        numOfAch = numOfAch + 1
        if earned == nil then -- Validate returned before it read the game: the Watch List ignoring its filters
            local _, _, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = addon.GetAchievementInfo(achievement.Id)
            earned = filters.IsEarned(completed, wasEarnedByMe)
        end
        local state = achievement:GetObtainableState()
        if earned then -- Earned By, as the rows' filters take it
            numOfCompAch = numOfCompAch + 1
        elseif state == "Past" then
            numOfNotObtAch = numOfNotObtAch + 1
        elseif state == "Future" then
            numOfFutureAch = numOfFutureAch + 1
        end
    end
    return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
end

local function CountList(achievements, filterTable, ignoreFilters, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch)
    if not achievements then
        return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
    end
    for _, achievement in next, achievements do
        numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = addon.GetAchievementNumbers(filterTable, achievement, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, ignoreFilters)
    end
    return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
end

-- mergeBelow: a category that may merge and has fewer achievements goes into its parent, nil when none do
local function Count(category, filterTable, mergeBelow)
    category:UnMergeAchievements()
    category.Merged = nil

    local numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = 0, 0, 0, 0
    local showCollapseIcon = false
    local children = category.Children
    if children then -- first, since the small ones merge into this one
        for _, child in next, children do
            local childNumOfAch, childNumOfCompAch, childNumOfNotObtAch, childNumOfFutureAch = Count(child, filterTable, mergeBelow)
            numOfAch = numOfAch + childNumOfAch
            numOfCompAch = numOfCompAch + childNumOfCompAch
            numOfNotObtAch = numOfNotObtAch + childNumOfNotObtAch
            numOfFutureAch = numOfFutureAch + childNumOfFutureAch
            showCollapseIcon = showCollapseIcon or childNumOfAch > 0
        end
    end

    local ignoreFilters = category.IgnoreFilters
    numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = CountList(category.Achievements, filterTable, ignoreFilters, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch)
    numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = CountList(category.MergedAchievements, filterTable, ignoreFilters, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch)

    if mergeBelow and category.CanMerge and category.Parent and category.Achievements and numOfAch < mergeBelow then
        category.Parent:MergeCategory(category)
        for _, merged in next, category.MergedCategories or {} do -- the smaller ones merged into this one go along
            category.Parent:MergeCategory(merged)
        end
        category.Merged = true
        numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = 0, 0, 0, 0
    end

    category.NumOfAch = numOfAch
    category.NumOfCompAch = numOfCompAch
    category.NumOfNotObtAch = numOfNotObtAch
    category.NumOfFutureAch = numOfFutureAch
    category.ShowCollapseIcon = showCollapseIcon

    return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
end

-- Counts the category and everything below it, whether it was still right or not. Called on a top-level category: a
-- lower one would merge into its parent a second time. One filter table serves all of it: what is below a category is on
-- the same tab, or in the same special list
function addon.Objects.Category:GetAchievementNumbers()
    local filterTable = addon.Filters:GetFilters(self)
    local countedAt = revision
    local mergeBelow = addon.Settings.GetObject("filters").MergeSmallCategories and addon.Settings.Get("categories.mergeSmallThreshold") or nil
    local numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = Count(self, filterTable, mergeBelow)
    self.CountedAt, self.CountedWith = countedAt, filterTable -- only now: a count that stopped on an error is made again
    return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
end