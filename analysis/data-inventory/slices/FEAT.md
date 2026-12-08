# Slice FEAT

## Entries

### FEAT-001 characters.Flags
- **Category:** STATIC
- **Location:** `Features/DataManager/Characters.lua:13-17`
- **Clients:** Retail, Classic (Features/Files.xml loads on every client: `Krowi_AchievementFilter.toc:58`, `Features/Files.xml:7`)
- **Shape:** map from a tooltip box name to the field of a `KrowiAF_SavedData.CharacterList[guid]` entry that, when true, leaves the character out of that tooltip.
  ```
  {
    HeaderTooltip = "ExcludeFromHeaderTooltip",
    EarnedBy      = "ExcludeFromEarnedByAchievementTooltip",
    MostProgress  = "ExcludeFromMostProgressAchievementTooltip",
  }
  ```
- **Default:** as above, `Features/DataManager/Characters.lua:13-17`
- **Lifetime:** static
- **Writers:** not found (never changed)
- **Readers:** `characters.SetShown`, which passes one field name to `savedData.SetCharacterShown` (`Features/DataManager/Characters.lua:91`), `characters.SetIgnored`, which passes the whole table to `savedData.SetCharacterIgnored` (`Features/DataManager/Characters.lua:99`, `SavedVariables/SavedData.lua:172-174`), `FlagOption` (`Features/DataManager/Options.lua:68`)
- **Flags:** none
- **Notes:** the field names are stored in the saved variable; the box names are only code keys.

### FEAT-002 sortTypes
- **Category:** STATIC
- **Location:** `Features/DataManager/Characters.lua:21-24`
- **Clients:** Retail, Classic
- **Shape:** the Data Manager table columns that sort, and how each compares.
  ```
  { Name = "string", Points = "number", ExcludeFromHeaderTooltip = "bool",
    ExcludeFromEarnedByAchievementTooltip = "bool", ExcludeFromMostProgressAchievementTooltip = "bool",
    IgnoreCharacter = "bool" }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** compare table build (`Features/DataManager/Characters.lua:26-28`), `characters.Sorted` (`Features/DataManager/Characters.lua:43`)
- **Flags:** none
- **Notes:** the Export and Delete columns have no key and sort nothing (`Features/DataManager/Options.lua:41-42`, `Features/DataManager/Characters.lua:39-41`).

### FEAT-003 compare
- **Category:** RUNTIME
- **Location:** `Features/DataManager/Characters.lua:25-29`
- **Clients:** Retail, Classic
- **Shape:** `addon.Objects.CompareFunc` objects, one per sortable key plus `Realm`; each carries `Reverse` and `Fallback` fields that `Sorted` rewrites on every call.
  ```
  { [sortKey: string] = CompareFunc { Reverse: boolean?, Fallback: CompareFunc? }, Realm = CompareFunc }
  ```
- **Default:** made once at file load, `Features/DataManager/Characters.lua:26-29`
- **Lifetime:** session; fields rebuilt on every `characters.Sorted` (`Features/DataManager/Characters.lua:68-79`)
- **Writers:** `characters.Sorted` (`Features/DataManager/Characters.lua:69,72,74,76-77,79`)
- **Readers:** `characters.Sorted` (`Features/DataManager/Characters.lua:81-83`)
- **Flags:** none
- **Notes:** the secondary order is Name then Realm, or Realm alone when the primary key is Name (`Features/DataManager/Characters.lua:73-79`).

### FEAT-004 sort
- **Category:** RUNTIME
- **Location:** `Features/DataManager/Characters.lua:32`
- **Clients:** Retail, Classic
- **Shape:** `{ Key: string, Descending: boolean }`, the Data Manager table's current sort column and direction.
- **Default:** `{ Key = "Points", Descending = true }` (`Features/DataManager/Characters.lua:32`)
- **Lifetime:** session (not saved; every session opens sorted by points, high to low)
- **Writers:** `characters.Sorted(key)` (`Features/DataManager/Characters.lua:43-49`): a click on the sorted column flips `Descending`; a click on another sortable column sorts by it, descending only for Points
- **Readers:** `characters.Sort` (`Features/DataManager/Characters.lua:35-37`), `Columns` (`Features/DataManager/Options.lua:47`), `characters.Sorted` (`Features/DataManager/Characters.lua:71-73`)
- **Flags:** none
- **Notes:** the column click arrives through the table's `OnSort` (`Features/DataManager/Options.lua:171-174`).

### FEAT-005 CharacterList[guid].ExcludeFromHeaderTooltip (Data Manager "Points tooltip" box)
- **Category:** SETTING
- **Location:** `Features/DataManager/Characters.lua:89-92`, row `Features/DataManager/Options.lua:84`; the write itself in the saved data's owner, `SavedVariables/SavedData.lua:152-163`
- **Clients:** Retail, Classic
- **Shape:** `true` or nil inside `KrowiAF_SavedData.CharacterList[guid]`, read through `addon.SavedVariables.SavedData.Get("CharacterList")`; the box shows ticked when the field is not true. True leaves the character out of the points tooltip on the window header.
- **Default:** nil (ticked, shown); the field is never set by `savedData.Upsert` (`SavedVariables/SavedData.lua:91-107`)
- **Lifetime:** saved (`KrowiAF_SavedData.CharacterList`, account scope, keyed per character GUID; the same record holds the character's registry `Id`)
- **Writers:** `characters.SetShown` through `savedData.SetCharacterShown` (`Features/DataManager/Characters.lua:91`, `SavedVariables/SavedData.lua:157-162`), `characters.SetIgnored` through `savedData.SetCharacterIgnored` (`Features/DataManager/Characters.lua:99`, `SavedVariables/SavedData.lua:171-174`), `dataManager.ImportCharacter` through `savedData.PutImportedCharacter` (whole entry, `Features/DataManager/Transfer.lua:125`, `SavedVariables/SavedData.lua:257`)
- **Readers:** `FlagOption` Get (`Features/DataManager/Options.lua:72-75`), `characters.Sorted` (`Features/DataManager/Characters.lua:59`), header tooltip (`Gui/WindowFrames/AchievementFrameHeader.lua:44,82`), export (copied with the rest of the entry, `Features/DataManager/Transfer.lua:40-49`)
- **Flags:** none
- **Notes:** ticking it also clears `Ignore` (`SavedVariables/SavedData.lua:157-159`) but does not rebuild the cache as unticking Ignore does (`Features/DataManager/Characters.lua:104-107`). A GUID without a record changes nothing (`SavedVariables/SavedData.lua:153-156`).

### FEAT-006 CharacterList[guid].ExcludeFromEarnedByAchievementTooltip (Data Manager "Earned By" box)
- **Category:** SETTING
- **Location:** `Features/DataManager/Characters.lua:89-92`, row `Features/DataManager/Options.lua:85`; the write in `SavedVariables/SavedData.lua:152-163`
- **Clients:** Retail, Classic
- **Shape:** `true` or nil in `KrowiAF_SavedData.CharacterList[guid]`; true leaves the character out of the achievement tooltip's Earned By list.
- **Default:** nil (shown)
- **Lifetime:** saved (`KrowiAF_SavedData.CharacterList`, account scope, per character GUID)
- **Writers:** `characters.SetShown` through `savedData.SetCharacterShown` (`Features/DataManager/Characters.lua:91`, `SavedVariables/SavedData.lua:157-162`), `characters.SetIgnored` through `savedData.SetCharacterIgnored` (`Features/DataManager/Characters.lua:99`, `SavedVariables/SavedData.lua:171-174`), `dataManager.ImportCharacter` through `savedData.PutImportedCharacter` (`Features/DataManager/Transfer.lua:125`)
- **Readers:** `FlagOption` (`Features/DataManager/Options.lua:72-75`), `characters.Sorted` (`Features/DataManager/Characters.lua:60`), `Gui/AchievementTooltip/BlizzardDefault.lua:21`, export (`Features/DataManager/Transfer.lua:40-49`)
- **Flags:** none
- **Notes:** ticking it clears `Ignore` (`SavedVariables/SavedData.lua:157-159`).

### FEAT-007 CharacterList[guid].ExcludeFromMostProgressAchievementTooltip (Data Manager "Most progress" box)
- **Category:** SETTING
- **Location:** `Features/DataManager/Characters.lua:89-92`, row `Features/DataManager/Options.lua:86`; the write in `SavedVariables/SavedData.lua:152-163`
- **Clients:** Retail, Classic
- **Shape:** `true` or nil in `KrowiAF_SavedData.CharacterList[guid]`; true leaves the character out of the Most Progress tooltip.
- **Default:** nil (shown)
- **Lifetime:** saved (`KrowiAF_SavedData.CharacterList`, account scope, per character GUID)
- **Writers:** `characters.SetShown` through `savedData.SetCharacterShown` (`Features/DataManager/Characters.lua:91`, `SavedVariables/SavedData.lua:157-162`), `characters.SetIgnored` through `savedData.SetCharacterIgnored` (`Features/DataManager/Characters.lua:99`, `SavedVariables/SavedData.lua:171-174`), `dataManager.ImportCharacter` through `savedData.PutImportedCharacter` (`Features/DataManager/Transfer.lua:125`)
- **Readers:** `FlagOption` (`Features/DataManager/Options.lua:72-75`), `characters.Sorted` (`Features/DataManager/Characters.lua:61`), `Gui/AchievementTooltip/MostProgress.lua:23`, export (`Features/DataManager/Transfer.lua:40-49`)
- **Flags:** none
- **Notes:** ticking it clears `Ignore` (`SavedVariables/SavedData.lua:157-159`).

### FEAT-008 CharacterList[guid].Ignore (Data Manager "Ignore" box)
- **Category:** SETTING
- **Location:** `Features/DataManager/Characters.lua:94-108`, row `Features/DataManager/Options.lua:87-95`; the write in `SavedVariables/SavedData.lua:165-175`
- **Clients:** Retail, Classic
- **Shape:** `true` or nil in `KrowiAF_SavedData.CharacterList[guid]`.
- **Default:** nil (not ignored)
- **Lifetime:** saved (`KrowiAF_SavedData.CharacterList`, account scope, per character GUID)
- **Writers:** `characters.SetIgnored` through `savedData.SetCharacterIgnored` (`Features/DataManager/Characters.lua:99`, `SavedVariables/SavedData.lua:171`), `characters.SetShown` clears it (`SavedVariables/SavedData.lua:159`), `dataManager.ImportCharacter` through `savedData.PutImportedCharacter` (`Features/DataManager/Transfer.lua:125`)
- **Readers:** Ignore Get (`Features/DataManager/Options.lua:90-93`), `characters.Sorted` as `IgnoreCharacter` (`Features/DataManager/Characters.lua:62`), `IsIgnored` in `SetNotEarnedBy` / `SetCriteriaProgress` (`SavedVariables/Achievements.lua:40-42,90,117`), `Data/AchievementCache.lua:91`
- **Flags:** none
- **Notes:** ticked: sets all three Exclude fields true (`SavedVariables/SavedData.lua:171-174`) and deletes the character's not-earned slots from `KrowiAF_Achievements.NotCompleted`, found by its registry id (`Features/DataManager/Characters.lua:100-101`, `SavedVariables/Achievements.lua:186-192,201-206`; nothing is deleted for a GUID without an id); earned dates and points stay. Unticked: clears Ignore and all three Exclude fields; only for the logged-in character it resets and rebuilds the achievement cache, then redraws the section (`Features/DataManager/Characters.lua:104-107`, `Features/DataManager/Options.lua:94`). Another character's progress comes back only at its next login (comment `Features/DataManager/Characters.lua:94-96`). A GUID without a record changes nothing (`Features/DataManager/Characters.lua:98`).

### FEAT-009 characters.Sorted row list
- **Category:** RUNTIME
- **Location:** `Features/DataManager/Characters.lua:42-85`
- **Clients:** Retail, Classic
- **Shape:** a fresh array built on every call from `KrowiAF_SavedData.CharacterList` (through `savedData.Get`, `Features/DataManager/Characters.lua:52`); the record's registry `Id` is not copied.
  ```
  [ { Name, Realm, Class, Faction, Points, ExcludeFromHeaderTooltip, ExcludeFromEarnedByAchievementTooltip,
      ExcludeFromMostProgressAchievementTooltip, IgnoreCharacter (= entry.Ignore), Guid } ]
  ```
- **Default:** empty when `CharacterList` is nil (`Features/DataManager/Characters.lua:52`)
- **Lifetime:** rebuilt on every `characters.Sorted` (`Features/DataManager/Characters.lua:51-84`)
- **Writers:** `characters.Sorted` (`Features/DataManager/Characters.lua:53-64`)
- **Readers:** `CharacterElements` (`Features/DataManager/Options.lua:165`)
- **Flags:** DUPLICATE (a copy of `KrowiAF_SavedData.CharacterList` fields, written at `SavedVariables/SavedData.lua:91-107`, and the header builds a similar copy at `Gui/WindowFrames/AchievementFrameHeader.lua:37-46`)
- **Notes:** none

### FEAT-010 dataManager.SectionId
- **Category:** STATIC
- **Location:** `Features/DataManager/DataManager.lua:10`
- **Clients:** Retail, Classic
- **Shape:** string `"datamanager"`, the options-window section id of the Data Manager and its help page id.
- **Default:** `"datamanager"`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `AfterAchievementUI` (`Features/DataManager/DataManager.lua:18`), help page (`Features/DataManager/Help.lua:9`), section (`Features/DataManager/Options.lua:194`), `dataManager.Refresh` (`Features/DataManager/Transfer.lua:151`)
- **Flags:** none
- **Notes:** none

### FEAT-011 KrowiAF_AchievementFrameHeaderButton OnClick
- **Category:** EXTERNAL
- **Location:** `Features/DataManager/DataManager.lua:14-21`
- **Clients:** Retail, Classic
- **Shape:** `SetScript("OnClick")` on the addon's own header button (made at `Gui/WindowFrames/AchievementFrameHeader.lua:130`): a click on the achievement points in the window header opens the options window at the Data Manager section.
- **Default:** set once at the feature's `AfterAchievementUI` step (`Features/DataManager/DataManager.lua:26`)
- **Lifetime:** session
- **Writers:** `AfterAchievementUI` (`Features/DataManager/DataManager.lua:17-19`)
- **Readers:** the game on click
- **Flags:** none
- **Notes:** the button is repositioned by ElvUI (`Plugins/ElvUI.lua:426-427`) and GW2_UI (`Plugins/GW2_UI/GW2_UI.lua:912-914`).

### FEAT-012 Feature registration "DataManager"
- **Category:** RUNTIME
- **Location:** `Features/DataManager/DataManager.lua:23-27`
- **Clients:** Retail, Classic
- **Shape:** registry record `{ Name = "DataManager", Title = L["Data Manager"], AfterAchievementUI }`, no `Switch`, so it always starts and has no on/off setting (`Features.lua:74-76,88-90`).
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `features.Register` (`Features.lua:78-92`)
- **Readers:** the feature registry: `features.StartAll` and `features.AchievementUILoaded` (`Features.lua:352,417`)
- **Flags:** none
- **Notes:** none

### FEAT-013 Data Manager help page
- **Category:** UI
- **Location:** `Features/DataManager/Help.lua:8-23`
- **Clients:** Retail, Classic
- **Shape:** help page id `"datamanager"`, title, an intro text and one term per column (Character, Points, Points tooltip, Earned By, Most progress, Ignore, Export, Delete, Import a character). No Show me scene.
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddHelp` (`Features/DataManager/Help.lua:8`)
- **Readers:** options window help pane (`Features.lua:278`)
- **Flags:** none
- **Notes:** none

### FEAT-014 columns (Data Manager table)
- **Category:** STATIC
- **Location:** `Features/DataManager/Options.lua:31-43`
- **Clients:** Retail, Classic
- **Shape:** eight columns in order.
  ```
  [ { Key = "Name", Title = L["Character"], Width = 200 },
    { Key = "Points", Width = 64, Align = "RIGHT" },
    { Key = "ExcludeFromHeaderTooltip", Title = L["Points tooltip"], Width = 62, Align = "CENTER" },
    { Key = "ExcludeFromEarnedByAchievementTooltip", Title = L["Earned By"], Width = 62, Align = "CENTER" },
    { Key = "ExcludeFromMostProgressAchievementTooltip", Title = L["Most progress"], Width = 62, Align = "CENTER" },
    { Key = "IgnoreCharacter", Title = L["Ignore"], Width = 62, Align = "CENTER" },
    { Title = L["Export"], Width = 44, Align = "CENTER" },
    { Title = L["Delete"], Width = 44, Align = "CENTER" } ]   -- each also Help = {GetLabel, GetDescription}
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Columns` (`Features/DataManager/Options.lua:46-56`), `OnSort` (`Features/DataManager/Options.lua:172`)
- **Flags:** none
- **Notes:** `Columns()` marks the sorted column `"ASC"`/`"DESC"` from FEAT-004 (`Features/DataManager/Options.lua:52`).

### FEAT-015 cellOptions
- **Category:** RUNTIME
- **Location:** `Features/DataManager/Options.lua:61`, `Features/DataManager/Options.lua:80-118`
- **Clients:** Retail, Classic
- **Shape:** cache of the option objects of each character's row cells.
  ```
  { [guid: string] = { HeaderTooltip, EarnedBy, MostProgress, Ignore, Export, Delete } }  -- Krowi_Options option objects
  ```
- **Default:** `{}` (`Features/DataManager/Options.lua:61`)
- **Lifetime:** session; an entry is made the first time a character's row is drawn and never removed
- **Writers:** `CellOptions` (`Features/DataManager/Options.lua:116`)
- **Readers:** `CellOptions` (`Features/DataManager/Options.lua:81-82`), `Row` (`Features/DataManager/Options.lua:138`)
- **Flags:** none
- **Notes:** entries for deleted characters stay until reload. Export opens FEAT-020's text. The Delete option (the Data Manager's only wipe) asks for confirmation naming the character and Ignore (`Features/DataManager/Options.lua:106-112`), is not offered for the logged-in character (`Features/DataManager/Characters.lua:112-114`), and, through `savedData.Delete`, removes the `CharacterList` entry and the registry's lookups for its id, then everything keyed by that id: its `EarnedBy` dates, its `NotCompleted` slots and its character-specific Watch List marks `Watched[achievementId][characterId]`, dropping a `Watched` entry left empty (`Features/DataManager/Characters.lua:118-122`, `SavedVariables/SavedData.lua:130-143`, `SavedVariables/Achievements.lua:177-192,209-221`). A record without an id loses only the entry (`SavedVariables/SavedData.lua:137-142`). It keeps each achievement's `Completed[id]` record and its account-level `FirstCompletedOn` (which may come from that character), and `NextCharacterId` is not lowered, so the id is never given again (comment `SavedVariables/SavedData.lua:128-129`). The Summary's latest list is in memory only, keyed by GUID, and is not cleared (`SavedVariables/Achievements.lua:225,262-272`). The character comes back at its next login with a new id (`Features/DataManager/Characters.lua:116-117`).

### FEAT-016 factionAtlas
- **Category:** STATIC
- **Location:** `Features/DataManager/Options.lua:120-123`
- **Clients:** Retail, Classic
- **Shape:** `{ [KrowiAF.Enum.Faction.Alliance] = "worldquest-icon-alliance", [KrowiAF.Enum.Faction.Horde] = "worldquest-icon-horde" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `CharacterCell` (`Features/DataManager/Options.lua:132`)
- **Flags:** none
- **Notes:** an unknown faction shows `"worldquest-questmarker-questionmark"` (`Features/DataManager/Options.lua:132`).

### FEAT-017 Data Manager character rows
- **Category:** UI
- **Location:** `Features/DataManager/Options.lua:126-153`
- **Clients:** Retail, Classic
- **Shape:** per character: a name cell (name or `UNKNOWN`, realm below, class colour from `RAID_CLASS_COLORS`, faction atlas, a "You" tag for the logged-in character), a points cell (`BreakUpLargeNumbers(points)` when `Points >= 0`, else `"-"`), four toggle cells, an Export button (atlas `poi-door-arrow-down`) and a Delete button (atlas `communities-icon-redx`) that is left out for the logged-in character.
- **Default:** rebuilt from FEAT-009
- **Lifetime:** rebuilt each time the section reads its elements (`Features/DataManager/Options.lua:163-176`)
- **Writers:** `Row`, `CharacterCell` (`Features/DataManager/Options.lua:126-153`)
- **Readers:** Krowi_Options table element (`Features/DataManager/Options.lua:171`)
- **Flags:** none
- **Notes:** `Points` defaults to -1 at `SavedVariables/SavedData.lua:105`, which shows as "-".

### FEAT-018 importOption
- **Category:** UI
- **Location:** `Features/DataManager/Options.lua:156-161`
- **Clients:** Retail, Classic
- **Shape:** an execute option `dataManager.import`, button text `L["Import"]`, that opens the import text window (`Features/DataManager/Transfer.lua:206-210`).
- **Default:** made at file load
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `CharacterElements` (`Features/DataManager/Options.lua:170`)
- **Flags:** none
- **Notes:** none

### FEAT-019 Data Manager options section
- **Category:** UI
- **Location:** `Features/DataManager/Options.lua:163-201`
- **Clients:** Retail, Classic; the Debug group's log links on Retail only and in debug mode (`Features/DataManager/Options.lua:181`)
- **Shape:** section `{ Id = "datamanager", NavGroup = "window", Order = 130, CardIcon = "Interface\\Icons\\INV_Misc_Book_11" }` with two groups: Characters (a note, the import row, the table) and Debug (one link per entry of `addon.Slots.DataManagerTabs.Entries`, each opening its text read-only in the text window).
- **Default:** as declared
- **Lifetime:** static declaration; elements rebuilt on each draw
- **Writers:** `addon.Features.AddOptions` (`Features/DataManager/Options.lua:191`)
- **Readers:** options window
- **Flags:** none
- **Notes:** nothing in the section is a setting, so the section's Defaults leaves it alone (`Features/DataManager/Options.lua:12-21`). Event reminders adds the only debug log (`Features/EventReminders/EventReminders.lua:64`).

### FEAT-020 Character export text
- **Category:** EXTERNAL
- **Location:** `Features/DataManager/Transfer.lua:17-66` (export), `Features/DataManager/Transfer.lua:70-145` (import)
- **Clients:** Retail, Classic
- **Shape:** the text a player copies out of and pastes into the text window: `LibDeflate:EncodeForPrint(LibDeflate:CompressDeflate(LibSerialize:Serialize(data)))` (`Features/DataManager/Transfer.lua:60-66`), where data is
  ```
  {
    Guid = string,                         -- "Player-<server id>-<hex id>"
    Character = <a shallow copy of the CharacterList entry without its registry Id: Name, Realm, Class, Faction, Points,
                 Exclude* flags, Ignore>,  -- nil when the GUID has no entry
    Completed = [ { Id = achievementId, Date = epoch } ],      -- from KrowiAF_Achievements.Completed[id].EarnedBy[characterId]
    NotCompleted = [ { Id = achievementId, Progress = { [criteriaIndex] = value } } ]
                 -- from KrowiAF_Achievements.NotCompleted[id][characterId]; a slot `true` (no progress) goes out as {},
                 -- a slot false or nil is left out
  }
  ```
- **Default:** none
- **Lifetime:** made on each Export click (`Features/DataManager/Transfer.lua:213-219`)
- **Writers:** `dataManager.GatherCharacter`, `dataManager.EncodeCharacter` (`Features/DataManager/Transfer.lua:17-66`)
- **Readers:** `DecodeCharacter` and `IsCharacterExport` (`Features/DataManager/Transfer.lua:70-106`), `dataManager.ImportCharacter` (`Features/DataManager/Transfer.lua:112-145`), `Tests/DataManager.lua:51,99,107`
- **Flags:** none
- **Notes:** the exchange format is keyed by GUID and carries no registry id, which means nothing in another saved file, so it is the same as before ids (comment `Features/DataManager/Transfer.lua:13-16`). Export looks the character's records up by its registry id (`Features/DataManager/Transfer.lua:18,21,31`); a GUID without an id gives empty lists, as no record is keyed by nil (not found in normal play: every record gets an id at `SavedVariables/SavedData.lua:78-87`). Account-wide achievements have no `EarnedBy` and are never exported (`SavedVariables/Achievements.lua:67-69`). Import refuses text that does not decode to that shape ("notExport", nothing written; an export with `Character` nil is refused here, `Features/DataManager/Transfer.lua:71`), the logged-in character ("ownCharacter") and an existing GUID unless replace is confirmed ("exists"). Import puts the decoded entry table into `CharacterList` through `savedData.PutImportedCharacter`, keeping the id the GUID's existing record had or taking the next one (FEAT-M07), and fills a missing name or realm (FEAT-M01) (`Features/DataManager/Transfer.lua:125`, `SavedVariables/SavedData.lua:252-265`); then per earned achievement `SetEarnedBy(guid, id, accountWide, true, year-2000, month, day)` (time of day dropped, the store sets 12:00, `SavedVariables/Achievements.lua:44-53`) and per not-earned one `SetNotEarnedBy(..., nil, true)`, which starts the slot over as `true`, and `SetCriteriaProgress` per criterion, which turns it into a table (`Features/DataManager/Transfer.lua:132-143`, `SavedVariables/Achievements.lua:101-103,122-127`). Account-wide is read from the importing client's game data (`Features/DataManager/Transfer.lua:128-131`); an id the game does not know has flags 0 (`Globals.lua:111-113`). Each imported earned date also lowers the account-level `Completed[id].FirstCompletedOn` when it is earlier, creating `Completed[id]` if missing (`SavedVariables/Achievements.lua:60-66`). A replace merges: existing earned dates win (`SavedVariables/Achievements.lua:75`), a not-earned achievement in the export loses its old criteria progress (the fresh slot), and nothing absent from the export is removed; the kept id keeps the character's Watch List marks. An imported character marked Ignore gets no progress (`SavedVariables/Achievements.lua:90,117`). Export of the logged-in character is offered; its import is refused.

### FEAT-021 textFrame (import window reference)
- **Category:** RUNTIME
- **Location:** `Features/DataManager/Transfer.lua:181`, `Features/DataManager/Transfer.lua:206-210`
- **Clients:** Retail, Classic
- **Shape:** reference to the core text window (`addon.Gui.TextFrame:Get`) last opened for import.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `dataManager.OpenImport` (`Features/DataManager/Transfer.lua:207`)
- **Readers:** `Imported` (`Features/DataManager/Transfer.lua:184`)
- **Flags:** none
- **Notes:** the same text window shows the export (`Features/DataManager/Transfer.lua:216-218`); its position is kept by the core (`Gui/TextFrame/TextFrameMixin.lua:53-59`, through `addon.SavedVariables.SavedData.SetPosition`).

### FEAT-022 Import popups (StaticPopupDialogs["KrowiAF_DataManagerImportReplace"] and notifications)
- **Category:** EXTERNAL
- **Location:** `Features/DataManager/Transfer.lua:155-179`
- **Clients:** Retail, Classic; the dialog table is written on Classic only (`Features/DataManager/Transfer.lua:161-172`)
- **Shape:** a notice through `StaticPopup_ShowNotification("KrowiAF_", "DataManagerImport", text)` (both clients); the replace question through `StaticPopup_ShowCustomGenericConfirmation{ referenceKey = "KrowiAF_DataManagerImportReplace" }` on Retail, and on Classic a dialog written into Blizzard's global `StaticPopupDialogs["KrowiAF_DataManagerImportReplace"] = { text, button1 = YES, button2 = NO, OnAccept, hideOnEscape = 1, timeout = 0, whileDead = 1 }` then `StaticPopup_Show`.
- **Default:** none
- **Lifetime:** session; the Classic dialog table is rewritten on each replace question
- **Writers:** `Confirm` (`Features/DataManager/Transfer.lua:162-170`)
- **Readers:** Blizzard's StaticPopup code
- **Flags:** none
- **Notes:** `%` in the text is doubled before showing (`Features/DataManager/Transfer.lua:160`).

### FEAT-023 addon.Gui.AchievementPopout.OpenPopouts
- **Category:** RUNTIME
- **Location:** `Features/PopOut/AchievementPopout.lua:2-4`
- **Clients:** Retail, Classic (the Pop Out files load everywhere, `Features/Files.xml:5`; nothing opens while `popOut.enabled` is off)
- **Shape:** `{ [achievementId: number] = popout frame }`, the Pop Outs open now.
- **Default:** `{}` (`Features/PopOut/AchievementPopout.lua:3`)
- **Lifetime:** session
- **Writers:** `achievementPopout:Open` (`Features/PopOut/AchievementPopout.lua:86`), `achievementPopout:OnPopoutHide` (`Features/PopOut/AchievementPopout.lua:183`)
- **Readers:** `FindOpenRoot` (`Features/PopOut/AchievementPopout.lua:55`), `IsOpen`, `IsPopoutButton`, `Open`, `Close`, `RefreshAllChrome`, `Load` (`Features/PopOut/AchievementPopout.lua:63-285`), snap candidates (`Features/PopOut/AchievementPopoutMixin.lua:158`), EllesmereUI part (`Plugins/EllesmereUI/PopOut.lua:27,33`), `Tests/Memory.lua:392`, `Tests/Pictures.lua:637,911-913`
- **Flags:** none
- **Notes:** a Pop Out is removed from the table on any hide (`Features/PopOut/AchievementPopout.lua:183`), but its saved entry only on a close by the player (FEAT-026).

### FEAT-024 KrowiAF_SavedData.PopoutLifecycleLog
- **Removed:** at 19ea0037; the log and its writers are gone from `Features/PopOut/AchievementPopout.lua` (nothing took their place). The key is a retired key of the saved data's owner (`SavedVariables/SavedData.lua:39-48`), deleted from old files by migration 4 (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).

### FEAT-025 logoutLogFrame (PLAYER_LOGOUT listener)
- **Removed:** at 19ea0037; the feature's Start no longer starts a log or any listener (`Features/PopOut/PopOut.lua:11-15`), and nothing took its place.

### FEAT-026 KrowiAF_SavedData.AchievementPopouts
- **Category:** UI
- **Location:** `Features/PopOut/AchievementPopout.lua:9,24-26`
- **Clients:** Retail, Classic
- **Shape:** the open Pop Outs to restore at the next login, with their placement; every access goes through `addon.SavedVariables.SavedData.Table("AchievementPopouts")` (`Features/PopOut/AchievementPopout.lua:24-26`).
  ```
  {
    [achievementId: number] = {
      Point: string?, RelativePoint: string?, X: number?, Y: number?,  -- anchor to UIParent; nil until first moved/resized
      Width: number?,              -- only while popOut.rememberSize is on
      SnappedParentId: number?     -- the Pop Out it is docked under
    }
  }
  ```
- **Default:** `{}` made on first use by `savedData.Table`, which also makes `KrowiAF_SavedData` when it is absent (`Features/PopOut/AchievementPopout.lua:25`, `SavedVariables/Owner.lua:107-122`); an entry `{}` is made when a Pop Out opens with persistence on (`Features/PopOut/AchievementPopout.lua:88-92`)
- **Lifetime:** saved (`KrowiAF_SavedData.AchievementPopouts`, account scope); persisted UI
- **Writers:** `Open` (`Features/PopOut/AchievementPopout.lua:91`), `SaveSnapParent` (`Features/PopOut/AchievementPopout.lua:154`), `SavePosition` (`Features/PopOut/AchievementPopout.lua:196-204`), `OnPopoutHide` deletes the entry on a close by the player (`Features/PopOut/AchievementPopout.lua:190`), `Load` clears a cyclic `SnappedParentId` (`Features/PopOut/AchievementPopout.lua:272`)
- **Readers:** `Open` (`Features/PopOut/AchievementPopout.lua:88,94-99`), `Load` (`Features/PopOut/AchievementPopout.lua:232-285`)
- **Flags:** LEAK (an entry whose achievement id the addon no longer has is skipped and kept forever, `Features/PopOut/AchievementPopout.lua:244-250`, and entries stay saved, unread, while `popOut.persistAcrossSessions` is off, `Features/PopOut/AchievementPopout.lua:228-230`)
- **Notes:** the key is declared to the saved data's owner by this file while it loads, with the file as the only writer, so it stays a known key while Pop Out is switched off (`Features/PopOut/AchievementPopout.lua:8-9`, `SavedVariables/Owner.lua:71-75`). Account-wide, not per character: every character reopens the same Pop Outs. A hide that is not a close by the player (logout, reload) keeps the entry (`Features/PopOut/AchievementPopout.lua:184-187`). At `Load`, `Blizzard_AchievementUI` is loaded first if any entry exists (`Features/PopOut/AchievementPopout.lua:238-240`), the Pop Outs open in `next` order, then the snap chains are rebuilt (`Features/PopOut/AchievementPopout.lua:277-285`). A restored position is passed through `ValidateFramePosition` (`Features/PopOut/AchievementPopout.lua:99`).

### FEAT-027 KrowiAF_SavedData.LastPopoutPosition
- **Category:** UI
- **Location:** `Features/PopOut/AchievementPopout.lua:10,213-219`
- **Clients:** Retail, Classic
- **Shape:** `{ Point, RelativePoint, X, Y, AchievementId }`, where the top of the chain the player last moved stands, and which Pop Out that is.
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_SavedData.LastPopoutPosition`, account scope; declared to the owner by this file while it loads, `Features/PopOut/AchievementPopout.lua:10`)
- **Writers:** `SaveLastPosition`, replacing the whole value through `savedData.Set` (`Features/PopOut/AchievementPopout.lua:218`), called from `SavePosition` for a chain top (`Features/PopOut/AchievementPopout.lua:208-210`), `OnSnapped` (`Features/PopOut/AchievementPopout.lua:162-165`), `OnSnapClosed` (`Features/PopOut/AchievementPopout.lua:175-178`)
- **Readers:** through `savedData.Get`: `Open` (`Features/PopOut/AchievementPopout.lua:103-104,117-120`), `OnSnapped` (`Features/PopOut/AchievementPopout.lua:162`)
- **Flags:** DUPLICATE (a chain top's point is written both here and into its `AchievementPopouts[id]` entry by `SavePosition`, `Features/PopOut/AchievementPopout.lua:193-211`)
- **Notes:** used only while `popOut.rememberLastPosition` is on: the first Pop Out of a session without its own saved position opens there; later ones dock under the end of that chain (or of any open chain) (`Features/PopOut/AchievementPopout.lua:101-124`). With the setting off the value stays saved and stale (`Features/PopOut/AchievementPopout.lua:214-216`).

### FEAT-028 KrowiAF_SavedData.PopoutHideDebug
- **Removed:** at 19ea0037; `OnPopoutHide` no longer records a stack (`Features/PopOut/AchievementPopout.lua:182-191`), and nothing took its place. The key is a retired key of the saved data's owner (`SavedVariables/SavedData.lua:39-48`), deleted from old files by migration 4 (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).

### FEAT-029 KrowiAF_AchievementPopout<achievementId> frames
- **Category:** UI
- **Location:** `Features/PopOut/AchievementPopout.xml:3-50`, `Features/PopOut/AchievementPopout.lua:28-35`
- **Clients:** Retail, Classic
- **Shape:** one global frame per achievement ever opened, from the virtual template `KrowiAF_AchievementPopout_Template` (parent UIParent, movable, resizable, toplevel, mouse), 434 x 142 in the template; children `CloseButton` (`UIPanelCloseButtonNoScripts`, top right), `ResizeButton` (16 x 16 chat size grabber art, bottom right) and `Button`, a full-size clone of the achievement row (`KrowiAF_AchievementButton_Normal_Template`) with its `Objectives`.
- **Default:** width from `popOut.defaultWidth` or the saved width; height set from the row's content (`Features/PopOut/AchievementPopoutMixin.lua:254-259`); min size 360 x 100 (`Features/PopOut/AchievementPopoutMixin.lua:195-199`); position per FEAT-026/027 or screen centre (`Features/PopOut/AchievementPopout.lua:121`)
- **Lifetime:** session; a frame is reused by name and never destroyed (`Features/PopOut/AchievementPopout.lua:30`)
- **Writers:** `CreatePopout`, `Open`, drag/resize handlers (`Features/PopOut/AchievementPopoutMixin.lua:22-35,179-214`), `OnSizeChanged` (`Features/PopOut/AchievementPopoutMixin.lua:216-227`)
- **Readers:** the game
- **Flags:** none
- **Notes:** the content fills one frame after `Show`, through `C_Timer.After(0)` (`Features/PopOut/AchievementPopout.lua:129-133`). The close and resize buttons are raised one level above the row clone (`Features/PopOut/AchievementPopoutMixin.lua:151-152`). Dragging the row also drags the window (`Features/PopOut/AchievementPopoutMixin.lua:179-191`). After a drag a free Pop Out is kept on screen with `ValidateFramePosition` (`Features/PopOut/AchievementPopoutMixin.lua:187-189,210-212`).

### FEAT-030 Pop Out frame state fields
- **Category:** RUNTIME
- **Location:** `Features/PopOut/AchievementPopout.lua:31-33`, `Features/PopOut/AchievementPopoutMixin.lua:7,24,31,217-225`
- **Clients:** Retail, Classic
- **Shape:** fields on each Pop Out frame: `AchievementId` (number), `UserClosed` (true while the player closes it, so the saved entry is dropped), `Resizing` (true during a resize drag, keeps the resize button shown), `Reflowing` (re-entry guard in `OnSizeChanged`).
- **Default:** nil; `UserClosed` reset on each open (`Features/PopOut/AchievementPopout.lua:33`)
- **Lifetime:** session
- **Writers:** `CreatePopout`, `Close` (`Features/PopOut/AchievementPopout.lua:141`), close button (`Features/PopOut/AchievementPopoutMixin.lua:7`), close on earn (`Features/PopOut/AchievementPopoutMixin.lua:132,137`), resize button (`Features/PopOut/AchievementPopoutMixin.lua:24,31`), `OnSizeChanged`
- **Readers:** `OnPopoutHide` (`Features/PopOut/AchievementPopout.lua:184`), `UpdateChrome` (`Features/PopOut/AchievementPopoutMixin.lua:75`), `OnSizeChanged`; `AchievementId` also by `gui.GetOwnerWindow`, which treats a frame with `AchievementId` and `Button` as a Pop Out (`Gui/SidePanels.lua:18`)
- **Flags:** none
- **Notes:** none

### FEAT-031 Pop Out timers (populate and close on earn)
- **Category:** RUNTIME
- **Location:** `Features/PopOut/AchievementPopout.lua:129-133`, `Features/PopOut/AchievementPopoutMixin.lua:128-142`
- **Clients:** Retail, Classic
- **Shape:** `C_Timer.After(0)` to fill a newly shown Pop Out; `C_Timer.After(popOut.closeOnEarnDelay)` to hide (as a player close) a Pop Out whose achievement was just earned.
- **Default:** none
- **Lifetime:** one-shot timers
- **Writers:** `Open`, `OnButtonEvent`
- **Readers:** the game
- **Flags:** none
- **Notes:** the close runs only for a new earn (the row was not shown completed before, `Features/PopOut/AchievementPopoutMixin.lua:117,128`) and only if the Pop Out is still shown when the timer fires. A delay of 0 closes at once.

### FEAT-032 KrowiAF_AchievementPopoutCloseButtonMixin / ResizeButtonMixin / AchievementPopoutMixin
- **Category:** STATIC
- **Location:** `Features/PopOut/AchievementPopoutMixin.lua:3,20,45`
- **Clients:** Retail, Classic
- **Shape:** three global mixin tables (written to `_G` at file load) used by the XML template.
- **Default:** as defined
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `Features/PopOut/AchievementPopout.xml:3,6,16`
- **Flags:** none
- **Notes:** none

### FEAT-033 minWidth, minHeight
- **Category:** STATIC
- **Location:** `Features/PopOut/AchievementPopoutMixin.lua:47`
- **Clients:** Retail, Classic
- **Shape:** numbers 360 and 100, the Pop Out's minimum size; the row clone is never narrower than 360.
- **Default:** 360, 100
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `OnLoad` (`Features/PopOut/AchievementPopoutMixin.lua:196,198`), `OnSizeChanged` (`Features/PopOut/AchievementPopoutMixin.lua:222`)
- **Flags:** DUPLICATE (the slider minimum of `popOut.defaultWidth` is also 360, `Features/PopOut/Options.lua:120`)
- **Notes:** none

### FEAT-034 Pop Out fade animation and chrome
- **Category:** UI
- **Location:** `Features/PopOut/AchievementPopoutMixin.lua:51-77`, `Features/PopOut/AchievementPopoutMixin.lua:164-168`, `Features/PopOut/AchievementPopoutMixin.lua:245-252`
- **Clients:** Retail, Classic
- **Shape:** per frame an `AnimationGroup` `FadeAnimGroup` with an `Alpha` animation `FadeAnim`; the close and resize buttons shown or hidden and the alpha faded according to hover and the settings.
- **Default:** alpha 1, buttons shown (all auto-hide settings off by default)
- **Lifetime:** session
- **Writers:** `UpdateChrome` and `FadeTo`, called through `RefreshChrome` on every enter/leave of the frame, the row clone and the corner buttons (`Features/PopOut/AchievementPopoutMixin.lua:12-18,37-43,176-177,233-239`) and after a chrome setting changes (`Features/PopOut/Options.lua:15-17`)
- **Readers:** the game
- **Flags:** none
- **Notes:** hover is tested with `GetMouseFoci` and `DoesAncestryIncludeAny` (`Features/PopOut/AchievementPopoutMixin.lua:245-247`). A fade time of 0 or less sets the alpha at once (`Features/PopOut/AchievementPopoutMixin.lua:59-62`).

### FEAT-035 Pop Out row clone scripts and events
- **Category:** EXTERNAL
- **Location:** `Features/PopOut/AchievementPopoutMixin.lua:87-143`, `Features/PopOut/AchievementPopoutMixin.lua:170-193`
- **Clients:** Retail, Classic; `CONTENT_TRACKING_UPDATE` on Retail interface only (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:234-236`)
- **Shape:** the clone's `OnClick`, `OnEvent`, `OnSizeChanged`, `OnEnter`, `OnLeave`, `OnDragStart`, `OnDragStop` replaced with `SetScript` on the addon's own button. Events, registered by the inherited row's `OnShow` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:231-237`): `ACHIEVEMENT_EARNED`, `TRACKED_ACHIEVEMENT_LIST_CHANGED`, `CONTENT_TRACKING_UPDATE`.
- **Default:** set in `OnLoad`
- **Lifetime:** session
- **Writers:** `KrowiAF_AchievementPopoutMixin:OnLoad`
- **Readers:** the game
- **Flags:** none
- **Notes:** right click opens the achievement's right-click menu through the core slot (`Features/PopOut/AchievementPopoutMixin.lua:88-90`); left click first runs the row's modifier actions (`addon.Gui.AchievementButton.ProcessModifiers`), else selects the achievement in the main window (`Features/PopOut/AchievementPopoutMixin.lua:94-97`). An earn redraws the row as earned; a tracking event redraws the Track check (`Features/PopOut/AchievementPopoutMixin.lua:119-126`).

### FEAT-036 Pop Out help page and Show me scene
- **Category:** UI
- **Location:** `Features/PopOut/Help.lua:12-45`
- **Clients:** Retail, Classic
- **Shape:** help page id `"popout"`, a picture `"PopOut"`, an intro text that names the modifier set in `popOut.modifier` (or says no modifier is set), and a Close When Earned term. The Show me scene opens a Pop Out of the first tracked achievement, else the selected one, else one not earned.
- **Default:** as declared
- **Lifetime:** static; intro read each draw
- **Writers:** `addon.Features.AddHelp` (`Features/PopOut/Help.lua:36`)
- **Readers:** options window
- **Flags:** none
- **Notes:** `Intro` falls back to Ctrl when the setting is nil before the settings load (`Features/PopOut/Help.lua:29`).

### FEAT-037 Pop Out menu entry
- **Category:** RUNTIME
- **Location:** `Features/PopOut/MenuEntry.lua:5-35`
- **Clients:** Retail, Classic
- **Shape:** a section `{ Order = 40, CheckAdd, Add }` (plus `Owner` set by the slot, `Slots.lua:16`) in `addon.Slots.AchievementMenu.Entries`: "Close Popout" when the menu was opened from that Pop Out's row (or its menu button), else "Pop Out".
- **Default:** added in the feature's Start (`Features/PopOut/PopOut.lua:13`)
- **Lifetime:** session
- **Writers:** `addon.Slots.AchievementMenu.Add` (`Slots.lua:181-183`)
- **Readers:** `achievementMenu:CreateMenu` (`Features/RightClickMenu/AchievementMenu.lua:49-61`)
- **Flags:** none
- **Notes:** always offered (`CheckAdd` returns true, `Features/PopOut/MenuEntry.lua:8-10`).

### FEAT-038 Pop Out row modifier
- **Category:** RUNTIME
- **Location:** `Features/PopOut/Modifier.lua:5-14`
- **Clients:** Retail, Classic
- **Shape:** `{ Order = 10, Handle(row) }` in `addon.Slots.RowModifiers.Entries`: a click on a row with the `popOut.modifier` key held opens the row's Pop Out and takes the click.
- **Default:** added in the feature's Start (`Features/PopOut/PopOut.lua:14`)
- **Lifetime:** session
- **Writers:** `addon.Slots.RowModifiers.Add` (`Slots.lua:125-127`)
- **Readers:** `slots.RowModifiers.Handle` (`Slots.lua:129-136`)
- **Flags:** none
- **Notes:** a second open of an open Pop Out raises it (`Features/PopOut/AchievementPopout.lua:77-81`).

### FEAT-039 popOut.modifier (Click Modifier)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:125`, rows `Features/PopOut/Options.lua:59-66,80,105-111`
- **Clients:** Retail, Classic
- **Shape:** a number of `addon.Enum.Modifier` (choices from `addon.Modifiers`); `None` opens no Pop Out by click.
- **Default:** `addon.Enum.Modifier.Ctrl` (`Features/PopOut/Options.lua:125`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile; default scope `Settings/Store.lua:134-135`)
- **Writers:** the dropdown in the Pop Out section and the same dropdown in Keys and clicks (`Features/PopOut/Options.lua:80,108-110`, through `addon.Settings.Row`, `Settings/Store.lua:150`)
- **Readers:** `Modifier.Handle` (`Features/PopOut/Modifier.lua:8`), help intro (`Features/PopOut/Help.lua:29`), `Tests/Features.lua:151`
- **Flags:** none
- **Notes:** renamed from `Achievements.Modifiers.PopOut` (`Settings/Renames.lua:27`). Each place has a button to the other (`Features/PopOut/Options.lua:81,110`).

### FEAT-040 popOut.persistAcrossSessions (Reopen After Login)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:126`, row `Features/PopOut/Options.lua:82`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true (`Features/PopOut/Options.lua:126`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row (`Features/PopOut/Options.lua:27-30`)
- **Readers:** `PersistenceEnabled` (`Features/PopOut/AchievementPopout.lua:12-14`), used at `Features/PopOut/AchievementPopout.lua:88-89,147,194,228`
- **Flags:** none
- **Notes:** off: Pop Outs are not saved or restored, but old entries stay (FEAT-026) and a close still deletes its entry.

### FEAT-041 popOut.rememberSize (Remember Size)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:128`, row `Features/PopOut/Options.lua:83`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row (`Features/PopOut/Options.lua:27-30`)
- **Readers:** `RememberSizeEnabled` (`Features/PopOut/AchievementPopout.lua:16-18`), used at `Features/PopOut/AchievementPopout.lua:96,123,201`
- **Flags:** none
- **Notes:** none

### FEAT-042 popOut.rememberLastPosition (Open Where Last Moved)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:127`, row `Features/PopOut/Options.lua:84`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row (`Features/PopOut/Options.lua:27-30`)
- **Readers:** `RememberLastPositionEnabled` (`Features/PopOut/AchievementPopout.lua:20-22`), used at `Features/PopOut/AchievementPopout.lua:110,117,214`
- **Flags:** none
- **Notes:** also controls docking new Pop Outs under an open chain (`Features/PopOut/AchievementPopout.lua:110`).

### FEAT-043 popOut.defaultWidth (Starting Width)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:120`, row `Features/PopOut/Options.lua:85-89`
- **Clients:** Retail, Classic
- **Shape:** number, slider 360 to 800, step 1
- **Default:** 434 (`Features/PopOut/Options.lua:120`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** slider row through `addon.Settings.Row`
- **Readers:** `Open` (`Features/PopOut/AchievementPopout.lua:96,123`)
- **Flags:** DUPLICATE (the template's own width 434, `Features/PopOut/AchievementPopout.xml:4`)
- **Notes:** none

### FEAT-044 popOut.closeOnEarn (Close When Earned)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:118`, row `Features/PopOut/Options.lua:90`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row
- **Readers:** `OnButtonEvent` (`Features/PopOut/AchievementPopoutMixin.lua:128`)
- **Flags:** none
- **Notes:** none

### FEAT-045 popOut.closeOnEarnDelay (Close Delay)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:119`, row `Features/PopOut/Options.lua:91`
- **Clients:** Retail, Classic
- **Shape:** number of seconds, slider 0 to 10, step 0.5; greyed out while Close When Earned is off (`Features/PopOut/Options.lua:51`)
- **Default:** 2
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** slider row (`Features/PopOut/Options.lua:43-53`)
- **Readers:** `OnButtonEvent` (`Features/PopOut/AchievementPopoutMixin.lua:130`)
- **Flags:** none
- **Notes:** none

### FEAT-046 popOut.enableSnapping (Snap into Stacks)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:121`, row `Features/PopOut/Options.lua:92`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row
- **Readers:** snap config `IsEnabled` (`Features/PopOut/AchievementPopoutMixin.lua:156`), read during a drag (`Features/PopOut/SnapFrameMixin.lua:178`)
- **Flags:** none
- **Notes:** holding Alt while dragging also prevents a snap (`Features/PopOut/SnapFrameMixin.lua:178`).

### FEAT-047 popOut.snapDistance (Snap Distance)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:129`, row `Features/PopOut/Options.lua:93`
- **Clients:** Retail, Classic
- **Shape:** number of pixels, slider 5 to 50, step 1; greyed out while snapping is off
- **Default:** 20
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** slider row
- **Readers:** snap config `Threshold` (`Features/PopOut/AchievementPopoutMixin.lua:157`, `Features/PopOut/SnapFrameMixin.lua:184-188`)
- **Flags:** DUPLICATE (`DEFAULT_THRESHOLD` 20, `Features/PopOut/SnapFrameMixin.lua:32`)
- **Notes:** none

### FEAT-048 popOut.autoHideCloseButton (Close Button on Mouseover)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:116`, row `Features/PopOut/Options.lua:95`
- **Clients:** Retail, Classic
- **Shape:** boolean; on, the close button shows only while hovered
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row, which then refreshes every open Pop Out (`Features/PopOut/Options.lua:29`)
- **Readers:** `UpdateChrome` (`Features/PopOut/AchievementPopoutMixin.lua:72`)
- **Flags:** none
- **Notes:** none

### FEAT-049 popOut.autoHideResizeButton (Resize Button on Mouseover)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:117`, row `Features/PopOut/Options.lua:96`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row with chrome refresh
- **Readers:** `UpdateChrome` (`Features/PopOut/AchievementPopoutMixin.lua:75`)
- **Flags:** none
- **Notes:** the button stays shown during a resize drag regardless (`Features/PopOut/AchievementPopoutMixin.lua:73-75`).

### FEAT-050 popOut.fadeWhenNotHovered (Fade without Mouseover)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:123`, row `Features/PopOut/Options.lua:98`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row with chrome refresh
- **Readers:** `UpdateChrome` (`Features/PopOut/AchievementPopoutMixin.lua:76`)
- **Flags:** none
- **Notes:** none

### FEAT-051 popOut.fadedOpacity (Faded Opacity)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:124`, row `Features/PopOut/Options.lua:99`
- **Clients:** Retail, Classic
- **Shape:** number 0 to 1, step 0.01; greyed out while fading is off
- **Default:** 0.5
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** slider row with chrome refresh
- **Readers:** `UpdateChrome` (`Features/PopOut/AchievementPopoutMixin.lua:76`)
- **Flags:** none
- **Notes:** none

### FEAT-052 popOut.fadeSpeed (Fade Time)
- **Category:** SETTING
- **Location:** `Features/PopOut/Options.lua:122`, row `Features/PopOut/Options.lua:100`
- **Clients:** Retail, Classic
- **Shape:** number of seconds 0 to 1, step 0.05; greyed out while fading is off
- **Default:** 0.2
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** slider row with chrome refresh
- **Readers:** `FadeTo` (`Features/PopOut/AchievementPopoutMixin.lua:57`)
- **Flags:** none
- **Notes:** none

### FEAT-053 Pop Out options section and Keys and clicks row
- **Category:** UI
- **Location:** `Features/PopOut/Options.lua:78-136`
- **Clients:** Retail, Classic
- **Shape:** section `{ Id = "popout", NavGroup = "window", Order = 100, Header = L["Pop Outs"] }`, rows in order: modifier, Go to Keys and clicks, the toggles and sliders above, sub-headers Buttons and Appearance; pairs `Modifier/GoToKeys`, `CloseOnEarn/CloseOnEarnDelay`, `EnableSnapping/SnapDistance`. A second modifier row with a Go to Pop Out button is put into `General.args.KeyBinding.args.General.args.Modifiers` (`Features/PopOut/Options.lua:105-112`).
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddOptions` (`Features/PopOut/Options.lua:114`)
- **Readers:** options window
- **Flags:** none
- **Notes:** the registry puts the feature switch on top (`Features/PopOut/Options.lua:4-5`).

### FEAT-054 popOut.enabled (Pop Out switch)
- **Category:** SETTING
- **Location:** `Features/PopOut/PopOut.lua:22-28`, declared by `Features.lua:88-90`
- **Clients:** Retail, Classic
- **Shape:** boolean; takes effect after a reload, as it is read only when the features start (`Features.lua:74-76`)
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** the registry's switch row (`Features.lua:462`)
- **Readers:** `IsOn` (`Features.lua:74-76`), `Tests/Features.lua:34`
- **Flags:** none
- **Notes:** on: Start adds the menu entry and the row modifier (`Features/PopOut/PopOut.lua:11-15`); after the data load it restores saved Pop Outs (`Features/PopOut/PopOut.lua:18-20`). Renamed from `Features.PopOut` (`Settings/Renames.lua:118`).
- **See also:** ROOT-049

### FEAT-055 DEFAULT_THRESHOLD
- **Category:** STATIC
- **Location:** `Features/PopOut/SnapFrameMixin.lua:32`
- **Clients:** Retail, Classic
- **Shape:** number 20, the snap distance used when the config gives none
- **Default:** 20
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `OnDragUpdate` (`Features/PopOut/SnapFrameMixin.lua:188`)
- **Flags:** none
- **Notes:** never used by Pop Out, whose config always gives a threshold.

### FEAT-056 KrowiAF_SnapFrameMixin snap state
- **Category:** RUNTIME
- **Location:** `Features/PopOut/SnapFrameMixin.lua:30-234`
- **Clients:** Retail, Classic
- **Shape:** global mixin `KrowiAF_SnapFrameMixin`; fields on each snapping frame: `SnapConfig` (`{ IsEnabled, Threshold, GetCandidates, OnSnapped, OnUnsnapped, OnClosed }`), `SnappedParent`, `SnappedChild` (a single-file chain), `SnapFrame_PendingTarget`, `SnapFrame_HighlightedTarget`, and an `OnUpdate` script set only while dragging.
- **Default:** nil
- **Lifetime:** session (the chain is saved separately as `SnappedParentId`, FEAT-026)
- **Writers:** `InitSnapping`, `SnapFrame_AttachTo`, `SnapFrame_DetachFromParent`, `SnapFrame_Close`, `OnDragUpdate`, `SnapFrame_OnDragStart/Stop` (`Features/PopOut/SnapFrameMixin.lua:34-230`)
- **Readers:** same, and `Features/PopOut/AchievementPopout.lua:37-60,107,149,208`
- **Flags:** UNCLEAR (Hypothesis: dropping a chain of two or more onto a chain's middle overlaps two Pop Outs, see Notes, not verified in game)
- **Notes:** a snap docks the dragged frame's top left to the target's bottom left and copies the target's width (`Features/PopOut/SnapFrameMixin.lua:59-67`); a target is a candidate overlapping horizontally whose bottom is within the threshold of the dragged frame's top (`Features/PopOut/SnapFrameMixin.lua:140-165`). Starting a drag or resize detaches a frame from its parent, keeping its own children (`Features/PopOut/SnapFrameMixin.lua:199-202,232-234`). Closing a mid-chain frame relinks its neighbours; closing a top promotes its child to its spot (`Features/PopOut/SnapFrameMixin.lua:93-120`). Dropping a frame on a target that already has a child re-docks that child under the dropped frame (`Features/PopOut/SnapFrameMixin.lua:214-224`); if the dropped frame had a child of its own, its `SnappedChild` link is overwritten and both children anchor to the same spot.

### FEAT-057 SnapFrame_Indicator
- **Category:** UI
- **Location:** `Features/PopOut/SnapFrameMixin.lua:122-138`
- **Clients:** Retail, Classic
- **Shape:** a 2-pixel gold (`1, 0.82, 0, 0.9`) overlay texture along the bottom edge of the candidate a dragged Pop Out would snap to.
- **Default:** made on first use
- **Lifetime:** session
- **Writers:** `SnapFrame_ShowIndicator`, `SnapFrame_HideIndicator`
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### FEAT-058 KrowiAF.Enum.RewardPreviewType
- **Category:** STATIC
- **Location:** `Features/RewardPreview/Api.lua:4-9`
- **Clients:** Retail, Classic (defined on or off)
- **Shape:** public enum from `EnumUtil.MakeEnum`, which inverts the list (`wow-ui-source/live/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`): `{ MountId = 1, PetSpeciesId = 2, HousingDecorId = 3, CreatureDisplayId = 4 }`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `Features/RewardPreview/Api.lua:72-81`, `Features/RewardPreview/Data.lua:5,21-57`, `Features/RewardPreview/Help.lua:17`, third-party callers of `KrowiAF.AddRewardPreviewData`
- **Flags:** none
- **Notes:** public surface: a plugin passes these numbers.

### FEAT-059 addon.Data.RewardPreviewData
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/Api.lua:11-27`
- **Clients:** Retail, Classic (filled only while the feature is started)
- **Shape:**
  ```
  {
    [achievementId: number] = [
      { RewardPreviewType: number,   -- FEAT-058
        RewardId: number,            -- mount id, pet species id, decor record id or creature display id
        Name: string?, SpellId: number?,
        Icon: number|string?, IconAtlas: string?  -- filled in later by BuildPreviewData (FEAT-063)
      }
    ]
  }
  ```
- **Default:** nil until the first store (`Features/RewardPreview/Api.lua:12`)
- **Lifetime:** session; filled at the data load (PLAYER_LOGIN) through the data fields (FEAT-062) and by plugin calls
- **Writers:** `Store` (`Features/RewardPreview/Api.lua:11-27`), `BuildPreviewData` enriches entries (`Features/RewardPreview/Data.lua:26-27,40-41,51-52,67-69`)
- **Readers:** `rewardPreviewData.GetPreviewableEntries` (`Features/RewardPreview/Data.lua:83`), `Tests/Features.lua:32`
- **Flags:** none
- **Notes:** no de-duplication: the same reward stored twice (builder and plugin) is listed twice. Never cleared during a session.

### FEAT-060 queue (early AddRewardPreviewData calls)
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/Api.lua:31`, `Features/RewardPreview/Api.lua:46-55`
- **Clients:** Retail, Classic
- **Shape:** array of argument lists `{ achievementIds, rewardPreviewType, rewardId, name, spellId }`.
- **Default:** `{}`
- **Lifetime:** session; drained by Start (`Features/RewardPreview/RewardPreview.lua:13`) or dropped when the feature stays off (`Features/RewardPreview/RewardPreview.lua:23`)
- **Writers:** `KrowiAF.AddRewardPreviewData` before the registry decided (`Features/RewardPreview/Api.lua:37-39`), `TakeQueue`, `DropQueue`
- **Readers:** `feature.TakeQueue` (`Features/RewardPreview/Api.lua:46-51`)
- **Flags:** none
- **Notes:** none

### FEAT-061 KrowiAF.AddRewardPreviewData
- **Category:** EXTERNAL
- **Location:** `Features/RewardPreview/Api.lua:35-44`
- **Clients:** Retail, Classic
- **Shape:** public function `(achievementIds: number|number[], rewardPreviewType, rewardId, name?, spellId?)` for third-party addons; queues before the feature registry starts, stores while the feature is started, does nothing while it is off.
- **Default:** defined at file load
- **Lifetime:** static
- **Writers:** file load
- **Readers:** other addons; no in-repo caller found
- **Flags:** none
- **Notes:** none

### FEAT-062 Reward preview data fields
- **Category:** STATIC
- **Location:** `Features/RewardPreview/Api.lua:60-82`
- **Clients:** Retail, Classic
- **Shape:** handlers for the achievement data builder's fields `HousingDecorId`, `MountId`, `PetSpeciesId` (an id or a list) and `CreatureDisplayId` (a list of `{Id, SpellId}`), each storing into FEAT-059.
- **Default:** as defined
- **Lifetime:** static; added to the data-field slot only while the feature starts (`Features.lua:339`)
- **Writers:** `addon.Features.AddDataFields` (`Features/RewardPreview/Api.lua:73`)
- **Readers:** `slots.AchievementData.Handle` (`Slots.lua:83-88`), fed by `KrowiAF.AddAchievementData` (`Api/AchievementDataApi.lua:53,70-74`) from the builder (`Api/AchievementDataBuilder.lua:94-140`)
- **Flags:** none
- **Notes:** with the feature off the fields are dropped (`Slots.lua:72-74`).

### FEAT-063 CREATURE_DISPLAY_ID_SCALE and BuildPreviewData
- **Category:** STATIC
- **Location:** `Features/RewardPreview/Data.lua:8`, `Features/RewardPreview/Data.lua:20-80`
- **Clients:** Retail, Classic; each type works only where its API exists (`C_MountJournal`, `C_PetJournal.GetPetInfoBySpeciesID`, `C_Spell.GetSpellInfo`, `C_HousingCatalog.GetCatalogEntryInfoByRecordID`, checked at `Features/RewardPreview/Data.lua:22,36,49,58`)
- **Shape:** scale 0.25 for creature display models; `BuildPreviewData(entry)` returns `{ Kind = "Model", DisplayId?, SceneId?, SpeciesId?, Asset?, Scale? }` or nil (not previewable). Mount: display id and the mount's own scene from `C_MountJournal.GetMountInfoExtraByID`; pet: display id from the species; creature display: the id itself at scale 0.25; decor: asset and scene from the housing catalog (pcall).
- **Default:** 0.25
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetPreviewableEntries` (`Features/RewardPreview/Data.lua:90`), `ShowEntry` (`Features/RewardPreview/WindowMixin.lua:249`)
- **Flags:** none
- **Notes:** it writes the looked-up name and icon back into the entry the first time (FEAT-059). It is called for every entry on every `GetPreviewableEntries`, which runs per row draw while the icon setting is on (`Features/RewardPreview/RowIcon.lua:50`, `Features/RewardPreview/Data.lua:106-122`).

### FEAT-064 Reward preview help page and Show me scene
- **Category:** UI
- **Location:** `Features/RewardPreview/Help.lua:11-49`
- **Clients:** Retail, Classic
- **Shape:** help page id `"rewards"`, picture `"RewardPreview"`, an intro that changes with `rewardPreview.showIcon`. The scene pins the preview of an achievement with a mount preview, preferring one not earned.
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddHelp` (`Features/RewardPreview/Help.lua:41`)
- **Readers:** options window
- **Flags:** none
- **Notes:** none

### FEAT-065 Preview Reward menu entry
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/MenuEntry.lua:6-40`
- **Clients:** Retail, Classic
- **Shape:** section `{ Order = 50, CheckAdd, Add }` in `addon.Slots.AchievementMenu.Entries`: shown when the achievement has a previewable reward; one entry pins it, several give a submenu with one line per reward (by name, else `"#<id>"`).
- **Default:** added in Start (`Features/RewardPreview/RewardPreview.lua:15`)
- **Lifetime:** session
- **Writers:** `addon.Slots.AchievementMenu.Add`
- **Readers:** `achievementMenu:CreateMenu` (`Features/RightClickMenu/AchievementMenu.lua:49-61`)
- **Flags:** none
- **Notes:** a single entry is pinned without the sibling list (no Prev/Next), a submenu choice with it (`Features/RewardPreview/MenuEntry.lua:21,34`).

### FEAT-066 rewardPreview.showIcon (Show Icon on Achievements)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:106`, row `Features/RewardPreview/Options.lua:58-63`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `ShowRewardPreviewIconSet` (`Features/RewardPreview/Options.lua:18-21`), which redraws the lists
- **Readers:** `feature.SetRowIcons` (`Features/RewardPreview/RowIcon.lua:47`), help intro (`Features/RewardPreview/Help.lua:37`), `IconOff` (`Features/RewardPreview/Options.lua:50-52`)
- **Flags:** none
- **Notes:** renamed from `Achievements.ShowRewardPreviewIcon` (`Settings/Renames.lua:42`).

### FEAT-067 rewardPreview.mouseoverShow (Preview on Mouseover)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:105`, row `Features/RewardPreview/Options.lua:64-70`
- **Clients:** Retail, Classic
- **Shape:** boolean; greyed out while the icon is off
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `RewardPreviewMouseoverShowSet` (`Features/RewardPreview/Options.lua:23-25`)
- **Readers:** icon `OnEnter`/`OnLeave` (`Features/RewardPreview/RowIcon.lua:9,26`)
- **Flags:** none
- **Notes:** none

### FEAT-068 rewardPreview.invertVerticalRotation (Invert Up and Down When Turning)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:103`, row `Features/RewardPreview/Options.lua:71-76`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `RewardPreviewInvertVerticalRotationSet` (`Features/RewardPreview/Options.lua:27-29`)
- **Readers:** `ShowEntry` (`Features/RewardPreview/WindowMixin.lua:267-268`)
- **Flags:** none
- **Notes:** applies at the next shown reward.

### FEAT-069 rewardPreview.maxIndividualIcons (Max Number of Icons)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:104`, row `Features/RewardPreview/Options.lua:77-83`
- **Clients:** Retail, Classic
- **Shape:** number 1 to 10, step 1; greyed out while the icon is off
- **Default:** 3
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `RewardPreviewMaxIndividualIconsSet` (`Features/RewardPreview/Options.lua:31-34`)
- **Readers:** `rewardPreviewData.GetIconGroups` (`Features/RewardPreview/Data.lua:112-113`)
- **Flags:** none
- **Notes:** more rewards than this collapse into one chooser icon.

### FEAT-070 rewardPreview.defaultWidth (Starting Width)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:102`, row `Features/RewardPreview/Options.lua:84-89`
- **Clients:** Retail, Classic
- **Shape:** number, slider 200 to 600, step 1
- **Default:** 280
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `RewardPreviewDefaultWidthSet` (`Features/RewardPreview/Options.lua:36-41`; resizes the hidden window), resize handle (`Features/RewardPreview/WindowMixin.lua:19`)
- **Readers:** `ShowUnpinned` (`Features/RewardPreview/Window.lua:38`), `Tests/Pictures.lua:668`
- **Flags:** DUPLICATE (template width 280, `Features/RewardPreview/Window.xml:7`)
- **Notes:** releasing the resize handle saves the window's width here as an unrounded number with no upper bound (`Settings/Store.lua:185-198` does not clamp), so a drag can store more than the slider's 600.

### FEAT-071 rewardPreview.defaultHeight (Starting Height)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/Options.lua:101`, row `Features/RewardPreview/Options.lua:90-95`
- **Clients:** Retail, Classic
- **Shape:** number, slider 220 to 700, step 1
- **Default:** 360
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `RewardPreviewDefaultHeightSet` (`Features/RewardPreview/Options.lua:43-48`), resize handle (`Features/RewardPreview/WindowMixin.lua:20`)
- **Readers:** `ShowUnpinned` (`Features/RewardPreview/Window.lua:38`), `Tests/Pictures.lua:669`
- **Flags:** DUPLICATE (template height 360, `Features/RewardPreview/Window.xml:7`)
- **Notes:** as FEAT-070: a drag writes an unclamped height.

### FEAT-072 Reward preview options section
- **Category:** UI
- **Location:** `Features/RewardPreview/Options.lua:56-111`
- **Clients:** Retail, Classic
- **Shape:** section `{ Id = "rewards", NavGroup = "window", Order = 105, CardPart = {X = 0, Y = 0.74} }` with the six rows of FEAT-066 to FEAT-071.
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddOptions` (`Features/RewardPreview/Options.lua:99`)
- **Readers:** options window
- **Flags:** none
- **Notes:** none

### FEAT-073 rewardPreview.enabled (Reward preview switch)
- **Category:** SETTING
- **Location:** `Features/RewardPreview/RewardPreview.lua:18-24`, declared by `Features.lua:88-90`
- **Clients:** Retail, Classic
- **Shape:** boolean, after a reload
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** registry switch row (`Features.lua:462`)
- **Readers:** `IsOn` (`Features.lua:74-76`), `Tests/Features.lua:31`
- **Flags:** none
- **Notes:** Start creates the window, takes the queue, adds the row-icon provider (Order 1000) and the menu entry (`Features/RewardPreview/RewardPreview.lua:11-16`). Renamed from `Features.RewardPreview` (`Settings/Renames.lua:119`).
- **See also:** ROOT-050

### FEAT-074 Reward preview row icons
- **Category:** UI
- **Location:** `Features/RewardPreview/RowIcon.lua:46-90`
- **Clients:** Retail, Classic; atlas `crosshair_inspect_32` on Retail interface, `common-search-magnifyingglass` elsewhere (`Features/RewardPreview/RowIcon.lua:62-65,75-78`)
- **Shape:** pooled extra icons on an achievement row, one per previewable reward, or one chooser icon when there are more than `rewardPreview.maxIndividualIcons`; fields set on each icon: `Lines` (tooltip), `AchievementId`, `Data = {Entry}` or `{Group}`, `OnEnterCallback`, `OnLeaveCallback`, `OnClickCallback`.
- **Default:** none
- **Lifetime:** rebuilt on each row draw; the row clears `icon.Data` (comment `Features/RewardPreview/RowIcon.lua:4-6`)
- **Writers:** `feature.SetRowIcons`, a `RowIcons` slot provider with Order 1000 (`Features/RewardPreview/RewardPreview.lua:14`)
- **Readers:** the row's extra icon factory
- **Flags:** none
- **Notes:** click pins (with the sibling list when there are several rewards), hover shows unpinned when Preview on Mouseover is on and nothing else is pinned; the chooser icon opens a small menu (FEAT-077).

### FEAT-075 KrowiAF_RewardPreview window
- **Category:** UI
- **Location:** `Features/RewardPreview/Window.xml:6-92`, `Features/RewardPreview/Window.lua:8-11`
- **Clients:** Retail, Classic
- **Shape:** one global frame from the virtual template `KrowiAF_RewardPreviewTemplate` (tooltip border backdrop, strata HIGH, hidden, movable, resizable, clamped to screen, min 200 x 220): model background (atlas `catalog-list-preview-bg` on Retail interface, the achievement background texture on Classic, `Features/RewardPreview/WindowMixin.lua:162-167`), `Icon` 36 x 36, `Title`, `CloseButton`, `ResizeButton`, `PrevButton`/`NextButton` (32 x 32, alpha 0.5, hidden unless browsing a group).
- **Default:** size from `rewardPreview.defaultWidth/Height` at each show (`Features/RewardPreview/Window.lua:38`); placed beside the row, or beside the guide panel (`addon.Gui.AnchorSidePanel`, `Features/RewardPreview/Window.lua:40-41`)
- **Lifetime:** made in Start, session; position never saved
- **Writers:** `rewardPreview.Create`, `ShowUnpinned`, `TogglePin`, `HideIfUnpinned`, `Close` (`Features/RewardPreview/Window.lua:8-106`); drag only while pinned (`Features/RewardPreview/WindowMixin.lua:298-306`)
- **Readers:** the game, `Tests/Escape.lua:270`, `Tests/Pictures.lua:679-696`
- **Flags:** none
- **Notes:** it registers as a side panel (`addon.Gui.RegisterSidePanel`) and closes with its owner window (`addon.Gui.HookOwnerWindowHide`, `Features/RewardPreview/Window.lua:15-19,36,40`). A second click on the same pinned reward closes it; a click on another reward of the same row switches (`Features/RewardPreview/Window.lua:63-75`).

### FEAT-076 KrowiAF_RewardPreview owner and pin state
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/Window.lua:31-35,57,74`, `Features/RewardPreview/WindowMixin.lua:247-248,329-337`
- **Clients:** Retail, Classic
- **Shape:** fields on the window: `OwnerButton` (row), `OwnerEntry` (FEAT-059 entry), `OwnerAchievementId`, `OwnerWindow`, `EntryList` (siblings for Prev/Next), `Pinned` (boolean), `PreviewToken` (counter guarding late timers).
- **Default:** nil; all but `PreviewToken` cleared on hide (`Features/RewardPreview/WindowMixin.lua:329-337`)
- **Lifetime:** session
- **Writers:** `ShowUnpinned`, `TogglePin`, `ShowRelative` (`Features/RewardPreview/WindowMixin.lua:309-326`), `ShowEntry`, `OnHide`
- **Readers:** `OnEnter` icon logic (`Features/RewardPreview/RowIcon.lua:14-21`), `HideIfUnpinned`, `OnOwnerWindowHide`, help scene (`Features/RewardPreview/Help.lua:28`)
- **Flags:** none
- **Notes:** Prev/Next wrap around the list (`Features/RewardPreview/WindowMixin.lua:322`).

### FEAT-077 menuBuilder (reward chooser)
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/Window.lua:5,10`, `Features/RewardPreview/Window.lua:78-93`
- **Clients:** Retail, Classic (`modern = addon.Util.IsModern`)
- **Shape:** an `addon.MenuBuilder` instance for the chooser popup listing each reward of a collapsed group.
- **Default:** made in Start
- **Lifetime:** session
- **Writers:** `rewardPreview.Create`
- **Readers:** `rewardPreview:ShowChooser`
- **Flags:** none
- **Notes:** none

### FEAT-078 KrowiAF_RewardPreview*Mixin globals
- **Category:** STATIC
- **Location:** `Features/RewardPreview/WindowMixin.lua:2,4,10,23,42`
- **Clients:** Retail, Classic
- **Shape:** five global mixin tables written at file load: `KrowiAF_RewardPreviewMixin`, `...CloseButtonMixin`, `...ResizeButtonMixin`, `...PrevButtonMixin`, `...NextButtonMixin`.
- **Default:** as defined
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `Features/RewardPreview/Window.xml:6,33,41,55,70`
- **Flags:** none
- **Notes:** none

### FEAT-079 Scene fallback ids
- **Category:** STATIC
- **Location:** `Features/RewardPreview/WindowMixin.lua:62-88`
- **Clients:** Retail, Classic
- **Shape:** the model scenes tried in order: the entry's own scene, a pet's scene from `C_PetJournal.GetPetModelSceneInfoBySpeciesID`, `Constants.HousingCatalogConsts.HOUSING_CATALOG_DECOR_MODELSCENEID_DEFAULT` or 859, then 290.
- **Default:** 859, 290
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `ShowEntry` (`Features/RewardPreview/WindowMixin.lua:260`)
- **Flags:** none
- **Notes:** the actor is the first found by tag `unwrapped`, `mount`, `pet`, `npc`, `decor`, `player`, else the player actor (`Features/RewardPreview/WindowMixin.lua:271-282`).

### FEAT-080 RETRY_DELAYS and scale retry timers
- **Category:** RUNTIME
- **Location:** `Features/RewardPreview/WindowMixin.lua:122-134`
- **Clients:** Retail, Classic
- **Shape:** delays `{0, 0.1, 0.2, 0.4, 0.8, 1.5}` seconds; one `C_Timer.After` each that resets the actor's position, rotation and scale while `PreviewToken` still matches.
- **Default:** as above
- **Lifetime:** one-shot timers per shown creature-display preview (only when a scale is set, `Features/RewardPreview/WindowMixin.lua:124`)
- **Writers:** `ScheduleScaleRetries`
- **Readers:** the game
- **Flags:** none
- **Notes:** the actor's `OnModelLoaded` script is also set to reset the view (`Features/RewardPreview/WindowMixin.lua:112-119`).

### FEAT-081 ModelScene and Controls
- **Category:** UI
- **Location:** `Features/RewardPreview/WindowMixin.lua:172-244`
- **Clients:** Retail, Classic; falls back to a plain `ModelScene` when `PanningModelSceneMixinTemplate` is missing, and to no Controls when `ModelSceneControlFrameTemplate` is (`Features/RewardPreview/WindowMixin.lua:177-191`)
- **Shape:** `self.ModelScene` (inset 6, 46 from top) and `self.Controls` (Blizzard's zoom, rotate and reset buttons, bottom centre); Prev/Next re-anchored beside zoom-in and reset; the control row's alpha 0.5, 1 while hovered.
- **Default:** made in `OnLoad`, hidden until a model applies
- **Lifetime:** session
- **Writers:** `EnsureModelScene`, `SetControlRowAlpha`, `ShowEntry`
- **Readers:** the game
- **Flags:** none
- **Notes:** the corner and Prev/Next buttons are raised 10 levels above the scene (`Features/RewardPreview/WindowMixin.lua:229-232`).

### FEAT-082 Controls hooks and tooltip scripts
- **Category:** EXTERNAL
- **Location:** `Features/RewardPreview/WindowMixin.lua:206-225`
- **Clients:** Retail, Classic
- **Shape:** `HookScript("OnEnter"/"OnLeave")` on the Controls frame, and `SetScript("OnEnter"/"OnLeave")` replacing Blizzard's template handlers on its buttons `zoomInButton`, `zoomOutButton`, `rotateLeftButton`, `rotateRightButton`, `resetButton`, to show their tooltip in `Krowi_Tooltip` above the button.
- **Default:** set in `EnsureModelScene`
- **Lifetime:** session
- **Writers:** `EnsureModelScene`
- **Readers:** the game
- **Flags:** none
- **Notes:** the frames are made by the addon from Blizzard templates, so these are the addon's own frames.

### FEAT-083 addon.Gui.RightClickMenu.AchievementMenu.Sections
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/AchievementMenu.lua:2-4`
- **Clients:** Retail, Classic
- **Shape:** the menu's own sections in load order, each `{ Order, CheckAdd(achievement), Add(menu, achievement, menuBuilder, caller) }`: Wowhead (10), Go to (20, with its own `Sections`), Transmog Sets (60), More (80) (`Features/RightClickMenu/Files.xml:7-16`).
- **Default:** filled at file load
- **Lifetime:** static
- **Writers:** `tinsert` in each section file (`Features/RightClickMenu/WowheadLink.lua:3`, `GoTo.lua:6`, `TransmogSets.lua:3`, `More.lua:3`)
- **Readers:** `achievementMenu:CreateMenu` (`Features/RightClickMenu/AchievementMenu.lua:49-61`), `GetLastSection` (`Features/RightClickMenu/AchievementMenu.lua:73-76`), `Tests/Menu.lua:177`
- **Flags:** none
- **Notes:** `CreateMenu` merges this list with `addon.Slots.AchievementMenu.Entries` by Order (Guide 30 `Gui/Guide/MenuEntry.lua:5`, Pop Out 40, Preview Reward 50, Xu-Fu's pet guides 70 `Gui/PetBattleLinks/MenuEntry.lua:6`), assuming both lists are sorted; a tie goes to the menu's own section (`Features/RightClickMenu/AchievementMenu.lua:53`). After them every plugin's `AddAchievementRightClickMenuItems` adds lines (`Features/RightClickMenu/AchievementMenu.lua:63`, `Api/PluginsApi.lua:56-62`). The menu's title is the achievement name (`Features/RightClickMenu/AchievementMenu.lua:45-46`). Section calls are not protected, unlike the row slots (`Slots.lua:55-70`).

### FEAT-084 menuBuilder (achievement menu)
- **Category:** RUNTIME
- **Location:** `Features/RightClickMenu/AchievementMenu.lua:6-11`
- **Clients:** Retail, Classic (`modern = addon.Util.IsModern`)
- **Shape:** one `addon.MenuBuilder` instance shared by all sections.
- **Default:** made by `achievementMenu.Create` in Start (`Features/RightClickMenu/RightClickMenu.lua:19`)
- **Lifetime:** session
- **Writers:** `achievementMenu.Create`
- **Readers:** `AddGoToAchievementLine`, `AddGoToAchievementWithCategoryLine`, `CreateMenu`, `Open` (`Features/RightClickMenu/AchievementMenu.lua:13-71`)
- **Flags:** none
- **Notes:** a "Go to" line for an id the addon has no data for is greyed and suffixed " (Missing)" (`Features/RightClickMenu/AchievementMenu.lua:17-20`); clicking a line selects the achievement in the window (`KrowiAF_SelectAchievementFromID`, `KrowiAF_SelectAchievementWithCategory`).

### FEAT-085 Go to / current zone section (FirstCategory)
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/FirstCategory.lua:2-13`
- **Clients:** Retail, Classic
- **Shape:** a Go to sub-section shown when the selected category is the Current Zone or Selected Zone category; titled with the achievement's own category path, one line to the achievement there.
- **Default:** attached at file load
- **Lifetime:** static
- **Writers:** `tinsert(...GetLastSection().Sections)` (`Features/RightClickMenu/FirstCategory.lua:3`)
- **Readers:** Go to section (FEAT-086)
- **Flags:** none
- **Notes:** reads `addon.Gui.SelectedTab.SelectedCategory` (`Features/RightClickMenu/FirstCategory.lua:6`).

### FEAT-086 Go to section
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/GoTo.lua:2-32`
- **Clients:** Retail, Classic
- **Shape:** `{ Order = 20, Sections = [PartOfAChain, RequiredFor, OtherFaction, OtherLocations, FirstCategory] }` (file order, `Features/RightClickMenu/Files.xml:10-14`); a "Go to" submenu with its sub-sections that apply, separated by dividers.
- **Default:** as built at load
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `CreateMenu`
- **Flags:** none
- **Notes:** shown only if one sub-section applies (`Features/RightClickMenu/GoTo.lua:8-15`). Each sub-section's `CheckAdd` runs twice per menu (`Features/RightClickMenu/GoTo.lua:10,22`).

### FEAT-087 Right-click menu help page and Show me scene
- **Category:** UI
- **Location:** `Features/RightClickMenu/Help.lua:12-32`
- **Clients:** Retail, Classic; the Guide term Retail only (`Features/RightClickMenu/Help.lua:28`)
- **Shape:** help page id `"rightclick"`, picture `"MenuMain"`, terms Wowhead, Go to, Xu-Fu's Pet Guides, Transmog Sets, Guide, More. The scene opens the menu on an achievement the character earned.
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddHelp` (`Features/RightClickMenu/Help.lua:19`)
- **Readers:** options window
- **Flags:** none
- **Notes:** none

### FEAT-088 More section and its menuBuilder reference
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/More.lua:2-63`
- **Clients:** Retail, Classic
- **Shape:** `{ Order = 80 }`, always shown: a "More" submenu with "Add to Watch List" or "Remove from Watch List" (by `achievement.IsWatched`) and "Exclude" or "Include" (by `achievement.IsExcluded`). A file-level `menuBuilder` keeps the builder passed to the last `Add` (`Features/RightClickMenu/More.lua:9,56`).
- **Default:** as defined
- **Lifetime:** static (the builder reference: session)
- **Writers:** file load; `section:Add` (`Features/RightClickMenu/More.lua:56`)
- **Readers:** `CreateMenu`
- **Flags:** none
- **Notes:** the actions call `addon.WatchAchievement`, `addon.ClearWatchAchievement`, `addon.ExcludeAchievement`, `addon.IncludeAchievement`, which write `KrowiAF_Achievements.Watched` (a character-specific mark keyed by the character's registry id) and `KrowiAF_SavedData.ExcludedAchievements` through their owners (`Objects/Achievement.lua:137-153`, `SavedVariables/Achievements.lua:290-321`, `SavedVariables/SavedData.lua:180-194`).

### FEAT-089 wowheadRelatedTabs (dropdown labels)
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/Options.lua:12-20`
- **Clients:** Retail, Classic
- **Shape:** `{ [WowheadTab.None] = L["None"], [CriteriaOf] = L["Criteria of"], [Guides] = L["Guides"], [News] = L["News"], [Comments] = L["Comments"], [Screenshots] = L["Screenshots"] }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the Open on Tab row (`Features/RightClickMenu/Options.lua:39-40`)
- **Flags:** none
- **Notes:** none

### FEAT-090 rightClickMenu.showButtonOnAchievement (Show Menu Button)
- **Category:** SETTING
- **Location:** `Features/RightClickMenu/Options.lua:55`, row `Features/RightClickMenu/Options.lua:25-29`
- **Clients:** Retail, Classic
- **Shape:** boolean; needs a reload (`K_AddReloadRequired`, `Features/RightClickMenu/Options.lua:28`)
- **Default:** false
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row through `addon.Settings.Row`
- **Readers:** `feature.AddRowButton` (`Features/RightClickMenu/RowButton.lua:34`), when each row is made
- **Flags:** none
- **Notes:** renamed from `RightClickMenu.ShowButtonOnAchievement` (`Settings/Renames.lua:140`).

### FEAT-091 rightClickMenu.wowheadLink.addLocale (Use Game Language)
- **Category:** SETTING
- **Location:** `Features/RightClickMenu/Options.lua:56`, row `Features/RightClickMenu/Options.lua:31-35`
- **Clients:** Retail, Classic
- **Shape:** boolean
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row
- **Readers:** Wowhead section (`Features/RightClickMenu/WowheadLink.lua:22`)
- **Flags:** none
- **Notes:** on, the link starts with the first two letters of `GetLocale()` and a dot, `zh` becoming `cn`, so enUS gives `en.` and zhTW gives `cn.` (`Features/RightClickMenu/WowheadLink.lua:23-28`).

### FEAT-092 rightClickMenu.wowheadLink.addRelatedTab (Open on Tab)
- **Category:** SETTING
- **Location:** `Features/RightClickMenu/Options.lua:57`, row `Features/RightClickMenu/Options.lua:36-41`
- **Clients:** Retail, Classic
- **Shape:** number of `addon.Gui.RightClickMenu.Enum.WowheadTab` (FEAT-097)
- **Default:** `WowheadTab.None` (1)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** dropdown row
- **Readers:** Wowhead section (`Features/RightClickMenu/WowheadLink.lua:31-32`)
- **Flags:** none
- **Notes:** a saved number with no entry in `relatedTabs` gives nil, which the link concatenation would error on (`Features/RightClickMenu/WowheadLink.lua:32,42`).

### FEAT-093 rightClickMenu.transmogSets.openJournal (Open Collections Journal)
- **Category:** SETTING
- **Location:** `Features/RightClickMenu/Options.lua:58`, row `Features/RightClickMenu/Options.lua:45-49`
- **Clients:** Retail, Classic
- **Shape:** boolean; on, a click on a transmog set opens it from addon code (which taints the CVar handlers, per its description); off, the set's link is printed in chat for the player to click
- **Default:** true
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row
- **Readers:** Transmog Sets section (`Features/RightClickMenu/TransmogSets.lua:49`), `Tests/Menu.lua:473`
- **Flags:** none
- **Notes:** none

### FEAT-094 Right-click menu options section
- **Category:** UI
- **Location:** `Features/RightClickMenu/Options.lua:22-63`
- **Clients:** Retail, Classic
- **Shape:** section `{ Id = "rightclick", NavGroup = "window", Order = 90 }`, sub-headers Button, Wowhead link, Transmog Sets and the four rows above.
- **Default:** as declared
- **Lifetime:** static
- **Writers:** `addon.Features.AddOptions` (`Features/RightClickMenu/Options.lua:53`)
- **Readers:** options window
- **Flags:** none
- **Notes:** none

### FEAT-095 Go to sub-sections: Other faction, Other locations, Part of a chain, Required for
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/OtherFaction.lua:2-18`, `Features/RightClickMenu/OtherLocations.lua:2-20`, `Features/RightClickMenu/PartOfAChain.lua:2-36`, `Features/RightClickMenu/RequiredFor.lua:2-18`
- **Clients:** Retail, Classic
- **Shape:** four sub-sections of Go to.
  - Other faction: shown when `achievement.OtherFactionAchievementId`; title names the other faction from `addon.Faction` (Neutral when neither).
  - Other locations: shown when `achievement.MoreCategories`; one line per category (main and extra) except the selected one.
  - Part of a chain: shown when the chain's first achievement has `NextAchievements`; lists the whole chain recursively from the first, adding a faction suffix where a step branches by faction.
  - Required for: shown when `achievement:GetRequiredForIds()` is non-empty; one line per id except the achievement itself.
- **Default:** attached at file load to the last own section, Go to (`GetLastSection`)
- **Lifetime:** static
- **Writers:** file load
- **Readers:** Go to section (FEAT-086)
- **Flags:** none
- **Notes:** each relies on file order: a section file loaded between Go to and these would capture them (`Features/RightClickMenu/Files.xml:9`).

### FEAT-096 Section module state (firstAchievement, getFactionName, requiredForIds)
- **Category:** RUNTIME
- **Location:** `Features/RightClickMenu/PartOfAChain.lua:5-10,12,20-22`, `Features/RightClickMenu/RequiredFor.lua:5-9`
- **Clients:** Retail, Classic
- **Shape:** file-level values carried from `CheckAdd` to `Add`: `firstAchievement` (the chain's first achievement object), `getFactionName` (a lazily made `EnumUtil.GenerateNameTranslation(KrowiAF.Enum.Faction)`), `requiredForIds` (array of ids).
- **Default:** nil
- **Lifetime:** session; overwritten by every `CheckAdd`
- **Writers:** `section:CheckAdd` of each
- **Readers:** `section:Add` of each, `AddPartOfAChainAchievement`
- **Flags:** none
- **Notes:** `PartOfAChain.CheckAdd` indexes `firstAchievement.NextAchievements` without a nil check (`Features/RightClickMenu/PartOfAChain.lua:8-9`); a first chain id the addon has no data for would error.

### FEAT-097 addon.Gui.RightClickMenu.Enum
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/RightClickMenu.lua:12-14`
- **Clients:** Retail, Classic
- **Shape:** `{ WowheadTab = { None = 1, CriteriaOf = 2, Guides = 3, News = 4, Comments = 5, Screenshots = 6 } }`, the numbers the Open on Tab dropdown saves.
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Features/RightClickMenu/Options.lua:12`, `Features/RightClickMenu/WowheadLink.lua:6`
- **Flags:** none
- **Notes:** none

### FEAT-098 rightClickMenu.enabled (Right-click menu switch)
- **Category:** SETTING
- **Location:** `Features/RightClickMenu/RightClickMenu.lua:26-31`, declared by `Features.lua:88-90`
- **Clients:** Retail, Classic
- **Shape:** boolean, after a reload
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** registry switch row (`Features.lua:462`)
- **Readers:** `IsOn` (`Features.lua:74-76`), `Tests/Features.lua:33`
- **Flags:** none
- **Notes:** off: no opener is set, so right click, the menu button, objectives rows, Pop Out rows and the chat-link tooltip open nothing (`Slots.lua:190-195`); Pop Out and Preview Reward entries then never show. Renamed from `Features.RightClickMenu` (`Settings/Renames.lua:120`).
- **See also:** ROOT-051

### FEAT-099 Right-click menu slot registrations (opener and row part)
- **Category:** RUNTIME
- **Location:** `Features/RightClickMenu/RightClickMenu.lua:17-24`
- **Clients:** Retail, Classic
- **Shape:** `addon.Slots.RowParts` entry `{ Order = 10, OnLoad = feature.AddRowButton }` and the menu opener `addon.Slots.AchievementMenu.Opener = function(caller, achievement)`.
- **Default:** set in Start, opener last
- **Lifetime:** session
- **Writers:** `Start` (`Slots.lua:110-112,185-188`)
- **Readers:** `slots.RowParts.Load` (`Slots.lua:114-118`), `slots.AchievementMenu.Open` (`Slots.lua:190-195`), callers `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:167`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:21`, `Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua:46`, `Features/PopOut/AchievementPopoutMixin.lua:89`
- **Flags:** none
- **Notes:** none

### FEAT-100 feature.RowButtonArt
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/RowButton.lua:8-16`
- **Clients:** Retail interface: `Interface\Buttons\QuestTrackerButtons` coords; other clients: `UI-Panel-QuestHideButton` and `UI-Panel-MinimizeButton-Highlight` (`Features/RightClickMenu/RowButton.lua:8,12`)
- **Shape:** `{ Normal = {File, Coords}, Pushed = {File, Coords}, Highlight = {File, Coords?} }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `SetArt` (`Features/RightClickMenu/RowButton.lua:18-28`), `Tests/Menu.lua:152`
- **Flags:** none
- **Notes:** none

### FEAT-101 Row menu button ($parentRightClickMenuButton)
- **Category:** UI
- **Location:** `Features/RightClickMenu/RowButton.lua:33-44`, `Features/RightClickMenu/RowButton.xml:3-5`
- **Clients:** Retail, Classic
- **Shape:** a 15 x 15 button at the row's top right (-1, -1), template `KrowiAF_RightClickMenuButton_Template`, kept in `row.RightClickMenuButton`; a click opens the achievement's menu.
- **Default:** made only when the row is made and `rightClickMenu.showButtonOnAchievement` is on
- **Lifetime:** session (rows are pooled)
- **Writers:** `feature.AddRowButton`
- **Readers:** GW2_UI skin (`Plugins/GW2_UI/GW2_UI.lua:322-327`)
- **Flags:** none
- **Notes:** the Pop Out entry also recognises this button as its row (`Features/PopOut/AchievementPopout.lua:72-73`).

### FEAT-102 Transmog Sets section
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/TransmogSets.lua:2-62`
- **Clients:** Retail, Classic (shown for achievements with `TransmogSetIds`)
- **Shape:** `{ Order = 60, OpenJournal(id), Print(text) }` (exposed as `addon.Gui.RightClickMenu.TransmogSets` for the tests); a submenu with one line per set the player's class and faction can use, text `"<set name> (<set description>)"`. A click opens the set in BetterWardrobe's window when that plugin serves it, else in `WardrobeCollectionFrame` (loading `Blizzard_Collections` first), or prints `"<addon name>: "` and a pink `transmogset` link in chat when Open Collections Journal is off.
- **Default:** as defined
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `CreateMenu`, `Tests/Menu.lua:482`
- **Flags:** none
- **Notes:** `CheckAdd` only checks that the list exists (`Features/RightClickMenu/TransmogSets.lua:34-36`), so a list with no usable set shows an empty submenu. `menu:Close` is called only where it exists (`Features/RightClickMenu/TransmogSets.lua:54-56`).

### FEAT-103 Wowhead section and relatedTabs
- **Category:** STATIC
- **Location:** `Features/RightClickMenu/WowheadLink.lua:2-50`
- **Clients:** Retail, Classic; the path part is `wotlk/` on Wrath, `cata/` on Cata, `mop-classic/` on Mists, none on Retail (`Features/RightClickMenu/WowheadLink.lua:33-40`)
- **Shape:** `{ Order = 10 }`, always shown: one line "Wowhead" opening Krowi_PopupDialog's external-link box with `https://<locale.>wowhead.com/<expansion/>achievement=<id><#tab>`. `relatedTabs = { [None] = "", [CriteriaOf] = "#criteria-of", [Guides] = "#guides", [News] = "#news", [Comments] = "#comments", [Screenshots] = "#screenshots" }`.
- **Default:** as defined
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `CreateMenu`
- **Flags:** none
- **Notes:** uses `LibStub("Krowi_PopupDialog_2").ShowExternalLink` (`Features/RightClickMenu/WowheadLink.lua:5,47`).

### FEAT-104 AchievementsTabFixes plugin registration
- **Category:** RUNTIME
- **Location:** `Plugins/AchievementsTabFixes.lua:2-3`
- **Clients:** Retail, Classic (Plugins/Files.xml loads everywhere, `Krowi_AchievementFilter.toc:37`); it acts on Retail only (`Plugins/AchievementsTabFixes.lua:52-54`)
- **Shape:** `KrowiAF.PluginsApi.Plugins.AchievementsTabFixes = { InjectOptions, Load }`
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `pluginsApi:RegisterPlugin` (`Api/PluginsApi.lua:5-7`)
- **Readers:** `InjectPluginOptions`, `LoadPlugins` (`Api/PluginsApi.lua:31-45`), called at ADDON_LOADED (`Krowi_AchievementFilter.lua:35,39`)
- **Flags:** none
- **Notes:** always registered: it serves Blizzard's own Achievements tab, not a third-party addon (its options group's "loaded" check is always true, `Plugins/AchievementsTabFixes.lua:35-37`).

### FEAT-105 plugins.achievementsTabFixes.renameExplorationDragonIslesCategory
- **Category:** SETTING
- **Location:** `Plugins/AchievementsTabFixes.lua:29`, row `Plugins/AchievementsTabFixes.lua:39-48`
- **Clients:** row hidden except on Retail (`Plugins/AchievementsTabFixes.lua:47`)
- **Shape:** boolean; described as renaming Blizzard's Exploration > Dragon Isles category to Dragonflight, reload required
- **Default:** true (`Plugins/AchievementsTabFixes.lua:29`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** the row's `set` (`Plugins/AchievementsTabFixes.lua:43-46`)
- **Readers:** not found (no `addon.Settings.Get` of this key in the tree)
- **Flags:** LEAK (saved, never read: the rename always runs on Retail whatever the value, FEAT-106)
- **Notes:** setting it, on or off, runs the rename at once (`Plugins/AchievementsTabFixes.lua:45`). Renamed from `Plugins.AchievementsTabFixes.RenameExplorationDragonIslesCategory` (`Settings/Renames.lua:123`).

### FEAT-106 addon.Data.LoadBlizzardTabAchievements replacement
- **Category:** EXTERNAL
- **Location:** `Plugins/AchievementsTabFixes.lua:13-26`, `Plugins/AchievementsTabFixes.lua:51-61`
- **Clients:** Retail only (`Plugins/AchievementsTabFixes.lua:52`)
- **Shape:** replaces the addon's own `addon.Data.LoadBlizzardTabAchievements` (defined `Data/Data.lua:329`) with a wrapper that calls it and then sets the `Name` of the category titled `GetCategoryInfoTitle(15465)` under the category titled `GetCategoryInfoTitle(97)` in `addon.Tabs["Achievements"].Categories` to `GetCategoryInfoTitle(15455)`.
- **Default:** installed at ADDON_LOADED (plugin Load)
- **Lifetime:** session
- **Writers:** `atf:Load`
- **Readers:** the end-of-load task list, which reads the function at PLAYER_LOGIN (`Data/Data.lua:178`)
- **Flags:** none
- **Notes:** the category object's name is changed in memory only.

### FEAT-107 BetterWardrobe plugin
- **Category:** EXTERNAL
- **Location:** `Plugins/BetterWardrobe.lua:2-32`
- **Clients:** Retail, Classic (acts only while `BetterWardrobe` is loaded)
- **Shape:** `KrowiAF.PluginsApi.Plugins.BetterWardrobe = { OpenTransmogLink(link), InjectOptions }`. `OpenTransmogLink` calls `BetterWardrobeCollectionFrame:OpenTransmogLink(link)` twice and returns true when BetterWardrobe and its frame exist. Options: an information group only.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`
- **Readers:** Transmog Sets section (`Features/RightClickMenu/TransmogSets.lua:18-21`), `InjectPluginOptions`
- **Flags:** none
- **Notes:** the double call is deliberate (comment `Plugins/BetterWardrobe.lua:12-13`). Stores nothing.

### FEAT-108 EllesmereUI plugin registration and gate
- **Category:** RUNTIME
- **Location:** `Plugins/EllesmereUI.lua:11-16`, `Plugins/EllesmereUI.lua:199-210`
- **Clients:** Retail interface only (`IsLoaded` needs `addon.Util.IsModern`, `Plugins/EllesmereUI.lua:15`)
- **Shape:** `KrowiAF.PluginsApi.Plugins.EllesmereUI = { AddPart, GetPixelSeam, InjectOptions, Load }`; the skin applies only while EllesmereUI's per-window style for `"achievements"` is not `"off"` (`EllesmereUI.GetBlizzWindowStyle`, checked inside the RegisterSkin callback at PLAYER_LOGIN).
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`
- **Readers:** `PluginsApi`, the parts (`Plugins/EllesmereUI/EventReminders.lua:9`, `Plugins/EllesmereUI/PopOut.lua:18`)
- **Flags:** none
- **Notes:** none

### FEAT-109 EllesmereUI art key lists and palette
- **Category:** STATIC
- **Location:** `Plugins/EllesmereUI.lua:21-47`, `Plugins/EllesmereUI.lua:57-60`, `Plugins/EllesmereUI.lua:148`, `Plugins/EllesmereUI.lua:202`
- **Clients:** Retail interface only
- **Shape:** `achievementArtKeys` (13 row texture keys faded), `progressBorderKeys` (9 bar border keys), colours `mutedMissing {0.5, 0.13, 0.13}`, `neutralMissing {0.34, 0.34, 0.34}`, `mutedFuture {0.6, 0.38, 0.12}`, `completedCriteria {0.4, 0.85, 0.5}`, `blizzardTabIndices {1, 2, 3}`, `achievementWindowKey "achievements"`.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** skin functions in `Plugins/EllesmereUI.lua`
- **Flags:** none
- **Notes:** none

### FEAT-110 earnedFill
- **Category:** RUNTIME
- **Location:** `Plugins/EllesmereUI.lua:71`, `Plugins/EllesmereUI.lua:75-91`
- **Clients:** Retail interface only
- **Shape:** `{ R, G, B }`, one table shared by every summary/tooltip bar's earned colour, rewritten in place by the shim.
- **Default:** `{ R = 0.16, G = 0.46, B = 0.3 }`
- **Lifetime:** session
- **Writers:** the `SetStatusBarColor` shim (`Plugins/EllesmereUI.lua:80`)
- **Readers:** `Krowi_ProgressBarMixin` through `SetColors` (`Plugins/EllesmereUI.lua:81`)
- **Flags:** none
- **Notes:** the last bar painted sets the colour for all bars sharing it.

### FEAT-111 EllesmereUI skin state (skin, hooksInstalled, lastTabsOrder, relayoutingTabRow, parts)
- **Category:** RUNTIME
- **Location:** `Plugins/EllesmereUI.lua:18-19,212-213,780-788`
- **Clients:** Retail interface only
- **Shape:** `skin` (EllesmereUI's `S` primitives once its callback ran), `hooksInstalled` (boolean), `lastTabsOrder` (the last tab-order table passed to the tab layout), `relayoutingTabRow` (re-entry guard), `parts` (array of `{Install(GetSkin), Apply(GetSkin)}` from the feature skin files).
- **Default:** nil / `{}`
- **Lifetime:** session
- **Writers:** `compatibility:Load` callback (`Plugins/EllesmereUI.lua:946`), `InstallHooks` (`Plugins/EllesmereUI.lua:841`), `RelayoutTabRow` (`Plugins/EllesmereUI.lua:219-220,264`), `compatibility.AddPart` (`Plugins/EllesmereUI.lua:786-788`)
- **Readers:** every skin function; `ApplyVisuals` and `InstallHooks` run the parts (`Plugins/EllesmereUI.lua:826-828,880-882`)
- **Flags:** none
- **Notes:** none

### FEAT-112 progressBarPanels and border covers
- **Category:** UI
- **Location:** `Plugins/EllesmereUI.lua:276-290`, `Plugins/EllesmereUI.lua:339-347`, `Plugins/EllesmereUI.lua:676-679`
- **Clients:** Retail interface only
- **Shape:** weak-keyed `{ [progressBar] = panel frame }` overlays; a child frame `button.KAF_EUIBorderCover` on each achievement row; flag `KrowiAF_TextFrame.KAF_EUISkinned`.
- **Default:** made on first skin
- **Lifetime:** session
- **Writers:** `GetProgressBarPanel`, `GetButtonBorderCover`, `SkinTextFrame`
- **Readers:** same
- **Flags:** none
- **Notes:** fields are written on the addon's own frames.

### FEAT-113 EllesmereUI hooks and replacements
- **Category:** EXTERNAL
- **Location:** `Plugins/EllesmereUI.lua:837-883`, `Plugins/EllesmereUI.lua:932-952`, `Plugins/EllesmereUI.lua:75-91`
- **Clients:** Retail interface only
- **Shape:** `EllesmereUI.RegisterSkin("Krowi_AchievementFilter", fn)` (`Plugins/EllesmereUI.lua:937`) and `skin.OnLooksChanged(ApplyVisuals)` (`Plugins/EllesmereUI.lua:949`). `hooksecurefunc` on the addon's own: `addon.Gui.AchievementFrameTabButtonFactory.GetNew` (`:847`), `addon.Gui.LoadWithBlizzard_AchievementUI` (`:848`), `KrowiAF_AchievementButtonMixin.Update` (`:852`) and `.OnShow` (`:855`), `KrowiAF_CategoryButtonMixin.SetCategory` (`:856`), `KrowiAF_AchievementsObjectivesMixin.GetTextCriteria` (`Plugins/EllesmereUI.lua:402`), `.GetMeta` (`Plugins/EllesmereUI.lua:409`), `.GetProgressBar` (`Plugins/EllesmereUI.lua:415`) (these three in `InstallObjectivesFontHooks`, `Plugins/EllesmereUI.lua:399-421`, called from `InstallHooks` at `Plugins/EllesmereUI.lua:858`; they set the criteria fonts when a row is fetched), `.DisplayCriteria` (`:859`), `Krowi_ProgressBarMixin.UpdateTextures` (`:860-864`), the tooltip bar's `UpdateTextures` (`:866-869`), `KrowiAF_AchievementsFrameMixin.ForceUpdate` (`:874`), `KrowiAF_CategoriesFrameMixin.Update` (`:875`), `KrowiAF_AchievementsFrameLightMixin.Update` (`:876`), `addon.Gui.TextFrame.Get` (`:878`); all lines in `Plugins/EllesmereUI.lua`. Replaced: `addon.Gui.UpdateTabsLayout = RelayoutTabRow` (`Plugins/EllesmereUI.lua:851`); a `SetStatusBarColor` method added to the addon's summary and tooltip bars (`Plugins/EllesmereUI.lua:79`). Repositions Blizzard frames `AchievementFrameCategories` and, on layouts without `HeaderDetails`, `AchievementFrameFilterDropdown` (`Plugins/EllesmereUI.lua:658-672`); seats `AchievementFrameTab1..3` and the addon tabs (`Plugins/EllesmereUI.lua:190-265`).
- **Default:** installed once at the RegisterSkin callback
- **Lifetime:** session
- **Writers:** `InstallHooks`, `compatibility:Load`
- **Readers:** the game
- **Flags:** none
- **Notes:** `Krowi_ProgressBarMixin` is a library's (Krowi_ProgressBar) mixin, so the hook reaches every bar made from it.

### FEAT-114 EllesmereUI options information rows and greyed layout options
- **Category:** UI
- **Location:** `Plugins/EllesmereUI.lua:885-930`
- **Clients:** Retail interface only (row hidden elsewhere, `Plugins/EllesmereUI.lua:906`)
- **Shape:** a plugin options group "EllesmereUI" with one read-only toggle "Skin Achievements" showing `skin.IsEnabled()`. While the skin is on it greys out the layout options `Header.CalendarButton.OffsetX/OffsetY` and the tab `Spacing` slider, adding an explanatory description to each group (`EllesmereUIComment`).
- **Default:** as declared
- **Lifetime:** session (writes `disabled = true` into the options table)
- **Writers:** `compatibility:InjectOptions`, `DisableOptions`
- **Readers:** options window
- **Flags:** none
- **Notes:** the comment says "pop-up location options" (`Plugins/EllesmereUI.lua:909-910`) but the code greys the calendar button offsets and tab spacing.

### FEAT-115 EllesmereUI Event reminders part
- **Category:** EXTERNAL
- **Location:** `Plugins/EllesmereUI/EventReminders.lua:9-140`
- **Clients:** Retail interface only; only while the EventReminders feature is started (`Plugins/EllesmereUI/EventReminders.lua:131-133`)
- **Shape:** `GetSkin` (RUNTIME reference); `hooksecurefunc` on `addon.Gui.EventReminderAlertSystem.SetUpAlert`, `addon.Gui.EventReminderSideButtonSystem.Refresh`, `addon.EventReminders.Timeline.LoadButton`; skins the toasts (pcall-protected), re-anchors the shown `KrowiAF_AchievementFrameSideButton<n>` buttons, and the timeline button (flag `button.HasEllesmereUiSkin`).
- **Default:** installed with the plugin's hooks
- **Lifetime:** session
- **Writers:** `compatibility.AddPart` Install
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### FEAT-116 EllesmereUI Pop Out part
- **Category:** EXTERNAL
- **Location:** `Plugins/EllesmereUI/PopOut.lua:8-37`
- **Clients:** Retail interface only; only while Pop Out is started
- **Shape:** `hooksecurefunc(addon.Gui.AchievementPopout, "Open", ...)` skinning the Pop Out's close and resize buttons; `Apply` skins every open Pop Out.
- **Default:** installed with the plugin's hooks
- **Lifetime:** session
- **Writers:** `AddPart`
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### FEAT-117 ElvUI plugin registration and PLAYER_LOGIN
- **Category:** EXTERNAL
- **Location:** `Plugins/ElvUI.lua:5-11`, `Plugins/ElvUI.lua:597-605`
- **Clients:** Retail, Classic (acts while the global `ElvUI` exists)
- **Shape:** `KrowiAF.PluginsApi.Plugins.ElvUI = { AddPart, OnEvent, InjectOptions, Load }`; registers `PLAYER_LOGIN` on the shared plugin event frame (`Api/PluginsApi.lua:9-21`), where it skins `KrowiAF_FloatingAchievementTooltip` when ElvUI's tooltip skin is on.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`, `RegisterEvent`
- **Readers:** `PluginsApi`
- **Flags:** none
- **Notes:** the shared event frame calls every plugin's `OnEvent` for every registered event (`Api/PluginsApi.lua:10-16`).

### FEAT-118 ElvUI doSkin, engine, skins, tooltip, parts
- **Category:** RUNTIME
- **Location:** `Plugins/ElvUI.lua:13`, `Plugins/ElvUI.lua:585-589`, `Plugins/ElvUI.lua:652-673`
- **Clients:** Retail, Classic
- **Shape:** `doSkin = { Achievements, MiscFrames, Tooltip, Tutorials, AlertFrames, Calendar, NoParchment, Options, SmallerWorldMap }` read from ElvUI's private skin settings at Load; `engine`, `skins`, `tooltip` ElvUI module references; `parts` array of `{Install(context)}`.
- **Default:** `doSkin = {}` at Load (`Plugins/ElvUI.lua:653`)
- **Lifetime:** session
- **Writers:** `elv:Load`, `elv.AddPart`
- **Readers:** skin functions, info rows (FEAT-122), parts (`Plugins/ElvUI/EventReminders.lua:104-118`)
- **Flags:** UNCLEAR (Hypothesis: `NoParchment` is `enable and calendar and parchmentRemoverEnable` (`Plugins/ElvUI.lua:671`) where the achievement skin was meant: as written, the parchment is removed from the achievement frames only while ElvUI's calendar skin is on)
- **Notes:** `SmallerWorldMap` is only set on Wrath (`Plugins/ElvUI.lua:673`).

### FEAT-119 ElvUI colour tables
- **Category:** STATIC
- **Location:** `Plugins/ElvUI.lua:76-94`
- **Clients:** Retail, Classic
- **Shape:** row backdrop colours by obtainable state: Past red `{0.3, 0, 0, 0.8}`, Current green `{0, 0.3, 0, 0.8}`, Future yellow `{0.3, 0.3, 0, 0.8}`, account-wide blue `{0.1, 0.2, 0.3, 0.8}`, else ElvUI's `backdropfadecolor`.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `SetAchievementButtonColor` (`Plugins/ElvUI.lua:96-123`)
- **Flags:** none
- **Notes:** none

### FEAT-120 ElvUI hooks and replacements
- **Category:** EXTERNAL
- **Location:** `Plugins/ElvUI.lua:16-579`, `Plugins/ElvUI.lua:675-684`
- **Clients:** Retail, Classic; world map hook Wrath only (`Plugins/ElvUI.lua:679-684`)
- **Shape:** `hooksecurefunc` on: `addon.Gui.LoadWithBlizzard_AchievementUI`, which runs the whole skin (`Plugins/ElvUI.lua:675-677`); `KrowiAF_AchievementsFrame.ScrollBox.Update` (`Plugins/ElvUI.lua:195-197`); the summary and calendar side lists' `ScrollBox.Update` (`Plugins/ElvUI.lua:246-248`); `KrowiAF_AchievementsObjectives.DisplayCriteria` (`Plugins/ElvUI.lua:200-230`); each row's `Description.SetTextColor` (`Plugins/ElvUI.lua:151-155`); Blizzard's `AchievementFrame.Header.Points.SetText` (`Plugins/ElvUI.lua:415-421`); `addon.Gui.TextFrame.Get` (`Plugins/ElvUI.lua:455-470`); `KrowiAF_AchievementCalendarFrame.SetToday` (`Plugins/ElvUI.lua:540-542`); ElvUI's `WorldMap.SetSmallWorldMap`, which sets `addon.Gui.WorldMapButton` strata TOOLTIP, Wrath only (`Plugins/ElvUI.lua:679-684`). `HookScript` OnEnter/OnLeave on each row (`Plugins/ElvUI.lua:141-142`). ScrollView `OnAcquiredFrame` callbacks on the categories list (`Plugins/ElvUI.lua:49`) and search results (`Plugins/ElvUI.lua:407`). Replaced: `KrowiAF_SummaryFrame.GetStatusBar` (`Plugins/ElvUI.lua:309-317`). Moves Blizzard frames: `AchievementFrame.Header.PointBorder` and `Points` (`Plugins/ElvUI.lua:416-420`), `AchievementFrameHeaderLeftDDLInset` alpha 0 on Classic (`Plugins/ElvUI.lua:422-424`), `AchievementFrameCategories` (`Plugins/ElvUI.lua:439`), on Classic `AchievementFrameCloseButton` and `AchievementFrame.backdrop` (`Plugins/ElvUI.lua:441-445`), else `AchievementFrame.SearchBox` (`Plugins/ElvUI.lua:447,363-364`), `AchievementFrameFilterDropdown` (`Plugins/ElvUI.lua:449-451`). Tabs get ElvUI's tab skin and +2 frame level (`Plugins/ElvUI.lua:16-23`).
- **Default:** installed at plugin Load (ADDON_LOADED)
- **Lifetime:** session
- **Writers:** `elv:Load`, `SkinAll`
- **Readers:** the game
- **Flags:** none
- **Notes:** flags `button.IsSkinned`, `statusBar.IsSkinned`, `KrowiAF_TextFrame.IsSkinned` mark skinned frames. The calendar button shows today's day of month as text (`Plugins/ElvUI.lua:482-483`), set once.

### FEAT-121 ElvUI Event reminders part
- **Category:** EXTERNAL
- **Location:** `Plugins/ElvUI/EventReminders.lua:8-120`
- **Clients:** Retail, Classic; only while EventReminders is started
- **Shape:** `engine` (RUNTIME reference); `hooksecurefunc` on `SetUpAlert` (when ElvUI's alert skin is on), `EventReminderSideButtonSystem.Refresh` and `Timeline.LoadButton` (when the achievement skin is on); per toast a `hooksecurefunc(frame, "SetAlpha", ForceAlpha)` that forces alpha 1 (flag `frame.hooked`); side buttons anchored to `AchievementFrame` right side (y 6 on Retail interface, 13 elsewhere) and stacked; timeline button beside the calendar button (flag `HasElvUiSkin`).
- **Default:** installed at the end of the plugin's Load
- **Lifetime:** session
- **Writers:** `AddPart` Install
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### FEAT-122 ElvUI options information rows and greyed layout options
- **Category:** UI
- **Location:** `Plugins/ElvUI.lua:607-650`
- **Clients:** Retail, Classic
- **Shape:** a plugin group "ElvUI" with nine read-only toggles mirroring `doSkin` (Skin Achievements, Misc Frames, Tooltip, Tutorials, Alert Frames, Calendar, Remove Parchment, Ace3, Fix World Map Button). With the achievement skin on, it greys `Header.CalendarButton.OffsetX/OffsetY` and adds a description `ElvUIComment`.
- **Default:** as declared
- **Lifetime:** session
- **Writers:** `elv:InjectOptions`, `DisableOptions`
- **Readers:** options window
- **Flags:** none
- **Notes:** the comment speaks of "pop-up location options" (`Plugins/ElvUI.lua:639`) while the code greys the calendar button offsets.

### FEAT-123 GW2_UI Event reminders part
- **Category:** EXTERNAL
- **Location:** `Plugins/GW2_UI/EventReminders.lua:8-122`
- **Clients:** Retail interface only (the GW2_UI plugin's gate); only while EventReminders is started
- **Shape:** `hooksecurefunc` on `SetUpAlert` (alert skin on), `EventReminderSideButtonSystem.Refresh` and `Timeline.LoadButton` (achievement skin on); per toast `hooksecurefunc(frame, "SetAlpha", GW2_ADDON.ForceAlpha)` (flag `frame.hooked`), a GW2 backdrop and icon border; side buttons stacked right of `AchievementFrame`; timeline button 28 x 28 left of the calendar button (flag `HasGw2UiSkin`).
- **Default:** installed at the end of the plugin's Load
- **Lifetime:** session
- **Writers:** `AddPart` Install
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### FEAT-124 GW2_UI plugin registration, version gate and PLAYER_LOGIN
- **Category:** EXTERNAL
- **Location:** `Plugins/GW2_UI/GW2_UI.lua:5-39`, `Plugins/GW2_UI/GW2_UI.lua:994-1002`
- **Clients:** Retail interface only (`Plugins/GW2_UI/GW2_UI.lua:16-18`)
- **Shape:** `KrowiAF.PluginsApi.Plugins.GW2_UI = { AddPart, OnEvent, InjectOptions, Load }`; registers `PLAYER_LOGIN` (skins `KrowiAF_FloatingAchievementTooltip` when GW2's tooltips are on). `IsLoaded` needs `GW2_ADDON`, the addon loaded, and its version `@project-version@` or above 6.6.1 compared part by part.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`, `RegisterEvent`
- **Readers:** `PluginsApi`
- **Flags:** none
- **Notes:** a version equal to 6.6.1 leaves the loop and returns nil, so exactly 6.6.1 counts as unsupported though the options say "at least" 6.6.1 (`Plugins/GW2_UI/GW2_UI.lua:26-39,1029`).

### FEAT-125 GW2_UI doSkin and parts
- **Category:** RUNTIME
- **Location:** `Plugins/GW2_UI/GW2_UI.lua:41`, `Plugins/GW2_UI/GW2_UI.lua:968-972`, `Plugins/GW2_UI/GW2_UI.lua:1069-1080`
- **Clients:** Retail interface only
- **Shape:** `doSkin = { Achievements, DropDown, PopUpNotifications, Tooltip, AlertFrames }` from `GW2_ADDON.GetSetting` (`ACHIEVEMENT_SKIN_ENABLED`, `DROPDOWN_SKIN_ENABLED`, `STATICPOPUP_SKIN_ENABLED`, `TOOLTIPS_ENABLED`, `ALERTFRAME_SKIN_ENABLED`); `parts` array.
- **Default:** `{}` at Load
- **Lifetime:** session
- **Writers:** `gw2.Load`, `gw2.AddPart`
- **Readers:** `SkinAll`, info rows (FEAT-128), parts
- **Flags:** none
- **Notes:** none

### FEAT-126 GW2_UI hooks, replacements and Blizzard frame changes
- **Category:** EXTERNAL
- **Location:** `Plugins/GW2_UI/GW2_UI.lua:82-962`, `Plugins/GW2_UI/GW2_UI.lua:1082-1094`
- **Clients:** Retail interface only
- **Shape:** all lines in `Plugins/GW2_UI/GW2_UI.lua`. `hooksecurefunc` on the addon's: `addon.Gui.LoadWithBlizzard_AchievementUI`, which runs the skin (`:1082-1084`); `addon.Gui.AchievementButtonExtraIconFactory.GetNew`, re-anchoring row extra icons from the row's top left (`:1086-1094`); `AchievementFrameTabButtonFactory.AchievementFrame_UpdateTabs`, installed once per addon tab inside the loop (`:111-119`); `addon.Gui.ToggleAchievementFrame` (`:935-940`); each row's `Description.SetTextColor` (`:366-370`), `Reward.Hide` and `Reward.Show` (`:379-384`), `Collapse` and `Expand` (`:475-476`); `KrowiAF_AchievementsObjectives.GetTextCriteria`, `GetProgressBar`, `GetMeta` (`:632-642`). On Blizzard globals: `PanelTemplates_UpdateTabs` (`:125`), `AchievementFrame_DisplayComparison` (`:128`), `AchievementFrame_ToggleAchievementFrame` (`:131`), `AchievementFrame_RefreshView` or else `AchievementFrame_ToggleView` (`:884-888`), `AchievementFrame_UpdateTabs` (`:889`), `AchievementFrame.Header.Points.SetText` (`:883`). `HookScript`: Blizzard's `AchievementFrame` OnShow (`:134-136`), category rows OnEnter (`:168-170`), achievement rows OnEnter (`:471-473`), `KrowiAF_AchievementsFrame` OnShow (`:620-624`), `KrowiAF_SummaryFrame` OnShow (`:751-755`), the filter button OnShow and OnHide toggling `GW2_ADDON.AchievementFrameFilterDropDownDummy` (`:812-822`). ScrollView callbacks on the categories (`:230-232`), achievements (`:628-629`) and light lists (`:671-673`). `SetScript("OnShow", empty)` on every tab in `addon.Gui.Tabs` (`:108-109`). Replaced: `addon.Gui.UpdateTabsLayout`, vertical tabs on `AchivementFrameLeftPanel` (`:82-92,123`); `KrowiAF_AchievementsObjectives.DisplayCriteria` (`:644-650`) and `.DisplayProgressiveAchievement` (`:652-658`); `KrowiAF_SummaryFrame.GetStatusBar` (`:772-780`) and `.GetAndAlignStatusBar` (`:781-796`). Writes into another addon's table `GW2_ADDON.AchievementFrameSkinFunction.AchievementBackgroundTextures.red` (`:942`). Moves Blizzard's `AchievementFrame.Header.Points` (`:873-880`) and `AchievementFrameFilterDropdown` with its backdrop (`:891-900`).
- **Default:** installed at plugin Load and at the achievement UI load
- **Lifetime:** session
- **Writers:** `gw2.Load`, `SkinAll`
- **Readers:** the game
- **Flags:** none
- **Notes:** many textures are created with global names (`"icon"`, `"bg"`, `"cBackground"`, `"trackBackground"`, `"rewardIcon"`, `"completeFlare"`, `"fBackground"`, `"bottomBar"`, `"completedBackground"`, `Plugins/GW2_UI/GW2_UI.lua:103,150,330-443`), so each new one overwrites the same `_G` name. Row fields added: `cBackground`, `trackBackground`, `gwBackdrop`, `rewardIcon`, `completeFlare`, `fBackground`, `bottomBar`, `completedBackground`, `CollapsedHeight` 125 (x 0.712 compact), `MinExpandedHeight` 95, `hasSkinnedHighlight`; tab fields `skinned`, `icon`. The points display reads `window.pointsFormat` (`Plugins/GW2_UI/GW2_UI.lua:874`).

### FEAT-127 GW2_UI media path
- **Category:** STATIC
- **Location:** `Plugins/GW2_UI/GW2_UI.lua:486`, `Plugins/GW2_UI/GW2_UI.lua:942`
- **Clients:** Retail interface only
- **Shape:** `"Interface/AddOns/Krowi_AchievementFilter/Plugins/GW2_UI/"`, home of the addon's own textures `GW2_UI-achievementcompletebggreen`, `-yellow`, `-orange`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `SetAchievement` (`Plugins/GW2_UI/GW2_UI.lua:511-513`), `ReskinGw2Ui`
- **Flags:** none
- **Notes:** a row's background shows red (past), green (current), yellow (future), GW2's own for account-wide, else orange (`Plugins/GW2_UI/GW2_UI.lua:505-520`).

### FEAT-128 GW2_UI options information rows and greyed layout options
- **Category:** UI
- **Location:** `Plugins/GW2_UI/GW2_UI.lua:1004-1067`
- **Clients:** Retail interface only
- **Shape:** a plugin group "GW2_UI": an "unsupported version" description (hidden while supported or GW2_UI absent), section descriptions and five read-only toggles (Skin Achievements, DropDown, Popup Notifications, Alert Frames, Tooltip). With GW2's `ALERTFRAME_ENABLED` and the achievement skin on, it greys `Header.CalendarButton.OffsetX/OffsetY` and adds a description under the key `ElvUIComment`.
- **Default:** as declared
- **Lifetime:** session
- **Writers:** `gw2.InjectOptions`, `DisableOptions`
- **Readers:** options window
- **Flags:** none
- **Notes:** the calendar offsets are greyed only while GW2's alert frames are on, though the calendar button is moved by the achievement skin alone (`Plugins/GW2_UI/GW2_UI.lua:1053-1066,918-931`).

### FEAT-129 InstanceAchievementTracker plugin
- **Category:** EXTERNAL
- **Location:** `Plugins/InstanceAchievementTracker.lua:2-43`
- **Clients:** Retail, Classic (acts while the addon is loaded at version "3.18.0" or above, with `IAT_HasAchievement` and `IAT_DisplayAchievement`)
- **Shape:** `KrowiAF.PluginsApi.Plugins.InstanceAchievementTracker = { InjectOptions, AddAchievementRightClickMenuItems }`; adds an "IAT Tactics" line at the end of the right-click menu for achievements IAT knows, calling `IAT_DisplayAchievement(id)`.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`
- **Readers:** `achievementMenu:CreateMenu` through `PluginsApi:AddAchievementRightClickMenuItems` (`Features/RightClickMenu/AchievementMenu.lua:63`)
- **Flags:** none
- **Notes:** the version test compares strings (`Plugins/InstanceAchievementTracker.lua:7`), so "3.9.0" passes and "10.0.0" fails. The line is added whatever the right-click menu's own state, but no menu opens while the right-click menu feature is off.

### FEAT-130 plugins.instanceAchievementTracker.addToRightClickMenu (Add To Right Click Menu)
- **Category:** SETTING
- **Location:** `Plugins/InstanceAchievementTracker.lua:13`, row `Plugins/InstanceAchievementTracker.lua:23-28`
- **Clients:** Retail, Classic; greyed while IAT is not loaded
- **Shape:** boolean
- **Default:** true (`Plugins/InstanceAchievementTracker.lua:13`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** toggle row through `addon.Settings.Row`
- **Readers:** `iat:AddAchievementRightClickMenuItems` (`Plugins/InstanceAchievementTracker.lua:33`)
- **Flags:** none
- **Notes:** renamed from `Plugins.InstanceAchievementTracker.AddToRightClickMenu` (`Settings/Renames.lua:124`).

### FEAT-131 ZygorGuidesViewer plugin registration and ADDON_LOADED
- **Category:** EXTERNAL
- **Location:** `Plugins/ZygorGuidesViewer.lua:2-4`, `Plugins/ZygorGuidesViewer.lua:72-93`
- **Clients:** Retail, Classic; served only by Retail's Zygor with its achievement module (`zgv.IsServed`, `Plugins/ZygorGuidesViewer.lua:56-58`)
- **Shape:** `KrowiAF.PluginsApi.Plugins.ZygorGuidesViewer = { IsServed, OnEvent, LoadWithBlizzard_AchievementUI, InjectOptions }`; registers `ADDON_LOADED` (reacts to `ZygorGuidesViewer`); options: information group only.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `RegisterPlugin`, `RegisterEvent`
- **Readers:** `PluginsApi`, `Tests/Plugins.lua:193`
- **Flags:** none
- **Notes:** none

### FEAT-132 Zygor isSetUp and list hook
- **Category:** EXTERNAL
- **Location:** `Plugins/ZygorGuidesViewer.lua:10-70`
- **Clients:** Retail (where served)
- **Shape:** `isSetUp` (RUNTIME boolean); `hooksecurefunc(KrowiAF_AchievementsFrame.ScrollBox, "Update", ScheduleUpdate)`, which schedules through Zygor's `ZGV:ScheduleTimer(..., 0.0001)` a pass that calls `ZGV.Achievement:IconSetup()`, releases Zygor's `ZGV.SearchIconPool` and puts one Zygor icon on each shown row with a guide (`ZGV.Achievement.AvailGuides[id]`), top right; a click loads the guide into Zygor's tab and shows Zygor.
- **Default:** set up once both the achievement list and Zygor exist (`Plugins/ZygorGuidesViewer.lua:63-70`)
- **Lifetime:** session
- **Writers:** `Setup`
- **Readers:** the game
- **Flags:** none
- **Notes:** the icons are Zygor's pooled frames reparented onto the addon's rows; `icon.tooltiptext` is set on them (`Plugins/ZygorGuidesViewer.lua:28`).

## Migrations

### FEAT-M01 Imported character: name and realm from the GUID
- **Location:** `Features/DataManager/Transfer.lua:125`, done in `savedData.PutImportedCharacter` (`SavedVariables/SavedData.lua:261-263`)
- **Trigger:** if-nil-then-set on import
- **What it does:** when the imported `Character` has no `Name` or `Realm`, splits the GUID on "-" and sets `Realm` to the second part and `Name` to the third. For a `Player-<server id>-<hex id>` GUID this gives the numeric server id as realm and the hex id as name, not a readable name.
- **Saved variable(s):** `KrowiAF_SavedData.CharacterList`
- **Runs:** on every successful import

### FEAT-M02 AchievementPopouts table creation
- **Location:** `Features/PopOut/AchievementPopout.lua:24-26`, done in the owner's `Table` (`SavedVariables/Owner.lua:107-122`)
- **Trigger:** if-nil-then-set
- **What it does:** `savedData.Table("AchievementPopouts")` makes `KrowiAF_SavedData` as `{}` when the variable is nil, then `AchievementPopouts` as `{}` when absent, and returns it.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every call of `SavedPopouts()` (open, move, close, Load)

### FEAT-M03 Pop Out entry creation on open
- **Location:** `Features/PopOut/AchievementPopout.lua:88-92`
- **Trigger:** if-nil-then-set
- **What it does:** with persistence on, writes `{}` for an achievement opened without a saved entry, so a later snap can save its parent.
- **Saved variable(s):** `KrowiAF_SavedData.AchievementPopouts`
- **Runs:** every Pop Out open

### FEAT-M04 Pop Out lifecycle log creation and cap
- **Removed:** at 19ea0037; the log is gone (FEAT-024); migration 4 deletes the saved key (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).

### FEAT-M05 PopoutHideDebug creation
- **Removed:** at 19ea0037; the hide record is gone (FEAT-028); migration 4 deletes the saved key (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).

### FEAT-M06 Cyclic SnappedParentId repair
- **Location:** `Features/PopOut/AchievementPopout.lua:256-275`
- **Trigger:** "fix" of old data
- **What it does:** walks each saved entry's `SnappedParentId` chain through the saved table; when it loops back on an id already seen, sets that entry's `SnappedParentId` to nil (logs a debug line).
- **Saved variable(s):** `KrowiAF_SavedData.AchievementPopouts`
- **Runs:** every login with persistence on and at least one saved Pop Out (after the data load)

### FEAT-M07 Imported character: registry id
- **Location:** `Features/DataManager/Transfer.lua:125`, done in `savedData.PutImportedCharacter` (`SavedVariables/SavedData.lua:256-260`) and `GiveId` (`SavedVariables/SavedData.lua:78-87`)
- **Trigger:** if-nil-then-set on import
- **What it does:** the decoded export entry replaces the GUID's record; its `Id` is set to the id the replaced record had, else nil, and a nil id is then given `NextCharacterId` (1 when that is nil), which is raised by one; the registry's lookups learn the new id. So a replace keeps the character's id (and with it its earned dates, progress and Watch List marks), and a new or deleted-then-imported character gets a new id.
- **Saved variable(s):** `KrowiAF_SavedData.CharacterList[guid].Id`, `KrowiAF_SavedData.NextCharacterId`
- **Runs:** on every successful import

## Suggestion candidates

### FEAT-C01 Importing over an existing character replaces it
- **Current behaviour:** a confirmed replace writes the export's list entry (keeping the character's registry id) but merges achievements: existing earned dates win and achievements or progress absent from the export stay; only a not-earned achievement in the export starts its progress over (FEAT-020, `Features/DataManager/Transfer.lua:125-143`, `SavedVariables/Achievements.lua:75,101-103`).
- **Proposed behaviour:** a replace first deletes the character's saved achievements and progress, then imports, so the result matches the export.
- **Why more intuitive for the player:** "Replace" in the dialog reads as replace; today an older export cannot undo newer data and a corrected export cannot fix a wrong date.
- **Impact on existing saved data:** none.
- **Risk:** a player who relied on importing a partial export to add to a character would lose the older data.

### FEAT-C02 Ticking a tooltip box on an ignored character
- **Current behaviour:** ticking any of the three tooltip boxes clears Ignore silently, the other two boxes stay unticked, and the deleted progress only returns after a login on that character; unticking Ignore itself ticks all three and, for the logged-in character, rebuilds the cache (FEAT-005 to FEAT-008, `Features/DataManager/Characters.lua:90-108`).
- **Proposed behaviour:** grey out the three boxes while Ignore is ticked, so Ignore is turned off only through its own box.
- **Why more intuitive for the player:** one click today changes two columns with different side effects.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### FEAT-C03 Pop Outs of a removed achievement and with persistence off
- **Current behaviour:** a saved Pop Out whose achievement the addon no longer has is skipped and kept for ever; with Reopen After Login off, saved Pop Outs stay in the file unused (FEAT-026, `Features/PopOut/AchievementPopout.lua:228-250`).
- **Proposed behaviour:** forget saved Pop Outs whose achievement is gone, and clear the saved list when the player turns Reopen After Login off.
- **Why more intuitive for the player:** turning the option back on months later would not reopen long-forgotten windows.
- **Impact on existing saved data:** old entries would be removed once.
- **Risk:** an entry skipped only because of a load-timing problem (the reason the code keeps it, comment `Features/PopOut/AchievementPopout.lua:247-248`) would be lost.

### FEAT-C04 Saved Pop Outs per character
- **Current behaviour:** open Pop Outs and the last Pop Out position are account-wide (FEAT-026, FEAT-027), so every character reopens the Pop Outs another character left open.
- **Proposed behaviour:** keep the open Pop Outs per character (the position may stay account-wide).
- **Why more intuitive for the player:** a Pop Out tracks one character's goal; an alt seeing the main's Pop Outs is surprising.
- **Impact on existing saved data:** the account list would be given to the first character that logs in, or dropped.
- **Risk:** a player who uses Pop Outs as an account-wide to-do list loses that on alts.

### FEAT-C05 Resizing the reward preview changes its Starting Width and Height
- **Current behaviour:** releasing the resize handle writes the size into the Starting Width/Height settings, unrounded and beyond the sliders' maximum (FEAT-070, FEAT-071, `Features/RewardPreview/WindowMixin.lua:16-21`).
- **Proposed behaviour:** either say on the setting that the last size is remembered, or clamp and round the saved size to the slider's range.
- **Why more intuitive for the player:** the slider can show a value outside its own limits.
- **Impact on existing saved data:** out-of-range saved sizes would be clamped once.
- **Risk:** a player who resized beyond 600 x 700 gets a smaller window.

### FEAT-C06 Rename Exploration > Dragon Isles option does nothing
- **Current behaviour:** the toggle is saved but never read; the rename always happens on Retail (FEAT-105, FEAT-106).
- **Proposed behaviour:** honour the toggle (no rename when off), or drop the option.
- **Why more intuitive for the player:** an option that changes nothing.
- **Impact on existing saved data:** none; a saved false would start to take effect.
- **Risk:** players who turned it off and got used to the renamed category would see Blizzard's name again.

### FEAT-C07 Transmog Sets entry without a usable set
- **Current behaviour:** the Transmog Sets submenu shows when the achievement has set ids even when none suits the character's class and faction, giving an empty submenu (FEAT-102, `Features/RightClickMenu/TransmogSets.lua:34-41`).
- **Proposed behaviour:** show the entry only when at least one set is usable.
- **Why more intuitive for the player:** no empty submenu.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### FEAT-C08 GW2_UI 6.6.1 treated as unsupported
- **Current behaviour:** the version check rejects exactly 6.6.1 while the options say at least 6.6.1 is required (FEAT-124).
- **Proposed behaviour:** accept 6.6.1 and later; compare IAT's version numerically too (FEAT-129).
- **Why more intuitive for the player:** the stated minimum works.
- **Impact on existing saved data:** none.
- **Risk:** none found.

## Files read
- `Features/DataManager/Characters.lua` full
- `Features/DataManager/DataManager.lua` full
- `Features/DataManager/Files.xml` full
- `Features/DataManager/Help.lua` full
- `Features/DataManager/Options.lua` full
- `Features/DataManager/Transfer.lua` full
- `Features/PopOut/AchievementPopout.lua` full
- `Features/PopOut/AchievementPopout.xml` full
- `Features/PopOut/AchievementPopoutMixin.lua` full
- `Features/PopOut/Files.xml` full
- `Features/PopOut/Help.lua` full
- `Features/PopOut/MenuEntry.lua` full
- `Features/PopOut/Modifier.lua` full
- `Features/PopOut/Options.lua` full
- `Features/PopOut/PopOut.lua` full
- `Features/PopOut/SnapFrame.xml` full
- `Features/PopOut/SnapFrameMixin.lua` full
- `Features/RewardPreview/Api.lua` full
- `Features/RewardPreview/Data.lua` full
- `Features/RewardPreview/Files.xml` full
- `Features/RewardPreview/Help.lua` full
- `Features/RewardPreview/MenuEntry.lua` full
- `Features/RewardPreview/Options.lua` full
- `Features/RewardPreview/RewardPreview.lua` full
- `Features/RewardPreview/RowIcon.lua` full
- `Features/RewardPreview/Window.lua` full
- `Features/RewardPreview/Window.xml` full
- `Features/RewardPreview/WindowMixin.lua` full
- `Features/RightClickMenu/AchievementMenu.lua` full
- `Features/RightClickMenu/Files.xml` full
- `Features/RightClickMenu/FirstCategory.lua` full
- `Features/RightClickMenu/GoTo.lua` full
- `Features/RightClickMenu/Help.lua` full
- `Features/RightClickMenu/More.lua` full
- `Features/RightClickMenu/Options.lua` full
- `Features/RightClickMenu/OtherFaction.lua` full
- `Features/RightClickMenu/OtherLocations.lua` full
- `Features/RightClickMenu/PartOfAChain.lua` full
- `Features/RightClickMenu/RequiredFor.lua` full
- `Features/RightClickMenu/RightClickMenu.lua` full
- `Features/RightClickMenu/RowButton.lua` full
- `Features/RightClickMenu/RowButton.xml` full
- `Features/RightClickMenu/TransmogSets.lua` full
- `Features/RightClickMenu/WowheadLink.lua` full
- `Plugins/AchievementsTabFixes.lua` full
- `Plugins/BetterWardrobe.lua` full
- `Plugins/EllesmereUI.lua` full
- `Plugins/EllesmereUI/EventReminders.lua` full
- `Plugins/EllesmereUI/PopOut.lua` full
- `Plugins/ElvUI.lua` full
- `Plugins/ElvUI/EventReminders.lua` full
- `Plugins/Files.xml` full
- `Plugins/GW2_UI/EventReminders.lua` full
- `Plugins/GW2_UI/GW2_UI.lua` full
- `Plugins/InstanceAchievementTracker.lua` full
- `Plugins/ZygorGuidesViewer.lua` full
- Outside the slice, for writers and readers: `Api/PluginsApi.lua` full, `Slots.lua` full, `Krowi_AchievementFilter.lua` full; at 19ea0037 `SavedVariables/SavedData.lua` full, `SavedVariables/Achievements.lua` full to line 322; parts of `SavedVariables/Owner.lua` (60-159), `Settings/Conversion.lua` (330-399), `Settings/Migrations.lua` (320-379), `Objects/Achievement.lua` (120-160), `Data/AchievementCache.lua` (80-99), `Gui/TextFrame/TextFrameMixin.lua` (45-59), `Data/SpecialCategoryAchievements.lua` (148-255, grep); parts of `Features.lua`, `Data/Data.lua`, `Api/AchievementDataApi.lua`, `Api/TabDataApi.lua`, `Settings/Store.lua`, `Gui/WindowFrames/AchievementFrameHeader.lua`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`, `Globals.lua`; `wow-ui-source/live/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua` (MakeEnum)

## Notes
- `KrowiAF_SavedData.CharacterList` (with the registry's `Id` and `NextCharacterId`) and `KrowiAF_Achievements.Completed/NotCompleted/Watched` are defined outside this slice, by their owners (`SavedVariables/SavedData.lua:11-50,91-175,252-265`, `SavedVariables/Achievements.lua:15-35`); the Data Manager reads them through `Get` and writes them only through the owners' write functions (FEAT-005 to FEAT-008, FEAT-020). `LastCompleted` is no longer saved (retired, `SavedVariables/Achievements.lua:34`).
- `characters.Delete` now also clears the character's Watch List marks, as everything keyed by its id goes (`Features/DataManager/Characters.lua:116-122`, `SavedVariables/Achievements.lua:208-221`).
- `Data/AchievementCache.lua:91` checks `Ignore` before `HandleNotCompletedAchievement`, the same check `SetNotEarnedBy` makes again (`SavedVariables/Achievements.lua:90`); `IsIgnored` indexes the GUID's record without a nil check (`SavedVariables/Achievements.lua:40-42`).
- The Pop Out's two forensic logs are gone; old files lose `PopoutLifecycleLog` and `PopoutHideDebug` in migration 4 (`Settings/Conversion.lua:336-338,383-387`). When migration 4 finds the file converted already it skips the conversion and this deletion with it (`Settings/Migrations.lua:336-342`); a retired key still in the file is then only reported in the owner's log (`SavedVariables/Owner.lua:213-226`).
- The plugin registry `KrowiAF.PluginsApi.Plugins` (`Api/PluginsApi.lua:3-7`) is walked with `next`, so plugin Load, options and menu-line order is undefined; its single event frame passes every registered event to every plugin (`Api/PluginsApi.lua:9-21`).
- Plugins load before the localization (`Krowi_AchievementFilter.toc:36,38`) and run nothing at file load except registration.
- Retired settings `dataManager.mouseWheelPanScalar` and `window.rememberPosition.dataManager` (the old Data Manager window) are handled by `Settings/Migrations.lua:266-268`; the old keys of this slice's settings are renamed in `Settings/Renames.lua:27-42,118-142`.
- `Slots.lua:16` writes an `Owner` field into every entry table a feature adds (menu entries, modifiers, row icons, data fields).
- Every Pop Out ever opened in a session keeps a global frame `KrowiAF_AchievementPopout<id>` (`Features/PopOut/AchievementPopout.lua:29-30`).