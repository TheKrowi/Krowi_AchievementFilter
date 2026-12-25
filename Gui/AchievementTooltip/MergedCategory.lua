local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)

-- The small category the achievement came from, in the looks whose list does not name it (AchievementsFrameHeaderMixin.lua)
function section:CheckAdd(achievement)
    return addon.Gui.AchievementsFrameHeader.GetTooltipName(achievement) ~= nil
end

function section:Add(achievement)
    local color = addon.Util.Colors.GreyRGB
    Krowi_Tooltip:AddLine(addon.Gui.AchievementsFrameHeader.GetTooltipName(achievement), color.R, color.G, color.B)
end