local _, addon = ...
addon.Tests.Tooltip = {}
local tooltip = addon.Tests.Tooltip

-- Whether the achievement tooltip's transmog set progress section finishes (docs/work/2026-10-08-getiteminfo-removed),
-- and whether the Most progress section shows on an achievement with transmog set data (docs/work/2026-10-11-latent-bugs).
-- A scenario builds the tooltip of an achievement with transmog set data the way hovering it does
-- (addon.Gui.AchievementTooltip:ShowTooltip) and records "done" when the section replaced its "Collecting data" line
-- with the set progress lines, or "stuck" when "Collecting data" is still there. Recorded is the behaviour of the
-- current code; Target the desired behaviour. The same scenarios run in game (/kaftest tooltip) against the real tooltip
-- and data, and headlessly (.claude/tools/headless/run-tests.lua) against a model of the transmog and item APIs.
--
-- What 12.1.5 changes: Blizzard deleted Blizzard_DeprecatedItemScript, the file that defined the global GetItemInfo as
-- C_Item.GetItemInfo (and on 12.1.0 only when the loadDeprecationFallbacks CVar is on). The section read the item's equip
-- slot through that global inside a coroutine, so the call failed with "attempt to call a nil value", coroutine.resume
-- swallowed the error and the tooltip kept "Collecting data". The headless environment has no global GetItemInfo, like
-- 12.1.5. The in-game run simulates 12.1.5 by clearing the global for the scenario and restoring it afterwards: an addon
-- write to a global taints that key until the next /reload, which is harmless here because nothing secure reads the old
-- alias (Blizzard's code calls C_Item.GetItemInfo), but reload before relying on another addon that still calls it.
--
-- The section only finishes at once when the set items are in the item cache; otherwise it waits for
-- GET_ITEM_INFO_RECEIVED. The suite's Ready check requests the items and waits until the cache has them, so the line can
-- be read right after the tooltip is built. These run on Retail only: no Classic achievement has transmog set data, and
-- Blizzard's category tooltip stays Blizzard's there. On Classic two scenarios check exactly that, and only read
-- (tooltip.ClassicScenarios); they wait for the data load.

-- Kind: nil for the transmog set progress section above; "most-progress" for whether the Most progress section shows;
-- "category" and "category-leave" for Blizzard's category tooltip (below); "set-text" for what the transmog slot lines
-- call their sets
-- SetIds: the sets of a "set-text" scenario, given to a stand-in of the achievement; without them its registered sets
-- Id: the achievement whose tooltip is built (one with TransmogSetIds; the headless model uses a fake with this id)
-- Recorded / Target: "done" or "stuck"; for "most-progress", "shown" or "hidden"; for "category", the tooltip the button
-- owns, "GameTooltip", "progress bar" (the addon's own) or "none"; for "category-leave", "shown" or "hidden"; for "set-text",
-- "description", "name", "id" or "empty" when every slot line lists that of each usable set, else the first other line
-- Before the fix the section never finished on 12.1.5 ("stuck", verified in game on the 12.1.5 PTR on 2026-10-08); it now
-- reads the item through C_Item.GetItemInfo
--
-- most-progress-transmog-set (docs/work/2026-10-11-latent-bugs, C): MostProgress.lua hid its section on achievements with
-- transmog set data through achievement.TransmogSets, a field nothing has filled since transmog sets moved to
-- TransmogSetIds in 2024; that dead check is gone. The section stays hidden all the same (verified in game on Retail
-- 12.1.0 on 2026-10-13), with the achievement seen as neither completed nor account-wide. The criteria count, which the
-- run records as an observation, is the only gate left that hides it. The maintainer chose to keep today's behaviour
-- (2026-10-11); the scenario records it.
--
-- blizzard-category-tooltip (issue #300, docs/work/300-category-tooltip-taint): the tooltip of a category button on
-- Blizzard's Achievements and Guild tabs. Blizzard's list gives each such button AchievementFrameCategory_StatusBarTooltip
-- as its showTooltipFunc, which the button's OnEnter calls (Blizzard_AchievementUI.lua:594, 612-616). With this addon
-- loaded that runs tainted, and on GameTooltip it leaves GameTooltip.statusBarPool tainted. GameTooltip_OnHide reads that
-- pool before it clears a widget set, so every later map POI or vignette tooltip clears tainted and can error on a secret
-- value. The scenario gives a stand-in button the fields Blizzard's list sets, calls the global the way OnEnter does and
-- records which tooltip the button owns. The -leave scenario then fires the button's OnLeave as the game does, with
-- Blizzard's handler as the stand-in's script and whatever hooks the addon added, and records whether a tooltip the
-- button owns is still shown. In game the stand-in sits away from the cursor, and an observation reads a real category
-- button of Blizzard's list when one exists: whether its showTooltipFunc is the addon's, and whether its OnLeave runs
-- tainted (the taint review of the fix). Before the fix the button showed GameTooltip ("GameTooltip", verified in game
-- on Retail 12.1.5 on 2026-10-24), and that in-game run, which shows Blizzard's tooltip from addon code, left
-- GameTooltip.statusBarPool tainted until the next /reload. The addon now gives these buttons its own progress-bar
-- tooltip on Retail and hides it from their OnLeave (Gui/BlizzardOverrides.lua), so the run no longer touches
-- GameTooltip.
tooltip.Scenarios = {
    {Name = "transmog-set-progress", Id = 40469, -- I'm Bringing Nerub-ack, DataAddons/Retail/11_TheWarWithin/TransmogSetData.lua
        Recorded = "done", Target = "done"},
    {Name = "most-progress-transmog-set", Kind = "most-progress", Id = 40469,
        Recorded = "hidden", Target = "hidden"},
    -- What a slot line calls its sets (docs/work/2026-12-25-transmog-set-no-description). The game gives the four sets of
    -- Never Bothered, Anyway (18557) no description: before the fix each line showed the set's id ("id", verified in game on
    -- Retail 12.1.7 on 2026-12-25), and an empty one showed nothing
    {Name = "transmog-set-description", Kind = "set-text", Id = 40469,
        Recorded = "description", Target = "description"},
    {Name = "transmog-set-no-description", Kind = "set-text", Id = 18557, SetIds = {3055, 3056, 3057, 3058},
        Recorded = "name", Target = "name"},
    -- Ids no client has, which the headless model gives an empty description: a SKIP in game
    {Name = "transmog-set-empty-description", Kind = "set-text", Id = 18557, SetIds = {1000001, 1000002},
        Recorded = "name", Target = "name"},
    {Name = "blizzard-category-tooltip", Kind = "category",
        Recorded = "progress bar", Target = "progress bar"},
    {Name = "blizzard-category-tooltip-leave", Kind = "category-leave",
        Recorded = "hidden", Target = "hidden"}
}

-- Classic, read only. Kind "transmog-count": how many achievements carry transmog set data; "category-global":
-- Blizzard's category tooltip function as the addon left it, "not replaced" (secure) or "replaced by <addon>"; it SKIPs
-- while the function does not exist
tooltip.ClassicScenarios = {
    {Name = "classic-no-transmog-sets", Kind = "transmog-count", Recorded = "0", Target = "0"},
    {Name = "classic-category-tooltip", Kind = "category-global", Recorded = "not replaced", Target = "not replaced"}
}

local function IsCategoryKind(scenario)
    return scenario.Kind == "category" or scenario.Kind == "category-leave"
end

-- The shown tooltip the category button owns
local function CategoryOwner(button)
    if GameTooltip:IsShown() and GameTooltip:IsOwned(button) then
        return "GameTooltip"
    end
    local progressTooltip = addon.ProgressBarLib.GameTooltipWithProgressBar.Tooltip
    if progressTooltip:IsShown() and progressTooltip:IsOwned(button) then
        return "progress bar"
    end
    return "none"
end

-- The stand-in's OnLeave script: Blizzard's leave handler of a category button (Blizzard_AchievementUI.lua:618-621),
-- which hides GameTooltip, run only while GameTooltip is the button's so a run of the fixed code never touches it. The
-- environments set it once, when they create the stand-in: SetScript would drop the hook the addon adds.
function tooltip.CategoryStandInOnLeave(button)
    if GameTooltip:IsOwned(button) then
        AchievementCategoryTemplateButtonMixin.OnLeave(button)
    end
end

local function InspectCategory(button, scenario)
    AchievementFrameCategory_StatusBarTooltip(button) -- what the button's OnEnter does through its showTooltipFunc
    if scenario.Kind == "category" then
        return CategoryOwner(button)
    end
    ExecuteFrameScript(button, "OnLeave") -- the mouse leaving: the button's script and the hooks on it
    return CategoryOwner(button) == "none" and "hidden" or "shown"
end

local function HideCategoryTooltips(button)
    local progressTooltip = addon.ProgressBarLib.GameTooltipWithProgressBar.Tooltip
    if progressTooltip:IsOwned(button) then
        progressTooltip:Hide()
    end
    if GameTooltip:IsOwned(button) then
        GameTooltip:Hide()
    end
end

-- env: IsRetail(), Setup(scenario, observations) -> ok[, reason], Show(scenario) -> ok[, reason], Lines() -> list of the
-- tooltip's left texts, CollectingText(), ProgressText(), MostProgressText(), CategoryButton() -> the stand-in category
-- button, SetIds(scenario) -> the set ids of a transmog scenario, Teardown(); optionally ObserveCategoryTooltip(observations); on Classic only TransmogSetCount() and
-- CategoryTooltipGlobal()
-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line
-- What the slot lines call the usable sets: a line is an icon, the slot and a colon, then one text per set
local function InspectSetText(env, scenario, lines, observations)
    local wanted = {description = {}, name = {}, id = {}, empty = {}}
    for _, setId in ipairs(addon.TransmogSets.GetUsableSets(env.SetIds(scenario))) do
        local setInfo = C_TransmogSets.GetSetInfo(setId)
        tinsert(wanted.description, setInfo.description or "")
        tinsert(wanted.name, setInfo.name)
        tinsert(wanted.id, tostring(setId))
        tinsert(wanted.empty, "")
    end
    local got
    for _, text in ipairs(lines) do
        if text == env.CollectingText() then
            return "stuck"
        end
        if text:find("^|T13681[45]:0|t") then
            local sets = text:match("^.*|t(.*)$"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            local answer = sets
            for _, kind in ipairs({"empty", "description", "name", "id"}) do -- "empty" first: an empty description is both
                if sets == table.concat(wanted[kind], ", ") then
                    answer = kind
                    break
                end
            end
            if not got then
                tinsert(observations, ("%s first slot line lists %s"):format(scenario.Name, sets))
            end
            if got and got ~= answer then
                return answer
            end
            got = answer
        end
    end
    return got or "no slot line"
end

local function Inspect(env, scenario, observations)
    local lines = env.Lines()
    if scenario.Kind == "set-text" then
        return InspectSetText(env, scenario, lines, observations)
    end
    if scenario.Kind == "most-progress" then
        for _, text in ipairs(lines) do
            if text == env.MostProgressText() then
                return "shown"
            end
        end
        return "hidden"
    end
    local progressAt
    for i, text in ipairs(lines) do
        if text == env.CollectingText() then
            return "stuck"
        end
        if text == env.ProgressText() then
            progressAt = i
        end
    end
    if progressAt and #lines > progressAt then
        return "done"
    end
    return "empty" -- no section output at all: the section did not run
end

local function RunScenario(env, scenario, observations)
    local ready, reason = env.Setup(scenario, observations)
    local got
    if ready then
        local ok, err = pcall(function()
            if IsCategoryKind(scenario) then
                got = InspectCategory(env.CategoryButton(), scenario)
                return
            end
            local shown, why = env.Show(scenario)
            if shown then
                got = Inspect(env, scenario, observations)
            else
                reason = why or "cannot show the tooltip"
            end
        end)
        if IsCategoryKind(scenario) then
            HideCategoryTooltips(env.CategoryButton())
        end
        env.Teardown() -- after an error too: it puts the global and the tooltip back
        if not ok then
            error(err, 0)
        end
    end

    local status, targetMet, tail
    if not got then
        status, tail = "SKIP", reason or "setup failed"
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=%s target=%s %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("tooltip/%s: %s%s recorded=%s %s"):format(scenario.Name, status, scenario.Id and (" id=" .. scenario.Id) or "", scenario.Recorded, tail)
    }
end

-- A Classic scenario: env.TransmogSetCount() or env.CategoryTooltipGlobal(), read only
local classicReads = {
    ["transmog-count"] = function(env)
        return tostring(env.TransmogSetCount())
    end,
    ["category-global"] = function(env)
        return env.CategoryTooltipGlobal() -- nil and the reason while the function does not exist
    end
}

local function RunClassicScenario(env, scenario)
    local got, reason = classicReads[scenario.Kind](env)
    local status, targetMet, tail
    if got == nil then
        status, tail = "SKIP", reason
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=%s target=%s %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        Line = ("tooltip/%s: %s recorded=%s %s"):format(scenario.Name, status, scenario.Recorded, tail)
    }
end

-- [[ Whether an achievement counts as earned (docs/work/2026-12-27-progress-one-writer), on every client ]] --

-- earned-rule-*: what a row shows for each pair of the game's answers (completed on the account, earned by this character)
-- under each Earned By choice: "full" (its colors), "half" (colored in part) or "none" (gray).
-- earned-state-*: the parts of an achievement's tooltip that depend on it, asked before a row has shown the achievement,
-- and again after one has when that says otherwise: "names" (who earned it) or the account-wide line, Most progress and
-- the criteria. Criteria of an earned achievement are off for the scenario. Before 2026-12-27 a row wrote what the tooltip
-- said, so an achievement no row had shown always read "names, most progress, criteria".
-- Both run on a stand-in with the id of an achievement that has criteria; the game's answer for it is the scenario's.
local answers = {
    {Name = "mine", Completed = true, ByMe = true},
    {Name = "another", Completed = true, ByMe = false},
    {Name = "nobody", Completed = false, ByMe = false},
    {Name = "mine-not-completed", Completed = false, ByMe = true, RuleOnly = true}, -- the game is not known to say so
}
local rowShows = {
    CharacterOnly = {["mine"] = "full", ["another"] = "none", ["nobody"] = "none", ["mine-not-completed"] = "full"},
    CharacterAccount = {["mine"] = "full", ["another"] = "half", ["nobody"] = "none", ["mine-not-completed"] = "full"},
    Account = {["mine"] = "full", ["another"] = "full", ["nobody"] = "none", ["mine-not-completed"] = "full"},
}
tooltip.EarnedScenarios = {}
for _, earnedBy in ipairs({"CharacterOnly", "CharacterAccount", "Account"}) do
    for _, answer in ipairs(answers) do
        local shows = rowShows[earnedBy][answer.Name]
        tinsert(tooltip.EarnedScenarios, {Name = ("earned-rule-%s-%s"):format(earnedBy:lower(), answer.Name), Kind = "rule",
            EarnedBy = earnedBy, Answer = answer, Target = shows})
        for _, isAccountWide in ipairs(answer.RuleOnly and {} or {false, true}) do
            local parts
            if isAccountWide then
                parts = shows == "none" and "account-wide, criteria" or "account-wide earned"
            else
                parts = shows == "none" and "names, most progress, criteria" or "names"
            end
            tinsert(tooltip.EarnedScenarios, {Name = ("earned-state-%s-%s%s"):format(earnedBy:lower(), answer.Name, isAccountWide and "-accountwide" or ""),
                Kind = "state", EarnedBy = earnedBy, Answer = answer, AccountWide = isAccountWide, Target = parts})
        end
    end
end

local function RowLook(row)
    if not row.Completed then
        return "none"
    end
    return row.saturatedStyle and "full" or "half"
end

-- Whether a line lists the characters that have, or have not, earned it
local function IsNamesLine(text)
    for _, line in next, {ACHIEVEMENT_EARNED_BY, addon.L["Not earned by:"]} do
        local prefix = line:match("^(.-)%%s") or line
        if text:sub(1, #prefix) == prefix then
            return true
        end
    end
    return false
end

-- env.Lines after the tooltip of the stand-in was shown
local function EarnedParts(env, achievement)
    env.ShowAchievement(achievement)
    local parts, has = {}, {}
    for _, text in ipairs(env.Lines()) do
        has[text] = true
        has.Names = has.Names or IsNamesLine(text)
    end
    tinsert(parts, has[ACCOUNT_WIDE_ACHIEVEMENT_COMPLETED] and "account-wide earned" or has[ACCOUNT_WIDE_ACHIEVEMENT] and "account-wide" or has.Names and "names" or "nobody")
    if has[env.MostProgressText()] then
        tinsert(parts, "most progress")
    end
    if has[env.ProgressText()] then
        tinsert(parts, "criteria")
    end
    return table.concat(parts, ", ")
end

local earnedSettings = {
    ["tooltips.objectivesProgress.show"] = true,
    ["tooltips.objectivesProgress.showWhenAchievementCompleted"] = false,
    ["tooltips.mostProgress.characters"] = 1,
    ["tooltips.earnedBy.notCharacters"] = 1,
}

local function EarnedGot(env, scenario, id)
    local achievement = addon.Objects.Achievement:New(id)
    local flags = scenario.AccountWide and ACHIEVEMENT_FLAGS_ACCOUNT or 0
    local answer = scenario.Answer
    local function Info()
        return id, "Kaftest", 10, answer.Completed, 1, 1, 26, "", flags, 134400, "", false, answer.ByMe, "", false, true
    end
    local getInfo = addon.GetAchievementInfo -- the addon's own function, which rows and tooltips read the game through
    addon.GetAchievementInfo = function(askedId)
        if askedId == id then
            return Info()
        end
        return getInfo(askedId)
    end
    local ok, got = pcall(function()
        local undrawn = scenario.Kind == "state" and EarnedParts(env, achievement)
        local row = env.Row()
        row:SetAchievementData(achievement, id, "Kaftest", 10, answer.Completed, 1, 1, 26, "", flags, 134400, "", answer.ByMe)
        if scenario.Kind == "rule" then
            return RowLook(row)
        end
        local drawn = EarnedParts(env, achievement)
        return drawn == undrawn and undrawn or ("%s; once drawn: %s"):format(undrawn, drawn)
    end)
    addon.GetAchievementInfo = getInfo
    if not ok then
        error(got, 0)
    end
    return got
end

-- env: Row() -> a row to draw the stand-in on, ShowAchievement(achievement), Lines(), MostProgressText(), ProgressText(), HideTooltip()
function tooltip.RunEarned(env)
    local results = {}
    local id
    for _, achievementId in ipairs(addon.Data.AchievementIds) do
        local achievement = addon.Data.Achievements[achievementId]
        if GetAchievementNumCriteria(achievementId) > 0 and not (achievement and achievement.GetCustomCriteria) then
            id = achievementId
            break
        end
    end
    local filterProfile, saved = addon.Settings.GetObject("filters"), {}
    local earnedBy = filterProfile.EarnedBy
    for key, value in next, earnedSettings do
        saved[key] = {Value = addon.Settings.Get(key)}
        addon.Settings.Set(key, value)
    end
    for _, scenario in ipairs(tooltip.EarnedScenarios) do
        filterProfile.EarnedBy = scenario.EarnedBy -- no signal: nothing is drawn or counted while it differs
        local ok, got = pcall(EarnedGot, env, scenario, id)
        filterProfile.EarnedBy = earnedBy
        local status = ok and got == scenario.Target and "PASS" or "FAIL"
        tinsert(results, {Name = scenario.Name, Status = status, TargetMet = status == "PASS",
            Line = ("tooltip/%s: %s got=[%s] target=[%s]"):format(scenario.Name, status, tostring(got), scenario.Target)})
    end
    for key, value in next, saved do
        addon.Settings.Set(key, value.Value)
    end
    env.HideTooltip()
    return results
end

function tooltip.Run(env, observations)
    local results = {}
    if env.ObserveCategoryTooltip then
        env.ObserveCategoryTooltip(observations)
    end
    if not env.IsRetail() then
        for _, scenario in ipairs(tooltip.ClassicScenarios) do
            tinsert(results, RunClassicScenario(env, scenario))
        end
        return results
    end
    for _, scenario in ipairs(tooltip.Scenarios) do
        tinsert(results, RunScenario(env, scenario, observations))
    end
    return results
end

-- [[ Environment: the real tooltip, data and item cache; the headless runner provides a model of the same calls ]] --

local gameEnv = {}
tooltip.GameEnv = gameEnv

function gameEnv.IsRetail()
    return addon.Util.IsMainline
end

function gameEnv.CollectingText()
    return addon.L["Collecting data"]
end

function gameEnv.ProgressText()
    return addon.L["Objectives progress"]
end

function gameEnv.MostProgressText()
    return addon.L["Most progress"]
end

-- The scenario's own sets, or the registered sets of its achievement; nil without either
function gameEnv.SetIds(scenario)
    local achievement = addon.Data.Achievements[scenario.Id]
    return scenario.SetIds or achievement and achievement.TransmogSetIds
end

-- The item ids of the scenario's usable transmog sets; nil and a reason when the scenario cannot run here
local function GetSetItems(scenario)
    if not addon.Features.IsStarted("TransmogSets") then
        return nil, "Transmog Sets is off"
    end
    local allSetIds = gameEnv.SetIds(scenario)
    if not addon.Data.Achievements[scenario.Id] or not allSetIds then
        return nil, "achievement " .. scenario.Id .. " has no transmog set data"
    end
    local setIds = addon.TransmogSets.GetUsableSets(allSetIds)
    if #setIds == 0 then
        return nil, "this character's class has no usable set for " .. scenario.Name
    end
    local items = {}
    for _, setId in ipairs(setIds) do
        for _, appearance in ipairs(C_TransmogSets.GetSetPrimaryAppearances(setId) or {}) do -- MayReturnNothing
            local sourceInfo = C_TransmogCollection.GetSourceInfo(appearance.appearanceID)
            if sourceInfo and sourceInfo.itemID then
                tinsert(items, sourceInfo.itemID)
            end
        end
    end
    return items
end

addon.Tests.Ready.tooltip = function()
    if not addon.Util.IsMainline then
        if not addon.LoadState.IsCacheBuilt() then -- the Classic scenarios count the loaded achievements
            return false, "the data load has not finished"
        end
        return true
    end
    if not addon.Data.Achievements[tooltip.Scenarios[1].Id] then
        return false, "the achievement data is not loaded yet"
    end
    for _, scenario in ipairs(tooltip.Scenarios) do
        local readsItems = not scenario.Kind or scenario.Kind == "set-text" -- only the transmog slot lines read the set items
        local items = readsItems and GetSetItems(scenario)
        for _, itemId in ipairs(items or {}) do
            if not select(9, C_Item.GetItemInfo(itemId)) then
                C_Item.RequestLoadItemDataByID(itemId)
                return false, "loading the set items of achievement " .. scenario.Id .. " into the item cache"
            end
        end
    end
    return true
end

local anchor, savedGetItemInfo, cleared, touchedGlobal
local function PlaceAnchor()
    anchor = anchor or CreateFrame("Frame", nil, UIParent)
    anchor:SetSize(100, 20)
    anchor:SetPoint("CENTER")
end

local function LoadAchievementUI()
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end
end

-- A stand-in for a category button of Blizzard's list, with the fields the list sets (Blizzard_AchievementUI.lua:581,
-- 591-593), in the screen corner furthest from the cursor so the mouse is not over it
local categoryButton
local function PlaceCategoryButton()
    if not categoryButton then
        categoryButton = CreateFrame("Button", nil, UIParent)
        categoryButton:SetScript("OnLeave", tooltip.CategoryStandInOnLeave)
    end
    categoryButton:SetSize(20, 20)
    categoryButton:ClearAllPoints()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    local vertical = y / scale > UIParent:GetHeight() / 2 and "BOTTOM" or "TOP"
    local horizontal = x / scale > UIParent:GetWidth() / 2 and "LEFT" or "RIGHT"
    categoryButton:SetPoint(vertical .. horizontal)
    categoryButton:Show()
    categoryButton.name = "Kaftest category"
    categoryButton.numAchievements, categoryButton.numCompleted, categoryButton.numCompletedText = 10, 4, "4/10"
end

function gameEnv.CategoryButton()
    return categoryButton
end

local function SecurityText(isSecure, taintedBy)
    return isSecure and "secure" or "tainted by " .. tostring(taintedBy)
end

-- The first category button of Blizzard's list with a progress tooltip, read only: a tooltip function and no Feat of
-- Strength text (Blizzard_AchievementUI.lua:582-597). Nil until the list was last filled on Blizzard's Achievements or
-- Guild tab (Retail's ScrollBox list; Classic's list is built differently).
local function RealCategoryButton()
    local scrollBox = AchievementFrameCategories and AchievementFrameCategories.ScrollBox
    if not scrollBox then
        return nil
    end
    local found
    scrollBox:ForEachFrame(function(frame)
        local button = frame.Button
        if not found and button and button.showTooltipFunc and not button.text then
            found = button
        end
    end)
    return found
end

-- Blizzard's category tooltip function as the addon left it: "absent" (Blizzard_AchievementUI not loaded), "Blizzard's"
-- while it is secure, or "replaced by <the addon that wrote it>"
local function CategoryTooltipGlobalState()
    if AchievementFrameCategory_StatusBarTooltip == nil then
        return "absent"
    end
    local isSecure, taintedBy = issecurevariable("AchievementFrameCategory_StatusBarTooltip")
    return isSecure and "Blizzard's" or "replaced by " .. tostring(taintedBy)
end

-- "not replaced" or "replaced by <addon>"; nil and the reason while the function does not exist
function gameEnv.CategoryTooltipGlobal()
    local state = CategoryTooltipGlobalState()
    if state == "absent" then
        return nil, "AchievementFrameCategory_StatusBarTooltip does not exist (Blizzard_AchievementUI not loaded)"
    end
    return state == "Blizzard's" and "not replaced" or state
end

-- How many achievements carry transmog set data (Features/TransmogSets/Api.lua)
function gameEnv.TransmogSetCount()
    local count = 0
    for _, achievement in next, addon.Data.Achievements do
        if achievement.TransmogSetIds then
            count = count + 1
        end
    end
    return count
end

function gameEnv.ObserveCategoryTooltip(observations)
    LoadAchievementUI()
    tinsert(observations, "global AchievementFrameCategory_StatusBarTooltip: " .. CategoryTooltipGlobalState())

    if not (AchievementFrameCategories and AchievementFrameCategories.ScrollBox) then
        tinsert(observations, "Blizzard's category list is not read on this client (no ScrollBox list)")
        return
    end
    local button = RealCategoryButton()
    if not button then
        tinsert(observations, "no category button of Blizzard's list to read: open the Guild tab (or Blizzard's Achievements tab) once before the run")
        return
    end
    local addonShow = addon.Gui.BlizzardCategoryTooltip and addon.Gui.BlizzardCategoryTooltip.Show
    tinsert(observations, ("a category button of Blizzard's list: showTooltipFunc %s (%s), OnLeave %s"):format(
        button.showTooltipFunc == addonShow and "is the addon's" or "is not the addon's",
        SecurityText(issecurevariable(button, "showTooltipFunc")),
        SecurityText(issecurevariable(button, "OnLeave"))))
end

function gameEnv.Setup(scenario, observations)
    if IsCategoryKind(scenario) then
        LoadAchievementUI()
        if not AchievementFrameCategory_StatusBarTooltip then
            return false, "Blizzard's category tooltip function does not exist on this client"
        end
        PlaceCategoryButton()
        return true
    end
    if not addon.Settings.Get("tooltips.objectivesProgress.show") then
        return false, "Objectives progress is off in the tooltip options"
    end
    if scenario.Kind == "most-progress" then -- leaves the global GetItemInfo alone: only the transmog scenario needs it gone
        if addon.Settings.Get("tooltips.mostProgress.characters") <= 0 then
            return false, "Most progress is set to 0 characters in the tooltip options"
        end
        if not addon.Data.Achievements[scenario.Id] then
            return false, "achievement " .. scenario.Id .. " is not registered"
        end
        tinsert(observations, ("achievement %d has %d criteria (GetAchievementNumCriteria)"):format(scenario.Id, GetAchievementNumCriteria(scenario.Id)))
        PlaceAnchor()
        return true
    end
    local items, reason = GetSetItems(scenario)
    if not items then
        return false, reason
    end
    PlaceAnchor()
    if scenario.Kind == "set-text" then -- the global GetItemInfo is the progress scenario's business
        return true
    end
    -- Last, so nothing that can error runs between clearing the global and RunScenario's pcall around Show and Teardown.
    -- Only a client that still has the global gets a write (12.1.0 with loadDeprecationFallbacks on); 12.1.5 gets none.
    savedGetItemInfo = _G["GetItemInfo"] -- by string: the removed-api lint rule bans reading the name, which is the point
    tinsert(observations, ("global GetItemInfo %s before the run (12.1.5 removes it; 12.1.0 has it with loadDeprecationFallbacks on)"):format(savedGetItemInfo and "present" or "absent"))
    if savedGetItemInfo ~= nil then
        _G["GetItemInfo"] = nil
        cleared, touchedGlobal = true, true
    end
    return true
end

local function NotEarned()
    return false, false
end

function gameEnv.Show(scenario)
    local achievement = addon.Data.Achievements[scenario.Id]
    if scenario.Kind == "most-progress" then
        -- Seen as neither completed nor account-wide, whatever this character has done, so only a transmog check could
        -- hide the section; fields and methods fall through to the real achievement
        achievement = setmetatable({GetEarnedState = NotEarned}, {__index = achievement})
    elseif scenario.Kind == "set-text" then -- the slot lines show whatever this character has done
        achievement = setmetatable({GetEarnedState = NotEarned, TransmogSetIds = gameEnv.SetIds(scenario)}, {__index = achievement})
    end
    addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement)
    return true
end

function gameEnv.ShowAchievement(achievement)
    PlaceAnchor()
    addon.Gui.AchievementTooltip:ShowTooltip(anchor, achievement)
end

function gameEnv.HideTooltip()
    Krowi_Tooltip:Hide()
end

-- A row of the suite's own, never shown
local ownRow
function gameEnv.Row()
    if not ownRow then
        LoadAchievementUI()
        ownRow = CreateFrame("EventButton", "KrowiAF_TestTooltipRow", UIParent, "KrowiAF_AchievementButton_Normal_Template") -- named: its template names its parts after it
        ownRow:Hide()
    end
    return ownRow
end

function gameEnv.Lines()
    local lines = {}
    for i = 1, Krowi_Tooltip:NumLines() do
        tinsert(lines, _G["Krowi_TooltipTextLeft" .. i]:GetText() or "")
    end
    return lines
end

function gameEnv.Teardown()
    if cleared then
        _G["GetItemInfo"] = savedGetItemInfo
        cleared = nil
    end
    savedGetItemInfo = nil
    Krowi_Tooltip:Hide()
    if categoryButton then
        categoryButton:Hide()
    end
end

addon.Tests.Suites.tooltip = function()
    local observations = {}
    touchedGlobal = nil
    local results = tooltip.Run(gameEnv, observations)
    for _, result in ipairs(tooltip.RunEarned(gameEnv)) do
        tinsert(results, result)
    end
    if touchedGlobal then
        tinsert(observations, "the run cleared and restored the global GetItemInfo, which stays tainted until the next /reload")
    end
    return results, observations
end