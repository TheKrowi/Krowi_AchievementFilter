# Migrations and saved-data upkeep of Krowi_AchievementFilter

Every migration the twelve slices recorded (109 source items, `work/migrations-raw.md`), merged into 54 items. An item lists every source id that describes it. Line numbers are those of baseline commit `71729da4`.

The items run in load order:

- **A.** `ADDON_LOADED` of the addon, the migrations runner (`Krowi_AchievementFilter.lua:24`).
- **B.** The rest of `ADDON_LOADED`, in the order of `Krowi_AchievementFilter.lua:25-54`.
- **C.** The load of `Blizzard_AchievementUI` (`Krowi_AchievementFilter.lua:57-76`).
- **D.** `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:78-112`).
- **E.** `PLAYER_ENTERING_WORLD`.
- **F.** Timers.
- **G.** On use of a window.
- **H.** On a player action.
- **I.** At logout and on each settings write.

An item that also runs at a later moment sits at its first moment.

"Disagreement" marks two workers who described the same thing differently. Each was re-checked in the code, and the right reading is named.

## A. ADDON_LOADED: the migrations runner

### M-001 Migration runner and `KrowiAF_Settings.Version`
- **Sources:** SV-M01
- **Location:** `Settings/Migrations.lua:360-379,383-399`; called at `Krowi_AchievementFilter.lua:24`
- **Trigger:** version check (`Version` < n), before any setting is read
- **What it does:**
  - Builds `sv` from the six saved variables and walks `Steps` in order.
  - Step 1 always runs its own function (`RunFirst`), which returns "current" once `Version` >= 1.
  - Step n > 1 runs only when `Version == n-1`.
  - The walk stops at the first step that does not reach its number, or on "failed", "error" or "waiting".
  - Afterwards it sets `KrowiAF_Settings = sv.Settings or {}`. It writes back `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` (nil once cleared), then calls `Store.Load` (M-012).
  - A first install walks all three steps in one load.
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`. `KrowiAF_SavedData` and `KrowiAF_Achievements` are changed in place.
- **Runs:** every load
- **Odd behaviour:** none recorded beyond M-008 and M-011.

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
- **Sources:** SV-M06 (also in the DATA slice's Notes, `Settings/Migrations.lua:72-104`)
- **Location:** `Settings/Migrations.lua:89-106`
- **Trigger:** a run-once mark, `KrowiAF_SavedData.Verifications.AchievementsData`; Retail only (`context.IsMainline`)
- **What it does:**
  - For every `KrowiAF_Achievements.Completed[id]` whose game flags say account-wide, it deletes `EarnedBy`.
  - It deletes every account-wide `NotCompleted[id]`.
  - It sets `Verifications.AchievementsData = true`, creating `Verifications` when needed.
  - It does nothing when `KrowiAF_SavedData` is not a table (a fresh install).
- **Saved variable(s):** `KrowiAF_Achievements`, `KrowiAF_SavedData`
- **Runs:** once; the mark lasts until M-007 removes `Verifications`

### M-007 Migration 1, step: the old variables and the old marks cleared
- **Sources:** SV-M07
- **Location:** `Settings/Migrations.lua:129-135`
- **Trigger:** migration 1 passed with `ClearOld`
- **What it does:**
  - `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` become nil.
  - `KrowiAF_SavedData.Build`, `.Version`, `.Fixes` and `.Verifications` become nil.
- **Saved variable(s):** `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData`
- **Runs:** once (`:197,251`)

### M-008 Migration 1: the failure record and the retry after an addon update
- **Sources:** SV-M08
- **Location:** `Settings/Migrations.lua:166-203,215-228,236-243,255-261`; touched-tracking at `Settings/Store.lua:103-117,348-372,555`; chat line at `Krowi_AchievementFilter.lua:80-82`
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
  - So a file with any unread leaf fails at every update, migrations 2 and 3 never run, and the chat line "Settings Move Failed" prints every session.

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
- **Sources:** SV-M10 (also in the ROOT slice's Notes, `Settings/Migrations.lua:294-332`)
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
- **Location:** `Settings/Migrations.lua:335-351`
- **Trigger:** an error in step n > 1
- **What it does:**
  - On an error it writes `MigrationFailed = {Step = n, AddonVersion, Error}`. `Version` stays n-1, so the step runs again at the next load.
  - On a later pass the record is removed when its `Step` is n.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load while failing
- **Odd behaviour:** no chat line, unlike M-008.

### M-012 Settings store load: missing sections and the current profile created
- **Sources:** SV-M12, SET-M01
- **Location:** `Settings/Store.lua:540-553`, run through `Settings/Migrations.lua:398`
- **Trigger:** if nil, then set
- **What it does:**
  - Creates `Account` when it is missing, and `Options` and `Filters` with their `Profiles` and `ProfileOf`.
  - In each system, the character's current profile (`ProfileOf[character]`, or "Default") gets an empty table when it is missing.
  - Deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load
- **Odd behaviour:** the character key is `"<name> - <realm>"` (`Settings/Store.lua:542`), not the GUID that `CharacterList` uses (SV-004).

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
- **Location:** `Api/TabDataApi.lua:23-36,160-183`
- **Trigger:** if nil, then set; a registered tab not yet listed in `KrowiAF_SavedData.Tabs`
- **What it does:**
  - Creates `KrowiAF_SavedData`, `.TabKeys` and `.Tabs` when nil.
  - Appends `{AddonName, Name, BindingName}` to `Tabs`, and `"<addon display> - <tab display>"` to `TabKeys`.
  - The new index becomes the tab's default order.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, once per registered tab (`Krowi_AchievementFilter.lua:32`); only a new tab changes data
- **Odd behaviour:** an existing row is never updated. Its `BindingName` and its label, localised once at insert (`Api/TabDataApi.lua:32`), stay as they were first written.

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
- **Sources:** SV-M16, DATA-M14 (also in the SET slice's Notes, `Gui/Gui.lua:326-360`)
- **Location:** `Gui/Gui.lua:326-360,384-402`
- **Trigger:** cleanup at the first `gui:TabsOrderGetActiveKeys` of a session
- **What it does:**
  - Walks every addon in `tabs.order`: the registered defaults plus the current profile's saved entries (SV-M16; `Gui/Gui.lua:328`). For each one that is neither `Blizzard_AchievementUI` nor loaded (`C_AddOns.IsAddOnLoaded`, `:329`):
    - `RemoveEntries("tabs.order")` and `RemoveEntries("tabs.show")` in the current options profile (`:338-339`);
    - removes its rows from `KrowiAF_SavedData.Tabs` and `TabKeys` (`:340-345`).
  - Then it rewrites `tabs.order` as 1..n in the old sort order (`:349-357`). Only values that differ from the registered default are saved.
- **Saved variable(s):** `KrowiAF_SavedData` (`Tabs`, `TabKeys`), `KrowiAF_Settings` (`tabs.order`, `tabs.show`)
- **Runs:** once per session
- **Timing, re-checked:** the first call is not at `PLAYER_LOGIN`, which SV-M16 names (`Globals.lua:290`). It is during `ADDON_LOADED`:
  - `general.PostLoad` calls `addon.Gui:TabsOrderGetActiveKeys()` (`Options/General.lua:16-18`);
  - `options:Load` runs `PostLoad` (`Options/Options.lua:28-29`);
  - `options:Load` is called at `Krowi_AchievementFilter.lua:36`.
  - The other callers are `Api/TabDataApi.lua:86,101,130`, `Gui/Gui.lua:252` and `Options/General.lua:347`.
- **Odd behaviour:**
  - A plugin addon disabled for one login loses its tab's order, its visibility and its binding row for good, and the indices of later tabs shift (DATA-M14).
  - Rows of an unloaded addon stay in `Tabs`/`TabKeys` when the current profile has no `tabs.order` entry for it, since it is then not walked (SV-004 LEAK).
  - Not established: whether a tab addon that loads after KAF already counts as loaded at this point in KAF's own `ADDON_LOADED`. Not checked in game.

### M-018 First-time set-up: KAF's Achievements tab swapped with Blizzard's
- **Sources:** SV-M17, DATA-M15, DATA-M21
- **Location:** `Gui/Gui.lua:362-382,392-398`
- **Trigger:** `KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched` is nil
- **What it does:**
  - Creates `FirstTimeSetUp` when missing (`:392`).
  - Finds the rows of Blizzard's and KAF's "Achievements" tabs in `KrowiAF_SavedData.Tabs`; each index defaults to 1 when not found (`:363-371`).
  - Writes each index as the other tab's `tabs.order` value (`:372-373`), and sets `window.microButtonTab` to KAF's index (`:374`).
  - Sets `AchievementTabsSwitched = true` and `YBindingPending = true` (`:396-397`).
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; `KrowiAF_Settings` (`tabs.order`, `window.microButtonTab`), current options profile only
- **Runs:** once per account, in the same first call as M-017 (at `ADDON_LOADED`)
- **Odd behaviour:**
  - Errors are printed and swallowed (`:377-382`).
  - Only the profile current at that moment gets the swap. The mark is account-wide, so other profiles keep Blizzard's tab on the micro button (SV-C02).

### M-019 Calendar first weekday filled from the game
- **Sources:** SET-M02
- **Location:** `Options/Layout.lua:19-30`; called from `layout.PostLoad` (`Options/Layout.lua:32-36`, mayLoad true) and after a profile action (`Options/Layout.lua:1423-1425`, mayLoad false)
- **Trigger:** `calendar.firstWeekDay` outside 1..7 (the declared -1)
- **What it does:**
  - **In `PostLoad`:** loads `Blizzard_Calendar` when it is not loaded (the code's comment there reads "breaks Blizzard_Calendar", `:27`). Then sets the current options profile's value to `CALENDAR_FIRST_WEEKDAY`.
  - **After a profile switch, copy or reset:** sets it only when `Blizzard_Calendar` is already loaded. Otherwise it leaves -1 for the next load.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["calendar.firstWeekDay"]`)
- **Runs:** every load, and after every options-profile action
- **Timing, re-checked:** SET-M02 says "at login". `PostLoad` runs from `options:Load` (`Options/Options.lua:28-29`), which is called during `ADDON_LOADED` (`Krowi_AchievementFilter.lua:36`). The code's comment calls that load "the login" (`Options/Layout.lua:16-17`).
- **Odd behaviour:** the section's Defaults puts -1 back. The calendar then computes with -1 until the next load (SET-C03).

### M-020 Pop Out records: table and entries created, log capped, a looping chain cut, closed ones removed
- **Sources:** SV-M28, FEAT-M02, FEAT-M03, FEAT-M04, FEAT-M05, FEAT-M06
- **Location:** `Features/PopOut/AchievementPopout.lua:26-37,62-65,127-131,220-231,297-316`
- **Trigger:** if nil, then set; caps; a "fix" of a looping `SnappedParentId`; cleanup
- **What it does:**
  - **The table:** `KrowiAF_SavedData.AchievementPopouts` is created when nil, at every `SavedPopouts()` call: open, move, close and Load (`:62-65`).
  - **On open:** with persistence on, an achievement opened without a saved entry gets `{}`, so a later snap can save its parent (`:127-131`).
  - **The log:** `PopoutLifecycleLog` is created when nil, gets one line appended, and is cut to the newest 40 lines (`:31-36`). This happens at `ADDON_LOADED` (Start), after the data load (Load) and at `PLAYER_LOGOUT`, while Pop Out is started.
  - **On every hide:** `PopoutHideDebug` is created when nil and written (`:221`). It is never pruned.
  - **At login:** with persistence on and at least one saved Pop Out, each saved `SnappedParentId` chain is walked after the data load. Where it loops back to an id already seen, that entry's `SnappedParentId` becomes nil, and a debug line is logged (`:297-316`).
  - **On close:** a Pop Out the player closes loses its saved entry. One hidden for another reason keeps it.
- **Saved variable(s):** `KrowiAF_SavedData` (`AchievementPopouts`, `PopoutLifecycleLog`, `PopoutHideDebug`)
- **Runs:** as listed per part
- **Odd behaviour:**
  - An entry whose achievement id is not in the data is kept for ever (`:283-291`).
  - With persistence off, saved entries stay unread (FEAT-026 LEAK).
  - `PopoutHideDebug` grows with every achievement ever popped out (FEAT-028 LEAK).

### M-021 Character list created; the logged-in character upserted at each walk
- **Sources:** DATA-M01, DATA-M02, SV-M20
- **Location:** `Data/SavedData/CharacterData.lua:6-21`; `Data/AchievementCache.lua:222-223`
- **Trigger:** if nil, then set; overwrite
- **What it does:**
  - **At `ADDON_LOADED`:** `CharacterData.Load` creates `KrowiAF_SavedData.CharacterList` when nil (`CharacterData.lua:7`, from `SavedData.lua:7`, from `Krowi_AchievementFilter.lua:41`).
  - **At each cache walk:** `Upsert` creates `CharacterList[guid] = {}` when missing. It overwrites `Name`, `Realm`, `Class` and `Faction` with the current values. Since the key is the GUID, a rename or faction change under the same GUID updates the record.
  - It sets `Points = Points or -1`, then `Points = 0` before the walk adds the character's earned points again (`AchievementCache.lua:223`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** the list at every load; the upsert at every cache walk (each login and each Data Manager rebuild)
- **Disagreement, settled:** SV-M20 runs the upsert "every load (`CharacterData.Load`)". The code shows that `Load` only creates the list (`CharacterData.lua:6-8`), and the upsert is called only from the walk (`AchievementCache.lua:222`). DATA-M01 and DATA-M02 are right.

### M-022 `KrowiAF_Achievements` and its four sub-tables created
- **Sources:** SV-M21, DATA-M03
- **Location:** `Data/SavedData/AchievementData.lua:18-24`
- **Trigger:** if nil, then set
- **What it does:** creates `KrowiAF_Achievements`, `.Completed`, `.NotCompleted`, `.LastCompleted` and `.Watched` when nil. Deletes nothing.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every load

### M-023 Minimap icon `hide` rewritten from `minimap.showIcon`
- **Sources:** ROOT-M09, LIBS-M01
- **Location:** `Krowi_AchievementFilter.lua:47-49`; `Libs/Krowi_Util/Icon.lua:52-54`
- **Trigger:** every load, unconditional
- **What it does:** sets the saved `minimap.icon.hide` to `not minimap.showIcon`, in the live saved table, before the icon is registered. Before: whatever `hide` was saved, possibly stale, since `Icon:Show`/`Hide` never write it. After: `hide` matches `minimap.showIcon`. Deletes nothing; `minimapPos` and `lock` are not touched.
- **Saved variable(s):** `KrowiAF_Settings.Options.Profiles[<profile of the logged-in character>]["minimap.icon"]`, written back at logout as a difference from `{ hide = true }`
- **Runs:** every load
- **Odd behaviour:** the saved `hide` is never read anywhere else (LIBS-045 LEAK). LibDBIcon stays bound to the profile current at this load (SET-C05, LIBS-C01).

### M-024 Browsing history from versions up to 100.3 dropped
- **Sources:** ROOT-M01, SV-M14
- **Location:** `BrowsingHistory.lua:9-13`
- **Trigger:** cleanup of a field older versions wrote and never read
- **What it does:** creates `KrowiAF_SavedData` as `{}` when nil, then sets `KrowiAF_SavedData.BrowsingHistory = nil`, deleting any records there.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (`Krowi_AchievementFilter.lua:50`)

### M-025 Taint diagnostics sessions created and capped at 5
- **Sources:** ROOT-M05, SV-M32
- **Location:** `TaintDiagnostics.lua:153-174`
- **Trigger:** if nil, then set; cap
- **What it does:** creates `KrowiAF_DebugTable`, `.TaintDiagnostics` and `.Sessions` when nil. Appends this session, then removes the oldest until at most 5 remain.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load while `advanced.taintDiagnostics` is on (default on, `Settings/Declarations.lua:29`)
- **Odd behaviour:** each session saves the character name, the realm and the full list of loaded addons (SV-001 LEAK).

## C. Load of Blizzard_AchievementUI

### M-026 Faction filters reset to the logged-in character's faction
- **Sources:** ROOT-M08, SV-M36, WIN-M01
- **Location:** `Filters.lua:93-110`; called from `Gui/WindowFrames/FilterButton/FilterButton.lua:21-22`, which `Gui/Gui.lua:104` calls when the window's GUI loads
- **Trigger:** setting `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`)
- **What it does:** in the current filter profile's live `filters` object, sets `Faction = {Neutral = true, Alliance = addon.Faction.IsAlliance, Horde = addon.Faction.IsHorde}`. It does this for the root set, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]`. It overwrites what the player set and deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[<profile>].filters`), saved at logout as part of the profile's diff (`Settings/Store.lua:361-373`)
- **Runs:** once per session, at the first load of `Blizzard_AchievementUI`
- **Odd behaviour:**
  - A filter profile that Alliance and Horde characters share is rewritten to the faction of whoever opened the window last.
  - A hand-set faction filter lasts only until the next session.
  - `addon.Faction` is read once at file load (`Krowi_AchievementFilter.lua:9-12`). ROOT-C04 holds the hypothesis that a Pandaren who picks a faction gets both faction filters off until a reload.

### M-027 Window positions: the table created and fixed default positions written
- **Sources:** SV-M29, DATA-M17, DATA-M18, GUI-M03
- **Location:** `Gui/Gui.lua:13-20,443-457`; `Gui/MovableFrames.lua:51`; `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-281`; `Gui/TextFrame/TextFrameMixin.lua:33-35,53-61`; `Options/Layout.lua:346-366,549-576`
- **Trigger:** if nil, then set; reset
- **What it does:**
  - `KrowiAF_SavedData.RememberLastPosition` is created when nil, on each position read or write.
  - When a frame has no saved entry, `SetFrameToLastPosition` calls its `ResetPosition` (`Gui/Gui.lua:449-451`). That writes a fixed value into the saved table:
    - `AchievementWindow {X = 96, Y = -116}`;
    - `Calendar {X = 150, Y = -80}`, which overwrites the whole entry, so any earlier `Point` is lost (GUI-M03).
  - Turning a "Remember position" toggle off, or the Reset button, resets that window's saved position.
- **Saved variable(s):** `KrowiAF_SavedData` (account-wide)
- **Runs:** at the first placement of each frame (window and calendar at `Blizzard_AchievementUI` load); on a toggle off or a Reset; the text window at every show
- **Disagreement, settled:** for the text window, SV-M29 says the default is written when the position is missing. `KrowiAF_TextFrameMixin:OnShow` calls `ResetPosition` on every show (`Gui/TextFrame/TextFrameMixin.lua:33-35`), and `ResetPosition` always writes `{X = 0, Y = 0, Point = "CENTER"}` (`:53-59`). DATA-M18 is right: every show.
- **Odd behaviour:**
  - A default position and a remembered one look the same in the file (GUI-014 LEAK).
  - `SetFrameToLastPosition` applies any stored position whatever the "Remember position" toggle says (SET-C08).

## D. PLAYER_LOGIN

The chat line of M-008 prints first (`Krowi_AchievementFilter.lua:80-82`). Then the data load runs (`addon.Data:LoadOnPlayerLogin`, `:84`).

### M-028 Progress records rewritten at each walk, removed once earned
- **Sources:** SV-M22, DATA-M05, DATA-M06
- **Location:** `Data/SavedData/AchievementData.lua:45-53,70-76`
- **Trigger:** overwrite; cleanup
- **What it does:**
  - For each achievement that is not completed, not account-wide and whose character is not marked `Ignore`, the walk sets `NotCompleted[id][guid] = {}` and writes the criteria again. Criteria indices that no longer exist go.
  - When the character earns the achievement, `NotCompleted[id][guid]` is set to nil.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk, and on every earn
- **Odd behaviour:** empty `NotCompleted[id]` tables are not removed.

### M-029 `FirstCompletedOn` keeps the earliest date
- **Sources:** DATA-M04
- **Location:** `Data/SavedData/AchievementData.lua:37-43`
- **Trigger:** a "fix" of old data on each write
- **What it does:** `FirstCompletedOn = min(FirstCompletedOn, epoch)`, so an earlier date from any character replaces a later one. A per-character `EarnedBy[guid]` date is never changed once set (`:46`).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk and every earn
- **Odd behaviour:** because `EarnedBy` never changes, an imported older export cannot correct a date (FEAT-C01).

### M-030 Watched list: unknown ids deleted, empty entries removed
- **Sources:** SV-M23, DATA-M08, DATA-M09
- **Location:** `Data/SavedData/AchievementData.lua:249-252,261-281,288`; `Data/SpecialCategories.lua:100-103`
- **Trigger:** cleanup
- **What it does:**
  - When the Watch List loads (its `LoadData`, `Data/SpecialCategories.lua:100-103`) or reloads, every `Watched[id]` with no achievement object this session is set to nil, with every character's mark and the account-wide mark (`Data/SavedData/AchievementData.lua:277-279`).
  - After an unwatch, `Watched[id]` is set to nil when it holds no key (`:249-252`).
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** at every login, in `addon.SpecialCategories.LoadData`, which `FinishCacheBuild` calls once the cache walk has ended (`Data/Data.lua:150-152`). Also at each Watch List reload (`Options/Layout.lua:76,147` and `CopyAccountWideToCharacter`), and on each unwatch.
- **Odd behaviour:**
  - The reload is gated only on the special categories (`Data/SavedData/AchievementData.lua:288`), not on the walk. `TriggerOnSpecialCategoriesLoaded` fires before the walk starts (`Data/Data.lua:179-181`).
  - So a reload between `TriggerOnSpecialCategoriesLoaded` and the end of the walk would delete the marks of watched ids the walk has not created yet: ids the game knows but the data does not have.
  - This is evident in the code but not verified in game (DATA-M08).
  - Elsewhere, `SetWatched(..., false)` indexes `Watched[id]` without a nil check (SV slice Notes, `Data/SavedData/AchievementData.lua:244,246`).

### M-031 Excluded list: table created on exclude, unknown ids deleted, table removed when empty
- **Sources:** SV-M24, DATA-M12, DATA-M13, ROOT-M07
- **Location:** `Objects/Achievement.lua:137-149`; `Data/SpecialCategories.lua:6-18,25-27`; `Data/SpecialCategoryAchievements.lua:244-249`; `Options/Layout.lua:199-218`
- **Trigger:** if nil, then set; cleanup
- **What it does:**
  - `Exclude` creates `KrowiAF_SavedData.ExcludedAchievements` when nil. `Include` returns early when it is nil (`Objects/Achievement.lua:137-149`).
  - When the Excluded list loads, ids with no achievement object this session are deleted (`Data/SpecialCategories.lua:11-17`).
  - An include that empties the table sets it to nil (`Data/SpecialCategoryAchievements.lua:244-249`).
  - "Include all" in the options sets it to nil (`Options/Layout.lua:207,217`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at every login after the walk (Excluded `LoadData`, through `Data/Data.lua:151`); on each rebuild from the options (`Options/Layout.lua:80,191`); on each exclude and include
- **Odd behaviour:** an achievement missing from the data for one session loses its exclusion for good (DATA-C06).

### M-032 Micro-button tab index repaired when past the end
- **Sources:** ROOT-M04, SV-M19
- **Location:** `Globals.lua:289-302` (the repair at `:291-297`)
- **Trigger:** `window.microButtonTab > #KrowiAF_SavedData.Tabs`
- **What it does:** after the tab clean-up (M-017, `Globals.lua:290`), sets `window.microButtonTab` to the index of KAF's Achievements tab.
- **Saved variable(s):** `KrowiAF_Settings` (`window.microButtonTab`, current options profile)
- **Runs:** every login (`Krowi_AchievementFilter.lua:93`). Also on a change of the micro-button option (`Options/General.lua:348-351`) and after an options-profile switch (`Options/General.lua:564-567`), as ROOT-M04 adds; SV-M19 names only the login.
- **Odd behaviour:** an index that is in range but points at a different tab after a removal is left alone.

### M-033 Picture-run settings restored, old key names renamed, runs capped
- **Sources:** SV-M34, TEST-M04, TEST-M07
- **Location:** `Tests/Pictures.lua:837-873,877-885`
- **Trigger:** rename and restore at `PLAYER_LOGIN`; cap
- **What it does:**
  - Each value in `KrowiAF_DebugTable.PicturesRestore` is written back with `Settings.Set`, but only when `PicturesRestoreProfile` is the current options profile.
  - A key without a dot, written by a run from before the settings store (such as `"WarbandHeaderColor"`), is mapped through `Renames.Values["Achievements." .. key]`. A key with no mapping is skipped, and its value is dropped with the journal (`Tests/Pictures.lua:859`).
  - Then both keys are cleared.
  - At the start of each `/kaftest pictures` run, the new run is appended to `Pictures` and the oldest are removed until 5 remain (`:880-884`).
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** at every `PLAYER_LOGIN` while a journal is left, and at the end of a pictures run (restore); per pictures run (cap)

### M-034 First-time set-up: the Y key moved to the micro button's tab
- **Sources:** SV-M18, DATA-M16
- **Location:** `Gui/Gui.lua:420-436`; called last at `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:112`)
- **Trigger:** `FirstTimeSetUp.YBindingPending`
- **What it does:**
  - Returns at once while the character's own binding set is active, or in combat (`:425`).
  - When Y is bound to `TOGGLEACHIEVEMENT` and the micro button's tab has another command, it rebinds Y and saves the account bindings (`:429-434`).
  - Then it clears `YBindingPending` (`:435`). This includes the case where Y was bound to something else.
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; the game's account key bindings
- **Runs:** at every login until it is done
- **Checked:** SV-M18 says a refused bind leaves the flag set; DATA-M16 says it is cleared also when Y holds another binding. Both are right: a refused `SetBinding` returns before the clear (`:430-432`).

## E. PLAYER_ENTERING_WORLD (login and reload)

### M-035 Test runner leftovers cleaned; test history capped
- **Sources:** SV-M33, TEST-M01, TEST-M02, TEST-M05, TEST-M06
- **Location:** `Tests/Tests.lua:117-121,431-438,453-470,533-563`
- **Trigger:** cleanup
- **What it does:**
  - `KrowiAF_DebugTable.TestRequest` (left by the retired `Request-GameTests.ps1`) is set to nil without being run (`:539-542`).
  - When `Tests.DebugSwitchedByRun` is set, the flag is cleared and `advanced.debugInfo` is set to false, with a printed line (`:550-555`). This is skipped while a matrix plan is pending (`:545-549`).
  - A matrix plan is dropped 5 s after a login or reload on the plan's character in any of these cases (`:463-470`):
    - a step began and never finished (`plan.Running == plan.Index`);
    - the player is in combat;
    - debug mode is off.

    The drop puts the feature switches back from `plan.Restore`, turns debug mode off if the plan turned it on, and sets `Matrix.Pending = nil` (`:431-438`).
  - `Tests.History` is cut to `keep` entries: 10, or more during a `/kaftest run` or a pending matrix (`:117-121`).
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings` (`advanced.debugInfo` at account scope, `Settings/Declarations.lua:25`; the feature switches)
- **Runs:** every login and reload, for every player (`Tests/Files.xml` is loaded by `Krowi_AchievementFilter.toc:68`). The history cut runs at every suite report.
- **Disagreement, settled:** SV-M33 puts the history cut at login. Its cited lines, `Tests/Tests.lua:117-121`, are the end of the suite report function. TEST-M06 is right: at every suite report.

### M-036 Event reminder records: reset per session, placeholder replaced, ended ones forgotten
- **Sources:** SV-M26, ER-M05, ER-M06, ER-M07, ER-M08
- **Location:** `Features/EventReminders/AlertSystem.lua:459-475,491-504,626-639,680,726-790`
- **Trigger:** unconditional resets; cleanup; a "fix" of a placeholder
- **What it does:**
  - **Active events**, after `onLoginDelay`, while `eventReminders.enabled` is on (`:731-747`):
    - `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` are replaced with `{}`.
    - For a channel whose trigger is off, every event active now is recorded as shown, with its EndTime or 9999999999.
  - **Upcoming holidays**, after `onLoginUpcomingDelay`, while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on (`:757-783`):
    - `UpcomingCalendarEventPopUpsShown` and `UpcomingCalendarEventChatMessagesShown` are replaced with `{}`.
    - For a channel that is off, each upcoming holiday's StartTime is recorded.
  - **The placeholder:** a record holding 9999999999 (no end time known when reminded) is replaced with the event's EndTime once it has one (`:465-466,492-493`).
  - **Every refresh tick:** records in the two active tables whose end time has passed are deleted (`:626-639,680`). The upcoming tables are not cleaned.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login and reload (resets); on each pass over active events (placeholder); every refresh tick (clean-up)
- **Odd behaviour:**
  - The saved copies are never read in a normal flow (LEAK on ER-018, ER-019, ER-023, ER-024).
  - When upcoming reminders are off at login, the upcoming tables are not reset and keep last session's records.
  - `ShowUpcomingCalendarEventPopUp` can index `UpcomingCalendarEventPopUpsShown` before this session created it, when the upcoming toggle is turned on mid-session (SV slice Notes, `Features/EventReminders/AlertSystem.lua:540,578`).

## F. Timers

### M-037 Event observations: tables created, list capped at 64, a stale learned start ignored
- **Sources:** SV-M27, ER-M01, ER-M02, ER-M03, ER-M04
- **Location:** `Features/EventReminders/Data/EventObserver.lua:34-40,74-83,140-146,181-185,228-235,256`
- **Trigger:** if nil, then set; cap; a version check on the family's definition string
- **What it does:**
  - `KrowiAF_SavedData.EventObservations` is created when nil, at the first `Store()` call of the session: a watcher run or the Data Manager log (`:36`).
  - `[region]` and `[region][familyKey] = {Seen = {}}` are created when an observation needs them (`:74-83`).
  - When a family and region already hold 64 observations, the oldest (`Seen[1]`) is removed before the new one is appended (`:182-185`).
  - A saved `Anchor` or `RotationAnchor` counts only when its `Definition` equals the family's current one (`:232`). Otherwise the shipped anchor is used.
  - The stale anchor is overwritten, with the new `Definition`, at the next confirmation (ER-M04). Until then it stays saved (SV-M27). Nothing is deleted.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** every 300 s while reminders are on (Retail); on each new observation; at every lookup and confirmation

## G. On use of a window

### M-038 Last-completed list rebuilt
- **Sources:** DATA-M07, WIN-M03
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:340-348`, calling `Data/SavedData/AchievementData.lua:150-193`
- **Trigger:** the rebuild runs when the update comes from `ACHIEVEMENT_EARNED`, when it is the first Summary update of the session, or when the character's saved list is not a table or its length differs from `summary.numAchievements`
- **What it does:** replaces `KrowiAF_Achievements.LastCompleted[<character GUID>]` with a newly built list. The list is built in three parts:
  - the game's `GetLatestCompletedAchievements`, cut to the setting;
  - this session's newly earned ids, up to the setting;
  - up to the setting's number of the character's own earned ids by date. The total has no cap.
- **Saved variable(s):** `KrowiAF_Achievements` (per character, by GUID)
- **Runs:** in practice at the first Summary build of each session, after each earn, and whenever the length differs
- **Odd behaviour:**
  - The list can be longer than the setting, up to twice its value (DATA-045). The trigger then holds on every update.
  - The saved copy is never read in a later session (LEAK on DATA-045).

### M-039 Summary count falls back to 25
- **Sources:** WIN-M02
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:341`
- **Trigger:** if nil, then the default on read: `addon.Settings.Get("summary.numAchievements") or 25`
- **What it does:** uses 25 when the setting reads nil. Writes nothing.
- **Saved variable(s):** none
- **Runs:** every Summary update

### M-040 Options window: saved table created; the shared `Window` block checked, chosen and written into every Krowi addon
- **Sources:** SET-M04, SV-M30, LIBO-M01, LIBO-M02
- **Location:** `Options/Window/Window.lua:15-20`; `Libs/Krowi_Options/Krowi_Options.lua:229-239,258-287,378-381,431-438`
- **Trigger:** if nil, then set; a check on read; the first window build of the session
- **What it does:**
  - `KrowiAF_SavedData.OptionsWindow = ... or {}` and `.Seen = .Seen or {}`, each time the window asks for its saved table: first open, `IsNew`, `Landing` and `OnSectionShown` (`Options/Window/Window.lua:15-20`).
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
- **Location:** `Options/Layout.lua:385-390`; called from `Options/Layout.lua:392-397` and `:1429`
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
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-90,190-195,637-643,1256-1265`
- **Trigger:** if nil, then set; a "fix" of a cursor on an unknown map; replace on import
- **What it does:**
  - On every `GetData()` call, `KrowiAF_MapVerifier` is created as `{}` when nil, and each missing field is set (`:77-90`):
    - `Cursor = 1`, `RangeStart = 1`, `RangeEnd = 3000`;
    - `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments` as `{}`.
  - When the saved `Cursor` is not a valid map id on this client, it is moved to the next valid id after `Cursor - 1` within the cached range. It stays when there is none (`:190-195,1259-1263`).
  - Import wipes and refills `Maps`, `Links`, `Expansions`, `ParentOverrides`, `NameOverrides` and `Comments`. The cursor and range are kept (`:637-643`).
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** at every use of the tool (on show and on every action), never at login; the tool opens only in debug mode

## H. On a player action

### M-047 Copy the watched achievements to the current character
- **Sources:** DATA-M10
- **Location:** `Data/SavedData/AchievementData.lua:214-223`
- **Trigger:** player action (an options button)
- **What it does:** sets `Watched[id][currentGuid] = true` for every key of `Watched`. Account-wide entries and other characters' entries are copied alike. Deletes nothing.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on click
- **Odd behaviour:** it pulls in other characters' choices (DATA-C08).

### M-048 Clear the watched achievements
- **Sources:** DATA-M11
- **Location:** `Data/SavedData/AchievementData.lua:255-259`; `Data/SpecialCategoryAchievements.lua:166-171`
- **Trigger:** cleanup when a Watch List root empties; player action (`Options/Layout.lua:97`)
- **What it does:** calls `SetWatched(false)` on every id that has an achievement object. This removes the current scope's mark (the character, or `AccountWide`), and the entry once it is empty. Ids without an object are left.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on an unwatch that leaves a Watch List root's `Achievements` or `Children` list empty; on the options action

### M-049 Data Manager: Ignore, Delete and Import
- **Sources:** SV-M25, DATA-M19, FEAT-M01
- **Location:** `Features/DataManager/Characters.lua:89-136`; `Features/DataManager/Transfer.lua:96-136`; `Data/SavedData/AchievementData.lua:128-148`
- **Trigger:** player action; if nil, then set on import
- **What it does:**
  - **Ignore:** sets `Ignore` and the three `ExcludeFrom*` flags, and deletes the character's `NotCompleted` entries.
  - **Un-ignore:** clears them, and walks the cache again when it is the logged-in character.
  - **Ticking a tooltip box:** clears `Ignore`.
  - **Delete:** removes the `CharacterList` entry and, through `DeleteForCharacter`, the character's data:
    - `ClearCompletedForCharacter` removes `Completed[id].EarnedBy[guid]` for every id. `FirstCompletedOn` is kept, even when only that character set it.
    - `ClearNotCompletedForCharacter` removes `NotCompleted[id][guid]` for every id; empty id tables stay.
    - `LastCompleted[guid]` is removed.
    - `Watched` is not touched.
  - **Import:** replaces the `CharacterList` entry, then writes the earned dates and the progress. When the imported `Character` has no `Name` or `Realm`, it splits the GUID on "-": `Realm` becomes the second part and `Name` the third (`Transfer.lua:110-116`).
- **Saved variable(s):** `KrowiAF_SavedData` (`CharacterList`), `KrowiAF_Achievements`
- **Runs:** on the player's action
- **Odd behaviour:**
  - For a `Player-<server id>-<hex id>` GUID, the import fallback gives the numeric server id as the realm and the hex id as the name, as M-005 does.
  - A replace merges rather than replaces: existing earned dates win, and achievements absent from the export stay (FEAT-C01).
  - The deleted character's `Watched` flags stay (SV-007 LEAK).

### M-050 Character record delete without a caller
- **Sources:** DATA-M20
- **Location:** `Data/SavedData/CharacterData.lua:27-29`
- **Trigger:** cleanup
- **What it does:** `KrowiAF_SavedData.CharacterList[guid] = nil`
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** not found (no caller in the shipped tree)

### M-051 `/kafwhere` record list created
- **Sources:** ROOT-M06, SV-M35
- **Location:** `Globals.lua:236-238`
- **Trigger:** if nil, then set
- **What it does:** creates `KrowiAF_DebugTable` and `.Where` when nil, and appends a record.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on each `/kafwhere` in debug mode
- **Odd behaviour:** no cap, and the addon never reads it back (ROOT-019 LEAK).

### M-052 Test tables created on first use
- **Sources:** TEST-M03
- **Location:** `Tests/Tests.lua:42-43,108,117,421`; `Tests/Pictures.lua:361-363,878-879`
- **Trigger:** if nil, then set
- **What it does:** each of these is created with `or {}`:
  - `KrowiAF_DebugTable`;
  - `.Tests`, `.Tests.Runs`, `.Tests.History`, `.Tests.Matrix`;
  - `.Pictures`, `.PicturesRestore`.

  `.PicturesRestoreProfile` gets `or CurrentProfile("options")`.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on first use: any `/kaftest login`, report, run or pictures step
- **Odd behaviour:** `/kaftest login off`, `/kaftest matrix` and `/kaftest matrix stop` create `.Tests` before any debug-mode check (TEST-C01, `Tests/Tests.lua:398,441,518`).

### M-053 Reminder records made for the chat-pass test scenarios
- **Sources:** TEST-M08
- **Location:** `Tests/Events.lua:527-529,552-561`
- **Trigger:** if nil, then set, then cleanup
- **What it does:**
  - `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` get `or {}`.
  - After the scenario, its `kaftest-chat-<i>` entries are removed, and a table the scenario created is set back to nil.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** each chat-pass scenario of `/kaftest events`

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