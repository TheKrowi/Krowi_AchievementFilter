local _, addon = ...
local L = addon.L

-- The Report Obtainability window (docs/work/2026-12-12-obtainability-report), in the look of the addon's options window
-- (Krowi_Options, Krowi's choice on 2026-12-12): the game's Options frame, the achievement's name as the page title over
-- the Options divider, section headers, and rows with the name on the left and the control in a column on the right. The
-- facts the game gives, the player's three answers, then GitHub or CurseForge with the boxes to copy. Made on the first
-- Open, never while the files load. An addon-owned frame only: no Blizzard frame is changed, and Escape reaches it
-- through the addon's own closing list (Gui/FramesForClosing.lua). The addon opens no browser and sends nothing.

local reportWindow = addon.Gui.ObtainabilityReport
local report = reportWindow.Report

local frame, achievement, facts
local answers = {}
local destination = "GitHub"
local factRows = {}
local earnedDropdown, destinationDropdown
local whenBox, howBox, githubLink, curseForgeLink, curseForgeText
local githubPart, curseForgePart
local boxes = {}

-- The window and its rows, at the options window's proportions (Krowi_Options RowMixins.lua: the name 16 in, the control
-- column; Kinds.lua: a header 34 high, an option 30)
local width, margin = 640, 28
local nameLeft, controlLeft = 16, 220
local controlWidth = width - 2 * margin - controlLeft - nameLeft
local headerHeight, optionHeight = 34, 30
-- One font in every box, one- and multi-line alike: the facts' values'
local boxFont = GameFontHighlight

-- A box whose text can be selected and copied but not changed: any change is undone
local function KeepText(editBox)
    editBox:HookScript("OnTextChanged", function(self)
        if self.Wanted and self:GetText() ~= self.Wanted then
            self:SetText(self.Wanted)
        end
    end)
    editBox:HookScript("OnEditFocusGained", function(self)
        self:HighlightText()
    end)
    -- The selection goes with the focus, so only the box being copied from shows one
    editBox:HookScript("OnEditFocusLost", function(self)
        self:HighlightText(0, 0)
    end)
end

local function SetKeptText(editBox, text)
    editBox.Wanted = text
    editBox:SetText(text)
    editBox:SetCursorPosition(0)
end

-- [[ Rows ]] --

-- A row of the given height under previous (or at the top of parent), as wide as its parent
local function Row(parent, previous, height)
    local row = CreateFrame("Frame", nil, parent)
    if previous then
        row:SetPoint("TOPLEFT", previous, "BOTTOMLEFT")
        row:SetPoint("TOPRIGHT", previous, "BOTTOMRIGHT")
    else
        row:SetPoint("TOPLEFT")
        row:SetPoint("TOPRIGHT")
    end
    row:SetHeight(height)
    return row
end

local function HeaderRow(parent, previous, text)
    local row = Row(parent, previous, headerHeight)
    row.Text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
    row.Text:SetPoint("BOTTOMLEFT", 6, 6)
    row.Text:SetText(text)
    return row
end

-- An option's name: in the middle of a row of one control, at the top of a taller one
local function OptionRow(parent, previous, text, height)
    local row = Row(parent, previous, height or optionHeight)
    row.Label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.Label:SetJustifyH("LEFT")
    row.Label:SetWordWrap(true)
    row.Label:SetMaxLines(3)
    row.Label:SetWidth(controlLeft - nameLeft - 12)
    if height then
        row.Label:SetPoint("TOPLEFT", nameLeft, -8)
    else
        row.Label:SetPoint("LEFT", nameLeft, 0)
    end
    row.Label:SetText(text)
    return row
end

-- A fact: its value in the control column, the row as tall as the value's lines (Open sets it)
local function FactRow(parent, previous, text)
    local row = OptionRow(parent, previous, text, 26)
    row.Value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.Value:SetJustifyH("LEFT")
    row.Value:SetPoint("TOPLEFT", controlLeft, -8)
    row.Value:SetPoint("RIGHT", -nameLeft, 0)
    return row
end

local function HintRow(parent, previous, text)
    local row = Row(parent, previous, 20)
    local hint = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", controlLeft, -2)
    hint:SetPoint("RIGHT", -nameLeft, 0)
    hint:SetJustifyH("LEFT")
    hint:SetText(text)
    return row
end

-- [[ Controls ]] --

-- The settings dropdown with an arrow on each side, put together as the options window's selects are (Krowi_Options
-- RowFrames.lua, build.Select: DropdownWithSteppersTemplate's pieces with Blizzard's own mixins, the same on Retail and
-- Mists), with one radio per choice; returns the frame, whose Dropdown is the dropdown. Its left arrow starts 2.5 in from
-- the control column, as the options window's do
local iconButtonScripts = {"OnShow", "OnMouseDown", "OnMouseUp", "OnEnter", "OnLeave", "OnEnable", "OnDisable"}

local function IconButton(parent, normalAtlas, disabledAtlas)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(26, 25)
    button.Background = button:CreateTexture(nil, "BACKGROUND")
    button.Background:SetPoint("CENTER")
    button.Icon = button:CreateTexture(nil, "OVERLAY")
    button.Icon:SetPoint("CENTER")
    Mixin(button, WowStyle2IconButtonMixin)
    button.normalAtlas, button.disabledAtlas = normalAtlas, disabledAtlas
    for _, script in ipairs(iconButtonScripts) do
        if button[script] then
            button:SetScript(script, button[script])
        end
    end
    button:OnLoad()
    return button
end

local function Dropdown(row, choices, isSelected, setSelected)
    local select = CreateFrame("Frame", nil, row)
    select:SetSize(250, 26)
    select:SetPoint("LEFT", row, "LEFT", controlLeft + 18.5, 0)
    select.IncrementButton = IconButton(select, "common-dropdown-icon-next", "common-dropdown-icon-next-disabled")
    select.DecrementButton = IconButton(select, "common-dropdown-icon-back", "common-dropdown-icon-back-disabled")
    select.Dropdown = CreateFrame("DropdownButton", nil, select, "WowStyle2DropdownTemplate")
    select.Dropdown:SetSize(220, 26)
    select.Dropdown:SetPoint("CENTER")
    Mixin(select, DropdownWithSteppersMixin)
    select:OnLoad()
    -- An arrow's click picks the next radio through DropdownButtonMixin:Pick, which updates the text but not the arrows:
    -- only a pick in the open menu signals the update that sets them (Blizzard_Menu DropdownButton.lua, OnMenuResponse).
    -- So every set signals it; the options window gets the same from its row refresh after a change
    local function Set(value)
        setSelected(value)
        select.Dropdown:SignalUpdate()
    end
    select.Dropdown:SetupMenu(function(_, rootDescription)
        for _, choice in ipairs(choices) do
            rootDescription:CreateRadio(choice.Text, isSelected, Set, choice.Value)
        end
    end)
    return select
end

-- The options window's inner frame (Options_InnerFrame), drawn in slices as Krowi_Options WindowLayout.lua draws it: the
-- shaded edges keep their size and only the flat part stretches. The cuts are its, measured on the atlas: x from, x to,
-- and y from, y to, in the atlas's pixels; each slice spans from an edge of the frame and an offset to another
local innerColumns = {
    {Atlas = {0, 30}, Anchors = {"LEFT", 0, "LEFT", 30}},
    {Atlas = {201, 856}, Anchors = {"LEFT", 30, "RIGHT", -30}},
    {Atlas = {856, 886}, Anchors = {"RIGHT", -30, "RIGHT", 0}}
}
local innerRows = {
    {Atlas = {0, 90}, Anchors = {"TOP", 0, "TOP", -90}},
    {Atlas = {90, 440}, Anchors = {"TOP", -90, "BOTTOM", 178}},
    {Atlas = {440, 618}, Anchors = {"BOTTOM", 178, "BOTTOM", 0}}
}

local function InnerFrame(window)
    local info = C_Texture.GetAtlasInfo("Options_InnerFrame")
    if not info then
        return
    end
    local function U(x) return info.leftTexCoord + (info.rightTexCoord - info.leftTexCoord) * x / info.width end
    local function V(y) return info.topTexCoord + (info.bottomTexCoord - info.topTexCoord) * y / info.height end
    local inner = CreateFrame("Frame", nil, window)
    inner:SetPoint("TOPLEFT", 17, -26)
    inner:SetPoint("BOTTOMRIGHT", -17, 42)
    for _, column in ipairs(innerColumns) do
        for _, row in ipairs(innerRows) do
            -- Under the window's text: the game draws its text in child frames above the art
            local slice = window:CreateTexture(nil, "BACKGROUND", nil, 1)
            slice:SetTexture(info.file or info.filename)
            slice:SetTexCoord(U(column.Atlas[1]), U(column.Atlas[2]), V(row.Atlas[1]), V(row.Atlas[2]))
            slice:SetPoint("TOPLEFT", inner, row.Anchors[1] .. column.Anchors[1], column.Anchors[2], row.Anchors[2])
            slice:SetPoint("BOTTOMRIGHT", inner, row.Anchors[3] .. column.Anchors[3], column.Anchors[4], row.Anchors[4])
        end
    end
end

-- An option with the game's rounded box (Templates.xml) as tall as the given number of lines of the box font (Krowi,
-- 2026-12-12: 3 for since or until when, 5 for how, 2 for the CurseForge link, 10 for each text to copy); returns the row
-- and the box's edit box. The box's border reaches 5 around its frame
local function BoxRow(parent, previous, text, lines)
    local _, fontHeight = boxFont:GetFont()
    local height = math.ceil(lines * (fontHeight + boxFont:GetSpacing())) + 2
    local row = OptionRow(parent, previous, text, height + 14)
    local scroll = CreateFrame("ScrollFrame", nil, row, "KrowiAF_ObtainabilityReportBoxTemplate")
    scroll:SetPoint("TOPLEFT", controlLeft + 6, -6)
    scroll:SetSize(controlWidth - 12, height)
    scroll.EditBox:SetWidth(controlWidth - 12 - 18)
    scroll.EditBox:SetFontObject(boxFont)
    tinsert(boxes, scroll.EditBox)
    return row, scroll.EditBox
end

-- [[ The window ]] --

-- Fits the window's height to its content: the CurseForge part's last row (the taller part, laid out also while hidden)
-- and the Close button's strip under it. Only once the game has laid it out; until then it keeps the height Make gave it
local function Fit()
    local top, bottom = frame:GetTop(), curseForgePart:GetBottom()
    if top and bottom then
        frame:SetHeight(top - bottom + 56)
    end
end

local function Refresh()
    if not frame or not achievement then
        return
    end
    answers.When = whenBox:GetText()
    answers.How = howBox:GetText()
    SetKeptText(githubLink, report.GitHubLink(facts, answers))
    SetKeptText(curseForgeLink, report.CurseForgeComments)
    SetKeptText(curseForgeText, report.CurseForgeText(facts, answers))
    githubPart:SetShown(destination == "GitHub")
    curseForgePart:SetShown(destination == "CurseForge")
    if frame:IsShown() then
        Fit()
    end
end

-- A part's rows, in a frame as tall as they are
local function Part(parent, previous, build)
    local part = Row(parent, previous, 1)
    local height, last = 0, nil
    for _, make in ipairs(build) do
        last = make(part, last)
        height = height + last:GetHeight()
    end
    part:SetHeight(height)
    return part
end

local function Make()
    frame = CreateFrame("Frame", "KrowiAF_ObtainabilityReport", UIParent, "SettingsFrameTemplate")
    frame:Hide()
    frame:SetSize(width, 700)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame.NineSlice.Text:SetText(L["Report Obtainability"])
    frame.ClosePanelButton:SetScript("OnClick", function() frame:Hide() end)
    InnerFrame(frame)
    -- A box keeps the keyboard, and its selection, until something takes it: a click elsewhere in the window or closing it
    -- does
    local function ClearFocus()
        for _, box in ipairs(boxes) do
            box:ClearFocus()
        end
    end
    frame:SetScript("OnMouseDown", ClearFocus)
    frame:HookScript("OnHide", ClearFocus)

    -- The page title and the divider under it, as the options window draws them
    frame.PageTitle = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
    frame.PageTitle:SetPoint("TOPLEFT", margin + 7, -40)
    frame.PageTitle:SetPoint("RIGHT", -margin - 7, 0)
    frame.PageTitle:SetJustifyH("LEFT")
    frame.PageTitle:SetWordWrap(false)
    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetAtlas("Options_HorizontalDivider", true)
    divider:SetWidth(width - 2 * margin)
    divider:SetPoint("TOP", 0, -68)

    local page = CreateFrame("Frame", nil, frame)
    page:SetPoint("TOPLEFT", margin, -74)
    page:SetPoint("BOTTOMRIGHT", -margin, 48)

    -- The facts from the game
    local previous = HeaderRow(page, nil, L["Report From The Game"])
    for _, fact in ipairs({
        {Key = "Client", Text = L["Report Client"]},
        {Key = "AddonVersion", Text = L["Report Addon"]},
        {Key = "AddonSays", Text = L["Report Addon Says"]}
    }) do
        previous = FactRow(page, previous, fact.Text)
        factRows[fact.Key] = previous
    end

    -- What the player knows
    previous = HeaderRow(page, previous, L["Report What You Know"])
    previous = OptionRow(page, previous, L["Report Can It Still Be Earned"])
    local choices = {}
    for _, value in ipairs({report.Answers.Yes, report.Answers.No, report.Answers.Event, report.Answers.NotSure}) do
        tinsert(choices, {Value = value, Text = L[report.AnswerKeys[value]]})
    end
    earnedDropdown = Dropdown(previous, choices,
        function(value) return answers.StillEarnable == value end,
        function(value)
            answers.StillEarnable = value
            Refresh()
        end)
    previous, whenBox = BoxRow(page, previous, L["Report Since Or Until When"], 3)
    whenBox:HookScript("OnTextChanged", Refresh)
    previous, howBox = BoxRow(page, previous, L["Report How Do You Know"], 5)
    howBox:HookScript("OnTextChanged", Refresh)

    -- Where it goes: the header holds the choice, as the options window's family headings hold their buttons
    previous = HeaderRow(page, previous, L["Report Send It Through"])
    destinationDropdown = Dropdown(previous, {{Value = "GitHub", Text = "GitHub"}, {Value = "CurseForge", Text = "CurseForge"}},
        function(value) return destination == value end,
        function(value)
            destination = value
            Refresh()
        end)
    destinationDropdown:ClearAllPoints()
    destinationDropdown:SetPoint("BOTTOMLEFT", previous, "BOTTOMLEFT", controlLeft + 18.5, 2)
    local header = previous
    -- The menu suite's arrows scenario clicks them (Tests/Menu.lua, gameEnv.Arrows)
    frame.EarnedSelect, frame.DestinationSelect = earnedDropdown, destinationDropdown

    githubPart = Part(page, header, {
        function(part, last)
            local row
            row, githubLink = BoxRow(part, last, L["Report GitHub Link"], 10)
            KeepText(githubLink)
            return row
        end,
        function(part, last) return HintRow(part, last, L["Report GitHub Hint"]) end
    })
    curseForgePart = Part(page, header, {
        function(part, last)
            local row
            row, curseForgeLink = BoxRow(part, last, L["Report CurseForge Link"], 2)
            KeepText(curseForgeLink)
            return row
        end,
        function(part, last) return HintRow(part, last, L["Report CurseForge Link Hint"]) end,
        function(part, last)
            local row
            row, curseForgeText = BoxRow(part, last, L["Report CurseForge Text"], 10)
            KeepText(curseForgeText)
            return row
        end,
        function(part, last) return HintRow(part, last, L["Report CurseForge Text Hint"]) end
    })

    local close = CreateFrame("Button", nil, frame, "UIPanelButtonNoTooltipTemplate")
    close:SetSize(96, 22)
    close:SetPoint("BOTTOMRIGHT", -26, 16)
    close:SetText(CLOSE)
    close:SetScript("OnClick", function() frame:Hide() end)

    addon.Gui:RegisterFrameForClosing(frame)
end

-- The first Open in combat waits for its end: Retail's DropdownWithSteppersMixin:OnLoad marks its arrows for the game's
-- gamepad navigation through a secure helper that refuses in combat and prints "Interface action failed because of an
-- AddOn" (Blizzard_GamepadSmartNavigation/SecureHelper.lua; krowi:taint-reviewer, 2026-12-14). Made once, so a later
-- Open in combat is fine
local pendingAchievement, combatWaiter

local function OpenAfterCombat(achievement)
    pendingAchievement = achievement
    if not combatWaiter then
        combatWaiter = CreateFrame("Frame")
        combatWaiter:SetScript("OnEvent", function(self)
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
            local waiting = pendingAchievement
            pendingAchievement = nil
            if waiting then
                reportWindow:Open(waiting)
            end
        end)
    end
    combatWaiter:RegisterEvent("PLAYER_REGEN_ENABLED")
end

-- Opens the window for an achievement, its answers cleared; nil while the first Open waits for combat to end
function reportWindow:Open(selectedAchievement)
    if not frame and InCombatLockdown() then
        OpenAfterCombat(selectedAchievement)
        return
    end
    if not frame then
        Make()
    end
    achievement = selectedAchievement
    facts = report.Facts(achievement)
    -- Not sure until the player says otherwise (Krowi, 2026-12-12)
    answers = {StillEarnable = report.Answers.NotSure}
    local _, name = addon.GetAchievementInfo(achievement.Id)
    frame.PageTitle:SetText(("%s (%d)"):format(name or "?", achievement.Id))
    for key, row in next, factRows do
        row.Value:SetText(facts[key])
        row:SetHeight(math.max(26, row.Value:GetStringHeight() + 12))
    end
    whenBox:SetText("")
    howBox:SetText("")
    earnedDropdown.Dropdown:GenerateMenu()
    destinationDropdown.Dropdown:GenerateMenu()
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