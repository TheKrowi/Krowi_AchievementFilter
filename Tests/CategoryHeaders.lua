local addonName, addon = ...

-- /kafheaders <Statistics|Lines|Bar|Quiet|Gap|Row|Tooltip> [Left|Center|Right]: draws the merged categories' headers in another look until the
-- next reload, to compare the looks in the game. No suite, and no setting: which look ships is Krowi's choice.
-- /kafheaders show <achievement id>: turns Merge Small Categories on and opens the achievement's category.
-- /kafheaders many: the same with the category that has the most merged groups of two achievements or more and still
-- fits the window.
-- /kafheaders tip <achievement id>: shows the tooltip of the achievement's row, as the mouse on it does.
-- /kafheaders check: measures the names on the rows (Row) in every category with merged ones and prints what they touch.
-- /kafheaders off: turns it off again
local function Merge(on)
    addon.Settings.GetObject("filters").MergeSmallCategories = on
    if KrowiAF_CategoriesFrame then
        KrowiAF_CategoriesFrame:Update(true)
        KrowiAF_AchievementsFrame:ForceUpdate()
    end
end

local function Open()
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    KrowiAF_ToggleAchievementFrame(addonName, "Expansions", nil, true)
    Merge(true)
end

local function Select(category)
    KrowiAF_SelectCategory(category)
    KrowiAF_AchievementsFrame:ClearFullSelection()
    KrowiAF_AchievementsFrame:ForceUpdate()
end

local function Show(id)
    Open()
    Select(addon.Data.Achievements[id].Category:GetMergedCategory())
end

local function CountShown(category)
    local count = 0
    for _, achievement in next, category.Achievements or {} do
        if addon.Filters.Validate(addon.Filters:GetFilters(), achievement, category.IgnoreFilters) > 0 then
            count = count + 1
        end
    end
    return count
end

local function InExpansions(category)
    while category.Parent do
        category = category.Parent
    end
    return category.TabName == "Expansions"
end

local function ShowMany()
    Open()
    local best, bestScore
    for _, category in next, addon.Data.Categories do
        local own, rows, score = CountShown(category), 0, 0
        for _, merged in next, category.MergedCategories or {} do
            local count = CountShown(merged)
            rows = rows + count
            score = score + (count > 1 and 1 or count == 1 and -0.5 or 0)
        end
        if own > 0 and own + rows <= 10 and InExpansions(category) and score > (bestScore or 0) then
            best, bestScore = category, score
        end
    end
    if best then
        Select(best)
        print("kafheaders:", best:GetPath(), bestScore)
    end
end

local function RowOf(id)
    local achievement = addon.Data.Achievements[id]
    return KrowiAF_AchievementsFrame and KrowiAF_AchievementsFrame.ScrollBox:FindFrame(achievement)
end

local function ShowTip(id)
    local row = RowOf(id)
    if row then
        local debugEnabled = addon.Diagnostics.DebugEnabled -- the tooltip as a player sees it
        addon.Diagnostics.DebugEnabled = function() end
        row:ShowTooltip()
        addon.Diagnostics.DebugEnabled = debugEnabled
    end
end

-- What a text covers: its own width in the box it is set in
local function TextRect(text)
    local left, right, width = text:GetLeft(), text:GetRight(), min(text:GetStringWidth(), text:GetWidth())
    local justify = text:GetJustifyH()
    if justify == "LEFT" then
        right = left + width
    elseif justify == "RIGHT" then
        left = right - width
    else
        left, right = (left + right - width) / 2, (left + right + width) / 2
    end
    local middle, half = (text:GetTop() + text:GetBottom()) / 2, min(text:GetStringHeight(), text:GetHeight()) / 2
    return left, right, middle + half, middle - half
end

local function Touches(label, part)
    local isText = part.GetStringWidth ~= nil
    local left, right, top, bottom
    if isText then
        left, right, top, bottom = TextRect(part)
    else
        left, right, top, bottom = part:GetLeft(), part:GetRight(), part:GetTop(), part:GetBottom()
    end
    local l, r, t, b = TextRect(label)
    return l < right and r > left and b < top and t > bottom
end

local function CheckRow(row, result)
    local label = row.MergedCategoryName
    if not (label and label:IsShown()) then
        return
    end
    result.Rows = result.Rows + 1
    if label:GetAlpha() == 0 then
        result.Hidden = result.Hidden + 1
        return
    end
    if label:IsTruncated() then
        result.Cut = result.Cut + 1
    end
    local parts = {Header = row.Header, Description = row.Description, Reward = row.Reward, Date = row.DateCompleted, Icon = row.Icon,
        Plus = row.PlusMinus, Shield = row.Shield, Faction = row.FactionIcon, Check = row.Check, Menu = row.RightClickMenuButton}
    for i, icon in ipairs(row.ExtraIcons or {}) do
        parts["Extra" .. i] = icon
    end
    for name, part in next, parts do
        if part:IsShown() and Touches(label, part) then
            result.Touch[name] = (result.Touch[name] or 0) + 1
        end
    end
end

local function Check()
    Open()
    local result = {Rows = 0, Hidden = 0, Cut = 0, Touch = {}}
    local categories = 0
    for _, category in next, addon.Data.Categories do
        if category.MergedCategories and InExpansions(category) then
            categories = categories + 1
            Select(category)
            for _, row in ipairs(KrowiAF_AchievementsFrame.ScrollView:GetFrames()) do
                CheckRow(row, result)
            end
        end
    end
    print(("kafheaders: %d categories, %d names, %d cut off, %d hidden"):format(categories, result.Rows, result.Cut, result.Hidden))
    for name, count in next, result.Touch do
        print("kafheaders: touches", name, count)
    end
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
    elseif command == "many" then
        ShowMany()
    elseif command == "tip" and addon.Data.Achievements[tonumber(argument)] then
        ShowTip(tonumber(argument))
    elseif command == "check" then
        Check()
    elseif command == "off" then
        Merge(false)
    else
        SetLook(command, argument)
    end
end