local _, addon = ...

-- What the Summary of an achievement window shows, without a frame: a bar per category of the open tab with their total, and
-- the character's latest achievements (docs/work/2026-12-29-modern-window-for-players, step 5). Every window asks here and
-- draws the answer its own way.
addon.Gui.SummaryContents = {}
local summaryContents = addon.Gui.SummaryContents

-- Whether the category gets a bar, its counts made right first
local function HasBar(category)
    if category.NumOfAch then -- one the category list never showed stays out
        addon.Counts.Refresh(category)
    end
    return not category.IsSummary and not category.HasFlexibleData and category.NumOfAch and category.NumOfAch > 0
end

-- The categories with a bar from first to last, and the sums of their counts by the same names; nil while the tab's
-- categories are not loaded yet, or failed to load
function summaryContents.GetBars(tab)
    local categories = tab:GetCategories()
    if not categories then
        return nil
    end
    local withBar, total = {}, {NumOfAch = 0, NumOfCompAch = 0, NumOfFutureAch = 0, NumOfNotObtAch = 0}
    for _, category in ipairs(categories) do
        if HasBar(category) then
            if category.NumOfCompAch == nil or category.NumOfNotObtAch == nil or category.NumOfFutureAch == nil then
                category:GetAchievementNumbers()
            end
            tinsert(withBar, category)
            for name, sum in next, total do
                total[name] = sum + category[name]
            end
        end
    end
    return withBar, total
end

-- No frame, never drawn: it only remembers which earn the latest achievements were read after, for every window
local reader = {ChangeKinds = {"Earned"}, IsVisible = function() return false end}
local isListening

-- The ids of the character's latest achievements, newest first
function summaryContents.GetLatest()
    local achievements, guid = addon.SavedVariables.Achievements, UnitGUID("player")
    local latest, isFirst = achievements.GetLastCompleted(guid), not isListening
    if isFirst then -- Data/Changes.lua loads after this file
        addon.Changes.Listen(reader)
        isListening = true
    end
    if isFirst or addon.Changes.HasMissed(reader) or type(latest) ~= "table" or #latest ~= addon.Settings.Get("summary.numAchievements") then
        achievements.RefreshLastCompleted(guid)
        addon.Changes.SetSeen(reader)
    end
    return achievements.GetLastCompleted(guid)
end