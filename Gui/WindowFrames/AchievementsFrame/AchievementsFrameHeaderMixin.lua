local _, addon = ...
addon.Gui.AchievementsFrameHeader = {}
local achievementsFrameHeader = addon.Gui.AchievementsFrameHeader

-- The looks a merged category's name can have; the player chooses only where the name stands, and only in the looks
-- that have a place to choose (CanAlign)
achievementsFrameHeader.Styles = {
    Statistics = "Statistics", -- the header of Blizzard's Statistics tab
    Lines = "Lines", -- a small name with a thin line beside it
    Bar = "Bar", -- a small name on a slim bar, as the category buttons on the left
    Quiet = "Quiet", -- a small dim name and nothing else
    Gap = "Gap", -- a space above the group; the name is in the tooltip
    Row = "Row", -- no header: the name stands small on the achievement's own row
    Tooltip = "Tooltip" -- no header: the name is in the tooltip
}
local styles = achievementsFrameHeader.Styles
achievementsFrameHeader.Style = styles.Lines

local alignments = addon.Enum.CategoryHeaderAlignment
local gold, white = {NORMAL_FONT_COLOR:GetRGB()}, {HIGHLIGHT_FONT_COLOR:GetRGB()}
local quiet = {0.56, 0.5, 0.42}
-- Height: the header's row in the list, none when the look has no header. Y: the name against the row's middle
local looks = {
    [styles.Statistics] = {Height = 24, Font = "GameFontNormalLarge", Color = gold, Inset = 12, Y = 0},
    [styles.Lines] = {Height = 24, Font = "GameFontNormalSmall", Color = gold, Inset = 6, Y = 0, CanAlign = true},
    [styles.Bar] = {Height = 24, Font = "GameFontHighlightSmall", Color = white, Inset = 12, Y = 0, CanAlign = true},
    -- the left edge is that of a compact row's icon; more space above the name than below it
    [styles.Quiet] = {Height = 24, Font = "GameFontNormalSmall", Color = quiet, Inset = 8, Y = -4, CanAlign = true},
    [styles.Gap] = {Height = 12, Font = "GameFontNormalSmall", Color = quiet, Inset = 8, Y = 0, NoText = true, InTooltip = true},
    [styles.Row] = {InTooltip = true},
    [styles.Tooltip] = {InTooltip = true}
}
local lineGap, shortestLine = 8, 24

function achievementsFrameHeader.CanAlign()
    return looks[achievementsFrameHeader.Style].CanAlign == true
end

function achievementsFrameHeader.GetHeight()
    return looks[achievementsFrameHeader.Style].Height
end

-- Whether the list has a header here: a look without a name in it is a space between two groups
function achievementsFrameHeader.IsShownAfter(numElements)
    local look = looks[achievementsFrameHeader.Style]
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

function achievementsFrameHeader.GetTooltipName(achievement)
    return looks[achievementsFrameHeader.Style].InTooltip and namesByAchievement[achievement] or nil
end

-- Row: the name on the band of the title, between the plus sign and the title. A title is centred there or starts at
-- the plus sign, and then the name stands before the date
local rowGap, shortestName = 10, 24
local function LayoutRowName(row)
    local label = row.MergedCategoryName
    if not (label and label:IsShown()) then
        return
    end
    local header, left, right = row.Header, row.PlusMinus:GetRight(), row.DateCompleted:GetLeft()
    if not (left and right and header:GetLeft()) then
        return
    end
    local titleWidth = min(header:GetStringWidth(), header:GetWidth())
    label:ClearAllPoints()
    local space
    if addon.Settings.Get("achievements.centerHeader") then
        space = (header:GetLeft() + header:GetRight() - titleWidth) / 2 - left - 2 * rowGap
        label:SetPoint("LEFT", row.PlusMinus, "RIGHT", rowGap, 0)
        label:SetJustifyH("LEFT")
    else
        space = right - header:GetLeft() - titleWidth - 2 * rowGap - 20 -- the tracking check beside the title
        label:SetPoint("RIGHT", row.DateCompleted, "LEFT", -rowGap, 0)
        label:SetJustifyH("RIGHT")
    end
    label:SetWidth(max(1, min(ceil(label:GetUnboundedStringWidth()) + 1, space)))
    label:SetAlpha(space < shortestName and 0 or 1)
end

function achievementsFrameHeader.UpdateRow(row, achievement)
    local name = achievementsFrameHeader.Style == styles.Row and namesByAchievement[achievement] or nil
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
        label:SetTextColor(unpack(quiet))
        row.MergedCategoryName = label
        row:HookScript("OnSizeChanged", LayoutRowName)
    end
    label:SetText(name)
    label:Show()
    LayoutRowName(row)
end

local function GetAlignment()
    return achievementsFrameHeader.CanAlign() and addon.Settings.Get("categories.mergedHeaderAlignment") or alignments.Center
end

-- The header above a merged category's achievements in the achievement list. IsHeader (the template's KeyValue) tells
-- what walks the list's rows, such as the skins, that this one shows no achievement
KrowiAF_AchievementsFrameHeaderMixin = {}

function KrowiAF_AchievementsFrameHeaderMixin:OnLoad()
    local r, g, b = NORMAL_FONT_COLOR:GetRGB()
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
    local style = achievementsFrameHeader.Style
    for _, texture in next, self.StatisticsArt do
        texture:SetShown(style == styles.Statistics and not self.ArtHidden)
    end
    for _, texture in next, self.BarArt do
        texture:SetShown(style == styles.Bar and not self.ArtHidden)
    end
end

-- A line on each side the name leaves free, from the name to the row's edge
local function LayoutLines(self, alignment)
    local isLines = achievementsFrameHeader.Style == styles.Lines
    self.LineLeft:SetShown(isLines and alignment ~= alignments.Left)
    self.LineRight:SetShown(isLines and alignment ~= alignments.Right)
    PixelUtil.SetHeight(self.LineLeft, 1, 1)
    PixelUtil.SetHeight(self.LineRight, 1, 1)
end

-- Also when the list gives the row its width, which is after Update
function KrowiAF_AchievementsFrameHeaderMixin:Layout()
    local style, alignment = achievementsFrameHeader.Style, GetAlignment()
    local look, text = looks[style], self.Text
    if not look.Height then
        return -- a pooled header the list no longer shows
    end
    if self.Style ~= style then
        self.Style = style
        text:SetFontObject(look.Font)
        text:SetTextColor(unpack(look.Color))
        text:SetShown(not look.NoText)
    end
    self:ShowArt()
    LayoutLines(self, alignment)

    local space = self:GetWidth() - 2 * look.Inset
    if style == styles.Lines then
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

function KrowiAF_AchievementsFrameHeaderMixin:Update(name)
    self.Text:SetText(name)
    self:SetHeight(achievementsFrameHeader.GetHeight())
    self:Layout()
end