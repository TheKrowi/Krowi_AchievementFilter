local _, addon = ...
local feature = addon.AchievementGuides

-- The guide icon on an achievement row, a provider of the core's row icon slot (Slots.lua, RowIcons) added by the
-- feature's Start: hovering it shows the panel, clicking it pins the panel

local function OnEnter(icon)
    if not addon.Settings.Get("guides.mouseoverShow") then
        return
    end
    local frame = addon.Gui.Guide.Panel.Frame
    if frame and frame:IsShown() and frame.Pinned then
        return -- pinned here already, or pinned for another row; ignore hover
    end
    addon.Gui.Guide.Panel:ShowUnpinned(icon:GetParent(), addon.Data.Achievements[icon.AchievementId])
end

local function OnLeave(icon)
    if not addon.Settings.Get("guides.mouseoverShow") then
        return
    end
    addon.Gui.Guide.Panel:HideIfUnpinned(icon:GetParent())
end

local function OnClick(icon)
    addon.Gui.Guide.Panel:TogglePin(icon:GetParent(), addon.Data.Achievements[icon.AchievementId])
end

function feature.SetRowIcon(row, achievement, getIcon)
    if achievement.Guide == nil or not addon.Settings.Get("guides.icon") then
        return
    end

    local extraIcon = getIcon(row)
    if not extraIcon then
        return
    end

    extraIcon.Texture:SetAtlas("Waypoint-MapPin-Untracked")
    if not addon.Util.IsModern then
        extraIcon.Texture:SetAtlas("flightpath") -- Classic has no Waypoint-MapPin atlas; it has no guide data either
    end
    extraIcon.Lines = {
        addon.L["Guide"],
        addon.L["Guide Icon Click"]
    }
    extraIcon.AchievementId = achievement.Id
    extraIcon.OnEnterCallback = OnEnter
    extraIcon.OnLeaveCallback = OnLeave
    extraIcon.OnClickCallback = OnClick
end