local _, addon = ...
local modernWindow = addon.ModernWindow

-- The achievements of the player's guild, as the game lists them, in rows that look like the player's own. The addon has no
-- data on them: no right-click menu, tracking, exclude or Watch List here, and a filter of the tab's own for the session.

local rowHeight = 52
local featsOfStrengthId = 15093 -- the category whose missing ones the game does not list
local guild = {Name = "Guild", Text = addon.L["Guild"], Events = {"ACHIEVEMENT_EARNED", "PLAYER_GUILD_UPDATE"}, Filter = "All"}
local list = {}
local row = {}

-- [[ The tooltip ]] --

local function Readable(value)
    if not canaccessvalue(value) then
        return "?"
    end
    return value or ""
end

-- Who earned it; true when the game first has to ask the server for them
local function AddMembers(id)
    local count = GetGuildAchievementNumMembers(id)
    if not canaccessvalue(count) then
        return
    end
    if count == 0 then
        return true
    end
    GameTooltip_AddBlankLineToTooltip(Krowi_Tooltip)
    Krowi_Tooltip:AddLine(GUILD_ACHIEVEMENT_EARNED_BY, 1, 1, 1)
    for i = 1, count, 2 do
        local name = Readable((GetGuildAchievementMemberInfo(id, i)))
        if i < count then
            Krowi_Tooltip:AddDoubleLine(name, Readable((GetGuildAchievementMemberInfo(id, i + 1))))
        else
            Krowi_Tooltip:AddLine(name)
        end
    end
end

-- What was done, and by whom where the game keeps that
local function AddCriteria(id, isWithNames)
    local count = GetAchievementNumCriteria(id)
    if count == 0 then
        return
    end
    GameTooltip_AddBlankLineToTooltip(Krowi_Tooltip)
    if not isWithNames then
        addon.Gui.AchievementTooltip:AddCriteria(id, id, count)
        return
    end
    for i = 1, count do
        local text, _, isDone, _, _, member = GetAchievementCriteriaInfo(id, i)
        if canaccessvalue(isDone) and isDone then
            Krowi_Tooltip:AddDoubleLine(text, Readable(member), 0, 1, 0)
        else
            Krowi_Tooltip:AddLine(text, 0.5, 0.5, 0.5)
        end
    end
end

-- True when the members who earned it are still to come
local function ShowTooltip(self)
    local _, name, _, isEarned, _, _, _, description, flags, _, reward = GetAchievementInfo(self.Id)
    Krowi_Tooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 0, self:GetHeight())
    Krowi_Tooltip:SetText(name, 1, 0.82, 0, 1, true)
    Krowi_Tooltip:AddLine(description, 1, 1, 1, true)
    if reward and reward ~= "" then
        Krowi_Tooltip:AddLine(reward, 0, 1, 0, true)
    end
    AddCriteria(self.Id, bit.band(flags, ACHIEVEMENT_FLAGS_SHOW_CRITERIA_MEMBERS) ~= 0)
    local isWaiting = isEarned and bit.band(flags, ACHIEVEMENT_FLAGS_SHOW_GUILD_MEMBERS) ~= 0 and AddMembers(self.Id)
    Krowi_Tooltip:Show()
    return isWaiting
end

-- [[ A row ]] --

function row:OnEnter()
    guild.List.TooltipRow = self
    if ShowTooltip(self) then
        guild.List:RegisterEvent("RECEIVED_ACHIEVEMENT_MEMBER_LIST")
        GetGuildAchievementMembers(self.Id)
    end
end

-- Also when the list is drawn anew or hides under the mouse: the row may be another achievement's then
local function CloseTooltip(self)
    if self.TooltipRow then
        self.TooltipRow = nil
        self:UnregisterEvent("RECEIVED_ACHIEVEMENT_MEMBER_LIST")
        Krowi_Tooltip:Hide()
    end
end

function row:OnLeave()
    CloseTooltip(guild.List)
end

function row:OnClick()
    if IsModifierKeyDown() and addon.IsCustomModifierKeyDown(addon.Settings.Get("keys.modifiers.pasteToChat")) then
        ChatFrameUtil.InsertLink(GetAchievementLink(self.Id))
    end
end

local function DrawRow(button, element)
    if not button.Label then
        Mixin(button, row)
        button:SetScript("OnEnter", button.OnEnter)
        button:SetScript("OnLeave", button.OnLeave)
        button:SetScript("OnClick", button.OnClick)
        modernWindow.MakeAchievementRow(button)
    end
    local id, name, points, isEarned, month, day, year, description, _, icon = GetAchievementInfo(element.Id)
    button.Id = id
    if points and points > 0 then
        points = addon.GetSeriesPoints(id)
    end
    modernWindow.DrawAchievementRow(button, icon, name, description, points, isEarned, false, day, month, year)
end

-- [[ The list ]] --

-- The game lists the earned ones first
local function GetRange(categoryId)
    local count, numEarned, numMissing = GetCategoryNumAchievements(categoryId)
    if guild.Filter == "Earned" then
        return 1, numEarned
    elseif guild.Filter == "Missing" then
        return count - numMissing + 1, count
    end
    return 1, count
end

local known = {} -- by category: the ids by their place in it, and what the game said of the category then

-- What was read before counts while nobody earned one and the guild is the same
local function GetPart(categoryId)
    local first, last = GetRange(categoryId)
    local state = table.concat({tostring((GetGuildInfo("player"))), strjoin(" ", tostringall(GetCategoryNumAchievements(categoryId))),
        strjoin(" ", tostringall(GetCategoryNumAchievements(categoryId, true)))}, " ")
    if not known[categoryId] or known[categoryId].State ~= state then
        known[categoryId] = {State = state, Ids = {}}
    end
    return {First = first, Last = last, Ids = known[categoryId].Ids, Read = function(index)
        local id = GetAchievementInfo(categoryId, index)
        return canaccessvalue(id) and id or nil
    end}
end

local function GetEmptyText(category)
    if not category then
        return not IsInGuild() and ERR_GUILD_PLAYER_NOT_IN_GUILD or addon.L["No category selected"]
    elseif category.Id == featsOfStrengthId then
        return GUILD_FEAT_OF_STRENGTH_DESCRIPTION
    end
    return addon.L["This category has no achievements"]
end

list.OnRedraw = CloseTooltip

function list:ShowCategory(category)
    local part = category and GetPart(category.Id)
    modernWindow.FillList(self, {part}, category ~= nil and category.Id == self.ShownId)
    self.ShownId = category and category.Id
    local isEmpty = not part or part.First > part.Last
    self.Text:SetText(isEmpty and GetEmptyText(category) or nil)
    self.Text:SetShown(isEmpty)
end

-- The names a tooltip waited for. Not asked again when there are none: the answer would come back here
local function OnEvent(self, _, id)
    if self.TooltipRow.Id == id then
        self:UnregisterEvent("RECEIVED_ACHIEVEMENT_MEMBER_LIST")
        ShowTooltip(self.TooltipRow)
    end
end

function guild.MakeList(inset)
    local made = CreateFrame("Frame", nil, inset)
    made:Hide()
    made:SetPoint("TOPLEFT", 3, -4)
    made:SetPoint("BOTTOMRIGHT", -4, 4)
    Mixin(made, list)
    made.Text = made:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    made.Text:SetPoint("LEFT", 30, 0)
    made.Text:SetPoint("RIGHT", -30, 0)
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("Button", DrawRow)
    view:SetPanExtent(rowHeight)
    modernWindow.AddScrollList(made, view)
    made:SetScript("OnEvent", OnEvent)
    made:SetScript("OnHide", CloseTooltip)
    return made
end

-- [[ The tab ]] --

function guild.IsAvailable()
    return C_AchievementInfo.AreGuildAchievementsEnabled()
end

function guild.GetCategoryIds()
    return IsInGuild() and GetGuildCategoryList() or {}
end

-- Earned and all, with those of the categories below it and every step of a series, as Blizzard counts them: its list shows
-- one step, so a category can count more than it lists
function guild.GetCount(category)
    if category.Id == featsOfStrengthId then
        return ""
    end
    local function Count(counted)
        local count, numEarned = GetCategoryNumAchievements(counted.Id, true)
        for _, child in ipairs(counted.Children) do
            local childCount, childEarned = Count(child)
            count, numEarned = count + childCount, numEarned + childEarned
        end
        return count, numEarned
    end
    local count, numEarned = Count(category)
    return numEarned .. "/" .. count
end

function guild.IsChangedBy(event, ...)
    if event == "ACHIEVEMENT_EARNED" then
        return C_AchievementInfo.IsGuildAchievement((...))
    end
    return (...) == "player" -- joined or left one
end

local filters = {{"All", ACHIEVEMENTFRAME_FILTER_ALL}, {"Earned", ACHIEVEMENTFRAME_FILTER_COMPLETED}, {"Missing", ACHIEVEMENTFRAME_FILTER_INCOMPLETE}}

local function IsFilter(filter)
    return guild.Filter == filter
end

function guild.SetFilter(filter)
    guild.Filter = filter
    guild.List.ShownId = nil -- another list: from its top
    modernWindow.DrawGameTab()
end

function guild.MakeMenu(_, menu)
    for _, filter in ipairs(filters) do
        menu:CreateRadio(filter[2], IsFilter, guild.SetFilter, filter[1])
    end
end

modernWindow.AddGameTab(guild)