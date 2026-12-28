local _, addon = ...
addon.Tests.Modern = {}
local modern = addon.Tests.Modern
local modernWindow = addon.ModernWindow -- nil on Classic, whose .toc line leaves its files out
local savedData = addon.SavedVariables.SavedData

-- The modern window (docs/work/2026-12-28-modern-window, Features/ModernWindow/): the real window opened and closed the
-- ways a player does, in game and headlessly (.claude/tools/headless/modern-model.lua, where every read of a global only
-- Blizzard_AchievementUI has raises, and every way to load it is counted). The feature is off by default: a run without
-- it is a SKIP per scenario; its state against its switch is the features suite's.

local positionKey = "ModernWindow"

-- Headless: only a model can say it (the screen's size, a drag, the moment before the first opening)
modern.Scenarios = {
    -- after the login, before anything opened it
    {Name = "not-made-at-login", Headless = true, Recorded = "no frame", Target = "no frame"},
    {Name = "icon-opens", Recorded = "opened", Target = "opened"},
    {Name = "icon-closes", Recorded = "closed", Target = "closed"},
    {Name = "x-closes", Recorded = "closed", Target = "closed"},
    {Name = "escape-closes", Recorded = "closed", Target = "closed"},
    -- opening it must never pull Blizzard's window in
    {Name = "blizzard-not-loaded", Recorded = "not loaded by it", Target = "not loaded by it"},
    -- without a remembered place: 8 beside today's window where that fits, else in the middle
    {Name = "first-place", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-moved", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    -- today's window exists but shows no tab of the addon's, so it is still as narrow as Blizzard makes it
    {Name = "first-place-narrow-today", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-small-screen", Headless = true, Recorded = "in the middle", Target = "in the middle"},
    -- closed somewhere else and opened again, and what a reload would read
    {Name = "place-kept", Recorded = "same place, saved", Target = "same place, saved"},
    {Name = "drag-saves", Headless = true, Recorded = "moved, saved", Target = "moved, saved"},
    -- Make windows movable off; headless, since the setting also rebuilds how today's window moves
    {Name = "not-movable", Headless = true, Recorded = "stays", Target = "stays"}
}

local steps = {}

local function Frame()
    return KrowiAF_ModernWindow
end

-- The entry behind Ctrl + Left click on the minimap icon, pressed as Icon.lua does
local function ClickIcon()
    for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
        if entry.Owner == "ModernWindow" then
            entry.Run()
            return
        end
    end
    error("no icon click", 0)
end

local function State()
    return Frame() and Frame():IsShown() and "opened" or "closed"
end

local function Place()
    return math.floor(Frame():GetLeft() + 0.5), math.floor(Frame():GetTop() - UIParent:GetHeight() + 0.5)
end

local function Saved()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    if position then
        return math.floor(position.X + 0.5), math.floor(position.Y + 0.5)
    end
end

steps["not-made-at-login"] = function(env)
    return env.MadeAtLogin and "a frame" or "no frame"
end

steps["icon-opens"] = function()
    ClickIcon()
    return State()
end

steps["icon-closes"] = function()
    modernWindow.Open()
    ClickIcon()
    return State()
end

steps["x-closes"] = function()
    modernWindow.Open()
    Frame().CloseButton:Click()
    return State()
end

steps["escape-closes"] = function(env)
    modernWindow.Open()
    env.PressEscape()
    return State()
end

steps["blizzard-not-loaded"] = function(env)
    modernWindow.Open()
    Frame():Hide()
    return env.HasLoadedBlizzards() and "loaded" or "not loaded by it"
end

-- The place it takes with today's window at x, on a screen this wide
local function FirstPlace(env, screenWidth, x)
    modernWindow.Open()
    local today = savedData.Get("RememberLastPosition") and savedData.Get("RememberLastPosition").AchievementWindow
    if x then
        savedData.SetPosition("AchievementWindow", {X = x, Y = -50})
    end
    local put = env.WithScreen(screenWidth, function()
        Frame():ResetPosition()
        local left = Frame():GetLeft()
        local todaysRight = (x or 96) + 768 + addon.Settings.Get("window.categoriesFrameWidthOffset") + addon.Settings.Get("window.achievementsFrameWidthOffset")
        if left == (screenWidth - Frame():GetWidth()) / 2 then
            return "in the middle"
        end
        return ("%s today's by %d"):format(left >= todaysRight and "right of" or "over", left - todaysRight)
    end)
    if x then
        savedData.SetPosition("AchievementWindow", today)
    end
    return put
end

steps["first-place"] = function(env)
    return FirstPlace(env, 2133) -- 16:9 at the smallest interface scale
end

steps["first-place-moved"] = function(env)
    return FirstPlace(env, 2133, 20)
end

steps["first-place-narrow-today"] = function(env)
    return env.WithTodaysFrame(20, 768, function()
        return FirstPlace(env, 2133, 20)
    end)
end

steps["first-place-small-screen"] = function(env)
    return FirstPlace(env, 1366)
end

steps["place-kept"] = function()
    modernWindow.Open()
    Frame():ClearAllPoints()
    Frame():SetPoint("TOPLEFT", 40, -60)
    Frame():Hide()
    local savedX, savedY = Saved()
    modernWindow.Open()
    local x, y = Place()
    addon.Gui:SetFrameToLastPosition(Frame(), positionKey) -- as after a reload
    local againX, againY = Place()
    return ("%s, %s"):format(x == 40 and y == -60 and againX == x and againY == y and "same place" or ("at %d %d"):format(x, y),
        savedX == 40 and savedY == -60 and "saved" or "not saved")
end

steps["drag-saves"] = function(env)
    modernWindow.Open()
    local x, y = Place()
    env.Drag(Frame(), 30, -20)
    local newX, newY = Place()
    local savedX, savedY = Saved()
    return ("%s, %s"):format(newX == x + 30 and newY == y - 20 and "moved" or "not moved", savedX == newX and savedY == newY and "saved" or "not saved")
end

steps["not-movable"] = function()
    local movable = addon.Settings.Get("window.movable")
    addon.Settings.Set("window.movable", false)
    local ok, got = pcall(function()
        Frame():Hide()
        modernWindow.Open()
        local x, y = Place()
        Frame():GetScript("OnDragStart")(Frame(), "LeftButton")
        Frame():GetScript("OnDragStop")(Frame())
        local newX, newY = Place()
        return not Frame():IsMovable() and x == newX and y == newY and "stays" or "moves"
    end)
    addon.Settings.Set("window.movable", movable)
    if not ok then
        error(got, 0)
    end
    return got
end

local function RunScenario(env, scenario)
    local ok, got, reason = true, nil, nil
    if not (modernWindow and addon.Features.IsStarted("ModernWindow")) then
        reason = "the modern window is off"
    elseif scenario.Headless and not env.Headless then
        reason = "headless only"
    else
        ok, got = pcall(steps[scenario.Name], env)
        if not ok then
            got = "error " .. tostring(got)
        end
    end
    local status = not got and "SKIP" or got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet
    if got then
        targetMet = got == scenario.Target
        reason = ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("modern/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, reason)
    }
end

-- env: PressEscape(), HasLoadedBlizzards(); headlessly also Headless, MadeAtLogin, WithScreen(width, func), Drag(frame, x, y),
-- WithTodaysFrame(left, width, func)
function modern.Run(env)
    local results = {}
    for _, scenario in ipairs(modern.Scenarios) do
        tinsert(results, RunScenario(env, scenario))
        if Frame() then
            Frame():Hide()
        end
    end
    return results
end

-- In game ------------------------------------------------------------------------------------------------------------

addon.Tests.Ready.modern = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Async.modern = true
addon.Tests.Suites.modern = function(done)
    local wasLoaded = C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI")
    local wasShown = Frame() and Frame():IsShown()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    local observations = {"Blizzard_AchievementUI was " .. (wasLoaded and "loaded" or "not loaded") .. " before the run"}
    local env = {
        PressEscape = addon.Tests.Escape.PressEscape,
        HasLoadedBlizzards = function() return not wasLoaded and C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") end
    }
    local results = modern.Run(env)
    if not Frame() then
        done(results, observations)
        return
    end
    modernWindow.Open()
    C_Timer.After(0.5, function()
        results[#results].Screenshot = {Time = date("%Y-%m-%d %H:%M:%S")}
        Screenshot()
        C_Timer.After(1, function()
            Frame():Hide()
            savedData.SetPosition(positionKey, position) -- nil: no place remembered, as before
            addon.Gui:SetFrameToLastPosition(Frame(), positionKey)
            if wasShown then
                modernWindow.Open()
            end
            done(results, observations)
        end)
    end)
end