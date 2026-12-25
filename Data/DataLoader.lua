local _, addon = ...
addon.DataLoader = {}
local dataLoader = addon.DataLoader

-- Every kind of data the login load reads, described once (docs/work/2026-12-24-one-data-loader). The data files fill
-- KrowiAF[Name], a table of groups by key; each group becomes a task group of the load (Data/TaskRunner.lua).
-- - Name: the table's name on KrowiAF, and the source the load diagnostics give (Data/LoadDiagnostics.lua)
-- - Title: the name in the debug trace
-- - Owner: "Core", or the feature that alone reads the data, whose kind is left out while that feature is not started. A
--   feature describes its own (Features.lua, AddDataKind). The events are the core's: the obtainable state reads them too
--   (Data/TemporaryObtainable.lua)
-- - RefersTo: the kinds whose objects this one looks up, which load first
-- - Needed: the moment the data is needed. Login is the only one so far
-- - AddEntry: the KrowiAF function that takes an entry its data file wrote as a bare table (PrepareEntries); a kind
--   without one has it in its entries already, from its builder
-- - GetGroups: the kind's own way to its groups, a list of {Key, Tasks}; without one, each group of the table as it is

local function GetEachGroup(groupsByKey)
    local groups = {}
    for key, tasks in next, groupsByKey do
        tinsert(groups, {Key = key, Tasks = tasks})
    end
    return groups
end

-- By patch, the oldest first; each group starts with setting the patch its key names (EE_PP_SS)
local function GetPatchGroups(groupsByKey)
    local groups = GetEachGroup(groupsByKey)
    sort(groups, function(a, b) return a.Key < b.Key end)
    for _, group in ipairs(groups) do
        local major = tonumber(group.Key:sub(1, 2))
        local minor = tonumber(group.Key:sub(4, 5))
        local patch = tonumber(group.Key:sub(7, 8))
        tinsert(group.Tasks, 1, {KrowiAF.SetAchievementPatch, major, minor, patch})
    end
    return groups
end

-- One group without a key: a task per tab tree, so a failing tree costs only its tab
local function GetCategoryGroups()
    local tasks = {KrowiAF.StartCategories}
    for _, treeName in next, KrowiAF.CategoryTreeOrder do
        tinsert(tasks, {KrowiAF.CreateCategoryTree, treeName})
    end
    tinsert(tasks, KrowiAF.CreatePluginCategoryTrees)
    tinsert(tasks, KrowiAF.FinishCategories)
    tinsert(tasks, addon.LoadState.TriggerOnCategoriesLoaded) -- the build has run; a tab whose tree failed has no categories now
    return {{Tasks = tasks}}
end

dataLoader.Kinds = {
    {Name = "AchievementData", Title = "Achievement Data", Owner = "Core", RefersTo = {}, Needed = "Login", GetGroups = GetPatchGroups},
    {Name = "CustomCriteriaData", Title = "Custom Criteria Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login", AddEntry = "AddCustomCriteriaData"},
    {Name = "CategoryData", Title = "Category Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login", GetGroups = GetCategoryGroups},
    {Name = "EventData", Title = "Event Data", Owner = "Core", RefersTo = {"CategoryData"}, Needed = "Login", AddEntry = "AddEventData"},
    {Name = "TooltipData", Title = "Additional Tooltip Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login", AddEntry = "AddTooltipData"},
    {Name = "PetBattleLinkData", Title = "Pet Battle Link Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login", AddEntry = "AddPetBattleLinkData"},
    {Name = "GuideData", Title = "Guide Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login"},
    {Name = "ZoneData", Title = "Zone Data", Owner = "Core", RefersTo = {"AchievementData"}, Needed = "Login"},
}
for _, kind in ipairs(addon.Features.DataKinds) do
    tinsert(dataLoader.Kinds, kind)
end

-- The kinds in the order they are described, each after the ones it refers to
function dataLoader.GetOrder(kinds)
    local byName, order, state = {}, {}, {}
    for _, kind in ipairs(kinds) do
        assert(not byName[kind.Name], kind.Name .. " is described twice")
        byName[kind.Name] = kind
    end
    local function Visit(kind)
        state[kind] = "visiting"
        for _, name in ipairs(kind.RefersTo) do
            local other = byName[name]
            assert(other, kind.Name .. " refers to " .. name .. ", which is not described")
            assert(state[other] ~= "visiting", kind.Name .. " refers to " .. name .. ", which refers back to it")
            if not state[other] then
                Visit(other)
            end
        end
        state[kind] = "done"
        tinsert(order, kind)
    end
    for _, kind in ipairs(kinds) do
        if not state[kind] then
            Visit(kind)
        end
    end
    return order
end

-- Puts each bare entry's function in front of it, once the data files have loaded (DataAddons/Loaders/PrepareEntries.lua):
-- the entries are read before login too (the event toggles, Features/EventReminders/EventOptions.lua)
function dataLoader.PrepareEntries()
    for _, kind in ipairs(dataLoader.Kinds) do
        local addEntry = kind.AddEntry and KrowiAF[kind.AddEntry]
        if addEntry then
            for _, group in next, KrowiAF[kind.Name] do
                for _, entry in next, group do
                    if addon.Util.IsTable(entry) and not addon.Util.IsFunction(entry[1]) then
                        tinsert(entry, 1, addEntry)
                    end
                end
            end
        end
    end
end

local function QueueKind(kind)
    local data = addon.Data
    for _, group in ipairs((kind.GetGroups or GetEachGroup)(KrowiAF[kind.Name])) do
        tinsert(group.Tasks, 1, {data.LoadDiagnostics.SetSource, kind.Name, group.Key})
        data.InjectLoadingDebug(group.Tasks, kind.Title .. ": " .. (group.Key or 1))
        tinsert(data.TasksGroups, 1, group.Tasks) -- in front: the runner takes the groups from the end
    end
end

-- Queues the task groups of every kind needed at the moment, but not the kind of a feature that is off or failed to start
function dataLoader.QueueTasks(moment)
    for _, kind in ipairs(dataLoader.GetOrder(dataLoader.Kinds)) do
        if kind.Needed == moment and (kind.Owner == "Core" or addon.Features.IsStarted(kind.Owner)) then
            QueueKind(kind)
        end
    end
end