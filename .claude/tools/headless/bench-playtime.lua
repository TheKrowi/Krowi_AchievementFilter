---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- Play-time benchmark of the paths that read or write the saved data (docs/work/2026-12-07-saved-data-owners, Done when
-- 9 and 15): the achievement tooltip (earned by, Most Progress, other faction), earning an achievement, the cache walk
-- (criteria progress), the Data Manager's list and export, the Watch List load and a watch toggle, the Summary's refresh.
--
--   lua.exe bench-playtime.lua <checkout> <savedFile> [-rounds 5] [-out <file>]
--
-- lua.exe is the kit's vendored Lua 5.1. <savedFile> is a copy of a player's Krowi_AchievementFilter.lua saved-variables
-- file (Retail); it is read twice, once as the live saved variables the addon boots with and once, untouched, as the model
-- of the game's answers. Nothing of it is printed: only counts, timings, hashes and sizes. The -out file holds every
-- path's output (tooltip lines, lists, the export text), deterministic and without timings, so two runs compare by file
-- hash; it holds the player's data, so it belongs in a scratchpad, never in the repo.
--
-- The boot: <checkout>'s own .claude/tools/headless/options-env.lua (this script's folder's when the checkout has none),
-- which loads every file of the .toc, runs the ADDON_LOADED steps and the data tasks; then the end of the login load
-- (Data.lua RegisterEndOfLoadTasks: special categories, the cache walk) with the game's achievement answers modelled.
-- The player is the GUID with the most entries in the file; the game's answers come from that GUID's entries:
--   Completed with EarnedBy[player]: completed, earned by the player, on that date; Completed without EarnedBy: account
--   wide, completed; Completed by others only, or NotCompleted: not earned by the player; an id only the addon's data
--   knows: known, account wide, not completed; anything else: unknown to the game (the walk's gaps).
--   Criteria: per achievement the highest criterion index any character has; per criterion reqQuantity is one more
--   than the highest number any character has (at least 2), or 1 where every character has a boolean.
--
-- Entry points, all public and kept by the owners' move: the tooltip sections' CheckAdd and Add (found by their file
-- name), addon.OnAchievementEarned, addon.ResetCache and addon.BuildCacheAsync, addon.DataManager.Characters.Sorted,
-- addon.DataManager.GatherCharacter and EncodeCharacter, addon.ResetWatchListCategories, addon.WatchAchievement and
-- addon.ClearWatchAchievement, KrowiAF_SummaryFrameMixin.Update. Two internal functions move with the owners and go
-- through a resolver that tries the new homes first (Resolve): LoadWatchedAchievements in
-- addon.SavedVariables.Achievements, then addon.SpecialCategories (where the owners' plan moves it), then the old
-- addon.Data.SavedData.AchievementData; and RegisterNewAchievementEarned (only to empty the session's earned list it
-- keeps, see ResetEarnedList) in addon.SavedVariables.Achievements, then addon.Data.SavedData.AchievementData. The
-- report names where each was found. The old addon.Data.SavedData.Load runs after the boot when it exists
-- (idempotent; the owners' Load is the boot's, in their options-env.lua).
--
-- Each path runs once untimed (its output), then -rounds timed rounds of a fixed number of repetitions, then once more
-- untimed (the output again: "stable" when both agree). A path that writes saved data has the saved variables (the
-- .toc's SavedVariables) put back in place after every pass, the same tables refilled, never new ones. The earned path
-- runs last: the earned list the Summary reads (RegisterNewAchievementEarned) cannot be put back.
--
-- Not modelled: points per achievement (10 each), guild, statistic and tracking flags, criteria types (no criterion
-- names another achievement, so the Required For list stays empty), the calendar (the end of the load's event cache
-- errors on a stub), the Summary's category bars (no tab is selected) and every frame (stubs). The seasons are the
-- newest the data knows. Two texts get a %s so the tooltip lines carry the names: ACHIEVEMENT_EARNED_BY and
-- L["Not earned by:"]. The boot's own walk already changes some saved leaves (points, criteria the model answers
-- differently from the file); the report counts them, and the paths start from the state after it.

local args = arg
local scriptDir = (args[0]:gsub("\\", "/"):match("^(.*)/[^/]*$")) or "."

local function Usage(message)
    io.stderr:write((message and (message .. "\n") or "") .. "usage: lua.exe bench-playtime.lua <checkout> <savedFile> [-rounds 5] [-out <file>]\n")
    os.exit(2)
end

local root, savedFile, rounds, outFile = nil, nil, 5, nil
do
    local i = 1
    while i <= #args do
        local a = args[i]
        if a == "-rounds" then
            rounds = tonumber(args[i + 1]) or Usage("-rounds needs a number")
            i = i + 2
        elseif a == "-out" then
            outFile = args[i + 1] or Usage("-out needs a file")
            i = i + 2
        elseif not root then
            root, i = a, i + 1
        elseif not savedFile then
            savedFile, i = a, i + 1
        else
            Usage("unknown argument " .. a)
        end
    end
end
if not root or not savedFile then Usage() end
root = root:gsub("\\", "/"):gsub("/$", "")

-- [[ Helpers ]] --
local function FileExists(path)
    local f = io.open(path, "rb")
    if f then f:close() return true end
    return false
end

local function LoadSaved(path)
    local chunk = assert(loadfile(path))
    local t = {}
    setfenv(chunk, t)
    chunk()
    return t
end

local function DeepCopy(v)
    if type(v) ~= "table" then return v end
    local r = {}
    for k, w in next, v do r[k] = DeepCopy(w) end
    return r
end

-- live becomes equal to snap in place: the same tables refilled, so a module that holds one keeps it
local function Sync(live, snap)
    for k in next, live do
        if snap[k] == nil then live[k] = nil end
    end
    for k, v in next, snap do
        local lv = live[k]
        if type(v) == "table" then
            if type(lv) == "table" then Sync(lv, v) else live[k] = DeepCopy(v) end
        elseif lv ~= v then
            live[k] = v
        end
    end
end

-- the number of leaves that differ between a and b
local function DiffCount(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        if a == b then return 0 end
        local n = 0
        if type(a) == "table" then for _, v in next, a do n = n + DiffCount(v, nil) end return math.max(n, 1) end
        if type(b) == "table" then for _, v in next, b do n = n + DiffCount(nil, v) end return math.max(n, 1) end
        return 1
    end
    local n = 0
    for k, v in next, a do n = n + DiffCount(v, b[k]) end
    for k, v in next, b do if a[k] == nil then n = n + DiffCount(nil, v) end end
    return n
end

local function KeyLess(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return ta < tb end
    if ta == "number" or ta == "string" then return a < b end
    return tostring(a) < tostring(b)
end

-- A canonical text of plain data: keys sorted, numbers exact
local function Serialize(v, buf)
    local t = type(v)
    if t == "table" then
        local keys = {}
        for k in next, v do keys[#keys + 1] = k end
        table.sort(keys, KeyLess)
        buf[#buf + 1] = "{"
        for _, k in ipairs(keys) do
            Serialize(k, buf)
            buf[#buf + 1] = "="
            Serialize(v[k], buf)
            buf[#buf + 1] = ","
        end
        buf[#buf + 1] = "}"
    elseif t == "string" then
        buf[#buf + 1] = string.format("%q", v)
    elseif t == "number" then
        buf[#buf + 1] = (v == math.floor(v) and math.abs(v) < 1e15) and string.format("%d", v) or string.format("%.17g", v)
    else
        buf[#buf + 1] = tostring(v)
    end
    return buf
end

local function ToText(v)
    return table.concat(Serialize(v, {}))
end

local function Hash(s)
    local h = 5381
    local len = #s
    for i = 1, len, 4000 do
        local bytes = { s:byte(i, math.min(i + 3999, len)) }
        for j = 1, #bytes do h = (h * 33 + bytes[j]) % 4294967296 end
    end
    return string.format("%08x", h)
end

-- every n-th of list (sorted) so that at most n remain
local function Spread(list, n)
    if #list <= n then return list end
    local out, step = {}, #list / n
    for k = 1, n do out[k] = list[math.floor((k - 1) * step) + 1] end
    return out
end

local function Median(values)
    local s = {}
    for i, v in ipairs(values) do s[i] = v end
    table.sort(s)
    local n = #s
    if n % 2 == 1 then return s[(n + 1) / 2] end
    return (s[n / 2] + s[n / 2 + 1]) / 2
end

-- error texts without GUIDs, short
local function Clean(message)
    return (tostring(message):gsub("Player%-%d+%-%x+", "<guid>"):sub(1, 200))
end

-- [[ The model of the game's answers, from an untouched read of the file ]] --
local frozen = LoadSaved(savedFile)
local live = LoadSaved(savedFile)
local fAch = assert(frozen.KrowiAF_Achievements, "the saved file has no KrowiAF_Achievements")
local fSaved = assert(frozen.KrowiAF_SavedData, "the saved file has no KrowiAF_SavedData")
local fCompleted, fNotCompleted = fAch.Completed or {}, fAch.NotCompleted or {}
local fCharacters = fSaved.CharacterList or {}

local player, playerEntries
do
    local counts = {}
    for _, record in next, fCompleted do
        if type(record.EarnedBy) == "table" then
            for guid in next, record.EarnedBy do counts[guid] = (counts[guid] or 0) + 1 end
        end
    end
    for _, byGuid in next, fNotCompleted do
        for guid in next, byGuid do counts[guid] = (counts[guid] or 0) + 1 end
    end
    local guids = {}
    for guid, n in next, counts do
        if fCharacters[guid] then guids[#guids + 1] = guid end
    end
    table.sort(guids, function(a, b) if counts[a] ~= counts[b] then return counts[a] > counts[b] end return a < b end)
    player = assert(guids[1], "no character of the list has entries")
    playerEntries = counts[player]
end
local playerRecord = fCharacters[player]

local accountFlag = 0x00020000
local earnedOverlay = {}
local earnedTime = { year = 2026, month = 10, day = 25, hour = 12 }

local numCriteriaMemo, reqMemo = {}, {}
local function NumCriteria(id)
    local n = numCriteriaMemo[id]
    if n then return n end
    n = 0
    local byGuid = fNotCompleted[id]
    if byGuid then
        for _, progress in next, byGuid do
            if type(progress) == "table" then
                for index in next, progress do
                    if type(index) == "number" and index > n then n = index end
                end
            end
        end
    end
    numCriteriaMemo[id] = n
    return n
end

local function ReqQuantity(id, index)
    local memo = reqMemo[id]
    if not memo then memo = {} reqMemo[id] = memo end
    local req = memo[index]
    if req then return req end
    local highest
    for _, progress in next, fNotCompleted[id] or {} do
        local v = type(progress) == "table" and progress[index]
        if type(v) == "number" and (not highest or v > highest) then highest = v end
    end
    req = highest and math.max(highest + 1, 2) or 1
    memo[index] = req
    return req
end

local function EarnedByPlayer(id)
    local record = fCompleted[id]
    return record and type(record.EarnedBy) == "table" and record.EarnedBy[player] or nil
end

-- the player's earned list, newest first, as GetLatestCompletedAchievements gives five
local latestCompleted = {}
do
    local list = {}
    for id, record in next, fCompleted do
        local when = (type(record.EarnedBy) == "table" and record.EarnedBy[player]) or (record.EarnedBy == nil and record.FirstCompletedOn)
        if when then list[#list + 1] = { Id = id, Date = when } end
    end
    table.sort(list, function(a, b) if a.Date ~= b.Date then return a.Date > b.Date end return a.Id > b.Id end)
    for i = 1, math.min(5, #list) do latestCompleted[i] = list[i].Id end
end

-- [[ Boot ]] --
local optionsEnvFile = root .. "/.claude/tools/headless/options-env.lua"
local optionsEnvFrom = "checkout"
if not FileExists(optionsEnvFile) then
    optionsEnvFile, optionsEnvFrom = scriptDir .. "/options-env.lua", "script folder"
end
local optionsEnv = assert(loadfile(optionsEnvFile))()

local savedNames = {}
do
    local f = assert(io.open(root .. "/Krowi_AchievementFilter.toc", "rb"))
    local toc = f:read("*a")
    f:close()
    for line in toc:gmatch("[^\r\n]+") do
        local list = line:match("^##%s*SavedVariables:%s*(.-)%s*$")
        if list then for name in list:gmatch("[%w_]+") do savedNames[#savedNames + 1] = name end end
    end
end
local savedVariables = {}
for _, name in ipairs(savedNames) do
    if live[name] ~= nil then savedVariables[name] = live[name] end
end

local bootStart = os.clock()
local ctx = optionsEnv.New(root, "Retail", { SavedVariables = savedVariables })
-- The test write log (Tests/SavedWrites.lua) a headless boot starts swaps the owners' writes for logging ones: stopped,
-- so the paths time what a player runs
if ctx.CheckWrites then ctx.CheckWrites() end
-- and the boot's garbage collected (that check's copy of the whole saved file among it), so the first path timed does
-- not pay for it while a checkout without the check does not
collectgarbage("collect")
local env, addon, KrowiAF = ctx.env, ctx.addon, ctx.KrowiAF
local function Fail(where, err) ctx.Errors[#ctx.Errors + 1] = where .. ": " .. tostring(err) end

-- The game's answers and the frames the paths touch
env.bit = { band = function(a, b)
    local result, place = 0, 1
    while a > 0 and b > 0 do
        if a % 2 == 1 and b % 2 == 1 then result = result + place end
        a, b, place = math.floor(a / 2), math.floor(b / 2), place * 2
    end
    return result
end }
rawset(env, "ACHIEVEMENT_FLAGS_ACCOUNT", accountFlag)
rawset(env, "ACHIEVEMENT_EARNED_BY", "Earned by: %s")
if type(addon.L) == "table" then rawset(addon.L, "Not earned by:", "Not earned by: %s") end

local factionName = "Neutral"
for name, value in next, KrowiAF.Enum.Faction do
    if value == playerRecord.Faction then factionName = name end
end
rawset(env, "UnitGUID", function(unit) if unit == "player" then return player end end)
rawset(env, "UnitFullName", function() return playerRecord.Name, playerRecord.Realm end)
rawset(env, "UnitClass", function() return playerRecord.Class, playerRecord.Class, 1 end)
rawset(env, "UnitFactionGroup", function() return factionName, factionName end)
addon.Faction.IsAlliance = factionName == "Alliance"
addon.Faction.IsHorde = factionName == "Horde"
addon.Faction.IsNeutral = factionName == "Neutral"
rawset(env, "GetClassColor", function() return 1, 1, 1, "ffffffff" end)
rawset(env, "GetFrameRate", function() return 60 end)
local cvar = env.C_CVar
if optionsEnv.IsStub(cvar) then rawset(cvar, "GetCVar", function() return nil end) end
local achievementFrame = env.AchievementFrame
if optionsEnv.IsStub(achievementFrame) then rawset(achievementFrame, "IsShown", function() return false end) end
rawset(env, "GetLatestCompletedAchievements", function() return unpack(latestCompleted) end)
-- The seasons are the newest the data knows, the weekly reset three days ahead, the realm on UTC (as run-tests.lua's
-- filters suite): GetObtainableState then compares numbers, as in game
do
    local function Newest(kind)
        local newest = 0
        for number in next, (addon.Data.Seasons or {})[kind] or {} do
            if type(number) == "number" and number > newest then newest = number end
        end
        return newest
    end
    local pve, pvp = Newest("PvE Season"), Newest("PvP Season")
    local mythicPlus = env.C_MythicPlus
    if optionsEnv.IsStub(mythicPlus) then rawset(mythicPlus, "GetCurrentSeason", function() return pve end) end
    local dateAndTime = env.C_DateAndTime
    if optionsEnv.IsStub(dateAndTime) then
        rawset(dateAndTime, "GetSecondsUntilWeeklyReset", function() return 3 * 86400 end)
        rawset(dateAndTime, "GetCurrentCalendarTime", function() return { year = 2026, month = 10, monthDay = 25, weekday = 1, hour = 12, minute = 0 } end)
    end
    -- an empty calendar: no event on any day
    local calendar = env.C_Calendar
    if optionsEnv.IsStub(calendar) then rawset(calendar, "GetNumDayEvents", function() return 0 end) end
    rawset(env, "GetCVar", function(name) if name == "newMythicPlusSeason" then return tostring(pve) end end)
    rawset(env, "GetCurrentArenaSeason", function() return pvp end)
    rawset(env, "GetPreviousArenaSeason", function() return pvp end)
    rawset(env, "KrowiAF_GetUtcOffsetSeconds", function() return 0 end)
end

rawset(env, "GetAchievementInfo", function(id)
    local name = "Achievement " .. tostring(id)
    if earnedOverlay[id] then
        return id, name, 10, true, earnedTime.month, earnedTime.day, earnedTime.year - 2000, "", 0, 134400, "", false, true, "", false
    end
    local record = fCompleted[id]
    if record then
        local mine = type(record.EarnedBy) == "table" and record.EarnedBy[player] or nil
        local t = os.date("*t", mine or record.FirstCompletedOn or os.time(earnedTime))
        return id, name, 10, true, t.month, t.day, t.year - 2000, "", record.EarnedBy == nil and accountFlag or 0, 134400, "",
            false, mine ~= nil, "", false
    end
    if fNotCompleted[id] then
        return id, name, 10, false, nil, nil, nil, "", 0, 134400, "", false, false, "", false
    end
    if addon.Data.Achievements and addon.Data.Achievements[id] then
        return id, name, 10, false, nil, nil, nil, "", accountFlag, 134400, "", false, false, "", false
    end
    return nil
end)
rawset(env, "GetAchievementNumCriteria", function(id) return NumCriteria(id) end)
rawset(env, "GetAchievementCriteriaInfo", function(id, index)
    local text = "Criterion " .. tostring(index)
    local req = ReqQuantity(id, index)
    if earnedOverlay[id] or EarnedByPlayer(id) then
        return text, 0, true, req, req, "", 0, 0, "", 0, true
    end
    local progress = fNotCompleted[id] and fNotCompleted[id][player]
    local v = type(progress) == "table" and progress[index] or nil
    if req > 1 then
        local quantity = type(v) == "number" and v or (v == true and req or 0)
        return text, 0, quantity >= req, quantity, req, "", 0, 0, "", 0, true
    end
    return text, 0, v == true, v == true and 1 or 0, 1, "", 0, 0, "", 0, true
end)

-- The tooltip, recorded
local tipLines, tipCount = {}, 0
local tooltip = {}
function tooltip.AddLine(_, text) tipCount = tipCount + 1 tipLines[tipCount] = tostring(text) end
function tooltip.AddDoubleLine(_, left, right) tipCount = tipCount + 1 tipLines[tipCount] = tostring(left) .. " || " .. tostring(right) end
function tooltip.NumLines() return tipCount end
function tooltip.Show() end
function tooltip.Hide() end
function tooltip.SetOwner() end
function tooltip.ClearLines() tipCount = 0 end
rawset(env, "Krowi_Tooltip", tooltip)
local function TipText()
    local parts = {}
    for i = 1, tipCount do parts[i] = tipLines[i] end
    return table.concat(parts, " / ")
end

-- The export's libraries, which options-env.lua leaves out
for _, rel in ipairs({ "Libs/LibDeflate/LibDeflate.lua", "Libs/LibSerialize/LibSerialize.lua" }) do
    local chunk, err = loadfile(root .. "/" .. rel)
    if chunk then
        setfenv(chunk, env)
        local ok, runErr = pcall(chunk, "Krowi_AchievementFilter", addon)
        if not ok then Fail(rel, runErr) end
    else
        Fail(rel, err)
    end
end

-- The rest of ADDON_LOADED and PLAYER_LOGIN that options-env.lua does not run
local dataIds = {}
for _, id in ipairs(addon.Data.AchievementIds or {}) do dataIds[#dataIds + 1] = id end
table.sort(dataIds)
if addon.Data.SavedData and type(addon.Data.SavedData.Load) == "function" then
    local ok, err = pcall(addon.Data.SavedData.Load)
    if not ok then Fail("Data.SavedData.Load", err) end
end
do
    local ok, err = pcall(function() addon.Data.TemporaryObtainable:Load() end)
    if not ok then Fail("TemporaryObtainable:Load", err) end
end
local bootErrors = #ctx.Errors
addon.Data:RegisterEndOfLoadTasks(0)
local groups = addon.Data.TasksGroups or {}
while #groups > 0 do
    local tasks = table.remove(groups)
    for _, task in ipairs(tasks) do
        local ok, err = pcall(function()
            if type(task) == "function" then task() elseif type(task) == "table" then task[1](unpack(task, 2, #task)) end
        end)
        if not ok then Fail("end-of-load task", err) end
    end
end
local endOfLoadErrors = #ctx.Errors - bootErrors
assert(addon.LoadState.AreSpecialCategoriesLoaded(), "the special categories did not load")
assert(addon.LoadState.IsCacheBuilt(), "the cache walk did not finish")
local bootSeconds = os.clock() - bootStart

local function Resolve(name, candidates)
    for _, c in ipairs(candidates) do
        local owner = c.Get()
        if type(owner) == "table" and type(owner[name]) == "function" then return owner[name], c.Name end
    end
    error("no candidate has " .. name)
end
local loadWatched, loadWatchedFrom
do
    local ok, fn, from = pcall(Resolve, "LoadWatchedAchievements", {
        { Name = "addon.SavedVariables.Achievements", Get = function() return addon.SavedVariables and addon.SavedVariables.Achievements end },
        { Name = "addon.SpecialCategories", Get = function() return addon.SpecialCategories end },
        { Name = "addon.Data.SavedData.AchievementData", Get = function() return addon.Data.SavedData and addon.Data.SavedData.AchievementData end },
    })
    if ok then loadWatched, loadWatchedFrom = fn, from else loadWatchedFrom = "not found" end
end

local function SnapshotSaved()
    local snap = {}
    for _, name in ipairs(savedNames) do snap[name] = DeepCopy(rawget(env, name)) end
    return snap
end
local function RestoreSaved(snap)
    for _, name in ipairs(savedNames) do
        local lv, sv = rawget(env, name), snap[name]
        if type(lv) == "table" and type(sv) == "table" then
            Sync(lv, sv)
        elseif lv ~= sv then
            rawset(env, name, DeepCopy(sv))
        end
    end
end
local function SavedDiff(a, b)
    local n = 0
    for _, name in ipairs(savedNames) do n = n + DiffCount(a[name], b[name]) end
    return n
end
local postBoot = SnapshotSaved()
local bootChanged = SavedDiff(postBoot, frozen) -- frozen is the file as read

-- [[ Samples, all from the model and the addon's data, by sorted id ]] --
local achievements = addon.Data.Achievements
local filters = addon.Settings.GetObject("filters")
local earnedByFilter = type(filters) == "table" and filters.EarnedBy or "Account"
-- IsCompleted and IsAccountWide as the achievement button sets them when the window draws the row
local function MarkAsShown(achievement)
    local _, _, _, completed, _, _, _, _, flags, _, _, _, wasEarnedByMe = env.GetAchievementInfo(achievement.Id)
    achievement.IsAccountWide = flags ~= nil and env.bit.band(flags, accountFlag) == accountFlag or nil
    if (earnedByFilter == "Account" and completed or wasEarnedByMe) or (earnedByFilter == "CharacterAccount" and completed and wasEarnedByMe)
        or (earnedByFilter == "CharacterAccount" and completed and not wasEarnedByMe) then
        achievement.IsCompleted = true
    else
        achievement.IsCompleted = nil
    end
end

local earnedBySample, mostProgressSample, otherFactionSample, earnSample, watchSample = {}, {}, {}, {}, {}
do
    local namesCandidates, progressCandidates, factionCandidates, watchCandidates = {}, {}, {}, {}
    local watched = fAch.Watched or {}
    for _, id in ipairs(dataIds) do
        local a = achievements[id]
        if a then
            local record = fCompleted[id]
            if (record and type(record.EarnedBy) == "table") or fNotCompleted[id] then namesCandidates[#namesCandidates + 1] = a end
            if not record and fNotCompleted[id] and fNotCompleted[id][player] and NumCriteria(id) > 0 then progressCandidates[#progressCandidates + 1] = a end
            if a.OtherFactionAchievementId then factionCandidates[#factionCandidates + 1] = a end
            if not watched[id] then watchCandidates[#watchCandidates + 1] = a end
        end
    end
    earnedBySample = Spread(namesCandidates, 200)
    mostProgressSample = Spread(progressCandidates, 200)
    otherFactionSample = Spread(factionCandidates, 200)
    watchSample = Spread(watchCandidates, 100)
    -- earned: every achievement of the data with progress of the player's own (earned by others or by nobody), one
    -- slice per repetition
    local earnCandidates = {}
    for _, id in ipairs(dataIds) do
        if achievements[id] and fNotCompleted[id] and fNotCompleted[id][player] and not EarnedByPlayer(id) then
            earnCandidates[#earnCandidates + 1] = achievements[id]
        end
    end
    earnSample = earnCandidates
    for _, list in ipairs({ earnedBySample, mostProgressSample, otherFactionSample }) do
        for _, a in ipairs(list) do MarkAsShown(a) end
    end
end

local sections = {}
for _, section in ipairs(addon.Gui.AchievementTooltip.Sections) do
    local info = debug.getinfo(section.Add, "S")
    local file = info and info.source:match("([^/\\]+)%.lua$")
    if file then sections[file] = section end
end
local earnedBySection = assert(sections.BlizzardDefault, "no tooltip section from BlizzardDefault.lua")
local mostProgressSection = assert(sections.MostProgress, "no tooltip section from MostProgress.lua")
local otherFactionSection = assert(sections.OtherFaction, "no tooltip section from OtherFaction.lua")

local function TooltipPass(section, sample, out)
    for _, a in ipairs(sample) do
        tipCount = 0
        if section:CheckAdd(a) then section:Add(a) end
        if out then out[#out + 1] = tostring(a.Id) .. ": " .. TipText() end
    end
end

local function WatchListIds()
    local lines = {}
    for i, category in ipairs(addon.SpecialCategories.WatchList or {}) do
        local ids = {}
        local function Collect(c)
            for _, a in next, c.Achievements or {} do ids[#ids + 1] = a.Id end
            for _, child in next, c.Children or {} do Collect(child) end
        end
        Collect(category)
        table.sort(ids)
        lines[#lines + 1] = tostring(i) .. ": " .. table.concat(ids, ",")
    end
    return lines
end

local function SortedById(list)
    local copy = {}
    for i, v in ipairs(list) do copy[i] = v end
    table.sort(copy, function(a, b) return a.Id < b.Id end)
    return copy
end

local dataManager = addon.DataManager
local characters = dataManager.Characters
local function PlayerPoints()
    for _, c in ipairs(characters.Sorted()) do
        if c.Guid == player then return c.Points end
    end
end

local summaryCaptured
local function Dummy()
    local mt = {}
    local d = setmetatable({}, mt)
    mt.__index = function() return d end
    mt.__call = function() return d end
    local zero = function() return 0 end
    mt.__add, mt.__sub, mt.__mul, mt.__div, mt.__unm = zero, zero, zero, zero, zero
    return d
end
local summarySelf = Dummy()
rawset(summarySelf, "AchievementsFrame", { Update = function(_, list)
    if summaryCaptured then
        local copy = {}
        for i, id in ipairs(list or {}) do copy[i] = id end
        summaryCaptured[#summaryCaptured + 1] = copy
    end
    return 0
end })

local earnReps = 10
local function EarnSlice(rep)
    local size = math.floor(#earnSample / earnReps)
    local slice = {}
    for i = (rep - 1) * size + 1, rep * size do slice[#slice + 1] = earnSample[i] end
    return slice
end

-- The session's earned list (RegisterNewAchievementEarned inserts at its front, so each earn costs the list's length):
-- a session earns a handful, the benchmark thousands, so the list is emptied whenever the saved variables are put back.
-- It is a file-local of the function's owner, reached as the function's upvalue named newAchievementsEarned; the
-- earned path checks it by its effect (one entry per earn) and fails on its own row when it is not found
local registerEarnedFrom, earnedList = "not found", nil
do
    local ok, registerEarned, from = pcall(Resolve, "RegisterNewAchievementEarned", {
        { Name = "addon.SavedVariables.Achievements", Get = function() return addon.SavedVariables and addon.SavedVariables.Achievements end },
        { Name = "addon.Data.SavedData.AchievementData", Get = function() return addon.Data.SavedData and addon.Data.SavedData.AchievementData end },
    })
    if ok then
        registerEarnedFrom = from
        for i = 1, 50 do
            local name, value = debug.getupvalue(registerEarned, i)
            if not name then break end
            if name == "newAchievementsEarned" and type(value) == "table" then earnedList = value break end
        end
        if not earnedList then registerEarnedFrom = from .. " (no upvalue newAchievementsEarned)" end
    end
end
local function ResetEarnedList()
    if not earnedList then error("the earned list of RegisterNewAchievementEarned was not found") end
    for k in next, earnedList do earnedList[k] = nil end
end

-- The Watch List in one of its two modes (the player's own list or the account's): the setting set for the path and
-- put back after it
local watchModeKey = "categories.watchList.characterSpecific"
local watchModeBefore
local function WatchMode(characterSpecific)
    return function()
        watchModeBefore = addon.Settings.Get(watchModeKey)
        addon.Settings.Set(watchModeKey, characterSpecific)
    end
end
local function WatchModeBack()
    addon.Settings.Set(watchModeKey, watchModeBefore)
end
local function WatchLoad(out)
    if not loadWatched then error("LoadWatchedAchievements was not found") end
    addon.ResetWatchListCategories()
    loadWatched()
    if out then for _, line in ipairs(WatchListIds()) do out[#out + 1] = line end end
end
local function WatchToggle(out)
    for _, a in ipairs(watchSample) do addon.WatchAchievement(a, false) end
    if out then for _, line in ipairs(WatchListIds()) do out[#out + 1] = "watched " .. line end end
    for _, a in ipairs(watchSample) do addon.ClearWatchAchievement(a, false) end
    if out then for _, line in ipairs(WatchListIds()) do out[#out + 1] = "cleared " .. line end end
end

-- [[ The paths, in this order ]] --
-- Repetitions are fixed so that runs stay comparable; each round lasts about 100 ms or more on Krowi's PC (os.clock
-- counts whole milliseconds on Windows). Ops: the operations one round does (achievements shown, lists built, earns).
-- Parts: output lines that start with a part's name get a row and a section of their own, so an output that follows
-- the tables' next order (raw) is told apart from its sorted form
local paths = {
    { Name = "tooltip-earned-by", Reps = 15, Ops = 15 * #earnedBySample, Run = function(out) TooltipPass(earnedBySection, earnedBySample, out) end },
    { Name = "tooltip-most-progress", Reps = 15, Ops = 15 * #mostProgressSample, Run = function(out) TooltipPass(mostProgressSection, mostProgressSample, out) end },
    { Name = "tooltip-other-faction", Reps = 160, Ops = 160 * #otherFactionSample, Run = function(out) TooltipPass(otherFactionSection, otherFactionSample, out) end },
    { Name = "datamanager-list", Reps = 2000, Ops = 2000, Run = function(out)
        local list = characters.Sorted()
        if out then for _, c in ipairs(list) do out[#out + 1] = ToText(c) end end
    end },
    { Name = "datamanager-gather", Reps = 60, Ops = 60, Parts = { "sorted", "raw" }, Run = function(out)
        local data = dataManager.GatherCharacter(player)
        if out then
            out[#out + 1] = "sorted " .. ToText({ Guid = data.Guid, Character = data.Character,
                Completed = SortedById(data.Completed), NotCompleted = SortedById(data.NotCompleted) })
            out[#out + 1] = "raw " .. ToText(data)
        end
    end },
    -- the text follows GatherCharacter's next order, as the export a player gets
    { Name = "datamanager-export", Reps = 2, Ops = 2, Run = function(out)
        local text = dataManager.EncodeCharacter(dataManager.GatherCharacter(player))
        if type(text) ~= "string" then error("the export is no text") end
        if out then out[#out + 1] = text end
    end },
    { Name = "watchlist-load", Reps = 40000, Ops = 40000, Writes = true, Run = WatchLoad },
    { Name = "watchlist-toggle", Reps = 160, Ops = 160 * #watchSample, Writes = true, Run = WatchToggle },
    { Name = "watchlist-load-account", Reps = 4000, Ops = 4000, Writes = true, Before = WatchMode(false), After = WatchModeBack, Run = WatchLoad },
    { Name = "watchlist-toggle-account", Reps = 160, Ops = 160 * #watchSample, Writes = true, Before = WatchMode(false), After = WatchModeBack, Run = WatchToggle },
    { Name = "summary-refresh", Reps = 20, Ops = 20, Writes = true, Run = function(out)
        local selectedTab = addon.Gui.SelectedTab
        addon.Gui.SelectedTab = nil
        summaryCaptured = out and {} or nil
        local ok, err = pcall(env.KrowiAF_SummaryFrameMixin.Update, summarySelf, "ACHIEVEMENT_EARNED")
        addon.Gui.SelectedTab = selectedTab
        if not ok then error(err, 0) end
        if out then
            if not summaryCaptured[1] then error("the Summary drew no list") end
            out[#out + 1] = table.concat(summaryCaptured[1], ",")
        end
        summaryCaptured = nil
    end },
    { Name = "cache-walk", Reps = 1, Ops = 1, Writes = true, Run = function(out)
        addon.ResetCache()
        local done = false
        addon.BuildCacheAsync(function() done = true end)
        if not done then error("the walk did not finish at once") end
        if out then
            local criteria = addon.GetBuiltCriteriaCache and addon.GetBuiltCriteriaCache()
            out[#out + 1] = "criteria " .. tostring(criteria and #criteria)
            for _, c in ipairs(characters.Sorted()) do out[#out + 1] = ToText(c) end
        end
    end },
    -- each repetition earns its own slice of the sample; after earnReps slices (one cycle: every id earned once) the
    -- saved variables are put back off the clock, so no id is earned twice on the same state
    { Name = "achievement-earned", Reps = earnReps * 4, Cycle = earnReps, Ops = 4 * earnReps * math.floor(#earnSample / earnReps),
        Writes = true, Reset = ResetEarnedList,
        Before = function() for _, a in ipairs(earnSample) do earnedOverlay[a.Id] = true end end,
        After = function() earnedOverlay = {} for _, a in ipairs(earnSample) do MarkAsShown(a) end end,
        Run = function(out, rep)
            local slice = EarnSlice(((rep or 1) - 1) % earnReps + 1)
            for _, a in ipairs(slice) do addon.OnAchievementEarned(a.Id) end
            if out then
                -- the earned list proves it is the session's list: one entry per earn of this pass
                if #earnedList ~= #slice then error("the earned list holds " .. #earnedList .. " entries after " .. #slice .. " earns") end
                out[#out + 1] = "points " .. tostring(PlayerPoints())
                for _, a in ipairs(slice) do
                    MarkAsShown(a)
                    tipCount = 0
                    if earnedBySection:CheckAdd(a) then earnedBySection:Add(a) end
                    out[#out + 1] = tostring(a.Id) .. ": " .. TipText()
                end
            end
        end },
}

-- [[ Run ]] --
local results, outputs, anyError = {}, {}, false
for _, path in ipairs(paths) do
    local errorsBefore = #ctx.Errors
    local snap
    local r = { Name = path.Name, Reps = path.Reps, Ops = path.Ops, Times = {} }
    local function PutBack()
        if snap then RestoreSaved(snap) end
        if path.Reset then path.Reset() end
    end
    local ok, err = pcall(function()
        if path.Before then path.Before() end
        snap = path.Writes and SnapshotSaved() or nil -- after Before, which may change a setting for the path
        PutBack()
        local first = {}
        path.Run(first)
        PutBack()
        for _ = 1, rounds do
            collectgarbage("collect")
            local elapsed, t0 = 0, os.clock()
            for rep = 1, path.Reps do
                path.Run(nil, rep)
                -- a path that cannot repeat on the same state puts it back after each cycle, off the clock
                if path.Cycle and rep % path.Cycle == 0 and rep < path.Reps then
                    elapsed = elapsed + (os.clock() - t0)
                    PutBack()
                    collectgarbage("collect")
                    t0 = os.clock()
                end
            end
            elapsed = elapsed + (os.clock() - t0)
            r.Times[#r.Times + 1] = elapsed * 1000
            PutBack()
        end
        local last = {}
        path.Run(last)
        PutBack()
        if path.After then path.After() end
        if #first == 0 then error("no output") end
        if path.Parts then
            r.Parts = {}
            for _, part in ipairs(path.Parts) do
                local function Pick(lines)
                    local picked = {}
                    for _, line in ipairs(lines) do
                        if line:sub(1, #part + 1) == part .. " " then picked[#picked + 1] = line end
                    end
                    return table.concat(picked, "\n")
                end
                local output = Pick(first)
                r.Parts[#r.Parts + 1] = { Name = path.Name .. "/" .. part, Output = output, Stable = output == Pick(last) }
            end
        else
            r.Output = table.concat(first, "\n")
            r.Stable = r.Output == table.concat(last, "\n")
        end
    end)
    if not ok then r.Error = Clean(err) end
    if #ctx.Errors > errorsBefore then
        r.Error = r.Error or ("errors: " .. (#ctx.Errors - errorsBefore) .. ", first: " .. Clean(ctx.Errors[errorsBefore + 1]))
    end
    if r.Error then anyError = true end
    results[#results + 1] = r
    if r.Parts then
        for _, part in ipairs(r.Parts) do outputs[#outputs + 1] = "## " .. part.Name .. "\n" .. part.Output .. "\n" end
    else
        outputs[#outputs + 1] = "## " .. path.Name .. "\n" .. (r.Output or "") .. "\n"
    end
end
local afterChanged = SavedDiff(SnapshotSaved(), postBoot)

-- [[ Report ]] --
local function Count(t) local n = 0 for _ in next, t or {} do n = n + 1 end return n end
print(("bench-playtime: %s, options-env from the %s, %d files, boot %.1f s, %d rounds"):format(root, optionsEnvFrom, ctx.FilesLoaded, bootSeconds, rounds))
print(("saved file: %d characters, %d Completed, %d NotCompleted, %d Watched; player: the character with the most entries (%d)")
    :format(Count(fCharacters), Count(fCompleted), Count(fNotCompleted), Count(fAch.Watched), playerEntries))
print(("boot: %d load errors, %d end-of-load errors; the boot changed %d saved leaves against the file")
    :format(bootErrors, endOfLoadErrors, bootChanged))
print(("resolved: LoadWatchedAchievements in %s, RegisterNewAchievementEarned in %s"):format(loadWatchedFrom, registerEarnedFrom))
for i = 1, math.min(3, #ctx.Errors) do print("  error: " .. Clean(ctx.Errors[i])) end
print(("samples: earned by %d, most progress %d, other faction %d, earned %d, watch %d")
    :format(#earnedBySample, #mostProgressSample, #otherFactionSample, #earnSample, #watchSample))
do
    local accountWide, players, inData = 0, 0, 0
    for id, entry in next, fAch.Watched or {} do
        if type(entry) == "table" and entry.AccountWide then accountWide = accountWide + 1 end
        if type(entry) == "table" and entry[player] then players = players + 1 end
        if achievements[id] then inData = inData + 1 end
    end
    print(("watched in the file: %d account wide, %d the player's, %d known to the data; character specific list: %s")
        :format(accountWide, players, inData, tostring(addon.Settings.Get("categories.watchList.characterSpecific"))))
end
print("")
local rowFormat = "%-28s %6s %6s %10s %21s %9s %9s %s"
print(rowFormat:format("path", "ops", "reps", "median ms", "spread ms (min-max)", "hash", "bytes", "stable"))
for _, r in ipairs(results) do
    if r.Error then
        print(("%-28s ERROR %s"):format(r.Name, r.Error))
    else
        local lo, hi = math.huge, -math.huge
        for _, t in ipairs(r.Times) do lo, hi = math.min(lo, t), math.max(hi, t) end
        local timing = { tostring(r.Ops), tostring(r.Reps), ("%.2f"):format(Median(r.Times)), ("%8.2f - %8.2f"):format(lo, hi) }
        if r.Parts then
            print(rowFormat:format(r.Name, timing[1], timing[2], timing[3], timing[4], "", "", ""))
            for _, part in ipairs(r.Parts) do
                print(rowFormat:format("  " .. part.Name, "", "", "", "", Hash(part.Output), #part.Output, part.Stable and "yes" or "NO"))
            end
        else
            print(rowFormat:format(r.Name, timing[1], timing[2], timing[3], timing[4], Hash(r.Output), #r.Output, r.Stable and "yes" or "NO"))
        end
    end
end
print("")
print(("saved variables after every path, against the state after the boot: %d leaves differ"):format(afterChanged))

if outFile then
    local text = table.concat(outputs, "")
    local f = assert(io.open(outFile, "wb"))
    f:write(text)
    f:close()
    print(("outputs: %s (%d bytes, hash %s)"):format(outFile, #text, Hash(text)))
end
if anyError then os.exit(1) end