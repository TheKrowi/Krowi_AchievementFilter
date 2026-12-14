local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)

function section:CheckAdd(achievement)
    return achievement.TemporaryObtainable or achievement.IsUnconfirmed
end

function section:Add(achievement)
	if not addon.Settings.Get("tooltips.temporarilyObtainable.show") then
		return
	end
	if achievement.TemporaryObtainable then
		local records = addon.Data.TemporaryObtainable:GetNotObtainableTexts(achievement)
		for i = #records, 1, -1 do
			if #records - i >= addon.Settings.Get("tooltips.temporarilyObtainable.numberOfLines") then
				break
			end
			local record = records[i]
			Krowi_Tooltip:AddLine(record.Text, record.Color.R, record.Color.G, record.Color.B)
			if record.Occurrence and addon.Settings.Get("tooltips.temporarilyObtainable.showDateTime") then
				Krowi_Tooltip:AddLine(record.Occurrence, record.Color.R, record.Color.G, record.Color.B)
			end
		end
	end
	-- Its records, if any, are a guess (:Unconfirmed(), docs/work/2026-12-12-obtainability-report)
	if achievement.IsUnconfirmed then
		Krowi_Tooltip:AddLine(addon.L["Not confirmed whether this can still be earned"], 0.6, 0.6, 0.6, true)
	end
end