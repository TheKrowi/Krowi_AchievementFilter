local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)

-- The small category the achievement came from, in the looks whose list does not name it (AchievementsFrameHeaderMixin.lua)
function section:CheckAdd(_, row)
    return addon.Gui.AchievementsFrameHeader.GetTooltipName(row) ~= nil
end

function section:Add(_, row)
    Krowi_Tooltip:AddLine(CATEGORY) -- Header
    Krowi_Tooltip:AddLine(addon.Gui.AchievementsFrameHeader.GetTooltipName(row), 1, 1, 1)
end