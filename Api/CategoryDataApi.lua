local _, addon = ...

KrowiAF.CategoryData = {}

-- The tabs whose tree is being made: a tree can take more than a frame (Data/TaskRunner.lua, PauseLoad), and until it is
-- done its tab stays without categories, as before its turn. A tree that failed shows what it had made once the next is
local newRoots = {}
local function SetCategoryRootForTab(id, tabName)
    addon.Data.Categories[id]:SetTabName(tabName)
    tinsert(newRoots, {Tab = assert(addon.Tabs[tabName], "Tab '" .. tostring(tabName) .. "' is not registered"), Id = id})
end

local function ShowNewRoots()
    for _, root in ipairs(newRoots) do
        root.Tab.Categories = addon.Data.Categories[root.Id].Children
        root.Tab.Category = addon.Data.Categories[root.Id]
    end
    wipe(newRoots)
end

local function AddAchievements(categoryId, achievementIds)
    local category = addon.Data.Categories[categoryId]
    for _, achievementId in next, achievementIds do
        local achievement = addon.Data.Achievements[achievementId]
        if achievement then
            category:AddAchievement(achievement)
        else
            addon.Data.LoadDiagnostics:Report(addon.Data.LoadDiagnostics.Kind.UnregisteredAchievement, achievementId, "category " .. tostring(category.Name))
        end
    end
end

function KrowiAF.AddIfNewCategoryData(id, name, parent, canMerge)
    if addon.Data.Categories[id] then
        return
    end
    addon.Data.Categories[id] = addon.Objects.Category:New(id, name, canMerge)

    local parentId = addon.Util.IsTable(parent) and parent.Id or parent
    if parentId then
        addon.Data.Categories[parentId]:AddCategory(addon.Data.Categories[id])
    end

    return addon.Data.Categories[id]
end

local nextCategoryId = 9000
local ParseCategory
local ParseCategoryV2
local function ParseChildData(categoryId, childData)
    local index = 1
    if addon.Util.IsNumber(childData[1]) then
        index = index + 1
    end

    if not addon.Util.IsTable(childData) then
        return
    end

    if childData._v2 then
        ParseCategoryV2(childData, addon.Data.Categories[categoryId])
        return
    end

    if childData.TabName then
        SetCategoryRootForTab(categoryId, childData.TabName)
    end

    if childData.IgnoreFactionFilter then
        addon.Data.Categories[categoryId]:SetIgnoreFactionFilter()
    end

    if childData.IgnoreCollapsedChainFilter then
        addon.Data.Categories[categoryId]:SetIgnoreCollapsedChainFilter()
    end

    if childData.Tooltip then
        addon.Data.Categories[categoryId]:SetTooltip(childData.Tooltip)
    end

    if childData.TabName or childData.IgnoreFactionFilter or childData.IgnoreCollapsedChainFilter or childData.Tooltip then
        return
    end

    if addon.Util.IsString(childData[index]) then
        ParseCategory(childData, addon.Data.Categories[categoryId])
        return
    end

    if (#childData == 1 or addon.Util.IsNumber(childData[2])) then
        AddAchievements(categoryId, childData)
        return
    end

    -- No branch took the node, so it and everything under it is gone; say so instead of staying silent
    addon.Data.LoadDiagnostics:Report(addon.Data.LoadDiagnostics.Kind.UnparsedCategoryNode, categoryId,
        "node under category " .. tostring(addon.Data.Categories[categoryId].Name) .. " starts with " .. type(childData[1]) .. " " .. tostring(childData[1]) .. "; a V1 node is { [id,] name, [canMerge,] children... }")
end

local deferredCategories = {}
function ParseCategoryV2(node, parent)
    if node._injection then
        local targetId = node.TargetId
        if addon.Util.IsString(targetId) then
            targetId = addon.Data.CategoryKeys and addon.Data.CategoryKeys[targetId]
            assert(targetId, "Injection target category key '" .. tostring(node.TargetId) .. "' not found. Ensure the category declaring that key is loaded before the injection.")
        end
        local targetCat = addon.Data.Categories[targetId]
        assert(targetCat, "Injection target category " .. tostring(node.TargetId) .. " not found. Ensure the target category is loaded before the injection.")
        if node.Children then
            for _, child in next, node.Children do
                ParseChildData(targetId, child)
            end
        end
        return
    end

    local categoryId
    if node.Id then
        categoryId = node.Id
    else
        categoryId = nextCategoryId
        nextCategoryId = nextCategoryId + 1
        assert(not addon.Data.Categories[categoryId], "Auto-generated category ID " .. categoryId .. " collides with an existing category. Consider raising the nextCategoryId start value.")
    end

    KrowiAF.AddIfNewCategoryData(categoryId, node.Name, parent, node.CanMerge)

    -- A node another data file has to attach to declares a string key instead of spending a number
    -- from the shared id space; KrowiAF.NewInjection takes either. See Api/CategoryDataBuilder.lua.
    if node.CategoryKey then
        addon.Data.CategoryKeys = addon.Data.CategoryKeys or {}
        assert(not addon.Data.CategoryKeys[node.CategoryKey], "Category key '" .. tostring(node.CategoryKey) .. "' is already taken by category " .. tostring(addon.Data.CategoryKeys[node.CategoryKey]) .. ". Each key names exactly one category.")
        addon.Data.CategoryKeys[node.CategoryKey] = categoryId
    end

    if node.TabName then
        SetCategoryRootForTab(categoryId, node.TabName)
    end
    if node.IgnoreFactionFilter then
        addon.Data.Categories[categoryId]:SetIgnoreFactionFilter()
    end
    if node.IgnoreCollapsedChainFilter then
        addon.Data.Categories[categoryId]:SetIgnoreCollapsedChainFilter()
    end
    if node.Tooltip then
        addon.Data.Categories[categoryId]:SetTooltip(node.Tooltip)
    end

    if node.Achievements then
        AddAchievements(categoryId, node.Achievements)
    end
    if node.Children then
        for _, child in next, node.Children do
            ParseChildData(categoryId, child)
        end
    end
    addon.PauseLoad()
end

function ParseCategory(category, parent)
    if category._v2 then
        return ParseCategoryV2(category, parent)
    end

    local index = 1
    local categoryId, categoryName, categoryCanMerge
    if addon.Util.IsNumber(category[1]) then
        categoryId = category[1]
        index = index + 1
    else
        categoryId = nextCategoryId
        nextCategoryId = nextCategoryId + 1
        assert(not addon.Data.Categories[categoryId], "Auto-generated category ID " .. categoryId .. " collides with an existing category. Consider raising the nextCategoryId start value.")
    end

    if addon.Util.IsString(category[index]) then
        categoryName = category[index]
        index = index + 1
    end

    if addon.Util.IsBoolean(category[index]) then
        categoryCanMerge = category[index]
        index = index + 1
    end

    if not addon.Data.Categories[categoryId] and not categoryName then
        deferredCategories[categoryId] = category
        assert(parent == nil, "Error: Parent category is not nil. Verify the category hierarchy.")
        return
    end

    KrowiAF.AddIfNewCategoryData(categoryId, categoryName, parent, categoryCanMerge)

    while category[index] do
        ParseChildData(categoryId, category[index])
        index = index + 1
    end

    if deferredCategories[categoryId] then
        category = deferredCategories[categoryId]
        deferredCategories[categoryId] = nil
        ParseCategory(category)
    end
end

local parsed
local function ParseOnce(categoryData)
    if parsed[categoryData] then return end
    parsed[categoryData] = true
    ParseCategory(categoryData)
end

-- The category build runs in steps, each tab's tree a task of its own in the login load (Data/DataLoader.lua), so a tree that
-- fails costs only its own tab (docs/work/337-handynotes-categories). The trees keep their order, so the ids drawn for
-- categories without one stay the same.
KrowiAF.CategoryTreeOrder = { "Achievements", "Expansions", "Events", "PvP", "Specials" }

function KrowiAF.StartCategories()
    parsed = {}
end

function KrowiAF.CreateCategoryTree(treeName)
    local categoryData = KrowiAF.CategoryData[treeName]
    if categoryData then
        ParseOnce(categoryData)
    end
    ShowNewRoots()
end

-- The plugins' trees, walked when the task runs: a plugin registers its tree in its own PLAYER_LOGIN, after this addon's
-- load is registered (Api/ApiDocumentation.lua). Each tree is protected on its own, as the load's runner protects a task
-- (Data/TaskRunner.lua), so one plugin cannot drop another's
local pluginTree
local function ParsePluginTree()
    ParseOnce(pluginTree)
end
local function OnPluginTreeError(err)
    local diagnostics = addon.Data.LoadDiagnostics
    diagnostics:Report(diagnostics.Kind.TaskFailed, "plugin category tree", tostring(err))
    return CallErrorHandler(err)
end
function KrowiAF.CreatePluginCategoryTrees()
    for _, categoryData in next, KrowiAF.CategoryData do
        if not parsed[categoryData] then
            pluginTree = categoryData
            xpcall(ParsePluginTree, OnPluginTreeError)
        end
    end
    pluginTree = nil
    ShowNewRoots()
end

function KrowiAF.FinishCategories()
    parsed = nil
end

function KrowiAF.CreateCategories()
    KrowiAF.StartCategories()
    for _, treeName in next, KrowiAF.CategoryTreeOrder do
        KrowiAF.CreateCategoryTree(treeName)
    end
    KrowiAF.CreatePluginCategoryTrees()
    KrowiAF.FinishCategories()
end