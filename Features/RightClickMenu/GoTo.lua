local _, addon = ...
local section = {
	Order = 20, -- its place among the menu's entries (Slots.lua, AchievementMenu)
	Sections = {}
}
tinsert(addon.Gui.RightClickMenu.AchievementMenu.Sections, section)

function section:CheckAdd(achievement, caller)
	for _, sect in next, self.Sections do
		if sect:CheckAdd(achievement, caller) then
			return true
		end
	end
	return false
end

function section:Add(menu, achievement, menuBuilder, caller)
	local childMenu = menuBuilder:CreateSubmenuButton(menu, addon.L["Go to"])
	local addSeparator = nil

	for _, sect in next, self.Sections do
		if sect:CheckAdd(achievement, caller) then
			if addSeparator then
				menuBuilder:CreateDivider(childMenu)
			end
			sect:Add(childMenu, achievement, menuBuilder, caller)
			addSeparator = true
		end
	end

    menuBuilder:AddChildMenu(menu, childMenu)
end