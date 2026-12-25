local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)

-- The small category the achievement came from, in the looks whose list does not name it (AchievementsFrameHeaderMixin.lua)
function section:CheckAdd(achievement)
    return addon.Gui.AchievementsFrameHeader.GetTooltipName(achievement) ~= nil
end

function section:Add(achievement)
    Krowi_Tooltip:AddLine(CATEGORY) -- Header
    Krowi_Tooltip:AddLine(addon.Gui.AchievementsFrameHeader.GetTooltipName(achievement), 1, 1, 1)
end