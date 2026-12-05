local _, addon = ...
local dataManager = addon.DataManager

-- A character's export and import from the Data Manager's section, through the core's text window. The import's
-- answers are popups (docs/work/2026-12-04-data-manager-import): a notice has one button, Okay (Krowi, 2026-12-04):
-- Blizzard's own notification dialog on both clients, which sets the text as is. The replace question is Blizzard's
-- generic confirmation on Retail and a dialog of the addon's own on Classic.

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
    local transfer = addon.Gui.DataManager
    local imported, reason, name = transfer.ImportCharacter(input)
    if imported then
        Imported()
    elseif reason == "exists" then
        Confirm(addon.L["Import replace character"]:K_ReplaceVars({ character = tostring(name):SetColorYellow() }), function()
            if transfer.ImportCharacter(input, true) then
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
    local character = KrowiAF_SavedData.CharacterList[guid]
    if not character then return end
    local transfer = addon.Gui.DataManager
    local frame = addon.Gui.TextFrame:Get(addon.L["Export"] .. " " .. tostring(character.Name) .. " - " .. tostring(character.Realm))
    frame.Input:SetText(transfer.EncodeCharacter(transfer.GatherCharacter(guid)))
    frame:Show()
end