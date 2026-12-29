local _, addon = ...
local modernWindow = addon.ModernWindow

-- What the selected achievement shows below its name: the whole description, the reward, and its objectives, or the steps of
-- its series once it is earned. The same as under today's selected row, whose frame is made of Blizzard_AchievementUI's
-- templates and functions and so cannot be used here.
--
-- One block of frames for the whole list, moved to the row that is open. It is drawn before the list is laid out, since the
-- list asks how high each row is.

local linkHeight, linkColumns, barHeight, barWidth, markWidth = 22, 2, 14, 300, 15
local gap = 6
local besideDate = 80 -- the description leaves room for the points and the date
local belowDate = 54 -- and nothing else starts above this height of the row, where the marks end
local bottom = 7
local block = {}

-- [[ What there is to show ]] --

-- A nameless one is empty in today's window: its count says more, when the game has one
local function GetText(text, quantity, reqQuantity)
    if text and text ~= "" then
        return text
    end
    return reqQuantity and reqQuantity > 1 and quantity .. " / " .. reqQuantity or nil
end

-- Nothing says whether the game ever hides these, as it does with others in a fight: false first when it does
local function Readable(...)
    if canaccessallvalues(...) then
        return true, ...
    end
    return false
end

-- False when the game hides one
local function ReadCriteria(contents, id)
    for i = 1, addon.GetAchievementNumCriteria(id) do
        local isReadable, text, criteriaType, isDone, quantity, reqQuantity, _, flags, assetId, quantityString = Readable(addon.GetAchievementCriteriaInfo(id, i))
        if not isReadable then
            return false
        end
        contents.Criteria[i] = {IsDone = isDone, Quantity = quantity, Text = text}
        if criteriaType == CRITERIA_TYPE_ACHIEVEMENT and assetId then
            -- done by the criterion, not by the achievement: the criterion can ask for more
            tinsert(contents.Links, {Id = assetId, IsDone = isDone})
        elseif bit.band(flags or 0, EVALUATION_TREE_FLAG_PROGRESS_BAR) == EVALUATION_TREE_FLAG_PROGRESS_BAR then
            tinsert(contents.Bars, {Quantity = quantity, ReqQuantity = reqQuantity, Text = quantityString})
        else
            text = GetText(text, quantity, reqQuantity)
            if text then
                tinsert(contents.Texts, {Text = text, IsDone = isDone})
            end
        end
    end
    return true
end

local function ReadSteps(contents, id)
    while id do
        local _, _, points = addon.GetAchievementInfo(id)
        tinsert(contents.Links, 1, {Id = id, IsDone = true, Points = points})
        id = addon.GetPreviousAchievement(id)
    end
end

-- Nil when the game hides any of it
local function Read(achievement)
    local id = achievement.Id
    local _, _, _, completed, _, _, _, description, _, _, reward, _, wasEarnedByMe = addon.GetAchievementInfo(id)
    local contents = {Description = description, Reward = reward ~= "" and reward or nil, Criteria = {}, Texts = {}, Bars = {}, Links = {}}
    if addon.Filters.IsShownAsEarned(completed, wasEarnedByMe) and addon.GetPreviousAchievement(id) then
        contents.IsSeries = true
        ReadSteps(contents, id)
    elseif not ReadCriteria(contents, id) then
        return
    end
    return contents
end

-- Whether the game answers something else than what is drawn; what it hides by now stays as it was. Asked at most once a second
-- while one is open, and makes no table, but for the few achievements whose criteria are the addon's own (Achievement:SetCustomCriteria)
function block:HasChanged()
    local contents = self.Contents
    if contents.IsSeries then -- changes with an earn only, which redraws the list
        return false
    end
    local id = self.Achievement.Id
    if addon.GetAchievementNumCriteria(id) ~= #contents.Criteria then
        return true
    end
    for i, criterion in ipairs(contents.Criteria) do
        local isReadable, text, _, isDone, quantity = Readable(addon.GetAchievementCriteriaInfo(id, i))
        if not isReadable then
            return false
        end
        if isDone ~= criterion.IsDone or quantity ~= criterion.Quantity or text ~= criterion.Text then
            return true
        end
    end
    return false
end

-- Has the features draw what they show below it again, which they do when it differs, such as a map pin that cannot be set in a
-- fight. Whether it is higher or lower by that
function block:HasAddedChanged()
    return addon.Slots.RowBlocks.Display(self, self.Achievement, false) ~= self.Added
end

-- [[ Its parts ]] --

local function MakeText(self)
    local text = {Label = self:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"), Mark = self:CreateTexture(nil, "ARTWORK")}
    text.Label:SetJustifyH("LEFT")
    text.Label:SetJustifyV("TOP")
    return text
end

local function MakeBar(self)
    local bar = CreateFrame("StatusBar", nil, self)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetStatusBarColor(0.15, 0.5, 0.15)
    local background = bar:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.5)
    bar.Text = bar:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    bar.Text:SetPoint("CENTER")
    return bar
end

local function OnLinkEnter(self)
    local achievement = addon.Data.Achievements[self.Id]
    if achievement then
        addon.Gui.AchievementTooltip:ShowTooltip(self, achievement)
    end
end

local function OnLinkLeave()
    Krowi_Tooltip:Hide()
end

local function OnLinkClick(self, button)
    local achievement = addon.Data.Achievements[self.Id]
    if not achievement then -- one the addon has no data on
        return
    end
    if button == "RightButton" then
        addon.Slots.AchievementMenu.Open(self, achievement)
    else
        modernWindow.Window:SelectAchievement(achievement)
    end
end

-- Another achievement: an objective or a step of a series
local function MakeLink(self)
    local link = CreateFrame("Button", nil, self)
    link.Window = modernWindow.Window
    link:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    link:SetScript("OnEnter", OnLinkEnter)
    link:SetScript("OnLeave", OnLinkLeave)
    link:SetScript("OnClick", OnLinkClick)
    local highlight = link:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.08)
    link.Icon = link:CreateTexture(nil, "ARTWORK")
    link.Icon:SetPoint("LEFT", 1, 0)
    link.Icon:SetSize(18, 18)
    link.Icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    link.Check = link:CreateTexture(nil, "OVERLAY")
    link.Check:SetPoint("BOTTOMRIGHT", link.Icon, "BOTTOMRIGHT", 3, -3)
    link.Check:SetSize(12, 12)
    link.Check:SetAtlas("common-icon-checkmark")
    link.Label = link:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    link.Label:SetPoint("LEFT", 25, 0)
    link.Label:SetPoint("RIGHT", -2, 0)
    link.Label:SetJustifyH("LEFT")
    link.Label:SetWordWrap(false)
    return link
end

local makers = {Texts = MakeText, Bars = MakeBar, Links = MakeLink}

local function GetPart(self, kind, index)
    local parts = self.Parts[kind]
    if not parts[index] then
        parts[index] = makers[kind](self)
    end
    return parts[index]
end

local function HideFrom(self, kind, index)
    local parts = self.Parts[kind]
    for i = index, #parts do
        if kind == "Texts" then
            parts[i].Label:Hide()
            parts[i].Mark:Hide()
        else
            parts[i]:Hide()
        end
    end
end

local function SetDoneColor(label, isDone)
    if isDone then
        label:SetTextColor(1, 1, 1)
    else
        label:SetTextColor(0.6, 0.6, 0.6)
    end
end

-- [[ Drawing: each returns how far down it came ]] --

local function DrawBars(self, bars, width, y)
    for i, bar in ipairs(bars) do
        local frame = GetPart(self, "Bars", i)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", 0, -y)
        frame:SetSize(min(barWidth, width), barHeight)
        frame:SetMinMaxValues(0, bar.ReqQuantity)
        frame:SetValue(bar.Quantity)
        frame.Text:SetText(bar.Text)
        frame:Show()
        y = y + barHeight + 4
    end
    HideFrom(self, "Bars", #bars + 1)
    return y
end

-- As many columns as the widest fits in, or two by the player's options, which also say what becomes of one that is too long then
local function GetColumns(count, widest, width)
    local columns = min(count, max(1, floor(width / widest)))
    if columns < 2 and addon.Settings.Get("achievements.objectives.forceTwoColumns")
        and count >= addon.Settings.Get("achievements.objectives.forceTwoColumnsThreshold") then
        return 2, addon.Settings.Get("achievements.objectives.criteriaBehaviour")
    end
    return columns
end

local function DrawTexts(self, texts, width, y)
    HideFrom(self, "Texts", #texts + 1)
    if #texts == 0 then
        return y
    end
    local widest = 1
    for i, text in ipairs(texts) do
        local part = GetPart(self, "Texts", i)
        part.Label:SetText(text.Text)
        SetDoneColor(part.Label, text.IsDone)
        widest = max(widest, markWidth + part.Label:GetUnboundedStringWidth() + 8)
        if text.IsDone then
            part.Mark:SetAtlas("common-icon-checkmark")
            part.Mark:SetSize(11, 11)
        else
            part.Mark:SetColorTexture(0.6, 0.6, 0.6)
            part.Mark:SetSize(4, 1)
        end
        part.Label:Show()
        part.Mark:Show()
    end

    local behaviours = addon.Enum.CriteriaBehaviour
    local columns, behaviour = GetColumns(#texts, widest, width)
    local columnWidth = width / columns
    local column, lineHeight = 0, 0
    for i in ipairs(texts) do
        local part = self.Parts.Texts[i]
        local label = part.Label
        local isTooLong = behaviour ~= nil and markWidth + label:GetUnboundedStringWidth() > columnWidth
        local takesLine = isTooLong and behaviour == behaviours.Flexible
        if column >= columns or takesLine and column > 0 then
            column, y, lineHeight = 0, y + lineHeight, 0
        end
        label:SetWordWrap(columns == 1 or takesLine)
        if isTooLong and behaviour == behaviours.Overflow then
            label:SetWidth(0) -- as wide as its text
        else
            label:SetWidth((takesLine and width or columnWidth) - markWidth)
        end
        label:ClearAllPoints()
        label:SetPoint("TOPLEFT", column * columnWidth + markWidth, -y)
        part.Mark:ClearAllPoints()
        part.Mark:SetPoint("CENTER", self, "TOPLEFT", column * columnWidth + 5, -y - 6)
        lineHeight = max(lineHeight, label:GetStringHeight() + 3)
        column = takesLine and columns or column + 1
    end
    return y + lineHeight
end

local function DrawLinks(self, links, width, y)
    for i, link in ipairs(links) do
        local frame = GetPart(self, "Links", i)
        local _, name, _, _, _, _, _, _, _, icon = addon.GetAchievementInfo(link.Id)
        frame.Id, frame.Achievement = link.Id, addon.Data.Achievements[link.Id]
        frame.Icon:SetTexture(icon)
        frame.Icon:SetDesaturated(not link.IsDone)
        frame.Icon:SetAlpha(link.IsDone and 1 or 0.6)
        frame.Check:SetShown(link.IsDone)
        frame.Label:SetText(link.Points and link.Points > 0 and ("%s (%d)"):format(name, link.Points) or name)
        SetDoneColor(frame.Label, link.IsDone)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", (i - 1) % linkColumns * width / linkColumns, -y - floor((i - 1) / linkColumns) * linkHeight)
        frame:SetSize(width / linkColumns, linkHeight)
        frame:Show()
    end
    HideFrom(self, "Links", #links + 1)
    return y + ceil(#links / linkColumns) * linkHeight
end

-- With what the features add below it (Slots.lua, RowBlocks). Returns how high the row becomes, or nil when it has nothing to show that a closed one, closedHeight high, does not
function block:Draw(achievement, width, closedHeight)
    local contents = Read(achievement)
    if not contents then
        return
    end
    self.Achievement, self.Contents = achievement, contents
    local top = 6 + self.OneLine:GetStringHeight() -- of the block in its row: under the name

    self:SetWidth(width) -- the features' blocks go by it
    local added = addon.Slots.RowBlocks.Display(self, achievement, false)
    self.Added = added

    self.Description:SetWidth(width - besideDate + 10)
    self.Description:SetText(contents.Description)
    local y = self.Description:GetStringHeight()
    local hasObjectives = #contents.Texts + #contents.Bars + #contents.Links > 0
    if not hasObjectives and added == 0 and not contents.Reward and top + y <= closedHeight - 3 then
        return
    end

    self.Reward:SetShown(contents.Reward ~= nil)
    if contents.Reward then
        self.Reward:SetWidth(width - besideDate + 10)
        self.Reward:SetText(contents.Reward)
        self.Reward:ClearAllPoints()
        self.Reward:SetPoint("TOPLEFT", 0, -y - 4)
        y = y + 4 + self.Reward:GetStringHeight()
    end
    if hasObjectives or added > 0 then
        y = max(y + gap, belowDate - top)
    end
    y = DrawBars(self, contents.Bars, width, y)
    y = DrawTexts(self, contents.Texts, width, y)
    if #contents.Links > 0 and #contents.Texts + #contents.Bars > 0 then
        y = y + 4
    end
    y = DrawLinks(self, contents.Links, width, y)
    self:SetSize(width, y)
    return max(closedHeight, ceil(top + y + added + bottom))
end

function block:PutOn(row)
    self:SetParent(row)
    self:ClearAllPoints()
    self:SetPoint("TOPLEFT", row.Label, "BOTTOMLEFT", 0, -1)
    self.Description:SetTextColor(row.Description:GetTextColor())
    self:Show()
end

function modernWindow.MakeObjectives(parent)
    local made = CreateFrame("Frame", nil, parent)
    Mixin(made, block)
    made:Hide()
    made.Parts = {Texts = {}, Bars = {}, Links = {}}
    made.OneLine = made:CreateFontString(nil, "ARTWORK", "GameFontNormal") -- measures the name, and shows nothing
    made.OneLine:SetText("X")
    made.OneLine:SetAlpha(0)
    made.Description = made:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    made.Description:SetPoint("TOPLEFT")
    made.Description:SetJustifyH("LEFT")
    made.Reward = made:CreateFontString(nil, "ARTWORK", "GameFontGreenSmall")
    made.Reward:SetJustifyH("LEFT")
    return made
end