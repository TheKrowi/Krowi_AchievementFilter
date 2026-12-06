local _, addon = ...
addon.Gui.AchievementsObjectives = {}
local achievementsObjectives = addon.Gui.AchievementsObjectives

function achievementsObjectives:Load()
	CreateFrame("Frame", "KrowiAF_AchievementsObjectives", nil, "KrowiAF_AchievementsObjectives_Template")
	addon.Gui.AchievementsObjectives = nil
end