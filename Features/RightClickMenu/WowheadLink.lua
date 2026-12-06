local _, addon = ...
local section = {Order = 10} -- its place among the menu's entries (Slots.lua, AchievementMenu)
tinsert(addon.Gui.RightClickMenu.AchievementMenu.Sections, section)

local popupDialog = LibStub("Krowi_PopupDialog_2")
local wowheadTab = addon.Gui.RightClickMenu.Enum.WowheadTab
local relatedTabs = {
    [wowheadTab.None] = "",
	[wowheadTab.CriteriaOf] = "#criteria-of",
	[wowheadTab.Guides] = "#guides",
	[wowheadTab.News] = "#news",
	[wowheadTab.Comments] = "#comments",
	[wowheadTab.Screenshots] = "#screenshots"
}

function section:CheckAdd(achievement)
    return true
end

function section:Add(menu, achievement, menuBuilder)
	local locale = ""
	if addon.Settings.Get("rightClickMenu.wowheadLink.addLocale") then
		locale = GetLocale()
		locale = locale:sub(1, 2)
		if locale == "zh" then
			locale = "cn"
		end
		locale = locale .. "."
	end

	local addRelatedTab = addon.Settings.Get("rightClickMenu.wowheadLink.addRelatedTab")
	local relatedTab = relatedTabs[addRelatedTab]
	local expansion = ""
	if addon.Util.IsWrathClassic then
		expansion = "wotlk/"
	elseif addon.Util.IsCataClassic then
		expansion = "cata/"
	elseif addon.Util.IsMistsClassic then
		expansion = "mop-classic/"
	end

	local externalLink = "https://" .. locale .. "wowhead.com/" .. expansion .. "achievement=" .. achievement.Id .. relatedTab
    menuBuilder:CreateButtonAndAdd(
		menu,
		addon.L["Wowhead"],
		function()
			popupDialog.ShowExternalLink(externalLink)
		end
	)
end