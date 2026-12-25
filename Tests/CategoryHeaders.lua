local _, addon = ...

-- /kafheaders <Statistics|Lines|Bar> [Left|Center|Right]: draws the merged categories' headers in another look until the
-- next reload, to compare the looks in the game. No suite, and no setting: which look ships is Krowi's choice.
SLASH_KAFHEADERS1 = "/kafheaders"
SlashCmdList.KAFHEADERS = function(msg)
    if not addon.Diagnostics.DebugEnabled() then
        return
    end
    local style, alignment = strsplit(" ", strtrim(msg or ""))
    local header = addon.Gui.AchievementsFrameHeader
    if not header.Styles[style] then
        print("/kafheaders <Statistics|Lines|Bar> [Left|Center|Right]")
        return
    end
    header.Style = header.Styles[style]
    local number = addon.Enum.CategoryHeaderAlignment[alignment]
    if number then
        addon.Settings.Set("categories.mergedHeaderAlignment", number)
    end
    if KrowiAF_AchievementsFrame then
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
end