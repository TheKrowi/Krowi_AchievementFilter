local _, addon = ...

-- Report Obtainability in every achievement's right-click menu (D2 of docs/work/2026-12-12-obtainability-report), an
-- entry of the core's menu slot (Slots.lua, AchievementMenu), added in the feature's Start (ObtainabilityReport.lua)
local section = {Order = 15} -- after the Wowhead link
addon.Gui.ObtainabilityReport.MenuEntry = section

function section:CheckAdd()
    return true
end

function section:Add(menu, achievement, menuBuilder)
    menuBuilder:CreateButtonAndAdd(
        menu,
        addon.L["Report Obtainability"],
        function()
            addon.Gui.ObtainabilityReport:Open(achievement)
            menuBuilder:Close()
        end
    )
end