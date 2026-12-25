local _, addon = ...
addon.Gui.AchievementsFrameHeader = {}
local achievementsFrameHeader = addon.Gui.AchievementsFrameHeader

-- The looks a merged category's header can have; the player chooses only where the name stands, and not in Statistics,
-- which is Blizzard's header with its centred name
achievementsFrameHeader.Styles = {
    Statistics = "Statistics", -- the header of Blizzard's Statistics tab
    Lines = "Lines", -- a small name with a thin line beside it
    Bar = "Bar" -- a small name on a slim bar, as the category buttons on the left
}
local styles = achievementsFrameHeader.Styles
achievementsFrameHeader.Style = styles.Lines

local alignments = addon.Enum.CategoryHeaderAlignment
local looks = {
    [styles.Statistics] = {Font = "GameFontNormalLarge", Inset = 12},
    [styles.Lines] = {Font = "GameFontNormalSmall", Inset = 6},
    [styles.Bar] = {Font = "GameFontHighlightSmall", Inset = 12}
}
local lineGap, shortestLine = 8, 24

function achievementsFrameHeader.CanAlign()
    return achievementsFrameHeader.Style ~= styles.Statistics
end

local function GetAlignment()
    return achievementsFrameHeader.CanAlign() and addon.Settings.Get("categories.mergedHeaderAlignment") or alignments.Center
end

-- The header above a merged category's achievements in the achievement list. IsHeader (the template's KeyValue) tells
-- what walks the list's rows, such as the skins, that this one shows no achievement
KrowiAF_AchievementsFrameHeaderMixin = {}

function KrowiAF_AchievementsFrameHeaderMixin:OnLoad()
    local r, g, b = NORMAL_FONT_COLOR:GetRGB()
    local clear, gold = CreateColor(r, g, b, 0), CreateColor(r, g, b, 0.7)
    self.LineLeft:SetGradient("HORIZONTAL", clear, gold)
    self.LineRight:SetGradient("HORIZONTAL", gold, clear)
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
    if self.Style ~= style then
        self.Style = style
        text:SetFontObject(look.Font)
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
        text:SetPoint("LEFT", look.Inset, 0)
    elseif alignment == alignments.Right then
        text:SetPoint("RIGHT", -look.Inset, 0)
    else
        text:SetPoint("CENTER")
    end
end

function KrowiAF_AchievementsFrameHeaderMixin:Update(name)
    self.Text:SetText(name)
    self:Layout()
end