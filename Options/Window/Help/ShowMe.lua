local addonName, addon = ...
addon.Options.Window = addon.Options.Window or {}
local window = addon.Options.Window
local help = window.Help

-- Show me (docs/work/2026-10-25-options-revamp/plan-help.md): one scene per feature section, opened through the entry
-- points the key bindings, the minimap icon and the menus already use; none calls ShowUIPanel or draws on GameTooltip.
-- The window's pane checks CanShowMe (the data loaded, out of combat), hides the window, then calls ShowMe, and shows
-- the window again when ShowMe returns false: the scene had nothing to open. The scenes are shared with /kaftest pictures through
-- HelpScenes: a scene takes an optional ready(scene) callback that gets the frames it opened once they are drawn.

local L = addon.L
window.HelpScenes = {}
local scenes = window.HelpScenes

local tabPreference = {"Expansions", "Achievements", "Events", "PvP", "Specials"}

local function CanShow()
    return addon.LoadState.IsCacheBuilt() and not InCombatLockdown()
end

local function LoadAchievementUI()
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end
end

-- The preferred tab of this addon if the player shows it, else the first one shown
local function ShownTab(preferred)
    if addon.Settings.GetEntry("tabs.show", addonName, preferred) then
        return preferred
    end
    for _, name in ipairs(tabPreference) do
        if addon.Settings.GetEntry("tabs.show", addonName, name) then
            return name
        end
    end
end

local function OpenTab(preferred)
    local tab = ShownTab(preferred)
    if tab then
        KrowiAF_ToggleAchievementFrame(addonName, tab, nil, true)
    end
    return tab
end

local function Ready(ready, scene)
    if ready then
        ready(scene)
    end
end

-- The row of the achievement the window selected, once the list has drawn it; the selection can be another step of the
-- same chain (Collapse Chain), so the selected one is asked for
local function WhenRowShown(func, tries)
    local selected = KrowiAF_AchievementsFrame.SelectionBehavior:GetFirstSelectedElementData()
    local row = selected and KrowiAF_AchievementsFrame.ScrollBox:FindFrame(selected)
    if row then
        func(row, selected)
        return
    end
    tries = tries or 20
    if tries > 0 then
        C_Timer.After(0.05, function()
            WhenRowShown(func, tries - 1)
        end)
    end
end

-- One the window shows as itself: with Collapse Chain on it selects a chain's next step instead when that one is
-- completed (Filters.lua GetHighestAchievementWhenCollapseSeries), and only one with a category can be selected at all
-- (KrowiAF_SelectAchievement errors without one)
local function Selectable(achievement)
    return achievement.Category and not select(2, addon.GetNextAchievement(achievement))
end

-- The achievement of that id, when the client has it and the window can show it (the help pictures' run)
local function Fixed(id)
    local achievement = id and addon.Data.Achievements[id]
    return achievement and Selectable(achievement) and achievement or nil
end

-- test(id, achievement): the latest achievements this character earned are tried first, then all the addon knows
local function PickAchievement(test)
    if GetLatestCompletedAchievements then
        for _, id in ipairs({GetLatestCompletedAchievements()}) do
            local achievement = addon.Data.Achievements[id]
            if achievement and Selectable(achievement) and test(id, achievement) then
                return achievement
            end
        end
    end
    for id, achievement in next, addon.Data.Achievements do
        if Selectable(achievement) and test(id, achievement) then
            return achievement
        end
    end
end

local function EarnedByMe(id)
    return (select(13, GetAchievementInfo(id))) and true or false
end

-- Earned by this character, not account-wide (so its tooltip lists who earned it), in a chain of 2 to 5 steps and not
-- temporarily obtainable (so the tooltip stays short and narrow: Gui/AchievementTooltip/NotObtainable.lua)
local function InShortChain(id, achievement)
    if not EarnedByMe(id) or achievement.TemporaryObtainable then
        return false
    end
    local flags = select(9, GetAchievementInfo(id))
    if flags and bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT then
        return false
    end
    local length, step = 1, id
    while length <= 5 and GetPreviousAchievement(step) do
        step, length = GetPreviousAchievement(step), length + 1
    end
    step = id
    while length <= 5 and GetNextAchievement(step) do
        step, length = GetNextAchievement(step), length + 1
    end
    return length >= 2 and length <= 5
end

local function NotEarned(id)
    local knownId, _, _, completed = GetAchievementInfo(id)
    return knownId and not completed
end

-- Selects the achievement in the window and hands its row on; false without one
local function ShowAchievement(achievement, func)
    if not achievement then
        return false
    end
    LoadAchievementUI()
    KrowiAF_SelectAchievement(achievement)
    WhenRowShown(func)
end

-- For the Show me scenes the features add (Features.lua AddHelp), which the registry wires as the loop below wires these
window.ShowMeKit = {CanShow = CanShow, Ready = Ready, PickAchievement = PickAchievement, NotEarned = NotEarned, EarnedByMe = EarnedByMe,
    ShowAchievement = ShowAchievement, LoadAchievementUI = LoadAchievementUI}

-- The last category of a tab that is not a summary or a flexible special category: on Expansions the current expansion
local function LastCategory(tab)
    local last
    for _, category in ipairs(addon.Tabs[tab].Categories or {}) do
        if not category.HasFlexibleData and not category.IsSummary then
            last = category
        end
    end
    return last
end

-- The tab's own category of that name, an expansion on Expansions
local function NamedCategory(tab, name)
    for _, category in ipairs(addon.Tabs[tab].Categories or {}) do
        if category.Name == name then
            return category
        end
    end
end

-- A scene returns false when it opened nothing
function scenes.tabs(ready)
    local tab = OpenTab("Expansions")
    if not tab then
        return false
    end
    Ready(ready, {Tab = tab})
end

function scenes.window(ready)
    local tab = addon.SavedVariables.SavedData.Get("Tabs")[addon.Settings.Get("window.microButtonTab")]
    KrowiAF_ToggleAchievementFrame(tab.AddonName, tab.Name, nil, true)
    Ready(ready, {Tab = tab.Name})
end

-- name: a category of the tab's own to select instead of the current expansion, when the tab has it (the help pictures'
-- run)
function scenes.categories(ready, name)
    local tab = ShownTab("Expansions")
    local category = tab and (name and NamedCategory(tab, name) or LastCategory(tab))
    if not category then
        return false
    end
    KrowiAF_SelectCategory(category)
    Ready(ready, {Tab = tab, Category = category})
end

function scenes.summary(ready)
    local tab = ShownTab("Expansions")
    local category = tab and addon.Tabs[tab].Categories and addon.Tabs[tab].Categories[1]
    if not category then
        return false
    end
    KrowiAF_SelectCategory(category)
    Ready(ready, {Tab = tab, Category = category})
end

-- id: an achievement to show instead of the scene's own pick, when the client has it (the help pictures' run)
function scenes.achievements(ready, id)
    return ShowAchievement(Fixed(id) or PickAchievement(EarnedByMe), function(row, achievement)
        Ready(ready, {Row = row, Achievement = achievement})
    end)
end

function scenes.filters(ready)
    if not OpenTab("Expansions") then
        return false
    end
    local button = KrowiAF_AchievementFrameFilterButton
    if addon.Util.IsModern then
        button:OpenMenu()
    else
        button.menuBuilder:Show(button, 96, 15)
    end
    Ready(ready, {Button = button})
end

function scenes.search(ready)
    if not OpenTab("Expansions") then
        return false
    end
    -- Only into an empty focus: taking it from another edit box (an open chat line) would run that box's focus-lost
    -- handler in this addon's call, which taints ACTIVE_CHAT_EDIT_BOX until chat is opened again
    if not GetCurrentKeyBoardFocus() then
        KrowiAF_SearchBoxFrame:SetFocus()
    end
    Ready(ready, {SearchBox = KrowiAF_SearchBoxFrame})
end

-- id: an achievement to show instead of the scene's own pick, when the client has it (the help pictures' run)
function scenes.tooltips(ready, id)
    return ShowAchievement(Fixed(id) or PickAchievement(InShortChain) or PickAchievement(EarnedByMe), function(row, achievement)
        row:ShowTooltip()
        Ready(ready, {Row = row, Achievement = achievement})
    end)
end

function scenes.calendar(ready)
    LoadAchievementUI()
    KrowiAF_AchievementCalendarFrame:Show()
    Ready(ready, {Calendar = KrowiAF_AchievementCalendarFrame})
end

for id, scene in next, scenes do
    if help[id] then
        help[id].CanShowMe = CanShow
        help[id].ShowMe = function()
            if not CanShow() then
                return false
            end
            return scene()
        end
    end
end