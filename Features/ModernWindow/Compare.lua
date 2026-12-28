local _, addon = ...
local modernWindow = addon.ModernWindow
local L = addon.L

-- Compare: what another player earned beside your own, on every tab but Guild. A mode of the window, started and ended with
-- the button at its top left, and ended when the window closes.
--
-- The game compares with one player at a time for all addons together, and whoever asks last or clears it ends it for
-- everyone. So the moment the answer comes, everything the window may show is copied, and from then on only that copy is
-- read. The game's comparison itself is never cleared here: it may be another addon's by then. The copy is never saved.
local current -- {Unit, Guid, Name}, IsAsked, and once there: {Earned, Statistics, Points}, or HasNoAnswer; nil while nothing is compared
local maxWait = 10 -- seconds
local icon = "Interface\\Icons\\INV_Misc_GroupLooking"
local otherR, otherG, otherB = 0.55, 0.78, 1 -- the other's side, in the rows as at the top

-- [[ Which ids there are ]] --

-- What the copy asks for: every achievement and statistic of the game, not only what the addon has loaded by then. The game finds
-- a statistic by its place in a category far too slowly (FillList.lua), but tells of an id at once what it is. Walked
-- once a session over the frames, from the mouse on the button on, and the question waits for it: the copy cannot
local lastId = 100000 -- far past the game's highest
local sliceTime = 4 -- ms a frame
local achievementIds, statisticIds, nextId = {}, {}, 1

local function HasIds()
    return nextId > lastId
end

local function FindIds()
    local start = debugprofilestop()
    while not HasIds() do
        local id, _, _, _, _, _, _, _, _, _, _, _, _, _, isStatistic = GetAchievementInfo(nextId)
        if canaccessvalue(isStatistic) and isStatistic then
            tinsert(statisticIds, nextId)
        elseif id then
            tinsert(achievementIds, nextId)
        end
        nextId = nextId + 1
        if nextId % 100 == 0 and debugprofilestop() - start >= sliceTime then
            return
        end
    end
end

-- [[ The copy ]] --

local function CopyEarned()
    local earned = {}
    for _, id in ipairs(achievementIds) do
        local isEarned, month, day, year = GetAchievementComparisonInfo(id)
        if not canaccessvalue(isEarned) or isEarned and not (canaccessvalue(month) and canaccessvalue(day) and canaccessvalue(year)) then
            earned[id] = "?"
        elseif isEarned then
            earned[id] = FormatShortDate(day, month, year)
        end
    end
    return earned
end

local function CopyStatistics()
    local statistics = {}
    for _, id in ipairs(statisticIds) do
        local value = GetComparisonStatistic(id)
        if canaccessvalue(value) then
            statistics[id] = value
        else
            statistics[id] = "?"
        end
    end
    return statistics
end

local function CopyPoints()
    local points = GetComparisonAchievementPoints()
    return canaccessvalue(points) and BreakUpLargeNumbers(points) or "?"
end

-- [[ What the rows ask ]] --

-- Nil while there is nothing to show beside the player's own: nothing compared, or no answer yet
function modernWindow.GetOthersDate(id)
    if current and current.Earned then
        return current.Earned[id] or INCOMPLETE
    end
end

function modernWindow.GetOthersStatistic(id)
    if current and current.Statistics then
        return current.Statistics[id] or "--"
    end
end

function modernWindow.IsComparing()
    return current ~= nil
end

function modernWindow.MakeOthersText(row, font)
    local text = row:CreateFontString(nil, "ARTWORK", font)
    text:SetTextColor(otherR, otherG, otherB)
    text:SetJustifyH("RIGHT")
    text:SetWordWrap(false)
    return text
end

-- [[ Starting and ending ]] --

local function GetReadable(value)
    return canaccessvalue(value) and value or nil
end

-- Why the unit cannot be compared with, nil when it can
local function GetProblem(unit)
    if not GetReadable(UnitIsPlayer(unit)) or GetReadable(UnitIsUnit(unit, "player")) then
        return L["Compare No Target"]
    end
    if not GetReadable(CanInspect(unit)) or not GetReadable(UnitGUID(unit)) then
        return L["Compare Not Possible"]
    end
end

function modernWindow.CanCompare(unit)
    return GetProblem(unit) == nil
end

local function UpdateRow(row)
    if row.UpdateOther then
        row:UpdateOther()
    end
end

local function GetState()
    if current.Points then
        return L["Compare Points"]:K_ReplaceVars(current.Points)
    end
    return current.HasNoAnswer and L["Compare No Answer"] or L["Compare Waiting"]
end

local function UpdateButton(button)
    button.IsGreyed = not current and GetProblem("target") ~= nil
    button.Icon:SetDesaturated(button.IsGreyed)
    button.Icon:SetAlpha(button.IsGreyed and 0.5 or 1)
end

local function Update()
    local frame = KrowiAF_ModernWindow
    local button = frame.CompareButton
    UpdateButton(button)
    button.Name:SetText(current and current.Name or nil)
    button.State:SetText(current and GetState() or nil)
    modernWindow.Window.AchievementsFrame.ScrollBox:ForEachFrame(UpdateRow)
    local statistics = modernWindow.GameTabs.Statistics.List
    if statistics and statistics.ScrollBox:GetDataProvider() then
        statistics.ScrollBox:ForEachFrame(UpdateRow)
    end
end

local function StopWaiting(button)
    button:UnregisterEvent("INSPECT_ACHIEVEMENT_READY")
end

-- Once the ids are there. Another player can stand behind the unit by then
local function Ask(button)
    current.IsAsked = true
    if GetReadable(UnitGUID(current.Unit)) == current.Guid then
        button:RegisterEvent("INSPECT_ACHIEVEMENT_READY") -- before the question
        SetAchievementComparisonUnit(current.Unit)
    else
        current.HasNoAnswer = true
        Update()
    end
end

function modernWindow.EndCompare()
    if current then
        current = nil
        StopWaiting(KrowiAF_ModernWindow.CompareButton)
        Update()
    end
end

local function OnUpdate(self)
    FindIds()
    if HasIds() then
        self:SetScript("OnUpdate", nil)
        if current and not current.IsAsked then
            Ask(self)
        end
    end
end

local function StartFindingIds(button)
    if not HasIds() then
        button:SetScript("OnUpdate", OnUpdate)
    end
end

-- With the player behind the unit, also over a comparison with another one. False when that is not possible
function modernWindow.StartCompare(unit)
    if GetProblem(unit) then
        return false
    end
    local name = GetReadable((UnitName(unit))) or "?"
    local started = {Unit = unit, Guid = UnitGUID(unit), Name = name}
    current = started
    local button = KrowiAF_ModernWindow.CompareButton
    StopWaiting(button) -- for the one before
    C_Timer.After(maxWait, function()
        started.HasNoAnswer = true -- one that comes later still counts
        if current == started then
            Update()
        end
    end)
    Update()
    if HasIds() then
        Ask(button)
    else
        StartFindingIds(button)
    end
    return true
end

local function OnAnswer(self, guid)
    if not canaccessvalue(guid) or guid ~= current.Guid then -- another addon's question
        return
    end
    -- Whole or not at all: the game can stop a long script in combat
    local earned, statistics, points = CopyEarned(), CopyStatistics(), CopyPoints()
    current.Earned, current.Statistics, current.Points = earned, statistics, points
    StopWaiting(self)
    Update()
end

-- [[ The button ]] --

local function OnEvent(self, event, ...)
    if event == "INSPECT_ACHIEVEMENT_READY" then
        OnAnswer(self, ...)
    else
        UpdateButton(self)
    end
end

local function OnClick()
    if current then
        modernWindow.EndCompare()
    else
        modernWindow.StartCompare("target")
    end
end

-- The target may have come within reach since, which no event tells
local function OnEnter(self)
    UpdateButton(self)
    if not self.IsGreyed then
        StartFindingIds(self)
    end
    Krowi_Tooltip:SetOwner(self, "ANCHOR_RIGHT")
    Krowi_Tooltip:SetText(COMPARE_ACHIEVEMENTS, 1, 0.82, 0)
    Krowi_Tooltip:AddLine(current and L["Compare End Desc"] or GetProblem("target") or L["Compare Start Desc"], 1, 1, 1, true)
    Krowi_Tooltip:Show()
end

local function OnLeave()
    Krowi_Tooltip:Hide()
end

local function OnShow(self)
    self:RegisterEvent("PLAYER_TARGET_CHANGED")
    UpdateButton(self)
end

local function OnHide(self)
    self:UnregisterEvent("PLAYER_TARGET_CHANGED")
    if not modernWindow.IsShown() then -- not when the whole interface is hidden
        modernWindow.EndCompare()
    end
end

-- After the search box, which the name ends at
function modernWindow.MakeCompareButton(frame)
    local button = addon.Gui.HeaderButtons.NewRound(frame, icon)
    button:SetPoint("TOPLEFT", 60, -21)
    button.Name = button:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    button.Name:SetPoint("BOTTOMLEFT", button, "RIGHT", 2, 0)
    button.Name:SetPoint("RIGHT", modernWindow.Window.SearchBox, "LEFT", -12, 0)
    button.Name:SetTextColor(otherR, otherG, otherB)
    button.Name:SetJustifyH("LEFT")
    button.Name:SetWordWrap(false)
    button.State = button:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    button.State:SetPoint("TOPLEFT", button, "RIGHT", 2, -2)
    button.State:SetPoint("RIGHT", modernWindow.Window.SearchBox, "LEFT", -12, 0)
    button.State:SetJustifyH("LEFT")
    button.State:SetWordWrap(false)
    button:SetScript("OnClick", OnClick)
    button:SetScript("OnEnter", OnEnter)
    button:SetScript("OnLeave", OnLeave)
    button:SetScript("OnEvent", OnEvent)
    button:SetScript("OnShow", OnShow)
    button:SetScript("OnHide", OnHide)
    frame.CompareButton = button
end