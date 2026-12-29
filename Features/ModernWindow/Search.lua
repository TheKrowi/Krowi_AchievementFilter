local _, addon = ...
local modernWindow = addon.ModernWindow
local achievementSearch = addon.Gui.AchievementSearch

-- The search box: what it finds takes the place of the achievements on the right while it holds enough text (the list's
-- ShowResults), whatever tab is open. It finds what today's does and knows nothing of that one's text.

-- What decides on a search beside the text: set in the menu of either window, the options or by a change of profile
local function GetSearchedIn()
    local search = addon.Settings.GetObject("search")
    return strjoin(",", tostringall(search.SearchIds, search.SearchNames, search.SearchDescriptions, search.SearchCriteria, search.SearchRewards,
        addon.Settings.Get("searchBox.onlySearchFiltered"), addon.Settings.Get("searchBox.excludeExcluded")))
end

-- Not for a text that is the same, which the game also tells of. Marked as searched last, so one the game stopped is not
local function Search(self)
    local text = self:GetText()
    if text ~= self.SearchedText then
        self.Window.AchievementsFrame:ShowResults(achievementSearch.IsLongEnough(text) and text or nil)
        self.SearchedText, self.SearchedIn = text, GetSearchedIn()
    end
end

-- After the player chose another way of searching, here or while the text stood here
local function SearchAgain(self)
    if self.SearchedIn ~= GetSearchedIn() then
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

-- In place of the magnifying glass, as in today's window, with the same menu
local function MakeOptionsButton(box)
    local button = CreateFrame("DropDownToggleButton", nil, box, "KrowiAF_SearchOptionsMenuButton_Template")
    button:SetPoint("LEFT", -6, 0)
    button.OnPicked = function() SearchAgain(box) end
    button:Show()
    box.OptionsButton = button
end

function modernWindow.MakeSearch(frame, window)
    local box = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
    box:SetSize(160, 20)
    box:SetPoint("RIGHT", frame.FilterButton, "LEFT", -10, 0)
    box:SetMaxLetters(40)
    box.SearchedText = ""
    box:HookScript("OnTextChanged", Search)
    box:HookScript("OnEditFocusGained", SearchAgain)
    box:SetScript("OnEscapePressed", OnEscapePressed)
    box:SetScript("OnEnterPressed", box.ClearFocus)
    box:HookScript("OnMouseDown", OnMouseDown)
    MakeOptionsButton(box)
    window:AddPart("SearchBox", box)
end