local addonName, addon = ...
addon.Gui = {
    Tabs = {},
    SubFrames = {}
}
local gui = addon.Gui

function gui:LoadWithAddon()
    self.WorldMapButton:Load()
    self.FloatingAchievementTooltip:Load()
end

local function ResetAchievementWindowPosition()
    KrowiAF_SavedData.RememberLastPosition = KrowiAF_SavedData.RememberLastPosition or {}
    KrowiAF_SavedData.RememberLastPosition["AchievementWindow"] = {
        X = 96,
        Y = -116
    }
	addon.Gui:SetFrameToLastPosition(AchievementFrame, "AchievementWindow")
end

local function AddDataToBlizzardTabs()
    KrowiAF_RegisterTabButton("Blizzard_AchievementUI", "Achievements", AchievementFrameTab1, function()
        AchievementFrameTab_OnClick(1)
    end)
    if not addon.Util.IsWrathClassic then
        KrowiAF_RegisterTabButton("Blizzard_AchievementUI", "Guild", AchievementFrameTab2, function()
            AchievementFrameTab_OnClick(2)
        end)
    end
    KrowiAF_RegisterTabButton("Blizzard_AchievementUI", "Statistics", addon.Util.IsWrathClassic and AchievementFrameTab2 or AchievementFrameTab3, function()
        AchievementFrameTab_OnClick(addon.Util.IsWrathClassic and 2 or 3)
    end)
end

local function LoadOldAchievementFrameTabsCompatibility()
    if not addon.Util.IsClassicWithAchievements then
        return
    end

    for _, t in next, addon.TabsOrder do
        addon.Tabs[t].Button.Text = addon.Tabs[t].Button.text
    end
end

local function LoadOldGuiCompatibility()
    -- 12.1.0 PTR moved FilterDropdown/SearchBox from direct children of AchievementFrame into AchievementFrame.HeaderDetails.Filters
    local newFilters = AchievementFrame.HeaderDetails and AchievementFrame.HeaderDetails.Filters

    if not AchievementFrameFilterDropdown then
        AchievementFrameFilterDropdown = AchievementFrameFilterDropDown or (newFilters and newFilters.FilterDropdown)
    end
    if not AchievementFrame.SearchBox then
        AchievementFrame.SearchBox = newFilters and newFilters.SearchBox
    end
end

local function ShowSubFrame(self, ...)
    local show
	for _, subFrame in ipairs(self.SubFrames) do
		show = false
		for i = 1, select("#", ...) do
			if subFrame == select(i, ...) then
				show = true
				break
			end
		end
		subFrame:SetShown(show)
	end
end

local function LoadHooks(self)
    hooksecurefunc("AchievementFrame_ShowSubFrame", function(...)
        ShowSubFrame(self, ...)
    end)

    AchievementFrameComparison:HookScript("OnHide", function()
        if gui.SelectedTab then
            gui:SetAchievementFrameWidth()
            gui:SetAchievementFrameHeight()
        else
            gui:ResetAchievementFrameWidth()
            gui:ResetAchievementFrameHeight()
        end
    end)
end

local defaultAchievementFrameWidth
local defaultAchievementFrameHeight
local defaultAchievementFrameMetalBorderHeight
function gui:LoadWithBlizzard_AchievementUI()
    LoadOldGuiCompatibility()

    defaultAchievementFrameWidth = AchievementFrame:GetWidth()
    defaultAchievementFrameHeight = AchievementFrame:GetHeight()
    defaultAchievementFrameMetalBorderHeight = AchievementFrameMetalBorderLeft:GetHeight()
    self:SetAchievementFrameHeight() -- Do this in order to create the correct amount of buttons based on our settings

    self.AchievementFrameHeader:Load()
    self.AchievementsObjectives:Load()
    self.CategoriesFrame:Load()
    self.AchievementsFrame:Load()
    self.SummaryFrame:Load()
    self.FilterButton:Load()

    self.Search:Load()
    self.Calendar:Load()
    self.DataManager:Load()
    self.BrowsingHistory:Load()

    AchievementFrame.ResetPosition = ResetAchievementWindowPosition
	self:SetFrameToLastPosition(AchievementFrame, "AchievementWindow")

    AddDataToBlizzardTabs()

    local media = "Interface/AddOns/Krowi_AchievementFilter/Media/"
    local waterMarks = {
        media .. "kaf_achievements",
        media .. "kaf_expansions",
        media .. "kaf_events",
        media .. "kaf_pvp",
        media .. "kaf_special"
    }
    for i, t in next, addon.TabsOrder do
        local framesToShow = {KrowiAF_AchievementFrameFilterButton, KrowiAF_SearchBoxFrame, KrowiAF_CategoriesFrame}
        if self.BrowsingHistory.Frame then -- Only on layouts where Blizzard's own Back button shares the strip
            tinsert(framesToShow, self.BrowsingHistory.Frame)
        end
        addon.Tabs[t].Button = self.AchievementFrameTabButtonFactory:GetNew(t, addon.Tabs[t].Text, framesToShow, addon.Tabs[t].Categories, addon.Tabs[t].Filters, waterMarks[i])
        KrowiAF_RegisterTabButton(addonName, addon.Tabs[t].Name, addon.Tabs[t].Button)
    end
    LoadOldAchievementFrameTabsCompatibility()

    self:ResetAchievementFrameHeight()

    self:RegisterFrameForClosing(AchievementFrame)
    LoadHooks(self)
end

function gui:SetAchievementFrameWidth()
    AchievementFrame:SetWidth(defaultAchievementFrameWidth + addon.Settings.Get("window.categoriesFrameWidthOffset") + addon.Settings.Get("window.achievementsFrameWidthOffset"))
    KrowiAF_CategoriesFrame:SetRightPoint()
end

function gui:ResetAchievementFrameWidth()
    AchievementFrame:SetWidth(defaultAchievementFrameWidth)
end

function gui:SetAchievementFrameHeight()
    local offset = addon.Settings.Get("window.achievementFrameHeightOffset")
    AchievementFrame:SetHeight(defaultAchievementFrameHeight + offset)
    AchievementFrameMetalBorderLeft:SetHeight(defaultAchievementFrameMetalBorderHeight + offset)
    AchievementFrameMetalBorderRight:SetHeight(defaultAchievementFrameMetalBorderHeight + offset)
end

function gui:ResetAchievementFrameHeight()
    AchievementFrame:SetHeight(defaultAchievementFrameHeight)
    AchievementFrameMetalBorderLeft:SetHeight(defaultAchievementFrameMetalBorderHeight)
    AchievementFrameMetalBorderRight:SetHeight(defaultAchievementFrameMetalBorderHeight)
end

local function SelectTab(self, _addonName, tabName)
    local button = self.Tabs[_addonName][tabName]
    if button then
        if button.Select then
            button:Select() -- Addon tabs
        else
            button:Click() -- Other tabs
        end
    end
end

local resetViewLock
local function ResetView()
    if resetViewLock then
        return
    end
    resetViewLock = true

    if gui.SelectedTab and gui.SelectedTab:GetCategories() then
        local category = gui.SelectedTab.Categories[1]
        KrowiAF_SelectCategory(category, true)
    end

    if KrowiAF_SearchBoxFrame then
        KrowiAF_SearchBoxFrame:SetText("")
    end

    resetViewLock = nil
end

local firstTimeLatch = true
function gui:ToggleAchievementFrame(_addonName, tabName, resetView, forceOpen) -- Issue #26 Broken, Fix
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end

    AchievementFrameComparison:Hide()
    AchievementFrameTab_OnClick = AchievementFrameBaseTab_OnClick

    local tabIsSelected
    if self.SelectedTab then
        if self.SelectedTab == self.Tabs[_addonName][tabName] then
            tabIsSelected = true
        end
    end

    if (AchievementFrame:IsShown() and ((not addon.Settings.Get("window.resetViewOnOpen") and addon.Settings.Get("window.toggleWindow")) or tabIsSelected)) and not resetView and not forceOpen then
        AchievementFrame:Hide()
        return
    end

    AchievementFrame_SetTabs()
    AchievementFrame:Show()
    if not addon.Util.IsClassicWithAchievements then
        AchievementFrame_HideSearchPreview()
    end
    if firstTimeLatch or not (not addon.Settings.Get("window.resetViewOnOpen") and addon.Settings.Get("window.toggleWindow")) or resetView or forceOpen then
        SelectTab(self, _addonName, tabName)
    end
    if addon.Settings.Get("window.resetViewOnOpen") or resetView then
        ResetView()
    end
    firstTimeLatch = nil
end

function gui:UpdateTabsLayout(tabsOrder)
    local prevTab
    for _, btn in next, tabsOrder do
        if btn and btn:IsShown() then
            btn:ClearAllPoints()
            if prevTab == nil then
                btn:SetPoint("BOTTOMLEFT", AchievementFrame, 11, -30)
            else
                btn:SetPoint("LEFT", prevTab, "RIGHT", -5 + addon.Settings.Get("tabs.spacing"), 0)
            end
            prevTab = btn
        end
    end
end

function gui:ShowHideTabs(_addonName, tabName)
    if _addonName and tabName then
        if not addon.Settings.HasEntry("tabs.show", _addonName, tabName) then
            return
        end
        addon.Settings.SetEntry("tabs.show", _addonName, tabName, not addon.Settings.GetEntry("tabs.show", _addonName, tabName))
        if not C_AddOns.IsAddOnLoaded(_addonName) or not addon.Gui.Tabs[_addonName] or not addon.Gui.Tabs[_addonName][tabName] then
            return
        end
    end

    self:TabsOrderGetActiveKeys() -- Cleanup unused tabs

    local tabsOrder = {}
    local button
    for addonName2 in addon.Settings.Entries("tabs.show") do
        for tabName2, show in addon.Settings.Entries("tabs.show", addonName2) do
            if addon.Gui.Tabs[addonName2] then
                button = addon.Gui.Tabs[addonName2][tabName2]
                if button then
                    tabsOrder[addon.Settings.GetEntry("tabs.order", addonName2, tabName2)] = button
                    if show then
                        button:Show()
                    else
                        button:Hide()
                    end
                end
            end
        end
    end

    self:UpdateTabsLayout(tabsOrder)
end

-- TEMPORARY, decision 1 of docs/work/438-future-progress until Krowi picks: "A" each count in its part's colour, "B" plain,
-- "C" plain with a line per part under the tooltip's bar. /kaf438 a, b or c switches it
gui.ProgressTextVariant = "A"
if SlashCmdList then
    SLASH_KAF4381 = "/kaf438"
    SlashCmdList.KAF438 = function(msg)
        local variant = (msg or ""):upper()
        if variant == "A" or variant == "B" or variant == "C" then
            gui.ProgressTextVariant = variant
            if KrowiAF_SummaryFrame and KrowiAF_SummaryFrame:IsShown() then
                KrowiAF_SummaryFrame:Update()
            end
        end
        print("KAF #438 progress text variant: " .. gui.ProgressTextVariant)
    end
end

local function CountText(count, colourFormat)
    local text = "+" .. count
    if gui.ProgressTextVariant == "A" then
        text = colourFormat:format(text)
    end
    return " (" .. text .. ")"
end

-- What a progress bar shows: its text, and its orange part (Future: comes back or arrives later) and red part (Past: gone
-- for good), both 0 with Show Not Obtainable off
function gui.GetProgressBarParts(numOfAch, numOfCompAch, numOfFutureAch, numOfNotObtAch)
    numOfFutureAch, numOfNotObtAch = numOfFutureAch or 0, numOfNotObtAch or 0
    if not addon.Settings.Get("categories.tooltip.showNotObtainable") then
        numOfFutureAch, numOfNotObtAch = 0, 0
    end
    local colours = addon.Util.Colors
    local text = tostring(numOfCompAch)
    if numOfFutureAch > 0 then
        text = text .. CountText(numOfFutureAch, colours.Orange)
    end
    if numOfNotObtAch > 0 then
        text = text .. CountText(numOfNotObtAch, colours.Red)
    end
    return text .. " / " .. numOfAch, numOfFutureAch, numOfNotObtAch
end

local function AddColoredLine(tooltip, text, rgb)
    GameTooltip_AddColoredLine(tooltip, text, CreateColor(rgb.R, rgb.G, rgb.B))
end

function gui.ShowStatusBarTooltip(frame, anchor, extraText, color) -- . instead of : because it needs to work for the frame
    local text, numOfFutureAch, numOfNotObtAch = gui.GetProgressBarParts(frame.NumOfAch, frame.NumOfCompAch, frame.NumOfFutureAch, frame.NumOfNotObtAch)
    local colours = addon.Util.Colors

    local sub = addon.ProgressBarLib.GameTooltipWithProgressBar
    sub:Show(frame, anchor, frame.Text, 0, frame.NumOfAch, frame.NumOfCompAch, numOfFutureAch, numOfNotObtAch, 0, colours.GreenRGB, colours.OrangeRGB, colours.RedRGB, nil, text)

    local tooltip = sub.Tooltip
    local addedLines
    if gui.ProgressTextVariant == "C" and (numOfFutureAch > 0 or numOfNotObtAch > 0) then -- TEMPORARY texts, see above
        GameTooltip_AddBlankLineToTooltip(tooltip)
        if numOfFutureAch > 0 then
            AddColoredLine(tooltip, numOfFutureAch .. " come back later", colours.OrangeRGB)
        end
        if numOfNotObtAch > 0 then
            AddColoredLine(tooltip, numOfNotObtAch .. " no longer obtainable", colours.RedRGB)
        end
        addedLines = true
    end
    if extraText then
        GameTooltip_AddBlankLineToTooltip(tooltip)
        GameTooltip_AddColoredLine(tooltip, extraText, color or NORMAL_FONT_COLOR)
        addedLines = true
    end
    if addedLines then
        tooltip:Show()
    end
end

local function AssignProperTabsOrder()
    local tabsOrder = {}
    for tabsAddonName in addon.Settings.Entries("tabs.order") do -- a list of its own: removing below is safe
        if tabsAddonName == "Blizzard_AchievementUI" or C_AddOns.IsAddOnLoaded(tabsAddonName) then
            for tabName, order in addon.Settings.Entries("tabs.order", tabsAddonName) do
                tinsert(tabsOrder, {
                    AddonName = tabsAddonName,
                    TabName = tabName,
                    Order = order
                })
            end
        else
            addon.Settings.RemoveEntries("tabs.order", tabsAddonName)
            addon.Settings.RemoveEntries("tabs.show", tabsAddonName)
            for i = #KrowiAF_SavedData.Tabs, 1, -1 do
                if KrowiAF_SavedData.Tabs[i].AddonName == tabsAddonName then
                    tremove(KrowiAF_SavedData.Tabs, i)
                    tremove(KrowiAF_SavedData.TabKeys, i)
                end
            end
        end
    end

    sort(tabsOrder, function(a, b)
        return a.Order < b.Order
    end)

    local properIndex = 1
    for _, order in next, tabsOrder do
        addon.Settings.SetEntry("tabs.order", order.AddonName, order.TabName, properIndex)
        properIndex = properIndex + 1
    end

    return tabsOrder
end

local function SwitchAchievementTabs()
    local blizzAchId, addonAchId = 1, 1
    for i, _ in next, KrowiAF_SavedData.Tabs do
        if KrowiAF_SavedData.Tabs[i].AddonName == "Blizzard_AchievementUI" and KrowiAF_SavedData.Tabs[i].Name == "Achievements" then
            blizzAchId = i
        end
        if KrowiAF_SavedData.Tabs[i].AddonName == addonName and KrowiAF_SavedData.Tabs[i].Name == "Achievements" then
            addonAchId = i
        end
    end
    addon.Settings.SetEntry("tabs.order", "Blizzard_AchievementUI", "Achievements", addonAchId)
    addon.Settings.SetEntry("tabs.order", addonName, "Achievements", blizzAchId)
    addon.Settings.Set("window.microButtonTab", addonAchId)
end

local function SafeSwitchAchievementTabs()
    local success, err = pcall(SwitchAchievementTabs)
    if not success then
        print("Error switching achievement tabs: " .. err)
    end
end

local needsCleanup = true
function gui:TabsOrderGetActiveKeys()
    if not needsCleanup then
        return KrowiAF_SavedData.TabKeys
    end

    AssignProperTabsOrder()

    KrowiAF_SavedData.FirstTimeSetUp = KrowiAF_SavedData.FirstTimeSetUp or {}

    if not KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched then
        SafeSwitchAchievementTabs()
        KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched = true
        KrowiAF_SavedData.FirstTimeSetUp.YBindingPending = true -- moved at login, once the key bindings are loaded (gui:MoveYToMicroButtonTab)
    end

    needsCleanup = nil
    return KrowiAF_SavedData.TabKeys
end

-- What the move of Y reads and writes in the game. The options suite swaps in a model (Tests/Options.lua,
-- UseBindingsForTest), so its scenarios never touch the player's key bindings.
local game = {
    FirstTimeSetUp = function() return KrowiAF_SavedData.FirstTimeSetUp end,
    MicroButtonCommand = function()
        local tab = KrowiAF_SavedData.Tabs[addon.Settings.Get("window.microButtonTab")]
        return tab and tab.BindingName
    end,
    BindingSet = function() return GetCurrentBindingSet() end,
    InCombat = function() return InCombatLockdown() end,
    CommandOnKey = function(key) return C_KeyBindings.GetBindingByKey(key) end,
    Bind = function(key, command) return SetBinding(key, command) end,
    Save = function(set) SaveBindings(set) end
}
local bindings = game

-- A new install moves Y from Blizzard's Toggle Achievements to the micro button's tab, once, in the account's key bindings
-- (issue #197). It runs at PLAYER_LOGIN because the game has loaded no key bindings yet at ADDON_LOADED. It waits while a
-- character's own binding set is active or the player is in combat, and leaves a Y bound to anything else alone.
function gui:MoveYToMicroButtonTab()
    local setUp = bindings.FirstTimeSetUp()
    if not (setUp and setUp.YBindingPending) or bindings.BindingSet() ~= Enum.BindingSet.Account or bindings.InCombat() then
        return
    end
    local command = bindings.MicroButtonCommand()
    if command and command ~= "TOGGLEACHIEVEMENT" and bindings.CommandOnKey("Y") == "TOGGLEACHIEVEMENT" then
        if not bindings.Bind("Y", command) then
            return -- the game refused it; tried again at the next login
        end
        bindings.Save(Enum.BindingSet.Account)
    end
    setUp.YBindingPending = nil
end

-- For the options suite: a model of the key bindings in place of the game, nil for the game again
function gui:UseBindingsForTest(model)
    bindings = model or game
end

function gui:SetFrameToLastPosition(frame, rememberLastPositionOption)
    if not frame or not frame.ClearAllPoints then -- frame does not exist yet
        return
    end

    KrowiAF_SavedData.RememberLastPosition = KrowiAF_SavedData.RememberLastPosition or {}
    if not KrowiAF_SavedData.RememberLastPosition[rememberLastPositionOption] then
        frame:ResetPosition()
        return
    end

    local pos = KrowiAF_SavedData.RememberLastPosition[rememberLastPositionOption]
	frame:ClearAllPoints()
	frame:SetPoint(pos.Point or "TOPLEFT", pos.X, pos.Y)
end

function gui:RefreshView()
    for t, _ in next, addon.Tabs do
        addon.Tabs[t].Filters.Refresh = true
    end
    KrowiAF_CategoriesFrame:Update()
    KrowiAF_AchievementsFrame:ForceUpdate()
    KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()
end

function gui:RefreshViewAfterPlayerLogin()
    AchievementFrame.Header.Points:SetText()
    local selectedTab = addon.Gui.SelectedTab
    selectedTab.SelectedCategory = nil
    selectedTab:ShowSubFrames()
    KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()
end