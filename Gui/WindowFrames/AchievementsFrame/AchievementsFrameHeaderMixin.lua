local _, addon = ...
addon.Gui.AchievementsFrameHeader = {}
local achievementsFrameHeader = addon.Gui.AchievementsFrameHeader

local styles, alignments = addon.Enum.CategoryHeaderStyle, addon.Enum.CategoryHeaderAlignment
local gold, white = {NORMAL_FONT_COLOR:GetRGB()}, {HIGHLIGHT_FONT_COLOR:GetRGB()}
local quiet, onLight = {0.56, 0.5, 0.42}, {0.08, 0.04, 0}
local onRow = {0.87, 0.82, 0.7} -- on the blue, grey and tan of a row's title line, where quiet is lost
-- Height: the header's row in the list, none when the look has no header. Y: the name against the row's middle
local looks = {
    -- the header of Blizzard's Statistics tab
    [styles.LargeBar] = {Height = 24, Font = "GameFontNormalLarge", Color = gold, Inset = 12, Y = 0, HasBar = true},
    -- a small name with a thin line beside it
    [styles.ThinLines] = {Height = 24, Font = "GameFontNormalSmall", Color = gold, Inset = 6, Y = 0, CanAlign = true},
    -- a small name on a slim bar, as the category buttons on the left
    [styles.SlimBar] = {Height = 24, Font = "GameFontHighlightSmall", Color = white, Inset = 12, Y = 0, CanAlign = true, HasBar = true},
    -- a small dim name and nothing else; its left edge is that of a compact row's icon, with more space above it than below
    [styles.SmallText] = {Height = 24, Font = "GameFontNormalSmall", Color = quiet, Inset = 8, Y = -4, CanAlign = true},
    -- a space above the group; the name is in the tooltip
    [styles.SpaceOnly] = {Height = 12, Font = "GameFontNormalSmall", Color = quiet, Inset = 8, Y = 0, NoText = true, InTooltip = true},
    -- no header: the name stands small on the achievement's own row
    [styles.OnAchievement] = {OnRow = true, InTooltip = true},
    -- no header: the name is in the tooltip
    [styles.TooltipOnly] = {InTooltip = true}
}
local lineGap, shortestLine = 8, 24

local function GetLook()
    return looks[addon.Settings.Get("categories.mergedHeaderStyle")]
end

function achievementsFrameHeader.CanAlign()
    return GetLook().CanAlign == true
end

-- For a skin that draws its own bar: whether the look has one
function achievementsFrameHeader.HasBar()
    return GetLook().HasBar == true
end

function achievementsFrameHeader.GetHeight()
    return GetLook().Height
end

-- For a skin whose list lies on a light page: the looks without a bar write dark
local isOnLight = false
function achievementsFrameHeader.SetOnLight()
    isOnLight = true
end

-- Whether the list has a header here: a look without a name in it is a space between two groups
function achievementsFrameHeader.IsShownAfter(numElements)
    local look = GetLook()
    return look.Height ~= nil and not (look.NoText and numElements == 0)
end

-- The merged category each achievement of the shown list came from
local namesByAchievement = {}
function achievementsFrameHeader.ClearNames()
    wipe(namesByAchievement)
end

function achievementsFrameHeader.SetName(achievement, name)
    namesByAchievement[achievement] = name
end

-- The name for the tooltip of a row of the list, or nil: only the list's own rows carry it (SetRowName), so the same
-- achievement elsewhere, such as in the summary, has none
function achievementsFrameHeader.GetTooltipName(row)
    return row.MergedCategory and GetLook().InTooltip and row.MergedCategory or nil
end

-- Before the row draws its achievement, which can show its tooltip
function achievementsFrameHeader.SetRowName(row, achievement)
    row.MergedCategory = namesByAchievement[achievement]
end

-- Where the title's line ends for a name on it: at the first of the row's parts on that line, or at the row's edge
local function GetLineEnd(row)
    local title, lineEnd = row.Header, row:GetRight()
    for _, part in next, {row.DateCompleted, row.Shield, row.FactionIcon, row.Check} do
        local left = part:IsShown() and part:GetLeft()
        if left and left > title:GetLeft() and left < lineEnd and part:GetTop() > title:GetBottom() and part:GetBottom() < title:GetTop() then
            lineEnd = left
        end
    end
    return lineEnd
end

-- The name on the title's line: between the plus sign and a centred title, or after a title that starts on the left. Read
-- from the title and not from the option, which rows follow after a reload only and a skin can overrule (GW2_UI). Again when
-- the row's tracking check comes or goes, which stands where the title's box ends
local rowGap, shortestName = 10, 24
function achievementsFrameHeader.LayoutRowName(row)
    local label, title = row.MergedCategoryName, row.Header
    if not (label and label:IsShown() and title:GetLeft() and row.PlusMinus:GetRight()) then
        return
    end
    local titleWidth, titleLeft = min(title:GetStringWidth(), title:GetWidth()), title:GetLeft()
    label:ClearAllPoints()
    local space
    if title:GetJustifyH() == "LEFT" then
        local lineEnd = GetLineEnd(row) - rowGap
        space = lineEnd - titleLeft - titleWidth - rowGap
        label:SetPoint("RIGHT", title, "LEFT", lineEnd - titleLeft, 0)
        label:SetJustifyH("RIGHT")
    else
        local start = row.PlusMinus:GetRight() + rowGap
        space = (titleLeft + title:GetRight() - titleWidth) / 2 - start - rowGap
        label:SetPoint("LEFT", title, "LEFT", start - titleLeft, 0)
        label:SetJustifyH("LEFT")
    end
    label:SetWidth(max(1, min(ceil(label:GetUnboundedStringWidth()) + 1, space)))
    label:SetAlpha(space < shortestName and 0 or 1)
end

function achievementsFrameHeader.UpdateRow(row)
    local name = GetLook().OnRow and row.MergedCategory or nil
    local label = row.MergedCategoryName
    if not name then
        if label then
            label:Hide()
        end
        return
    end
    if not label then
        label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetWordWrap(false)
        label:SetTextColor(unpack(onRow))
        row.MergedCategoryName = label
        row:HookScript("OnSizeChanged", achievementsFrameHeader.LayoutRowName)
    end
    label:SetText(name)
    label:Show()
    achievementsFrameHeader.LayoutRowName(row)
end

local function GetAlignment()
    return achievementsFrameHeader.CanAlign() and addon.Settings.Get("categories.mergedHeaderAlignment") or alignments.Center
end

-- The header above a merged category's achievements in the achievement list. IsHeader (the template's KeyValue) tells
-- what walks the list's rows, such as the skins, that this one shows no achievement
KrowiAF_AchievementsFrameHeaderMixin = {}

function KrowiAF_AchievementsFrameHeaderMixin:OnLoad()
    local r, g, b = unpack(isOnLight and onLight or gold)
    local clear, full = CreateColor(r, g, b, 0), CreateColor(r, g, b, 0.7)
    self.LineLeft:SetGradient("HORIZONTAL", clear, full)
    self.LineRight:SetGradient("HORIZONTAL", full, clear)
end

-- For a skin: the header keeps its name and lines and loses the art behind them
function KrowiAF_AchievementsFrameHeaderMixin:HideArt()
    self.ArtHidden = true
    self:ShowArt()
end

function KrowiAF_AchievementsFrameHeaderMixin:ShowArt()
    local style = addon.Settings.Get("categories.mergedHeaderStyle")
    for _, texture in next, self.StatisticsArt do
        texture:SetShown(style == styles.LargeBar and not self.ArtHidden)
    end
    for _, texture in next, self.BarArt do
        texture:SetShown(style == styles.SlimBar and not self.ArtHidden)
    end
end

-- For a skin that sets its own font on the name: SetFont keeps its size when the look changes the font object after it
function KrowiAF_AchievementsFrameHeaderMixin:GetFontSize()
    local look = GetLook()
    local _, size = _G[look.Font or "GameFontNormalSmall"]:GetFont()
    return size
end

-- A line on each side the name leaves free, from the name to the row's edge
local function LayoutLines(self, isLines, alignment)
    self.LineLeft:SetShown(isLines and alignment ~= alignments.Left)
    self.LineRight:SetShown(isLines and alignment ~= alignments.Right)
    PixelUtil.SetHeight(self.LineLeft, 1, 1)
    PixelUtil.SetHeight(self.LineRight, 1, 1)
end

-- Also when the list gives the row its width, which is after Update
function KrowiAF_AchievementsFrameHeaderMixin:Layout()
    local look, alignment, text = GetLook(), GetAlignment(), self.Text
    if not look.Height then
        return -- a pooled header the list no longer shows
    end
    if self.Look ~= look then
        self.Look = look
        text:SetFontObject(look.Font)
        text:SetTextColor(unpack(isOnLight and not look.HasBar and onLight or look.Color))
        text:SetShadowColor(0, 0, 0, isOnLight and not look.HasBar and 0 or 1)
        text:SetShown(not look.NoText)
    end
    self:ShowArt()
    local isLines = look == looks[styles.ThinLines]
    LayoutLines(self, isLines, alignment)

    local space = self:GetWidth() - 2 * look.Inset
    if isLines then
        space = space - (alignment == alignments.Center and 2 or 1) * (lineGap + shortestLine)
    end
    text:SetWidth(0)
    text:SetWidth(max(1, min(ceil(text:GetUnboundedStringWidth()) + 1, space)))
    text:ClearAllPoints()
    if alignment == alignments.Left then
        text:SetPoint("LEFT", look.Inset, look.Y)
    elseif alignment == alignments.Right then
        text:SetPoint("RIGHT", -look.Inset, look.Y)
    else
        text:SetPoint("CENTER", 0, look.Y)
    end
end

function KrowiAF_AchievementsFrameHeaderMixin:Update(element)
    self.Text:SetText(element.HeaderText)
    self:SetHeight(element.Height)
    self:Layout()
end