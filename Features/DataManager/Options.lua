local _, addon = ...
local dataManager = addon.DataManager
local characters = dataManager.Characters
local L = addon.L

-- The Data Manager's section of the options window (docs/work/2026-12-05-data-manager, decision 1A, the approved mockups):
-- a table of the characters (Krowi_Options' Table element), its column help in the help pane, a row to import a
-- character, and in debug mode on Retail a link per entry of the core's Data Manager tabs slot (Slots.lua), which opens
-- that log read-only.

-- [[ The options' interface ]] --
-- Krowi_Options' option interface (its RowMixins.lua header) for the table's cells and the import row; nothing here is a
-- setting, so nothing is ever changed from a default and the section's Defaults leaves it alone
local function No() return false end
local function Nothing() end

local function Option(fields)
    local option = { IsHidden = No, IsDisabled = No, IsChanged = No, GetNeedsReload = No, Reset = Nothing }
    for key, value in next, fields do option[key] = value end
    return option
end

-- What the help pane shows for a column: its title and what it does
local function Help(label, description)
    return { GetLabel = function() return label end, GetDescription = function() return description end }
end

-- [[ The columns ]] --
-- Key: the character field the column sorts by (Characters.lua); the buttons' columns sort nothing. The widths add up to
-- 600, inside the page also while the navigation's scroll bar shows (603 from the row's name edge).
local columns = {
    { Key = "Name", Title = L["Character"], Width = 200, Help = Help(L["Character"], L["Data Manager Character Desc"]) },
    { Key = "Points", Title = L["Points"], Width = 64, Align = "RIGHT", Help = Help(L["Points"], L["Data Manager Points Desc"]) },
    { Key = "ExcludeFromHeaderTooltip", Title = L["Points tooltip"], Width = 62, Align = "CENTER",
        Help = Help(L["Points tooltip"], L["Data Manager Points Tooltip Desc"]) },
    { Key = "ExcludeFromEarnedByAchievementTooltip", Title = L["Earned By"], Width = 62, Align = "CENTER",
        Help = Help(L["Earned By"], L["Data Manager Earned By Desc"]) },
    { Key = "ExcludeFromMostProgressAchievementTooltip", Title = L["Most progress"], Width = 62, Align = "CENTER",
        Help = Help(L["Most progress"], L["Data Manager Most Progress Desc"]) },
    { Key = "IgnoreCharacter", Title = L["Ignore"], Width = 62, Align = "CENTER", Help = Help(L["Ignore"], L["Data Manager Ignore Desc"]) },
    { Title = L["Export"], Width = 44, Align = "CENTER", Help = Help(L["Export"], L["Data Manager Export Desc"]) },
    { Title = L["Delete"], Width = 44, Align = "CENTER", Help = Help(L["Delete"], L["Data Manager Delete Desc"]) },
}

-- The columns as the table draws them now: the sorted one marked
local function Columns()
    local key, descending = characters.Sort()
    local drawn = {}
    for i, column in ipairs(columns) do
        drawn[i] = {
            Title = column.Title, Width = column.Width, Align = column.Align, Help = column.Help,
            Sorted = column.Key == key and (descending and "DESC" or "ASC") or nil,
        }
    end
    return drawn
end

-- [[ A character's cells ]] --
-- Its options, made once per character: the section's elements are read on every change and, while searching, on every
-- key, so they build nothing new
local cellOptions = {}

local function SavedCharacter(guid)
    return addon.SavedVariables.SavedData.Get("CharacterList")[guid]
end

local function FlagOption(guid, flag, label, description)
    local key = characters.Flags[flag]
    return Option({
        Id = "dataManager." .. guid .. "." .. flag, Type = "toggle",
        GetLabel = function() return label end, GetDescription = function() return description end,
        Get = function()
            local character = SavedCharacter(guid)
            return character ~= nil and not character[key]
        end,
        Set = function(_, value) characters.SetShown(guid, flag, value) end,
    })
end

local function CellOptions(guid)
    local options = cellOptions[guid]
    if options then return options end
    options = {
        HeaderTooltip = FlagOption(guid, "HeaderTooltip", L["Points tooltip"], L["Data Manager Points Tooltip Desc"]),
        EarnedBy = FlagOption(guid, "EarnedBy", L["Earned By"], L["Data Manager Earned By Desc"]),
        MostProgress = FlagOption(guid, "MostProgress", L["Most progress"], L["Data Manager Most Progress Desc"]),
        Ignore = Option({
            Id = "dataManager." .. guid .. ".Ignore", Type = "toggle",
            GetLabel = function() return L["Ignore"] end, GetDescription = function() return L["Data Manager Ignore Desc"] end,
            Get = function()
                local character = SavedCharacter(guid)
                return character ~= nil and character.Ignore == true
            end,
            Set = function(_, value) characters.SetIgnored(guid, value, dataManager.Refresh) end,
        }),
        Export = Option({
            Id = "dataManager." .. guid .. ".Export", Type = "execute",
            GetLabel = function() return L["Export"] end, GetDescription = function() return L["Data Manager Export Desc"] end,
            GetButtonText = function() return L["Export"] end,
            Set = function() dataManager.OpenExport(guid) end,
        }),
        Delete = Option({
            Id = "dataManager." .. guid .. ".Delete", Type = "execute",
            GetLabel = function() return L["Delete"] end, GetDescription = function() return L["Data Manager Delete Desc"] end,
            GetButtonText = function() return L["Delete"] end,
            Confirm = function()
                local character = SavedCharacter(guid)
                return L["Are you sure you want to delete character?"]:K_ReplaceVars({
                    character = tostring(character and character.Name):SetColorYellow(),
                    ignore = L["Ignore"]:SetColorYellow(),
                })
            end,
            Set = function() characters.Delete(guid) end,
        }),
    }
    cellOptions[guid] = options
    return options
end

local factionAtlas = {
    [KrowiAF.Enum.Faction.Alliance] = "worldquest-icon-alliance",
    [KrowiAF.Enum.Faction.Horde] = "worldquest-icon-horde",
}

-- A saved entry can lack its class, faction, points or name (an import of an older export): each shows as unknown
local function CharacterCell(character)
    local color = character.Class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[character.Class]
    return {
        Text = character.Name or UNKNOWN, Sub = character.Realm, Color = color and { color.r, color.g, color.b } or nil,
        -- the logged-in character's row, in a small gold frame (Krowi at the look gate, 2026-12-05)
        Tag = character.Guid == UnitGUID("player") and L["Data Manager You"] or nil,
        Atlas = factionAtlas[character.Faction] or "worldquest-questmarker-questionmark", IconSize = 16,
    }
end

local function Row(character)
    local guid = character.Guid
    local options = CellOptions(guid)
    local points = tonumber(character.Points)
    return {
        Key = guid, Name = character.Name,
        Cells = {
            CharacterCell(character),
            { Text = points and points >= 0 and BreakUpLargeNumbers(points) or "-" },
            { Option = options.HeaderTooltip },
            { Option = options.EarnedBy },
            { Option = options.MostProgress },
            { Option = options.Ignore },
            { Option = options.Export, Atlas = "poi-door-arrow-down", IconSize = 18 },
            characters.CanDelete(guid) and { Option = options.Delete, Atlas = "communities-icon-redx", IconSize = 16 } or nil,
        },
    }
end

-- [[ The section ]] --
local importOption = Option({
    Id = "dataManager.import", Type = "execute",
    GetLabel = function() return L["Import a character"] end, GetDescription = function() return L["Data Manager Import Desc"] end,
    GetButtonText = function() return L["Import"] end,
    Set = function() dataManager.OpenImport() end,
})

local function CharacterElements()
    local rows = {}
    for _, character in ipairs(characters.Sorted()) do
        rows[#rows + 1] = Row(character)
    end
    return {
        { Kind = "Note", Text = L["Data Manager Note"] },
        { Kind = "Option", Option = importOption },
        { Kind = "Table", Columns = Columns(), Rows = rows, OnSort = function(column)
            local key = columns[column] and columns[column].Key
            if key then characters.Sorted(key) end
        end },
    }
end

-- The logs the features put in the core's slot, each opened read-only in the text window; a debug view, on Retail as
-- the tabs were
local function LogElements()
    if not (addon.Util.IsMainline and addon.Diagnostics.DebugEnabled()) then return {} end
    local elements = {}
    for _, entry in ipairs(addon.Slots.DataManagerTabs.Entries) do
        elements[#elements + 1] = { Kind = "Link", Text = entry.Name, Detail = L["Data Manager Log Detail"], OnClick = function()
            addon.Gui.TextFrame:ShowReadOnly(entry.Name, entry.GetText())
        end }
    end
    return elements
end

addon.Features.AddOptions("DataManager", {
    Sections = function()
        return {
            { Id = dataManager.SectionId, Name = L["Data Manager"], Card = L["Card Data Manager"], CardIcon = "Interface\\Icons\\INV_Misc_Book_11",
                NavGroup = "window", Order = 130, Groups = {
                    { Kind = "Elements", Header = L["Characters"], Elements = CharacterElements },
                    { Kind = "Elements", Header = L["Debug"], Elements = LogElements },
                } },
        }
    end,
})