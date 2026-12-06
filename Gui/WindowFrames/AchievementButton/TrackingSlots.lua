local _, addon = ...
addon.Gui.TrackingSlots = {}
local trackingSlots = addon.Gui.TrackingSlots

-- The checks the addon's Track button makes before it tracks an achievement (docs/work/2026-10-22-free-tracking-slots).
-- The game caps tracked achievements at MAX_TRACKED_ACHIEVEMENTS. One this character earned can stay tracked, after a
-- crash before the game saved or when another character completed it, and Blizzard's tracker hides it while it keeps its
-- slot; so at the cap the checks first stop tracking the achievements that are done, and name each in chat.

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
    GetNumTracked = function() return GetNumTrackedAchievements() end,
    GetMaxTracked = function() return MAX_TRACKED_ACHIEVEMENTS end,
    GetAchievementInfo = function(id) return GetAchievementInfo(id) end,
    GetAchievementLink = function(id) return GetAchievementLink(id) end,
    GetEarnedByFilter = function() return addon.Settings.GetObject("filters").EarnedBy end,
    Untrack = function(id) RemoveTrackedAchievement(id) end,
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

-- nil when the achievement may be tracked; otherwise why not, "completed" or "full", after the error is shown. The
-- completed check comes first, so a click that is refused anyway frees nothing.
function trackingSlots.MakeRoom(id)
    local _, _, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = source.GetAchievementInfo(id)
    local earnedByFilter = source.GetEarnedByFilter()
    if (earnedByFilter == 'Account' and completed or wasEarnedByMe) or (earnedByFilter == 'CharacterAccount' and completed and wasEarnedByMe) then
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

-- [[ For the suites ]] --

-- The tracked achievements as the game lists them, whatever source the checks use now
function trackingSlots.GetTrackedIds()
    return game.GetTrackedIds()
end

-- For the tracking suite: a model of the game in place of the game, nil for the game again
function trackingSlots.UseSourceForTest(model)
    source = model or game
end