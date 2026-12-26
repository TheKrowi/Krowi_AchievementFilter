local _, addon = ...

-- Tells the window that something it shows changed (docs/work/2026-12-26-change-signal-earn). Whoever changes something
-- fires its kind and knows no frame; a frame listens once, is redrawn a moment later while it is shown, and asks at its
-- next show whether it missed something. It says only that something changed: what is counted again is up to
-- Data/Counts.lua, and firing counts nothing, so it is safe in the game's event in combat.
-- Kinds: "Earned", an achievement earned; "Filters", a filter or the filter profile; "Order", what the rows are sorted by;
-- "Lists", one of the player's lists, such as the Watch List; "Loaded", the data was loaded, or a list loaded again;
-- "Looks", a setting of how a row looks; "Summary", a setting that only the Summary shows, such as how many latest rows it has.
addon.Changes = {}
local changes = addon.Changes

local revision = 0
local firedAt = {} -- kind -> the revision of its last change
local listeners = {} -- in the order they are redrawn
local byFrame = {}
-- kind -> seconds until the redraw, so several changes in a row redraw once: a few earns, the writes of one click in the
-- filter menu, the settings of another profile. A kind without them redraws at once
local waits = {Earned = 1, Filters = 0.05, Looks = 0.05, Summary = 0.05}
local isWaiting = {} -- kind -> whether its redraw is on its way

-- frame: redrawn through its OnChanged while it is visible, for the kinds its ChangeKinds lists. Called in the frame's OnLoad, so the frames are redrawn in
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
    for _, listener in ipairs(listeners) do
        xpcall(listener.Redraw, CallErrorHandler) -- one that errors leaves the others theirs
    end
end

-- kind -> its redraw after the wait; made once, so a change allocates nothing here
local redraws = {}
for kind in next, waits do
    redraws[kind] = function()
        isWaiting[kind] = nil -- first, so nothing keeps the next change from the frames
        Redraw()
    end
end

function changes.Wait(seconds, redraw)
    C_Timer.After(seconds, redraw)
end

local function IsAnyVisible()
    for _, listener in ipairs(listeners) do
        if listener.Frame:IsVisible() then
            return true
        end
    end
    return false
end

function changes.Fire(kind)
    revision = revision + 1
    firedAt[kind] = revision
    if isWaiting[kind] or not IsAnyVisible() then
        return
    end
    if not waits[kind] then
        Redraw()
        return
    end
    isWaiting[kind] = true
    changes.Wait(waits[kind], redraws[kind])
end

-- Whether something of this kind, or of any the frame listens to without one, changed since the frame was last drawn
function changes.HasMissed(frame, kind)
    local seenAt = byFrame[frame].SeenAt
    if kind then
        return (firedAt[kind] or 0) > seenAt
    end
    for _, listened in ipairs(frame.ChangeKinds) do
        if (firedAt[listened] or 0) > seenAt then
            return true
        end
    end
    return false
end

function changes.SetSeen(frame)
    byFrame[frame].SeenAt = revision
end