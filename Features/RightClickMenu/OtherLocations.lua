local _, addon = ...
local section = {}
tinsert(addon.Gui.RightClickMenu.AchievementMenu:GetLastSection().Sections, section)

function section:CheckAdd(achievement)
    return achievement.MoreCategories
end

function section:Add(menu, achievement, menuBuilder, caller)
	menuBuilder:CreateTitle(menu, addon.L["Other locations"])
	local tab = addon.Windows.For(nil, caller).Tab -- what the player looks at
	local selectedCategory = tab and tab.SelectedCategory
	if selectedCategory ~= achievement.Category then
		addon.Gui.RightClickMenu.AchievementMenu:AddGoToAchievementWithCategoryLine(menu, achievement, achievement.Category)
	end
	for _, category in next, achievement.MoreCategories do
		if selectedCategory ~= category then
			addon.Gui.RightClickMenu.AchievementMenu:AddGoToAchievementWithCategoryLine(menu, achievement, category)
		end
	end
end