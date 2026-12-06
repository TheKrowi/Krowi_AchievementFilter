local _, addon = ...
addon.Tests.Navigation = {}
local navigation = addon.Tests.Navigation

-- Which navigation buttons the achievement window's header shows on each tab (issue #325). A scenario
-- selects tabs in order, the way the addon's own key bindings do (KrowiAF_ToggleAchievementFrame with
-- forceOpen), optionally toggles Track Achievement Browser History off and on again, and records which
-- navigation is visible: Back is Blizzard's HeaderDetails.Back (Retail 12.1 and later only), Arrows the
-- addon's browsing-history buttons (Gui/BrowsingHistory/BrowsingHistory.lua). Recorded is the behaviour of
-- the current code, verified in game; a scenario passes when the code still behaves that way. Target is
-- the desired behaviour; scenarios whose Recorded differs from Target are open defects, counted separately.
-- The same scenarios run in game (/kaftest navigation) against the real frames and headlessly
-- (.claude/tools/headless/run-tests.lua) against a model of Blizzard_AchievementUI's tab switching.
--
-- How the header works on Retail 12.1 (Blizzard_AchievementUI/Mainline, live): the HeaderDetails strip above
-- the list holds Back (UIPanelButtonTemplate, 100 x 22 at TOPLEFT 6, -10) and the Filters frame.
-- AchievementFrameBaseTab_OnClick shows the tab's page through AchievementFrame_ShowSubFrame, refreshes the
-- guild or personal look on tabs 1 and 2 (InitAchievementPage -> AchievementFrame_RefreshView), and ends with
-- AchievementFrame_RefreshBackButton(tabIndex ~= Statistics), so Back shows on every tab but Statistics. The
-- addon's post-hook on AchievementFrame_ShowSubFrame (Gui/Gui.lua) shows only the addon sub frames a tab
-- lists; its search box hides Back in OnShow. Classic has no HeaderDetails and no Back; the arrows sit in
-- AchievementFrame.Header next to the points.
-- The first in-game run (Retail 12.1.0, 2026-09-30, before the #325 fix) matched the model line for line: 7 PASS,
-- 1 SKIP (Blizzard's own Achievements tab hidden, its default), 0 addon errors.

-- Order of the keys is the order they are listed in the results
navigation.Keys = {"Back", "Arrows"}

-- Tab keys: the tab button the addon registered (KrowiAF_RegisterTabButton) under addon name and tab name
navigation.Tabs = {
    Addon = {"Krowi_AchievementFilter", "Achievements"},
    BlizzardAchievements = {"Blizzard_AchievementUI", "Achievements"},
    Guild = {"Blizzard_AchievementUI", "Guild"},
    Statistics = {"Blizzard_AchievementUI", "Statistics"}
}

-- Tabs: selected in that order, starting from a closed window. Toggle: the browsing history option is set
-- off and on again after the last tab, through the option's own setter. Recorded / Target: navigation
-- visible afterwards. RecordedClassic / TargetClassic: Classic values where they differ.
-- Target (decided 2026-09-30, docs/work/325-guild-tab-nav-buttons/spec.md): the arrows only on the addon's
-- tabs, Blizzard's tabs keep Blizzard's own Back; Classic unchanged.
navigation.Scenarios = {
    {Name = "addon-tab", Tabs = {"Addon"}, Recorded = {"Arrows"}, Target = {"Arrows"}},
    {Name = "guild-tab", Tabs = {"Guild"}, Recorded = {"Back"}, Target = {"Back"}, RecordedClassic = {"Arrows"}, TargetClassic = {"Arrows"}}, -- before the #325 fix (101.1) Back and the arrows were drawn on the same spot
    {Name = "statistics-tab", Tabs = {"Statistics"}, Recorded = {}, Target = {}, RecordedClassic = {"Arrows"}, TargetClassic = {"Arrows"}}, -- before 101.1 the arrows showed here too
    {Name = "blizzard-achievements-tab", Tabs = {"BlizzardAchievements"}, Recorded = {"Back"}, Target = {"Back"}, RecordedClassic = {"Arrows"}, TargetClassic = {"Arrows"}},
    {Name = "addon-then-guild", Tabs = {"Addon", "Guild"}, Recorded = {"Back"}, Target = {"Back"}, RecordedClassic = {"Arrows"}, TargetClassic = {"Arrows"}},
    {Name = "guild-then-addon", Tabs = {"Guild", "Addon"}, Recorded = {"Arrows"}, Target = {"Arrows"}},
    {Name = "guild-tab-option-toggled", Tabs = {"Guild"}, Toggle = true, Recorded = {"Back"}, Target = {"Back"}, RecordedClassic = {"Arrows"}, TargetClassic = {"Arrows"}}, -- the setter shows the buttons again; their hidden parent keeps them out of sight
    {Name = "addon-tab-option-toggled", Tabs = {"Addon"}, Toggle = true, Recorded = {"Arrows"}, Target = {"Arrows"}}
}

local function Keys(list)
    local set = {}
    for _, key in ipairs(list) do
        set[key] = true
    end
    local ordered = {}
    for _, key in ipairs(navigation.Keys) do
        if set[key] then
            tinsert(ordered, key)
        end
    end
    return table.concat(ordered, ",")
end

-- env: IsRetail(), Setup() -> ok[, reason], SelectTab(tabKey) -> ok[, reason], ToggleOption(), IsVisible(key),
-- Reset() (closes the window), Teardown()
-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario, isRetail, setupProblem)
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    local blocked = setupProblem
    local got
    if not blocked then
        env.Reset()
        for _, tabKey in ipairs(scenario.Tabs) do
            if not blocked then
                local selected, reason = env.SelectTab(tabKey)
                if not selected then
                    blocked = "cannot select " .. tabKey .. (reason and (": " .. reason) or "")
                end
            end
        end
        if not blocked then
            if scenario.Toggle then
                env.ToggleOption()
            end
            local visible = {}
            for _, key in ipairs(navigation.Keys) do
                if env.IsVisible(key) then
                    tinsert(visible, key)
                end
            end
            got = table.concat(visible, ",")
        end
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == Keys(recorded) and "PASS" or "FAIL"
        targetMet = got == Keys(target)
        tail = ("got=[%s] target=[%s] %s"):format(got, Keys(target), targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("navigation/%s: %s tabs=[%s] toggle=%s recorded=[%s] %s"):format(scenario.Name, status, table.concat(scenario.Tabs, ","), scenario.Toggle and "yes" or "no", Keys(recorded), tail)
    }
end

-- The back arrow's tooltip lists the browsing history (docs/work/2026-10-24-menu-unknown-achievement). A scenario pushes a
-- record for an achievement the game does not know onto the history, builds the tooltip and reads back its last line.
-- The line took the achievement's name from addon.GetAchievmentName, which is nil for such an id, so building the tooltip
-- raised "attempt to concatenate a nil value". Recorded / Target: "error" when building the tooltip raises,
-- "placeholder" when the line ends with the placeholder name addon.GetAchievementInfo gives the id, otherwise "name".
-- Before the 2026-10-25 fix it raised (verified in game on Retail 12.1.5 and Mists 5.5.4 on 2026-10-25, listing id 1); the
-- line now takes the name from addon.GetAchievementInfo
navigation.HistoryScenarios = {
    {Name = "history-tooltip-unknown-achievement", Recorded = "placeholder", Target = "placeholder"}
}

-- "raised at <file> line <n>: <message>": an observation in the "<file>:<n>: " form would read as a failing scenario to
-- the unit-tests lint rule, which parses run-tests.lua -check output
function navigation.DescribeError(problem)
    local file, line, message = tostring(problem):match("^(.-):(%d+): (.*)$")
    if not file then
        return "raised: " .. tostring(problem)
    end
    return ("raised at %s line %s: %s"):format(file, line, message)
end

-- env: HistoryTooltipLine() -> true, line, id when the tooltip was built; false, error when building it raised; nil, reason
-- when the scenario could not run
local function RunHistoryScenario(env, scenario, setupProblem)
    local blocked = setupProblem
    local got
    if not blocked then
        local built, line, id = env.HistoryTooltipLine()
        if built == nil then
            blocked = line
        elseif not built then
            got = "error"
        else
            local _, placeholder = addon.GetAchievementInfo(id)
            local isPlaceholder = not GetAchievementInfo(id) and type(line) == "string" and line:sub(-#placeholder) == placeholder
            got = isPlaceholder and "placeholder" or "name"
        end
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=%s target=%s %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("navigation/%s: %s recorded=%s %s"):format(scenario.Name, status, scenario.Recorded, tail)
    }
end

-- How often one click on a Blizzard tab runs the tab factory's AchievementFrame_UpdateTabs (docs/work/2026-11-13-tab-hooks-once).
-- A scenario selects its tabs from a closed window, then counts the runs while it selects Click. The factory hooks
-- Blizzard's AchievementFrame_UpdateTabs with a function that calls its own method of that name, so the count is the number
-- of those hooks installed. AchievementFrameBaseTab_OnClick calls AchievementFrame_UpdateTabs once
-- (Blizzard_AchievementUI.lua, Mainline :441, Cata :166), and Statistics exists on every client for every character. The
-- factory guarded the install with #ourTabs == 0 on a table keyed from 4, which stays 0 until a rehash, so with the
-- addon's five tabs the hooks went in four times (4 in game on Retail 12.1.5 and Mists 5.5.4 on 2026-11-13, as headlessly);
-- the guard is now a flag.
-- Measure "look" reads instead whether the window shows the guild or the personal look after the click
-- (addon.InGuildView, the header's title). The factory's hook on AchievementFrameBaseTab_OnClick refreshes the look on
-- Statistics; Mists has no AchievementFrame_RefreshView, and the hook's fallback there was AchievementFrame_ToggleView,
-- which flips it (Cata :126). Run four times it changed nothing, so with the hook once the fallback had to go, or every
-- Statistics click on Mists would flip the look (code review, 2026-11-13)
navigation.HookScenarios = {
    {Name = "tab-update-runs-once", Measure = "updates", Tabs = {"Addon"}, Click = "Statistics", Recorded = 1, Target = 1},
    {Name = "statistics-keeps-personal-look", Measure = "look", Tabs = {"Addon"}, Click = "Statistics", Recorded = "personal", Target = "personal"}
}

-- Where the arrows sit against the categories list at a Categories width offset (docs/work/2026-12-06-history-arrows-offset).
-- A scenario sets window.categoriesFrameWidthOffset through the settings store, with the addon's tab open (the change applies
-- live, through Options/Layout.lua's listener, as the slider and a profile switch do) or, with BeforeOpen, while the window
-- is closed (as after a /reload: the tab applies the width when it opens). It measures the gap from the list's right edge to
-- the back arrow's left edge, rounded to whole pixels, and puts the player's offset back. On Retail the arrows hung off
-- Blizzard's HeaderDetails strip, whose left edge follows Blizzard's own categories frame, not KAF's wider list, so the gap
-- was 53 - offset: 3 at the default 50, the arrows over the list at 157 (Krowi, in game on Retail, 2026-12-06). Target
-- (Krowi, 2026-12-06): 3 at every offset, the arrows moving with the list as the search box and filter button do. Classic
-- has no strip: its arrows sit in the header next to the points at any offset, and there a scenario reads "header" when
-- the forward arrow still hangs on the points' border
navigation.LayoutScenarios = {
    {Name = "arrows-beside-list-offset-50", Offset = 50, Recorded = 3, Target = 3},
    {Name = "arrows-beside-list-offset-157", Offset = 157, Recorded = 3, Target = 3},
    {Name = "arrows-beside-list-offset-250", Offset = 250, Recorded = 3, Target = 3},
    {Name = "arrows-beside-list-offset-minus-125", Offset = -125, Recorded = 3, Target = 3},
    {Name = "arrows-beside-list-offset-157-before-open", Offset = 157, BeforeOpen = true, Recorded = 3, Target = 3}
}

-- env: GetCategoriesWidthOffset(), SetCategoriesWidthOffset(value), ArrowGap() -> gap in pixels, or nil and a reason;
-- ArrowsInHeader() (Classic)
local function RunLayoutScenario(env, scenario, isRetail, setupProblem)
    local recorded = isRetail and scenario.Recorded or "header"
    local target = isRetail and scenario.Target or "header"
    local blocked = setupProblem
    local got
    if not blocked then
        local original = env.GetCategoriesWidthOffset()
        -- The player's offset is put back before an error is raised
        local ok, problem = pcall(function()
            env.Reset()
            if scenario.BeforeOpen then
                env.SetCategoriesWidthOffset(scenario.Offset)
            end
            local selected, reason = env.SelectTab("Addon")
            if not selected then
                blocked = "cannot select Addon" .. (reason and (": " .. reason) or "")
                return
            end
            if not scenario.BeforeOpen then
                env.SetCategoriesWidthOffset(scenario.Offset)
            end
            if not isRetail then
                got = env.ArrowsInHeader() and "header" or "elsewhere"
                return
            end
            local gap, noGap = env.ArrowGap()
            if gap then
                got = math.floor(gap + 0.5)
            else
                blocked = noGap
            end
        end)
        env.SetCategoriesWidthOffset(original)
        if not ok then
            error(problem, 0)
        end
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == recorded and "PASS" or "FAIL"
        targetMet = got == target
        tail = ("got=%s target=%s %s"):format(tostring(got), tostring(target), targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("navigation/%s: %s offset=%d%s recorded=%s %s"):format(scenario.Name, status, scenario.Offset, scenario.BeforeOpen and " before-open" or "", tostring(recorded), tail)
    }
end

-- The method is replaced on the factory, the addon's own table, and whatever was there (a skin's hook on it included) is
-- put back before the count is read or an error raised
local function CountTabUpdates(env, tabKey)
    local factory = addon.Gui.AchievementFrameTabButtonFactory
    local original = factory.AchievementFrame_UpdateTabs
    local runs = 0
    factory.AchievementFrame_UpdateTabs = function(...)
        runs = runs + 1
        return original(...)
    end
    local ok, selected, reason = pcall(env.SelectTab, tabKey)
    factory.AchievementFrame_UpdateTabs = original
    if not ok then
        error(selected, 0)
    end
    return selected, reason, runs
end

local function RunHookScenario(env, scenario, setupProblem)
    local blocked = setupProblem
    local got
    if not blocked then
        env.Reset()
        for _, tabKey in ipairs(scenario.Tabs) do
            if not blocked then
                local selected, reason = env.SelectTab(tabKey)
                if not selected then
                    blocked = "cannot select " .. tabKey .. (reason and (": " .. reason) or "")
                end
            end
        end
        if not blocked then
            local selected, reason, runs = CountTabUpdates(env, scenario.Click)
            if selected then
                if scenario.Measure == "look" then
                    got = addon.InGuildView() and "guild" or "personal"
                else
                    got = runs
                end
            else
                blocked = "cannot select " .. scenario.Click .. (reason and (": " .. reason) or "")
            end
        end
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=%s target=%s %s"):format(tostring(got), tostring(scenario.Target), targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("navigation/%s: %s tabs=[%s] click=%s recorded=%s %s"):format(scenario.Name, status, table.concat(scenario.Tabs, ","), scenario.Click, scenario.Recorded, tail)
    }
end

-- What the addon leaves of Blizzard's achievement window outside its own tabs (docs/work/2026-12-06-client-fixes, rows 46
-- and 47 of docs/codebase-analysis.md).
-- Measure "meta-row": Blizzard's ACHIEVEMENTBUTTON_METAROWHEIGHT after the window loaded, its value and whether it is
-- still Blizzard's ("secure") or was written by the addon ("tainted"). Blizzard sets 28 on Retail
-- (Mainline/Blizzard_AchievementUI.lua:1098) and 14 on Mists (Classic/Blizzard_AchievementUI_Shared.lua:348), where it
-- places metas at a literal 28 and counts two rows per pair (Cata/Blizzard_AchievementUI.lua:1370-1378), so the addon's
-- 28 doubled the height of Blizzard's objectives on Mists; on Retail it wrote 28 onto itself, which only tainted it.
-- Measure "other-frame": a tab switch of a frame that is not the achievement window, PanelTemplates_SetTab on a frame of
-- the suite's own without tab buttons; "showhide=<n>" counts the runs of addon.Gui:ShowHideTabs (Gui/BlizzardOverrides.lua
-- hooks PanelTemplates_SetTab on Mists), "updates=<n>" those of the tab factory's AchievementFrame_UpdateTabs (it hooks
-- PanelTemplates_SetTab on Titan Reforged only). Every tabbed window calls that function (36 files on the Mists branch).
-- Measure "titan": the factory's Titan hook with the window on one of the addon's tabs, after such a switch: "kept" when the
-- addon's selected tab stayed, "cleared" when the switch reset the window to Blizzard's size and cleared it. There is no
-- Titan client here: headlessly the hook is installed with the Wrath flag set for the scenario; the game SKIPs it off Titan.
-- Before the fix (headlessly on 2026-12-06): "28 tainted" on both clients, "showhide=1 updates=0" on Mists and "cleared";
-- the addon's meta rows now keep 28 in a file local of their own, and both hooks return unless the frame is AchievementFrame
navigation.WindowScenarios = {
    {Name = "meta-row-height", Measure = "meta-row", Recorded = "28 secure", Target = "28 secure", RecordedClassic = "14 secure", TargetClassic = "14 secure"},
    {Name = "other-frame-tab-switch", Measure = "other-frame", Recorded = "showhide=0 updates=0", Target = "showhide=0 updates=0"},
    {Name = "other-frame-tab-switch-titan", Measure = "titan", Recorded = "kept", Target = "kept"}
}

-- Both methods are replaced on the addon's own tables and put back before the counts are read or an error raised
local function CountOtherFrameTabSwitch(env)
    local gui = addon.Gui
    local factory = gui.AchievementFrameTabButtonFactory
    local showHide, update = gui.ShowHideTabs, factory.AchievementFrame_UpdateTabs
    local showHides, updates = 0, 0
    gui.ShowHideTabs = function(...)
        showHides = showHides + 1
        return showHide(...)
    end
    factory.AchievementFrame_UpdateTabs = function(...)
        updates = updates + 1
        return update(...)
    end
    local ok, problem = pcall(env.SetTabOnOtherFrame)
    gui.ShowHideTabs, factory.AchievementFrame_UpdateTabs = showHide, update
    if not ok then
        error(problem, 0)
    end
    return ("showhide=%d updates=%d"):format(showHides, updates)
end

-- env: MetaRowHeight() -> value, secure; SetTabOnOtherFrame(); TitanTabSwitch() -> "kept" or "cleared", or nil, reason
local function RunWindowScenario(env, scenario, isRetail, setupProblem)
    local recorded = (not isRetail and scenario.RecordedClassic) or scenario.Recorded
    local target = (not isRetail and scenario.TargetClassic) or scenario.Target
    local blocked = setupProblem
    local got
    if not blocked then
        if scenario.Measure == "meta-row" then
            local value, secure = env.MetaRowHeight()
            got = ("%s %s"):format(tostring(value), secure and "secure" or "tainted")
        elseif scenario.Measure == "other-frame" then
            got = CountOtherFrameTabSwitch(env)
        else
            local result, reason = env.TitanTabSwitch()
            if result then
                got = result
            else
                blocked = reason
            end
        end
    end

    local status, targetMet, tail
    if blocked then
        status, tail = "SKIP", blocked
    else
        status = got == recorded and "PASS" or "FAIL"
        targetMet = got == target
        tail = ("got=[%s] target=[%s] %s"):format(got, target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("navigation/%s: %s recorded=[%s] %s"):format(scenario.Name, status, recorded, tail)
    }
end

function navigation.Run(env)
    local results = {}
    local isRetail = env.IsRetail()
    local ready, reason = env.Setup()
    local setupProblem = not ready and (reason or "setup failed") or nil
    for _, scenario in ipairs(navigation.Scenarios) do
        tinsert(results, RunScenario(env, scenario, isRetail, setupProblem))
    end
    for _, scenario in ipairs(navigation.HistoryScenarios) do
        tinsert(results, RunHistoryScenario(env, scenario, setupProblem))
    end
    for _, scenario in ipairs(navigation.HookScenarios) do
        tinsert(results, RunHookScenario(env, scenario, setupProblem))
    end
    for _, scenario in ipairs(navigation.LayoutScenarios) do
        tinsert(results, RunLayoutScenario(env, scenario, isRetail, setupProblem))
    end
    for _, scenario in ipairs(navigation.WindowScenarios) do -- last: headlessly the Titan scenario leaves its hook behind
        tinsert(results, RunWindowScenario(env, scenario, isRetail, setupProblem))
    end
    if ready then
        env.Teardown()
    end
    return results
end

-- [[ In-game environment: the real frames, tabs and option setter ]] --

local gameEnv = {}
navigation.GameEnv = gameEnv
local observations = {}

local optionPath = "Layout.args.Header.args.BrowserHistory.args.Track" -- Options/Layout.lua, BrowserHistoryTrackSet

local function Arrows()
    return KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton
end

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

local snapshot
function gameEnv.Setup()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    if not AchievementFrame then
        AchievementFrame_LoadUI()
    end
    if not Arrows() then
        return false, "the browsing history buttons do not exist (Track Achievement Browser History was off at login)"
    end
    if not addon.Settings.Get("window.trackBrowsingHistory") then
        return false, "Track Achievement Browser History is off"
    end
    if not addon.InjectOptions:GetTable(optionPath) then
        return false, "layout option " .. optionPath .. " is not injected"
    end
    snapshot = {Shown = AchievementFrame:IsShown()}
    local selectedButton = _G["AchievementFrameTab" .. tostring(PanelTemplates_GetSelectedTab(AchievementFrame))]
    for addonName, tabs in next, addon.Gui.Tabs do
        for tabName, button in next, tabs do
            if button == selectedButton then
                snapshot.Tab = {addonName, tabName} -- restored through the same toggle the scenarios use
            end
        end
    end
    tinsert(observations, "window was " .. (snapshot.Shown and ("open on " .. (snapshot.Tab and table.concat(snapshot.Tab, " ") or "an unregistered tab")) or "closed"))
    return true
end

function gameEnv.Reset()
    if AchievementFrame:IsShown() then
        AchievementFrame:Hide()
    end
end

function gameEnv.SelectTab(tabKey)
    local addonName, tabName = unpack(navigation.Tabs[tabKey])
    local button = addon.Gui.Tabs[addonName] and addon.Gui.Tabs[addonName][tabName]
    if not button then
        return false, "no such tab on this client"
    end
    if not button:IsShown() then
        return false, "the tab is hidden (Options > Layout > Tabs)"
    end
    KrowiAF_ToggleAchievementFrame(addonName, tabName, nil, true)
    return true
end

function gameEnv.ToggleOption()
    local option = addon.InjectOptions:GetTable(optionPath)
    local ok, err = pcall(option.set, nil, false)
    option.set(nil, true) -- whatever happened, the player's option ends up on again
    if not ok then
        error(err)
    end
end

function gameEnv.IsVisible(key)
    if key == "Back" then
        local details = AchievementFrame.HeaderDetails
        return details ~= nil and details.Back ~= nil and details.Back:IsVisible()
    end
    local prevButton, nextButton = Arrows()
    return prevButton:IsVisible() or nextButton:IsVisible()
end

function gameEnv.GetCategoriesWidthOffset()
    return addon.Settings.Get("window.categoriesFrameWidthOffset")
end

function gameEnv.SetCategoriesWidthOffset(value)
    addon.Settings.Set("window.categoriesFrameWidthOffset", value) -- Options/Layout.lua's listener applies it to an open tab
end

-- The arrows' height against Blizzard's strip goes to the observations: the fix moves them sideways only
function gameEnv.ArrowGap()
    local prevButton = Arrows()
    local left, right = prevButton:GetLeft(), KrowiAF_CategoriesFrame:GetRight()
    if not left or not right then
        return nil, "the back arrow or the categories list has no place on screen"
    end
    local details = AchievementFrame.HeaderDetails
    local _, arrowY = prevButton:GetCenter()
    local _, stripY = details:GetCenter()
    tinsert(observations, ("offset %d: back arrow %.1f px above the strip's middle"):format(addon.Settings.Get("window.categoriesFrameWidthOffset"), arrowY - stripY))
    return left - right
end

function gameEnv.ArrowsInHeader()
    local _, nextButton = Arrows()
    local _, relativeTo = nextButton:GetPoint(1)
    return relativeTo ~= nil and relativeTo == AchievementFrame.Header.PointBorder
end

-- The first id from 1 up that neither the game nor the addon knows, in a record on the category of achievement 6, which
-- every client registers (any category would do, but not every one has a name on every client); the record and the
-- history's index are put back and the tooltip hidden before returning. The history lives for the session only
-- (BrowsingHistory.lua), so nothing is saved.
function gameEnv.HistoryTooltipLine()
    local id
    for candidate = 1, 100000 do
        if not addon.Data.Achievements[candidate] and not GetAchievementInfo(candidate) then
            id = candidate
            break
        end
    end
    local registered = addon.Data.Achievements[6]
    local category = registered and registered.Category
    if not id or not category then
        return nil, "no unknown achievement id, or achievement 6 has no category"
    end
    local categoryId = category.Id
    tinsert(observations, "history-tooltip-unknown-achievement lists " .. id .. ", which neither the game nor the addon knows")
    local history = addon.BrowsingHistory
    local records, index = history:GetAllRecords(), history:GetCurrentIndex()
    tinsert(records, {CategoryId = categoryId, AchievementId = id})
    history.Index = #records
    local prevButton = Arrows()
    local built, problem = pcall(KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButtonMixin.OnEnter, prevButton)
    local line = _G["Krowi_TooltipTextLeft" .. Krowi_Tooltip:NumLines()]
    line = line and line:GetText()
    Krowi_Tooltip:Hide()
    tremove(records)
    history.Index = index
    if not built then
        tinsert(observations, "history-tooltip-unknown-achievement " .. navigation.DescribeError(problem))
        return false, problem
    end
    return true, line, id
end

function gameEnv.MetaRowHeight()
    return ACHIEVEMENTBUTTON_METAROWHEIGHT, issecurevariable("ACHIEVEMENTBUTTON_METAROWHEIGHT")
end

-- A frame of the suite's own, made on the first run and reused: with no tab buttons Blizzard's PanelTemplates_UpdateTabs
-- walks none, so the call changes nothing of Blizzard's; only the hooks on it run, other addons' too, so it has a name for
-- a hook that reads one (taint review, 2026-12-06)
local otherFrame
function gameEnv.SetTabOnOtherFrame()
    if not otherFrame then
        otherFrame = CreateFrame("Frame", "KrowiAF_TestTabFrame")
        otherFrame.numTabs = 0
    end
    PanelTemplates_SetTab(otherFrame, 1)
end

function gameEnv.TitanTabSwitch()
    if not addon.Util.IsWrathClassic then
        return nil, "the factory hooks PanelTemplates_SetTab on Titan Reforged only; proven headlessly"
    end
    local selected = addon.Gui.SelectedTab
    if not selected or not AchievementFrame:IsShown() then
        return nil, "open the achievement window on one of the addon's tabs first"
    end
    gameEnv.SetTabOnOtherFrame()
    local kept = addon.Gui.SelectedTab == selected
    selected:Select() -- puts the window back on its tab, also after a switch that cleared it
    return kept and "kept" or "cleared"
end

function gameEnv.Teardown()
    if not snapshot.Shown then
        gameEnv.Reset()
    elseif snapshot.Tab then
        KrowiAF_ToggleAchievementFrame(snapshot.Tab[1], snapshot.Tab[2], nil, true) -- reopens the window when the last scenario left it closed
    end
    snapshot = nil
end

addon.Tests.Suites.navigation = function()
    wipe(observations)
    return navigation.Run(gameEnv), observations
end

addon.Tests.Ready.navigation = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end