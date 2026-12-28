local _, addon = ...
addon.Gui.AchievementsObjectives = {}
local achievementsObjectives = addon.Gui.AchievementsObjectives

function achievementsObjectives:Load()
	local frame = CreateFrame("Frame", "KrowiAF_AchievementsObjectives", nil, "KrowiAF_AchievementsObjectives_Template")
	addon.Windows.Today:AddPart("Objectives", frame)
	addon.Gui.AchievementsObjectives = nil
end