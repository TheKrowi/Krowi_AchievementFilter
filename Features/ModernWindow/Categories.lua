local _, addon = ...
local modernWindow = addon.ModernWindow

-- The category list on the left. What it lists, folding and selecting are today's list's own (KrowiAF_CategoriesFrameMixin,
-- Gui/ListContents.lua); here is only how it is drawn: one quiet line of text per category with its counts at the right.

local rowHeight = 21 -- the height of Blizzard's own list highlight
local indentation = 12
local list = CreateFromMixins(KrowiAF_CategoriesFrameMixin)
local row = {}

-- [[ A row ]] --

row.OnEnter = KrowiAF_CategoryButtonMixin.OnEnter
row.OnLeave = KrowiAF_CategoryButtonMixin.OnLeave
row.OnClick = KrowiAF_CategoryButtonMixin.OnClick
row.SetTooltipData = KrowiAF_CategoryButtonMixin.SetTooltipData

local function MakeRow(self)
    Mixin(self, row)
    self:SetScript("OnEnter", self.OnEnter)
    self:SetScript("OnLeave", self.OnLeave)
    self:SetScript("OnClick", self.OnClick)

    self.Selected = self:CreateTexture(nil, "BACKGROUND")
    self.Selected:SetAllPoints()
    self.Selected:SetAtlas("Options_List_Active")
    local highlight = self:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetAtlas("Options_List_Hover")

    self.Arrow = self:CreateTexture(nil, "ARTWORK")
    self.Arrow:SetDesaturated(true)
    self.Arrow:SetAlpha(0.7)
    self.Count = self:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    self.Count:SetPoint("RIGHT", -8, 0)
    self.Label = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.Label:SetJustifyH("LEFT")
    self.Label:SetWordWrap(false)
end

local function SetArrow(self, category, x)
    local children = category.Children
    local canFold = category.ShowCollapseIcon and children and #children > 0
    self.Arrow:SetShown(canFold)
    if canFold then
        local isExpanded = self.Window.Tab:IsExpanded(category)
        self.Arrow:SetAtlas(isExpanded and "friendslist-categorybutton-arrow-down" or "friendslist-categorybutton-arrow-right")
        self.Arrow:SetSize(isExpanded and 10 or 7, isExpanded and 7 or 10)
        self.Arrow:ClearAllPoints()
        self.Arrow:SetPoint("CENTER", self, "LEFT", x + 6, 0)
    end
end

function row:SetCategory(category)
    self.Category = category
    self:SetTooltipData(category)

    local x = 6 + (category.Level - 1) * indentation
    SetArrow(self, category, x)
    self.Label:ClearAllPoints()
    self.Label:SetPoint("LEFT", x + 16, 0)
    self.Label:SetPoint("RIGHT", self.Count, "LEFT", -6, 0)
    self.Label:SetFontObject(category.Parent.TabName ~= nil and "GameFontNormal" or "GameFontHighlight")
    self.Label:SetText(category.Name)
    self.Count:SetText(category.NumOfCompAch .. "/" .. category.NumOfAch)
    self.Selected:SetShown(category == self.Window.Tab.SelectedCategory)
end

-- [[ The list ]] --

-- A click on one, the selected one too, ends a search
function list:SelectCategory(category)
    modernWindow.EndSearch()
    KrowiAF_CategoriesFrameMixin.SelectCategory(self, category)
end

-- Another category was selected: its achievements in the list beside it, none selected
function list:ShowSubFrame()
    self.Window.AchievementsFrame:ClearFullSelection()
    self.Window:ShowSubFrames()
end

-- Drawn when the window opens, not at its own OnShow, so that the achievements come after the counts
function list:OnOpen()
    self:OnChanged()
    addon.Changes.SetSeen(self)
end

-- Where it was scrolled to while it lists the same tab, else at the selected category
function list:OnChanged()
    local window = self.Window
    local isNewData = addon.Changes.HasMissed(self, "Loaded")
    if isNewData then -- the data loaded, or the Watch List was loaded again: the open tab starts over, as in today's window
        window.Tab.SelectedCategory, window.Tab.SelectedAchievement = nil, nil
    end
    local isSameTab = window.Tab == self.ShownTab and not isNewData
    self.ShownTab = window.Tab
    self:Update(nil, isSameTab)
    if not isSameTab and window.Tab.SelectedCategory then
        self.ScrollBox:ScrollToElementData(window.Tab.SelectedCategory, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
    end
end

function modernWindow.MakeCategories(frame, window)
    local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    inset:SetPoint("TOPLEFT", 4, -60)
    inset:SetPoint("BOTTOMLEFT", 4, 5)
    inset:SetWidth(250)

    local made = CreateFrame("Frame", nil, inset)
    made:SetPoint("TOPLEFT", 3, -4)
    made:SetPoint("BOTTOMRIGHT", -4, 4)
    Mixin(made, list)
    window:AddPart("CategoriesFrame", made)

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("Button", function(button, category)
        if not button.Label then
            MakeRow(button)
        end
        button.Window = window
        button:SetCategory(category)
    end)
    modernWindow.AddScrollList(made, view)

    addon.Changes.Listen(made)
    frame.LeftInset = inset
end