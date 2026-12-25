local _, addon = ...
local section = {Order = 1000}
addon.Slots.TooltipSections.Add(section) -- in the slot, so it comes after the features' sections

function section:CheckAdd()
    return addon.Diagnostics.DebugEnabled()
end

-- addon.GetAchievementInfo's values by the game's own return names, in order (debug only)
local infoNames = {"id", "name", "points", "completed", "month", "day", "year", "description", "flags", "icon",
    "rewardText", "isGuild", "wasEarnedByMe", "earnedBy", "isStatistic", "exists"}

function section:Add(achievement)
    local values = {addon.GetAchievementInfo(achievement.Id or achievement.AchievementId)}
    Krowi_Tooltip:AddLine("Debug Info:")
    for i, name in ipairs(infoNames) do
        Krowi_Tooltip:AddLine("  " .. name .. ": " .. tostring(values[i]))
    end
    Krowi_Tooltip:AddLine("")
    Krowi_Tooltip:AddLine("More:")
    for k, v in pairs(achievement) do
        if type(v) == "table" then
            Krowi_Tooltip:AddLine("  " .. tostring(k) .. ": {table}")
            for tk, tv in pairs(v) do
                Krowi_Tooltip:AddLine("    " .. tostring(tk) .. ": " .. tostring(tv))
            end
        else
            Krowi_Tooltip:AddLine("  " .. tostring(k) .. ": " .. tostring(v))
        end
    end
end