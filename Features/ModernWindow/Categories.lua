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

-- The category's achievements in the list beside it
function list:ShowSubFrame()
    self.Window:ShowSubFrames()
end

-- Drawn when the window opens, not at its own OnShow, so that the achievements come after the counts
function list:OnOpen()
    self:OnChanged()
    addon.Changes.SetSeen(self)
end

function list:OnChanged()
    local isNewData = addon.Changes.HasMissed(self, "Loaded")
    if isNewData then -- the data loaded, or was loaded again: the window starts over at its first category
        self.Window.Tab.SelectedCategory = nil
    end
    self:Update(nil, not isNewData)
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

    made.ScrollBar = CreateFrame("EventFrame", nil, made, "MinimalScrollBar")
    made.ScrollBar:SetPoint("TOPRIGHT", -4, -4)
    made.ScrollBar:SetPoint("BOTTOMRIGHT", -4, 4)
    made.ScrollBox = CreateFrame("Frame", nil, made, "WowScrollBoxList")
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("Button", function(button, category)
        if not button.Label then
            MakeRow(button)
        end
        button.Window = window
        button:SetCategory(category)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(made.ScrollBox, made.ScrollBar, view)
    ScrollUtil.AddManagedScrollBarVisibilityBehavior(made.ScrollBox, made.ScrollBar,
        {CreateAnchor("TOPLEFT", made, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", made, "BOTTOMRIGHT", -18, 0)},
        {CreateAnchor("TOPLEFT", made, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", made, "BOTTOMRIGHT", 0, 0)})

    addon.Changes.Listen(made)
    frame.LeftInset = inset
end