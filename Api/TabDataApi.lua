local thisAddonName, addon = ...

KrowiAF.TabData = {}
local savedData = addon.SavedVariables.SavedData

-- A registered tab's place in the saved tab list, or nil; the last match, as GetIndexOrInsertTab and migration 5 take it
local function TabIndex(addonName, tabName)
    local index
    for i, tab in next, savedData.Get("Tabs") or {} do
        if tab.AddonName == addonName and tab.Name == tabName then
            index = i
        end
    end
    return index
end

-- A new or reset options profile starts as a new install: KAF's Achievements tab first and on the micro button, Blizzard's
-- in its place (docs/work/2026-12-09-tabs-every-profile). Until then a swap at the first run gave this only to the profile
-- active at that moment; migration 5 kept the old defaults in every profile made before. Found by name, since the list's
-- order differs per client and per file.
local function SetAchievementsTabDefaults()
    local blizzard, kaf = TabIndex("Blizzard_AchievementUI", "Achievements"), TabIndex(thisAddonName, "Achievements")
    if not (blizzard and kaf) then
        return
    end
    addon.Settings.RegisterEntryDefault("tabs.order", "Blizzard_AchievementUI", "Achievements", kaf)
    addon.Settings.RegisterEntryDefault("tabs.order", thisAddonName, "Achievements", blizzard)
    addon.Settings.SetDefault("window.microButtonTab", kaf)
end

function KrowiAF.InjectTabDataDynamicOptions()
    KrowiAF.RegisterTabDataOptions{"Blizzard_AchievementUI", addon.L["Blizzard"], "Achievements", addon.L["Achievements"], "TOGGLEACHIEVEMENT", false}
    KrowiAF.RegisterTabDataOptions{"Blizzard_AchievementUI", addon.L["Blizzard"], "Guild", addon.L["Guild"], "KrowiAF_OPEN_TAB_Guild", true}
    KrowiAF.RegisterTabDataOptions{"Blizzard_AchievementUI", addon.L["Blizzard"], "Statistics", addon.L["Statistics"], "TOGGLESTATISTICS", true}

    -- Always load KAF tabs first before plugins
    for _, tab in next, KrowiAF.TabData.Base do
        KrowiAF.RegisterTabDataOptions(tab)
    end

    -- Load the plugins
    for _, tabData in next, KrowiAF.TabData do
        for _, tab in next, tabData do
            KrowiAF.RegisterTabDataOptions(tab)
        end
    end

    SetAchievementsTabDefaults()
end

local function GetIndexOrInsertTab(addonName, addonDisplayName, tabName, tabDisplayName, bindingName)
    local index
    local tabs, tabKeys = savedData.Table("Tabs"), savedData.Table("TabKeys")
    for i, tab in next, tabs do
        if tab.AddonName == addonName and tab.Name == tabName then
            index = i
        end
    end
    if index == nil then
        tinsert(tabs, {AddonName = addonName, Name = tabName, BindingName = bindingName})
        tinsert(tabKeys, addonDisplayName .. " - " .. tabDisplayName)
        index = #tabKeys
    end
    return index
end

-- A tab's show and order defaults, as the tab registers (docs/work/2026-11-25-settings-store)
local function InjectOptionsDefaults(addonName, tabName, showByDefault)
    if showByDefault == nil then
        showByDefault = false
    end
    addon.Settings.RegisterEntryDefault("tabs.show", addonName, tabName, showByDefault)
end

local function SetOptionsOrder(addonName, tabName, index)
    addon.Settings.RegisterEntryDefault("tabs.order", addonName, tabName, index)
end

local OrderPP = addon.InjectOptions.AutoOrderPlusPlus
local AdjustedWidth = addon.InjectOptions.AdjustedWidth
local function InjectKeyBindingOptionsTable(addonName, addonDisplayName, tabDisplayName, bindingName)
    if not bindingName then
        return
    end

    if not addon.InjectOptions:TableExists("General.args.KeyBinding.args.Keybindings.args.Tabs.args." .. addonName .. "Header") then
        addon.InjectOptions:AddTable("General.args.KeyBinding.args.Keybindings.args.Tabs.args", addonName .. "Header", {
            order = OrderPP(), type = "header",
            name = addonDisplayName
        })
    end
    addon.InjectOptions:AddTable("General.args.KeyBinding.args.Keybindings.args.Tabs.args", "Binding" .. OrderPP() .. "Name", {
        order = OrderPP(), type = "description", width = AdjustedWidth(0.93),
        name = addon.L["Toggle"] .. " " .. tabDisplayName .. " "  .. addon.L["tab"]
    })
    addon.InjectOptions:AddTable("General.args.KeyBinding.args.Keybindings.args.Tabs.args", "Binding" .. OrderPP() .. "Key1", {
        order = OrderPP(), type = "keybinding", width = AdjustedWidth(0.93),
        name = "", desc = "",
        get = function() return GetBindingKey(bindingName); end,
        set = function(_, value)
            addon.Options.SetKeyBinding(value, bindingName, 1)
        end
    })
    addon.InjectOptions:AddTable("General.args.KeyBinding.args.Keybindings.args.Tabs.args", "Binding" .. OrderPP() .. "Key2", {
        order = OrderPP(), type = "keybinding", width = AdjustedWidth(0.93),
        name = "", desc = "",
        get = function() return select(2, GetBindingKey(bindingName)); end,
        set = function(_, value)
            addon.Options.SetKeyBinding(value, bindingName, 2)
        end
    })
end

local function GetOrder(index)
    addon.Gui:TabsOrderGetActiveKeys() -- Just to make sure the list is cleaned up
    for addonName2 in addon.Settings.Entries("tabs.order") do
        for tabName, order in addon.Settings.Entries("tabs.order", addonName2) do
            if order == index then
                for i, tab2 in next, savedData.Get("Tabs") do
                    if tab2.AddonName == addonName2 and tab2.Name == tabName then
                        return i
                    end
                end
            end
        end
    end
end

local function SetOrder(index, value)
    addon.Gui:TabsOrderGetActiveKeys() -- Just to make sure the list is cleaned up

    -- We get the addon name and tab name for the selected tab
    local tab = savedData.Get("Tabs")[value]

    -- Get the current order
    local order = addon.Settings.GetEntry("tabs.order", tab.AddonName, tab.Name)

    -- This order is new order for old selection
    local aName, tName
    for addonName2 in addon.Settings.Entries("tabs.order") do
        for tabName, order2 in addon.Settings.Entries("tabs.order", addonName2) do
            if order2 == index then
                aName = addonName2
                tName = tabName
            end
        end
    end

    addon.Settings.SetEntry("tabs.order", aName, tName, order)
    addon.Settings.SetEntry("tabs.order", tab.AddonName, tab.Name, index)

    addon.Gui:ShowHideTabs()
end

local function InjectTabsOrderOptionsTable(index)
    addon.InjectOptions:AddTable("Layout.args.Tabs.args.Order.args.Order.args", tostring(index), {
        order = index, type = "select", width = AdjustedWidth(1.95),
        name = "",
        values = function() return addon.Gui:TabsOrderGetActiveKeys(); end,
        get = function() return GetOrder(index); end,
        set = function (_, value)
            SetOrder(index, value)
        end
    })
end

local function InjectTabsShowOptionsTable(addonName, addonDisplayName, tabName, tabDisplayName)
    if not addon.InjectOptions:TableExists("Layout.args.Tabs.args.Show.args.Show.args." .. addonName) then
        addon.InjectOptions:AddTable("Layout.args.Tabs.args.Show.args.Show.args", addonName, {
            order = OrderPP(), type = "header",
            name = addonDisplayName
        })
    end
    addon.InjectOptions:AddTable("Layout.args.Tabs.args.Show.args.Show.args", addonName .. tabName, {
        order = OrderPP(), type = "toggle", width = AdjustedWidth(0.95),
        name = tabDisplayName,
        desc = (""):KAF_AddDefaultValueText("tabs.show", nil, addonName, tabName),
        get = function() return addon.Settings.GetEntry("tabs.show", addonName, tabName) end,
        set = function() addon.Gui:ShowHideTabs(addonName, tabName); end
    })
end

local function InjectOptionsTable(addonName, addonDisplayName, tabName, tabDisplayName, bindingName, index)
    InjectKeyBindingOptionsTable(addonName, addonDisplayName, tabDisplayName, bindingName)
    InjectTabsOrderOptionsTable(index)
    InjectTabsShowOptionsTable(addonName, addonDisplayName, tabName, tabDisplayName)
end

function KrowiAF.RegisterTabDataOptions(tab)
    if tab.IsRegistered then
        return
    end

    local addonName, addonDisplayName, tabName, tabDisplayName, bindingName, showByDefault = unpack(tab)

    local index = GetIndexOrInsertTab(addonName, addonDisplayName, tabName, tabDisplayName, bindingName)

    InjectOptionsDefaults(addonName, tabName, showByDefault)
    SetOptionsOrder(addonName, tabName, index)
    InjectOptionsTable(addonName, addonDisplayName, tabName, tabDisplayName, bindingName, index)

    if bindingName then
        _G["BINDING_NAME_" .. bindingName] = addon.L["Toggle"] .. " " .. tabDisplayName .. " "  .. addon.L["tab"]
    end

    tab.IsRegistered = true
end

addon.Tabs = {}
addon.TabsOrder = {}
function KrowiAF.LoadTabs()
    -- Always load KAF tabs first before plugins
    for _, tab in next, KrowiAF.TabData.Base do
        KrowiAF.AddTabData(tab)
    end

    -- Load the plugins
    for _, tabData in next, KrowiAF.TabData do
        for _, tab in next, tabData do
            KrowiAF.AddTabData(tab)
        end
    end
end

function KrowiAF.AddTabData(tab)
    if tab.IsLoaded then
        return
    end

    local addonName, _, tabName, tabDisplayName = unpack(tab)

    addon.Tabs[tabName] = {Name = tabName, Text = tabDisplayName, AddonName = addonName}
    tinsert(addon.TabsOrder, tabName)

    tab.IsLoaded = true
end