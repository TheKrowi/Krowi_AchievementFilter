local _, addon = ...
local dataManager = addon.DataManager
local savedData, savedAchievements = addon.SavedVariables.SavedData, addon.SavedVariables.Achievements

-- A character's export and import from the Data Manager's section, through the core's text window. The import's
-- answers are popups (docs/work/2026-12-04-data-manager-import): a notice has one button, Okay (Krowi, 2026-12-04):
-- Blizzard's own notification dialog on both clients, which sets the text as is. The replace question is Blizzard's
-- generic confirmation on Retail and a dialog of the addon's own on Classic.

-- The export's text and the import, shared by the section's buttons and the datamanager suite (Tests/DataManager.lua),
-- so the suite checks the text a player gets and pastes (docs/work/2026-11-25-leave-acegui)

-- What an export of a saved character holds: its list entry, the achievements it earned with their dates and the progress
-- of those it has not. The exchange format keys nothing by the file's own character ids, which mean nothing in another
-- file: the list entry goes out without its Id, a slot without progress as an empty table, as before ids
-- (docs/work/2026-12-07-saved-data-owners, Decision 6)
function dataManager.GatherCharacter(guid)
    local id = savedData.IdOf(guid)
    local completed = {}
    for achievementId, achievement in next, savedAchievements.Get("Completed") do
        if achievement.EarnedBy and achievement.EarnedBy[id] then
            tinsert(completed, {
                Id = achievementId,
                Date = achievement.EarnedBy[id]
            })
        end
    end

    local notCompleted = {}
    for achievementId, row in next, savedAchievements.Get("NotCompleted") do
        local slot = row[id]
        if slot then
            tinsert(notCompleted, {
                Id = achievementId,
                Progress = slot == true and {} or slot
            })
        end
    end

    local character
    local saved = savedData.Get("CharacterList")[guid]
    if saved then
        character = {}
        for key, value in next, saved do
            if key ~= "Id" then
                character[key] = value
            end
        end
    end

    return {
        Guid = guid,
        Character = character,
        Completed = completed,
        NotCompleted = notCompleted
    }
end

-- The text of an export: serialized, compressed and made printable
function dataManager.EncodeCharacter(data)
    local LibSerialize = LibStub("LibSerialize")
    local LibDeflate = LibStub("LibDeflate")
    local serialized = LibSerialize:Serialize(data)
    local compressed = LibDeflate:CompressDeflate(serialized)
    return LibDeflate:EncodeForPrint(compressed)
end

-- Whether data has the shape GatherCharacter gives: checked before anything is written, so a text that is no export
-- never leaves half a character in the saved data (docs/work/2026-12-04-data-manager-import)
local function IsCharacterExport(data)
    if type(data) ~= "table" or type(data.Guid) ~= "string" or type(data.Character) ~= "table"
        or type(data.Completed) ~= "table" or type(data.NotCompleted) ~= "table" then
        return false
    end
    for _, achievement in next, data.Completed do
        if type(achievement) ~= "table" or type(achievement.Id) ~= "number" or type(achievement.Date) ~= "number" then
            return false
        end
    end
    for _, achievement in next, data.NotCompleted do
        if type(achievement) ~= "table" or type(achievement.Id) ~= "number" or type(achievement.Progress) ~= "table" then
            return false
        end
    end
    return true
end

-- An export's text, decoded, or nil when it is no character export
local function DecodeCharacter(text)
    local LibSerialize = LibStub("LibSerialize")
    local LibDeflate = LibStub("LibDeflate")

    local decoded = LibDeflate:DecodeForPrint(text)
    if not decoded then
        return
    end
    local decompressed = LibDeflate:DecompressDeflate(decoded)
    if not decompressed then
        return
    end
    local success, data = LibSerialize:Deserialize(decompressed)
    if not success or not IsCharacterExport(data) then
        return
    end
    return data
end

-- An export's text read back into the saved data (docs/work/2026-12-04-data-manager-import, Krowi's decisions): true when
-- imported; else false and why: "notExport" (nothing written), "ownCharacter" (the logged-in character, whose data the
-- addon keeps itself) or "exists" (a character already in the list, with its name: import again with replace once the
-- player said yes)
function dataManager.ImportCharacter(text, replace)
    local data = DecodeCharacter(text)
    if not data then
        return false, "notExport"
    end
    if data.Guid == UnitGUID("player") then
        return false, "ownCharacter"
    end
    local existing = savedData.Get("CharacterList")[data.Guid]
    if existing and not replace then
        return false, "exists", existing.Name or data.Character.Name
    end

    savedData.PutImportedCharacter(data.Guid, data.Character)
    local achievementData = addon.SavedVariables.Achievements
    -- Only whether it is account-wide comes from the game; the rest from the export
    local function IsAccountWide(id)
        local flags = select(9, addon.GetAchievementInfo(id))
        return bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT
    end
    for _, achievement in next, data.Completed do
        -- The export says this character earned it; the game's info is the importing character's (Krowi's decision 2)
        local dateTable = date("*t", achievement.Date)
        achievementData.SetEarnedBy(data.Guid, achievement.Id, IsAccountWide(achievement.Id), true, dateTable.year - 2000, dateTable.month, dateTable.day)
    end
    for _, achievement in next, data.NotCompleted do
        local isAccountWide = IsAccountWide(achievement.Id)
        achievementData.SetNotEarnedBy(data.Guid, achievement.Id, isAccountWide, false, nil, true)
        for criteriaIndex, criteriaValue in next, achievement.Progress do
            achievementData.SetCriteriaProgress(data.Guid, achievement.Id, isAccountWide, false, criteriaIndex, criteriaValue)
        end
    end
    return true
end

-- The section drawn again, so it reads the saved characters anew
function dataManager.Refresh()
    local controller = addon.Options.Window.Controller
    if controller and controller:IsShown() then
        addon.Options.Open(nil, dataManager.SectionId)
    end
end

local function ShowNotice(text)
    StaticPopup_ShowNotification("KrowiAF_", "DataManagerImport", text)
end

local function Confirm(text, callback)
    text = text:gsub("%%", "%%%%")
    if addon.Util.IsClassicWithAchievements then
        StaticPopupDialogs["KrowiAF_DataManagerImportReplace"] = {
            text = text,
            button1 = YES,
            button2 = NO,
            OnAccept = callback,
            hideOnEscape = 1,
            timeout = 0,
            whileDead = 1,
        }
        StaticPopup_Show("KrowiAF_DataManagerImportReplace")
        return
    end
    StaticPopup_ShowCustomGenericConfirmation{
        text = text,
        callback = callback,
        referenceKey = "KrowiAF_DataManagerImportReplace"
    }
end

local textFrame

local function Imported()
    textFrame:Hide()
    dataManager.Refresh()
end

local function Import(input)
    local imported, reason, name = dataManager.ImportCharacter(input)
    if imported then
        Imported()
    elseif reason == "exists" then
        Confirm(addon.L["Import replace character"]:K_ReplaceVars({ character = tostring(name):SetColorYellow() }), function()
            if dataManager.ImportCharacter(input, true) then
                Imported()
            end
        end)
    elseif reason == "ownCharacter" then
        ShowNotice(addon.L["Import own character"]:KAF_InjectAddonName())
    else
        ShowNotice(addon.L["Import not an export"]:KAF_InjectAddonName())
    end
end

-- The text window with an empty box and the Import button
function dataManager.OpenImport()
    textFrame = addon.Gui.TextFrame:Get(addon.L["Import"], addon.L["Import"], Import)
    textFrame.Input:SetText("")
    textFrame:Show()
end

-- The text window with a character's export, to copy
function dataManager.OpenExport(guid)
    local character = savedData.Get("CharacterList")[guid]
    if not character then return end
    local frame = addon.Gui.TextFrame:Get(addon.L["Export"] .. " " .. tostring(character.Name) .. " - " .. tostring(character.Realm))
    frame.Input:SetText(dataManager.EncodeCharacter(dataManager.GatherCharacter(guid)))
    frame:Show()
end