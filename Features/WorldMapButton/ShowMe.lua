local _, addon = ...
local window = addon.Options.Window
local L = addon.L

-- The map's Show me (docs/work/2026-10-25-options-revamp, spec decision 9), so the map is never opened from the addon's
-- code: a secure button clicks the minimap's own map button, which calls ToggleWorldMap (Retail's
-- MinimapCluster.ZoneTextButton, Mists' MiniMapWorldMapButton). It lies over the pane's Show me button while the maps
-- section is drawn, on UIParent and placed there by coordinates: a protected frame cannot anchor to the window's
-- regions ("Cannot anchor protected frames to regions"), and the window calls ShowMeSecure again after it moves or
-- resizes. On PLAYER_REGEN_DISABLED, which comes before the lockdown, it hides, since in combat it could not follow the
-- window or hide with it.
local mapButton
local hookedOwners = setmetatable({}, {__mode = "k"})

-- In debug mode the map route says in chat what it did, once per change, for an in-game check of a click that does nothing
local lastMapState
local function DebugMapState(state)
    if state ~= lastMapState then
        lastMapState = state
        addon.Diagnostics.Debug("Show me, map: " .. state)
    end
end

-- The delegate, or nil and why not
local function MapDelegate()
    local delegate
    if addon.Util.IsModern then
        delegate = MinimapCluster and MinimapCluster.ZoneTextButton
    else
        delegate = MiniMapWorldMapButton
    end
    if type(delegate) ~= "table" or not delegate.IsForbidden or delegate:IsForbidden() then
        return nil, "no minimap map button"
    end
    -- What SECURE_ACTIONS.click refuses on Retail (Blizzard_FrameXML/SecureTemplates.lua), checked before the script is
    -- read; a refused click would still close the window through PostClick and open no map
    if delegate.HasAccessConstraints and delegate:HasAccessConstraints() then
        return nil, "the minimap map button has access constraints"
    end
    if delegate.HasAnyForbiddenAspects and Enum.ForbiddenAspect and delegate:HasAnyForbiddenAspects(Enum.ForbiddenAspect.ScriptedInput) then
        return nil, "the minimap map button forbids scripted input"
    end
    -- Mists hides its map button when the group finder is off, and minimap addons hide or move it; a hidden button
    -- may not click, so the note takes over
    if not delegate:IsVisible() then
        return nil, "the minimap map button is hidden"
    end
    if not delegate:GetScript("OnClick") then
        return nil, "the minimap map button has no OnClick"
    end
    return delegate
end

-- Also true inside PLAYER_REGEN_DISABLED, where the window refreshes the pane before the lockdown starts
local function InCombat()
    return InCombatLockdown() or UnitAffectingCombat("player")
end

local function ReleaseMapButton()
    if not mapButton then
        return
    end
    if InCombatLockdown() then -- a protected button cannot hide now; once combat ends, unless laid over again by then
        mapButton.ReleasePending = true
        mapButton:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    if mapButton.Owner then
        mapButton.Owner:UnlockHighlight()
    end
    mapButton:UnregisterAllEvents()
    mapButton:Hide()
    mapButton:ClearAllPoints()
    mapButton.Owner, mapButton.Close, mapButton.ReleasePending = nil, nil, nil
end

-- Over the owner, in UIParent's coordinates, one strata above the window: the window is a toplevel frame, so every
-- click in it raises it and its buttons within their strata, which would lift the pane's button over a secure button
-- laid in the same strata
local function PlaceOver(owner)
    local left, bottom = owner:GetLeft(), owner:GetBottom()
    if not left then
        return false
    end
    local scale = owner:GetEffectiveScale() / UIParent:GetEffectiveScale()
    mapButton:SetFrameStrata("DIALOG")
    mapButton:SetFrameLevel(2)
    mapButton:ClearAllPoints()
    mapButton:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * scale, bottom * scale)
    mapButton:SetSize(owner:GetWidth() * scale, owner:GetHeight() * scale)
    return true
end

-- Lays the button over its owner and shows it; false while the owner has no position yet (its first draw)
local function LayOver(owner)
    if not PlaceOver(owner) then
        return false
    end
    mapButton.ReleasePending = nil
    mapButton:RegisterEvent("PLAYER_REGEN_DISABLED")
    mapButton.DebugTint:SetShown(addon.Diagnostics.DebugEnabled() and true or false)
    mapButton:Show()
    return true
end

local function CreateMapButton()
    local button = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("type", "click")
    button:SetAttribute("useOnKeyDown", false)
    button:SetScript("OnEnter", function(self)
        DebugMapState("the mouse is over the secure button")
        if self.Owner then
            self.Owner:LockHighlight()
        end
    end)
    button:SetScript("OnLeave", function(self)
        if self.Owner then
            self.Owner:UnlockHighlight()
        end
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        DebugMapState(("clicked (%s, %s): the map is %s"):format(tostring(mouseButton), down and "down" or "up",
            WorldMapFrame and WorldMapFrame:IsShown() and "open" or "closed"))
        if self.Close then
            self.Close()
        end
    end)
    button:SetScript("OnMouseDown", function()
        DebugMapState("a mouse button went down on the secure button")
    end)
    button:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_REGEN_ENABLED" then
            self:UnregisterEvent(event)
            if not self.ReleasePending then -- the window laid it over again when combat ended
                return
            end
        end
        ReleaseMapButton()
    end)
    -- In debug mode the secure button shows as a red box, to see where it lies and what covers it
    button.DebugTint = button:CreateTexture(nil, "OVERLAY")
    button.DebugTint:SetAllPoints()
    button.DebugTint:SetColorTexture(1, 0, 0, 0.35)
    button:Hide()
    return button
end

-- page: the feature's help page, wired by the registry while the feature is started (Features.lua, WireHelp)
function addon.WorldMapButton.AttachShowMe(page)
    -- owner: the pane's Show me button, or nil to let go; close: hides the options window (decision 1)
    page.ShowMeSecure = function(owner, close)
        if not owner then
            ReleaseMapButton()
            return true
        end
        -- Blizzard's Settings window can be brought to the front over the options window (a click on it after Open
        -- options, Stub.lua), and the button, one strata above the options window, would lie over Settings there: while it
        -- is open the note shows instead (Krowi, docs/work/2026-11-07-settings-panel-taint). The game menu never shows over
        -- the options window: every way to it reaches CloseAllWindows first.
        if SettingsPanel and SettingsPanel:IsShown() then
            DebugMapState("Blizzard's Settings window is open: the note shows")
            ReleaseMapButton()
            return false
        end
        local delegate, why = MapDelegate()
        if not delegate then
            DebugMapState(why .. ": the note shows")
            ReleaseMapButton()
            return false
        end
        if InCombat() then
            DebugMapState("in combat: let go")
            ReleaseMapButton()
            return true
        end
        mapButton = mapButton or CreateMapButton()
        if not hookedOwners[owner] then
            hookedOwners[owner] = true
            owner:HookScript("OnHide", function(self)
                if mapButton.Owner == self then
                    ReleaseMapButton()
                end
            end)
            -- The mouse reaches the pane's button only when the secure one is not over it (the window moved, or the
            -- button had no position yet when the section was drawn): lay it over again
            owner:HookScript("OnEnter", function(self)
                if mapButton.Owner == self and not InCombat() then
                    LayOver(self)
                end
            end)
        end
        mapButton:SetAttribute("clickbutton", delegate)
        mapButton.Owner, mapButton.Close = owner, close
        if not LayOver(owner) then
            DebugMapState("the pane's button has no position yet: tried again next frame")
            C_Timer.After(0, function()
                if mapButton.Owner == owner and owner:IsVisible() and not InCombat() then
                    LayOver(owner)
                end
            end)
            return true
        end
        if addon.Diagnostics.DebugEnabled() then
            local function ScreenRect(frame)
                local scale = frame:GetEffectiveScale()
                return ("%d,%d %dx%d"):format(floor(frame:GetLeft() * scale + 0.5), floor(frame:GetBottom() * scale + 0.5),
                    floor(frame:GetWidth() * scale + 0.5), floor(frame:GetHeight() * scale + 0.5))
            end
            DebugMapState(("laid over the pane's button (%s %d at %s, shown %s), own %s %d at %s, clicking %s"):format(
                owner:GetFrameStrata(), owner:GetFrameLevel(), ScreenRect(owner), tostring(owner:IsShown()), mapButton:GetFrameStrata(),
                mapButton:GetFrameLevel(), ScreenRect(mapButton), delegate:GetDebugName()))
        end
        return true
    end

    page.ShowMeNote = function()
        local key = GetBindingKey("TOGGLEWORLDMAP")
        return key and L["Help Maps Press Key"]:format(GetBindingText(key)) or L["Help Maps No Key"]
    end

    -- Settings shown or hidden while the options window is open: the window draws Show me again, so it goes off and comes
    -- back at once. Script post-hooks run after Blizzard's own handler and only refresh the addon's window.
    if SettingsPanel and SettingsPanel.HookScript then
        local function RefreshShowMe()
            local controller = window.Controller
            if controller and controller:IsShown() then
                controller:Refresh()
            end
        end
        SettingsPanel:HookScript("OnShow", RefreshShowMe)
        SettingsPanel:HookScript("OnHide", RefreshShowMe)
    end

    -- For the tests (Tests/Options.lua): whether the secure button lies over Show me now
    page.SecureLaid = function()
        return mapButton ~= nil and mapButton:IsShown() and mapButton.Owner ~= nil
    end
end