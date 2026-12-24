-- The header above a merged category's achievements in the achievement list. IsHeader (the template's KeyValue) tells
-- what walks the list's rows, such as the skins, that this one shows no achievement
KrowiAF_AchievementsFrameHeaderMixin = {}

function KrowiAF_AchievementsFrameHeaderMixin:Update(text)
    self.Text:SetText(text)
end