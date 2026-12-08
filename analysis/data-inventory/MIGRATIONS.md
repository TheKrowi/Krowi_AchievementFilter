# Migrations and saved-data upkeep of Krowi_AchievementFilter

Every migration the twelve slices recorded (117 source items, `work/migrations-raw.md`), merged into 58 items. Sixteen of the source items are now Removed in their slice. An item lists every source id that describes it, and marks the ones whose slice entry is Removed. An item whose every source is Removed keeps its heading and has only a Removed line, which names those sources.

Line numbers cite `main` at `cab85000` (moved from `19ea0037`, #522). This file was first written at `71729da4`. Items M-055 to M-058 were added at `19ea0037`. Each sits in its load-order section, so the ids in section A are not in numeric order.

The items run in load order:

- **A.** `ADDON_LOADED` of the addon: the migrations runner, then the owners' load (`Krowi_AchievementFilter.lua:24`).
- **B.** The rest of `ADDON_LOADED`, in the order of `Krowi_AchievementFilter.lua:25-52`.
- **C.** The load of `Blizzard_AchievementUI` (`Krowi_AchievementFilter.lua:55-74`).
- **D.** `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:76-107,116-125`).
- **E.** `PLAYER_ENTERING_WORLD`.
- **F.** Timers.
- **G.** On use of a window.
- **H.** On a player action.
- **I.** At logout and on each settings write.

An item that also runs at a later moment sits at its first moment.

"Disagreement" marks two workers who described the same thing differently. Each was re-checked in the code, and the right reading is named.

## A. ADDON_LOADED: the migrations runner and the owners' load

### M-001 Migration runner and `KrowiAF_Settings.Version`
- **Sources:** SV-M01
- **Location:** `Settings/Migrations.lua:398-417,421-455`; called at `Krowi_AchievementFilter.lua:24`
- **Trigger:** version check (`Version` < n), before any setting is read
- **What it does:**
  - Builds `sv` from the eight saved variables (`Settings/Migrations.lua:422-424`) and walks `Steps` in order.
  - Step 1 always runs its own function (`RunFirst`), which returns "current" once `Version` >= 1.
  - Step n > 1 runs only when `Version == n-1`.
  - The walk stops at the first step that does not reach its number, or on "failed", "error" or "waiting".
  - Afterwards it sets `KrowiAF_Settings = sv.Settings or {}`. It writes back `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` (nil once cleared), and `KrowiAF_SavedData` and `KrowiAF_Achievements`, which migration 4 makes on a first install (`:435-438`). Then it calls `Store.Load` (M-012).
  - Then it loads the four owners on their saved variables with the new `Version` (M-057, `:442-446`). While `KrowiAF_Achievements` is unconverted, it builds the stand-in Watch List (M-058, `:449-453`).
  - A first install walks all four steps in one load.
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData`, `KrowiAF_Achievements`. `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` are changed in place, by migration 4 only.
- **Runs:** every load
- **Odd behaviour:** none recorded beyond M-008, M-011 and M-055.

### M-002 Migration 1: the old AceDB variables moved into the settings store
- **Sources:** SV-M02
- **Location:** `Settings/Migrations.lua:206-262` (`RunFirst`), `:114-127` (`ReadOld`, `Build`); `Settings/Check.lua:81-237`
- **Trigger:** `KrowiAF_Settings.Version` absent or 0
- **What it does:** builds a new store `{Account, Options = {Profiles, ProfileOf}, Filters = {Profiles, ProfileOf}}`. It keeps every old options profile and every filter profile, empty ones included (`Settings/Migrations.lua:121-127`). Then:
  - Options-profile leaves go through `Renames` to `Options.Profiles[p][newKey]`. Account keys go to `Account[key]`, but only from the profile of the character that logs in.
  - Filter-profile leaves are copied unchanged to `Filters.Profiles[p].filters.<path>`.
  - `SearchOptions.profiles.Default` leaves are copied into every filter profile's `search.<path>`.
  - `profileKeys` become `ProfileOf`; "Default" is not written.
  - Every record is checked back with `check.Run`.
  - **On a pass (with `ClearOld`):** `Version = 1`, `sv.Settings = new`, then M-007.
  - **On a failure:** the new store is still installed, with a `MigrationFailed` record (M-008), and the old tables stay.
- **Saved variable(s):** `KrowiAF_Settings` (written); `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions` (read; cleared on a pass)
- **Runs:** once, when it passes; while it fails, at every load (M-008)
- **Odd behaviour:**
  - Old paths with no rename row, and account values from other profiles, are not carried. They are logged as "not carried" and lost at the clear.
  - Every "unread" leaf is a failing record that never matches (`Settings/Check.lua:102-129,208-211`). These are AceDB sections other than `profiles`/`profileKeys`, search profiles other than Default, and non-table profiles.
  - If `KrowiAF_Settings` already existed without `Version` and without a failure record, the newly built store replaces it (`Settings/Migrations.lua:230-257`).

### M-003 Migration 1, step: the Legion Assault toggles merged into one
- **Sources:** SV-M03 (also named in the ER slice's Notes, `Settings/Migrations.lua:51-66`)
- **Location:** `Settings/Migrations.lua:46-66,114-118`
- **Trigger:** a "fix" of old data, skipped when the old `KrowiAF_SavedData.Fixes.MergeLegionAssaultToggles == true` (`:211`)
- **What it does:** works on a copy of `KrowiAF_Options.profiles`. In each profile's `EventReminders.WorldEvents`:
  - A toggle counts as on unless it is `false`; nil (the default) counts as on.
  - If any of 5175, 5177, 5178 or 5210 is on, `[5175] = true`; otherwise 5175 keeps its `false`.
  - 5177, 5178 and 5210 are deleted.
  - The copy then goes through the rename into `eventReminders.worldEvents`.
- **Saved variable(s):** `KrowiAF_Options` (copy only); the result lands in `KrowiAF_Settings`
- **Runs:** in every attempt of migration 1 that reads the old tables
- **Odd behaviour:** the `fixes` mark it sets goes into a throwaway table (`:116`).

### M-004 Migration 1, step: dead `KrowiAF_SavedData` keys dropped
- **Sources:** SV-M04 (also in the DATA and ER slices' Notes)
- **Location:** `Settings/Migrations.lua:68-78`
- **Trigger:** cleanup
- **What it does:** sets these `KrowiAF_SavedData` keys to nil:
  - `AlertSystem` (the pop-ups' grow direction before #188);
  - `CalendarEventsCache`, `CalendarEventsCacheTest`, `DFHashVerify`, `VerifyHash`;
  - `ElvUISkin`, `GW2_UISkin`, `FeaturesTutorial`;
  - `WatchedAchievements`, `ActiveEvents`, `DebugTable`.

  The saved data's owner lists the same keys as retired, and reports any that are still saved in its load log (`SavedVariables/SavedData.lua:39-46`, M-057).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load while `Version` < 1, because `SavedDataSteps` runs before the waiting/failed check (`Settings/Migrations.lua:208-213`)

### M-005 Migration 1, step: a missing character name and realm filled from the GUID
- **Sources:** SV-M05
- **Location:** `Settings/Migrations.lua:79-88`
- **Trigger:** if nil, then set
- **What it does:** for each `CharacterList[guid]` whose `Name` or `Realm` is nil, it splits the GUID with `^([^-]*)-([^-]*)-([^-]*)`.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load while `Version` < 1
- **Odd behaviour:** for `"Player-<server id>-<hex id>"` this sets `Realm` to the numeric server id and `Name` to the hex player id, not the real names. M-049 does the same on import.

### M-006 Migration 1, step: account-wide achievements dropped from the character records (Retail)
- **Sources:** SV-M06 (also in the DATA slice's Notes, `Settings/Migrations.lua:72-107`)
- **Location:** `Settings/Migrations.lua:89-106`
- **Trigger:** a run-once mark, `KrowiAF_SavedData.Verifications.AchievementsData`; Retail only (`context.IsMainline`)
- **What it does:**
  - For every `KrowiAF_Achievements.Completed[id]` whose game flags say account-wide, it deletes `EarnedBy`.
  - It deletes every account-wide `NotCompleted[id]`.
  - It sets `Verifications.AchievementsData = true`, creating `Verifications` when needed.
  - It does nothing when `KrowiAF_SavedData` is not a table (a fresh install).
  - It works on the old shape and on format 2 alike: it reads only `Completed[id]`, `EarnedBy` and `NotCompleted[id]`, which format 2 still keys by achievement id.
- **Saved variable(s):** `KrowiAF_Achievements`, `KrowiAF_SavedData`
- **Runs:** once; the mark lasts until M-007 removes `Verifications`

### M-007 Migration 1, step: the old variables and the old marks cleared
- **Sources:** SV-M07
- **Location:** `Settings/Migrations.lua:129-135`
- **Trigger:** migration 1 passed with `ClearOld`
- **What it does:**
  - `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` become nil.
  - `KrowiAF_SavedData.Build`, `.Version`, `.Fixes` and `.Verifications` become nil.
  - On a file that is already converted, this also deletes the saved data's format `Version`. Migration 4 writes it back in the same load (M-056).
- **Saved variable(s):** `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData`
- **Runs:** once (`:197,251`)

### M-008 Migration 1: the failure record and the retry after an addon update
- **Sources:** SV-M08
- **Location:** `Settings/Migrations.lua:166-203,215-228,236-243,255-261`; touched-tracking at `Settings/Store.lua:103-117,348-372,555`; chat line at `Krowi_AchievementFilter.lua:82-84`
- **Trigger:** `KrowiAF_Settings.MigrationFailed` present (and `ClearOld`)
- **What it does:**
  - **Same addon version:** returns "waiting". The addon runs on the store as saved, and marks the player's changes in `MigrationFailed.Touched`.
  - **New addon version (`Retry`):**
    - Reads the old tables again, with the first run's character.
    - Moves again every failed record whose key the player has not touched since (every record if the first run errored).
    - Checks again. On a pass: `MigrationFailed = nil`, `Version = 1`, then M-007. Otherwise it updates `AddonVersion`, `Paths` and `Error`.
  - An error in the first build records `MigrationFailed` without `Paths` (`:236-242`).
  - An error in the saved-data steps also blocks the pass (`:212-213,248,194`).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load while failing; a retry once per new addon version
- **Odd behaviour:**
  - Per the code, unread leaves never pass: `Touched()` is false for "unread" records, and `Matches` is always false for them.
  - So a file with any unread leaf fails at every update, and migrations 2 to 4 never run. The chat line "Settings Move Failed" prints every session.
  - The saved data then stays unconverted, and every session runs on the owners' stand-ins (M-057, M-058).

### M-009 Migration 2: the Data Manager window's saved values dropped
- **Sources:** SV-M09 (also in the FEAT slice's Notes, `Settings/Migrations.lua:266-268`)
- **Location:** `Settings/Migrations.lua:264-292`
- **Trigger:** `Version == 1`
- **What it does:**
  - Deletes `window.rememberPosition.dataManager` and `dataManager.mouseWheelPanScalar` from `KrowiAF_Settings.Account` and from every options profile.
  - Deletes `KrowiAF_SavedData.RememberLastPosition.DataManager`.
  - Returns the count, then `Version = 2`.
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_SavedData`
- **Runs:** once

### M-010 Migration 3: the filters' working flags dropped
- **Sources:** SV-M10 (also in the ROOT slice's Notes, `Settings/Migrations.lua:294-324`)
- **Location:** `Settings/Migrations.lua:294-324`
- **Trigger:** `Version == 2`
- **What it does:**
  - Deletes `Ignore` and `Refresh` in every filter profile's `filters`.
  - Deletes `Refresh` in `filters.CurrentZone`, `filters.SelectedZone`, `filters.TrackingAchievements` and every `filters.Tabs[tab]`.
  - Then `Version = 3`.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** once
- **Odd behaviour:** the same flags stay in the old `KrowiAF_Filters` while migration 1 has not passed (SV-005).

### M-011 The failure record of a later migration
- **Sources:** SV-M11
- **Location:** `Settings/Migrations.lua:369-389`; chat line at `Krowi_AchievementFilter.lua:85-91`
- **Trigger:** an error in step n > 1
- **What it does:**
  - On an error it writes `MigrationFailed = {Step = n, AddonVersion, Error}` (`Settings/Migrations.lua:378`). `Version` stays n-1, so the step runs again at the next load.
  - On a later pass the record is removed when its `Step` is n (`:386`).
  - A step with `Tell` (migration 4, `:364`) also sets `migrations.ConversionFailed` (`:379-381`, SV-036).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load while failing
- **Odd behaviour:**
  - Migrations 2 and 3 print no chat line when they fail, unlike M-008.
  - Migration 4 does: while it fails, every login prints "Saved Data Conversion Failed" and sends the error to the game's error handler (`Krowi_AchievementFilter.lua:87-91`).

### M-055 Migration 4: the saved data converted to character ids
- **Sources:** SV-M37
- **Location:** `Settings/Migrations.lua:326-355,364`; `Settings/Conversion.lua:41-404`
- **Trigger:** `KrowiAF_Settings.Version == 3` (version check)
- **What it does:**
  - **Build, apart from the saved tables** (`Settings/Conversion.lua:197-216`):
    - Registry: every `CharacterList` entry with a string GUID and a table value gets `Id` 1..n on a copy, in sorted GUID order. Then `NextCharacterId = n + 1` (`:42-67`).
    - `Completed`: each record is copied, and `EarnedBy[guid] = epoch` becomes `EarnedBy[id] = epoch` (`:69-110`).
    - `NotCompleted`: each row becomes an array by id (`:112-161`):
      - an empty old slot `{}` becomes `true`;
      - a slot with progress becomes the progress table, keeping only number indexes with number or boolean values;
      - every id below the row's highest that has no slot gets `false`.
    - `Watched`: `AccountWide` is kept; `[guid] = true` becomes `[id] = true` (`:163-193`).
    - The new `KrowiAF_Achievements` gets `Version = 2` (`:210`).
  - **Skipped and orphans.**
    - An entry of a shape no code writes is skipped, and its path is recorded. That covers a non-number achievement id, a non-table record or slot, a non-number date, a watch that is not `true`, and a progress entry that is not a criterion.
    - An entry keyed by a GUID the character list does not have is an orphan: it is dropped and counted (`Settings/Conversion.lua:9-10,92-100,128-133,177-187`).
  - **Round-trip check.** The new tables are converted back to the old shape (`Settings/Conversion.lua:219-264`) and compared with the old ones, path by path (`:283-324`).
    - A missing or `false` top-level table counts as empty.
    - Skipped and dropped paths, and everything under them, are excused.
    - Any remaining difference raises "the conversion's check found N differences, the first at <path>" (`Settings/Migrations.lua:344-346`).
  - **Placement, all or nothing** (`Settings/Conversion.lua:344-404`):
    - Every value goes into the file's existing tables key by key, so the tables keep their iteration order (`:352-361`).
    - A skipped or dropped entry is set to nil, which deletes it from the file.
    - Then come `NextCharacterId`, `KrowiAF_Achievements.Version = 2`, `LastCompleted = nil` (`:380`), and the deletion of the eight `DroppedKeys` (SV-034) from `KrowiAF_SavedData` (`:337-338,383-387`). The keys are `Characters`, `BrowsingHistory`, the four event reminder lists, `PopoutHideDebug` and `PopoutLifecycleLog`.
    - `KrowiAF_SavedData.Version = 1` is set (`:388`), and `Version = 1` on `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` when they exist (`:389-394`).
    - On a first install it makes both tables (`:363-365,373-374`).
    - On any error during placement, every change is undone in reverse order and the error is raised again (`:399-403`).
  - **On success:** `migrations.Skipped` holds the skipped paths (SV-035), and a log line counts characters, skipped entries and orphans (`Settings/Migrations.lua:348-353`). Then `Version = 4`.
  - **On failure** (an error or a difference):
    - Nothing in the saved data has changed, and `Version` stays 3.
    - `MigrationFailed = {Step = 4, AddonVersion, Error}` is recorded and `migrations.ConversionFailed` is set (M-011).
    - The step runs again at every load, not only after an update.
    - The session runs on stand-ins (M-057, M-058).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`, `KrowiAF_Settings`
- **Runs:** once, when it passes; at every load while it fails
- **Odd behaviour:**
  - Skipped entries and orphans are deleted from the file for good. The skipped paths are reported in the load diagnostics at login (`Krowi_AchievementFilter.lua:93-95`); orphans are only counted in the log line.
  - While it fails, the chat line prints at every login (M-011).

### M-056 Migration 4 on an already converted file: format version stamped back
- **Sources:** SV-M38
- **Location:** `Settings/Migrations.lua:333-342`
- **Trigger:** version check: `KrowiAF_Achievements.Version == 2` when migration 4 runs
- **What it does:** converts nothing. It sets `KrowiAF_SavedData.Version = 1` again, since migration 1's clear deleted it (M-007), and logs "migration 4: the saved data is converted already". It returns 0, so `Version = 4`.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** only when the settings store restarted from 0 (deleted or lost) while the saved data stayed converted
- **Odd behaviour:** the deletion of the `DroppedKeys` is skipped with the conversion. A retired key still in the file is then only reported in the owner's log (FEAT slice's Notes; `SavedVariables/Owner.lua:213-226`).

### M-012 Settings store load: missing sections and the current profile created
- **Sources:** SV-M12, SET-M01
- **Location:** `Settings/Store.lua:540-553`, run through `Settings/Migrations.lua:439`
- **Trigger:** if nil, then set
- **What it does:**
  - Creates `Account` when it is missing, and `Options` and `Filters` with their `Profiles` and `ProfileOf`.
  - In each system, the character's current profile (`ProfileOf[character]`, or "Default") gets an empty table when it is missing.
  - Deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load
- **Odd behaviour:** the character key is `"<name> - <realm>"` (`Settings/Store.lua:542`), not the GUID that `CharacterList` uses (SV-004).

### M-057 Owner load: format check, table made, defaults, stand-ins, report
- **Sources:** SV-M39
- **Location:** `SavedVariables/Owner.lua:153-230`; called at `Settings/Migrations.lua:442-446`
- **Trigger:** version check on each owned saved variable's `Version`; if nil, then set
- **What it does:**
  - A `Version` that is not a number counts as none (`SavedVariables/Owner.lua:155,159-161`). For `KrowiAF_SavedData`, `Version` is ignored while `KrowiAF_Settings.Version` < 1, because there it is the old integrity manager's mark (`:156-158`; `SavedVariables/SavedData.lua:16`).
  - **Newer file** (`Version` above the owner's format): the owner works on a stand-in with its defaults for the session. Nothing of that variable is read or saved. It is logged as "the saved file is from a newer version" (`SavedVariables/Owner.lua:162-172`).
  - **Missing table:** made for `KrowiAF_SavedData` and `KrowiAF_Achievements` (`Create`), with `Version` set to the current format (`:174-184`). `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` stay nil (`SavedVariables/DebugTable.lua:3-4`, `SavedVariables/MapVerifier.lua:3-5`).
  - **Waiting for its conversion** (`SavedVariables/Owner.lua:185-209`): the format is below the current one, where no `Version` means 0 for `KrowiAF_SavedData` and 1 for `KrowiAF_Achievements` (`SavedVariables/SavedData.lua:15`, `SavedVariables/Achievements.lua:19`).
    - `KrowiAF_Achievements` works wholly on a stand-in (`SavedVariables/Owner.lua:189-198`).
    - `KrowiAF_SavedData` puts only `CharacterList` and `NextCharacterId` on a stand-in; the rest stays live (`:200-208`; `SavedVariables/SavedData.lua:18`).
    - Nothing of the old shape is read or written. It is logged as "not converted yet".
  - Applies the owner's `Defaults` to the live table (`SavedVariables/Owner.lua:210-212`): `CharacterList` (M-021); `Completed`, `NotCompleted` and `Watched` (M-022).
  - Reports top-level keys that nothing declares, and retired keys that are still saved, without deleting them (`:213-226`).
  - Runs `AfterLoad` (`:227-229`). For `KrowiAF_SavedData` that is `RebuildIds`, the session's id lookups (`SavedVariables/SavedData.lua:22,56-65`, SV-026).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`
- **Runs:** every load
- **Odd behaviour:** a retired key that no migration deletes stays in the file and is reported at every load, such as the six retired `KrowiAF_DebugTable` keys (SV-001 LEAK).

### M-058 Unconverted session: the Watch List read from the old shape
- **Sources:** SV-M40
- **Location:** `Settings/Migrations.lua:447-453`; `Settings/Conversion.lua:405-427`; `SavedVariables/SavedData.lua:110-121`
- **Trigger:** the `KrowiAF_Achievements` owner is `Unconverted`: migration 4 failed, or migration 1 waits or fails
- **What it does:**
  - Registers the logged-in character on the `KrowiAF_SavedData` stand-in. It gets id 1 there, since the stand-in has no `NextCharacterId`.
  - Fills the stand-in's `Watched` from the old file: every `AccountWide = true` watch, and the logged-in character's own `[guid] = true` watches under its stand-in id (`Settings/Conversion.lua:413-425`).
  - Other characters' watches are left out.
- **Saved variable(s):** `KrowiAF_Achievements` (read only); the stand-ins of `KrowiAF_SavedData` and `KrowiAF_Achievements`
- **Runs:** every load while unconverted
- **Odd behaviour:** the Watch List changes the player makes that session are not saved.

## B. ADDON_LOADED: the rest of the addon's load

### M-013 Feature switch defaults
- **Sources:** ROOT-M10
- **Location:** `Features.lua:74-76,88-90`
- **Trigger:** default for a missing value
- **What it does:** declares each feature's switch with default true. `IsOn` treats any value other than `false`, nil included, as on. Before the settings store has loaded, it treats every feature as on.
- **Saved variable(s):** `KrowiAF_Settings` (options profile)
- **Runs:** every load: the declaration at file load, the read at `StartAll` (`Krowi_AchievementFilter.lua:37`)

### M-014 Per-event reminder toggle defaults registered
- **Sources:** ER-M09
- **Location:** `Features/EventReminders/EventOptions.lua:16-24`
- **Trigger:** if nil, then the registered entry default
- **What it does:** for every event id in the data, registers the default `not hideByDefault` for its map key. A profile with no saved entry reads that default. Nothing is written to the saved table.
- **Saved variable(s):** `KrowiAF_Settings` (read side only)
- **Runs:** every load, in the options build (`Krowi_AchievementFilter.lua:30`)

### M-015 Tab registry: tables created, new tabs appended
- **Sources:** ROOT-M02, ROOT-M03, SV-M15
- **Location:** `Api/TabDataApi.lua:24-38,162-180`; `SavedVariables/Owner.lua:107-122`
- **Trigger:** if nil, then set; a registered tab not yet listed in `KrowiAF_SavedData.Tabs`
- **What it does:**
  - `savedData.Table("Tabs")` and `savedData.Table("TabKeys")` create the two keys when nil (`Api/TabDataApi.lua:26`). `Table` would also make `KrowiAF_SavedData` itself, but the owner's load has made it already (M-057).
  - Appends `{AddonName, Name, BindingName}` to `Tabs`, and `"<addon display> - <tab display>"` to `TabKeys` (`:32-36`).
  - The new index becomes the tab's default order (`:169,172`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, once per registered tab (`Krowi_AchievementFilter.lua:32`); only a new tab changes data
- **Odd behaviour:** an existing row is never updated. Its `BindingName`, and its label localised once at insert (`Api/TabDataApi.lua:34`), stay as they were first written.

### M-016 Filter defaults built from the data of this load
- **Sources:** ROOT-M11
- **Location:** `Filters.lua:84-91`; `Api/BuildVersionDataApi.lua:23-33`
- **Trigger:** default construction at every load
- **What it does:** builds the filter defaults from the reward types, the registered patches and the loaded tabs of this load.
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[*].filters`)
- **Runs:** every load (`Krowi_AchievementFilter.lua:34`)
- **Odd behaviour:**
  - Only differences from the default are saved (`Settings/Store.lua:366`). So a reward type, patch or tab new in this version reads as on in every existing profile.
  - A saved value for a patch, reward type or tab no longer registered is merged into the live object (`Settings/Store.lua:37-46,346`). Having no default to equal, it is written back at every logout (`Settings/Store.lua:49-66`). It stays in the profile, unread (LEAK on ROOT-068).

### M-017 Tab order clean-up: the tabs of addons that are not loaded removed, the order renumbered
- **Sources:** SV-M16, DATA-M14 (also in the SET slice's Notes)
- **Location:** `Gui/Gui.lua:326-355,380-398`; `SavedVariables/SavedData.lua:212-222`
- **Trigger:** cleanup at the first `gui:TabsOrderGetActiveKeys` of a session
- **What it does:**
  - Walks every addon in `tabs.order`: the registered defaults plus the current profile's saved entries (SV-M16; `Gui/Gui.lua:328`). For each one that is neither `Blizzard_AchievementUI` nor loaded (`C_AddOns.IsAddOnLoaded`, `:329`):
    - `RemoveEntries("tabs.order")` and `RemoveEntries("tabs.show")` in the current options profile (`:338-339`);
    - the owner's `RemoveAddonTabs` removes its rows from `KrowiAF_SavedData.Tabs` and `TabKeys`, index for index (`:340`; `SavedVariables/SavedData.lua:214-222`).
  - Then it rewrites `tabs.order` as 1..n in the old sort order (`Gui/Gui.lua:344-352`). Only values that differ from the registered default are saved.
- **Saved variable(s):** `KrowiAF_SavedData` (`Tabs`, `TabKeys`), `KrowiAF_Settings` (`tabs.order`, `tabs.show`)
- **Runs:** once per session
- **Timing, re-checked:** SV-M16 names the login caller (`Globals.lua:292`) and `Api/TabDataApi.lua:88,103`. The first call of a session comes earlier, during `ADDON_LOADED`:
  - `general.PostLoad` calls `addon.Gui:TabsOrderGetActiveKeys()` (`Options/General.lua:16-18`);
  - `options:Load` runs `PostLoad` (`Options/Options.lua:28-29`);
  - `options:Load` is called at `Krowi_AchievementFilter.lua:36`.
  - The other callers are `Api/TabDataApi.lua:88,103,132`, `Gui/Gui.lua:252`, `Globals.lua:292` and `Options/General.lua:348`.
- **Odd behaviour:**
  - A plugin addon disabled for one login loses its tab's order, its visibility and its binding row for good, and the indices of later tabs shift (DATA-M14).
  - Rows of an unloaded addon stay in `Tabs`/`TabKeys` when the current profile has no `tabs.order` entry for it, since it is then not walked (SV-004 LEAK).
  - Not established: whether a tab addon that loads after KAF already counts as loaded at this point in KAF's own `ADDON_LOADED`. Not checked in game.

### M-018 First-time set-up: KAF's Achievements tab swapped with Blizzard's
- **Sources:** SV-M17, DATA-M15, DATA-M21
- **Location:** `Gui/Gui.lua:357-378,388-394`
- **Trigger:** `KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched` is nil
- **What it does:**
  - `savedData.Table("FirstTimeSetUp")` creates `FirstTimeSetUp` when missing (`:388`; `SavedVariables/Owner.lua:107-122`).
  - Finds the rows of Blizzard's and KAF's "Achievements" tabs in `KrowiAF_SavedData.Tabs`; each index defaults to 1 when not found (`Gui/Gui.lua:358-367`).
  - Writes each index as the other tab's `tabs.order` value (`:368-369`), and sets `window.microButtonTab` to KAF's index (`:370`).
  - Sets `AchievementTabsSwitched = true` and `YBindingPending = true` (`:392-393`).
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; `KrowiAF_Settings` (`tabs.order`, `window.microButtonTab`), current options profile only
- **Runs:** once per account, in the same first call as M-017 (at `ADDON_LOADED`)
- **Odd behaviour:**
  - Errors are printed and swallowed (`:373-378`), and the two flags are set even after an error (DATA-M15).
  - Only the profile current at that moment gets the swap. The mark is account-wide, so other profiles keep Blizzard's tab on the micro button (SV-C02).

### M-019 Calendar first weekday filled from the game
- **Sources:** SET-M02
- **Location:** `Options/Layout.lua:19-30`; called from `layout.PostLoad` (`Options/Layout.lua:32-36`, mayLoad true) and after a profile action (`Options/Layout.lua:1424-1426`, mayLoad false)
- **Trigger:** `calendar.firstWeekDay` outside 1..7 (the declared -1)
- **What it does:**
  - **In `PostLoad`:** loads `Blizzard_Calendar` when it is not loaded (the code's comment there reads "breaks Blizzard_Calendar", `:27`). Then sets the current options profile's value to `CALENDAR_FIRST_WEEKDAY`.
  - **After a profile switch, copy or reset:** sets it only when `Blizzard_Calendar` is already loaded. Otherwise it leaves -1 for the next load.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["calendar.firstWeekDay"]`)
- **Runs:** every load, and after every options-profile action
- **Timing, re-checked:** SET-M02 says "at login". `PostLoad` runs from `options:Load` (`Options/Options.lua:28-29`), which is called during `ADDON_LOADED` (`Krowi_AchievementFilter.lua:36`). The code's comment calls that load "the login" (`Options/Layout.lua:16-17`).
- **Odd behaviour:** the section's Defaults puts -1 back. The calendar then computes with -1 until the next load (SET-C03).

### M-020 Pop Out records: table and entries created, a looping chain cut, closed ones removed
- **Sources:** SV-M28, FEAT-M02, FEAT-M03, FEAT-M06; FEAT-M04 and FEAT-M05 (removed at 19ea0037)
- **Location:** `Features/PopOut/AchievementPopout.lua:9-10,24-26,88-92,182-191,227-285`
- **Trigger:** if nil, then set; a "fix" of a looping `SnappedParentId`; cleanup
- **What it does:**
  - **The table:** `savedData.Table("AchievementPopouts")` creates `KrowiAF_SavedData.AchievementPopouts` when nil, at every `SavedPopouts()` call: open, move, close and Load (`:24-26`; `SavedVariables/Owner.lua:107-122`). The key is declared while the file loads, so it stays known while the feature is off (`Features/PopOut/AchievementPopout.lua:9-10`).
  - **On open:** with persistence on, an achievement opened without a saved entry gets `{}`, so a later snap can save its parent (`:88-92`).
  - **At login:** with persistence on and at least one saved Pop Out, each saved `SnappedParentId` chain is walked after the data load. Where it loops back to an id already seen, that entry's `SnappedParentId` becomes nil, and a debug line is logged (`:256-275`).
  - **On close:** a Pop Out the player closes loses its saved entry. One hidden for another reason keeps it (`:182-191`).
  - **The two logs:** `PopoutLifecycleLog` (with its 40-line cap) and `PopoutHideDebug` are no longer written. Migration 4 deletes them from old files (M-055; `Settings/Conversion.lua:337-338,383-387`).
- **Saved variable(s):** `KrowiAF_SavedData` (`AchievementPopouts`)
- **Runs:** as listed per part
- **Odd behaviour:**
  - An entry whose achievement id is not in the data is kept for ever (`Features/PopOut/AchievementPopout.lua:242-250`).
  - With persistence off, saved entries stay unread (FEAT-026 LEAK).

### M-021 Character list created; the logged-in character upserted at login and at each walk, a new one given the next id
- **Sources:** DATA-M02, SV-M20, ROOT-M13, SV-M41; DATA-M01 (removed at 19ea0037)
- **Location:** `SavedVariables/SavedData.lua:21,77-107,145-148`; `Krowi_AchievementFilter.lua:79`; `Data/AchievementCache.lua:241-242`
- **Trigger:** if nil, then set; overwrite
- **What it does:**
  - **At `ADDON_LOADED`:** the owner's load applies its `Defaults`, which create `KrowiAF_SavedData.CharacterList` when nil (`SavedVariables/SavedData.lua:21`; M-057).
  - **At `PLAYER_LOGIN`, before the data load** (`Krowi_AchievementFilter.lua:79`), **and again at each cache walk** (`Data/AchievementCache.lua:241`), `Upsert`:
    - creates `CharacterList[guid] = {}` when missing (`SavedVariables/SavedData.lua:94-99`);
    - gives a record without `Id` the next id: `Id = NextCharacterId or 1`, then `NextCharacterId` is raised by 1 and the session's lookups learn the id (`GiveId`, `:78-87`);
    - overwrites `Name`, `Realm`, `Class` and `Faction` with the current values (`:101-104`). Since the key is the GUID, a rename or faction change under the same GUID updates the record;
    - sets `Points = Points or -1` (`:105`).
  - At walk start, `ResetPoints` sets `Points = 0` (`:146-148`; `Data/AchievementCache.lua:242`), and the walk adds the character's earned points again (`Data/AchievementCache.lua:84-86`).
  - `NextCharacterId` never goes down, so a deleted character's id is never given again (`SavedVariables/SavedData.lua:128-143`).
- **Saved variable(s):** `KrowiAF_SavedData` (`CharacterList`, `NextCharacterId`)
- **Runs:** the list at every load. The upsert at every login and every cache walk: each login, and each Data Manager rebuild (`Features/DataManager/Characters.lua:104-107`). The id is given at the first login of a new character, at its first import (M-049), or in an unconverted session on the stand-in (M-058).
- **Odd behaviour:** while the file waits for its conversion or comes from a newer format, `CharacterList` and `NextCharacterId` are the owner's unsaved stand-ins (`SavedVariables/Owner.lua:162-172,185-209`). The upsert and the id then last only for the session (ROOT-M13).

### M-022 `KrowiAF_Achievements` and its three sub-tables created
- **Sources:** SV-M21; DATA-M03 (removed at 19ea0037)
- **Location:** `SavedVariables/Achievements.lua:18-28,34`; `SavedVariables/Owner.lua:174-184,210-212`
- **Trigger:** if nil, then set
- **What it does:**
  - The owner's load creates `KrowiAF_Achievements` when nil, with `Version = 2` (`SavedVariables/Owner.lua:174-184`). On a first install, migration 4 has already made it (`Settings/Conversion.lua:373-374`).
  - Its `Defaults` create `.Completed`, `.NotCompleted` and `.Watched` when missing (`SavedVariables/Achievements.lua:24-28`).
  - Deletes nothing.
  - `LastCompleted` is no longer created. It is a retired key (`SavedVariables/Achievements.lua:34`), which migration 4 deletes (M-055).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every load (`Settings/Migrations.lua:444`)
- **Odd behaviour:** while the variable is unconverted, the defaults go into the session's stand-in instead (`SavedVariables/Owner.lua:189-198`).

### M-023 Minimap icon `hide` rewritten from `minimap.showIcon`
- **Sources:** ROOT-M09, LIBS-M01
- **Location:** `Krowi_AchievementFilter.lua:45-47`; `Libs/Krowi_Util/Icon.lua:52-54`
- **Trigger:** every load, unconditional
- **What it does:**
  - Sets the saved `minimap.icon.hide` to `not minimap.showIcon`, in the live saved table, before the icon is registered.
  - Before: whatever `hide` was saved, possibly stale, since `Icon:Show`/`Hide` never write it.
  - After: `hide` matches `minimap.showIcon`.
  - Deletes nothing; `minimapPos` and `lock` are not touched.
- **Saved variable(s):** `KrowiAF_Settings.Options.Profiles[<profile of the logged-in character>]["minimap.icon"]`, written back at logout as a difference from `{ hide = true }`
- **Runs:** every load
- **Odd behaviour:**
  - The saved `hide` is never read anywhere else (LIBS-045).
  - LibDBIcon stays bound to the profile current at this load (SET-C05, LIBS-C01).

### M-024 Browsing history from versions up to 100.3 dropped
- **Removed:** at 19ea0037; `BrowsingHistory:Load` no longer touches saved data (`BrowsingHistory.lua:9-11`). Migration 4 deletes `KrowiAF_SavedData.BrowsingHistory` once (`Settings/Conversion.lua:337-338,383-387`, M-055). Until then, the owner lists the key as retired and reports it while it is still saved (`SavedVariables/SavedData.lua:39-48`, `SavedVariables/Owner.lua:213-226`). Its sources, ROOT-M01 and SV-M14, are Removed too.

### M-025 Taint diagnostics sessions created and capped at 5
- **Sources:** ROOT-M05, SV-M32
- **Location:** `TaintDiagnostics.lua:153-172`; `SavedVariables/Owner.lua:107-122`
- **Trigger:** if nil, then set; cap
- **What it does:**
  - `addon.SavedVariables.DebugTable.Table("TaintDiagnostics")` creates `KrowiAF_DebugTable` and `.TaintDiagnostics` when nil (`TaintDiagnostics.lua:154`).
  - `.Sessions` is created when nil (`:155`).
  - Appends this session (`:168`), then removes the oldest until at most 5 remain (`:169-171`).
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load while `advanced.taintDiagnostics` is on (default on, `Settings/Declarations.lua:29`), from `Krowi_AchievementFilter.lua:52`
- **Odd behaviour:** each session saves the character name, the realm and the full list of loaded addons (`TaintDiagnostics.lua:158-166`; SV-001 LEAK).

## C. Load of Blizzard_AchievementUI

### M-026 Faction filters reset to the logged-in character's faction
- **Sources:** ROOT-M08, SV-M36, WIN-M01
- **Location:** `Filters.lua:93-110`; called from `Gui/WindowFrames/FilterButton/FilterButton.lua:21-22`, which `Gui/Gui.lua:104` calls when the window's GUI loads
- **Trigger:** setting `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`)
- **What it does:**
  - In the current filter profile's live `filters` object, sets `Faction = {Neutral = true, Alliance = addon.Faction.IsAlliance, Horde = addon.Faction.IsHorde}`.
  - It does this for the root set, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]`.
  - It overwrites what the player set and deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[<profile>].filters`), saved at logout as part of the profile's diff (`Settings/Store.lua:361-373`)
- **Runs:** once per session, at the first load of `Blizzard_AchievementUI`
- **Odd behaviour:**
  - A filter profile that Alliance and Horde characters share is rewritten to the faction of whoever opened the window last.
  - A hand-set faction filter lasts only until the next session.
  - `addon.Faction` is read once at file load (`Krowi_AchievementFilter.lua:9-12`). ROOT-C04 holds the hypothesis that a Pandaren who picks a faction gets both faction filters off until a reload.

### M-027 Window positions: the table created and fixed default positions written
- **Sources:** SV-M29, DATA-M17, DATA-M18, GUI-M03
- **Location:** `Gui/Gui.lua:14-20,439-452`; `SavedVariables/SavedData.lua:224-232`; `Gui/MovableFrames.lua:49-55`; `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`; `Gui/TextFrame/TextFrameMixin.lua:33-35,53-60`; `Options/Layout.lua:347-367,550-577`
- **Trigger:** if nil, then set; reset
- **What it does:**
  - `KrowiAF_SavedData.RememberLastPosition` is created when nil:
    - on each read, by `SetFrameToLastPosition` through `savedData.Table` (`Gui/Gui.lua:444`);
    - on each write, by the owner's `SetPosition` (`SavedVariables/SavedData.lua:225-232`).
  - When a frame has no saved entry, `SetFrameToLastPosition` calls its `ResetPosition` (`Gui/Gui.lua:445-447`). That writes a fixed value into the saved table:
    - `AchievementWindow {X = 96, Y = -116}` (`Gui/Gui.lua:14-20`);
    - `Calendar {X = 150, Y = -80}`, which overwrites the whole entry, so any earlier `Point` is lost (GUI-M03).
  - A drag saves the place only when the frame has a `window.rememberPosition.<frame>` setting and it is on (`Gui/MovableFrames.lua:49-55`).
  - Turning a "Remember position" toggle off, or the Reset button, resets that window's saved position.
- **Saved variable(s):** `KrowiAF_SavedData` (account-wide)
- **Runs:** at the first placement of each frame (window and calendar at `Blizzard_AchievementUI` load); on a toggle off or a Reset; the text window at every show
- **Disagreement, settled:** for the text window, SV-M29 says the default is written when the position is missing. `KrowiAF_TextFrameMixin:OnShow` calls `ResetPosition` on every show (`Gui/TextFrame/TextFrameMixin.lua:33-35`), and `ResetPosition` always writes `{X = 0, Y = 0, Point = "CENTER"}` (`:53-58`). DATA-M18 is right: every show.
- **Odd behaviour:**
  - A default position and a remembered one look the same in the file (GUI-014 LEAK).
  - `SetFrameToLastPosition` applies any stored position whatever the "Remember position" toggle says (SET-C08).

## D. PLAYER_LOGIN

The login first runs the character upsert of M-021 (`Krowi_AchievementFilter.lua:79`). Then come the chat line of M-008 (`:82-84`), the conversion-failure line of M-011 and M-055 (`:87-91`), and the report of the entries M-055 skipped (`:93-95`). Then the data load runs (`addon.Data:LoadOnPlayerLogin`, `:97`).

### M-028 Progress slots kept in place at each walk, set false once earned
- **Sources:** SV-M22; DATA-M05 and DATA-M06 (removed at 19ea0037)
- **Location:** `SavedVariables/Achievements.lua:77-81,84-128`; `Data/AchievementCache.lua:55-61`; `Features/DataManager/Transfer.lua:139`
- **Trigger:** overwrite; cleanup
- **What it does:**
  - **Not earned:** for each achievement that is not earned by the character and not account-wide, and whose character is not marked `Ignore` (`SavedVariables/Achievements.lua:90`), `SetNotEarnedBy` runs:
    - It makes the row `NotCompleted[id]` when missing (`:94-98`).
    - A slot that is not a table, or the slot of an achievement with 0 criteria, becomes `true` (`:101-103`).
    - A table slot is kept, and only its indices above the criteria count are dropped (`:105-111`).
    - `SetCriteriaProgress` then writes each criterion into the slot, which turns a `true` slot into a table (`:120-127`).
  - **Import:** the slot starts over as `true` (`fresh`, `Features/DataManager/Transfer.lua:139`).
  - **Earned:** when the character earns the achievement, its slot becomes `false` if it was `true` or a table (`SavedVariables/Achievements.lua:78-81`).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk, on every earn, and on every import
- **Odd behaviour:** rows and `false` slots are never removed. Only the Data Manager's Ignore and Delete clear a character's slots (M-049).

### M-029 `FirstCompletedOn` keeps the earliest date
- **Removed:** at 19ea0037; the rule is now in the owner's `SetEarnedBy` (`SavedVariables/Achievements.lua:66,75`), which the SV slice inventories as an entry, not as a migration. Its source, DATA-M04, is Removed too.

### M-030 Watched list: unknown ids deleted, empty entries removed
- **Sources:** SV-M23, DATA-M08; DATA-M09 (removed at 19ea0037)
- **Location:** `Data/SpecialCategories.lua:45-84`; `SavedVariables/Achievements.lua:309-332`
- **Trigger:** cleanup
- **What it does:**
  - When the Watch List loads or reloads, every `Watched[id]` with no achievement object this session is deleted. That removes every character's mark and the account-wide mark, whichever scope the list shows (`Data/SpecialCategories.lua:62-64`; the owner's `DropWatched`, `SavedVariables/Achievements.lua:330-332`).
  - After an unwatch, `Watched[id]` is deleted when it holds no key (`SavedVariables/Achievements.lua:317-320`).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:**
  - At every login, in the Watch List's `LoadData` (`Data/SpecialCategories.lua:174-177`), which `FinishCacheBuild` calls once the cache walk has ended (`Data/Data.lua:150-152`).
  - At each sub-category redraw from the options (`Options/Layout.lua:76`), which waits for the walk (`:49-63`).
  - At each Watch List reload (`ReloadWatchedAchievements`, `Data/SpecialCategories.lua:68-84`), from `Options/Layout.lua:147` and `CopyAccountWideToCharacter` (`Data/SpecialCategories.lua:100`).
  - On each unwatch.
- **Odd behaviour:**
  - The reload is gated only on the special categories (`Data/SpecialCategories.lua:69`), not on the walk. `TriggerOnSpecialCategoriesLoaded` fires before the walk starts (`Data/Data.lua:179-181`).
  - So a reload between `TriggerOnSpecialCategoriesLoaded` and the end of the walk would delete the marks of watched ids the walk has not created yet: ids the game knows but the data does not have.
  - This is evident in the code but not verified in game (DATA-M08).
  - Elsewhere, `SetWatched(..., false)` indexes `Watched[id]` without a nil check, so clearing the watch of an achievement nobody watches raises (SV slice Notes, `SavedVariables/Achievements.lua:309-317`).

### M-031 Excluded list: table created on exclude, unknown ids deleted, table removed when empty
- **Sources:** SV-M24, DATA-M12, DATA-M13, ROOT-M07
- **Location:** `Objects/Achievement.lua:137-145`; `SavedVariables/SavedData.lua:177-208`; `Data/SpecialCategories.lua:27-41`; `Data/SpecialCategoryAchievements.lua:221-245`; `Options/Layout.lua:199-219`
- **Trigger:** if nil, then set; cleanup
- **What it does:**
  - The owner's `Exclude` creates `KrowiAF_SavedData.ExcludedAchievements` when nil. Its `Include` does nothing when the table is nil (`SavedVariables/SavedData.lua:180-194`, called from `Objects/Achievement.lua:137-145`).
  - When the Excluded list loads, ids with no achievement object this session are deleted (`Data/SpecialCategories.lua:33-39`; `DropUnknownExcluded`, `SavedVariables/SavedData.lua:197-199`).
  - Each include ends with `ClearExcluded(true)`, which sets the table to nil when it holds no key, and also when it was nil already (`Data/SpecialCategoryAchievements.lua:244`; `SavedVariables/SavedData.lua:202-208`).
  - "Include all" in the options sets it to nil (`ClearExcluded()`, `Options/Layout.lua:207,218`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at every login after the walk (Excluded `LoadData`, `Data/SpecialCategories.lua:225-228`, through `Data/Data.lua:151`); on each rebuild from the options (`Options/Layout.lua:80,191`); on each exclude and include
- **Odd behaviour:**
  - An achievement missing from the data for one session loses its exclusion for good (DATA-C06).
  - An include in the load's first seconds returns before the clear (`Data/SpecialCategoryAchievements.lua:223-225`). That can leave an empty table until the next include (DATA-M13).

### M-032 Micro-button tab index repaired when past the end
- **Sources:** ROOT-M04, SV-M19
- **Location:** `Globals.lua:291-304` (the repair at `:293-299`)
- **Trigger:** `window.microButtonTab > #KrowiAF_SavedData.Tabs`, read through the owner's `Get("Tabs")` (`Globals.lua:293`)
- **What it does:** after the tab clean-up (M-017, `Globals.lua:292`), sets `window.microButtonTab` to the index of KAF's Achievements tab.
- **Saved variable(s):** `KrowiAF_Settings` (`window.microButtonTab`, current options profile)
- **Runs:** every login (`Krowi_AchievementFilter.lua:106`; SV-M19 cites `:119`, which is the `Blizzard_AchievementUI` check). Also on a change of the micro-button option (`Options/General.lua:349-352`) and after an options-profile switch (`Options/General.lua:565-568`), as ROOT-M04 adds.
- **Odd behaviour:** an index that is in range but points at a different tab after a removal is left alone.

### M-033 Picture-run settings restored, old key names renamed, runs capped
- **Sources:** SV-M34, TEST-M04, TEST-M07
- **Location:** `Tests/Pictures.lua:838-875,879-885`
- **Trigger:** rename and restore at `PLAYER_LOGIN`; cap
- **What it does:**
  - Each value in `KrowiAF_DebugTable.PicturesRestore` is written back with `Settings.Set`, but only when `PicturesRestoreProfile` is the current options profile (`:846-849`).
  - A key without a dot, written by a run from before the settings store (such as `"WarbandHeaderColor"`), is mapped through `Renames.Values["Achievements." .. key]` (`:853-855`). A key with no mapping is skipped, and its value is dropped with the journal (`:856-861`).
  - Then both keys are cleared through the owner's `Set` (`:860-861`).
  - At the start of each `/kaftest pictures` run, the new run is appended to `Pictures` and the oldest are removed until 5 remain (`:880-884`).
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** at every `PLAYER_LOGIN` while a journal is left (`:870-875`), and at the end of a pictures run (restore); per pictures run (cap)

### M-034 First-time set-up: the Y key moved to the micro button's tab
- **Sources:** SV-M18, DATA-M16
- **Location:** `Gui/Gui.lua:419-432`; called last at `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:125`)
- **Trigger:** `FirstTimeSetUp.YBindingPending`
- **What it does:**
  - Returns at once while the character's own binding set is active, or in combat (`:421`).
  - When Y is bound to `TOGGLEACHIEVEMENT` and the micro button's tab has another command, it rebinds Y and saves the account bindings (`:425-430`).
  - Then it clears `YBindingPending` (`:431`). This includes the case where Y was bound to something else.
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; the game's account key bindings
- **Runs:** at every login until it is done
- **Checked:** SV-M18 says a refused bind leaves the flag set; DATA-M16 says it is cleared also when Y holds another binding. Both are right: a refused `SetBinding` returns before the clear (`:426-428`).

## E. PLAYER_ENTERING_WORLD (login and reload)

### M-035 Test runner leftovers cleaned; test history capped
- **Sources:** SV-M33, TEST-M01, TEST-M02, TEST-M05, TEST-M06
- **Location:** `Tests/Tests.lua:115-119,492-499,514-531,594-625`
- **Trigger:** cleanup
- **What it does:**
  - `KrowiAF_DebugTable.TestRequest` (left by the retired `Request-GameTests.ps1`) is set to nil through the owner's `Set`, without being run (`:600-603`). The key is still declared so the owner accepts it (`SavedVariables/DebugTable.lua:15`).
  - When `Tests.DebugSwitchedByRun` is set, the flag is cleared and `advanced.debugInfo` is set to false, with a printed line (`Tests/Tests.lua:612-617`). This is skipped while a matrix plan is pending (`:604-611`).
  - A matrix plan is dropped 5 s after a login or reload on the plan's character (`:609`) in any of these cases (`:520-531`):
    - a step began and never finished (`plan.Running == plan.Index`, `:524-527`);
    - the player is in combat;
    - debug mode is off.

    The drop puts the feature switches back from `plan.Restore`, turns debug mode off if the plan turned it on, and sets `Matrix.Pending = nil` (`:492-499`).
  - `Tests.History` is cut to `keep` entries (`:115-119`): 10, or more during a `/kaftest run` or a pending matrix (TEST-003; `:608`).
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings` (`advanced.debugInfo` at account scope, `Settings/Declarations.lua:25`; the feature switches)
- **Runs:** every login and reload, for every player (`Tests/Files.xml` is loaded by `Krowi_AchievementFilter.toc:69`). The history cut runs at every suite report.
- **Disagreement, settled:** SV-M33 puts the history cut at login. Its cited lines, `Tests/Tests.lua:115-119`, are the end of the suite report function. TEST-M06 is right: at every suite report.

### M-036 Event reminder records: reset per session, placeholder replaced, ended ones forgotten
- **Sources:** ER-M05, ER-M06, ER-M07, ER-M08; SV-M26 (removed at 19ea0037)
- **Location:** `Features/EventReminders/AlertSystem.lua:5-13,475-493,502-511,641-654,708,754-818`
- **Trigger:** unconditional resets; cleanup; a "fix" of a placeholder
- **What it does:** the four `*Shown` lists are module state, no longer saved (`Features/EventReminders/AlertSystem.lua:5-13`).
  - **Active events**, after `onLoginDelay`, while `eventReminders.enabled` is on (`:756-783`):
    - The pass first marks itself run, so the refresh may remind from then on (`:760`; ER-166).
    - `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` are emptied in place with `wipe` (`:762-763`).
    - For a channel whose trigger is off, every event active now is recorded as shown, with its EndTime or 9999999999 (`:767-776`).
  - **Upcoming holidays**, after `onLoginUpcomingDelay`, while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on (`:785-823`):
    - The pass marks itself run while `eventReminders.enabled` alone is on, before it checks Upcoming Holidays (`:791`; ER-166).
    - `UpcomingCalendarEventPopUpsShown` and `UpcomingCalendarEventChatMessagesShown` are emptied with `wipe` (`:796-797`).
    - For a channel that is off, each upcoming holiday's StartTime is recorded.
  - **The placeholder:** a record holding 9999999999 (no end time known when reminded) is replaced with the event's EndTime once it has one (`:480-481,507-508`).
  - **Every refresh tick:** records in the two active lists whose end time has passed are deleted (`:641-654,668`, from the refresh at `:708`). The upcoming lists are not cleaned.
  - **The old saved copies:** migration 4 deletes the four keys from `KrowiAF_SavedData` once (M-055; `Settings/Conversion.lua:337-338,383-387`).
- **Saved variable(s):** none since 19ea0037 (session lists; until then `KrowiAF_SavedData`)
- **Runs:** every login and reload (resets); on each pass over active events (placeholder); every refresh tick (clean-up)
- **Odd behaviour:** the upcoming lists are not emptied when upcoming reminders are off at that login, but a new session starts with them empty anyway (`Features/EventReminders/AlertSystem.lua:7-12,786-794`).

## F. Timers

### M-037 Event observations: tables created, list capped at 64, a stale learned start ignored
- **Sources:** SV-M27, ER-M01, ER-M02, ER-M03, ER-M04
- **Location:** `Features/EventReminders/Data/EventObserver.lua:36-41,75-84,141-147,182-186,229-236,257`
- **Trigger:** if nil, then set; cap; a version check on the family's definition string
- **What it does:**
  - `savedData.Table("EventObservations")` creates `KrowiAF_SavedData.EventObservations` when nil, at the first `Store()` call of the session (`:36-41`): a watcher run or the Data Manager log (`GetLog`, `:300-302`). It would also make `KrowiAF_SavedData` itself (`SavedVariables/Owner.lua:107-122`).
  - `[region]` and `[region][familyKey] = {Seen = {}}` are created when an observation needs them (`Features/EventReminders/Data/EventObserver.lua:75-84`).
  - When a family and region already hold 64 observations, the oldest (`Seen[1]`) is removed before the new one is appended (`:182-186`).
  - A saved `Anchor` or `RotationAnchor` counts only when its `Definition` equals the family's current one (`:233`). Otherwise the shipped anchor is used.
  - The stale anchor is overwritten, with the new `Definition`, at the next confirmation (ER-M04, `:141-147`). Until then it stays saved (SV-M27). Nothing is deleted.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** every 300 s while reminders are on (Retail); on each new observation; at every lookup and confirmation

## G. On use of a window

### M-038 Last-completed list rebuilt
- **Removed:** at 19ea0037; the list is no longer saved: `RefreshLastCompleted` keeps it in memory by GUID (`SavedVariables/Achievements.lua:223-272`). The saved `KrowiAF_Achievements.LastCompleted` is a retired key (`SavedVariables/Achievements.lua:34`), which migration 4 deletes (`Settings/Conversion.lua:380`, M-055). The Summary's rebuild rule is now the runtime entry WIN-100 (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-348`). Its sources, DATA-M07 and WIN-M03, are Removed too.

### M-039 Summary count falls back to 25
- **Sources:** WIN-M02
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:341`
- **Trigger:** if nil, then the default on read: `addon.Settings.Get("summary.numAchievements") or 25`
- **What it does:** uses 25 when the setting reads nil. Writes nothing.
- **Saved variable(s):** none
- **Runs:** every Summary update

### M-040 Options window: saved table created; the shared `Window` block checked, chosen and written into every Krowi addon
- **Sources:** SET-M04, SV-M30, LIBO-M01, LIBO-M02
- **Location:** `Options/Window/Window.lua:15-19`; `SavedVariables/Owner.lua:107-122`; `Libs/Krowi_Options/Krowi_Options.lua:229-239,258-287,378-381,431-438`
- **Trigger:** if nil, then set; a check on read; the first window build of the session
- **What it does:**
  - `addon.SavedVariables.SavedData.Table("OptionsWindow")` creates `KrowiAF_SavedData.OptionsWindow` when absent, and `KrowiAF_SavedData` itself when the variable is nil (`SavedVariables/Owner.lua:107-122`). Then `.Seen = .Seen or {}`. This runs each time the window asks for its saved table: first open, `IsNew`, `Landing` and `OnSectionShown` (`Options/Window/Window.lua:15-19`).
  - `ReadWindow` copies only the valid fields of `saved.Window` (`Krowi_Options.lua:229-239`):
    - `Point` only when it is `{anchor, anchor, number, number}`;
    - `Size` only when `Size[2]` is a number, with the width coerced by `tonumber(...) or 0`;
    - the four flags only when boolean, `Changed` only when a number.
    - Unknown keys and wrong types are dropped.
  - On the first need, `Shared()` picks the block with the highest `Changed` among all registered tabs' tables (`:258-268`). A block without `Changed` counts as 0; on a tie, the first tab in name order wins.
  - `WriteShared` then replaces `saved.Window` in every registered addon's table with a fresh copy of that block (`:271-277`). Dropped keys are thereby deleted from the saved data.
  - A tab registered after the window exists gets `saved.Window = copy of Shared()`, which overwrites its own (`:379-380`).
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow` (`Window`, `LastSection`, `Seen`), and the same block in every other loaded Krowi addon's table
- **Runs:** the write at the first window build of each session (`:438`), and on every window-state change (`lib.Internal.SetShared`, `:282-287`); the table creation at each open
- **Disagreement, settled:** SV-M30 says the dropped fields leave the file "on the next change". LIBO-M01 says at the first window build. Both happen: `GetFrame` calls `WriteShared()` right after the first build (`Krowi_Options.lua:438`), and `SetShared` calls it on every change (`:286`). LIBO-M01 is the earlier moment.
- **Odd behaviour:** while the saved data's owner is detached (a file from a newer format), the table is made on the session's stand-in and nothing of it is saved (`SavedVariables/Owner.lua:162-172`, SET-M04).

### M-041 Options window height and position clamped on open
- **Sources:** LIBO-M03
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:66,197`; `Libs/Krowi_Options/WindowLayout.lua:168-192`
- **Trigger:** window `Init`, every `OnShow`, a change of UI scale or display size
- **What it does:**
  - The height is raised to at least 560 (`Libs/Krowi_Options/WindowMixin.lua:66`) and lowered to at most screen height / scale (`Libs/Krowi_Options/WindowLayout.lua:183-184`). This is on the frame only; `Size` is not rewritten.
  - When `ApplyWidth(true)` changes the scale or width, it re-anchors the window TOPLEFT to UIParent BOTTOMLEFT and saves that as `Point` (`WindowLayout.lua:174-180,191`).
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.Point`, `.Changed`
- **Runs:** every show, and on scale or resolution events while shown
- **Odd behaviour:** just opening the window on another screen or scale can rewrite the saved `Point`.

### M-042 A missing `WideView` means on
- **Sources:** LIBO-M04
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:71`
- **Trigger:** `Init` with a block that has no `WideView` (data from before 2.2, or never toggled)
- **What it does:** treats nil as true. Nothing is written until the player toggles it.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.WideView` (read only)
- **Runs:** every window build

### M-043 A dropdown's stale value repaired while its row is drawn
- **Sources:** LIBO-M05
- **Location:** `Libs/Krowi_Options/RowMixins.lua:392-421`
- **Trigger:** a dropdown whose saved value meets every one of these:
  - it is not among its current choices;
  - it is not nil and not its default;
  - the option has no Placeholder and no Confirm.
- **What it does:**
  - Calls the addon's `option:Set(default)`, or the first choice when there is no default, while the page draws the row.
  - It does this once per stale value (the `Repaired`/`RepairedFrom` guard).
  - It lights the reload bar when the option needs a reload (`RowMixins.lua:418`; `ChangedQuietly` at `:215-217`).
- **Saved variable(s):** whatever the option writes; in KAF, through the AceConfig setter (`Options/Window/Source.lua:191-199`), into `addon.Settings`
- **Runs:** every draw or refresh of such a row
- **Odd behaviour:** the player is not told.

### M-044 Number of search previews clamped to the window height
- **Sources:** SET-M03
- **Location:** `Options/Layout.lua:386-391`; called from `Options/Layout.lua:393-398` and `:1430`
- **Trigger:** clamp
- **What it does:** recomputes the slider maximum of `searchBox.numberOfSearchPreviews` as `17 + floor(heightOffset / 29)` (`Options/Options.lua:100-103`). When the saved count is above it, sets the count to the maximum.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["searchBox.numberOfSearchPreviews"]`)
- **Runs:** on every change of `window.achievementFrameHeightOffset`, and after an options-profile action before the achievement window has loaded. Not at login: `PostLoad` only sets the maximum (`Options/Layout.lua:35`).
- **Odd behaviour:** a smaller window silently lowers the saved count (SET-C07).

### M-045 Stray housing-context key bindings removed
- **Sources:** SET-M06
- **Location:** `Options/Options.lua:77,89-96`
- **Trigger:** clean-up after an old bug: an older version passed the slot as the binding context, which bound keys in the "HousingEditor" contexts
- **What it does:** whenever a key binding row is set, removes every key the command has in the `HousingEditor` and `HousingEditorBasicDecorMode` binding contexts (unless that is the command's own context), then saves the bindings.
- **Saved variable(s):** none (the game's key bindings)
- **Runs:** on every key binding change through `options.SetKeyBinding`, only where `Enum.BindingContext` exists

### M-046 Map Verifier: defaults, cursor repair, import replaces the tables
- **Sources:** SV-M31, GUI-M01, GUI-M02
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-89,186-196,636-642,1255-1264`; `SavedVariables/MapVerifier.lua:22-29`
- **Trigger:** if nil, then set; a "fix" of a cursor on an unknown map; replace on import
- **What it does:**
  - On every `GetData()` call, the owner's `Whole()` creates `KrowiAF_MapVerifier` as `{}` when nil, without a `Version` (`SavedVariables/MapVerifier.lua:22-29`). `GetData` then sets each missing field (`Gui/MapVerifier/MapVerifierMixin.lua:79-87`):
    - `Cursor = 1`, `RangeStart = 1`, `RangeEnd = 3000`;
    - `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments` as `{}`.
  - When the saved `Cursor` is not a valid map id on this client, it is moved to the next valid id after `Cursor - 1` within the cached range. It stays when there is none (`:189-193,1259-1262`).
  - Import wipes and refills `Maps`, `Links`, `Expansions`, `ParentOverrides`, `NameOverrides` and `Comments`. The cursor and range are kept (`:636-642`).
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** at every use of the tool (on show and on every action), never at login; the tool opens only in debug mode
- **Odd behaviour:** while the owner is detached (a saved `Version` above 1), the defaults go into the session's stand-in instead (`SavedVariables/Owner.lua:88-90,162-172`, GUI-M01).

## H. On a player action

### M-047 Copy the watched achievements to the current character
- **Sources:** DATA-M10
- **Location:** `Data/SpecialCategories.lua:94-101`; `SavedVariables/Achievements.lua:282-288`
- **Trigger:** player action: an options button (`Options/Layout.lua:153-159`), disabled while `categories.watchList.characterSpecific` is off (`:158`)
- **What it does:**
  - Sets `Watched[id][characterId] = true` for every key of `Watched`, where `characterId` is the player's registry id. Account-wide entries and other characters' entries are copied alike.
  - Then it reloads the Watch List (`Data/SpecialCategories.lua:100`), which runs M-030.
  - It does nothing without a player GUID (`:96-98`), and deletes nothing itself.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on click
- **Odd behaviour:**
  - It pulls in other characters' choices, though the code's comments say account-wide only (DATA-C08; `SavedVariables/Achievements.lua:281`).
  - For a character with no id yet, the write would index with nil and raise. The login upsert gives the id before the player can click (SV slice Notes; `Krowi_AchievementFilter.lua:77-79`).

### M-048 Clear the watched achievements
- **Sources:** DATA-M11
- **Location:** `Data/SpecialCategories.lua:87-91`; `Data/SpecialCategoryAchievements.lua:166-171`; `SavedVariables/Achievements.lua:290-321`
- **Trigger:** cleanup when a Watch List root empties; player action (`Options/Layout.lua:97`, the Watch List's clear-all, refused with a chat line before the special categories exist, `:88-91`)
- **What it does:**
  - Calls `SetWatched(achievement, false)` for every id in `Watched`.
  - That removes the current scope's mark (the character's id, or `AccountWide`), and the entry once it is empty.
  - For an id without an achievement object, `SetWatched` returns at once, so those entries stay (`SavedVariables/Achievements.lua:293-295`).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on an unwatch that leaves a Watch List root's `Achievements` or `Children` list empty; on the options action

### M-049 Data Manager: Ignore, Delete and Import
- **Sources:** SV-M25, FEAT-M01, FEAT-M07; DATA-M19 (removed at 19ea0037)
- **Location:** `Features/DataManager/Characters.lua:90-122`; `Features/DataManager/Transfer.lua:112-145`; `SavedVariables/SavedData.lua:128-175,249-265`; `SavedVariables/Achievements.lua:177-221`
- **Trigger:** player action; if nil, then set on import
- **What it does:**
  - **Ignore:** sets `Ignore` and the three `ExcludeFrom*` flags (`SavedVariables/SavedData.lua:166-175`), and deletes the character's `NotCompleted` slots (`Features/DataManager/Characters.lua:100-102`; `SavedVariables/Achievements.lua:186-192,201-206`).
  - **Un-ignore:** clears them, and walks the cache again when it is the logged-in character (`Features/DataManager/Characters.lua:104-107`).
  - **Ticking a tooltip box:** clears `Ignore` (`SavedVariables/SavedData.lua:152-163`).
  - **Delete** (never the logged-in character, `Features/DataManager/Characters.lua:112-122`): the owner's `Delete` (`SavedVariables/SavedData.lua:130-143`) runs `DeleteCharacter(id)` (`SavedVariables/Achievements.lua:209-221`):
    - the id is removed from every `Completed[id].EarnedBy`. `FirstCompletedOn` is kept, even when only that character set it (`:177-184`);
    - the id's slot is removed from every `NotCompleted` row; the rows stay (`:186-192`);
    - the id's mark is removed from every `Watched` entry, and an entry left empty is deleted (`:212-220`).

    Then the session lookups forget the id, and the `CharacterList` entry is removed. The id is never given again (M-021).
  - **Import** (`Features/DataManager/Transfer.lua:125`; the owner's `PutImportedCharacter`, `SavedVariables/SavedData.lua:252-265`):
    - The export's entry replaces the GUID's record.
    - Its `Id` is the id the replaced record had, else the next one through `GiveId` (`:259-260`, FEAT-M07). So a replace keeps the character's id, with its earned dates, progress and Watch List marks; a new or deleted-then-imported character gets a new id.
    - When the imported `Character` has no `Name` or `Realm`, it splits the GUID on "-": `Realm` becomes the second part and `Name` the third (`:261-263`).
    - Then the earned dates and the progress are written (`Features/DataManager/Transfer.lua:132-143`), each progress slot starting over (M-028).
- **Saved variable(s):** `KrowiAF_SavedData` (`CharacterList`, `NextCharacterId`), `KrowiAF_Achievements`
- **Runs:** on the player's action
- **Odd behaviour:**
  - For a `Player-<server id>-<hex id>` GUID, the import fallback gives the numeric server id as the realm and the hex id as the name, as M-005 does.
  - A replace merges rather than replaces: it does not clear the id's earlier records, so existing earned dates win (`SavedVariables/Achievements.lua:75`) and achievements absent from the export stay (FEAT-C01).

### M-050 Character record delete without a caller
- **Removed:** at 19ea0037; the owner's `Delete` replaced it, and it also deletes the character's achievement records and Watch List marks (`SavedVariables/SavedData.lua:128-143`). Its caller is the Data Manager's Delete (`Features/DataManager/Characters.lua:118-122`, M-049). Its source, DATA-M20, is Removed too.

### M-051 `/kafwhere` record list created, and cleared on request
- **Sources:** ROOT-M06, SV-M35, ROOT-M12
- **Location:** `Globals.lua:197-201,240`; `SavedVariables/DebugTable.lua:28-42`
- **Trigger:** if nil, then set; cleanup on command
- **What it does:**
  - `/kafwhere`: the owner's `AddWhere` takes `Table("Where")`, which creates `KrowiAF_DebugTable` and `.Where` when nil, and appends a record (`SavedVariables/DebugTable.lua:28-32`).
  - `/kafwhere clear`: the owner's `ClearWhere` sets `Where` to nil, deleting every record, and prints how many there were; 0 when the key was nil (`Globals.lua:197-201`; `SavedVariables/DebugTable.lua:35-42`). The other keys of `KrowiAF_DebugTable` stay.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on each `/kafwhere`, in debug mode only (`Globals.lua:193-196`)
- **Odd behaviour:** no cap other than the clear, and the addon never reads the records back (ROOT-019 LEAK).

### M-052 Test tables created on first use
- **Sources:** TEST-M03
- **Location:** `Tests/Tests.lua:42,106,115,482`; `Tests/Pictures.lua:361-365,880`; `SavedVariables/Owner.lua:105-138`
- **Trigger:** if nil, then set
- **What it does:**
  - The owner's `Table` makes `KrowiAF_DebugTable` when missing, and the key's table when missing. It does this for `.Tests` (`Tests/Tests.lua:42`), `.Pictures` (`Tests/Pictures.lua:880`) and `.PicturesRestore` (`Tests/Pictures.lua:362`).
  - `.PicturesRestoreProfile` is set through `Set` to `CurrentProfile("options")` when `Get` finds it nil (`Tests/Pictures.lua:363-365`). `Set` also makes `KrowiAF_DebugTable` when missing (`SavedVariables/Owner.lua:129-136`).
  - `.Tests.Runs`, `.Tests.History` and `.Tests.Matrix` each get `or {}` in place (`Tests/Tests.lua:106,115,482`).
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on first use: any `/kaftest login`, report, run or pictures step
- **Odd behaviour:** `/kaftest login off`, `/kaftest matrix` and `/kaftest matrix stop` create `.Tests` before any debug-mode check (TEST-C01, `Tests/Tests.lua:459,502,579`).

### M-053 Reminder records made for the chat-pass test scenarios
- **Removed:** at 19ea0037; the chat-pass scenarios write into the alert system's in-memory lists `alertSystem.Shown` and remove only their own entries (`Tests/Events.lua:541,564-567`; `Features/EventReminders/AlertSystem.lua:7-13`), so no saved table is made or cleared (TEST-036). Its source, TEST-M08, is Removed too.

## I. At logout and on each settings write

### M-054 Settings store pruning: defaults never saved, objects saved as their difference
- **Sources:** SET-M05, SV-M13
- **Location:** `Settings/Store.lua:185-198,243-274,289-301,361-373,459,471,493-498,533-536`
- **Trigger:** cleanup on write; the save at logout
- **What it does:**
  - **On each write:**
    - A value set to its default, or to nil, is removed.
    - A map entry equal to its registered default is removed, and a map key left empty is removed.
  - **At `PLAYER_LOGOUT`:** every object built this session (in any options or filters profile, and account objects) is replaced by `Diff(live, default)`. Fields equal to the default are dropped, and an object equal to its default is removed.
  - **`CopyProfile`:** does the same diff for the source profile (`:471`).
  - **`SetProfile` to "Default":** deletes the character's `ProfileOf` entry (`:459`).
  - **`DeleteProfile`:** sends that profile's characters back to Default (`:493-498`).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** on each write; at every logout
- **Odd behaviour:**
  - Values changed by editing a live object (sort priority, sort reverse, filter menu) fire no settings-change event (WIN slice Notes, `Settings/Store.lua:348-349`).
  - Because of the diff, any default that changes in a new version changes what every player sees who never touched it (ROOT-C03, M-016).