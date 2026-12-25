local addonName, addon = ...

-- /kafheaders <Statistics|Lines|Bar> [Left|Center|Right]: draws the merged categories' headers in another look until the
-- next reload, to compare the looks in the game. No suite, and no setting: which look ships is Krowi's choice.
-- /kafheaders show <achievement id>: turns Merge Small Categories on and opens the achievement's category.
-- /kafheaders off: turns it off again
local function Merge(on)
    addon.Settings.GetObject("filters").MergeSmallCategories = on
    if KrowiAF_CategoriesFrame then
        KrowiAF_CategoriesFrame:Update(true)
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
end

local function Show(id)
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    KrowiAF_ToggleAchievementFrame(addonName, "Expansions", nil, true)
    Merge(true)
    KrowiAF_SelectCategory(addon.Data.Achievements[id].Category:GetMergedCategory())
    KrowiAF_AchievementsFrame:ClearFullSelection()
    KrowiAF_AchievementsFrame:ForceUpdate()
end

local function SetLook(style, alignment)
    local header = addon.Gui.AchievementsFrameHeader
    header.Style = header.Styles[style] or header.Style
    local number = addon.Enum.CategoryHeaderAlignment[alignment]
    if number then
        addon.Settings.Set("categories.mergedHeaderAlignment", number)
    end
    if KrowiAF_AchievementsFrame then
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
end

SLASH_KAFHEADERS1 = "/kafheaders"
SlashCmdList.KAFHEADERS = function(msg)
    if not addon.Diagnostics.DebugEnabled() then
        return
    end
    local command, argument = strsplit(" ", strtrim(msg or ""))
    if command == "show" and addon.Data.Achievements[tonumber(argument)] then
        Show(tonumber(argument))
    elseif command == "off" then
        Merge(false)
    else
        SetLook(command, argument)
    end
end