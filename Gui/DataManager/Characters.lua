local _, addon = ...
addon.DataManager = addon.DataManager or {}
addon.DataManager.Characters = {}
local characters = addon.DataManager.Characters

-- The Data Manager's characters (KrowiAF_SavedData.CharacterList) and what the player does to them, apart from any
-- frame, so the headless characters suite can model them (docs/work/2026-12-05-data-manager). For now this is today's
-- logic as the character list's mixins hold it (CharacterListFrame/CharacterListFrameMixin.lua GetSortedCharacters,
-- CharacterListEntry/CharacterListEntryMixin.lua's toggles and delete), its bugs included, so the suite records them
-- before they are fixed; the window keeps its own copy until it goes.

-- The flag each tooltip box clears: unticked, the character is left out of that tooltip
characters.Flags = {
    HeaderTooltip = "ExcludeFromHeaderTooltip",
    EarnedBy = "ExcludeFromEarnedByAchievementTooltip",
    MostProgress = "ExcludeFromMostProgressAchievementTooltip",
}

-- [[ The list and its sort ]] --
local sortFuncs = {
    addon.Objects.CompareFunc:New("number", "Points"),
    addon.Objects.CompareFunc:New("string", "Name"),
    addon.Objects.CompareFunc:New("string", "Realm"),
    addon.Objects.CompareFunc:New("number", "Faction"),
    addon.Objects.CompareFunc:New("string", "Class"),
    addon.Objects.CompareFunc:New("bool", "ExcludeFromHeaderTooltip"),
    addon.Objects.CompareFunc:New("bool", "ExcludeFromEarnedByAchievementTooltip"),
    addon.Objects.CompareFunc:New("bool", "ExcludeFromMostProgressAchievementTooltip"),
    addon.Objects.CompareFunc:New("bool", "IgnoreCharacter"),
}
local sortIndex = {
    Points = 1, Name = 2, Realm = 3, Faction = 4, Class = 5, ExcludeFromHeaderTooltip = 6,
    ExcludeFromEarnedByAchievementTooltip = 7, ExcludeFromMostProgressAchievementTooltip = 8, IgnoreCharacter = 9,
}

-- Each column's state as the list's column table kept it (CharacterColumns): Points starts reversed
local columns = {}
local function Column(attribute)
    local column = columns[attribute]
    if not column then
        column = { attribute = attribute, reverse = attribute == "Points" or nil }
        columns[attribute] = column
    end
    return column
end

local cachedColumn, cachedCharacters

-- The characters sorted by the column whose title was clicked (attribute), or by the last one on a refresh (nil)
function characters.Sorted(attribute)
    cachedColumn = attribute and Column(attribute) or cachedColumn

    if cachedColumn and (cachedColumn.attribute == "DeleteCharacter" or cachedColumn.attribute == "ExportCharacter") then
        return cachedCharacters
    end

    local list = {}
    KrowiAF_SavedData.CharacterList = KrowiAF_SavedData.CharacterList or {}
    for guid, character in next, KrowiAF_SavedData.CharacterList do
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

    local sortFunc
    if not cachedColumn then
        sortFunc = sortFuncs[1]
        sortFuncs[1].Fallback = sortFuncs[2]
        sortFuncs[1].Reverse = true
        sortFuncs[2].Fallback = sortFuncs[3]
        sortFuncs[3]:SetDefaultFallback()
    else
        cachedColumn.reverse = not cachedColumn.reverse
        local index = sortIndex[cachedColumn.attribute]
        sortFunc = sortFuncs[index]
        sortFunc.Reverse = cachedColumn.reverse
        if index == 2 then
            sortFuncs[2].Fallback = sortFuncs[3]
            sortFuncs[3]:SetDefaultFallback()
        elseif index == 3 then
            sortFuncs[3].Fallback = sortFuncs[2]
            sortFuncs[2]:SetDefaultFallback()
        else
            sortFunc.Fallback = sortFuncs[2]
            sortFuncs[2].Fallback = sortFuncs[3]
            sortFuncs[3]:SetDefaultFallback()
        end
    end

    table.sort(list, function(a, b)
        return sortFunc:Compare(a, b)
    end)
    cachedCharacters = list
    return list
end

-- [[ What the player does ]] --

-- A tooltip box (flag: a key of characters.Flags) ticked (shown) or unticked; ticking one also unticks Ignore
function characters.SetShown(guid, flag, shown)
    local character = KrowiAF_SavedData.CharacterList[guid]
    if shown then
        character[characters.Flags[flag]] = nil
        character.Ignore = nil
    else
        character[characters.Flags[flag]] = true
    end
end

-- Ignore ticked: the character leaves the three tooltips and its earned dates and progress are deleted, its points set
-- to 0. Unticked: back in the three; the logged-in character's data is read again (onRebuilt when done)
function characters.SetIgnored(guid, ignored, onRebuilt)
    local character = KrowiAF_SavedData.CharacterList[guid]
    if ignored then
        character.Ignore = true
        for _, key in next, characters.Flags do
            character[key] = true
        end
        addon.Data.SavedData.AchievementData.DeleteForCharacter(guid)
        character.Points = 0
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

-- Whether a character's row offers Delete
function characters.CanDelete(guid)
    return true
end

-- The character and everything saved for it; it comes back the next time the player logs in on it
function characters.Delete(guid)
    addon.Data.SavedData.CharacterData.Delete(guid)
    addon.Data.SavedData.AchievementData.DeleteForCharacter(guid)
end