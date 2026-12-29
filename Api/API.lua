local _, addon = ...
KrowiAF = {}

-- The functions that show something do so in the window the player chose (Gui/Windows.lua, For)
function KrowiAF_SelectAchievementWithCategory(achievement, category)
	addon.Windows.For(category):SelectAchievementWithCategory(achievement, category)
end

function KrowiAF_SelectAchievement(achievement)
	addon.Windows.For():SelectAchievement(achievement)
end

function KrowiAF_SelectAchievementFromID(id)
	addon.Windows.For():SelectAchievementFromId(id)
end

function KrowiAF_SelectCategory(category)
	return addon.Windows.For(category):SelectCategory(category)
end

function KrowiAF_ToggleAchievementFrame(_addonName, tabName, resetView, forceOpen)
    local chosen = addon.Slots.AchievementWindows.FindChosen()
    if chosen and chosen.HasTab(_addonName, tabName) then
        chosen.Toggle(tabName, resetView, forceOpen)
        return
    end
    addon.Gui:ToggleAchievementFrame(_addonName, tabName, resetView, forceOpen)
end

function KrowiAF_OpenCurrentZone(collapsed)
    addon.Windows.For():Prepare()

    if not addon.LoadState.AreSpecialCategoriesLoaded() then -- the login load's first seconds (docs/work/2026-12-06-early-categories)
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end
    if not addon.SpecialCategories.CurrentZone then -- SpecialCategories:Load raised before it (Data/Data.lua, the end of the load's tasks)
        return
    end
	for i = 1, #addon.SpecialCategories.CurrentZone do
		if addon.Settings.GetEntry("categories.shownOnTab", "CurrentZone", i) then
			KrowiAF_SelectCategory(addon.SpecialCategories.CurrentZone[i], collapsed)
			return
		end
	end
end

function KrowiAF_RegisterTabButton(_addonName, tabName, button, selectFunc)
	addon.Gui.Tabs[_addonName] = addon.Gui.Tabs[_addonName] or {}
    addon.Gui.Tabs[_addonName][tabName] = button
	if selectFunc then
		button.Select = selectFunc
	end
end

do --[[ KrowiAF_GetOptions ]]
	KrowiAF_GetOptions = {}
	function KrowiAF_GetOptions.GetTable(appName, tablePath)
		-- print(appName, tablePath)
		local tbl = assert(addon.Options.Registry.Get(appName), "No options table registered for " .. tostring(appName))
		local pathParts = strsplittable(".", tablePath)
		for _, part in next, pathParts do
			tbl = tbl[part]
		end
		return tbl
	end
end