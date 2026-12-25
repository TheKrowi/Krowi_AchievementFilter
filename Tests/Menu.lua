local _, addon = ...
addon.Tests.Menu = {}
local menu = addon.Tests.Menu

-- The right-click menu's "go to" entries and its title, for achievements the addon or the game does not know.
-- - Whether an entry for an achievement the addon does not register ("(Missing)") is greyed out
--   (docs/work/2026-10-11-latent-bugs, defect B). AchievementMenu:AddGoToAchievementLine labels such an entry "(Missing)"
--   and means to disable it, but until 2026-10-13 passed its disabled flag where the menu builder takes isEnabled. The
--   builder disables an entry only when that argument is false (Libs/Krowi_Menu/Krowi_MenuBuilder.lua:
--   CreateSubmenuButton, Retail and Classic), so true left it enabled.
-- - Whether an entry for an id the game does not know, and the menu of such an achievement, can be built at all
--   (docs/work/2026-10-24-menu-unknown-achievement). The entry's text and the title came from addon.GetAchievmentName,
--   which is nil for such an id, so the entry raised "attempt to concatenate a nil value" and the title was empty.
-- - What a right-click on an achievement the addon does not register opens (docs/work/2026-11-09-right-click-menu): the
--   chat-link tooltip and the objectives rows pass addon.Data.Achievements[id], which is nil for a guild achievement or a
--   statistic, and AchievementMenu:CreateMenu indexes it.
-- - Whether the row's menu button draws its pictures (docs/work/2026-11-09-right-click-menu, requirement 17): with
--   "Show Menu Button" on, Mists rows got the button, which opened the menu, but nothing was drawn.
-- - What a click on a set in the Transmog Sets submenu does (docs/work/2026-12-06-transmog-sets-taint). It opened
--   Blizzard's Collections journal from addon code, whose tab change sets a CVar, so every CVAR_UPDATE handler ran
--   tainted; the setting "Open Collections Journal" keeps that by default and, off, prints the set's link in chat for
--   the player's own click. KAF's BetterWardrobe plugin replaced WardrobeCollectionFrame.OpenTransmogLink, a field on a
--   Blizzard frame, to send the click to BetterWardrobe's window.
-- An entry scenario builds the entry the way the related-achievement sections do (chain, required for, other faction,
-- first category); a menu scenario builds the whole menu through AchievementMenu:CreateMenu; an open scenario opens it
-- the way the core's openers do, through Slots.AchievementMenu.Open, with the slot's opener swapped for one that builds
-- the real menu instead of showing it. In game (/kaftest menu) they go into a real root menu that is never shown, a
-- Blizzard menu description on Retail and a Krowi_Menu_2 menu item on Classic; headlessly
-- (.claude/tools/headless/run-tests.lua) into a model of the builder's rule.

-- Find: the id the scenario links to, found at run time (in game the first match from id 1 up, headlessly a fake id; it
--   is reported as an observation, so the lines of both runs stay comparable):
--   missing      the game knows it and the addon does not register it
--   unknown      neither the game nor the addon knows it
--   placeholder  the addon registers it and the game does not know it (DoesNotExist)
--   otherwise Id is an achievement every client registers
-- Menu: build the whole menu of that achievement and record its title, instead of one "go to" entry linking to it
-- Open: open the menu of that achievement as the openers do, and record whether a menu was built
-- Picture: load each picture of the row's menu button (RowButtonArt, Features/RightClickMenu/RowButton.lua) and record
--   whether all of them load; no achievement is involved
-- Wowhead: read the site path of that achievement's Wowhead link (WowheadPath below)
-- Report: build the Report Obtainability report of that achievement and check it (ReportCheck below)
-- Arrows: open the Report Obtainability window and click its dropdowns' arrows (gameEnv.Arrows below)
-- Click: build the Transmog Sets submenu of an achievement with a set the character can use and click its first entry:
--   link            with "Open Collections Journal" off
--   journal         with it at its default
--   betterwardrobe  with it at its default and BetterWardrobe loaded (headless only: in game it would open its window)
--   and record what the click did: "link" when it printed the set's transmogset link, "journal" when it asked Blizzard's
--   journal for the set, "betterwardrobe" when it asked BetterWardrobe's window, followed by " blizzard-frame-written"
--   when something assigned a field of WardrobeCollectionFrame; "nothing" when it did none of these
-- SetText: build the Transmog Sets submenu of a stand-in achievement with these sets, or, given
--   an achievement id, with its registered sets, and record what the entries of the usable ones show: "name", "name and description",
--   "name and empty brackets" or the text itself; "error" when building raises
-- Recorded / Target: "error" when building raises; otherwise an entry's "enabled" or "disabled", followed by
--   " placeholder" when the game does not know the id and the text starts with the placeholder name
--   addon.GetAchievementInfo gives it, and " missing" when the text ends with "(Missing)"; a menu's title "untitled",
--   "placeholder" or "name"; an open's "menu" or "no menu"; a picture's "picture" or "no picture"; a Wowhead link's path
-- RecordedClassic / TargetClassic: the values on the clients without Retail's interface, where they differ
-- The "(Missing)" entry stayed enabled before the 2026-10-13 fix (verified in game on Retail 12.1.0 and Classic 5.5.4 on
-- 2026-10-11, linking to 49); it now passes isEnabled = false
-- Before the 2026-10-25 fix both entries for an id the game does not know raised and the placeholder's menu had no title
-- (verified in game on Retail 12.1.5 and Mists 5.5.4 on 2026-10-25, linking to 1 and to 7295 on Mists); they now take
-- the name from addon.GetAchievementInfo
menu.Scenarios = {
    {Name = "missing-achievement-entry", Find = "missing",
        Recorded = "disabled missing", Target = "disabled missing"},
    {Name = "registered-achievement-entry", Id = 6, -- Level 10, DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua
        Recorded = "enabled", Target = "enabled"},
    {Name = "unknown-achievement-entry", Find = "unknown",
        Recorded = "disabled placeholder missing", Target = "disabled placeholder missing"},
    {Name = "placeholder-entry", Find = "placeholder",
        Recorded = "enabled placeholder", Target = "enabled placeholder"},
    {Name = "placeholder-menu", Find = "placeholder", Menu = true,
        Recorded = "placeholder", Target = "placeholder"},
    -- Before the fix the menu was built for nil and raised "attempt to index local 'achievement'" (verified in game on
    -- Retail 12.1.5 and Mists 5.5.4 on 2026-11-09, linking to 49; the backlog's code review had found it on
    -- 2026-10-25); Slots.AchievementMenu.Open now opens nothing for an achievement the addon does not register
    {Name = "missing-achievement-open", Find = "missing", Open = true,
        Recorded = "no menu", Target = "no menu"},
    -- and still opens the menu of one it registers
    {Name = "registered-achievement-open", Id = 6, Open = true,
        Recorded = "menu", Target = "menu"},
    -- Before the fix Mists rows drew no menu button: its art was the quest tracker button of Retail's interface, which
    -- Mists does not have ("no picture", SetTexture true and file id nil, verified in game on Mists 5.5.4 on 2026-11-09);
    -- the clients without Retail's interface now take their own quest tracker's button
    {Name = "row-button-picture", Picture = true,
        Recorded = "picture", Target = "picture"},
    -- The Wowhead entry's link (docs/work/2026-12-06-client-fixes, row 48 of docs/codebase-analysis.md): WowheadLink.lua
    -- gave Titan wotlk/ and a Cata client cata/, and Mists nothing, so Mists opened Retail's page; Wowhead serves Mists
    -- Classic at /mop-classic/ (fetched 2026-12-06). Before the fix "retail" on Mists (headlessly on 2026-12-06); Mists now
    -- gets mop-classic/
    {Name = "wowhead-link", Id = 6, Wowhead = true,
        Recorded = "retail", Target = "retail", RecordedClassic = "mop-classic", TargetClassic = "mop-classic"},
    -- Before the fix every click opened Blizzard's journal, also with no way to avoid it ("journal" for the link
    -- scenario), and the BetterWardrobe plugin reached BetterWardrobe's window by writing
    -- WardrobeCollectionFrame.OpenTransmogLink ("betterwardrobe blizzard-frame-written"); read from the source and the
    -- headless model on 2026-12-06, since in game a click that opens the journal is never made from test code. The
    -- setting now prints the link when off, and the plugin hands the click to BetterWardrobe's window without the write
    {Name = "transmog-set-click-link", Click = "link",
        Recorded = "link", Target = "link"},
    {Name = "transmog-set-click-journal", Click = "journal",
        Recorded = "journal", Target = "journal"},
    {Name = "transmog-set-click-betterwardrobe", Click = "betterwardrobe",
        Recorded = "betterwardrobe", Target = "betterwardrobe"},
    -- The texts of the Transmog Sets entries (docs/work/2026-12-25-transmog-set-no-description). The game gives the four
    -- sets of Never Bothered, Anyway (18557) no description: before the fix the menu raised "attempt to concatenate field
    -- 'description'" ("error", verified in game on Retail 12.1.7 on 2026-12-25), and an empty one gave empty brackets
    {Name = "transmog-set-description", SetText = 40469, -- I'm Bringing Nerub-ack
        Recorded = "name and description", Target = "name and description"},
    {Name = "transmog-set-no-description", SetText = {3055, 3056, 3057, 3058},
        Recorded = "name", Target = "name"},
    -- Ids no client has, which the headless model gives an empty description: a SKIP in game
    {Name = "transmog-set-empty-description", SetText = {1000001, 1000002},
        Recorded = "name", Target = "name"},
    -- Report Obtainability (docs/work/2026-12-12-obtainability-report): the report of an achievement with sample answers,
    -- a non-ASCII one among them, through the feature's own functions (Features/ObtainabilityReport/Report.lua), as the
    -- window builds it; see ReportCheck
    {Name = "obtainability-report", Id = 6, Report = true,
        Recorded = "github ok; curseforge ok", Target = "github ok; curseforge ok"},
    -- The report window's dropdown arrows, clicked as the player clicks them (see gameEnv.Arrows). Before the fix an arrow's
    -- click changed the choice but left both arrows as they were: on "No" the right arrow stayed greyed and the left one
    -- active (Krowi, in game on Retail 12.1.7 on 2026-12-12). Each set now signals the dropdown's update. GameOnly: the
    -- dropdowns are Blizzard's (DropdownWithSteppersMixin, Blizzard_Menu), which the headless model does not have
    {Name = "obtainability-report-arrows", Arrows = true, GameOnly = true,
        Recorded = "earned back|back forward|back forward|forward|back forward; destination forward|back",
        Target = "earned back|back forward|back forward|forward|back forward; destination forward|back"}
}

-- The name addon.GetAchievementInfo gives an id the game does not know, or nil when the game knows it
local function PlaceholderName(id)
    if GetAchievementInfo(id) then
        return
    end
    local _, name = addon.GetAchievementInfo(id)
    return name
end

local function StartsWithPlaceholder(id, text)
    local placeholder = PlaceholderName(id)
    return placeholder ~= nil and type(text) == "string" and text:sub(1, #placeholder) == placeholder
end

local function DescribeEntry(env, id, root)
    local enabled, text = env.ReadEntry(root)
    if enabled == nil then
        return nil, text
    end
    local got = enabled and "enabled" or "disabled"
    if StartsWithPlaceholder(id, text) then
        got = got .. " placeholder"
    end
    local missing = " (" .. addon.L["Missing"] .. ")"
    if type(text) == "string" and text:sub(-#missing) == missing then
        got = got .. " missing"
    end
    return got
end

local function DescribeTitle(id, text)
    if text == nil or text == "" then
        return "untitled"
    end
    return StartsWithPlaceholder(id, text) and "placeholder" or "name"
end

-- "raised at <file> line <n>: <message>": an observation in the "<file>:<n>: " form would read as a failing scenario to
-- the unit-tests lint rule, which parses run-tests.lua -check output
local function DescribeError(problem)
    local file, line, message = tostring(problem):match("^(.-):(%d+): (.*)$")
    if not file then
        return "raised: " .. tostring(problem)
    end
    return ("raised at %s line %s: %s"):format(file, line, message)
end

-- "picture" when every picture of the row's menu button loads, "no picture" otherwise; what the game said for each
-- picture is an observation
local function DescribePicture(env, scenario, observations)
    local art = addon.Gui.RightClickMenu.RowButtonArt
    local got = "picture"
    for _, part in ipairs({"Normal", "Pushed", "Highlight"}) do
        local loaded, note = env.HasPicture(art[part].File)
        tinsert(observations, ("%s %s %s: %s"):format(scenario.Name, part, art[part].File, note))
        if not loaded then
            got = "no picture"
        end
    end
    return got
end

-- The site path of the Wowhead entry's link, between wowhead.com/ and achievement=: "retail" when there is none, else
-- the expansion's ("mop-classic", "wotlk"); "no entry" when no section made a Wowhead entry. The menu's sections run
-- into a recorder that keeps only the entries' texts and functions, so no menu is built; the Wowhead entry's function then
-- runs with Krowi_PopupDialog_2's ShowExternalLink swapped for one that keeps the link, put back right after, so no
-- popup shows. The sections' own errors are left out: only the Wowhead entry is read
local function WowheadPath(id)
    local achievement = addon.Data.Achievements[id]
    local entries = {}
    local recorder = setmetatable({}, {__index = function() return function() return {} end end})
    function recorder.CreateButtonAndAdd(_, _, text, func)
        entries[text] = func
        return {}
    end
    for _, section in ipairs(addon.Gui.RightClickMenu.AchievementMenu.Sections) do
        local checked, add = pcall(section.CheckAdd, section, achievement)
        if checked and add then
            pcall(section.Add, section, {}, achievement, recorder)
        end
    end
    local open = entries[addon.L["Wowhead"]]
    if not open then
        return "no entry"
    end
    local popup = LibStub("Krowi_PopupDialog_2")
    local show, link = popup.ShowExternalLink, nil
    popup.ShowExternalLink = function(url)
        link = url
    end
    local ok, problem = pcall(open)
    popup.ShowExternalLink = show
    if not ok then
        error(problem, 0)
    end
    local path = type(link) == "string" and link:match("wowhead%.com/(.-)achievement=")
    if not path then
        return "no link"
    end
    return path == "" and "retail" or (path:gsub("/$", ""))
end

-- The report of an achievement (Report = true): "github ok" when the GitHub link names the issue form and carries every
-- fact and answer, percent-encoded (the non-ASCII answer as its UTF-8 bytes), "curseforge ok" when the CurseForge text
-- carries them as written; otherwise what is missing. Either one holding the character's name or realm fails it: nothing
-- personal goes out. "no report" when the feature's files did not load
local function ReportCheck(id)
    local reportWindow = addon.Gui.ObtainabilityReport
    local report = reportWindow and reportWindow.Report
    if not report then
        return "no report"
    end
    local how = "Geyser \195\182 & more" -- "Geyser ö & more"
    local answers = {StillEarnable = report.Answers.No, When = "10.2.0", How = how}
    local facts = report.Facts(addon.Data.Achievements[id])
    local link, text = report.GitHubLink(facts, answers), report.CurseForgeText(facts, answers)
    local personal = {UnitName("player"), GetRealmName()}
    -- The character's name and realm are looked for after the link's fixed start only: the repository's own address
    -- holds "Krowi", the maintainer's character (in game on Retail 12.1.7, 2026-12-14)
    local githubStart = report.GitHubIssue .. "?template=" .. report.IssueForm .. "&"
    local function Check(name, haystack, needles, fixedStart)
        local missing = {}
        for _, needle in ipairs(needles) do
            if not haystack:find(needle, 1, true) then
                tinsert(missing, needle)
            end
        end
        local added = fixedStart and haystack:sub(1, #fixedStart) == fixedStart and haystack:sub(#fixedStart + 1) or haystack
        for _, word in ipairs(personal) do
            if type(word) == "string" and word ~= "" and (added:find(word, 1, true) or added:find(report.Encode(word), 1, true)) then
                tinsert(missing, "no personal name")
            end
        end
        return #missing == 0 and name .. " ok" or name .. " missing " .. table.concat(missing, ", ")
    end
    local github = Check("github", link, {
        githubStart,
        "&achievement=" .. report.Encode(facts.Achievement),
        "&client=" .. report.Encode(facts.Client),
        "&addon-version=" .. report.Encode(facts.AddonVersion),
        "&addon-says=" .. report.Encode(facts.AddonSays),
        "&still-earnable=No",
        "&when=10.2.0",
        "&how=Geyser%20%C3%B6%20%26%20more"
    }, githubStart)
    local curseForge = Check("curseforge", text, {facts.Achievement, facts.Client, facts.AddonVersion, facts.AddonSays, "No", "10.2.0", how})
    return github .. "; " .. curseForge
end

-- What one Transmog Sets entry shows of its set
local function DescribeSetText(text, setInfo)
    if text == setInfo.name then
        return "name"
    end
    if setInfo.description and setInfo.description ~= "" and text == setInfo.name .. " (" .. setInfo.description .. ")" then
        return "name and description"
    end
    return text == setInfo.name .. " ()" and "name and empty brackets" or text
end

-- The entries of a SetText scenario, all of them: what they show, the different answers joined when they disagree
local function DescribeSetTexts(env, scenario, observations)
    local setIds, reason = env.SetIds(scenario)
    if not setIds then
        return nil, reason
    end
    local usable = addon.TransmogSets.GetUsableSets(setIds)
    if #usable == 0 then
        return nil, "this character can use none of the sets"
    end
    local texts = env.SetTexts(setIds)
    if #texts ~= #usable then
        return ("%d entries for %d usable sets"):format(#texts, #usable)
    end
    local seen, answers = {}, {}
    for i, setId in ipairs(usable) do
        local answer = DescribeSetText(texts[i], C_TransmogSets.GetSetInfo(setId))
        if not seen[answer] then
            seen[answer] = true
            tinsert(answers, answer)
        end
        tinsert(observations, ("%s set %d reads %s"):format(scenario.Name, setId, texts[i]))
    end
    return table.concat(answers, "; ")
end

-- env: Find(kind) -> id, note[, cleanup] or nil, reason; Build(id) -> root; BuildMenu(id) -> root;
-- Open(id) -> "menu" or "no menu"; ReadEntry(root) -> enabled, text or nil, reason; ReadTitle(root) -> text;
-- HasPicture(file) -> loaded, note; Click(kind) -> got, note or nil, reason;
-- SetIds(scenario) -> set ids or nil, reason; SetTexts(setIds) -> the texts of the Transmog Sets entries
-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
local function RunScenario(env, scenario, observations)
    local recorded, target = scenario.Recorded, scenario.Target
    if not addon.Util.IsModern then
        recorded, target = scenario.RecordedClassic or recorded, scenario.TargetClassic or target
    end
    local id, reason, cleanup = scenario.Id, nil, nil
    if scenario.Find then
        local note
        id, note, cleanup = env.Find(scenario.Find)
        if id then
            tinsert(observations, ("%s links to %s"):format(scenario.Name, note))
        else
            reason = note
        end
    end
    local got
    if scenario.SetText then
        local ok, result, why = pcall(DescribeSetTexts, env, scenario, observations)
        if ok then
            got, reason = result, why
        else
            got = "error"
            tinsert(observations, scenario.Name .. " " .. DescribeError(result))
        end
    elseif id then
        local built, root = pcall(scenario.Report and ReportCheck or scenario.Wowhead and WowheadPath or scenario.Open and env.Open or scenario.Menu and env.BuildMenu or env.Build, id)
        if cleanup then -- before anything else can raise, so a stand-in never stays registered
            cleanup()
        end
        if not built then
            got = "error"
            tinsert(observations, scenario.Name .. " " .. DescribeError(root))
        elseif scenario.Open or scenario.Wowhead or scenario.Report then
            got = root
        elseif scenario.Menu then
            got = DescribeTitle(id, env.ReadTitle(root))
        else
            got, reason = DescribeEntry(env, id, root)
        end
    elseif scenario.Picture then
        got = DescribePicture(env, scenario, observations)
    elseif scenario.Click or scenario.Arrows then
        local clicked, result, note
        if scenario.Arrows then
            clicked, result, note = pcall(env.Arrows)
        else
            clicked, result, note = pcall(env.Click, scenario.Click)
        end
        if not clicked then
            got = "error"
            tinsert(observations, scenario.Name .. " " .. DescribeError(result))
        else
            got, reason = result, note
            if got and note then
                tinsert(observations, ("%s %s"):format(scenario.Name, note))
            end
        end
    end

    local status, targetMet, tail
    if not got then
        status, tail = "SKIP", reason or "no entry was built"
    else
        status = got == recorded and "PASS" or "FAIL"
        targetMet = got == target
        tail = ("got=%s target=%s %s"):format(got, target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = scenario.GameOnly,
        Line = ("menu/%s: %s recorded=%s %s"):format(scenario.Name, status, recorded, tail)
    }
end

-- env.IsOff() -> reason while the right-click menu is switched off (Features.lua): every scenario is a SKIP then, and
-- the features suite checks the menu is absent
function menu.Run(env, observations)
    local results = {}
    local off = env.IsOff and env.IsOff()
    for _, scenario in ipairs(menu.Scenarios) do
        -- A step only the game runs (Tests/Tests.lua, GameOnly) is left out of the headless run
        local runs = env.InGame or not scenario.GameOnly
        if runs and off then
            tinsert(results, {Name = scenario.Name, Status = "SKIP", GameOnly = scenario.GameOnly,
                Line = ("menu/%s: SKIP recorded=%s %s"):format(scenario.Name, scenario.Recorded, off)})
        elseif runs then
            tinsert(results, RunScenario(env, scenario, observations))
        end
    end
    return results
end

-- [[ Environment: the real menu builder and data; the headless runner provides a model of the same calls ]] --

local gameEnv = {InGame = true}
menu.GameEnv = gameEnv

local highestIdToScan = 100000 -- past the highest achievement id of either client; the first hit is a low id

local function FirstId(matches)
    for id = 1, highestIdToScan do
        if matches(id) then
            return id
        end
    end
end

local function IsMissing(id)
    return not addon.Data.Achievements[id] and GetAchievementInfo(id) ~= nil
end

local function IsUnknown(id)
    return not addon.Data.Achievements[id] and not GetAchievementInfo(id)
end

local finders = {}

function finders.missing()
    local id = FirstId(IsMissing)
    if not id then
        return nil, "every achievement id up to " .. highestIdToScan .. " is registered or unknown to the game"
    end
    return id, id .. ", which the game knows and the addon does not register"
end

function finders.unknown()
    local id = FirstId(IsUnknown)
    if not id then
        return nil, "every achievement id up to " .. highestIdToScan .. " is registered or known to the game"
    end
    return id, id .. ", which neither the game nor the addon knows"
end

-- The lowest registered placeholder, or a stand-in registered under an unknown id until the cleanup
function finders.placeholder()
    local lowest
    for id, achievement in next, addon.Data.Achievements do
        if achievement.DoesNotExist and not GetAchievementInfo(id) and (not lowest or id < lowest) then
            lowest = id
        end
    end
    if lowest then
        return lowest, lowest .. ", a placeholder the addon registers"
    end
    local id = FirstId(IsUnknown)
    if not id then
        return nil, "no placeholder is registered and no id up to " .. highestIdToScan .. " is free for a stand-in"
    end
    local standIn = addon.Objects.Achievement:New(id)
    standIn.DoesNotExist = true
    addon.Data.Achievements[id] = standIn
    return id, id .. ", a stand-in placeholder registered for the scenario only", function()
        addon.Data.Achievements[id] = nil
    end
end

function gameEnv.Find(kind)
    return finders[kind]()
end

function gameEnv.IsOff()
    if not addon.Features.IsStarted("RightClickMenu") then
        return "the right-click menu is off"
    end
end

local function NewRoot()
    if addon.Util.IsModern then
        return MenuUtil.CreateRootMenuDescription(MenuVariants.GetDefaultContextMenuMixin())
    end
    return LibStub("Krowi_Menu_2").MenuItem:New({Text = "root"})
end

function gameEnv.Build(id)
    local root = NewRoot()
    addon.Gui.RightClickMenu.AchievementMenu:AddGoToAchievementLine(root, id)
    return root
end

-- The first-category section follows the player's selected category, so the build runs with no tab selected, which keeps
-- that section out and the result the same on every run; every other section and the plugin entries run for real
local function BuildMenuOf(achievement)
    local root = NewRoot()
    local gui = addon.Gui
    local selectedTab = gui.SelectedTab
    gui.SelectedTab = nil
    local built, problem = pcall(gui.RightClickMenu.AchievementMenu.CreateMenu, gui.RightClickMenu.AchievementMenu, root, achievement)
    gui.SelectedTab = selectedTab
    if not built then
        error(problem, 0)
    end
    return root
end

function gameEnv.BuildMenu(id)
    return BuildMenuOf(addon.Data.Achievements[id])
end

-- Opens through the core's slot as the openers do; the slot's opener is swapped for the build above for the call, so no
-- menu shows, and put back after it, also when the build raises
function gameEnv.Open(id)
    local slot = addon.Slots.AchievementMenu
    local opener, opened = slot.Opener, false
    slot.Opener = function(_, achievement)
        opened = true
        BuildMenuOf(achievement)
    end
    local ok, problem = pcall(slot.Open, nil, addon.Data.Achievements[id])
    slot.Opener = opener
    if not ok then
        error(problem, 0)
    end
    return opened and "menu" or "no menu"
end

local function FirstElement(root)
    if addon.Util.IsModern then
        for _, description in root:EnumerateElementDescriptions() do
            return description, description:IsEnabled(), MenuUtil.GetElementText(description)
        end
        return
    end
    local entry = root.Children and root.Children[1]
    if entry then
        return entry, not entry.Disabled, entry.Text
    end
end

function gameEnv.ReadEntry(root)
    local entry, enabled, text = FirstElement(root)
    if not entry then
        return nil, "the root menu got no entry"
    end
    return enabled, text
end

function gameEnv.ReadTitle(root)
    local _, _, text = FirstElement(root)
    return text
end

-- A picture loads when the game sets it on a texture and gives it a file id; the texture sits on a hidden frame of the
-- suite's own, made on the first run and reused
local probe
function gameEnv.HasPicture(file)
    if not probe then
        local holder = CreateFrame("Frame")
        holder:Hide()
        probe = holder:CreateTexture()
    end
    local set = probe:SetTexture(file)
    local fileId = probe:GetTextureFileID()
    probe:SetTexture(nil)
    return set ~= false and fileId ~= nil and fileId ~= 0, ("SetTexture %s, file id %s"):format(tostring(set), tostring(fileId))
end

-- The lowest achievement id with a transmog set the character can use, or nil (Mists has no transmog set data)
local function FirstWithUsableSet()
    local lowest
    for id, achievement in next, addon.Data.Achievements do
        if achievement.TransmogSetIds and (not lowest or id < lowest) and #addon.TransmogSets.GetUsableSets(achievement.TransmogSetIds) > 0 then
            lowest = id
        end
    end
    return lowest and addon.Data.Achievements[lowest]
end

-- A builder that keeps the entries' clicks instead of making menus, so the section's own code runs and nothing shows
local recordingBuilder = {}
function recordingBuilder:CreateSubmenuButton(_, text)
    return {Text = text, Entries = {}}
end
function recordingBuilder:CreateButtonAndAdd(submenu, text, func)
    tinsert(submenu.Entries, {Text = text, Func = func})
end
function recordingBuilder:AddChildMenu(root, submenu)
    root.Submenu = submenu
end

-- The sets of a SetText scenario: its own list, or the registered sets of the achievement it names; that is
-- no Id of the scenario, since Ready waits for every Id and Mists never registers a Retail achievement
function gameEnv.SetIds(scenario)
    if not addon.Util.IsMainline then
        return nil, "only Retail has transmog set data"
    end
    if not addon.Features.IsStarted("TransmogSets") then
        return nil, "Transmog Sets is off"
    end
    if type(scenario.SetText) == "table" then
        return scenario.SetText
    end
    local achievement = addon.Data.Achievements[scenario.SetText]
    if not achievement or not achievement.TransmogSetIds then
        return nil, "achievement " .. scenario.SetText .. " has no transmog set data"
    end
    return achievement.TransmogSetIds
end

-- The Transmog Sets submenu of a stand-in achievement with these sets, built by the section and never shown
function gameEnv.SetTexts(setIds)
    local root = {}
    addon.TransmogSets.MenuEntry:Add(root, {TransmogSetIds = setIds}, recordingBuilder)
    local texts = {}
    for _, entry in ipairs(root.Submenu.Entries) do
        tinsert(texts, entry.Text)
    end
    return texts
end

local openJournalKey = "rightClickMenu.transmogSets.openJournal"

-- The click goes through the section's OpenJournal and Print, swapped for recorders for the call and put back after it,
-- also when it raises, so no test code opens Blizzard's journal or BetterWardrobe's window or writes to the chat; the
-- setting is put back the same way
function gameEnv.Click(kind)
    if kind == "betterwardrobe" then
        return nil, "the click would open BetterWardrobe's window; the headless model checks it"
    end
    if not addon.Features.IsStarted("TransmogSets") then
        return nil, "Transmog Sets is off"
    end
    local section = addon.TransmogSets.MenuEntry
    if not (section and section.OpenJournal and section.Print and addon.Settings.Declaration(openJournalKey)) then
        return nil, "the click would open Blizzard's journal from test code"
    end
    local achievement = FirstWithUsableSet()
    if not achievement then
        return nil, "no achievement carries a transmog set this character can use"
    end
    local root = {}
    section:Add(root, achievement, recordingBuilder)
    local entry = root.Submenu and root.Submenu.Entries[1]
    if not entry then
        return nil, "the Transmog Sets submenu got no entry"
    end
    local got
    local openJournal, print, saved = section.OpenJournal, section.Print, addon.Settings.Get(openJournalKey)
    section.OpenJournal = function() got = "journal" end
    section.Print = function(text)
        got = type(text) == "string" and text:find("|Htransmogset:%d+|h") and "link" or "print"
    end
    if kind == "link" then
        addon.Settings.Set(openJournalKey, false)
    else
        addon.Settings.Reset(openJournalKey) -- its default
    end
    local ok, problem = pcall(entry.Func)
    section.OpenJournal, section.Print = openJournal, print
    addon.Settings.Set(openJournalKey, saved)
    if not ok then
        error(problem, 0)
    end
    return got or "nothing", ("clicked %s of achievement %d"):format(entry.Text, achievement.Id)
end

-- The report window's dropdown arrows (Features/ObtainabilityReport/Window.lua): opened for Level 10 (6), each arrow
-- clicked through Click(), as the player's click runs it, and after each click which arrows are active: "back" for the
-- left one, "forward" for the right one, "none". The answer starts on Not sure, the last choice: left three times to Yes,
-- right once. The destination is set to GitHub, the first, then right once; the window is put back on the destination it
-- had and closed
local function Arrows(select)
    local active = {}
    if select.DecrementButton:IsEnabled() then
        tinsert(active, "back")
    end
    if select.IncrementButton:IsEnabled() then
        tinsert(active, "forward")
    end
    return #active > 0 and table.concat(active, " ") or "none"
end

function gameEnv.Arrows()
    local reportWindow = addon.Gui.ObtainabilityReport
    if not (addon.Features.IsStarted("ObtainabilityReport") and reportWindow and reportWindow.Open) then
        return nil, "Report Obtainability is off"
    end
    local frame = reportWindow:Open(addon.Data.Achievements[6])
    local earned, destination = frame.EarnedSelect, frame.DestinationSelect
    local wasCurseForge = destination.DecrementButton:IsEnabled()
    if wasCurseForge then
        destination.DecrementButton:Click()
    end
    local earnedSteps, destinationSteps = {Arrows(earned)}, {Arrows(destination)}
    for _ = 1, 3 do
        earned.DecrementButton:Click()
        tinsert(earnedSteps, Arrows(earned))
    end
    earned.IncrementButton:Click()
    tinsert(earnedSteps, Arrows(earned))
    destination.IncrementButton:Click()
    tinsert(destinationSteps, Arrows(destination))
    if not wasCurseForge then
        destination.DecrementButton:Click()
    end
    reportWindow:Close()
    return ("earned %s; destination %s"):format(table.concat(earnedSteps, "|"), table.concat(destinationSteps, "|")),
        "clicked the arrows of the report window of achievement 6"
end

addon.Tests.Ready.menu = function()
    if not addon.LoadState.IsCacheBuilt() then -- the cache build registers the achievements the game knows and marks the placeholders
        return false, "the data load has not finished"
    end
    for _, scenario in ipairs(menu.Scenarios) do
        if scenario.Id and not addon.Data.Achievements[scenario.Id] then
            return false, "the achievement data is not loaded yet"
        end
    end
    return true
end

addon.Tests.Suites.menu = function()
    local observations = {}
    local results = menu.Run(gameEnv, observations)
    return results, observations
end