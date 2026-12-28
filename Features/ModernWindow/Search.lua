local _, addon = ...
local modernWindow = addon.ModernWindow
local achievementSearch = addon.Gui.AchievementSearch

-- The search box: what it finds takes the place of the achievements on the right while it holds enough text (the list's
-- ShowResults), whatever tab is open. It finds what today's does and knows nothing of that one's text.

local function Search(self)
    local text = self:GetText()
    if text ~= self.SearchedText then -- the game also tells of a text that is the same
        self.SearchedText = text
        self.Window.AchievementsFrame:ShowResults(achievementSearch.IsLongEnough(text) and text or nil)
    end
end

-- Another way of searching was chosen in today's window since
local function OnFocusGained(self)
    if addon.SearchOptions.Changed then
        self.SearchedText = nil
        Search(self)
    end
end

-- The first Escape empties it, the next lets it go, and only then one closes the window
local function OnEscapePressed(self)
    if self:GetText() ~= "" then
        self:SetText("")
        Search(self)
    else
        self:ClearFocus()
    end
end

local function OnMouseDown(self, button)
    if button == "RightButton" and addon.Settings.Get("searchBox.clearOnRightClick") then
        self:SetText("")
        Search(self)
    end
end

-- The player goes somewhere: the list shows achievements of the open tab again
function modernWindow.EndSearch()
    local box = modernWindow.Window.SearchBox
    box:SetText("")
    box:ClearFocus()
    Search(box)
end

function modernWindow.MakeSearch(frame, window)
    local box = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
    box:SetSize(180, 20)
    box:SetPoint("RIGHT", frame.FilterButton, "LEFT", -10, 0)
    box:SetMaxLetters(40)
    box.SearchedText = ""
    box:HookScript("OnTextChanged", Search)
    box:HookScript("OnEditFocusGained", OnFocusGained)
    box:SetScript("OnEscapePressed", OnEscapePressed)
    box:SetScript("OnEnterPressed", box.ClearFocus)
    box:HookScript("OnMouseDown", OnMouseDown)
    window:AddPart("SearchBox", box)
end