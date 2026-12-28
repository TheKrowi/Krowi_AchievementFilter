---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- Frames for the modern window (docs/work/2026-12-28-modern-window), for the modern suite of run-tests.lua on a whole-addon
-- load: they keep what is set on them, run OnShow and OnHide for everything that becomes visible or hidden with them and
-- know where they stand against a 1600 by 1200 screen. A method the model lacks raises, so a new call is modelled or
-- questioned. Not modelled: pixels.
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
        "SetWordWrap", "SetMaxLines", "SetAllPoints", "SetColorTexture", "SetTexCoord", "SetVertexColor", "SetAlpha", "SetFontObject",
        "SetSpacing", "SetMotionScriptsWhileDisabled", "SetPropagateMouseMotion", "SetNormalTexture", "SetPushedTexture", "SetHighlightTexture", "SetBlendMode" }) do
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
    function Frame:GetName() return self._name end
    function Frame:SetScript(kind, script) self._scripts[kind] = script end
    function Frame:GetScript(kind) return self._scripts[kind] end
    function Frame:HookScript(kind, script)
        local old = self._scripts[kind]
        self._scripts[kind] = function(...) if old then old(...) end script(...) end
    end
    function Frame:Click(button) Run(self, "OnClick", button or "LeftButton") end
    function Frame:Raise() model.Raised = self end
    function Frame:RegisterEvent(event) self._events[event] = true end
    function Frame:UnregisterEvent(event) self._events[event] = nil end
    function Frame:SetEnabled(enabled) self._disabled = not enabled end
    function Frame:IsMouseMotionFocus() return self._hovered == true end

    function Frame:SetSize(w, h) self._w, self._h = w, h end
    function Frame:SetWidth(w) self._w = w end
    function Frame:SetHeight(h) self._h = h end
    function Frame:GetWidth() return self._w end
    function Frame:GetHeight() return self._h end
    function Frame:GetEffectiveScale() return self._scale or 1 end
    function Frame:SetFrameLevel(level) self._level = level end
    function Frame:GetFrameLevel() return self._level or 1 end
    function Frame:ClearAllPoints() self._points = {} end
    function Frame:SetPoint(point, relativeTo, relativePoint, x, y)
        if relativeTo == nil then relativeTo, x, y = self._parent, 0, 0
        elseif type(relativeTo) == "number" then relativeTo, relativePoint, x, y = self._parent, point, relativeTo, relativePoint end
        self._points[#self._points + 1] = { point, relativeTo, relativePoint or point, x or 0, y or 0 }
    end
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
    function Frame:SetTitle(text) self._title = text end
    function Frame:SetPortraitToAsset(asset) self._portrait = asset end
    function Frame:SetTexture(texture) self._texture = texture end
    function Frame:SetAtlas(atlas) self._atlas = atlas end
    function Frame:SetDesaturated(desaturated) self._desaturated = desaturated end
    function Frame:SetTextColor(r, g, b) self._color = { r, g, b } end
    function Frame:CreateFontString() return New("FontString", nil, self) end
    function Frame:CreateTexture() return New("Texture", nil, self) end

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
        end
        if type(name) == "string" then rawset(env, name, frame) end
        return frame
    end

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
    return frames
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