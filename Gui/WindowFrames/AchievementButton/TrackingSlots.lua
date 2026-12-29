local _, addon = ...
addon.Gui.TrackingSlots = {}
local trackingSlots = addon.Gui.TrackingSlots

-- The checks the addon's Track button makes before it tracks an achievement (docs/work/2026-10-22-free-tracking-slots).
-- The game caps tracked achievements at MAX_TRACKED_ACHIEVEMENTS. One this character earned can stay tracked, after a
-- crash before the game saved or when another character completed it, and Blizzard's tracker hides it while it keeps its
-- slot; so at the cap the checks first stop tracking the achievements that are done, and name each in chat.

-- The game's calls, by client: Retail tracks through C_ContentTracking; Classic has functions of its own, and a
-- C_ContentTracking that knows only appearances. Retail's old names (IsTrackedAchievement and the rest) are stand-ins that
-- call these and exist only once Blizzard's achievement window has loaded (Gui/BlizzardOverrides.lua).
function trackingSlots.IsAchievementTracked(id)
    if addon.Util.IsModern then
        return C_ContentTracking.IsTracking(Enum.ContentTrackingType.Achievement, id)
    end
    return IsTrackedAchievement(id)
end

-- securecall only keeps the tracker refresh from tainting our own continuation; it cannot make the refresh itself run
-- secure (Issue #300). Returns the game's error, if it gives one
function trackingSlots.Track(id)
    if addon.Util.IsModern then
        return securecall(C_ContentTracking.StartTracking, Enum.ContentTrackingType.Achievement, id)
    end
    return AddTrackedAchievement(id)
end

function trackingSlots.Untrack(id)
    if addon.Util.IsModern then
        securecall(C_ContentTracking.StopTracking, Enum.ContentTrackingType.Achievement, id, Enum.ContentTrackingStopType.Manual)
        return
    end
    RemoveTrackedAchievement(id)
end

function trackingSlots.GetNumTracked()
    if addon.Util.IsModern then
        return #C_ContentTracking.GetTrackedIDs(Enum.ContentTrackingType.Achievement)
    end
    return GetNumTrackedAchievements()
end

function trackingSlots.GetMaxTracked()
    return MAX_TRACKED_ACHIEVEMENTS or Constants.ContentTrackingConsts.MaxTrackedAchievements
end

-- What the checks read from and do in the game. The tracking suite swaps in a model of it (Tests/Tracking.lua,
-- UseSourceForTest), so the same steps run in game and headlessly; these functions are made once, at load.
local game = {
    GetTrackedIds = function()
        -- Classic's own list first: its Blizzard code calls C_ContentTracking too, for appearances (CollectionsUtil.lua)
        if GetTrackedAchievements then
            return {GetTrackedAchievements()}
        end
        return C_ContentTracking.GetTrackedIDs(Enum.ContentTrackingType.Achievement)
    end,
    GetNumTracked = trackingSlots.GetNumTracked,
    GetMaxTracked = trackingSlots.GetMaxTracked,
    GetAchievementInfo = function(id) return GetAchievementInfo(id) end,
    GetAchievementLink = function(id) return GetAchievementLink(id) end,
    GetEarnedByFilter = function() return addon.Settings.GetObject("filters").EarnedBy end,
    Untrack = trackingSlots.Untrack,
    ShowError = function(text) UIErrorsFrame:AddMessage(text, 1.0, 0.1, 0.1, 1.0) end,
    Print = function(...) print(...) end,
}
local source = game

-- Done: the game no longer knows the id, or this character earned it (Blizzard's tracker hides those,
-- Blizzard_AchievementObjectiveTracker.lua LayoutContents), or it is completed and can progress no further, a guild or an
-- account-wide achievement. A character achievement another character completed is kept: this character can still earn
-- it, and Blizzard's own Track button allows it (Blizzard_AchievementUI.lua, AchievementTemplateMixin:ToggleTracking).
function trackingSlots.IsDone(id)
    local knownId, _, _, completed, _, _, _, _, flags, _, _, isGuild, wasEarnedByMe = source.GetAchievementInfo(id)
    if not knownId or wasEarnedByMe then
        return true
    end
    if not completed then
        return false
    end
    return isGuild or bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT
end

-- Stops tracking the done achievements and names each in chat
local function FreeDone()
    for _, id in ipairs(source.GetTrackedIds()) do -- a new table on both clients, so untracking while walking it is safe
        if trackingSlots.IsDone(id) then
            source.Untrack(id)
            source.Print(addon.Metadata.Title, "-", addon.L["Stopped tracking completed achievement"] .. ":", source.GetAchievementLink(id) or id)
        end
    end
end

-- Whether it counts as completed for the player's Earned By filter, and so cannot be tracked
local function IsCompleted(id)
    local _, _, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = source.GetAchievementInfo(id)
    local earnedByFilter = source.GetEarnedByFilter()
    return (earnedByFilter == 'Account' and completed or wasEarnedByMe) or (earnedByFilter == 'CharacterAccount' and completed and wasEarnedByMe)
end

-- Whether a row offers to track it. The tracker may still be full
function trackingSlots.CanTrack(id)
    return not IsCompleted(id)
end

-- nil when the achievement may be tracked; otherwise why not, "completed" or "full", after the error is shown. The
-- completed check comes first, so a click that is refused anyway frees nothing.
function trackingSlots.MakeRoom(id)
    if IsCompleted(id) then
        source.ShowError(ERR_ACHIEVEMENT_WATCH_COMPLETED)
        return "completed"
    end

    local max = source.GetMaxTracked()
    if source.GetNumTracked() >= max then
        FreeDone()
        -- Counted again: the game's count drops inside the untrack call (Tests/Tracking.lua, Retail 12.1.5), and one the
        -- game would not untrack still counts
        if source.GetNumTracked() >= max then
            source.ShowError(format(ACHIEVEMENT_WATCH_TOO_MANY, max))
            return "full"
        end
    end
end

-- Classic's watch frame does not listen to the tracking events; whoever changes the tracking redraws it, as Blizzard's own
-- Track button does, so this does once per change of its own, and never from an event handler, which can run inside
-- Blizzard's call. Retail has none
local function RedrawWatchFrame()
    if WatchFrame_Update then
        WatchFrame_Update()
    end
end

-- Tracks the achievement, or stops tracking it, by what the game says now: something else may have changed it since the row
-- was drawn. Returns whether it is tracked after it; nil when the tracker is full, which leaves the row as it is
function trackingSlots.Toggle(id)
    if trackingSlots.IsAchievementTracked(id) then
        trackingSlots.Untrack(id)
        RedrawWatchFrame()
        return false
    end

    local refused = trackingSlots.MakeRoom(id)
    if refused == "completed" then
        return false
    elseif refused then
        RedrawWatchFrame() -- the checks may have freed slots before they found the tracker still full
        return nil
    end

    local trackingError = trackingSlots.Track(id)
    RedrawWatchFrame()
    if trackingError then
        ContentTrackingUtil.DisplayTrackingError(trackingError)
    end
    return true
end

-- [[ For the suites ]] --

-- The tracked achievements as the game lists them, whatever source the checks use now
function trackingSlots.GetTrackedIds()
    return game.GetTrackedIds()
end

-- For the tracking suite: a model of the game in place of the game, nil for the game again
function trackingSlots.UseSourceForTest(model)
    source = model or game
end