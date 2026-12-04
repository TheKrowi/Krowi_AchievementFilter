local addonName, addon = ...
addon.Tests.Progress = {}
local progress = addon.Tests.Progress

-- The parts of a category's progress bar (issue #438, docs/work/438-future-progress): earned in green, the achievements
-- that come back or arrive later (obtainable state Future) in orange, and those gone for good (Past) in red. The counts
-- come from addon.GetAchievementNumbers (Globals.lua) per achievement and category:GetAchievementNumbers
-- (Objects/Category.lua) per category; the category tooltip and the world map button's tooltip draw them through
-- addon.Gui.ShowStatusBarTooltip, the Summary through its own bars.
-- Fake achievements, made the obtainable suite's way with Obtainable() date windows far from today, give each state; a
-- fake is earned through the addon's GetAchievementInfo, wrapped for the scenario. Filters are passed as { Ignore = true },
-- which Filters.Validate accepts at once, so the player's filters do not change a count.
-- Labels: "total t, earned e, orange o, red r" for counts; for a bar "values v1/v2/v3/v4 of max, colours c1/c2/c3/c4,
-- text <text>", the colours by name (green, orange, red, none for no colour or black, other) and the text without its
-- colour codes, then the tooltip's lines under the bar by colour and count (Krowi's pick of 2026-12-04: a line per part).
-- The same scenarios run in game (/kaftest progress) and headlessly (.claude/tools/headless/run-tests.lua) on the data
-- load of client-env.lua, where the tooltip's bar is the call ShowStatusBarTooltip makes.
-- Before the change (headless on both clients, 2026-12-04) one red part held Past and Future together: counts-row gave
-- "orange 0, red 2", counts-category "orange 0, red 4", tooltip "values 12/5/0/0 ... colours green/red/none/none, text
-- 12 (+5) / 40".

local fakeBaseId = 999999200
local fakePatch = "040003"

-- Obtainable() arguments per fake; nil: no record, the achievement is always obtainable
local fakes = {
    {Name = "earned", Earned = true},
    {Name = "current", Args = {"From", "Date", {2000, 1, 1}}},
    {Name = "future", Args = {"From", "Date", {2099, 1, 1}}},
    {Name = "past", Args = {"From", "Date", {2000, 1, 1}, "Until", "Date", {2001, 1, 1}}},
    {Name = "none"}
}

progress.Scenarios = {
    -- the five fakes counted one by one, as the world map button does
    {Name = "counts-row", Recorded = "total 5, earned 1, orange 1, red 1", Target = "total 5, earned 1, orange 1, red 1"},
    -- a parent category with the five and a child with the five: the parent's counts, as the category list keeps them
    {Name = "counts-category", Recorded = "total 10, earned 2, orange 2, red 2", Target = "total 10, earned 2, orange 2, red 2"},
    -- the category tooltip of 40 achievements, 12 earned, 3 Future and 5 Past
    {Name = "tooltip",
        Recorded = "values 12/3/5/0 of 40, colours green/orange/red/none, text 12 (+3) (+5) / 40, lines orange 3/red 5",
        Target = "values 12/3/5/0 of 40, colours green/orange/red/none, text 12 (+3) (+5) / 40, lines orange 3/red 5"},
    -- the same with Show Not Obtainable off
    {Name = "tooltip-off",
        Recorded = "values 12/0/0/0 of 40, colours green/orange/red/none, text 12 / 40, lines none",
        Target = "values 12/0/0/0 of 40, colours green/orange/red/none, text 12 / 40, lines none"},
    -- the Events tab's Summary: its total bar holds the sums of the tab's categories. Before the change it put Past and
    -- Future in its red part (and drew it with the setting off)
    {Name = "summary-total", GameOnly = true, Recorded = "matches", Target = "matches"},
    -- the same total bar hovered: the category tooltip, with its parts' lines (Krowi, 2026-12-04: "The tooltips on the
    -- summary bars need to show like the categories"). Before, the Summary's bars had no tooltip
    {Name = "summary-tooltip", GameOnly = true, Recorded = "matches", Target = "matches"}
}

local function Count(value)
    return value or 0
end

local function CountsLabel(total, earned, future, past)
    return ("total %d, earned %d, orange %d, red %d"):format(Count(total), Count(earned), Count(future), Count(past))
end

local function ColourName(colour)
    if not colour or (colour.R == 0 and colour.G == 0 and colour.B == 0) then
        return "none"
    end
    local colours = addon.Util.Colors
    for _, name in next, {"Green", "Orange", "Red"} do
        local known = colours[name .. "RGB"]
        if known and known.R == colour.R and known.G == colour.G and known.B == colour.B then
            return name:lower()
        end
    end
    return "other"
end

-- A line as "<colour> <count>": the colour by name within rounding (a font string gives its colour back as floats), the
-- first number in its text, so the label is the same in every language
local function LineLabel(line)
    local name = "other"
    local colours = addon.Util.Colors
    for _, known in next, {"Orange", "Red"} do
        local rgb = colours[known .. "RGB"]
        if math.abs(rgb.R - line.R) < 0.01 and math.abs(rgb.G - line.G) < 0.01 and math.abs(rgb.B - line.B) < 0.01 then
            name = known:lower()
        end
    end
    return name .. " " .. tostring(line.Text:match("%d+"))
end

local function BarLabel(bar)
    local values, colours, lines = {}, {}, {}
    for i = 1, 4 do
        values[i] = tostring(Count(bar.Values[i]))
        colours[i] = ColourName(bar.Colors[i])
    end
    for _, line in ipairs(bar.Lines) do
        tinsert(lines, LineLabel(line))
    end
    return ("values %s of %s, colours %s, text %s, lines %s"):format(table.concat(values, "/"), tostring(bar.Max),
        table.concat(colours, "/"), tostring(addon.Util.Colors.RemoveColor(bar.Text)), #lines > 0 and table.concat(lines, "/") or "none")
end

local made
local function MakeFakes()
    if made then
        return made
    end
    made = {}
    for index, fake in ipairs(fakes) do
        local achievement = addon.Objects.Achievement:New(fakeBaseId + index)
        achievement.BuildVersion = addon.Data.BuildVersions[fakePatch] -- not passed to New, which would mark the patch in use
        if fake.Args then
            achievement:SetTemporaryObtainable(unpack(fake.Args))
        end
        achievement.Earned = fake.Earned
        tinsert(made, achievement)
    end
    return made
end

-- Runs call() with the fakes' earned state given by the addon's GetAchievementInfo, and puts it back, also when it raises
local function WithFakesEarned(call)
    local getInfo = addon.GetAchievementInfo
    local earned = {}
    for _, achievement in next, MakeFakes() do
        earned[achievement.Id] = achievement.Earned
    end
    addon.GetAchievementInfo = function(id, ...)
        if earned[id] ~= nil then
            return id, "Fake " .. id, 0, earned[id] and true or false
        end
        return getInfo(id, ...)
    end
    local ok, result = pcall(call)
    addon.GetAchievementInfo = getInfo
    if not ok then
        error(result, 0)
    end
    return result
end

-- Runs call() with the setting set to show, put back afterwards, also when it raises
local function WithShowNotObtainable(show, call)
    local before = addon.Settings.Get("categories.tooltip.showNotObtainable")
    addon.Settings.Set("categories.tooltip.showNotObtainable", show)
    local ok, result = pcall(call)
    addon.Settings.Set("categories.tooltip.showNotObtainable", before)
    if not ok then
        error(result, 0)
    end
    return result
end

local ignoreAll = {Ignore = true}

-- env: IsRetail(), Setup() -> ok[, reason], StatusBarTooltip() -> bar {Values, Colors, Max, Text}, SummaryTotal() ->
-- label or nil and why, Teardown(); in game only InGame
local steps = {}

steps["counts-row"] = function()
    return WithFakesEarned(function()
        local total, earned, past, future = 0, 0, 0, 0
        for _, achievement in next, MakeFakes() do
            total, earned, past, future = addon.GetAchievementNumbers(ignoreAll, achievement, total, earned, past, future)
        end
        return CountsLabel(total, earned, future, past)
    end)
end

steps["counts-category"] = function()
    local category = addon.Objects.Category
    local parent = category:New(nil, "Progress test parent")
    local child = parent:AddCategory(category:New(nil, "Progress test child"))
    parent.Achievements, child.Achievements = MakeFakes(), MakeFakes()
    local filters = addon.Filters
    local getFilters = filters.GetFilters
    filters.GetFilters = function() return ignoreAll end
    local ok, result = pcall(WithFakesEarned, function()
        parent:GetAchievementNumbers()
        return CountsLabel(parent.NumOfAch, parent.NumOfCompAch, parent.NumOfFutureAch, parent.NumOfNotObtAch)
    end)
    filters.GetFilters = getFilters
    if not ok then
        error(result, 0)
    end
    return result
end

local function TooltipLabel(env, show)
    return WithShowNotObtainable(show, function()
        local frame = env.TooltipOwner()
        frame.Text = "Progress test"
        frame.NumOfAch, frame.NumOfCompAch, frame.NumOfFutureAch, frame.NumOfNotObtAch = 40, 12, 3, 5
        addon.Gui.ShowStatusBarTooltip(frame)
        local label = BarLabel(env.StatusBarTooltip())
        addon.ProgressBarLib.GameTooltipWithProgressBar:Hide()
        return label
    end)
end

steps["tooltip"] = function(env)
    return TooltipLabel(env, true)
end

steps["tooltip-off"] = function(env)
    return TooltipLabel(env, false)
end

steps["summary-total"] = function(env)
    return WithShowNotObtainable(true, function()
        return env.SummaryTotal()
    end)
end

steps["summary-tooltip"] = function(env)
    return WithShowNotObtainable(true, function()
        return env.SummaryTotal(true)
    end)
end

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line, GameOnly
local function RunScenario(env, scenario, isRetail, ready, reason)
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    local status, targetMet, tail
    if not ready then
        status, tail = "SKIP", reason or "setup failed"
    else
        local ok, got, skipped = pcall(steps[scenario.Name], env)
        if not ok then
            got = "error " .. tostring(got)
        end
        if got == nil then
            status, tail = "SKIP", skipped
        else
            status = got == recorded and "PASS" or "FAIL"
            targetMet = got == target
            tail = ("got=[%s] target=[%s] %s"):format(got, target, targetMet and "met" or "open")
        end
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = scenario.GameOnly,
        Line = ("progress/%s: %s recorded=[%s] %s"):format(scenario.Name, status, recorded, tail)
    }
end

function progress.Run(env)
    local results = {}
    local isRetail = env.IsRetail()
    local ready, reason = env.Setup()
    for _, scenario in ipairs(progress.Scenarios) do
        if env.InGame or not scenario.GameOnly then
            tinsert(results, RunScenario(env, scenario, isRetail, ready, reason))
        end
    end
    if ready then
        env.Teardown()
    end
    return results
end

-- [[ In-game environment: the addon's progress-bar tooltip and the Events tab's Summary ]] --

local gameEnv = {InGame = true}
progress.GameEnv = gameEnv

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    if not addon.Data.BuildVersions[fakePatch] then
        return false, "build version " .. fakePatch .. " is not registered on this client"
    end
    return true
end

local owner
function gameEnv.TooltipOwner()
    owner = owner or CreateFrame("Frame", nil, UIParent)
    owner:SetSize(1, 1)
    owner:SetPoint("CENTER")
    owner:Show()
    return owner
end

-- The bar, and the tooltip's lines after the title that hold text (the bar sits on a blank one)
function gameEnv.StatusBarTooltip()
    local sub = addon.ProgressBarLib.GameTooltipWithProgressBar
    local bar, tooltip = sub.ProgressBar, sub.Tooltip
    local lines = {}
    for i = 2, tooltip:NumLines() do
        local fontString = _G[tooltip:GetName() .. "TextLeft" .. i]
        local text = fontString and fontString:GetText()
        if text and text:match("%S") then
            local r, g, b = fontString:GetTextColor()
            tinsert(lines, {Text = text, R = r, G = g, B = b})
        end
    end
    return {Values = bar.Values, Colors = bar.Colors, Max = bar.Max, Text = bar.TextLeft:GetText(), Lines = lines}
end

-- The frame's OnEnter run as the mouse does, then its tooltip against the counts: "matches" when it has the bar's values
-- and a line per part that is not 0, "no tooltip" when none shows, else "differs"
local function HoverLabel(frame, completed, future, past)
    local tooltip = addon.ProgressBarLib.GameTooltipWithProgressBar
    tooltip:Hide()
    local onEnter = frame:GetScript("OnEnter")
    if onEnter then
        onEnter(frame)
    end
    if not tooltip.Tooltip:IsShown() then
        return "no tooltip"
    end
    local shown = gameEnv.StatusBarTooltip()
    local want, lines = {}, {}
    if future > 0 then
        tinsert(want, "orange " .. future)
    end
    if past > 0 then
        tinsert(want, "red " .. past)
    end
    for _, line in ipairs(shown.Lines) do
        tinsert(lines, LineLabel(line))
    end
    tooltip:Hide()
    local onLeave = frame:GetScript("OnLeave")
    if onLeave then
        onLeave(frame)
    end
    return (shown.Values[1] == completed and Count(shown.Values[2]) == future and Count(shown.Values[3]) == past
        and table.concat(lines, "/") == table.concat(want, "/")) and "matches" or "differs"
end

-- The window opened on the Events tab, the Summary updated, then the window as it was. With hover, the total bar's
-- tooltip, shown by its own OnEnter script as the mouse does, against the same sums: "matches" when it has the bar's
-- values and a line per part that is not 0, "no tooltip" when the bar shows none
function gameEnv.SummaryTotal(hover)
    if not AchievementFrame then
        AchievementFrame_LoadUI()
    end
    local tabs = addon.Gui.Tabs[addonName]
    if not (tabs and tabs.Events and tabs.Events:IsShown()) then
        return nil, "the Events tab is hidden (Options > Layout > Tabs)"
    end
    local wasShown = AchievementFrame:IsShown()
    local selectedButton = _G["AchievementFrameTab" .. tostring(PanelTemplates_GetSelectedTab(AchievementFrame))]
    local before
    for owner2, ownerTabs in next, addon.Gui.Tabs do
        for tabName, button in next, ownerTabs do
            if button == selectedButton then
                before = {owner2, tabName}
            end
        end
    end
    KrowiAF_ToggleAchievementFrame(addonName, "Events", nil, true)
    KrowiAF_SummaryFrame:Update()
    local completed, future, past = 0, 0, 0
    for _, category in next, addon.Gui.SelectedTab:GetCategories() do
        if not category.IsSummary and not category.HasFlexibleData and category.NumOfAch and category.NumOfAch > 0 then
            completed = completed + category.NumOfCompAch
            future = future + Count(category.NumOfFutureAch)
            past = past + category.NumOfNotObtAch
        end
    end
    local bar = KrowiAF_SummaryFrame.TotalStatusBar
    local values = bar.Values
    local label = (values[1] == completed and Count(values[2]) == future and Count(values[3]) == past and Count(values[4]) == 0) and "matches" or "differs"
    if hover then
        -- the total bar, then the first category bar through its button, as each shows its tooltip
        label = HoverLabel(bar, completed, future, past)
        local first = KrowiAF_SummaryFrame:GetStatusBar(1)
        local category = first and first:IsShown() and first.Button.Category
        if label == "matches" and category then
            label = HoverLabel(first.Button, category.NumOfCompAch, Count(category.NumOfFutureAch), category.NumOfNotObtAch)
        end
    end
    if not wasShown then
        AchievementFrame:Hide()
    elseif before then
        KrowiAF_ToggleAchievementFrame(before[1], before[2], nil, true)
    end
    return label
end

function gameEnv.Teardown()
    if owner then
        owner:Hide()
    end
end

addon.Tests.Suites.progress = function()
    return progress.Run(gameEnv), {}
end

addon.Tests.Ready.progress = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end