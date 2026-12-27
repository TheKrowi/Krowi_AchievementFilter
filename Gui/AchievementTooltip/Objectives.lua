local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)

local numCriteria
local slotEntry -- the feature entry that adds its own lines in place of the criteria (Slots.lua, TooltipObjectives), or nil
function section:CheckAdd(achievement)
	local state = achievement:GetObtainableState()
	if not addon.Settings.Get("tooltips.objectivesProgress.show") or state == "Past" then
		return
	end
	if not addon.Settings.Get("tooltips.objectivesProgress.showWhenAchievementCompleted") and achievement:GetEarnedState() then
		return
	end
	slotEntry = addon.Slots.TooltipObjectives.Find(achievement)
	if slotEntry then
		return true
	end
	numCriteria = addon.GetAchievementNumCriteria(achievement.Id)
	return numCriteria > 0
end

function section:Add(achievement)
	Krowi_Tooltip:AddLine(addon.L["Objectives progress"])
	if slotEntry then
		addon.Slots.TooltipObjectives.AddLines(slotEntry, achievement)
		return
	end
	addon.Gui.AchievementTooltip:AddCriteria(achievement.Id, achievement.Id, numCriteria)
end