local _, addon = ...
local section = {}
tinsert(addon.Gui.RightClickMenu.AchievementMenu:GetLastSection().Sections, section)

function section:CheckAdd()
    local tab = addon.Windows.Today.Tab -- where the menu's lines go
    local selectedCategory = tab and tab.SelectedCategory
    return selectedCategory and (selectedCategory.IsCurrentZone or selectedCategory.IsSelectedZone)
end

function section:Add(menu, achievement, menuBuilder)
	menuBuilder:CreateTitle(menu, achievement.Category:GetPath())
	addon.Gui.RightClickMenu.AchievementMenu:AddGoToAchievementLine(menu, achievement.Id)
end