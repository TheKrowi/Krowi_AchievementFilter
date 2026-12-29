local _, addon = ...
local browsingHistory = addon.BrowsingHistory

-- Each achievement window has a history of its own. It lives for one session only: category ids are generated at load time
-- and shift between releases, so a record from an earlier session would resolve to the wrong category
local history = {}
history.__index = history
browsingHistory.History = history -- its arrows: Buttons.lua

browsingHistory.Histories = {} -- by window (Gui/Windows.lua)

-- The history of the window, made at the first call
function browsingHistory.Of(window)
    local histories = browsingHistory.Histories
    if not histories[window] then
        histories[window] = setmetatable({Window = window, Records = {}, Index = 0}, history)
    end
    return histories[window]
end

function history:Add(category, achievement)
    if self.IsLocked then
        self:Unlock()
        return
    end

    if not achievement then
        return
    end

    local last = self.LastAdded
    if last and last.CategoryId == category.Id and last.AchievementId == achievement.Id then
        return
    end

    if category.HasFlexibleData then
        category = achievement.Category
    end

    self.LastAdded = {
        CategoryId = category.Id,
        AchievementId = achievement.Id
    }

    local records = self.Records
    for i = #records, self.Index + 1, -1 do
        records[i] = nil
    end

    tinsert(records, self.LastAdded)

    self.Index = #records
end

function history:GetMinIndex()
    return min(#self.Records, 1)
end

function history:GetMaxIndex()
    return #self.Records
end

function history:GetCurrentIndex()
    return self.Index
end

function history:SetIndexOffset(historyOffset)
    self.Index = self.Index + historyOffset
end

function history:GetCurrentRecord()
    self.IsLocked = true
    return self.Records[self.Index]
end

function history:Unlock()
    self.IsLocked = nil
end

function history:GetAllRecords()
    return self.Records
end