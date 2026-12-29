---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- Frames for the modern window (docs/work/2026-12-28-modern-window), for the modern suite of run-tests.lua on a whole-addon
-- load: they keep what is set on them, run OnShow and OnHide for everything that becomes visible or hidden with them and
-- know where they stand against a 1600 by 1200 screen. A method the model lacks raises, so a new call is modelled or
-- questioned. A scroll list draws the rows in view through its own factory. A text has six points a letter and twelve a line;
-- no other pixels are modelled.
-- WithoutBlizzardsAchievementUI leaves the game as the window finds it while Blizzard_AchievementUI is not loaded: a read
-- of any global it defines raises (fixtures/achievementui-globals.txt and every name that starts with AchievementFrame),
-- and every way to load it is counted.

local model = {}

local function Noop() end

function model.New(env)
    local screen = { Width = 1600, Height = 1200 }
    local Frame, made = {}, {}
    local mt = { __index = Frame }
    local ui

    local function New(kind, name, parent, template)
        local frame = setmetatable({ _kind = kind, _name = name, _parent = parent, _template = template, _children = {}, _scripts = {}, _points = {}, _events = {},
            _shown = true, _w = 0, _h = 0 }, mt)
        if parent then parent._children[#parent._children + 1] = frame end
        made[#made + 1] = frame
        return frame
    end

    for _, method in ipairs({ "SetFrameStrata", "SetToplevel", "EnableMouse", "RegisterForDrag", "RegisterForClicks", "SetJustifyH", "SetJustifyV",
        "SetMaxLines", "SetAllPoints", "SetColorTexture", "SetTexCoord", "SetVertexColor", "SetAlpha", "SetFontObject",
        "SetSpacing", "SetMotionScriptsWhileDisabled", "SetPropagateMouseMotion", "SetNormalTexture", "SetPushedTexture", "SetHighlightTexture", "SetBlendMode", "AddMaskTexture",
        "SetStatusBarTexture", "SetStatusBarColor", "SetClampRectInsets", "SetDisabledFontObject", "SetPropagateMouseClicks", "SetFontString" }) do
        Frame[method] = Noop
    end

    local function Run(frame, kind, ...)
        local script = frame._scripts[kind]
        if script then script(frame, ...) end
    end
    local function Visible(frame)
        while frame do
            if not frame._shown then return false end
            frame = frame._parent
        end
        return true
    end
    -- the frame first, then what stands on it, each only when it is shown itself
    local function Tell(frame, kind)
        if frame._shown or kind == "OnHide" then
            Run(frame, kind)
            for _, child in ipairs(frame._children) do
                if child._shown then Tell(child, kind) end
            end
        end
    end
    function Frame:SetShown(shown)
        shown = shown and true or false
        if shown == self._shown then return end
        local parentVisible = not self._parent or Visible(self._parent)
        self._shown = shown
        if parentVisible then Tell(self, shown and "OnShow" or "OnHide") end
    end
    function Frame:Show() self:SetShown(true) end
    function Frame:Hide() self:SetShown(false) end
    function Frame:IsShown() return self._shown end
    function Frame:IsVisible() return Visible(self) end
    function Frame:GetParent() return self._parent end
    function Frame:SetParent(parent)
        for i, child in ipairs(self._parent._children) do if child == self then table.remove(self._parent._children, i) break end end
        self._parent = parent
        parent._children[#parent._children + 1] = self
    end
    function Frame:GetName() return self._name end
    function Frame:SetScript(kind, script) self._scripts[kind] = script end
    function Frame:GetScript(kind) return self._scripts[kind] end
    function Frame:HookScript(kind, script)
        local old = self._scripts[kind]
        self._scripts[kind] = function(...) if old then old(...) end script(...) end
    end
    function Frame:Click(button) if not self._disabled then Run(self, "OnClick", button or "LeftButton") end end -- as in the game
    function Frame:Raise() model.Raised = self end
    function Frame:RegisterEvent(event) self._events[event] = true end
    function Frame:UnregisterEvent(event) self._events[event] = nil end
    function Frame:UnregisterAllEvents() self._events = {} end
    function Frame:IsEventRegistered(event) return self._events[event] == true end
    function Frame:SetEnabled(enabled) self._disabled = not enabled end
    function Frame:IsEnabled() return not self._disabled end
    function Frame:IsMouseOver() return self._hovered == true end
    function Frame:IsMouseMotionFocus() return self._hovered == true end

    function Frame:SetSize(w, h) self._w, self._h = w, h end
    function Frame:SetWidth(w) self._w = w end
    function Frame:SetHeight(h) self._h = h end
    -- one anchored on both sides and given no width is as wide as the window's list
    function Frame:GetWidth() return self._w == 0 and #self._points == 2 and 430 or self._w end
    function Frame:GetHeight() return self._h == 0 and #self._points == 2 and 533 or self._h end -- likewise
    function Frame:SetScale(scale) self._ownScale = scale end
    function Frame:GetScale() return self._ownScale or 1 end
    function Frame:GetEffectiveScale() return self._scale or 1 end
    function Frame:SetFrameLevel(level) self._level = level end
    function Frame:GetFrameLevel() return self._level or 1 end
    function Frame:ClearAllPoints() self._points = {} end
    function Frame:SetPoint(point, relativeTo, relativePoint, x, y)
        if relativeTo == nil then relativeTo, x, y = self._parent, 0, 0
        elseif type(relativeTo) == "number" then relativeTo, relativePoint, x, y = self._parent, point, relativeTo, relativePoint end
        self._points[#self._points + 1] = { point, relativeTo, relativePoint or point, x or 0, y or 0 }
    end
    function Frame:GetNumPoints() return #self._points end
    function Frame:GetPoint(index) return unpack(self._points[index or 1] or {}) end
    -- its place against the screen, clamped to it as the game does for a frame told so
    local function Place(frame)
        local p = frame._points[1]
        if not p then return end
        assert(p[2] == ui, "the model places against the screen only")
        local left, top
        if p[1] == "TOPLEFT" then left, top = p[4], screen.Height + p[5]
        elseif p[1] == "CENTER" then left, top = screen.Width / 2 + p[4] - frame._w / 2, screen.Height / 2 + p[5] + frame._h / 2
        else error("the model has no " .. tostring(p[1])) end
        if frame._clamped then
            left = math.max(0, math.min(left, screen.Width - frame._w))
            top = math.min(screen.Height, math.max(top, frame._h))
        end
        return left, top
    end
    function Frame:GetLeft() return (Place(self)) end
    function Frame:GetTop() return (select(2, Place(self))) end
    function Frame:GetRight() local left = Place(self) return left and left + self._w end
    function Frame:SetClampedToScreen(clamped) self._clamped = clamped end
    function Frame:SetMovable(movable) self._movable = movable and true or false end
    function Frame:IsMovable() return self._movable == true end
    function Frame:StartMoving() assert(self._movable, "Frame is not movable") self._moving = true end
    function Frame:StopMovingOrSizing() self._moving = false end
    function Frame:SetUserPlaced() assert(self._movable, "Frame is not movable or resizable") end
    -- what a player's drag does, by whole points
    function Frame:Drag(x, y)
        Run(self, "OnDragStart", "LeftButton")
        if self._moving then
            local left, top = Place(self)
            self._points = { { "TOPLEFT", ui, "TOPLEFT", left + x, top - screen.Height + y } }
        end
        Run(self, "OnDragStop")
    end

    function Frame:SetText(text) self._text = text end
    function Frame:GetText() return self._text end
    function Frame:GetUnboundedStringWidth() return #tostring(self._text or "") * 6 end
    function Frame:GetStringHeight()
        if (self._text or "") == "" then return 0 end
        return 12 * (self._w > 0 and self._wrap ~= false and math.ceil(self:GetUnboundedStringWidth() / self._w) or 1)
    end
    function Frame:SetWordWrap(wrap) self._wrap = wrap end
    function Frame:SetMinMaxValues(low, high) self._range = { low, high } end
    function Frame:GetMinMaxValues() return unpack(self._range) end
    function Frame:SetValue(value) self._value = value end
    function Frame:GetValue() return self._value end
    function Frame:SetTitle(text) self._title = text end
    function Frame:SetPortraitToAsset(asset) self._portrait = asset end
    function Frame:SetTexture(texture) self._texture = texture end
    function Frame:GetTexture() return self._texture end
    function Frame:SetAtlas(atlas) self._atlas = atlas end
    function Frame:SetDesaturated(desaturated) self._desaturated = desaturated end
    function Frame:IsDesaturated() return self._desaturated == true end
    function Frame:IsTruncated() return self._truncated == true end -- the tests set it: no text has a width here
    function Frame:SetTextColor(r, g, b) self._color = { r, g, b } end
    function Frame:GetTextColor() return unpack(self._color or { 1, 1, 1 }) end
    function Frame:CreateFontString() return New("FontString", nil, self) end
    function Frame:CreateTexture() return New("Texture", nil, self) end
    function Frame:CreateMaskTexture() return New("MaskTexture", nil, self) end

    -- [[ Scroll lists ]] --

    -- Keeps its elements and draws the rows in view through the view's own factory; a row goes back to its pool at every
    -- redraw, as in the game. Twelve rows are in view: by their heights in a list that says how high a row usually is
    -- (SetPanExtent), else each counts the same
    local rowsInView = 12
    local function NewScrollBox(box)
        box._at, box._pool, box._drawn = 0, {}, {}
        local function Extent(index)
            return box._view.pan and box._view.extent(index, box._provider.elements[index]) or 1
        end
        local function Visible() return rowsInView * (box._view.pan or 1) end
        local function Until(index)
            local at = 0
            for i = 1, index - 1 do at = at + Extent(i) end
            return at
        end
        local function Range() return math.max(Until(#box._provider.elements + 1) - Visible(), 0) end
        -- isUpdate: the rows still in view stay as they are, and so must have their height already (ScrollBoxListView.lua: a
        -- frame is sized and filled only when it is acquired)
        local function Draw(isUpdate)
            local elements = box._provider.elements
            box._at = math.max(0, math.min(box._at, Range()))
            local kept = {}
            if isUpdate then
                for _, row in ipairs(box._drawn) do kept[row:GetElementData()] = row end
            end
            for _, rows in pairs(box._pool) do
                for _, row in ipairs(rows) do row._shown, row._used = false, false end
            end
            box._drawn = {}
            local first, last, at = nil, 0, 0
            for index = 1, #elements do
                local extent = Extent(index)
                if at < box._at + Visible() and at + extent > box._at then
                    first, last = first or index, index
                    if kept[elements[index]] then kept[elements[index]]._used = true end
                end
                at = at + extent
            end
            for index = first or 1, last do
                local element = elements[index]
                local row = kept[element]
                if row then
                    assert(row._h == box._view.extent(index, element), "a row in view does not have the height the list reckons with")
                    row._shown = true
                    box._drawn[#box._drawn + 1] = row
                end
                if not row then box._view.factory(function(kind, initialize)
                    local pool, row = box._pool[kind] or {}, nil
                    box._pool[kind] = pool
                    for _, candidate in ipairs(pool) do if not candidate._used then row = candidate break end end
                    if not row then
                        row = New(kind, nil, box)
                        pool[#pool + 1] = row
                    end
                    row._used, row._shown, row.GetElementData = true, true, function() return element end
                    row._h = box._view.extent(index, element)
                    box._drawn[#box._drawn + 1] = row
                    initialize(row, element)
                end, element) end
            end
        end
        function box:GetDataProvider() return self._provider end
        function box:SetDataProvider(provider, retainScrollPosition)
            self._provider, provider._draw = provider, Draw
            if not retainScrollPosition then self._at = 0 end
            Draw()
        end
        function box:FindFrame(element)
            for _, row in ipairs(self._drawn) do if row:GetElementData() == element then return row end end
        end
        function box:ForEachFrame(func) for _, row in ipairs(self._drawn) do func(row) end end
        -- to its top, or no further than needed (AlignNearest)
        function box:ScrollToElementData(element, alignment)
            local index = self._provider:FindIndex(element)
            if index then
                local top = Until(index)
                if alignment ~= env.ScrollBoxConstants.AlignNearest or top < self._at then
                    self._at = top
                else
                    self._at = math.max(self._at, top + Extent(index) - Visible())
                end
                Draw()
            end
        end
        function box:GetScrollPercentage() return Range() == 0 and 0 or self._at / Range() end
        function box:SetScrollPercentage(percentage)
            self._at = math.floor(percentage * Range() + 0.5)
            Draw()
        end
        function box:GetVisibleExtent() return Visible() end
        function box:GetExtentUntil(index) return Until(index) end
        function box:GetDerivedScrollOffset() return self._at end
        function box:GetDerivedScrollRange() return Range() end
        function box:FullUpdate(immediately)
            assert(immediately, "only at once is modelled")
            if self._provider then Draw(true) end
        end
        function box:GetScrollIndex() -- the tests' own: the first element in view
            local index = 1
            while index < #self._provider.elements and Until(index + 1) <= self._at do index = index + 1 end
            return index
        end -- the tests' own: the first element in view
    end
    rawset(env, "tAppendAll", function(tbl, added) for _, element in ipairs(added) do tbl[#tbl + 1] = element end end)
    env.CreateDataProvider = function(elements)
        local provider = { elements = elements or {} }
        function provider:Insert(element) self:InsertTable({ element }) end
        function provider:InsertTable(added)
            for _, element in ipairs(added) do self.elements[#self.elements + 1] = element end
            if self._draw and #added > 0 then self._draw() end
        end
        function provider:GetCollection() return self.elements end
        function provider:ForEach(func) for _, element in ipairs(self.elements) do func(element) end end
        function provider:FindIndex(element) for index, other in ipairs(self.elements) do if other == element then return index end end end
        return provider
    end
    env.CreateScrollBoxListLinearView = function()
        local view = {}
        function view:SetElementInitializer(kind, initialize) self.factory = function(make) make(kind, initialize) end end
        function view:SetElementFactory(factory) self.factory = factory end
        function view:SetElementExtentCalculator(calculate) self.extent = calculate end
        function view:SetPanExtent(extent) self.pan = extent end
        function view:SetElementExtent(extent) self.extent = function() return extent end end
        return view
    end
    env.IsModifierKeyDown = function() return false end
    env.CreateAnchor = function(...) return { ... } end
    env.ScrollUtil = {
        InitScrollBoxListWithScrollBar = function(box, _, view) box._view = view end,
        AddManagedScrollBarVisibilityBehavior = Noop
    }
    env.ScrollBoxConstants = { AlignBegin = 0, AlignCenter = 0.5, AlignNearest = -1, NoScrollInterpolation = true, UpdateImmediately = true }
    rawset(env, "canaccessallvalues", function(...)
        for i = 1, select("#", ...) do if not env.canaccessvalue((select(i, ...))) then return false end end
        return true
    end)
    -- the achievement the game is told is open; it sends the progress of that one
    rawset(env, "CRITERIA_TYPE_ACHIEVEMENT", 8) -- Blizzard_FrameXMLBase's, there before any window
    rawset(env, "EVALUATION_TREE_FLAG_PROGRESS_BAR", 1)
    rawset(env, "SetFocusedAchievement", function(id) model.Focused = id end)

    -- a menu that counts its entries and shows none
    local function Menu()
        local count = 0
        local menu
        menu = setmetatable({ Radios = {} }, { __index = function(_, method)
            return function(_, text, isSelected, select, data)
                if method:match("^Create") then count = count + 1 end
                if method == "CreateRadio" then table.insert(menu.Radios, { Text = text, IsSelected = isSelected, Select = select, Data = data }) end
                return menu
            end
        end })
        return menu, function() return count end
    end

    ui = New("Frame", "UIParent")
    ui._w, ui._h = screen.Width, screen.Height
    env.UIParent = ui
    env.CreateFrame = function(kind, name, parent, template)
        local frame = New(kind, name, parent, template)
        if template == "PortraitFrameTemplate" then
            frame.CloseButton = New("Button", nil, frame)
            frame.CloseButton._scripts.OnClick = function(button) -- UIPanelCloseButton_OnClick (SharedUIPanelTemplates.lua)
                if not frame.onCloseCallback or frame.onCloseCallback(button) then error("HideUIPanel was called") end
            end
        elseif template == "KrowiAF_AchievementButtonExtraIcon_Template" then
            frame._shown, frame.Texture = false, New("Texture", nil, frame)
            for key, method in pairs(env.KrowiAF_AchievementButtonExtraIconMixin) do frame[key] = method end
            for _, kind in ipairs({ "OnEnter", "OnLeave", "OnMouseUp" }) do frame._scripts[kind] = frame[kind] end
        elseif template == "PanelTabButtonTemplate" then
            frame.Text = New("FontString", nil, frame)
            function frame:SetText(text) self.Text:SetText(text) end
        elseif template == "WowScrollBoxList" then
            NewScrollBox(frame)
        elseif template == "SearchBoxTemplate" then
            frame._text = ""
            frame.SetMaxLetters = Noop
            function frame:SetText(text) self._text = text Run(self, "OnTextChanged") end
            function frame:HasFocus() return self._focus == true end
            function frame:SetFocus() if not self._focus then self._focus = true Run(self, "OnEditFocusGained") end end
            function frame:ClearFocus() if self._focus then self._focus = false Run(self, "OnEditFocusLost") end end
        elseif template and template:match("^KrowiAF_AchievementFrameBrowsingHistory%a+Button_Template$") then -- Buttons.xml
            for key, method in pairs(env[template:gsub("_Template", "Mixin")]) do frame[key] = method end
            frame.HistoryOffset = template:find("Prev") and -1 or 1
            for _, kind in ipairs({ "OnEnter", "OnLeave", "OnClick" }) do frame._scripts[kind] = frame[kind] end
        elseif template == "KrowiAF_SearchOptionsMenuButton_Template" then -- OptionsMenuButton.xml
            for key, method in pairs(env.KrowiAF_SearchOptionsMenuButtonMixin) do frame[key] = method end
            frame._shown, frame._scripts.OnMouseDown = false, frame.OnMouseDown
            frame:OnLoad()
        elseif template == "WowStyle1FilterDropdownTemplate" then -- opened, it asks for its menu anew, as in the game
            local function Build(self)
                local menu, entries = Menu()
                self._generator(self, menu)
                return entries() > 0 and menu or nil -- an empty one does not open (Menu.lua, OpenMenu)
            end
            function frame:SetupMenu(generator) -- built at once when the button shows (DropdownButton.lua)
                self._generator = generator
                if self._shown then self.BuiltEarly = Build(self) end
            end
            function frame:OpenMenu() self._menu = Build(self) end
            function frame:CloseMenu() self._menu = nil end
            function frame:IsMenuOpen() return self._menu ~= nil end
        end
        if type(name) == "string" then rawset(env, name, frame) end
        return frame
    end

    -- Blizzard's tab buttons (SharedUIPanelTemplates.lua): six points a letter, never narrower than their two ends
    env.PanelTemplates_TabResize = function(tab, padding, _, minWidth, maxWidth)
        local width = #tab.Text:GetText() * 6 + 20 + (padding or 0)
        tab:SetWidth(maxWidth and width > maxWidth and maxWidth or math.max(width, minWidth or 72))
    end
    env.PanelTemplates_SelectTab = function(tab) tab:SetEnabled(false) end
    env.PanelTemplates_DeselectTab = function(tab) tab:SetEnabled(true) end

    local frames = { New = New, UIParent = ui }
    function frames.Resize(width, height)
        screen.Width, screen.Height, ui._w, ui._h = width, height, width, height
    end
    -- The game's event to every frame that listens
    function frames.Fire(event, ...)
        for _, frame in ipairs(made) do
            if frame._events[event] then Run(frame, "OnEvent", event, ...) end
        end
    end
    -- One frame of the game for those that are shown
    function frames.Update()
        for _, frame in ipairs(made) do
            if frame._scripts.OnUpdate and Visible(frame) then Run(frame, "OnUpdate", 0.01) end
        end
    end
    return frames
end

-- The game's statistics: two categories and two below the first, each with some statistics of which the game says to skip every
-- fifth. Values is what it answers for one, nil for nothing, Hidden for a secret; Asked counts the questions by id, Found those by place,
-- which stay secret while IsPlaceHidden, Counts how many each category has
function model.Statistics(env)
    local statistics = { Values = {}, Asked = 0, Found = 0, Hidden = {} }
    local parents, counts = { [901] = -1, [902] = -1, [903] = 901, [904] = 901 }, { [901] = 4, [902] = 30, [903] = 11, [904] = 2 }
    statistics.Counts = counts
    local GetCategoryInfo, GetCategoryNumAchievements, GetAchievementInfo = env.GetCategoryInfo, env.GetCategoryNumAchievements, env.GetAchievementInfo
    rawset(env, "GetStatisticsCategoryList", function() return { 901, 903, 902, 904 } end)
    rawset(env, "GetCategoryInfo", function(id)
        if parents[id] then return "Statistics " .. id, parents[id], 0 end
        return GetCategoryInfo(id)
    end)
    rawset(env, "GetCategoryNumAchievements", function(id, ...)
        if counts[id] then return counts[id], 0, 0 end
        return GetCategoryNumAchievements(id, ...)
    end)
    rawset(env, "GetAchievementInfo", function(id, ...)
        if type(id) == "number" and id > 90100 and id < 90500 then return id, "Statistic " .. id, 0, false, nil, nil, nil, "", 1, 0, "", false, false, "", true end
        return GetAchievementInfo(id, ...)
    end)
    rawset(env, "GetStatistic", function(id, index)
        if index then
            statistics.Found = statistics.Found + 1
            if statistics.IsPlaceHidden then return nil, statistics.Hidden, statistics.Hidden end
            return nil, index % 5 == 0, id * 100 + index
        end
        statistics.Asked = statistics.Asked + 1
        return statistics.Values[id]
    end)
    local canaccessvalue = env.canaccessvalue
    rawset(env, "canaccessvalue", function(value) return value ~= statistics.Hidden and canaccessvalue(value) end)
    return statistics
end

-- The game's guild: three categories, one more below the first, the earned ones first in each. Member: whether the player is in one;
-- Names: who earned an achievement, once the server answered, or something else than a list as their number; Criteria: whether the
-- first one is done and by whom; the fourth, eighth ... in a category have criteria without a name; Unlisted: what a category counts
-- of a series beside the step it lists, all and earned; AskedFor: the ids it was asked for; Earn(categoryId): one more
function model.Guild(env)
    local guild = { Member = true, Names = {}, Criteria = { true, "Someone" }, Unlisted = { [951] = { 5, 2 } }, AskedFor = {}, IsEnabled = true, Tooltip = {}, IsKeyDown = false, Links = {} }
    local categories = { [951] = { -1, 40, 25 }, [952] = { -1, 3, 0 }, [953] = { 951, 2, 1 }, [15093] = { -1, 0, 0 } } -- parent, all, earned
    local GetCategoryInfo, GetCategoryNumAchievements, GetAchievementInfo = env.GetCategoryInfo, env.GetCategoryNumAchievements, env.GetAchievementInfo
    local GetAchievementNumCriteria, GetAchievementCriteriaInfo = env.GetAchievementNumCriteria, env.GetAchievementCriteriaInfo
    local function IsGuilds(id) return type(id) == "number" and id > 95100000 and id < 95400000 end
    rawset(env, "ACHIEVEMENT_FLAGS_SHOW_GUILD_MEMBERS", 0x8000)
    rawset(env, "ACHIEVEMENT_FLAGS_SHOW_CRITERIA_MEMBERS", 0x10000)
    rawset(env, "FormatShortDate", function(day, month, year) return day .. "/" .. month .. "/" .. year end)
    rawset(env, "GetGuildInfo", function() return guild.Member and "A guild" or nil end)
    rawset(env, "GetAchievementLink", function(id) return "link " .. id end)
    rawset(env, "IsInGuild", function() return guild.Member end)
    rawset(env, "GetGuildCategoryList", function() return { 951, 953, 952, 15093 } end)
    env.C_AchievementInfo.AreGuildAchievementsEnabled = function() return guild.IsEnabled end
    env.C_AchievementInfo.IsGuildAchievement = IsGuilds
    rawset(env, "GetCategoryInfo", function(id)
        if categories[id] then return "Guild " .. id, categories[id][1], 0 end
        return GetCategoryInfo(id)
    end)
    rawset(env, "GetCategoryNumAchievements", function(id, isAll, ...)
        local category, unlisted = categories[id], isAll and guild.Unlisted[id] or { 0, 0 }
        if category then return category[2] + unlisted[1], category[3] + unlisted[2], category[2] - category[3] end
        return GetCategoryNumAchievements(id, isAll, ...)
    end)
    rawset(env, "GetAchievementInfo", function(id, index)
        if categories[id] and index then id = id * 100000 + index end
        if not IsGuilds(id) then return GetAchievementInfo(id, index) end
        local number = id % 100000
        local isEarned = number <= categories[(id - number) / 100000][3]
        return id, "Guild achievement " .. id, 10, isEarned, isEarned and 1 or nil, isEarned and 2 or nil, isEarned and 24 or nil, "Description " .. id,
            number % 2 == 1 and 0x8000 or number % 4 == 2 and 0x10000 or 0, 134400, "", true, false, nil
    end)
    rawset(env, "GetAchievementNumCriteria", function(id)
        if IsGuilds(id) then return id % 2 == 1 and 0 or 2 end
        return GetAchievementNumCriteria(id)
    end)
    rawset(env, "GetAchievementCriteriaInfo", function(id, index)
        if IsGuilds(id) then return "Part " .. index, 0, index == 1 and guild.Criteria[1], 0, 1, index == 1 and guild.Criteria[2] or nil end
        return GetAchievementCriteriaInfo(id, index)
    end)
    rawset(env, "GetGuildAchievementNumMembers", function(id)
        local names = guild.Names[id]
        if not env.canaccessvalue(names) then return names end
        return names and #names or 0
    end)
    rawset(env, "GetGuildAchievementMemberInfo", function(id, index) return guild.Names[id][index] end)
    rawset(env, "GetGuildAchievementMembers", function(id) table.insert(guild.AskedFor, id) end)
    rawset(env, "IsModifierKeyDown", function() return guild.IsKeyDown end)
    env.ChatFrameUtil.InsertLink = function(link) table.insert(guild.Links, link) end
    function guild.Earn(id) categories[id][3] = categories[id][3] + 1 return id * 100000 + categories[id][3] end
    function guild.UndoEarn(id) categories[id][3] = categories[id][3] - 1 end

    local lines = guild.Tooltip -- the text of the addon's own tooltip while it shows
    local function Add(_, text) lines[#lines + 1] = text end
    local tooltip = setmetatable({}, { __index = function() return Noop end })
    function tooltip:SetOwner() for i = #lines, 1, -1 do lines[i] = nil end end
    tooltip.Hide, tooltip.SetText, tooltip.AddLine = tooltip.SetOwner, Add, Add
    function tooltip:AddDoubleLine(left, right) Add(self, left .. "|" .. right) end
    function tooltip:NumLines() return #lines end
    rawset(env, "Krowi_Tooltip", tooltip)
    return guild
end

-- The game's tracker, which tells every frame of a change, and the keys held down while one clicks: With("Shift", func)
function model.Tracking(env, fire)
    local tracked, held = {}, nil
    local kind = env.Enum.ContentTrackingType.Achievement
    rawset(env, "C_ContentTracking", {
        IsTracking = function(_, id) return tracked[id] == true end,
        StartTracking = function(_, id) tracked[id] = true fire("CONTENT_TRACKING_UPDATE", kind, id, true) end,
        StopTracking = function(_, id) tracked[id] = nil fire("CONTENT_TRACKING_UPDATE", kind, id, false) end,
        GetTrackedIDs = function() local ids = {} for id in pairs(tracked) do ids[#ids + 1] = id end return ids end
    })
    rawset(env, "SOUNDKIT", { IG_MAINMENU_OPTION_CHECKBOX_ON = 1, IG_MAINMENU_OPTION_CHECKBOX_OFF = 2 })
    rawset(env, "PlaySound", Noop)
    rawset(env, "MAX_TRACKED_ACHIEVEMENTS", 10)
    rawset(env, "TRACK_ACHIEVEMENT_TOOLTIP", "Track")
    rawset(env, "UNTRACK_ACHIEVEMENT_TOOLTIP", "Untrack")
    for key, func in pairs({ Shift = "IsShiftKeyDown", Alt = "IsAltKeyDown", Ctrl = "IsControlKeyDown" }) do
        rawset(env, func, function() return held == key end)
    end
    local isAnyDown = env.IsModifierKeyDown
    rawset(env, "IsModifierKeyDown", function() return held ~= nil or isAnyDown() end)
    return function(key, func)
        held = key
        local ok, problem = pcall(func)
        held = nil
        if not ok then error(problem, 0) end
    end
end

-- Another player to compare with. Units is who stands behind a unit: {Guid, Name, IsPlayer, IsHuman, IsEnemy, CanInspect, Earned = {[id] = {month, day, year}},
-- Statistics, Points}; any of these can be Hidden, a secret. Asked is who the game was asked for last; Answer lets
-- the game answer about a player, for as long as Cleared is not called
function model.Compare(env, fire)
    local compare = { Units = {}, Asked = {}, Hidden = {}, Clears = 0 }
    local function Of(unit) return compare.Units[unit] or {} end
    rawset(env, "INCOMPLETE", "Incomplete")
    rawset(env, "BreakUpLargeNumbers", function(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end)
    rawset(env, "COMPARE_ACHIEVEMENTS", "Compare Achievements")
    rawset(env, "UnitIsPlayer", function(unit) return unit == "player" or Of(unit).IsPlayer or false end)
    rawset(env, "UnitIsHumanPlayer", function(unit) return Of(unit).IsHuman or false end)
    rawset(env, "UnitCanAttack", function(attacker, unit)
        assert(attacker == "player" and unit ~= compare.Hidden, "asked for another, or a secret unit was used")
        return Of(unit).IsEnemy or false
    end)
    rawset(env, "UnitIsUnit", function(unit, other) return unit == other or Of(unit).IsSelf or false end)
    rawset(env, "CanInspect", function(unit) return Of(unit).CanInspect or false end)
    local UnitGUID, UnitName = env.UnitGUID, env.UnitName
    rawset(env, "UnitGUID", function(unit) if unit == "target" or unit == "focus" then return Of(unit).Guid end return UnitGUID(unit) end)
    rawset(env, "UnitName", function(unit) if unit == "target" or unit == "focus" then return Of(unit).Name end return UnitName(unit) end)
    rawset(env, "SetAchievementComparisonUnit", function(unit) compare.Asked[#compare.Asked + 1] = Of(unit).Guid compare.Player = nil return true end)
    rawset(env, "ClearAchievementComparisonUnit", function() compare.Clears = compare.Clears + 1 end)
    rawset(env, "GetAchievementComparisonInfo", function(id)
        local earned = compare.Player and compare.Player.Earned[id]
        if earned == compare.Hidden then return earned end
        if earned then return true, unpack(earned) end
        return false
    end)
    rawset(env, "GetComparisonStatistic", function(id)
        if compare.IsStopped then error("script ran too long") end
        return compare.Player and compare.Player.Statistics[id]
    end)
    rawset(env, "GetComparisonAchievementPoints", function() return compare.Player and compare.Player.Points or 0 end)
    function compare.Answer(player, guid)
        compare.Player, compare.IsProbed = player, false
        fire("INSPECT_ACHIEVEMENT_READY", guid or player.Guid)
        assert(guid ~= compare.Hidden or compare.IsProbed, "a secret guid was used")
    end
    function compare.Cleared() compare.Player = nil end
    local canaccessvalue = env.canaccessvalue
    rawset(env, "canaccessvalue", function(value)
        compare.IsProbed = compare.IsProbed or value == compare.Hidden
        return value ~= compare.Hidden and canaccessvalue(value)
    end)
    return compare
end

-- Blizzard's menus as an addon can add to them (Menu.ModifyMenu), from before the addon loads. Open returns what the addon
-- adds to the menu of that tag, {Text, Click, IsEnabled}; Added has the tags. No divider and no title: in combat those give a
-- blocked action's message
function model.Menus(env)
    local added = {}
    rawset(env, "Menu", setmetatable({ ModifyMenu = function(tag, callback)
        added[tag] = added[tag] or {}
        table.insert(added[tag], callback)
    end }, { __index = env.Menu }))
    return { Added = added, Open = function(tag, contextData)
        local entries = {}
        local root = {
            CreateButton = function(_, text, click)
                local entry = { Text = text, Click = click, IsEnabled = true }
                entries[#entries + 1] = entry
                return { SetEnabled = function(_, isEnabled) entry.IsEnabled = isEnabled end }
            end
        }
        for _, callback in ipairs(added[tag] or {}) do callback({}, root, contextData) end
        return entries
    end }
end

-- Returns {Loads}, the names of the calls that would have loaded Blizzard's part
function model.WithoutBlizzardsAchievementUI(env, root)
    local file = assert(io.open(root .. "/.claude/tools/headless/fixtures/achievementui-globals.txt", "rb"))
    local names = {}
    for name in file:read("*a"):gmatch("[^\r\n]+") do
        if not name:match("^#") then names[name] = true end
    end
    file:close()
    local loads = {}
    -- the game has these four before the load (Blizzard_AchievementUI_Bootstrap.lua); each of them loads it
    local loaders = { "AchievementFrame_LoadUI", "ToggleAchievementFrame", "InspectAchievements", "ShowAchievementFrameForAchievement" }
    for _, name in ipairs(loaders) do
        rawset(env, name, function() loads[#loads + 1] = name end)
    end
    local function Record(addonName)
        if addonName == "Blizzard_AchievementUI" then loads[#loads + 1] = "by name" end
    end
    rawset(env.C_AddOns, "LoadAddOn", Record)
    rawset(env, "UIParentLoadAddOn", Record)
    rawset(env, "LoadAddOnWithErrorHandling", Record)
    for name in pairs(env) do
        if type(name) == "string" and (names[name] or name:match("^AchievementFrame")) and name ~= "AchievementFrame_LoadUI" then rawset(env, name, nil) end
    end
    local mt = getmetatable(env)
    local index = mt.__index
    mt.__index = function(t, name)
        if name == "AchievementFrame" then return nil end -- asked whether it exists
        if names[name] or type(name) == "string" and name:match("^AchievementFrame") then
            error("read " .. name .. ", which only Blizzard_AchievementUI has", 2)
        end
        return index(t, name)
    end
    return loads
end

return model