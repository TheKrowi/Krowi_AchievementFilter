local _, addon = ...

-- Guide in the achievement's right-click menu, an entry of the core's menu slot (Slots.lua, AchievementMenu)
local section = {Order = 30} -- after Go to, before Pop Out
addon.Gui.Guide.MenuEntry = section -- Tests/Guide.lua runs this entry on its own

-- The waypoint actions of every step that names a place, kept from CheckAdd for Add
local actions
function section:CheckAdd(achievement)
    if achievement.Guide == nil or not addon.Settings.Get("guides.rightClickMenu") then
        return
    end
    actions = {}
    for _, line in ipairs(addon.Gui.Guide.GetLines(achievement)) do
        if line.Waypoint then
            for _, action in ipairs(addon.Gui.Waypoint.GetCurrentActions(line.Waypoint)) do
                tinsert(actions, action)
            end
        end
    end
    return addon.Settings.Get("guides.icon") or #actions > 0 -- the panel comes with the icon option
end

function section:Add(menu, achievement, menuBuilder, caller)
    local guideMenu = menuBuilder:CreateSubmenuButton(menu, addon.L["Guide"])
    if addon.Settings.Get("guides.icon") then
        menuBuilder:CreateButtonAndAdd(
            guideMenu,
            addon.L["Guide Open"],
            function()
                addon.Gui.Guide.Panel:TogglePin(caller, achievement)
                menuBuilder:Close()
            end
        )
    end
    for _, action in ipairs(actions) do
        menuBuilder:CreateButtonAndAdd(
            guideMenu,
            action.Text,
            function()
                if action.Func then
                    action.Func()
                end
                menuBuilder:Close()
            end,
            action.Enabled
        )
    end
    menuBuilder:AddChildMenu(menu, guideMenu)
end