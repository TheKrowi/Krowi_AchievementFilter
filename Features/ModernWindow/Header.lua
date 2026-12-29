local _, addon = ...
local modernWindow = addon.ModernWindow
local pointsHeader = addon.Gui.AchievementFrameHeader

-- What stands in the title bar beside the window's own buttons, from the right: the buttons of the features (Slots.lua,
-- HeaderButtons) next to the switch button, what the features have on the addon's tabs only (TabFrames, the arrows of the
-- browsing history) left of the search box, and left of those the player's points, where Compare shows the other's.

-- Before the filter button, which stands left of the last one
function modernWindow.MakeFeatureButtons(frame)
    frame.LastHeaderButton = frame.SwitchButton
    for _, entry in ipairs(addon.Slots.HeaderButtons.Entries) do
        local button = addon.Slots.HeaderButtons.MakeIn(entry, frame)
        if button then
            button:SetScale(0.7) -- as high as the title bar has place for
            button:SetPoint("RIGHT", frame.LastHeaderButton, "LEFT", -4, 0)
            frame.LastHeaderButton = button
        end
    end
end

-- After the search box, and before what ends left of them
function modernWindow.MakeTabFrames(frame, window)
    frame.TabFrames, frame.LeftOfSearch = {}, window.SearchBox
    for _, entry in ipairs(addon.Slots.TabFrames.Entries) do
        local tabFrame = addon.Slots.TabFrames.MakeIn(entry, frame, window)
        if tabFrame then
            tabFrame:SetPoint("RIGHT", frame.LeftOfSearch, "LEFT", -8, 0)
            tinsert(frame.TabFrames, tabFrame)
            frame.LeftOfSearch = tabFrame
        end
    end
end

-- [[ The points ]] --

local points = {ChangeKinds = {"Earned", "Loaded"}}

function points:OnChanged()
    local gameTab = modernWindow.GameTab
    self.Text:SetText(pointsHeader.GetPointsText(gameTab ~= nil and gameTab.Name == "Guild"))
    addon.Changes.SetSeen(self)
end

-- After the compare button
function modernWindow.MakePoints(frame)
    local made = Mixin(CreateFrame("Button", nil, frame), points)
    made:SetHeight(20)
    made:SetPoint("LEFT", frame.CompareButton, "RIGHT", 2, 0)
    made:SetPoint("RIGHT", frame.LeftOfSearch, "LEFT", -12, 0)
    made.Text = made:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    made.Text:SetPoint("LEFT")
    made.Text:SetWordWrap(false)
    local shield = made:CreateTexture(nil, "ARTWORK")
    shield:SetTexture("Interface\\AchievementFrame\\UI-Achievement-TinyShield")
    shield:SetTexCoord(0, 0.625, 0, 0.625)
    shield:SetSize(20, 20)
    shield:SetPoint("LEFT", made.Text, "RIGHT", 3, -1)
    made:SetScript("OnEnter", pointsHeader.ShowPointsTooltip)
    made:SetScript("OnLeave", function() Krowi_Tooltip:Hide() end)
    addon.Changes.Listen(made)
    local function Refresh() made:OnChanged() end
    addon.Settings.OnChange("window.pointsFormat", Refresh)
    if not addon.LoadState.IsCacheBuilt() then -- the login load still adds up the character's points
        addon.LoadState.ContinueOnCacheBuilt(Refresh)
    end
    frame.Points = made
end

-- For the open tab, and for whether a comparison has the place of the points
function modernWindow.UpdateHeader()
    local frame = KrowiAF_ModernWindow
    for _, tabFrame in ipairs(frame.TabFrames) do
        tabFrame:SetShown(not modernWindow.GameTab)
    end
    frame.Points:SetShown(not modernWindow.IsComparing())
    frame.Points:OnChanged()
end