local _, addon = ...
local modernWindow = addon.ModernWindow
local savedData = addon.SavedVariables.SavedData

-- The window's frame: made at its first opening, never at login. Placed against the screen, never against Blizzard's
-- frame, and never entered in UIPanelWindows, so nothing Blizzard protects in combat has a say in it.

local width, height = 703, 606 -- Blizzard's Collections window
local positionKey = "ModernWindow" -- in the saved positions (gui:SetFrameToLastPosition)
local todaysWidth = 768 -- Blizzard's achievement frame before it is loaded
local gap = 8
local frame

-- Where today's window ends on the right and where its top is, against the screen's top left corner: from where it stands
-- once it exists, else from its saved or default place. Always as wide as it is on the addon's tabs: the frame has that
-- width only while one of them is open
local function GetTodaysEdge()
    local fullWidth = todaysWidth + addon.Settings.Get("window.categoriesFrameWidthOffset") + addon.Settings.Get("window.achievementsFrameWidthOffset")
    local left, top = AchievementFrame and AchievementFrame:GetLeft(), AchievementFrame and AchievementFrame:GetTop()
    if left and top then
        local scale = AchievementFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        return (left + fullWidth) * scale, top * scale - UIParent:GetHeight()
    end
    local place = (savedData.Get("RememberLastPosition") or {}).AchievementWindow or {X = 96, Y = -116}
    return place.X + fullWidth, place.Y
end

-- The first time: right of today's window when that fits on the screen, else in the middle
local function PlaceFirstTime(self)
    self:ClearAllPoints()
    local x, y = GetTodaysEdge()
    x = x + gap
    if x + width <= UIParent:GetWidth() then
        self:SetPoint("TOPLEFT", x, y)
    else
        self:SetPoint("CENTER")
    end
end

-- Afterwards where it stood last, moved by the player or not
local function SavePlace()
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        savedData.SetPosition(positionKey, {X = left, Y = top - UIParent:GetHeight()})
    end
end

local function OnDragStart(self)
    if self:IsMovable() then
        self:StartMoving()
    end
end

local function OnDragStop(self)
    if not self:IsMovable() then -- the game refuses SetUserPlaced then
        return
    end
    self:StopMovingOrSizing()
    self:SetUserPlaced(false) -- the addon remembers it, not the game's layout cache
    SavePlace()
end

local function DrawTab()
    frame.TabStrip:Update()
    local window = modernWindow.Window
    if modernWindow.GameTab then
        modernWindow.DrawGameTab()
    else
        modernWindow.ShowLists()
        window.CategoriesFrame:OnOpen()
    end
    if window.AchievementsFrame:IsShown() then -- on a tab of the game's only while a search shows its results
        window.AchievementsFrame:OnOpen()
    end
end

local function OnShow()
    PlaySound(SOUNDKIT.ACHIEVEMENT_MENU_OPEN)
    DrawTab()
end

local function OnHide(self)
    self:StopMovingOrSizing() -- closed halfway a drag
    SavePlace()
    PlaySound(SOUNDKIT.ACHIEVEMENT_MENU_CLOSE)
end

-- The X, told by Blizzard's close button; false keeps it from HideUIPanel, which refuses in combat
local function OnClose()
    frame:Hide()
    return false
end

local function Make()
    local made = CreateFrame("Frame", "KrowiAF_ModernWindow", UIParent, "PortraitFrameTemplate")
    made:Hide() -- before it is registered for Escape, so that its first Show counts as one
    made:SetSize(width, height)
    made:SetToplevel(true)
    made:SetClampedToScreen(true)
    made:EnableMouse(true)
    made:RegisterForDrag("LeftButton")
    made:SetTitle(addon.L["Achievements"])
    made:SetPortraitToAsset("Interface\\Icons\\Achievement_Dungeon_Heroic_GloryoftheRaider")
    made.onCloseCallback = OnClose
    made.ResetPosition = PlaceFirstTime -- for the shared call below, when no place is saved
    local window = modernWindow.NewWindow()
    modernWindow.MakeCategories(made, window) -- first: it is redrawn first, and its counts merge the small categories
    modernWindow.MakeAchievements(made, window)
    modernWindow.MakeTabs(made)
    modernWindow.MakeSwitchButton(made)
    modernWindow.MakeFeatureButtons(made) -- next to the switch button
    modernWindow.MakeFilterButton(made) -- next to those
    modernWindow.MakeSearch(made, window) -- next to the filter button
    modernWindow.MakeTabFrames(made, window) -- next to the search box
    modernWindow.MakeCompareButton(made) -- from the left up to those
    modernWindow.MakePoints(made) -- where a comparison shows the other's
    made:SetScript("OnDragStart", OnDragStart)
    made:SetScript("OnDragStop", OnDragStop)
    made:SetScript("OnShow", OnShow)
    made:SetScript("OnHide", OnHide)
    window.Frame = made
    addon.Gui:SetFrameToLastPosition(made, positionKey)
    addon.Gui:RegisterFrameForClosing(made)
    return made
end

function modernWindow.IsShown()
    return frame ~= nil and frame:IsShown()
end

-- Nil before the first opening
function modernWindow.GetOpenTabName()
    local gameTab, window = modernWindow.GameTab, modernWindow.Window
    return gameTab and gameTab.Name or window and window.Tab and window.Tab.Name
end

-- Also for who only needs to know what it has open: made, but not shown
function modernWindow.GetWindow()
    frame = frame or Make()
    return modernWindow.Window
end

-- tabName: nil for the tab it last had, or the first one with a button; one that is named ends a search. Only the tab it
-- opens on is counted and drawn
function modernWindow.Open(tabName)
    frame = frame or Make()
    local window, openName = modernWindow.Window, modernWindow.GetOpenTabName()
    if openName and tabName then
        modernWindow.EndSearch()
    end
    local name = tabName or openName or modernWindow.GetShownTabs()[1] or "Expansions"
    modernWindow.GameTab = modernWindow.GameTabs[name]
    if not modernWindow.GameTab then
        window:OpenTab(name)
    elseif not window.Tab then
        window:OpenTab("Expansions") -- beneath it: the shared code asks for one
    end
    frame:SetMovable(addon.Settings.Get("window.movable"))
    if frame:IsShown() then
        if name ~= openName then
            DrawTab()
        end
    else
        frame:Show()
    end
    frame:Raise()
end

function modernWindow.Close()
    frame:Hide()
end

function modernWindow.Toggle()
    if modernWindow.IsShown() then
        modernWindow.Close()
    else
        modernWindow.Open()
    end
end