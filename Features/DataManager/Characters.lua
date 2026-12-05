local _, addon = ...
local dataManager = addon.DataManager
dataManager.Characters = {}
local characters = dataManager.Characters

-- The Data Manager's characters (KrowiAF_SavedData.CharacterList) and what the player does to them, apart from any
-- frame, so the headless characters suite can model them (docs/work/2026-12-05-data-manager). The list is read fresh on
-- every call and keeps its sort until a title is clicked (row 39); Ignore deletes only the progress (decision 2C); the
-- logged-in character cannot be deleted, as it cannot be imported.

-- The flag each tooltip box clears: unticked, the character is left out of that tooltip
characters.Flags = {
    HeaderTooltip = "ExcludeFromHeaderTooltip",
    EarnedBy = "ExcludeFromEarnedByAchievementTooltip",
    MostProgress = "ExcludeFromMostProgressAchievementTooltip",
}

-- [[ The list and its sort ]] --
-- What each sortable column compares; the buttons' columns sort nothing
local sortTypes = {
    Name = "string", Points = "number", ExcludeFromHeaderTooltip = "bool", ExcludeFromEarnedByAchievementTooltip = "bool",
    ExcludeFromMostProgressAchievementTooltip = "bool", IgnoreCharacter = "bool",
}
local compare = {}
for key, kind in next, sortTypes do
    compare[key] = addon.Objects.CompareFunc:New(kind, key)
end
compare.Realm = addon.Objects.CompareFunc:New("string", "Realm")

-- Most points first, as the list always opened
local sort = { Key = "Points", Descending = true }

-- The column the list is sorted by and whether it runs from high to low
function characters.Sort()
    return sort.Key, sort.Descending
end

-- The characters, sorted. key: a click on that column's title, which sorts by it (points from high to low, the rest
-- from low to high) or, on the column it is sorted by, turns the order round; nil keeps the sort. A key that sorts
-- nothing (the buttons' columns) changes nothing.
function characters.Sorted(key)
    if key and sortTypes[key] then
        if sort.Key == key then
            sort.Descending = not sort.Descending
        else
            sort.Key, sort.Descending = key, key == "Points"
        end
    end

    local list = {}
    for guid, character in next, KrowiAF_SavedData.CharacterList or {} do
        tinsert(list, {
            Name = character.Name,
            Realm = character.Realm,
            Class = character.Class,
            Faction = character.Faction,
            Points = character.Points,
            ExcludeFromHeaderTooltip = character.ExcludeFromHeaderTooltip,
            ExcludeFromEarnedByAchievementTooltip = character.ExcludeFromEarnedByAchievementTooltip,
            ExcludeFromMostProgressAchievementTooltip = character.ExcludeFromMostProgressAchievementTooltip,
            IgnoreCharacter = character.Ignore,
            Guid = guid
        })
    end

    -- Then by name, then by realm
    for _, func in next, compare do
        func.Reverse = nil
    end
    local first = compare[sort.Key]
    first.Reverse = sort.Descending
    if sort.Key == "Name" then
        first.Fallback = compare.Realm
    else
        first.Fallback = compare.Name
        compare.Name.Fallback = compare.Realm
    end
    compare.Realm:SetDefaultFallback()

    table.sort(list, function(a, b)
        return first:Compare(a, b)
    end)
    return list
end

-- [[ What the player does ]] --

-- A tooltip box (flag: a key of characters.Flags) ticked (shown) or unticked; ticking one also unticks Ignore
function characters.SetShown(guid, flag, shown)
    local character = KrowiAF_SavedData.CharacterList[guid]
    if not character then return end
    if shown then
        character[characters.Flags[flag]] = nil
        character.Ignore = nil
    else
        character[characters.Flags[flag]] = true
    end
end

-- Ignore ticked: the character leaves the three tooltips and its progress is deleted, which is never shown while it is
-- ignored and comes back at the first login on it after Ignore is unticked; its earned dates and points stay (decision
-- 2C). Unticked: back in the three; the logged-in character's data is read again (onRebuilt when done).
function characters.SetIgnored(guid, ignored, onRebuilt)
    local character = KrowiAF_SavedData.CharacterList[guid]
    if not character then return end
    if ignored then
        character.Ignore = true
        for _, key in next, characters.Flags do
            character[key] = true
        end
        addon.Data.SavedData.AchievementData.ClearNotCompletedForCharacter(guid)
        return
    end
    character.Ignore = nil
    for _, key in next, characters.Flags do
        character[key] = nil
    end
    if guid == UnitGUID("player") then
        addon.ResetCache()
        addon.BuildCacheAsync(onRebuilt)
    end
end

-- Whether a character's row offers Delete: never the logged-in one, whose data the addon keeps from the game and whose
-- entry the header's points read
function characters.CanDelete(guid)
    return guid ~= UnitGUID("player")
end

-- The character and everything saved for it; it comes back the next time the player logs in on it. False for the
-- logged-in character.
function characters.Delete(guid)
    if not characters.CanDelete(guid) then return false end
    addon.Data.SavedData.CharacterData.Delete(guid)
    addon.Data.SavedData.AchievementData.DeleteForCharacter(guid)
    return true
end