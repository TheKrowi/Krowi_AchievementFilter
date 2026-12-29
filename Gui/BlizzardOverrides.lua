local _, addon = ...

-- Blizzard's category buttons on its Achievements and Guild tabs show their progress through
-- AchievementFrameCategory_StatusBarTooltip on GameTooltip. With this addon loaded, Blizzard's tab code runs tainted, so
-- that tooltip does too, and its status bar leaves GameTooltip.statusBarPool tainted. GameTooltip_OnHide reads the pool
-- before it clears a widget set, so every later map POI or vignette tooltip clears tainted and can error on a secret
-- value (issue #300, docs/work/300-category-tooltip-taint). On Retail's interface (Forever loads the same Mainline list)
-- those buttons get the addon's own progress-bar tooltip instead, the one its own category buttons use, and GameTooltip
-- is never touched.
addon.Gui.BlizzardCategoryTooltip = {}
local blizzardCategoryTooltip = addon.Gui.BlizzardCategoryTooltip

-- Blizzard's OnLeave only hides GameTooltip, so each button this tooltip shows for also hides it on leave, at the same
-- moment. HookScript writes nothing on the button; the buttons are pooled, so each is hooked once.
local hookedButtons = {}

local function HideOnLeave(button)
    local tooltip = addon.ProgressBarLib.GameTooltipWithProgressBar.Tooltip
    if tooltip:IsOwned(button) then
        tooltip:Hide()
    end
end

function blizzardCategoryTooltip.Show(button) -- the button's showTooltipFunc; Blizzard's list sets these fields on it
    addon.ProgressBarLib.GameTooltipWithProgressBar:Show(button, "ANCHOR_RIGHT", button.name, 0, button.numAchievements, button.numCompleted, 0, 0, 0, addon.Util.Colors.GreenRGB, nil, nil, nil, button.numCompletedText)
    if not hookedButtons[button] then
        button:HookScript("OnLeave", HideOnLeave)
        hookedButtons[button] = true
    end
end

-- Blizzard's ways to open its window while the player has another one chosen (Slots.lua, AchievementWindows). Blizzard often
-- toggles the window and selects an achievement in it right after, so the toggle waits for the next frame, and a selection
-- before that takes its place
local waiting -- the toggle asked for in this frame

local function RunWaiting()
    local toggle = waiting
    waiting = nil
    if toggle then
        -- to the tab that was asked for whatever the player's settings, as Blizzard's own
        toggle.Chosen.Toggle(toggle.TabName, nil, toggle.TabName ~= nil and not toggle.Chosen.IsOpen(toggle.TabName))
    end
end

local function ToggleChosen(chosen, tabName)
    waiting = {Chosen = chosen, TabName = tabName}
    C_Timer.After(0, RunWaiting)
end

function addon.OverwriteFunctions()
    local function ToggleTodays(toggleStatFrame, toggleGuildView)
        AchievementFrameComparison:Hide()
        AchievementFrameTab_OnClick = AchievementFrameBaseTab_OnClick

        if not toggleStatFrame then
            if AchievementFrame:IsShown() and AchievementFrame.selectedTab == 1 then
                AchievementFrame:Hide()
            else
                AchievementFrame_SetTabs()
                AchievementFrame:Show()
                if toggleGuildView then
                    AchievementFrameTab_OnClick(2)
                else
                    AchievementFrameTab_OnClick(1)
                end
            end
            return
        end
        if AchievementFrame:IsShown() and AchievementFrame.selectedTab == (addon.Util.IsWrathClassic and 2 or 3) then
            AchievementFrame:Hide()
        else
            AchievementFrame:Show()
            AchievementFrame_SetTabs()
            AchievementFrameTab_OnClick(addon.Util.IsWrathClassic and 2 or 3)
        end
    end

    AchievementFrame_ToggleAchievementFrame = function(toggleStatFrame, toggleGuildView)
        local chosen = addon.Slots.AchievementWindows.FindChosen()
        local tabName = toggleStatFrame and "Statistics" or toggleGuildView and "Guild" or nil
        if chosen and chosen.HasTab(tabName and "Blizzard_AchievementUI", tabName) then
            ToggleChosen(chosen, tabName)
            return
        end
        ToggleTodays(toggleStatFrame, toggleGuildView)
    end

    -- The pet journal's button toggles the window and then goes to a category of Blizzard's own, which only today's window
    -- shows. Blizzard's code selected it in the hidden window by now; the tab it is on has to be opened with it
    if addon.Util.IsModern then
        hooksecurefunc("AchievementFrame_UpdateAndSelectCategory", function(category)
            if not waiting then
                return
            end
            waiting = nil
            if AchievementFrame:IsShown() then
                AchievementFrameTab_OnClick(1)
            else
                ToggleTodays()
            end
            AchievementFrame_UpdateAndSelectCategory(category) -- returns at once while it is still selected
        end)
    end

    AchievementFrame_DisplayComparison = function(unit)
        if not addon.Util.IsModern then
            AchievementFrame.wasShown = nil
        end

        AchievementFrameTab_OnClick = AchievementFrameComparisonTab_OnClick
        AchievementFrameTab_OnClick(1)
        if addon.Util.IsModern then
            -- Clear addon's custom tab anchoring to avoid circular dependency with Blizzard's comparison tab setup
            for i = 1, 3 do
                local tab = _G["AchievementFrameTab" .. i]
                if tab then
                    tab:ClearAllPoints()
                end
            end
            AchievementFrame_SetComparisonTabs()
        end
        AchievementFrame:Show()
        if addon.Util.IsModern then
            AchievementFrame_ShowSubFrame(AchievementFrameComparison, AchievementFrameComparison.AchievementContainer)
        end
        AchievementFrameComparison_SetUnit(unit)
        AchievementFrameComparison_ForceUpdate()
    end

    AchievementFrame_SetTabs = function()
        addon.Gui:ShowHideTabs()
    end

    local origAchievementFrame_SelectAchievement = AchievementFrame_SelectAchievement
    AchievementFrame_SelectAchievement = function(id)
        waiting = nil
        local chosen = addon.Slots.AchievementWindows.FindChosen()
        local category = addon.Data.Achievements[id] and addon.Data.Achievements[id].Category
        if category and (category:IsOnTab() or not addon.LoadState.AreSpecialCategoriesLoaded()) then
            -- One of Blizzard's tabs is open: a click there stays in this window
            if chosen and AchievementFrame:IsShown() and not addon.Windows.Today.Tab then
                addon.Windows.Today:SelectAchievementFromId(id)
            else
                KrowiAF_SelectAchievementFromID(id)
            end
            return
        end
        if chosen and not AchievementFrame:IsShown() then
            if not category and not addon.LoadState.AreSpecialCategoriesLoaded() then -- it may be one the addon knows
                addon.LoadState.StillLoading(addon.L["Still loading try again"])
                return
            end
            ToggleTodays(false, C_AchievementInfo.IsGuildAchievement(id)) -- Blizzard's own selects only in a window that is open
        end
        origAchievementFrame_SelectAchievement(id)
    end

    -- Shift-clicking an achievement in Blizzard's own summary or achievement list into a whisper or community
    -- channel reports telemetry through C_AchievementTelemetry.LinkAchievementInWhisper / LinkAchievementInClub,
    -- which are protected. Blizzard's achievement frame runs tainted as soon as this addon reshapes it (the
    -- summary buttons' ids and the list's element data are written under our replaced toggle and tab functions),
    -- so that call raises ADDON_ACTION_FORBIDDEN (WoWUIBugs #780 is the same error through a chat filter). The
    -- link itself is not protected, so insert it ourselves and skip the telemetry; everything else falls through
    -- to Blizzard's handler. The helper is a file local in Blizzard_AchievementUI.lua, so its callers are wrapped.
    -- Retail's interface only (Forever loads the same Mainline handlers): Mists exports C_AchievementTelemetry too, but
    -- its Cata-era handlers never call it and its summary handler only selects the achievement, so wrapping there would
    -- add behaviour Blizzard does not have.
    if addon.Util.IsModern and C_AchievementTelemetry and ChatFrameUtil and ChatFrameUtil.InsertLink then
        local function InsertAchievementLink(id)
            if not id or not IsModifiedClick("CHATLINK") then
                return false
            end
            local achievementLink = GetAchievementLink(id)
            if not achievementLink then
                return false
            end
            return ChatFrameUtil.InsertLink(achievementLink) and true or false
        end

        local origAchievementFrameSummaryAchievement_OnClick = AchievementFrameSummaryAchievement_OnClick
        AchievementFrameSummaryAchievement_OnClick = function(self, ...)
            if InsertAchievementLink(self.id) then
                return
            end
            origAchievementFrameSummaryAchievement_OnClick(self, ...)
        end

        if AchievementTemplateMixin and AchievementTemplateMixin.ProcessClick then
            local origProcessClick = AchievementTemplateMixin.ProcessClick
            AchievementTemplateMixin.ProcessClick = function(self, ...)
                local elementData = IsModifiedClick("CHATLINK") and self:GetElementData()
                if elementData and InsertAchievementLink(elementData.id) then
                    return
                end
                origProcessClick(self, ...)
            end
        end
    end

    -- Blizzard's category list reads it into each button when it fills, which is after this runs (see the top of this file)
    if addon.Util.IsModern then
        AchievementFrameCategory_StatusBarTooltip = blizzardCategoryTooltip.Show
    end
end

function addon.LoadBlizzardApiChanges()
    -- Bunch of API changes in 10.1.5; for whoever still calls the old names, the addon itself calls trackingSlots
    local trackingSlots = addon.Gui.TrackingSlots
    if not IsTrackedAchievement then
        IsTrackedAchievement = trackingSlots.IsAchievementTracked
    end

    if not RemoveTrackedAchievement then
        RemoveTrackedAchievement = trackingSlots.Untrack
    end

    if not GetNumTrackedAchievements then
        GetNumTrackedAchievements = trackingSlots.GetNumTracked
    end

    if not MAX_TRACKED_ACHIEVEMENTS then
        MAX_TRACKED_ACHIEVEMENTS = trackingSlots.GetMaxTracked()
    end

    if not AddTrackedAchievement then
        AddTrackedAchievement = trackingSlots.Track
    end

    if not WatchFrame_Update then
        WatchFrame_Update = function()
        end
    end

    if not SetFocusedAchievement then
        SetFocusedAchievement = function()
        end
    end
end

function addon.HookFunctions()
    if addon.Util.IsClassicWithAchievements then
        -- Every tabbed window calls it (Character, Friends, Talents, ...); only the achievement window's tabs are ours
        -- (docs/work/2026-12-06-client-fixes)
        hooksecurefunc("PanelTemplates_SetTab", function(frame)
            if frame == AchievementFrame then
                addon.Gui:ShowHideTabs()
            end
        end)
    end

    if addon.Util.IsModern then
        hooksecurefunc("AchievementFrame_SetComparisonTabs", function()
            addon.Gui:ShowHideTabs()
        end)
        hooksecurefunc("AchievementFrame_SetRestrictedMode", function(frame, subFrame)
            addon.Gui:ShowHideTabs()
            -- AchievementFrame_SetRestrictedMode always shows AchievementFrame.SearchBox; re-hide it if our own search box is active
            local searchBox = addon.Windows.Today.SearchBox
            if searchBox and searchBox:IsShown() then
                AchievementFrame.SearchBox:Hide()
            end
        end)
    end

    AchievementFrameFilterDropdown:HookScript("OnShow", function()
        if addon.Util.IsClassicWithAchievements then
            if AchievementFrame.Header.RightDDLInset then
                AchievementFrame.Header.RightDDLInset:Show()
            end
        else
            if AchievementFrame.Header.LeftDDLInset then
                AchievementFrame.Header.LeftDDLInset:Show()
            end
        end
    end)
    AchievementFrameFilterDropdown:HookScript("OnHide", function()
        if addon.Util.IsClassicWithAchievements then
            if AchievementFrame.Header.RightDDLInset and not addon.Windows.Today.SearchBox:IsShown() then
                AchievementFrame.Header.RightDDLInset:Hide()
            end
        else
            if AchievementFrame.Header.LeftDDLInset and not addon.Windows.Today.FilterButton:IsShown() then
                AchievementFrame.Header.LeftDDLInset:Hide()
            end
        end
    end)
end