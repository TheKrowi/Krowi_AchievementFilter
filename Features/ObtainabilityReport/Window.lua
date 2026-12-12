local _, addon = ...
local L = addon.L

-- The Report Obtainability window (docs/work/2026-12-12-obtainability-report, the mock Krowi drew on 2026-12-12): the
-- facts the game gives, the player's three answers, then GitHub or CurseForge with the boxes to copy. Made on the first
-- Open, never while the files load. An addon-owned frame only: no Blizzard frame is changed, and Escape reaches it
-- through the addon's own closing list (Gui/FramesForClosing.lua). The addon opens no browser and sends nothing.

local reportWindow = addon.Gui.ObtainabilityReport
local report = reportWindow.Report

local frame, achievement, facts
local answers = {}
local destination = "GitHub"
local factValues, answerButtons, destinationButtons = {}, {}, {}
local whenBox, howBox, githubLink, curseForgeLink, curseForgeText
local githubPart, curseForgePart, lastHint

local width, padding, labelWidth = 520, 14, 130
local boxWidth = width - 2 * padding - 23

-- The text window's black backdrop and grey border (Gui/TextFrame/TextFrame.lua), so the one-line boxes look and line up
-- as the multi-line ones do
local backdrop = {
    bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
    edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]], edgeSize = 16,
    insets = {left = 4, right = 3, top = 4, bottom = 3}
}

-- A box whose text can be selected and copied but not changed: any change is undone. Hooked, not set: the scrolling
-- box's own OnTextChanged keeps its scroll range
local function KeepText(editBox)
    editBox:HookScript("OnTextChanged", function(self)
        if self.Wanted and self:GetText() ~= self.Wanted then
            self:SetText(self.Wanted)
        end
    end)
    editBox:HookScript("OnEditFocusGained", function(self)
        self:HighlightText()
    end)
end

local function SetKeptText(editBox, text)
    editBox.Wanted = text
    editBox:SetText(text)
    editBox:SetCursorPosition(0)
end

-- Fits the window's height to its content: the CurseForge part's last line (the taller part, laid out also while
-- hidden), 8 below it, and the space under the body. Only once the game has laid it out; until then it keeps the
-- height Make gave it
local function Fit()
    local top, bottom = frame:GetTop(), lastHint:GetBottom()
    local bodyBottom, frameBottom = frame.Body:GetBottom(), frame:GetBottom()
    if top and bottom and bodyBottom and frameBottom then
        frame:SetHeight(top - bottom + 8 + (bodyBottom - frameBottom))
    end
end

local function Refresh()
    if not frame or not achievement then
        return
    end
    answers.When = whenBox:GetText()
    answers.How = howBox:GetText()
    SetKeptText(githubLink:GetEditBox(), report.GitHubLink(facts, answers))
    SetKeptText(curseForgeLink, report.CurseForgeComments)
    SetKeptText(curseForgeText:GetEditBox(), report.CurseForgeText(facts, answers))
    githubPart:SetShown(destination == "GitHub")
    curseForgePart:SetShown(destination == "CurseForge")
    for value, button in next, answerButtons do
        button:SetChecked(answers.StillEarnable == value)
    end
    for value, button in next, destinationButtons do
        button:SetChecked(destination == value)
    end
    if frame:IsShown() then
        Fit()
    end
end

local function Heading(text, anchor, offsetY, offsetX)
    local heading = frame.Body:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    heading:SetPoint("TOPLEFT", anchor, anchor == frame.Body and "TOPLEFT" or "BOTTOMLEFT", offsetX or 0, offsetY)
    heading:SetText(text)
    return heading
end

local function Label(parent, text, anchor, offsetY, offsetX)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", offsetX or 0, offsetY)
    label:SetText(text)
    return label
end

local function Hint(parent, text, anchor)
    local hint = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -3)
    hint:SetText(text)
    return hint
end

-- A row of radio buttons under anchor; returns the last button
local function RadioRow(parent, anchor, choices, buttons, onClick)
    local previous
    for _, choice in ipairs(choices) do
        local button = CreateFrame("CheckButton", nil, parent, "UIRadioButtonTemplate")
        if previous then
            button:SetPoint("LEFT", previous.Label, "RIGHT", 16, 0)
        else
            button:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
        end
        button.Label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        button.Label:SetPoint("LEFT", button, "RIGHT", 4, 0)
        button.Label:SetText(choice.Text)
        button:SetHitRectInsets(0, -(button.Label:GetStringWidth() + 4), 0, 0)
        button:SetScript("OnClick", function()
            onClick(choice.Value)
            Refresh()
        end)
        buttons[choice.Value] = button
        previous = button
    end
    return buttons[choices[1].Value]
end

-- A multi-line box of the given height under anchor (the text window's box, Gui/TextFrame/TextFrame.lua)
local function TextBox(parent, anchor, height, onTextChanged)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
    holder:SetSize(boxWidth + 3, height)
    local box = addon.Gui.TextFrame.NewTextBox(parent, holder, onTextChanged)
    return box, holder
end

-- A one-line box under anchor, in the multi-line box's border and at its left edge; returns the edit box and its border
local function LineBox(parent, anchor)
    local border = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    border:SetBackdrop(backdrop)
    border:SetBackdropColor(0, 0, 0)
    border:SetBackdropBorderColor(0.4, 0.4, 0.4)
    border:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    border:SetSize(boxWidth, 28)
    local box = CreateFrame("EditBox", nil, border)
    box:SetPoint("TOPLEFT", 8, -4)
    box:SetPoint("BOTTOMRIGHT", -8, 4)
    box:SetFontObject(ChatFontNormal)
    box:SetAutoFocus(false)
    box:SetScript("OnEscapePressed", box.ClearFocus)
    box:SetScript("OnEnterPressed", box.ClearFocus)
    return box, border
end

local function Make()
    frame = CreateFrame("Frame", "KrowiAF_ObtainabilityReport", UIParent, "ButtonFrameTemplate")
    frame:SetSize(width, 640)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetTitle(L["Report Obtainability"])
    ButtonFrameTemplate_HidePortrait(frame)
    ButtonFrameTemplate_HideAttic(frame)
    frame:Hide()

    local body = CreateFrame("Frame", nil, frame.Inset)
    body:SetPoint("TOPLEFT", padding - 4, -10)
    body:SetPoint("BOTTOMRIGHT", -padding + 4, 10)
    frame.Body = body

    -- The facts from the game
    -- Each row goes under the value above it, which can wrap onto more lines than its label
    local heading = Heading(L["Report From The Game"], body, 0)
    local previous
    for _, fact in ipairs({
        {Key = "Achievement", Text = L["Report Achievement"]},
        {Key = "Client", Text = L["Report Client"]},
        {Key = "AddonVersion", Text = L["Report Addon"]},
        {Key = "AddonSays", Text = L["Report Addon Says"]}
    }) do
        local label = previous and Label(body, fact.Text, previous, -4, -(labelWidth + 6))
            or Label(body, fact.Text, heading, -6)
        label:SetWidth(labelWidth)
        label:SetJustifyH("LEFT")
        local value = body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        value:SetPoint("TOPLEFT", label, "TOPRIGHT", 6, 0)
        value:SetPoint("RIGHT", body, "RIGHT")
        value:SetJustifyH("LEFT")
        factValues[fact.Key] = value
        previous = value
    end

    -- What the player knows
    heading = Heading(L["Report What You Know"], previous, -14, -(labelWidth + 6))
    local label = Label(body, L["Report Can It Still Be Earned"], heading, -6)
    local choices = {}
    for _, value in ipairs({report.Answers.Yes, report.Answers.No, report.Answers.Event, report.Answers.NotSure}) do
        tinsert(choices, {Value = value, Text = L[report.AnswerKeys[value]]})
    end
    local radio = RadioRow(body, label, choices, answerButtons, function(value) answers.StillEarnable = value end)
    label = Label(body, L["Report Since Or Until When"], radio, -8)
    local holder
    whenBox, holder = LineBox(body, label)
    whenBox:SetScript("OnTextChanged", Refresh)
    label = Label(body, L["Report How Do You Know"], holder, -8)
    howBox, holder = TextBox(body, label, 54, Refresh)

    -- Where it goes
    heading = Heading(L["Report Send It Through"], holder, -14)
    radio = RadioRow(body, heading, {{Value = "GitHub", Text = "GitHub"}, {Value = "CurseForge", Text = "CurseForge"}},
        destinationButtons, function(value) destination = value end)

    githubPart = CreateFrame("Frame", nil, body)
    githubPart:SetPoint("TOPLEFT", radio, "BOTTOMLEFT", 0, -8)
    githubPart:SetPoint("BOTTOMRIGHT")
    label = Label(githubPart, L["Report GitHub Link"], githubPart, 0)
    label:SetPoint("TOPLEFT")
    githubLink, holder = TextBox(githubPart, label, 66)
    KeepText(githubLink:GetEditBox())
    Hint(githubPart, L["Report GitHub Hint"], holder)

    curseForgePart = CreateFrame("Frame", nil, body)
    curseForgePart:SetAllPoints(githubPart)
    label = Label(curseForgePart, L["Report CurseForge Link"], curseForgePart, 0)
    label:SetPoint("TOPLEFT")
    curseForgeLink, holder = LineBox(curseForgePart, label)
    KeepText(curseForgeLink)
    local hint = Hint(curseForgePart, L["Report CurseForge Link Hint"], holder)
    label = Label(curseForgePart, L["Report CurseForge Text"], hint, -8)
    curseForgeText, holder = TextBox(curseForgePart, label, 66)
    KeepText(curseForgeText:GetEditBox())
    -- The CurseForge part is the taller one: the window's height is fitted to its last line
    lastHint = Hint(curseForgePart, L["Report CurseForge Text Hint"], holder)

    addon.Gui:RegisterFrameForClosing(frame)
end

-- Opens the window for an achievement, its answers cleared
function reportWindow:Open(selectedAchievement)
    if not frame then
        Make()
    end
    achievement = selectedAchievement
    facts = report.Facts(achievement)
    answers = {}
    for key, value in next, facts do
        if factValues[key] then
            factValues[key]:SetText(value)
        end
    end
    whenBox:SetText("")
    howBox:SetText("")
    Refresh()
    frame:Show()
    Fit()
    return frame
end

function reportWindow:Close()
    if frame then
        frame:Hide()
    end
end