local _, addon = ...
local section = {}
tinsert(addon.Gui.RightClickMenu.AchievementMenu:GetLastSection().Sections, section)

function section:CheckAdd(_, caller)
    local tab = addon.Windows.For(nil, caller).Tab -- what the player looks at
    local selectedCategory = tab and tab.SelectedCategory
    return selectedCategory and (selectedCategory.IsCurrentZone or selectedCategory.IsSelectedZone)
end

function section:Add(menu, achievement, menuBuilder)
	menuBuilder:CreateTitle(menu, achievement.Category:GetPath())
	addon.Gui.RightClickMenu.AchievementMenu:AddGoToAchievementLine(menu, achievement.Id)
end