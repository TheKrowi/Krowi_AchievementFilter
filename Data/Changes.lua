local _, addon = ...

-- Tells the window that something it shows changed (docs/work/2026-12-26-change-signal-earn). Whoever changes something
-- fires its kind and knows no frame; a frame listens once, is redrawn a moment later while it is shown, and asks at its
-- next show whether it missed something. It says only that something changed: what is counted again is up to
-- Data/Counts.lua, and firing counts nothing, so it is safe in the game's event in combat.
-- Kinds: "Earned", an achievement earned; "Filters", another filter profile.
addon.Changes = {}
local changes = addon.Changes

local revision = 0
local firedAt = {} -- kind -> the revision of its last change
local listeners = {} -- in the order they are redrawn
local byFrame = {}
local isWaiting

-- frame: redrawn through its OnChanged while it is visible. Called in the frame's OnLoad, so the frames are redrawn in
-- the order they are made (Gui/Gui.lua): the category list, whose counts merge the small categories, before the
-- achievements it lists
function changes.Listen(frame)
    local listener = {Frame = frame, SeenAt = revision}
    function listener.Redraw()
        if frame:IsVisible() and changes.HasMissed(frame) then
            frame:OnChanged()
            changes.SetSeen(frame)
        end
    end
    tinsert(listeners, listener)
    byFrame[frame] = listener
end

local function Redraw()
    isWaiting = nil -- first, so nothing keeps the next change from the frames
    for _, listener in ipairs(listeners) do
        xpcall(listener.Redraw, CallErrorHandler) -- one that errors leaves the others theirs
    end
end

-- A second later: earning several at once redraws once
function changes.Wait(redraw)
    C_Timer.After(1, redraw)
end

function changes.Fire(kind)
    revision = revision + 1
    firedAt[kind] = revision
    if isWaiting then
        return
    end
    for _, listener in ipairs(listeners) do
        if listener.Frame:IsVisible() then
            isWaiting = true
            changes.Wait(Redraw)
            return
        end
    end
end

-- Whether something of this kind, or of any without one, changed since the frame was last drawn for it
function changes.HasMissed(frame, kind)
    return (kind and firedAt[kind] or not kind and revision or 0) > byFrame[frame].SeenAt
end

function changes.SetSeen(frame)
    byFrame[frame].SeenAt = revision
end