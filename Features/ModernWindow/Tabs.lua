local _, addon = ...
local modernWindow = addon.ModernWindow

-- The tabs along the bottom edge: the addon's own, those plugins register (Api/TabDataApi.lua) and the game's (GameTabs.lua), in the order and with
-- the switch the player gave each in the options. Nothing announces a change of those, so the buttons are set anew at each
-- opening and each click on a tab. A hidden tab loses its button only: what is open stays open.

local spacing = 3 -- Blizzard's between two tabs
local overhang = 30 -- how far the buttons reach below the window
local strip = {}

local function GetTabData(name)
    return modernWindow.GameTabs[name] or addon.Tabs[name]
end

-- The names of the tabs with a button, in the player's order
function modernWindow.GetShownTabs()
    local names, places, count = {}, {}, 0
    local function Add(name)
        count = count + 1
        local tab = GetTabData(name)
        local addonName = tab.AddonName
        if addon.Settings.GetEntry("tabs.show", addonName, name) and (not tab.IsAvailable or tab.IsAvailable()) then
            tinsert(names, name)
            -- two in one place keep the order they were registered in
            places[name] = (addon.Settings.GetEntry("tabs.order", addonName, name) or #addon.TabsOrder) + count / 1000
        end
    end
    for _, name in ipairs(addon.TabsOrder) do
        Add(name)
    end
    for _, name in ipairs(modernWindow.GameTabsOrder) do
        Add(name)
    end
    sort(names, function(a, b) return places[a] < places[b] end)
    return names
end

-- The width at which the widest are cut so that all fit side by side; nil when they fit as they are
local function GetWidthThatFits(widths, available)
    sort(widths)
    for i, width in ipairs(widths) do
        local share = available / (#widths - i + 1)
        if width > share then
            return share
        end
        available = available - width
    end
end

local function OnClick(self)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    modernWindow.Open(self.Name)
end

-- The whole name when it is cut. The addon's own tooltip: Blizzard's can be tainted from addon code (WoWUIBugs #811)
local function OnEnter(self)
    if self.Text:IsTruncated() then
        Krowi_Tooltip:SetOwner(self, "ANCHOR_RIGHT")
        Krowi_Tooltip:SetText(self.Text:GetText(), 1, 1, 1)
        Krowi_Tooltip:Show()
    end
end

local function OnLeave()
    Krowi_Tooltip:Hide()
end

local function GetButton(self, index)
    local button = self.Buttons[index]
    if not button then
        button = CreateFrame("Button", nil, self, "PanelTabButtonTemplate")
        button:SetScript("OnClick", OnClick)
        button:SetScript("OnEnter", OnEnter)
        button:SetScript("OnLeave", OnLeave)
        if index == 1 then
            button:SetPoint("TOPLEFT")
        else
            button:SetPoint("TOPLEFT", self.Buttons[index - 1], "TOPRIGHT", spacing, 0)
        end
        self.Buttons[index] = button
    end
    return button
end

local function Fit(self, count)
    local widths = {}
    self.maxTabWidth = nil -- Blizzard's buttons read it from their parent
    for index = 1, count do
        PanelTemplates_TabResize(self.Buttons[index])
        widths[index] = self.Buttons[index]:GetWidth()
    end
    self.maxTabWidth = GetWidthThatFits(widths, self:GetWidth() - (count - 1) * spacing)
    if self.maxTabWidth then
        for index = 1, count do
            PanelTemplates_TabResize(self.Buttons[index], nil, nil, nil, self.maxTabWidth)
        end
    end
end

function strip:Update()
    local names, openName = modernWindow.GetShownTabs(), modernWindow.GetOpenTabName()
    for index, name in ipairs(names) do
        local button = GetButton(self, index)
        button.Name = name
        button:SetText(GetTabData(name).Text)
        button:Show()
        if name == openName then
            PanelTemplates_SelectTab(button)
        else
            PanelTemplates_DeselectTab(button)
        end
    end
    for index = #names + 1, #self.Buttons do
        self.Buttons[index]:Hide()
    end
    Fit(self, #names)
end

function modernWindow.MakeTabs(frame)
    local made = Mixin(CreateFrame("Frame", nil, frame), strip)
    made:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 11, 2)
    made:SetSize(frame:GetWidth() - 22, overhang)
    made.Buttons = {}
    frame.TabStrip = made
    frame:SetClampRectInsets(0, 0, 0, -overhang) -- the buttons stay on the screen too
end