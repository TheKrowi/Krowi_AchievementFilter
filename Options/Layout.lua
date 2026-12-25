-- [[ Namespaces ]] --
local _, addon = ...
local options = addon.Options
options.Layout = {}
local layout = options.Layout
tinsert(options.OptionsTables, layout)

local OrderPP = addon.InjectOptions.AutoOrderPlusPlus
local AdjustedWidth = addon.InjectOptions.AdjustedWidth

function layout.RegisterOptionsTable()
    options.Registry.Register(addon.Metadata.Prefix .. "_Layout", options.OptionsTable.args.Layout)
end

-- The profile's first weekday, when it holds none (the declared -1), set to the game's. Blizzard_Calendar's localization
-- sets the game's (CALENDAR_FIRST_WEEKDAY per language); mayLoad: load it for that when it is not loaded, which only the
-- login does. A settings-profile action never loads it (the taint review of docs/work/2026-12-05-profile-switch: loading
-- it from addon code mid-session takes the load from Blizzard's own path) and leaves -1 for the next login instead.
local function FixFirstWeekDay(mayLoad)
    if addon.Settings.Get("calendar.firstWeekDay") >= 1 and addon.Settings.Get("calendar.firstWeekDay") <= 7 then
        return
    end
    if not C_AddOns.IsAddOnLoaded("Blizzard_Calendar") then -- This is to make sure we get the 1st day of the week correct
        if not mayLoad then
            return
        end
        C_AddOns.LoadAddOn("Blizzard_Calendar") -- breaks Blizzard_Calendar
    end
    addon.Settings.Set("calendar.firstWeekDay", CALENDAR_FIRST_WEEKDAY)
end

function layout.PostLoad()
    FixFirstWeekDay(true)

    options.SetMaxNumberOfSearchPreviews()
end

local RefreshOptions -- Assigned at the end of the file
-- After an options profile switch, copy or reset (Options/Options.lua, Load)
function layout.OnProfileChanged()
    RefreshOptions()
end

-- The login load's first seconds (docs/work/2026-12-06-early-categories): until the cache is built, the special
-- categories do not exist yet, or the end of the load is still to fill their trees from the saved settings, so a rebuild
-- now would error or leave every achievement's back references twice. The setting is saved already, so the tree shows it
-- once loaded. listName: the list a player's own toggle names in the chat line; nil for a profile action, which prints
-- nothing
local function WaitsForLoad(listName)
    if addon.LoadState.IsCacheBuilt() then
        return false
    end
    if listName then
        addon.LoadState.StillLoading(addon.L["Still loading change shows in {list}"], { list = listName })
    end
    return true
end

-- [[ InjectDynamicFixedWatchListOptions ]]
local function DrawSubCategories(reset, load, listName) -- Rebuilds a special category tree from its saved achievements
    if WaitsForLoad(listName) or addon.Gui.SelectedTab == nil then
        return
    end

    -- Reset all
    reset()
    KrowiAF_CategoriesFrame:Update(true)
    KrowiAF_AchievementsFrame:ForceUpdate()

    -- Draw again
    load()
end

-- say: true from the option's own setter, so a toggle in the load's first seconds says so
local function DrawWatchListSubCategories(say)
    DrawSubCategories(addon.ResetWatchListCategories, addon.SpecialCategories.LoadWatchedAchievements, say and addon.L["Watch List"])
end

local function DrawExcludedSubCategories(say)
    DrawSubCategories(addon.ResetExcludedCategories, addon.SpecialCategories.LoadExcludedAchievements, say and addon.L["Excluded"])
end

local function DrawTrackingAchievementsSubCategories(say)
    DrawSubCategories(addon.ResetTrackingAchievementsCategories, addon.SpecialCategories.LoadTrackingAchievements, say and addon.L["Tracking Achievements"])
end

local function WatchListClearAllFunc()
    if not addon.LoadState.AreSpecialCategoriesLoaded() then -- the login load's first seconds (docs/work/2026-12-04-early-login-reads)
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end
    addon.ResetWatchListCategories()
    if addon.Gui.SelectedTab ~= nil then -- If nil, not yet loaded
        KrowiAF_CategoriesFrame:Update(true)
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
    addon.SpecialCategories.ClearWatchedAchievements()
end

local function InjectDynamicFixedWatchListOptions()
    if addon.InjectOptions:TableExists("Layout.args.AdjustableCategories.args.WatchList.args.ShowWatchedSubCategories") then
        return
    end

    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "ShowWatchedSubCategories", addon.Settings.Row("categories.watchList.showSubCategories", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Show Sub Categories"],
        desc = addon.L["Show Sub Categories Desc"]:K_ReplaceVars(addon.L["Watch List"]):KAF_AddDefaultValueText("categories.watchList.showSubCategories"),
        set = function(_, value)
            addon.Settings.Set("categories.watchList.showSubCategories", value)
            DrawWatchListSubCategories(true)
        end
    }))
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "Blank1", {
        order = OrderPP(), type = "description", width = AdjustedWidth(), name = ""
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "ClearAll", {
        order = OrderPP(), type = "execute", width = AdjustedWidth(),
        name = addon.L["Clear all"],
        desc = addon.L["Clear all Desc"],
        -- Asked first, naming the list it empties: this character's with Character Specific on, else the account-wide one
        -- (docs/work/2026-12-05-ask-before-wiping)
        confirm = function()
            local question = addon.Settings.Get("categories.watchList.characterSpecific") and "Clear all Question Character" or "Clear all Question Account"
            return addon.L[question]:K_ReplaceVars(addon.L["Watch List"])
        end,
        func = WatchListClearAllFunc
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "IgnoreFilters", addon.Settings.Row("categories.watchList.ignoreFilters", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Ignore Filters"],
        desc = addon.L["Ignore Filters Desc"]:K_ReplaceVars(addon.L["Watch List"]):KAF_AddDefaultValueText("categories.watchList.ignoreFilters"),
        set = function(_, value)
            addon.Settings.Set("categories.watchList.ignoreFilters", value)
            DrawWatchListSubCategories(true)
        end
    }))
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "Blank2", {
        order = OrderPP(), type = "description", width = AdjustedWidth(2), name = ""
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "CharacterSpecific", addon.Settings.Row("categories.watchList.characterSpecific", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Character Specific"],
        desc = addon.L["Character Specific Desc"]:K_ReplaceVars(addon.L["Watch List"]):KAF_AddDefaultValueText("categories.watchList.characterSpecific"),
        set = function (_, value)
            addon.Settings.Set("categories.watchList.characterSpecific", value)
            addon.SpecialCategories.ReloadWatchedAchievements()
        end
    }))
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "Blank3", {
        order = OrderPP(), type = "description", width = AdjustedWidth(), name = ""
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.WatchList.args", "CopyAccountWideToCharacter", {
        order = OrderPP(), type = "execute", width = AdjustedWidth(),
        name = addon.L["Copy Account Wide to Character"],
        desc = addon.L["Copy Account Wide to Character Desc"]:K_ReplaceVars(addon.L["Watch List"]),
        func = addon.SpecialCategories.CopyAccountWideToCharacter,
        disabled = function() return not addon.Settings.Get("categories.watchList.characterSpecific"); end
    })
end

-- [[ InjectMoreDynamicTrackingAchievementsOptions ]]
local function InjectMoreDynamicTrackingAchievementsOptions()
    if addon.InjectOptions:TableExists("Layout.args.AdjustableCategories.args.TrackingAchievements.args.LoadTrackingAchievements") then
        return
    end

    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.TrackingAchievements.args", "LoadTrackingAchievements", addon.Settings.Row("categories.trackingAchievements.doLoad", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(2),
        name = addon.L["Load Tracking Achievements"],
        desc = addon.L["Load Tracking Achievements Desc"]:KAF_AddDefaultValueText("categories.trackingAchievements.doLoad"):K_AddReloadRequired(),
    }))

    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.TrackingAchievements.args", "ShowTrackingSubCategories", addon.Settings.Row("categories.trackingAchievements.showSubCategories", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Show Sub Categories"],
        desc = addon.L["Show Sub Categories Desc"]:K_ReplaceVars(addon.L["Tracking Achievements"]):KAF_AddDefaultValueText("categories.trackingAchievements.showSubCategories"),
        set = function(_, value)
            addon.Settings.Set("categories.trackingAchievements.showSubCategories", value)
            DrawTrackingAchievementsSubCategories(true)
        end
    }))
end

-- [[ InjectMoreDynamicExcludedOptions ]]
local function ShowExcludedCategory(say) -- say: as DrawWatchListSubCategories
    if WaitsForLoad(say and addon.L["Excluded"]) or addon.Gui.SelectedTab == nil then -- SelectedTab nil: the window not loaded yet
        return
    end
    if addon.Settings.Get("categories.excluded.show") then
        addon.SpecialCategories.LoadExcludedAchievements()
    else
        addon.ResetExcludedCategories()
    end
    KrowiAF_CategoriesFrame:Update(true)
    KrowiAF_AchievementsFrame:ForceUpdate()
end

local function ExcludedIncludeAllFunc()
    if not addon.LoadState.AreSpecialCategoriesLoaded() then -- the login load's first seconds (docs/work/2026-12-04-early-login-reads)
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end

    addon.ResetExcludedCategories()
    if addon.Gui.SelectedTab == nil then -- If nil, not yet loaded
        addon.SavedVariables.SavedData.ClearExcluded()
        return
    end
    local excluded = addon.SavedVariables.SavedData.Get("ExcludedAchievements")
    if excluded then
        for id, _ in next, excluded do
            addon.Data.Achievements[id]:Include()
        end
    end
    KrowiAF_CategoriesFrame:Update(true)
    KrowiAF_AchievementsFrame:ForceUpdate()
    addon.SavedVariables.SavedData.ClearExcluded()
end

local function InjectMoreDynamicExcludedOptions()
    if addon.InjectOptions:TableExists("Layout.args.AdjustableCategories.args.Excluded.args.ShowExcludedSubCategories") then
        return
    end

    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.Excluded.args", "Show", addon.Settings.Row("categories.excluded.show", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Show Excluded Category"],
        desc = addon.L["Show Excluded Category Desc"]:K_ReplaceVars(addon.L["Excluded"]):KAF_AddDefaultValueText("categories.excluded.show"),
        set = function(_, value)
            addon.Settings.Set("categories.excluded.show", value)
            ShowExcludedCategory(true)
        end
    }))
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.Excluded.args", "Blank1", {
        order = OrderPP(), type = "description", width = AdjustedWidth(), name = ""
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.Excluded.args", "IncludeAll", {
        order = OrderPP(), type = "execute", width = AdjustedWidth(),
        name = addon.L["Include all"],
        desc = addon.L["Include all Desc"],
        confirm = function() return addon.L["Include all Question"] end, -- asked first (docs/work/2026-12-05-ask-before-wiping)
        func = ExcludedIncludeAllFunc
    })
    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args.Excluded.args", "ShowExcludedSubCategories", addon.Settings.Row("categories.excluded.showSubCategories", {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = addon.L["Show Sub Categories"],
        desc = addon.L["Show Sub Categories Desc"]:K_ReplaceVars(addon.L["Excluded"]):KAF_AddDefaultValueText("categories.excluded.showSubCategories"),
        set = function()
            addon.Settings.Set("categories.excluded.showSubCategories", not addon.Settings.Get("categories.excluded.showSubCategories"))
            DrawExcludedSubCategories(true)
        end,
        disabled = function() return not addon.Settings.Get("categories.excluded.show"); end
    }))
end

-- [[ InjectDynamicAdjustableCategoryOptions ]]
local function InjectDynamicFixedAdjustableCategoriesOptions(category)
    if category == "WatchList" then
        InjectDynamicFixedWatchListOptions()
    elseif category == "TrackingAchievements" then
        InjectMoreDynamicTrackingAchievementsOptions()
    elseif category == "Excluded" then
        InjectMoreDynamicExcludedOptions()
    end
end

function layout.InjectDynamicAdjustableCategoryOptions(category, categoryDisplayName, tabIndex, tab, tabDisplayName, defaultValue)
    addon.Settings.RegisterEntryDefault("categories.shownOnTab", category, tabIndex, defaultValue)

    if not addon.InjectOptions:TableExists("Layout.args.AdjustableCategories.args." .. category) then
        addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args", category, {
            order = OrderPP(), type = "group",
            name = categoryDisplayName,
            args = {}
        })
    end

    InjectDynamicFixedAdjustableCategoriesOptions(category)

    if not addon.InjectOptions:TableExists("Layout.args.AdjustableCategories.args." .. category .. ".args.Tabs") then
        addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args." .. category .. ".args", "Tabs", {
            order = OrderPP(), type = "header",
            name = addon.L["Tabs"]
        })
    end

    addon.InjectOptions:AddTable("Layout.args.AdjustableCategories.args." .. category .. ".args", tab, {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(),
        name = tabDisplayName,
        desc = addon.Util.L["Requires a reload"]:KAF_AddDefaultValueText("categories.shownOnTab", nil, category, tabIndex),
        get = function() return addon.Settings.GetEntry("categories.shownOnTab", category, tabIndex) end,
        set = function(_, value) addon.Settings.SetEntry("categories.shownOnTab", category, tabIndex, value) end
    })
end

-- The dropdowns' choices, each text under the number it saves (addon.Enum, Settings/Enum.lua); shown in number
-- order unless a row gives its own sorting
local enum = addon.Enum

local achievementPointsDisplays = {
    [enum.PointsFormat.Account] = addon.L["Account wide (default)"],
    [enum.PointsFormat.CharacterAndAccount] = addon.L["Character / Account wide"],
    [enum.PointsFormat.Character] = addon.L["Character only"]
}

local criteriaBehaviour = {
    [enum.CriteriaBehaviour.Overflow] = addon.L["Overflow"],
    [enum.CriteriaBehaviour.Truncate] = addon.L["Truncate"],
    [enum.CriteriaBehaviour.Flexible] = addon.L["Flexible"]
}

local guideWaypointProviders = {
    [enum.GuideWaypointProvider.Both] = addon.L["Map pin and TomTom"],
    [enum.GuideWaypointProvider.MapPin] = addon.L["Map pin"],
    [enum.GuideWaypointProvider.TomTom] = "TomTom"
}

local categoryHeaderAlignments = {
    [enum.CategoryHeaderAlignment.Left] = addon.L["Left"],
    [enum.CategoryHeaderAlignment.Center] = addon.L["Center"],
    [enum.CategoryHeaderAlignment.Right] = addon.L["Right"]
}

local guideActionStyles = {
    [enum.GuideActionStyle.Icons] = addon.L["Icons"],
    [enum.GuideActionStyle.Links] = addon.L["Text links"]
}

-- [[ The window follows its settings ]]
-- The frame work of a window setting runs on the store's change event, whoever changed the value: its row, which only
-- writes it, or a settings-profile switch, copy or reset, which fires the event of every value that differs
-- (Settings/Store.lua, After; docs/work/2026-12-05-profile-switch). Each checks that its frames exist: a switch can come
-- before Blizzard's achievement window loads, and a frame built later reads the setting when it is built.
local function OnChange(fn, ...)
    for i = 1, select("#", ...) do
        addon.Settings.OnChange((select(i, ...)), fn)
    end
end

OnChange(function()
    if addon.Settings.Get("window.movable") then
        addon.MakeWindowMovable()
    else
        addon.MakeWindowStatic()
    end
end, "window.movable")

-- Remember Position stays with its row, not the change event (Krowi, 2026-12-06): a settings-profile switch leaves the
-- window where it is. Turning it off resets the place, which is kept account-wide (RememberLastPosition in KrowiAF_SavedData,
-- Gui/Gui.lua SetFrameToLastPosition), so a switch would move it for every character and profile, and the reset loads
-- Blizzard's window when it is not loaded yet. Only the player's own click on the row does that.
local function RememberPositionSet(key, value)
    if addon.Settings.Get(key) == value then return false end
    addon.Settings.Set(key, value)
    if value then return false end
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end
    return true
end

local function AchievementWindowRememberPositionSet(_, value)
    if RememberPositionSet("window.rememberPosition.achievementWindow", value) then
        AchievementFrame:ResetPosition()
    end
end

local function CalendarRememberPositionSet(_, value)
    if RememberPositionSet("window.rememberPosition.calendar", value) then
        KrowiAF_AchievementCalendarFrame:ResetPosition()
    end
end

OnChange(function()
    if addon.Gui.SelectedTab then
        addon.Gui:SetAchievementFrameWidth()
    end
end, "window.categoriesFrameWidthOffset")

OnChange(function()
    local selectedTab = addon.Gui.SelectedTab
    if not selectedTab then
        return
    end
    addon.Gui:SetAchievementFrameWidth()
    if selectedTab.SelectedCategory and selectedTab.SelectedCategory.IsSummary then
        KrowiAF_SummaryFrame:Update()
    end
end, "window.achievementsFrameWidthOffset")

local function SetMaxNumberOfSearchPreviews()
    local numberOfSearchPreviews = options.SetMaxNumberOfSearchPreviews()
    if numberOfSearchPreviews.get() > numberOfSearchPreviews.max then
        numberOfSearchPreviews.set(nil, numberOfSearchPreviews.max)
    end
end

OnChange(function()
    SetMaxNumberOfSearchPreviews()
    if addon.Gui.SelectedTab then
        addon.Gui:SetAchievementFrameHeight()
    end
end, "window.achievementFrameHeightOffset")

local function CenterHeaderSet(_, value)
    addon.Settings.Set("window.centerHeader", value)
    addon.Gui.AchievementFrameHeader:AnchorHeader()
end

OnChange(function()
    local prevButton, nextButton = KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton, KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton
    if not prevButton or not nextButton then
        return
    end
    prevButton:Hide()
    nextButton:Hide()
    if addon.Settings.Get("window.trackBrowsingHistory") then
        prevButton:Show()
        nextButton:Show()
    end
end, "window.trackBrowsingHistory")

OnChange(function()
    if not KrowiAF_AchievementFrameCalendarButton then
        return
    end
    KrowiAF_AchievementFrameCalendarButton:SetPoint("LEFT", AchievementFrame.Header.PointBorder, "RIGHT", addon.Settings.Get("window.calendarButton.offsetX"), addon.Settings.Get("window.calendarButton.offsetY"))
end, "window.calendarButton.offsetX", "window.calendarButton.offsetY")

-- A scroll speed onto its list's scroll box and bar; frameOf() gives the list, or nil while it does not exist
local function OnWheelChange(key, frameOf)
    OnChange(function()
        local frame = frameOf()
        if not frame then
            return
        end
        local value = addon.Settings.Get(key)
        if frame.ScrollBox then
            frame.ScrollBox.wheelPanScalar = value
        end
        if frame.ScrollBar then
            frame.ScrollBar.wheelPanScalar = value
        end
    end, key)
end

OnWheelChange("searchBox.mouseWheelPanScalar", function() return KrowiAF_SearchBoxFrame and KrowiAF_SearchBoxFrame.ResultsFrame end)
OnWheelChange("summary.mouseWheelPanScalar", function() return KrowiAF_SummaryFrame and KrowiAF_SummaryFrame.AchievementsFrame end)
OnWheelChange("categories.mouseWheelPanScalar", function() return KrowiAF_CategoriesFrame end)
OnWheelChange("achievements.mouseWheelPanScalar", function() return KrowiAF_AchievementsFrame end)
OnWheelChange("calendar.mouseWheelPanScalar", function()
    return KrowiAF_AchievementCalendarFrame and KrowiAF_AchievementCalendarFrame.SideFrame.AchievementsFrame
end)

OnChange(function()
    if KrowiAF_CategoriesFrame and KrowiAF_CategoriesFrame.ScrollView then
        KrowiAF_CategoriesFrame.ScrollView:Layout()
    end
end, "categories.indentation")

OnChange(function()
    if KrowiAF_CategoriesFrame then
        KrowiAF_CategoriesFrame:Update(true)
    end
end, "categories.mergeSmallThreshold")

-- What an achievement row draws: the list again, and the summary's rows the next time it shows
local function RedrawAchievements()
    if not KrowiAF_AchievementsFrame then
        return
    end
    KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()
    KrowiAF_AchievementsFrame:ForceUpdate()
end

OnChange(RedrawAchievements, "achievements.showAllianceFactionIcon", "achievements.showHordeFactionIcon",
    "achievements.factionIconAlpha", "achievements.showTemporarilyObtainableIcon",
    "achievements.temporarilyObtainableHeaderColors", "achievements.showWarbandIcon", "achievements.warbandHeaderColor",
    "categories.mergedHeaderAlignment")

-- A guide option that changes what is drawn: an open guide panel and the achievement list (the row icon and the block
-- under the selected achievement)
OnChange(function()
    local panel = addon.Gui.Guide and addon.Gui.Guide.Panel
    if panel and panel.Frame and panel.Frame:IsShown() then
        panel:Render()
    end
    RedrawAchievements()
end, "guides.icon", "guides.expandedRow", "guides.actionStyle", "guides.waypointProvider")

local startTimeAndEndTimeDateTimeFormats, startTimeAndEndTimeDateTimeValues = {}, {}

local function AddFormat(formats, values, format)
    tinsert(formats, format)
    tinsert(values, date(format, time()))
end

local function AddStartTimeAndEndTimeFormat(format)
    AddFormat(startTimeAndEndTimeDateTimeFormats, startTimeAndEndTimeDateTimeValues, format)
end

AddStartTimeAndEndTimeFormat(addon.Settings.Declaration("tooltips.temporarilyObtainable.dateTimeFormat.startTimeAndEndTime").Default)
AddStartTimeAndEndTimeFormat(addon.L["%d/%m/%Y %I:%M %p"])
AddStartTimeAndEndTimeFormat(addon.L["%m/%d/%Y %R"])
AddStartTimeAndEndTimeFormat(addon.L["%m/%d/%Y %I:%M %p"])
AddStartTimeAndEndTimeFormat(addon.L["%Y/%m/%d %R"])
AddStartTimeAndEndTimeFormat(addon.L["%Y/%m/%d %I:%M %p"])
AddStartTimeAndEndTimeFormat(addon.L["%c"])
tinsert(startTimeAndEndTimeDateTimeValues, "Custom")
tinsert(startTimeAndEndTimeDateTimeFormats, addon.L["%m/%d/%Y %R"])

local function StartTimeAndEndTimePresetsGet()
    for i, format in next, startTimeAndEndTimeDateTimeFormats do
        if format == addon.Settings.Get("tooltips.temporarilyObtainable.dateTimeFormat.startTimeAndEndTime") then
            return i
        end
    end
    return #startTimeAndEndTimeDateTimeFormats
end

OnChange(function()
    if KrowiAF_SummaryFrame then
        KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()
    end
end, "summary.numAchievements")

-- The calendar's first weekday. A profile that never had one holds the declared -1, which a login replaces with the
-- game's (layout.PostLoad) and a settings-profile switch, copy or reset too while Blizzard_Calendar is loaded
-- (RefreshOptions), both through FixFirstWeekDay, whose write comes back here
OnChange(function()
    if KrowiAF_AchievementCalendarFrame then
        KrowiAF_AchievementCalendarFrame:Update()
    end
end, "calendar.firstWeekDay")

local windowOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Window"],
    args = {
        Movable = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Movable"],
            args = {
                SwitchMovable = addon.Settings.Row("window.movable", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(2),
                    name = addon.L["Make windows movable"],
                    desc = addon.L["Make windows movable Desc"]:KAF_AddDefaultValueText("window.movable"),
                }),
                Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(), name = ""},
                AchievementWindowRememberLastPosition = addon.Settings.Row("window.rememberPosition.achievementWindow", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(2),
                    name = addon.L["Remember frame position"]:K_ReplaceVars(addon.L["Achievement Window"]),
                    desc = addon.L["Remember frame position Desc"]:K_ReplaceVars(addon.L["Achievement Window"]):KAF_AddDefaultValueText("window.rememberPosition.achievementWindow"),
                    set = AchievementWindowRememberPositionSet
                }),
                AchievementWindowResetPosition = {
                    order = OrderPP(), type = "execute", width = AdjustedWidth(),
                    name = addon.L["Reset position"],
                    desc = addon.L["Reset position Desc"]:K_ReplaceVars(addon.L["Achievement Window"]),
                    func = function()
                        if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
                            C_AddOns.LoadAddOn("Blizzard_AchievementUI")
                        end
                        AchievementFrame:ResetPosition()
                    end
                },
                CalendarRememberLastPosition = addon.Settings.Row("window.rememberPosition.calendar", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(2),
                    name = addon.L["Remember frame position"]:K_ReplaceVars(addon.L["Achievement Calendar"]),
                    desc = addon.L["Remember frame position Desc"]:K_ReplaceVars(addon.L["Achievement Calendar"]):KAF_AddDefaultValueText("window.rememberPosition.calendar"),
                    set = CalendarRememberPositionSet
                }),
                CalendarResetPosition = {
                    order = OrderPP(), type = "execute", width = AdjustedWidth(),
                    name = addon.L["Reset position"],
                    desc = addon.L["Reset position Desc"]:K_ReplaceVars(addon.L["Achievement Calendar"]),
                    func = function()
                        if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
                            C_AddOns.LoadAddOn("Blizzard_AchievementUI")
                        end
                        KrowiAF_AchievementCalendarFrame:ResetPosition()
                    end
                }
            }
        },
        Offsets = {
            order = OrderPP(), type = "group",
            name = addon.L["Offsets"],
            inline = true,
            args = {
                CategoriesFrameWidth = addon.Settings.Row("window.categoriesFrameWidthOffset", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Categories width offset"],
                    desc = addon.L["Categories width offset Desc"]:KAF_InjectAddonName():K_ReplaceVars(string.format(addon.Util.Colors.Yellow, addon.L["Expansions"])):KAF_AddDefaultValueText("window.categoriesFrameWidthOffset"),
                }),
                AchievementsFrameWidth = addon.Settings.Row("window.achievementsFrameWidthOffset", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Achievements width offset"],
                    desc = addon.L["Achievements width offset Desc"]:KAF_InjectAddonName():K_ReplaceVars(string.format(addon.Util.Colors.Yellow, addon.L["Expansions"])):KAF_AddDefaultValueText("window.achievementsFrameWidthOffset"),
                }),
                AchievementFrameHeight = addon.Settings.Row("window.achievementFrameHeightOffset", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Achievement window height offset"],
                    desc = addon.L["Achievement window height offset Desc"]:KAF_InjectAddonName():K_ReplaceVars(string.format(addon.Util.Colors.Yellow, addon.L["Expansions"])):KAF_AddDefaultValueText("window.achievementFrameHeightOffset"):K_AddReloadRequired(),
                })
            }
        }
    }
}

local tabsOptions = {
    order = OrderPP(), type = "group", childGroups = "tab",
    name = addon.L["Tabs"],
    args = {
        General = {
            order = OrderPP(), type = "group",
            name = addon.Util.L["General"],
            args = {
                General = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.Util.L["General"],
                    args = {
                        Spacing = addon.Settings.Row("tabs.spacing", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                            name = addon.L["Spacing"],
                            desc = addon.L["Spacing Desc"]:KAF_AddDefaultValueText("tabs.spacing"),
                            set = function (_, value)
                                addon.Settings.Set("tabs.spacing", value)
                                addon.Gui:ShowHideTabs()
                            end
                        })
                    }
                }
            }
        },
        Order = {
            order = OrderPP(), type = "group",
            name = addon.L["Order"],
            args = {
                Order = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Order"],
                    args = { --[[ Dynamically build via KrowiAF_RegisterTabOptions ]] }
                },
            }
        },
        Show = {
            order = OrderPP(), type = "group",
            name = addon.L["Show"],
            args = {
                Show = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Show"],
                    args = { --[[ Dynamically build via KrowiAF_RegisterTabOptions ]] }
                },
            }
        }
    }
}

local headerOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Header"],
    args = {
        General = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.Util.L["General"],
            args = {
                CenterHeader = addon.Settings.Row("window.centerHeader", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.45),
                    name = addon.L["Center header"],
                    desc = addon.L["Center header Desc"]:KAF_AddDefaultValueText("window.centerHeader"),
                    set = CenterHeaderSet
                }),
                AchievementPointsFormat = addon.Settings.Row("window.pointsFormat", {
                    order = OrderPP(), type = "select", width = AdjustedWidth(1.45),
                    name = addon.L["Achievement Points"] .. " - " .. addon.L["Format"],
                    desc = (""):KAF_AddDefaultValueText("window.pointsFormat", achievementPointsDisplays),
                    values = achievementPointsDisplays,
                    set = function (_, value) addon.Settings.Set("window.pointsFormat", value); end
                })
            }
        },
        BrowserHistory = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Achievement browsing history"],
            args = {
                Track = addon.Settings.Row("window.trackBrowsingHistory", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.45),
                    name = addon.L["Track achievement browsing history"],
                    desc = addon.L["Track achievement browsing history Desc"]:KAF_AddDefaultValueText("window.trackBrowsingHistory"),
                })
            }
        },
        CalendarButton = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Calendar button"],
            args = {
                OffsetX = addon.Settings.Row("window.calendarButton.offsetX", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.45),
                    name = addon.L["Horizontal position"],
                    desc = addon.L["Calendar button horizontal position Desc"]:K_ReplaceVars(addon.L["Calendar button"]):KAF_AddDefaultValueText("window.calendarButton.offsetX"),
                }),
                OffsetY = addon.Settings.Row("window.calendarButton.offsetY", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.45),
                    name = addon.L["Vertical position"],
                    desc = addon.L["Calendar button vertical position Desc"]:K_ReplaceVars(addon.L["Calendar button"]):KAF_AddDefaultValueText("window.calendarButton.offsetY"),
                })
            }
        },
        Tooltip = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Tooltip"],
            args = {
                AlwaysShowRealm = addon.Settings.Row("tooltips.points.alwaysShowRealm", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.45),
                    name = addon.L["Always show realm"],
                    desc = addon.L["Always show realm Desc"]:KAF_AddDefaultValueText("tooltips.points.alwaysShowRealm"),
                }),
                ShowFaction = addon.Settings.Row("tooltips.points.showFaction", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.45),
                    name = addon.L["Show faction icon"],
                    desc = addon.L["Show faction icon Desc"]:KAF_AddDefaultValueText("tooltips.points.showFaction"),
                }),
                MaxNumCharacters = addon.Settings.Row("tooltips.points.maxNumCharacters", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.45),
                    name = addon.L["Maximum number of characters"],
                    desc = addon.L["Maximum number of characters Desc"]:KAF_AddDefaultValueText("tooltips.points.maxNumCharacters"),
                }),
                KeepCurrentCharacter = addon.Settings.Row("tooltips.points.keepCurrentCharacter", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.45),
                    name = addon.L["Keep current character"],
                    desc = addon.L["Keep current character Desc"]:K_ReplaceVars(addon.L["Maximum number of characters"]):KAF_AddDefaultValueText("tooltips.points.keepCurrentCharacter"),
                }),
                SortPriority = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Sort priority"],
                    args = { --[[ Dynamically build via addon.Gui.AchievementFrameHeader.InjectDynamicOptions ]] }
                }
            }
        }
    }
}

local searchOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Search"],
    args = {
        SearchField = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Search field"],
            args = {
                ClearOnRightClick = addon.Settings.Row("searchBox.clearOnRightClick", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Clear search field on Right Click"],
                    desc = addon.L["Clear search field on Right Click Desc"]:KAF_AddDefaultValueText("searchBox.clearOnRightClick"),
                }),
                ExcludeExcluded = addon.Settings.Row("searchBox.excludeExcluded", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Exclude Excluded achievements"],
                    desc = addon.L["Exclude Excluded achievements Desc"]:KAF_AddDefaultValueText("searchBox.excludeExcluded"),
                }),
                OnlySearchFiltered = addon.Settings.Row("searchBox.onlySearchFiltered", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Only search filtered achievements"],
                    desc = addon.L["Only search filtered achievements Desc"]:KAF_AddDefaultValueText("searchBox.onlySearchFiltered"),
                }),
                Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.5), name = ""},
                MinimumCharactersToSearch = addon.Settings.Row("searchBox.minimumCharactersToSearch", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Minimum characters to search"],
                    desc = addon.L["Minimum characters to search Desc"]:KAF_AddDefaultValueText("searchBox.minimumCharactersToSearch"),
                })
            }
        },
        SearchPreview = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Search preview"],
            args = {
                NumberOfSearchPreviews = addon.Settings.Row("searchBox.numberOfSearchPreviews", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Number of search previews"],
                    desc = addon.L["Number of search previews Desc"]:KAF_AddDefaultValueText("searchBox.numberOfSearchPreviews"):K_AddReloadRequired(),
                    min = 1, max = 1000, step = 1, -- max set via PostLoad
                }),
                Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.5), name = ""},
                ShowAllResultsInCategory = addon.Settings.Row("searchBox.showAllResultsInCategory", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Show All Results in Category"],
                    desc = addon.L["Show All Results in Category Desc"]:KAF_AddDefaultValueText("searchBox.showAllResultsInCategory"),
                }),
            }
        },
        MouseWheelPanScalar = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Mouse Wheel Scroll Speed"],
            args = {
                MouseWheelPanScalar = addon.Settings.Row("searchBox.mouseWheelPanScalar", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Mouse Wheel Scroll Speed"],
                    desc = addon.L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(addon.L["Achievements"]):KAF_AddDefaultValueText("searchBox.mouseWheelPanScalar"),
                })
            }
        },
    }
}

local summaryOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Summary"],
    args = {
        Summary = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Summary"],
            args = {
                AutoNumAchievements = addon.Settings.Row("summary.autoNumAchievements", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Auto number of summary achievements"],
                    desc = addon.L["Auto number of summary achievements Desc"]:KAF_AddDefaultValueText("summary.autoNumAchievements"),
                }),
                NumAchievements = addon.Settings.Row("summary.numAchievements", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Number of summary achievements"],
                    desc = addon.L["Number of summary achievements Desc"]:KAF_AddDefaultValueText("summary.numAchievements"),
                    disabled = function() return addon.Settings.Get("summary.autoNumAchievements") end
                })
            }
        },
        MouseWheelPanScalar = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Mouse Wheel Scroll Speed"],
            args = {
                MouseWheelPanScalar = addon.Settings.Row("summary.mouseWheelPanScalar", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Mouse Wheel Scroll Speed"],
                    desc = addon.L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(addon.L["Achievements"]):KAF_AddDefaultValueText("summary.mouseWheelPanScalar"),
                })
            }
        }
    }
}

local categoriesOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Categories"],
    args = {
        Indentation = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Indentation"],
            args = {
                Indentation = addon.Settings.Row("categories.indentation", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Indentation"],
                    desc = addon.L["Indentation Desc"]:KAF_AddDefaultValueText("categories.indentation"),
                })
            }
        },
        MouseWheelPanScalar = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Mouse Wheel Scroll Speed"],
            args = {
                MouseWheelPanScalar = addon.Settings.Row("categories.mouseWheelPanScalar", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Mouse Wheel Scroll Speed"],
                    desc = addon.L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(addon.L["Categories"]):KAF_AddDefaultValueText("categories.mouseWheelPanScalar"),
                })
            }
        },
        Tooltip = {
            order = OrderPP(), type = "group",
            name = addon.L["Tooltip"],
            inline = true,
            args = {
                ShowNotObtainable = addon.Settings.Row("categories.tooltip.showNotObtainable", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Show Not Obtainable"]:K_ReplaceVars(addon.L["Not Obtainable"]),
                    desc = addon.L["Show Not Obtainable Desc"]:K_ReplaceVars(addon.L["Not Obtainable"]):KAF_AddDefaultValueText("categories.tooltip.showNotObtainable"),
                })
            }
        },
        Merge = {
            order = OrderPP(), type = "group",
            name = addon.L["Merge Small Categories"],
            inline = true,
            args = {
                MergeSmallCategoriesThreshold = addon.Settings.Row("categories.mergeSmallThreshold", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Merge small categories threshold"],
                    desc = addon.L["Merge small categories threshold Desc"]:KAF_AddDefaultValueText("categories.mergeSmallThreshold"),
                }),
                MergedHeaderAlignment = addon.Settings.Row("categories.mergedHeaderAlignment", {
                    order = OrderPP(), type = "select", width = AdjustedWidth(1.5),
                    name = addon.L["Merged Category Header Alignment"],
                    desc = addon.L["Merged Category Header Alignment Desc"]:KAF_AddDefaultValueText("categories.mergedHeaderAlignment", categoryHeaderAlignments),
                    values = categoryHeaderAlignments,
                    disabled = function() return not addon.Gui.AchievementsFrameHeader.CanAlign() end
                })
            }
        }
    }
}

local adjustableCategoriesOptions = {
    order = OrderPP(), type = "group", childGroups = "tab",
    name = addon.L["Adjustable Categories"],
    args = { --[[ Dynamically build via InjectDynamicAdjustableCategoryOptions ]] }
}

local achievementsOptions = {
    order = OrderPP(), type = "group", childGroups = "tab",
    name = addon.L["Achievements"],
    args = {
        Style = {
            order = OrderPP(), type = "group",
            name = addon.L["Style"],
            args = {
                Style = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Style"],
                    args = {
                        CompactAchievements = addon.Settings.Row("achievements.compact", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Compact Achievements"],
                            desc = addon.L["Compact Achievements Desc"]:KAF_AddDefaultValueText("achievements.compact"):K_AddReloadRequired(),
                        }),
                        CenterHeader = addon.Settings.Row("achievements.centerHeader", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Center Header"],
                            desc = addon.L["Center Header Desc"]:KAF_AddDefaultValueText("achievements.centerHeader"):K_AddReloadRequired(),
                        }),
                        HideDateCompleted = addon.Settings.Row("achievements.hideDateCompleted", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Hide Date Completed"],
                            desc = addon.L["Hide Date Completed Desc"]:KAF_AddDefaultValueText("achievements.hideDateCompleted"):K_AddReloadRequired(),
                        }),
                        -- ShowOtherFactionWarbandAsCompleted = {
                        --     order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                        --     name = addon.L["Show Other Faction Warband as Completed"],
                        --     desc = function() return addon.L["Show Other Faction Warband as Completed Desc"]:K_ReplaceVars{
                        --             hordeIntro = addon.GetAchievmentName(12555),
                        --             allianceIntro = addon.GetAchievmentName(12582),
                        --             warStories = addon.GetAchievmentName(40955),
                        --         }:KAF_AddDefaultValueText("Achievements.ShowOtherFactionWarbandAsCompleted")
                        --     end,
                        --     get = function() return addon.Options.db.profile.Achievements.ShowOtherFactionWarbandAsCompleted; end,
                        --     set = function(_, value) addon.Options.db.profile.Achievements.ShowOtherFactionWarbandAsCompleted = value; end,
                        -- },
                        Blank0 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.35), name = ""},
                        ShowAllianceFactionIcon = addon.Settings.Row("achievements.showAllianceFactionIcon", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Faction Faction Icon"]:K_ReplaceVars(addon.L["Alliance"]),
                            desc = addon.L["Show Faction Faction Icon Desc"]:K_ReplaceVars(addon.L["Alliance"]):KAF_AddDefaultValueText("achievements.showAllianceFactionIcon"),
                        }),
                        ShowHordeFactionIcon = addon.Settings.Row("achievements.showHordeFactionIcon", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Faction Faction Icon"]:K_ReplaceVars(addon.L["Horde"]),
                            desc = addon.L["Show Faction Faction Icon Desc"]:K_ReplaceVars(addon.L["Horde"]):KAF_AddDefaultValueText("achievements.showHordeFactionIcon"),
                        }),
                        FactionIconAlpha = addon.Settings.Row("achievements.factionIconAlpha", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Faction Icon Transparency"],
                            desc = addon.L["Faction Icon Transparency Desc"]:KAF_AddDefaultValueText("achievements.factionIconAlpha"),
                            disabled = function() return not addon.Settings.Get("achievements.showAllianceFactionIcon") and not addon.Settings.Get("achievements.showHordeFactionIcon"); end
                        }),
                        Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.35), name = ""},
                        ShowTemporarilyObtainableIcon = addon.Settings.Row("achievements.showTemporarilyObtainableIcon", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Temporarily obtainable Icon"]:K_ReplaceVars(addon.L["Temporarily obtainable"]),
                            desc = addon.L["Show Temporarily obtainable Icon Desc"]:K_ReplaceVars(addon.L["Temporarily obtainable"]):KAF_AddDefaultValueText("achievements.showTemporarilyObtainableIcon"),
                        }),
                        TemporarilyObtainableHeaderColors = addon.Settings.Row("achievements.temporarilyObtainableHeaderColors", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Temporarily obtainable Header Colors"]:K_ReplaceVars(addon.L["Temporarily obtainable"]),
                            desc = addon.L["Temporarily obtainable Header Colors Desc"]:KAF_AddDefaultValueText("achievements.temporarilyObtainableHeaderColors"),
                        }),
                        ShowWarbandIcon = addon.Settings.Row("achievements.showWarbandIcon", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Warband Icon"]:K_ReplaceVars(addon.L["Warband"]),
                            desc = addon.L["Show Warband Icon Desc"]:K_ReplaceVars(addon.L["Warband"]):KAF_AddDefaultValueText("achievements.showWarbandIcon"),
                        }),
                        WarbandHeaderColor = addon.Settings.Row("achievements.warbandHeaderColor", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Warband Header Color"]:K_ReplaceVars(addon.L["Warband"]),
                            desc = addon.L["Warband Header Color Desc"]:K_ReplaceVars(addon.L["Show Warband Icon"]:K_ReplaceVars(addon.L["Warband"])):KAF_AddDefaultValueText("achievements.warbandHeaderColor"),
                        }),
                        Guide = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Guide"]
                        },
                        GuideTooltip = addon.Settings.Row("guides.tooltip", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Guide in Tooltip"],
                            desc = addon.L["Show Guide in Tooltip Desc"]:KAF_AddDefaultValueText("guides.tooltip"),
                        }),
                        GuideRightClickMenu = addon.Settings.Row("guides.rightClickMenu", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Guide in Right Click Menu"],
                            desc = addon.L["Show Guide in Right Click Menu Desc"]:KAF_AddDefaultValueText("guides.rightClickMenu"),
                        }),
                        GuideIcon = addon.Settings.Row("guides.icon", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Guide Icon"],
                            desc = addon.L["Show Guide Icon Desc"]:KAF_AddDefaultValueText("guides.icon"),
                        }),
                        GuideMouseoverShow = addon.Settings.Row("guides.mouseoverShow", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Guide on Mouseover"],
                            desc = addon.L["Show Guide on Mouseover Desc"]:KAF_AddDefaultValueText("guides.mouseoverShow"),
                            disabled = function() return not addon.Settings.Get("guides.icon") end
                        }),
                        GuideExpandedRow = addon.Settings.Row("guides.expandedRow", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Guide in Expanded Achievement"],
                            desc = addon.L["Show Guide in Expanded Achievement Desc"]:KAF_AddDefaultValueText("guides.expandedRow"),
                        }),
                        GuideActionStyle = addon.Settings.Row("guides.actionStyle", {
                            order = OrderPP(), type = "select", width = AdjustedWidth(1.35),
                            name = addon.L["Guide Action Style"],
                            desc = addon.L["Guide Action Style Desc"]:KAF_AddDefaultValueText("guides.actionStyle", guideActionStyles),
                            values = guideActionStyles,
                        }),
                        GuideWaypointProvider = addon.Settings.Row("guides.waypointProvider", {
                            order = OrderPP(), type = "select", width = AdjustedWidth(1.35),
                            name = addon.L["Guide Waypoint"],
                            desc = addon.L["Guide Waypoint Desc"]:KAF_AddDefaultValueText("guides.waypointProvider", guideWaypointProviders),
                            values = guideWaypointProviders,
                        }),
                        Objectives = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Objectives"]
                        },
                        ForceTwoColumns = addon.Settings.Row("achievements.objectives.forceTwoColumns", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Force two columns"],
                            desc = addon.L["Force two columns Desc"]:KAF_AddDefaultValueText("achievements.objectives.forceTwoColumns"),
                        }),
                        ForceTwoColumnsThreshold = addon.Settings.Row("achievements.objectives.forceTwoColumnsThreshold", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Force two columns threshold"],
                            desc = addon.L["Force two columns threshold Desc"]:KAF_AddDefaultValueText("achievements.objectives.forceTwoColumnsThreshold"),
                            disabled = function() return not addon.Settings.Get("achievements.objectives.forceTwoColumns"); end
                        }),
                        CriteriaBehaviour = addon.Settings.Row("achievements.objectives.criteriaBehaviour", {
                            order = OrderPP(), type = "select", style = "radio",
                            name = addon.L["Criteria Behaviour"],
                            desc = addon.L["Criteria Behaviour Desc"]:K_ReplaceVars{
                                overflow = addon.L["Overflow"],
                                truncate = addon.L["Truncate"],
                                flexible = addon.L["Flexible"]
                            }:KAF_AddDefaultValueText("achievements.objectives.criteriaBehaviour", criteriaBehaviour),
                            values = criteriaBehaviour,
                            set = function (_, value) addon.Settings.Set("achievements.objectives.criteriaBehaviour", value); end
                        })
                    }
                },
                MouseWheelPanScalar = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Mouse Wheel Scroll Speed"],
                    args = {
                        MouseWheelPanScalar = addon.Settings.Row("achievements.mouseWheelPanScalar", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                            name = addon.L["Mouse Wheel Scroll Speed"],
                            desc = addon.L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(addon.L["Achievements"]):KAF_AddDefaultValueText("achievements.mouseWheelPanScalar"),
                        })
                    }
                },
                TabPriority = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Tab Priority"],
                    args = {
                        EnableTabPriority = addon.Settings.Row("window.tabPriority.enabled", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Enable Tab Priority"],
                            desc = addon.L["Enable Tab Priority Desc"]:KAF_AddDefaultValueText("window.tabPriority.enabled"),
                        }),
                        TabPriority = addon.Settings.Row("window.tabPriority.tab", {
                            order = OrderPP(), type = "select", width = AdjustedWidth(1.5),
                            name = addon.L["Tab Priority"],
                            desc = function() return addon.L["Tab Priority Desc"]:K_ReplaceVars(addon.L["Achievements"]):KAF_AddDefaultValueText("window.tabPriority.tab", addon.SavedVariables.SavedData.Get("TabKeys")) end,
                            values = function() return addon.SavedVariables.SavedData.Get("TabKeys"); end,
                            set = function (_, value) addon.Settings.Set("window.tabPriority.tab", value); end
                        })
                    }
                }
            }
        },
        Tooltip = {
            order = OrderPP(), type = "group",
            name = addon.L["Tooltip"],
            args = {
                Tooltip = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Tooltip"],
                    args = {
                        EarnedBy = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Earned By"] .. " / " .. addon.L["Not Earned By"]
                        },
                        EarnedByCharacters = addon.Settings.Row("tooltips.earnedBy.characters", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Number of Earned By characters"]:K_ReplaceVars(addon.L["Earned By"]),
                            desc = addon.L["Number of Earned By characters Desc"]:KAF_AddDefaultValueText("tooltips.earnedBy.characters"),
                        }),
                        EarnedByNotCharacters = addon.Settings.Row("tooltips.earnedBy.notCharacters", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Number of Not Earned By characters"]:K_ReplaceVars(addon.L["Not Earned By"]),
                            desc = addon.L["Number of Not Earned By characters Desc"]:KAF_AddDefaultValueText("tooltips.earnedBy.notCharacters"),
                            set = function(_, value)addon.Settings.Set("tooltips.earnedBy.notCharacters", value);end
                        }),
                        EarnedByAlwaysShowRealm = addon.Settings.Row("tooltips.earnedBy.alwaysShowRealm", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Always show realm"],
                            desc = addon.L["Always show realm Desc"]:KAF_AddDefaultValueText("tooltips.earnedBy.alwaysShowRealm"),
                        }),
                        Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.35), name = ""},
                        HideNotEarnedByIfEarnedByCurrentCharacter = addon.Settings.Row("tooltips.earnedBy.hideNotEarnedByIfEarnedByCurrentCharacter", {
                            order = OrderPP(), type = "toggle", width = "full",
                            name = addon.L["Hide Not Earned By if current character earned the achievement"]:K_ReplaceVars(addon.L["Not Earned By"]),
                            desc = addon.L["Hide Not Earned By if current character earned the achievement Desc"]:K_ReplaceVars{
                                notEarnedBy = addon.L["Not Earned By"],
                                earnedBy = addon.L["Earned By"]
                            }:KAF_AddDefaultValueText("tooltips.earnedBy.hideNotEarnedByIfEarnedByCurrentCharacter"),
                        }),
                        AddedInVersion = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Added in version"]
                        },
                        ShowAddedInVersion = addon.Settings.Row("tooltips.showAddedInVersion", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Added in version"]:K_ReplaceVars(addon.L["Added in version"]),
                            desc = addon.L["Show Added in version Desc"]:K_ReplaceVars(addon.L["Added in version"]):KAF_AddDefaultValueText("tooltips.showAddedInVersion"),
                        }),
                        Rewards = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Rewards"]
                        },
                        ShowRewards = addon.Settings.Row("tooltips.showRewards", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Rewards"]:K_ReplaceVars(addon.L["Rewards"]),
                            desc = addon.L["Show Rewards Desc"]:K_ReplaceVars(addon.L["Rewards"]):KAF_AddDefaultValueText("tooltips.showRewards"),
                        }),
                        PartOfAChain = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Part of a chain"]
                        },
                        ShowPartOfAChain = addon.Settings.Row("tooltips.showPartOfAChain", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Part of a chain"]:K_ReplaceVars(addon.L["Part of a chain"]),
                            desc = addon.L["Show Part of a chain Desc"]:K_ReplaceVars(addon.L["Part of a chain"]):KAF_AddDefaultValueText("tooltips.showPartOfAChain"),
                        }),
                        ShowCurrentCharacterIconsPartOfAChain = addon.Settings.Row("tooltips.showCurrentCharacterIconsPartOfAChain", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show current character icons"],
                            desc = addon.L["Show current character icons Desc"]:K_ReplaceVars{
                                partOfAChain = addon.L["Part of a chain"],
                                requiredFor = addon.L["Required for"]
                            }:KAF_AddDefaultValueText("tooltips.showCurrentCharacterIconsPartOfAChain"),
                            disabled = function() return not addon.Settings.Get("tooltips.showPartOfAChain"); end
                        }),
                        RequiredFor = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Required for"]
                        },
                        ShowRequiredFor = addon.Settings.Row("tooltips.showRequiredFor", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Required for"]:K_ReplaceVars(addon.L["Required for"]),
                            desc = addon.L["Show Required for Desc"]:K_ReplaceVars(addon.L["Required for"]):KAF_AddDefaultValueText("tooltips.showRequiredFor"),
                        }),
                        ShowCurrentCharacterIconsRequiredFor = addon.Settings.Row("tooltips.showCurrentCharacterIconsRequiredFor", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show current character icons"],
                            desc = addon.L["Show current character icons Desc"]:K_ReplaceVars{
                                partOfAChain = addon.L["Part of a chain"],
                                requiredFor = addon.L["Required for"]
                            }:KAF_AddDefaultValueText("tooltips.showCurrentCharacterIconsRequiredFor"),
                            disabled = function() return not addon.Settings.Get("tooltips.showRequiredFor"); end
                        }),
                        OtherFaction = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Other faction"]
                        },
                        ShowOtherFaction = addon.Settings.Row("tooltips.showOtherFaction", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Other faction"]:K_ReplaceVars(addon.L["Other faction"]),
                            desc = addon.L["Show Other faction Desc"]:K_ReplaceVars(addon.L["Other faction"]):KAF_AddDefaultValueText("tooltips.showOtherFaction"),
                        }),
                        ObjectivesProgress = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Objectives progress"]
                        },
                        ObjectivesProgressShow = addon.Settings.Row("tooltips.objectivesProgress.show", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Objectives progress"]:K_ReplaceVars(addon.L["Objectives progress"]),
                            desc = addon.L["Show Objectives progress Desc"]:K_ReplaceVars(addon.L["Objectives progress"]):KAF_AddDefaultValueText("tooltips.objectivesProgress.show"),
                        }),
                        ObjectivesProgressShowWhenAchievementCompleted = addon.Settings.Row("tooltips.objectivesProgress.showWhenAchievementCompleted", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["When achievement completed"]:K_ReplaceVars(addon.L["Objectives progress"]),
                            desc = addon.L["When achievement completed Desc"]:K_ReplaceVars(addon.L["Objectives progress"]):KAF_AddDefaultValueText("tooltips.objectivesProgress.showWhenAchievementCompleted"),
                            disabled = function() return not addon.Settings.Get("tooltips.objectivesProgress.show"); end
                        }),
                        ObjectivesProgressSecondColumnThreshold = addon.Settings.Row("tooltips.objectivesProgress.secondColumnThreshold", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Second column threshold"],
                            desc = addon.L["Second column threshold Desc"]:KAF_AddDefaultValueText("tooltips.objectivesProgress.secondColumnThreshold"),
                            disabled = function() return not addon.Settings.Get("tooltips.objectivesProgress.show"); end
                        }),
                        MostProgress = {
                            order = OrderPP(), type = "header",
                            name = addon.L["Most progress"]
                        },
                        MostProgressAlwaysShowRealm = addon.Settings.Row("tooltips.mostProgress.alwaysShowRealm", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Always show realm"],
                            desc = addon.L["Always show realm Desc"]:KAF_AddDefaultValueText("tooltips.mostProgress.alwaysShowRealm"),
                        }),
                        MostProgressCharacters = addon.Settings.Row("tooltips.mostProgress.characters", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Number of Most progress characters"]:K_ReplaceVars(addon.L["Most progress"]),
                            desc = addon.L["Number of Most progress characters Desc"]:KAF_AddDefaultValueText("tooltips.mostProgress.characters"),
                        })
                    }
                }
            }
        },
        TemporarilyObtainable = {
            order = OrderPP(), type = "group",
            name = addon.L["Tooltip"] .. " - " .. addon.L["Temporarily obtainable"],
            args = {
                TemporarilyObtainable = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Tooltip"] .. " - " .. addon.L["Temporarily obtainable"],
                    args = {
                        Show = addon.Settings.Row("tooltips.temporarilyObtainable.show", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Temporarily obtainable"]:K_ReplaceVars(addon.L["Temporarily obtainable"]),
                            desc = addon.L["Show Temporarily obtainable Desc"]:K_ReplaceVars(addon.L["Temporarily obtainable"]):KAF_AddDefaultValueText("tooltips.temporarilyObtainable.show"),
                        }),
                        ShowDateTime = addon.Settings.Row("tooltips.temporarilyObtainable.showDateTime", {
                            order = OrderPP(), type = "toggle", width = AdjustedWidth(1.35),
                            name = addon.L["Show Start Time & End Time"]:K_ReplaceVars{
                                startTime = addon.L["Start Time"],
                                endTime = addon.L["End Time"]
                            },
                            desc = addon.L["Show Start Time & End Time Desc"]:K_ReplaceVars{
                                startTime = addon.L["Start Time"],
                                endTime = addon.L["End Time"],
                                temporarilyObtainable = addon.L["Temporarily obtainable"]
                            }:KAF_AddDefaultValueText("tooltips.temporarilyObtainable.showDateTime"),
                            disabled = function() return not addon.Settings.Get("tooltips.temporarilyObtainable.show") end
                        }),
                        EarnedByCharacters = addon.Settings.Row("tooltips.temporarilyObtainable.numberOfLines", {
                            order = OrderPP(), type = "range", width = AdjustedWidth(1.35),
                            name = addon.L["Number of lines"],
                            desc = addon.L["Number of Temporarily obtainable lines Desc"]:K_ReplaceVars(addon.L["Temporarily obtainable"]):KAF_AddDefaultValueText("tooltips.temporarilyObtainable.numberOfLines"),
                        }),
                    }
                },
                StartTimeAndEndTime = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Start Time"] .. " & " .. addon.L["End Time"],
                    args = {
                        Presets = {
                            order = OrderPP(), type = "select", width = AdjustedWidth(1.35),
                            name = addon.L["Presets"],
                            values = startTimeAndEndTimeDateTimeValues,
                            get = StartTimeAndEndTimePresetsGet,
                            set = function(_, value)
                                local custom = addon.Options.Registry.Get(addon.Metadata.Prefix .. "_Layout").args.Achievements.args.TemporarilyObtainable.args.StartTimeAndEndTime.args.Custom
                                custom.set(nil, startTimeAndEndTimeDateTimeFormats[value])
                            end
                        },
                        Custom = addon.Settings.Row("tooltips.temporarilyObtainable.dateTimeFormat.startTimeAndEndTime", {
                            order = OrderPP(), type = "input", width = AdjustedWidth(1.35),
                            name = addon.L["Custom"],
                        })
                    }
                },
                DateTimeFormattingGuideLine = {
                    order = OrderPP(), type = "group", inline = true,
                    name = addon.L["Date and Time formatting guide"],
                    args = {
                        DateTimeFormattingGuide = {
                            order = OrderPP(), type = "description",
                            name = addon.L["Date and Time formatting guide Desc"]:K_ReplaceVars {
                                addon.L["Date and Time formatting guide Desc"],
                                a = string.format(addon.Util.Colors.Yellow, "%a"),
                                A = string.format(addon.Util.Colors.Yellow, "%A"),
                                b = string.format(addon.Util.Colors.Yellow, "%b"),
                                B = string.format(addon.Util.Colors.Yellow, "%B"),
                                c = string.format(addon.Util.Colors.Yellow, "%c"),
                                C = string.format(addon.Util.Colors.Yellow, "%C"),
                                d = string.format(addon.Util.Colors.Yellow, "%d"),
                                D = string.format(addon.Util.Colors.Yellow, "%D"),
                                e = string.format(addon.Util.Colors.Yellow, "%e"),
                                H = string.format(addon.Util.Colors.Yellow, "%H"),
                                I = string.format(addon.Util.Colors.Yellow, "%I"),
                                j = string.format(addon.Util.Colors.Yellow, "%j"),
                                k = string.format(addon.Util.Colors.Yellow, "%k"),
                                l = string.format(addon.Util.Colors.Yellow, "%l"),
                                m = string.format(addon.Util.Colors.Yellow, "%m"),
                                M = string.format(addon.Util.Colors.Yellow, "%M"),
                                p = string.format(addon.Util.Colors.Yellow, "%p"),
                                P = string.format(addon.Util.Colors.Yellow, "%P"),
                                R = string.format(addon.Util.Colors.Yellow, "%R"),
                                s = string.format(addon.Util.Colors.Yellow, "%s"),
                                S = string.format(addon.Util.Colors.Yellow, "%S"),
                                u = string.format(addon.Util.Colors.Yellow, "%u"),
                                U = string.format(addon.Util.Colors.Yellow, "%U"),
                                w = string.format(addon.Util.Colors.Yellow, "%w"),
                                W = string.format(addon.Util.Colors.Yellow, "%W"),
                                x = string.format(addon.Util.Colors.Yellow, "%x"),
                                X = string.format(addon.Util.Colors.Yellow, "%X"),
                                y = string.format(addon.Util.Colors.Yellow, "%y"),
                                Y = string.format(addon.Util.Colors.Yellow, "%Y"),
                                z = string.format(addon.Util.Colors.Yellow, "%z"),
                                Z = string.format(addon.Util.Colors.Yellow, "%Z")
                            }
                        }
                    }
                }
            }
        }
    }
}

local calendarOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Calendar"],
    args = {
        General = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.Util.L["General"],
            args = {
                LockAchievementMonth = addon.Settings.Row("calendar.lockAchievementMonth", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Lock month when closed by achievement"],
                    desc = addon.L["Lock month when closed by achievement Desc"]:KAF_AddDefaultValueText("calendar.lockAchievementMonth"),
                }),
                Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.5), name = ""},
                LockMonth = addon.Settings.Row("calendar.lockMonth", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Lock month"],
                    desc = addon.L["Lock month Desc"]:KAF_AddDefaultValueText("calendar.lockMonth"),
                })
            }
        },
        Weekdays = {
            order = OrderPP(), type = "group",
            name = addon.L["Weekdays"],
            inline = true,
            args = {
                FirstDayOfTheWeek = addon.Settings.Row("calendar.firstWeekDay", {
                    order = OrderPP(), type = "select", width = AdjustedWidth(1.5),
                    name = addon.L["First day of the week"],
                    desc = addon.L["First day of the week Desc"],
                    values = CALENDAR_WEEKDAY_NAMES
                })
            }
        },
        SideFrameMouseWheelPanScalar = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Side Window"] .. " " .. addon.L["Mouse Wheel Scroll Speed"],
            args = {
                MouseWheelPanScalar = addon.Settings.Row("calendar.mouseWheelPanScalar", {
                    order = OrderPP(), type = "range", width = AdjustedWidth(1.5),
                    name = addon.L["Mouse Wheel Scroll Speed"],
                    desc = addon.L["Mouse Wheel Scroll Speed Desc"]:K_ReplaceVars(addon.L["Achievements"]):KAF_AddDefaultValueText("calendar.mouseWheelPanScalar"),
                })
            }
        }
    }
}

local criteriaOptions = {
    order = OrderPP(), type = "group",
    name = addon.L["Criteria"],
    args = {
        Tooltip = {
            order = OrderPP(), type = "group", inline = true,
            name = addon.L["Tooltip"],
            args = {
                ShowCriteria = addon.Settings.Row("unitTooltips.criteria.show", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Show Criteria"],
                    desc = function() return addon.L["Show Criteria Desc"]:K_ReplaceVars{
                        criteria = (GetAchievementCriteriaInfo(1206, 1)),
                        achievement = addon.GetAchievmentName(1206)
                    }:KAF_AddDefaultValueText("unitTooltips.criteria.show"); end,
                }),
                Blank1 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.5), name = ""},
                ShowCriteriaIf = {
                    order = OrderPP(), type = "header",
                    name = addon.L["Show Criteria If"]
                },
                ShowCriteriaIfAchievementIsCompleted = addon.Settings.Row("unitTooltips.criteria.showIf.achievementIsCompleted", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Achievement is Completed"],
                    desc = addon.L["Achievement is Completed Desc"]:KAF_AddDefaultValueText("unitTooltips.criteria.showIf.achievementIsCompleted"),
                }),
                ShowCriteriaIfAchievementWasNotEarnedByMe = addon.Settings.Row("unitTooltips.criteria.showIf.achievementWasNotEarnedByMe", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Achievement was Not Earned by Me"],
                    desc = addon.L["Achievement was Not Earned by Me Desc"]:KAF_AddDefaultValueText("unitTooltips.criteria.showIf.achievementWasNotEarnedByMe"),
                }),
                ShowCriteriaIfCriteriaIsCompleted = addon.Settings.Row("unitTooltips.criteria.showIf.criteriaIsCompleted", {
                    order = OrderPP(), type = "toggle", width = AdjustedWidth(1.5),
                    name = addon.L["Criteria is Completed"],
                    desc = addon.L["Criteria is Completed Desc"]:KAF_AddDefaultValueText("unitTooltips.criteria.showIf.criteriaIsCompleted"),
                }),
                Blank2 = {order = OrderPP(), type = "description", width = AdjustedWidth(1.5), name = ""},
            }
        }
    }
}

options.OptionsTable.args["Layout"] = {
    type = "group", childGroups = "tab",
    name = addon.L["Layout"],
    args = {
        Window = windowOptions,
        Tabs = tabsOptions,
        Header = headerOptions,
        Search = searchOptions,
        Summary = summaryOptions,
        Categories = categoriesOptions,
        AdjustableCategories = adjustableCategoriesOptions,
        Achievements = achievementsOptions,
        Calendar = calendarOptions,
        Criteria = criteriaOptions
    }
}

-- After a settings-profile switch, copy or reset: what has no change listener above. The window's settings with one
-- (size, Movable, the scroll speeds, the icons, ...) have already followed through the store's change events, only
-- where the new profile differs (docs/work/2026-12-05-profile-switch).
function RefreshOptions()
    -- A new or reset profile has no first weekday yet: the game's, as a login gives it, when Blizzard_Calendar is loaded
    FixFirstWeekDay(false)
    -- Before Blizzard_AchievementUI loads, the window's frames do not exist yet (switching profiles from the options
    -- window right after a /reload); each one reads the profile when it is built, so only the options table follows now
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        SetMaxNumberOfSearchPreviews()
        return
    end
    addon.Gui:ShowHideTabs() -- Dynamic Tab Order and Visibility is handled by this one
    CenterHeaderSet(_, addon.Settings.Get("window.centerHeader"))
    DrawWatchListSubCategories()
    DrawTrackingAchievementsSubCategories()
    ShowExcludedCategory() -- Resets or reloads the Excluded tree for the new profile, so no separate redraw is needed
end