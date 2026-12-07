local _, addon = ...

-- Migration 4's work (docs/work/2026-12-07-saved-data-owners, stage 3): KrowiAF_SavedData's character list gets the
-- registry's ids (format 1) and KrowiAF_Achievements is keyed by them (format 2; SavedVariables/Achievements.lua has
-- the shapes). Built apart from the saved tables, converted back and compared entry by entry before anything is put in
-- place (Settings/Migrations.lua, ConvertSavedData), as Check.lua does for migration 1. It works on the tables it is
-- given and names no saved variable, so the headless round trip (.claude/tools/headless/convert-files.lua and the
-- conversion suite) runs this same file on every saved file on the PC.
-- Never raises on what it reads: an entry of a shape no code writes is skipped and named in Skipped; an entry of a
-- character the list does not know (an orphan, which nothing shows) is dropped and counted in Orphans.
addon.Settings.Conversion = {}
local conversion = addon.Settings.Conversion

conversion.Fault = nil -- the conversion suite's forced failure: "build", "compare" or "place"

local function Part(key)
    if type(key) == "string" and key:match("^[%a_][%w_]*$") then
        return "." .. key
    end
    if type(key) == "string" then
        return ("[%q]"):format(key)
    end
    return "[" .. tostring(key) .. "]"
end

local function Copy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in next, value do
        copy[k] = Copy(v)
    end
    return copy
end

local function IsCriterion(index, value)
    return type(index) == "number" and (type(value) == "number" or type(value) == "boolean")
end

-- The registry: every character of the list, by GUID in sorted order, ids from 1
local function BuildList(savedData, out)
    local oldList = type(savedData) == "table" and savedData.CharacterList
    local list, ids, guids = {}, {}, {}
    if oldList == nil then
        return list, ids, 1
    end
    if type(oldList) ~= "table" then
        out.Skipped[#out.Skipped + 1] = "CharacterList"
        return list, ids, 1
    end
    for guid, character in next, oldList do
        if type(guid) == "string" and type(character) == "table" then
            guids[#guids + 1] = guid
        else
            out.Skipped[#out.Skipped + 1] = "CharacterList" .. Part(guid)
        end
    end
    table.sort(guids)
    for id, guid in ipairs(guids) do
        local character = Copy(oldList[guid])
        character.Id = id
        list[guid] = character
        ids[guid] = id
    end
    return list, ids, #guids + 1
end

local function BuildCompleted(old, ids, out)
    local completed = {}
    if type(old) ~= "table" then
        if old ~= nil then
            out.Skipped[#out.Skipped + 1] = "Completed"
        end
        return completed
    end
    for achievementId, record in next, old do
        local path = "Completed" .. Part(achievementId)
        if type(achievementId) ~= "number" or type(record) ~= "table" then
            out.Skipped[#out.Skipped + 1] = path
        else
            local new = {}
            for key, value in next, record do
                if key ~= "EarnedBy" then
                    new[key] = Copy(value)
                end
            end
            local earnedBy = record.EarnedBy
            if type(earnedBy) == "table" then
                local byId = {}
                for guid, epoch in next, earnedBy do
                    local id = ids[guid]
                    if type(epoch) ~= "number" then
                        out.Skipped[#out.Skipped + 1] = path .. ".EarnedBy" .. Part(guid)
                    elseif id then
                        byId[id] = epoch
                    else
                        out.Orphans = out.Orphans + 1
                        out.Dropped[path .. ".EarnedBy" .. Part(guid)] = true
                    end
                end
                new.EarnedBy = byId
            elseif earnedBy ~= nil then
                out.Skipped[#out.Skipped + 1] = path .. ".EarnedBy"
            end
            completed[achievementId] = new
        end
    end
    return completed
end

local function BuildNotCompleted(old, ids, out)
    local notCompleted = {}
    if type(old) ~= "table" then
        if old ~= nil then
            out.Skipped[#out.Skipped + 1] = "NotCompleted"
        end
        return notCompleted
    end
    local slots = {} -- reused per row: id -> the new slot
    for achievementId, row in next, old do
        local path = "NotCompleted" .. Part(achievementId)
        if type(achievementId) ~= "number" or type(row) ~= "table" then
            out.Skipped[#out.Skipped + 1] = path
        else
            local highest = 0
            for guid, slot in next, row do
                local id = ids[guid]
                if type(slot) ~= "table" then
                    out.Skipped[#out.Skipped + 1] = path .. Part(guid)
                elseif not id then
                    out.Orphans = out.Orphans + 1
                    out.Dropped[path .. Part(guid)] = true
                elseif next(slot) == nil then
                    slots[id] = true
                    highest = id > highest and id or highest
                else
                    local progress = {}
                    for index, value in next, slot do
                        if IsCriterion(index, value) then
                            progress[index] = value
                        else
                            out.Skipped[#out.Skipped + 1] = path .. Part(guid) .. Part(index)
                        end
                    end
                    slots[id] = progress
                    highest = id > highest and id or highest
                end
            end
            -- slot n for id n, in order, so the row is an array: false where the character has no entry
            local newRow = {}
            for id = 1, highest do
                local slot = slots[id]
                newRow[id] = slot == nil and false or slot
                slots[id] = nil
            end
            notCompleted[achievementId] = newRow
        end
    end
    return notCompleted
end

local function BuildWatched(old, ids, out)
    local watched = {}
    if type(old) ~= "table" then
        if old ~= nil then
            out.Skipped[#out.Skipped + 1] = "Watched"
        end
        return watched
    end
    for achievementId, entry in next, old do
        local path = "Watched" .. Part(achievementId)
        if type(achievementId) ~= "number" or type(entry) ~= "table" then
            out.Skipped[#out.Skipped + 1] = path
        else
            local new = {}
            for key, value in next, entry do
                if value ~= true then
                    out.Skipped[#out.Skipped + 1] = path .. Part(key)
                elseif key == "AccountWide" then
                    new.AccountWide = true
                elseif ids[key] then
                    new[ids[key]] = true
                else
                    out.Orphans = out.Orphans + 1 -- a character deleted while its watches stayed (Decision 7)
                    out.Dropped[path .. Part(key)] = true
                end
            end
            watched[achievementId] = new
        end
    end
    return watched
end

-- The new tables from the old ones (either may be nil, a first install): { CharacterList, NextCharacterId,
-- Achievements }; out collects Skipped, Orphans and Dropped
local function Build(savedData, achievements, out)
    if conversion.Fault == "build" then
        error("the conversion suite's forced failure at the build")
    end
    local list, ids, nextId = BuildList(savedData, out)
    local old = type(achievements) == "table" and achievements or {}
    if achievements ~= nil and type(achievements) ~= "table" then
        out.Skipped[#out.Skipped + 1] = "Achievements"
    end
    return {
        CharacterList = list,
        NextCharacterId = nextId,
        Achievements = {
            Version = 2,
            Completed = BuildCompleted(old.Completed, ids, out),
            NotCompleted = BuildNotCompleted(old.NotCompleted, ids, out),
            Watched = BuildWatched(old.Watched, ids, out),
        },
    }
end

-- The new tables converted back into the old shape, for the check: { CharacterList, Completed, NotCompleted, Watched }
local function Back(new)
    local list, guidOf = {}, {}
    for guid, character in next, new.CharacterList do
        local copy = Copy(character)
        copy.Id = nil
        list[guid] = copy
        guidOf[character.Id] = guid
    end
    local completed = {}
    for achievementId, record in next, new.Achievements.Completed do
        local copy = {}
        for key, value in next, record do
            if key ~= "EarnedBy" then
                copy[key] = Copy(value)
            end
        end
        if record.EarnedBy then
            copy.EarnedBy = {}
            for id, epoch in next, record.EarnedBy do
                copy.EarnedBy[guidOf[id]] = epoch
            end
        end
        completed[achievementId] = copy
    end
    local notCompleted = {}
    for achievementId, row in next, new.Achievements.NotCompleted do
        local copy = {}
        for id, slot in next, row do
            if slot == true then
                copy[guidOf[id]] = {}
            elseif slot then
                copy[guidOf[id]] = Copy(slot)
            end
        end
        notCompleted[achievementId] = copy
    end
    local watched = {}
    for achievementId, entry in next, new.Achievements.Watched do
        local copy = {}
        for key in next, entry do
            copy[key == "AccountWide" and key or guidOf[key]] = true
        end
        watched[achievementId] = copy
    end
    return { CharacterList = list, Completed = completed, NotCompleted = notCompleted, Watched = watched }
end

local function Diff(old, new, path, out)
    if type(old) == "table" and type(new) == "table" then
        for k, v in next, old do
            Diff(v, new[k], path .. Part(k), out)
        end
        for k in next, new do
            if old[k] == nil then
                out[#out + 1] = path .. Part(k)
            end
        end
    elseif old ~= new then
        out[#out + 1] = path
    end
end

-- Every path where the old tables and the converted-back ones differ, but those skipped or dropped. A missing top-level
-- table counts as empty: the owners made all of them at every load before format 2 too
local function Compare(savedData, achievements, back, out)
    if conversion.Fault == "compare" then
        error("the conversion suite's forced failure at the compare")
    end
    local excused = {}
    for _, path in ipairs(out.Skipped) do
        excused[path] = true
    end
    for path in next, out.Dropped do
        excused[path] = true
    end
    local function Table(t, key)
        local value = type(t) == "table" and t[key]
        if value == nil or value == false then
            return {}
        end
        return value
    end
    local found = {}
    Diff(Table(savedData, "CharacterList"), back.CharacterList, "CharacterList", found)
    for _, key in ipairs({ "Completed", "NotCompleted", "Watched" }) do
        Diff(Table(achievements, key), back[key], key, found)
    end
    local differences = {}
    for _, path in ipairs(found) do
        if not excused[path] then
            -- a skipped table counts for everything below it
            local excusedAbove = false
            for skippedPath in next, excused do
                if path:sub(1, #skippedPath) == skippedPath and path:sub(#skippedPath + 1, #skippedPath + 1):match("^[%.%[]$") then
                    excusedAbove = true
                    break
                end
            end
            if not excusedAbove then
                differences[#differences + 1] = path
            end
        end
    end
    table.sort(differences)
    return differences
end

-- The conversion and its check, on the old tables (left untouched): { New, Skipped = { path, ... }, Orphans = n,
-- Differences = { path, ... } }; New is safe to put in place only when Differences is empty
function conversion.RoundTrip(savedData, achievements)
    local out = { Skipped = {}, Orphans = 0, Dropped = {} }
    local new = Build(savedData, achievements, out)
    local differences = Compare(savedData, achievements, Back(new), out)
    table.sort(out.Skipped)
    return { New = new, Skipped = out.Skipped, Orphans = out.Orphans, Differences = differences }
end

-- KrowiAF_SavedData's keys the conversion deletes: the old shape's leftovers and what lives in memory since
conversion.DroppedKeys = { "Characters", "BrowsingHistory", "ActiveEventPopUpsShown", "ActiveEventChatMessagesShown",
    "UpcomingCalendarEventPopUpsShown", "UpcomingCalendarEventChatMessagesShown", "PopoutHideDebug", "PopoutLifecycleLog" }

-- The checked result put in place in sv (the migration runner's tables by short name), all or nothing: on an error
-- every value is put back as it was and the error raised again. The converted values go into the tables the file
-- already has, key by key, so each table keeps the order it iterates in, and what a list shows first (the earned-by
-- names up to their limit, the Summary's ties) stays as it was
function conversion.Place(sv, result)
    local undo = {}
    local function Put(t, key, value)
        undo[#undo + 1] = { t, key, t[key] }
        t[key] = value
    end
    -- the live table's every key gets the new table's value (nil where an entry was skipped or dropped), or the new
    -- table goes in when the file has none
    local function PutAll(parent, key, new)
        local live = parent[key]
        if type(live) ~= "table" then
            Put(parent, key, new)
            return
        end
        for k in next, live do
            Put(live, k, new[k]) -- assigning an existing field during next, nil included, is allowed
        end
    end
    local ok, err = pcall(function()
        if type(sv.SavedData) ~= "table" then
            Put(sv, "SavedData", {})
        end
        local savedData = sv.SavedData
        PutAll(savedData, "CharacterList", result.New.CharacterList)
        Put(savedData, "NextCharacterId", result.New.NextCharacterId)
        if conversion.Fault == "place" then
            error("the conversion suite's forced failure while putting the result in place")
        end
        local new = result.New.Achievements
        if type(sv.Achievements) ~= "table" then
            Put(sv, "Achievements", new)
        else
            local achievements = sv.Achievements
            PutAll(achievements, "Completed", new.Completed)
            PutAll(achievements, "NotCompleted", new.NotCompleted)
            PutAll(achievements, "Watched", new.Watched)
            Put(achievements, "LastCompleted", nil)
            Put(achievements, "Version", new.Version)
        end
        for _, key in ipairs(conversion.DroppedKeys) do
            if savedData[key] ~= nil then
                Put(savedData, key, nil)
            end
        end
        Put(savedData, "Version", 1)
        if type(sv.DebugTable) == "table" then
            Put(sv.DebugTable, "Version", 1)
        end
        if type(sv.MapVerifier) == "table" then
            Put(sv.MapVerifier, "Version", 1)
        end
    end)
    if ok then
        return
    end
    for i = #undo, 1, -1 do
        local entry = undo[i]
        entry[1][entry[2]] = entry[3]
    end
    error(err, 0)
end
-- The stand-in Watch List while KrowiAF_Achievements waits for its conversion (Open questions 10): the account-wide
-- watches and the logged-in character's (as id), read from the old shape; nothing else of it
function conversion.StandInWatched(achievements, guid, id)
    local watched = {}
    local old = type(achievements) == "table" and achievements.Watched
    if type(old) ~= "table" then
        return watched
    end
    for achievementId, entry in next, old do
        if type(achievementId) == "number" and type(entry) == "table" then
            local new
            if entry.AccountWide == true then
                new = { AccountWide = true }
            end
            if id and entry[guid] == true then
                new = new or {}
                new[id] = true
            end
            watched[achievementId] = new
        end
    end
    return watched
end