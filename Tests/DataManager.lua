local _, addon = ...

-- The Data Manager's text boxes (docs/work/2026-11-25-leave-acegui), game only: what a player copies out of them and
-- pastes into them arrives whole, and a log can't be edited. Each check goes through the same functions as the section's
-- buttons (Features/DataManager/Transfer.lua: GatherCharacter, EncodeCharacter, ImportCharacter; the log rows'
-- addon.Gui.TextFrame:ShowReadOnly), so it checks the text a player gets. The import writes saved data, so it imports only a made-up character and puts back every entry it
-- touched, also when a check fails.

local dataManager = {}
local testGuid = "Player-0-KAFTEST"

dataManager.Scenarios = {
    -- The player's own export, set into the text window's box and read back: whether every byte came back
    {Name = "export-roundtrip", Recorded = "equal=yes", Target = "equal=yes"},
    -- A made-up character with one earned and one unearned achievement, encoded, set into the box, read back and imported:
    -- whether the character list and the achievement data then hold it, then all of it removed again
    {Name = "import-roundtrip", Recorded = "imported=yes list=yes earned=yes progress=yes", Target = "imported=yes list=yes earned=yes progress=yes"},
    -- Retail with a log in the slot: a letter and an Enter put into the log's box are each taken out again (Enter was kept
    -- until the code review of docs/work/2026-11-25-leave-acegui); since the Data Manager became a section of the options
    -- window (docs/work/2026-12-05-data-manager) the log opens read-only in the text window
    {Name = "log-read-only", Recorded = "letter=kept enter=kept", Target = "letter=kept enter=kept", RetailOnly = true},
}

local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in next, value do
        copy[k] = DeepCopy(v)
    end
    return copy
end

-- The text window, or nil while the player has it open: the step would replace its title, button and text
local textWindowOpen = "the text window is open (an export or import); close it first"
local function TextBox()
    if KrowiAF_TextFrame and KrowiAF_TextFrame:IsShown() then
        return nil
    end
    return addon.Gui.TextFrame:Get("Data Manager test")
end

local observe = {}

function observe.ExportRoundtrip(observations)
    local frame = TextBox()
    if not frame then
        return nil, textWindowOpen
    end
    local text = addon.DataManager.EncodeCharacter(addon.DataManager.GatherCharacter(UnitGUID("player")))
    frame:Show()
    frame.Input:SetText(text)
    local got = frame.Input:GetText()
    frame.Input:SetText("")
    frame:Hide()
    tinsert(observations, ("export-roundtrip: %d characters set, %d read back"):format(#text, #got))
    return got == text and "equal=yes" or "equal=no"
end

-- Two achievements the made-up character can take: one the player earned on this character (the import keeps an
-- earned one only then, AchievementData.SetEarnedBy) and one that is not account-wide (SetNotEarnedBy skips those)
local function PickAchievements()
    local earnedId, unearnedId
    for _, id in ipairs(addon.Data.AchievementIds) do
        local _, _, _, _, _, _, _, _, flags, _, _, _, wasEarnedByMe = addon.GetAchievementInfo(id)
        if bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) ~= ACHIEVEMENT_FLAGS_ACCOUNT then
            if not earnedId and wasEarnedByMe then
                earnedId = id
            elseif not unearnedId and id ~= earnedId then
                unearnedId = id
            end
        end
        if earnedId and unearnedId then
            break
        end
    end
    return earnedId, unearnedId
end

function observe.ImportRoundtrip(observations)
    local frame = TextBox()
    if not frame then
        return nil, textWindowOpen
    end
    local earnedId, unearnedId = PickAchievements()
    if not (earnedId and unearnedId) then
        return nil, "no earned, non account-wide achievement on this character to import"
    end
    local saved = {
        Character = addon.SavedVariables.SavedData.Get("CharacterList")[testGuid],
        Completed = DeepCopy(addon.SavedVariables.Achievements.Get("Completed")[earnedId]),
        NotCompleted = DeepCopy(addon.SavedVariables.Achievements.Get("NotCompleted")[unearnedId]),
        NextCharacterId = addon.SavedVariables.SavedData.Get("NextCharacterId"),
    }
    local own = addon.SavedVariables.SavedData.Get("CharacterList")[UnitGUID("player")]
    local character = DeepCopy(own) or {}
    character.Guid, character.Name, character.Realm, character.Ignore = testGuid, "KAF Test", "Test", nil
    local text = addon.DataManager.EncodeCharacter({
        Guid = testGuid,
        Character = character,
        Completed = { { Id = earnedId, Date = time() } },
        NotCompleted = { { Id = unearnedId, Progress = { 7 } } },
    })
    frame:Show()
    frame.Input:SetText(text)
    local ok, imported = pcall(addon.DataManager.ImportCharacter, frame.Input:GetText())
    frame.Input:SetText("")
    frame:Hide()

    local list = addon.SavedVariables.SavedData.Get("CharacterList")[testGuid]
    local completed = addon.SavedVariables.Achievements.Get("Completed")[earnedId]
    local notCompleted = addon.SavedVariables.Achievements.Get("NotCompleted")[unearnedId]
    local id = list and list.Id -- the records are keyed by the registry's id
    local slot = notCompleted and id and notCompleted[id]
    local got = ("imported=%s list=%s earned=%s progress=%s"):format(
        ok and imported and "yes" or "no",
        list and list.Name == "KAF Test" and "yes" or "no",
        completed and completed.EarnedBy and id and completed.EarnedBy[id] and "yes" or "no",
        type(slot) == "table" and slot[1] == 7 and "yes" or "no")

    -- Every entry the import touched goes back as it was before
    addon.SavedVariables.SavedData.RestoreCharacter(testGuid, saved.Character, saved.NextCharacterId)
    addon.SavedVariables.Achievements.RestoreRecord("Completed", earnedId, saved.Completed)
    addon.SavedVariables.Achievements.RestoreRecord("NotCompleted", unearnedId, saved.NotCompleted)
    tinsert(observations, ("import-roundtrip: achievements %d (earned) and %d (unearned), %d characters%s"):format(
        earnedId, unearnedId, #text, ok and "" or (", import error: " .. tostring(imported))))
    return got
end

-- The box answers a change after the change: OnTextChanged fires on a later frame, not inside Insert (seen in game,
-- 2026-11-25), so each check reads the log a moment later
local settle = 0.2

-- The first log in the slot (Slots.lua, DataManagerTabs), opened as its row in the section opens it
function observe.LogReadOnly(observations, report)
    local entry = addon.Slots.DataManagerTabs.Entries[1]
    if not entry then
        report(nil, "no log: Retail with a feature that adds one (Event reminders)")
        return
    end
    if KrowiAF_TextFrame and KrowiAF_TextFrame:IsShown() then
        report(nil, textWindowOpen)
        return
    end
    local before = entry.GetText() or ""
    local frame = addon.Gui.TextFrame:ShowReadOnly(entry.Name, before)
    local function Finish(letter, enter)
        frame:Hide()
        tinsert(observations, ("log-read-only: %s, %d characters in the log"):format(tostring(entry.Name), #before))
        report(("letter=%s enter=%s"):format(letter and "kept" or "changed", enter and "kept" or "changed"))
    end
    -- A letter put in at the cursor, then Enter as the box's template handles it (ScrollingEditBoxMixin: Enter inserts a
    -- new line through Insert); each must leave the log as it was (a real key press agreed, Retail, 2026-11-25)
    local editBox = frame.Input:GetEditBox()
    editBox:SetCursorPosition(0)
    editBox:Insert("x")
    C_Timer.After(settle, function()
        local letter = frame.Input:GetText() == before
        frame.Input.Box:Insert("\n")
        C_Timer.After(settle, function()
            Finish(letter, frame.Input:GetText() == before)
        end)
    end)
end

-- Each step reports got (nil with a reason to skip) through report; only the log's waits before it does
local steps = {
    ["export-roundtrip"] = function(observations, report) report(observe.ExportRoundtrip(observations)) end,
    ["import-roundtrip"] = function(observations, report) report(observe.ImportRoundtrip(observations)) end,
    ["log-read-only"] = observe.LogReadOnly,
}

local function Result(scenario, status, tail, targetMet)
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = true,
        Line = ("datamanager/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, tail),
    }
end

-- The scenarios one after another, each once the one before has reported
addon.Tests.Async.datamanager = true
addon.Tests.Suites.datamanager = function(done)
    local results, observations = {}, {}
    local index = 0
    local Next
    local function Record(scenario, got, reason)
        if got == nil then
            tinsert(results, Result(scenario, "SKIP", tostring(reason)))
        else
            local targetMet = got == scenario.Target
            tinsert(results, Result(scenario, got == scenario.Recorded and "PASS" or "FAIL",
                ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open"), targetMet))
        end
        Next()
    end
    function Next()
        index = index + 1
        local scenario = dataManager.Scenarios[index]
        if not scenario then
            done(results, observations)
            return
        end
        if scenario.RetailOnly and not addon.Util.IsMainline then
            tinsert(results, Result(scenario, "SKIP", "Retail only"))
            Next()
            return
        end
        local ok, err = pcall(steps[scenario.Name], observations, function(got, reason)
            Record(scenario, got, reason)
        end)
        if not ok then
            tinsert(results, Result(scenario, "FAIL", "error: " .. tostring(err)))
            Next()
        end
    end
    Next()
end

addon.Tests.Ready.datamanager = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end