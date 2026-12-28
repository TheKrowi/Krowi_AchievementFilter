local _, addon = ...
local section = {}
tinsert(addon.Gui.RightClickMenu.AchievementMenu:GetLastSection().Sections, section)

function section:CheckAdd(achievement)
    return achievement.MoreCategories
end

function section:Add(menu, achievement, menuBuilder)
	menuBuilder:CreateTitle(menu, addon.L["Other locations"])
	local tab = addon.Windows.Today.Tab -- where the menu's lines go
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