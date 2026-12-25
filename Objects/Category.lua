-- [[ Namespaces ]] --
local _, addon = ...
local objects = addon.Objects
objects.Category = {}
local category = objects.Category

category.__index = category
function category:New(id, name, canMerge)
    local instance = setmetatable({}, category)
	instance.Id = id or -1
    instance.Name = name or addon.L["Unknown"]
    instance.CanMerge = canMerge
    instance.Level = 0
    instance.NotHidden = true
    return instance
end

function category:SetIgnoreFactionFilter()
	self.IgnoreFilters = self.IgnoreFilters or {}
	self.IgnoreFilters.FactionFilter = true
end

function category:SetIgnoreCollapsedChainFilter()
	self.IgnoreFilters = self.IgnoreFilters or {}
	self.IgnoreFilters.CollapsedChainFilter = true
end

function category:SetTooltip(tooltip)
	self.Tooltip = tooltip
end

function category:AddCategory(cat)
    self.Children = self.Children or {} -- By creating the children table here we reduce memory usage because not every category has children
    tinsert(self.Children, cat)
    cat.Parent = self
    cat.Level = self.Level + 1
    cat.NotHidden = self.TabName -- Has parent so initially we are hidden
    return cat
end

function category:InsertCategory(cat, pos)
	self.Children = self.Children or {} -- By creating the children table here we reduce memory usage because not every category has children
    tinsert(self.Children, pos, cat)
    cat.Parent = self
    cat.Level = self.Level + 1
    cat.NotHidden = self.TabName -- Has parent so initially we are hidden
    return cat
end

function category:RemoveCategory(cat)
    if self.Children == nil then
        return
    end
    for i = 1, #self.Children do
        if self.Children[i] == cat then
            tremove(self.Children, i)
            return
        end
    end
end

function category:MergeAchievement(achievement)
    self.MergedAchievements = self.MergedAchievements or {} -- By creating the achievements table here we reduce memory usage because not every category has achievements
    tinsert(self.MergedAchievements, achievement)
    return achievement
end

-- Takes in the achievements of a small category below this one. MergedAchievements holds them in one list (the counts,
-- "go to"), MergedCategories the categories they came from, in category order (the achievement list's headers)
function category:MergeCategory(cat)
    self.MergedCategories = self.MergedCategories or {}
    tinsert(self.MergedCategories, cat)
    for _, achievement in next, cat.Achievements do
        self:MergeAchievement(achievement)
    end
end

function category:UnMergeAchievements()
    self.MergedAchievements = nil
    self.MergedCategories = nil
end

function category:AddAchievement(achievement)
    self.Achievements = self.Achievements or {} -- By creating the achievements table here we reduce memory usage because not every category has achievements
    achievement:AddCategory(self)
    tinsert(self.Achievements, achievement)
    return achievement
end

function category:AddWatchedAchievement(achievement)
    self.Achievements = self.Achievements or {} -- By creating the achievements table here we reduce memory usage because not every category has achievements
    achievement:AddWatchListCategory(self)
    tinsert(self.Achievements, achievement)
	self.CountsDirty = true
    return achievement
end

function category:AddExcludedAchievement(achievement)
    self.Achievements = self.Achievements or {} -- By creating the achievements table here we reduce memory usage because not every category has achievements
    achievement:AddExcludedCategory(self)
    tinsert(self.Achievements, achievement)
	self.CountsDirty = true
    return achievement
end

function category:RemoveAchievement(achievement)
    if self.Achievements == nil then
        return
    end
    for i, _ in next, self.Achievements do
        if self.Achievements[i].Id == achievement.Id then
            tremove(self.Achievements, i)
            return
        end
    end
end

function category:RemoveWatchedAchievement(achievement)
    self:RemoveAchievement(achievement)
	self.CountsDirty = true
end

function category:RemoveExcludedAchievement(achievement)
    self:RemoveAchievement(achievement)
	self.CountsDirty = true
end

function category:GetTree()
	local categories = {}
    tinsert(categories, 1, self)
	local parent = self.Parent
	while parent ~= nil do
		tinsert(categories, 1, parent)
		parent = parent.Parent
    end
    return categories
end

function category:GetPath()
    local categoriesTree = self:GetTree()
    local path = categoriesTree[1].Name
    for j = 2, #categoriesTree do
        path = path .. " > " .. categoriesTree[j].Name
    end
    return path
end

local function GetFilteredAchievementNumbers(achievements, filters, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, ignoreFilters) -- , numOfIncompAch
	if not achievements then
		return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
	end
	for _, achievement in next, achievements do
		numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = addon.GetAchievementNumbers(filters, achievement, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, ignoreFilters) -- , numOfIncompAch
	end
	return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
end

function category:GetAchievementNumbers()
    -- numOfIncompAch is not used right now so we can leave this one out untill needed
	local numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = 0, 0, 0, 0 -- , numOfIncompAch = 0

	if not self then
		return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
	end

	self:UnMergeAchievements()
	self.Merged = nil

	local showCollapseIcon = false
	local children = self.Children
	if children then
		for _, child in next, children do
			local childNumOfAch, childNumOfCompAch, childNumOfNotObtAch, childNumOfFutureAch = child:GetAchievementNumbers() -- , childNumOfIncompAch
			numOfAch = numOfAch + childNumOfAch
			numOfCompAch = numOfCompAch + childNumOfCompAch
			numOfNotObtAch = numOfNotObtAch + childNumOfNotObtAch
			numOfFutureAch = numOfFutureAch + childNumOfFutureAch
			-- numOfIncompAch = numOfIncompAch + childNumOfIncompAch;
			showCollapseIcon = showCollapseIcon or childNumOfAch > 0
		end
	end

	local filters = addon.Filters
	local filters2
	if filters then
		filters2 = filters:GetFilters(self)
	end

	numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = GetFilteredAchievementNumbers(self.Achievements, filters2, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, self.IgnoreFilters) -- , numOfIncompAch
	numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = GetFilteredAchievementNumbers(self.MergedAchievements, filters2, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, self.IgnoreFilters) -- , numOfIncompAch

	local mergeSmallCategories = false
	if filters then
		mergeSmallCategories = addon.Settings.GetObject("filters").MergeSmallCategories
	end
	if mergeSmallCategories then
		local mergeSmallCategoriesThreshold = addon.Settings.Get("categories.mergeSmallThreshold")
		if self.Parent and self.CanMerge then
			if self.Achievements then
				if numOfAch < mergeSmallCategoriesThreshold then
					if not self.Merged then
						self.Parent:MergeCategory(self)
						for _, merged in next, self.MergedCategories or {} do -- the smaller ones merged into this one go along
							self.Parent:MergeCategory(merged)
						end
						self.Merged = true
					end
					numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = 0, 0, 0, 0
				end
			end
		end
	end

	-- Caching the data in the category increases memory usage but improves performance which is more important here
	self.NumOfAch = numOfAch
	self.NumOfCompAch = numOfCompAch
	self.NumOfNotObtAch = numOfNotObtAch
	self.NumOfFutureAch = numOfFutureAch
	-- category.NumOfIncompAch = numOfIncompAch;
	self.ShowCollapseIcon = showCollapseIcon

	return numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch -- , numOfIncompAch
end

-- The child of the tab root above self: the categories frame counts per top-level category (GetDisplayCategories)
function category:GetTopLevel()
    local topLevel = self
    while topLevel.Parent and not topLevel.Parent.TabName do
        topLevel = topLevel.Parent
    end
    return topLevel
end

function category:MarkCountsDirty()
    self:GetTopLevel().CountsDirty = true
end

function category:GetMergedCategory()
	local cat = self
	if addon.Settings.GetObject("filters").MergeSmallCategories then
		while cat.Merged do
			cat = cat.Parent
		end
	end
	return cat
end

function category:SetTabName(tabName)
	self.TabName = tabName
	self.Children = self.Children or {}
	for _, child in next, self.Children do
		child.NotHidden = self.TabName -- Has parent so initially we are hidden
	end
end

function category:SetAlwaysVisible(value)
	self.AlwaysVisible = value
end

function category:SetFlexibleData(value)
	self.HasFlexibleData = value
	self.CountsDirty = value -- Mark flexible categories dirty until first calculation
end