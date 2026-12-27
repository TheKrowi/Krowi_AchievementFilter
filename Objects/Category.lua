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
    self:MarkCountsDirty()
    return achievement
end

function category:AddExcludedAchievement(achievement)
    self.Achievements = self.Achievements or {} -- By creating the achievements table here we reduce memory usage because not every category has achievements
    achievement:AddExcludedCategory(self)
    tinsert(self.Achievements, achievement)
    self:MarkCountsDirty()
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
    self:MarkCountsDirty()
end

function category:RemoveExcludedAchievement(achievement)
    self:RemoveAchievement(achievement)
    self:MarkCountsDirty()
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

-- A tab gets its categories once its whole tree is made (Api/CategoryDataApi.lua), which takes some frames of the login load
function category:IsOnTab()
    local tab = addon.Tabs[self:GetTree()[1].TabName or ""]
    return tab ~= nil and tab.Categories ~= nil
end

function category:GetPath()
    local categoriesTree = self:GetTree()
    local path = categoriesTree[1].Name
    for j = 2, #categoriesTree do
        path = path .. " > " .. categoriesTree[j].Name
    end
    return path
end

-- The child of the tab root above self: a count is made and kept per top-level category (Data/Counts.lua)
function category:GetTopLevel()
    local topLevel = self
    while topLevel.Parent and not topLevel.Parent.TabName do
        topLevel = topLevel.Parent
    end
    return topLevel
end

function category:MarkCountsDirty()
    addon.Counts.CategoryChanged(self:GetTopLevel())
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
end