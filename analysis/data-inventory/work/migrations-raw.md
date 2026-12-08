## ROOT
### ROOT-M01 Browsing history left by 100.3 and older
- **Removed:** at 19ea0037; `BrowsingHistory:Load` no longer touches saved data (`BrowsingHistory.lua:9-11`). Migration 4's conversion deletes `KrowiAF_SavedData.BrowsingHistory` once (`Settings/Conversion.lua:336-338`), and the owner lists the key as retired, reported in debug mode while still saved (`SavedVariables/SavedData.lua:39-48`, `SavedVariables/Owner.lua:213-226`).

### ROOT-M02 Tab tables created if missing
- **Location:** `Api/TabDataApi.lua:26` (call site); creation in the owner's `Table` (`SavedVariables/Owner.lua:107-122`)
- **Trigger:** if-nil-then-set
- **What it does:** `savedData.Table("Tabs")` and `savedData.Table("TabKeys")` each set the key to `{}` when nil; `Table` would also make `KrowiAF_SavedData` itself, which the owner's load already made (`SavedVariables/SavedData.lua:17`, `SavedVariables/Owner.lua:174-184`)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, once per tab registration (ADDON_LOADED); only the first call can create

### ROOT-M03 New tabs appended to the saved tab list
- **Location:** `Api/TabDataApi.lua:24-38,169-172`
- **Trigger:** a registered tab not found in `KrowiAF_SavedData.Tabs`
- **What it does:** appends `{AddonName, Name, BindingName}` to `Tabs` and its label to `TabKeys`; the new index becomes the tab's default order. An existing tab keeps its index and its old `BindingName` and label (never updated)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (ADDON_LOADED); only changes data for a new tab

### ROOT-M04 Micro-button tab index past the end
- **Location:** `Globals.lua:291-300`
- **Trigger:** `window.microButtonTab > #KrowiAF_SavedData.Tabs`, read through the owner's `Get("Tabs")` (`Globals.lua:293`)
- **What it does:** after the tab cleanup (`Gui/Gui.lua:381-398`), sets `window.microButtonTab` to the index of KAF's Achievements tab. An index that is in range but points at a different tab after a removal is left alone
- **Saved variable(s):** `KrowiAF_Settings` (`window.microButtonTab`)
- **Runs:** every login (PLAYER_LOGIN), on a change of the micro-button option (`Options/General.lua:349-352`) and after an options-profile switch (`Options/General.lua:565-568`)

### ROOT-M05 Taint diagnostics sessions created and trimmed
- **Location:** `TaintDiagnostics.lua:153-172`; creation of the first two levels in the owner's `Table` (`SavedVariables/Owner.lua:107-122`)
- **Trigger:** if-nil-then-set; cap
- **What it does:** `addon.SavedVariables.DebugTable.Table("TaintDiagnostics")` creates `KrowiAF_DebugTable` and `.TaintDiagnostics` when nil (`TaintDiagnostics.lua:154`); `.Sessions` is set to `{}` when nil (`TaintDiagnostics.lua:155`); appends this session; removes the oldest sessions until at most 5 remain (`TaintDiagnostics.lua:168-171`)
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load while `advanced.taintDiagnostics` is on (default on)

### ROOT-M06 /kafwhere table created
- **Location:** `Globals.lua:240` (call site); `SavedVariables/DebugTable.lua:28-32` and `SavedVariables/Owner.lua:107-122` (creation)
- **Trigger:** if-nil-then-set
- **What it does:** the owner's `AddWhere` takes `Table("Where")`, which creates `KrowiAF_DebugTable` and `.Where` when nil
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on each `/kafwhere` in debug mode

### ROOT-M07 Excluded achievements table created
- **Location:** `Objects/Achievement.lua:137-145` (call sites); `SavedVariables/SavedData.lua:180-194` (the owner's write functions)
- **Trigger:** if-nil-then-set
- **What it does:** the owner's `Exclude` creates `KrowiAF_SavedData.ExcludedAchievements` when nil; its `Include` does nothing when it is nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each exclude/include

### ROOT-M08 Faction filters reset to the character's faction
- **Location:** `Filters.lua:93-110`, called from `Gui/WindowFrames/FilterButton/FilterButton.lua:22`
- **Trigger:** `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`)
- **What it does:** in the current filter profile, in the root set, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]`: `Faction.Neutral = true`, `Faction.Alliance = addon.Faction.IsAlliance`, `Faction.Horde = addon.Faction.IsHorde`, overwriting whatever the player set
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[<profile>].filters`)
- **Runs:** once per session, when Blizzard's achievement window loads and the filter button is made (`Gui/Gui.lua:104`)

### ROOT-M09 Minimap icon hide flag rewritten
- **Location:** `Krowi_AchievementFilter.lua:45-47`, `Libs/Krowi_Util/Icon.lua:52-54`
- **Trigger:** every load
- **What it does:** `minimap.icon.hide = not minimap.showIcon`, written into the live saved `minimap.icon` table
- **Saved variable(s):** `KrowiAF_Settings` (`minimap.icon`)
- **Runs:** every load (ADDON_LOADED)

### ROOT-M10 Feature switch defaults
- **Location:** `Features.lua:74-76,88-90`
- **Trigger:** default for a missing value
- **What it does:** declares each feature's switch with default true; `IsOn` treats any value other than `false` (nil included) as on, and treats every feature as on before the settings store has loaded
- **Saved variable(s):** `KrowiAF_Settings` (options profile)
- **Runs:** every load (declaration at file load; read at StartAll)

### ROOT-M11 Filter defaults built from the current data
- **Location:** `Filters.lua:84-91`, `Api/BuildVersionDataApi.lua:23-33`
- **Trigger:** default construction at every load
- **What it does:** builds the filter defaults from the reward types, the registered patches and the loaded tabs of this load. Since only differences from the default are saved (`Settings/Store.lua:366`), a reward type, patch or tab that is new in this version reads as on in every existing profile. A saved value for a patch, reward type or tab no longer registered is merged into the live object (`Settings/Store.lua:37-46,346`) and, having no default to equal, is written back at every logout (`Settings/Store.lua:49-66`): it stays in the profile, unread
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[*].filters`)
- **Runs:** every load (ADDON_LOADED)

### ROOT-M12 /kafwhere clear
- **Location:** `Globals.lua:197-201` (call site); `SavedVariables/DebugTable.lua:35-42` (the owner's `ClearWhere`)
- **Trigger:** `/kafwhere clear` typed in debug mode
- **What it does:** sets `KrowiAF_DebugTable.Where` to nil, deleting every recorded spot, and prints how many there were (0 when the key was nil); the other keys of `KrowiAF_DebugTable` stay
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on demand

### ROOT-M13 Logged-in character's record made or refreshed
- **Location:** `Krowi_AchievementFilter.lua:79` (call site); `SavedVariables/SavedData.lua:77-107` (the owner's `Upsert`)
- **Trigger:** if-nil-then-set at every login
- **What it does:** creates `KrowiAF_SavedData.CharacterList[<player GUID>]` when absent; gives a record without `Id` the next id from `NextCharacterId` (1 when nil) and raises `NextCharacterId`; overwrites `Name`, `Realm`, `Class` and `Faction` with the current values; sets `Points` to -1 only when nil
- **Saved variable(s):** `KrowiAF_SavedData` (on the owner's unsaved stand-in while the file waits for its conversion or comes from a newer format, `SavedVariables/Owner.lua:162-172,187-209`)
- **Runs:** every login (PLAYER_LOGIN), before the data load; again from the login walk (`Data/AchievementCache.lua:241`)

## SET
### SET-M01 Settings store structure fill
- **Location:** `Settings/Store.lua:543-553`
- **Trigger:** if-nil-then-set
- **What it does:** `root.Account = root.Account or {}`; for each of `Options` and `Filters`: the section, its `Profiles` and `ProfileOf` tables created when missing; the character's current profile (`ProfileOf[character]` or "Default") created as `{}` when missing. Deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load (ADDON_LOADED, through `Settings/Migrations.lua:439`)

### SET-M02 First weekday of the calendar filled from the game
- **Location:** `Options/Layout.lua:19-30`, called from `Options/Layout.lua:32-36` (mayLoad true) and `Options/Layout.lua:1424-1426` (mayLoad false)
- **Trigger:** if-unset-then-set (value outside 1..7, the declared -1)
- **What it does:** when `calendar.firstWeekDay` is not 1..7: at login loads `Blizzard_Calendar` if needed (commented "breaks Blizzard_Calendar", `Options/Layout.lua:27`) and sets the current options profile's value to `CALENDAR_FIRST_WEEKDAY`; after a profile switch, copy or reset it does so only when `Blizzard_Calendar` is already loaded, else leaves -1 for the next login.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["calendar.firstWeekDay"]`)
- **Runs:** every load (options PostLoad) and after every options-profile action

### SET-M03 Search preview count clamped to the window height
- **Location:** `Options/Layout.lua:386-391`, called from `Options/Layout.lua:393-398` and `Options/Layout.lua:1430`
- **Trigger:** clamp
- **What it does:** recomputes the slider max of `searchBox.numberOfSearchPreviews` (`17 + floor(heightOffset / 29)`, `Options/Options.lua:100-103`); when the saved count is above it, sets the count to the max.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["searchBox.numberOfSearchPreviews"]`)
- **Runs:** on every change of `window.achievementFrameHeightOffset`, and after an options-profile action before the achievement window loaded. Not at login: PostLoad only sets the max (`Options/Layout.lua:35`).

### SET-M04 Options window saved table
- **Location:** `Options/Window/Window.lua:15-19`
- **Trigger:** if-nil-then-set
- **What it does:** `addon.SavedVariables.SavedData.Table("OptionsWindow")` makes `KrowiAF_SavedData.OptionsWindow = {}` when absent (and the `KrowiAF_SavedData` table itself when the variable is nil, `SavedVariables/Owner.lua:107-122`), then `.Seen = .Seen or {}`. Deletes nothing. On a detached owner (saved file from a newer format) it fills a session-only stand-in instead (`SavedVariables/Owner.lua:162-172`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every time the window asks for its saved table (first open, IsNew, Landing, OnSectionShown)

### SET-M05 Live objects written back as their difference from the default
- **Location:** `Settings/Store.lua:361-373,533-536`
- **Trigger:** clean-up at logout
- **What it does:** for every object built this session, replaces its saved value with `Diff(live, default)`: fields equal to the default are dropped; an object equal to its default is removed (nil).
- **Saved variable(s):** `KrowiAF_Settings` (objects in any options or filters profile, and account objects)
- **Runs:** every logout (`PLAYER_LOGOUT`) and on `CopyProfile` for the source profile (`Settings/Store.lua:471`)

### SET-M06 Stray housing-context key bindings removed
- **Location:** `Options/Options.lua:77,89-96`
- **Trigger:** clean-up of an old bug (an older version passed the slot as binding context, binding keys in the "HousingEditor" contexts)
- **What it does:** whenever a key binding row is set, removes every key the command has in the `HousingEditor` and `HousingEditorBasicDecorMode` binding contexts (unless that is the command's own context), then saves the bindings.
- **Saved variable(s):** none (the game's key bindings)
- **Runs:** on every key binding change through `options.SetKeyBinding`, only where `Enum.BindingContext` exists

## SV
### SV-M01 Migration runner and KrowiAF_Settings.Version
- **Location:** `Settings/Migrations.lua:398-417,421-455`; called at `Krowi_AchievementFilter.lua:24`
- **Trigger:** version check (`Version` < n), at `ADDON_LOADED` before any setting is read
- **What it does:**
  - Builds `sv` from the eight saved variables and walks `Steps` in order.
  - Step 1 always runs its own function (`RunFirst`), which returns "current" once `Version` ≥ 1.
  - Step n > 1 runs only when `Version == n-1`. The walk stops at the first step that does not reach its number, or on "failed", "error" or "waiting".
  - Afterwards it assigns `KrowiAF_Settings = sv.Settings or {}`, writes back `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` (nil once cleared) and `KrowiAF_SavedData` and `KrowiAF_Achievements` (made by migration 4 on a first install), and calls `Store.Load`.
  - Then it loads the four owners on their saved variables with the new `Version` (SV-M39), and while `KrowiAF_Achievements` is unconverted builds the stand-in Watch List (SV-M40).
  - A first install walks all four steps in one load.
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData`, `KrowiAF_Achievements` (`KrowiAF_DebugTable` and `KrowiAF_MapVerifier` are changed in place by migration 4 only)
- **Runs:** every load

### SV-M02 Migration 1: old AceDB variables into the settings store
- **Location:** `Settings/Migrations.lua:206-262` (`RunFirst`), `:114-127` (`ReadOld`, `Build`), `Settings/Check.lua:81-237`
- **Trigger:** `KrowiAF_Settings.Version` absent or 0
- **What it does:**
  - Builds a new store `{Account, Options={Profiles,ProfileOf}, Filters={Profiles,ProfileOf}}`, keeping every old options profile and every filter profile, even empty ones (`Settings/Migrations.lua:121-127`). It then moves each record:
    - Options-profile leaves go through `Renames` to `Options.Profiles[p][newKey]`, or to `Account[key]` for account keys from the logging-in character's profile only.
    - Filter-profile leaves go verbatim to `Filters.Profiles[p].filters.<path>`.
    - `SearchOptions.profiles.Default` leaves go to every filter profile's `search.<path>`.
    - `profileKeys` go to `ProfileOf`; "Default" is not written.
  - It checks every record back with `check.Run`.
  - On a pass with `ClearOld`: `Version = 1`, `sv.Settings = new`, then Clear (SV-M07).
  - On a failure: the new store is still installed with a `MigrationFailed` record (SV-M08), and the old tables stay.
  - Old paths with no rename row, and account values from other profiles, are not carried (logged as "not carried") and are lost at the clear.
  - Every "unread" leaf (AceDB sections other than `profiles`/`profileKeys`, search profiles other than Default, non-table profiles) is a failing record that never matches (`Settings/Check.lua:102-129,208-211`).
  - If `KrowiAF_Settings` already existed without `Version` and without a failure record, it is replaced by the newly built store (`Settings/Migrations.lua:230-257`).
- **Saved variable(s):** `KrowiAF_Settings` (written); `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions` (read, cleared on a pass)
- **Runs:** once, when it passes; while failing, at every load (see SV-M08)

### SV-M03 Migration 1, step: Legion Assaults merged into one reminder toggle
- **Location:** `Settings/Migrations.lua:46-66,114-118`
- **Trigger:** "fix" of old data, skipped when the old `KrowiAF_SavedData.Fixes.MergeLegionAssaultToggles == true` (`:211`)
- **What it does:**
  - Runs on a copy of `KrowiAF_Options.profiles`. In each profile's `EventReminders.WorldEvents`:
    - The toggle counts as on when it is not `false`; nil (the default) counts as on.
    - If any of 5175, 5177, 5178 or 5210 is on, `[5175] = true`; otherwise 5175 keeps its `false`.
    - 5177, 5178 and 5210 are deleted.
  - The copy then feeds the rename into `eventReminders.worldEvents`.
  - The `fixes` mark it sets goes into a throwaway table (`:116`).
- **Saved variable(s):** `KrowiAF_Options` (copy only), result in `KrowiAF_Settings`
- **Runs:** as part of every migration-1 attempt that reads the old tables

### SV-M04 Migration 1, step: dead KrowiAF_SavedData keys dropped
- **Location:** `Settings/Migrations.lua:68-78`
- **Trigger:** cleanup
- **What it does:** Sets `KrowiAF_SavedData.AlertSystem` to nil (the pop-ups' grow direction before #188), plus `CalendarEventsCache`, `CalendarEventsCacheTest`, `DFHashVerify`, `VerifyHash`, `ElvUISkin`, `GW2_UISkin`, `FeaturesTutorial`, `WatchedAchievements`, `ActiveEvents` and `DebugTable`. The owner lists the same keys as retired and reports any still saved in debug mode (`SavedVariables/SavedData.lua:39-46`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load while `Version` < 1, because `SavedDataSteps` runs before the waiting/failed check (`Settings/Migrations.lua:208-213`)

### SV-M05 Migration 1, step: missing character name and realm filled from the GUID
- **Location:** `Settings/Migrations.lua:79-88`
- **Trigger:** if-nil-then-set
- **What it does:** For each `CharacterList[guid]` with `Name` or `Realm` nil, it splits the GUID with `^([^-]*)-([^-]*)-([^-]*)`. For `"Player-<server id>-<hex id>"` this sets `Realm` to the numeric server id and `Name` to the hex player id, not the real names.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load while `Version` < 1

### SV-M06 Migration 1, step: account-wide achievements dropped from the character records (Retail)
- **Location:** `Settings/Migrations.lua:89-106`
- **Trigger:** run-once mark `KrowiAF_SavedData.Verifications.AchievementsData`; Retail only (`context.IsMainline`)
- **What it does:**
  - For every `KrowiAF_Achievements.Completed[id]` whose game flags say account-wide, it deletes `EarnedBy`.
  - It deletes every `NotCompleted[id]` that is account-wide.
  - It sets `Verifications.AchievementsData = true`, creating `Verifications` if needed.
  - It does nothing when `KrowiAF_SavedData` is not a table (a fresh install).
  - It works on either shape: it reads only `Completed[id]`, `EarnedBy` and `NotCompleted[id]`, which format 2 keeps by achievement id.
- **Saved variable(s):** `KrowiAF_Achievements`, `KrowiAF_SavedData`
- **Runs:** once; the mark persists until the clear removes `Verifications`

### SV-M07 Migration 1, step: old variables and DataIntegrityManager marks cleared
- **Location:** `Settings/Migrations.lua:129-135`
- **Trigger:** migration 1 passed with `ClearOld`
- **What it does:** `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` become nil. `KrowiAF_SavedData.Build`, `.Version`, `.Fixes` and `.Verifications` become nil. On an already converted file this also deletes the format `Version`, which migration 4 writes back in the same load (SV-M38).
- **Saved variable(s):** `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData`
- **Runs:** once (`:197,251`)

### SV-M08 Migration 1 failure record and retry after an addon update
- **Location:** `Settings/Migrations.lua:166-203,215-228,236-243,255-261`; touched-tracking at `Settings/Store.lua:103-117,348-372,555`
- **Trigger:** `KrowiAF_Settings.MigrationFailed` present (and `ClearOld`)
- **What it does:**
  - **Same addon version:** returns "waiting". The addon runs on the store as saved, and the player's changes are marked in `MigrationFailed.Touched`.
  - **New version (`Retry`):**
    - Re-reads the old tables with the first run's character.
    - Moves again every failed record whose key the player has not touched since (all records if the first run errored).
    - Re-checks. On a pass: `MigrationFailed = nil`, `Version = 1`, Clear.
    - Else it updates `AddonVersion`, `Paths` and `Error`.
  - **Per code, unread leaves never pass:** `Touched()` is false for "unread" records and `Matches` is always false for them. A file with any unread leaf therefore fails at every update, so migrations 2 to 4 never run, and `migrations.Failed` prints the chat line every session (`Krowi_AchievementFilter.lua:82-84`). The saved data then stays unconverted, with the session stand-ins of SV-M39 and SV-M40.
  - An error in the first build records `MigrationFailed` without `Paths` (`:236-242`).
  - An error in the saved-data steps also blocks the pass (`:212-213,248,194`).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load while failing; a retry once per new addon version

### SV-M09 Migration 2: the Data Manager window's saved values dropped
- **Location:** `Settings/Migrations.lua:264-292`
- **Trigger:** `Version == 1`
- **What it does:**
  - Deletes `window.rememberPosition.dataManager` and `dataManager.mouseWheelPanScalar` from `KrowiAF_Settings.Account` and from every options profile.
  - Deletes `KrowiAF_SavedData.RememberLastPosition.DataManager`.
  - Returns the count; `Version = 2`.
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_SavedData`
- **Runs:** once

### SV-M10 Migration 3: the filters' working flags dropped
- **Location:** `Settings/Migrations.lua:294-324`
- **Trigger:** `Version == 2`
- **What it does:**
  - In every filter profile's `filters`, deletes `Ignore` and `Refresh`.
  - Deletes `Refresh` in `filters.CurrentZone`, `filters.SelectedZone`, `filters.TrackingAchievements` and every `filters.Tabs[tab]`.
  - `Version = 3`.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** once

### SV-M11 Later migration failure record
- **Location:** `Settings/Migrations.lua:369-389`
- **Trigger:** an error in step n > 1
- **What it does:**
  - On an error: `MigrationFailed = {Step = n, AddonVersion, Error}`. `Version` stays n-1, so the step runs again at the next load.
  - On a later pass, the record is removed if its `Step` is n.
  - No settings chat line. A step with `Tell` (migration 4) sets `migrations.ConversionFailed`, which prints its own line and raises the error through `CallErrorHandler` at every login (SV-036).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load while failing

### SV-M12 Settings store load: missing sections and the current profile created
- **Location:** `Settings/Store.lua:540-553`
- **Trigger:** if-nil-then-set
- **What it does:** `Account`, `Options` and `Filters`, each with `Profiles` and `ProfileOf`, are created when missing. The current character's profile in each system (`ProfileOf[char]` or "Default") gets an empty table if missing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load

### SV-M13 Settings store pruning: defaults never saved, objects saved as diffs
- **Location:** `Settings/Store.lua:185-198,243-274,289-301,361-373,533-536`
- **Trigger:** cleanup on write; logout save
- **What it does:**
  - A value set to its default, or to nil, is removed. A map entry equal to its registered default is removed, and an emptied map key is removed.
  - At `PLAYER_LOGOUT`, every object built this session is replaced by its diff from the default, or removed when the diff is empty.
  - `SetProfile` to "Default" deletes the character's `ProfileOf` entry (`:459`). `DeleteProfile` sends that profile's characters back to Default (`:493-498`).
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** on each write; on logout

### SV-M14 Browsing history from versions up to 100.3 dropped
- **Removed:** at 19ea0037; `BrowsingHistory:Load` no longer touches saved data (`BrowsingHistory.lua:9-11`). Migration 4 deletes the saved `BrowsingHistory` key once (`Settings/Conversion.lua:337-338,383-387`, SV-M37), and the owner reports it as retired until then (`SavedVariables/SavedData.lua:46`).

### SV-M15 Tab registry: tables created and new tabs appended
- **Location:** `Api/TabDataApi.lua:162-180,24-38`
- **Trigger:** if-nil-then-set
- **What it does:**
  - `Table("Tabs")` and `Table("TabKeys")` create the two keys when nil (`Api/TabDataApi.lua:26`, `SavedVariables/Owner.lua:107-122`); `KrowiAF_SavedData` itself already exists from the load (SV-M39).
  - Appends `{AddonName, Name, BindingName}` and `"<addon display> - <tab display>"` for a tab not yet listed.
  - An existing row is never updated.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, per registered tab (`Krowi_AchievementFilter.lua:32`)

### SV-M16 Tab order clean-up: tabs of unloaded addons removed, order renumbered
- **Location:** `Gui/Gui.lua:326-355,380-398`; `SavedVariables/SavedData.lua:214-222`
- **Trigger:** cleanup at the first `TabsOrderGetActiveKeys` of a session (`Globals.lua:292`, `Api/TabDataApi.lua:88,103`)
- **What it does:**
  - For each addon in `tabs.order` (registered defaults plus the current profile's saved entries) other than Blizzard's and not loaded:
    - `RemoveEntries("tabs.order")` and `RemoveEntries("tabs.show")` in the current profile.
    - `RemoveAddonTabs`: `tremove` of its rows from `KrowiAF_SavedData.Tabs` and `TabKeys`.
  - Then rewrites `tabs.order` as 1..n in sort order; only values that differ from the registered default are saved.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** once per session

### SV-M17 First-time set-up: KAF's Achievements tab swapped with Blizzard's
- **Location:** `Gui/Gui.lua:357-371,388-394`
- **Trigger:** if-nil-then-set on `KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched`
- **What it does:**
  - Swaps the `tabs.order` of Blizzard's and KAF's "Achievements" tabs and sets `window.microButtonTab` to KAF's index, in the current options profile only.
  - Sets `AchievementTabsSwitched = true` and `YBindingPending = true`, in the table `Table("FirstTimeSetUp")` makes (`Gui/Gui.lua:388`).
  - Errors are printed and swallowed (`:373-378`).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** once per account

### SV-M18 First-time set-up: Y key moved to the micro button's tab
- **Location:** `Gui/Gui.lua:402-432`
- **Trigger:** `FirstTimeSetUp.YBindingPending`
- **What it does:**
  - At `PLAYER_LOGIN`, when the account binding set is active and the player is out of combat: if Y is bound to `TOGGLEACHIEVEMENT` and the micro button's tab has another command, it rebinds Y and saves the account bindings.
  - Then it clears `YBindingPending`. A refused bind leaves it set.
- **Saved variable(s):** `KrowiAF_SavedData` (plus the game's key bindings)
- **Runs:** at every login until done

### SV-M19 Micro button tab index repaired
- **Location:** `Globals.lua:291-299`
- **Trigger:** "fix" of an out-of-range index
- **What it does:** If `window.microButtonTab > #KrowiAF_SavedData.Tabs`, it sets it to KAF's Achievements tab's index.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every login (`Krowi_AchievementFilter.lua:106`)

### SV-M20 Character list created and the logged-in character upserted
- **Location:** `SavedVariables/SavedData.lua:21,78-107,146-148`; `Krowi_AchievementFilter.lua:77-79`; `Data/AchievementCache.lua:241-242`
- **Trigger:** if-nil-then-set; refresh
- **What it does:**
  - The owner's load creates `CharacterList` if nil (`Defaults`, also on the stand-in).
  - `Upsert` at `PLAYER_LOGIN` and at each cache walk: creates the current GUID's record if missing, gives it the next id if it has none (SV-M41), and rewrites its `Name`, `Realm`, `Class` and `Faction`.
  - Sets `Points` to -1 if nil; `ResetPoints` sets it to 0 when the walk starts, and the walk sums the points again.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login; every cache walk

### SV-M21 Achievement records' tables created
- **Location:** `SavedVariables/Achievements.lua:24-28`; `SavedVariables/Owner.lua:174-184,210-212`
- **Trigger:** if-nil-then-set
- **What it does:** Creates `KrowiAF_Achievements` with `Version = 2` when nil, and `.Completed`, `.NotCompleted` and `.Watched` when missing. `LastCompleted` is no longer created.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every load

### SV-M22 Progress slot kept in place at each walk; set false once earned
- **Location:** `SavedVariables/Achievements.lua:77-81,87-128`
- **Trigger:** cleanup during the cache walk
- **What it does:**
  - A walk keeps the character's progress table and drops only indexes above the achievement's criteria count; a slot that is not a table (or an achievement with 0 criteria) becomes `true` before the criteria are written.
  - An import's slot starts over as `true` (`fresh`, `Features/DataManager/Transfer.lua:139`).
  - When the character earns the achievement, its slot becomes `false` (if it was `true` or a table).
  - Rows and `false` slots are never removed.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk, and on each earn

### SV-M23 Watched list: unknown ids deleted, empty entries removed
- **Location:** `Data/SpecialCategories.lua:45-66`; `SavedVariables/Achievements.lua:309-332`
- **Trigger:** cleanup
- **What it does:**
  - When the Watch List loads or reloads, every `Watched` id not in `addon.Data.Achievements` is deleted (`DropWatched`).
  - Removing the last flag of an id deletes the id.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** at the special categories' load (`Data/SpecialCategories.lua:174-177`) and at each reload of the list (`Data/SpecialCategories.lua:68-84`, `Options/Layout.lua:76,147`)

### SV-M24 Excluded list: unknown ids deleted, the table removed when empty
- **Location:** `Data/SpecialCategories.lua:28-42`; `SavedVariables/SavedData.lua:189-208`; `Data/SpecialCategoryAchievements.lua:244`; `Options/Layout.lua:199-219`
- **Trigger:** cleanup
- **What it does:**
  - Ids not in `addon.Data.Achievements` are deleted when the Excluded list loads (`DropUnknownExcluded`).
  - An emptied `ExcludedAchievements` becomes nil after an include (`ClearExcluded(true)`).
  - "Include all" sets it to nil (`ClearExcluded()`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at load of the Excluded list; on each include

### SV-M25 Data Manager: Ignore, Delete and Import
- **Location:** `Features/DataManager/Characters.lua:90-121`; `Features/DataManager/Transfer.lua:112-145`; `SavedVariables/SavedData.lua:130-175,252-265`; `SavedVariables/Achievements.lua:201-221`
- **Trigger:** player action; if-nil-then-set on import
- **What it does:**
  - **Ignore:** sets `Ignore` and the three `ExcludeFrom*` flags, and deletes the character's `NotCompleted` slots.
  - **Un-ignore:** clears them and re-walks the cache when it is the logged-in character.
  - **Ticking a tooltip box:** clears `Ignore`.
  - **Delete:** removes the `CharacterList` entry, its id from every `EarnedBy`, every `NotCompleted` row and every `Watched` entry (an entry left empty is deleted). The id is not given again.
  - **Import:** replaces the `CharacterList` entry with the export's, keeps the id the GUID had or gives the next one, fills a missing `Name` and `Realm` from the GUID (the server id and the hex id, as SV-M05), and writes the earned dates and progress. It does not clear that id's earlier records.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`
- **Runs:** on the player's action

### SV-M26 Event reminder records: reset per session, placeholder fixed, ended ones forgotten
- **Removed:** at 19ea0037; the four `*Shown` lists are module state in `Features/EventReminders/AlertSystem.lua:5-13`, emptied with `wipe` at each login (`Features/EventReminders/AlertSystem.lua:762-763,796-797`), and no longer saved. Migration 4 deletes the saved copies once (`Settings/Conversion.lua:337-338,383-387`, SV-M37).

### SV-M27 Event observations: tables created, list capped, stale learned starts ignored
- **Location:** `Features/EventReminders/Data/EventObserver.lua:36-41,75-84,182-186,229-236`
- **Trigger:** if-nil-then-set; cap; definition check
- **What it does:**
  - Creates `EventObservations` through `Table` (`Features/EventReminders/Data/EventObserver.lua:38`), and `[region]` and `[family] = {Seen = {}}` when missing.
  - Keeps the newest 64 observations per family.
  - A learned `Anchor` whose saved `Definition` differs from the current schedule definition is not used, but it stays saved.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every 300 s while reminders are on (Retail)

### SV-M28 Pop Out records: table created, cyclic chain broken, closed ones removed
- **Location:** `Features/PopOut/AchievementPopout.lua:24-26,182-191,227-285`
- **Trigger:** if-nil-then-set; "fix" of a cyclic `SnappedParentId`; cleanup
- **What it does:**
  - Creates `AchievementPopouts` through `Table` when nil.
  - At load, a `SnappedParentId` chain that loops is cut at the entry found (`SnappedParentId = nil`) (`Features/PopOut/AchievementPopout.lua:256-275`).
  - A pop-out the player closes loses its saved entry. A pop-out hidden for another reason keeps it.
  - Ids not in the data are kept (`Features/PopOut/AchievementPopout.lua:242-250`).
  - The lifecycle log and its 40-line cap are gone; migration 4 deletes the saved `PopoutLifecycleLog` and `PopoutHideDebug` (`Settings/Conversion.lua:337-338`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at load (cycle fix); on close

### SV-M29 Window positions: created and reset to fixed defaults
- **Location:** `Gui/Gui.lua:14-20,439-452`; `SavedVariables/SavedData.lua:225-232`; `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`; `Gui/TextFrame/TextFrameMixin.lua:53-60`; `Options/Layout.lua:347-367,550-577`
- **Trigger:** if-nil-then-set
- **What it does:**
  - `SetFrameToLastPosition` creates `RememberLastPosition` through `Table` on its first read (`Gui/Gui.lua:444`); `SetPosition` creates it when it writes (`SavedVariables/SavedData.lua:226-230`).
  - A missing position calls the frame's `ResetPosition`. That writes `AchievementWindow {96, -116}`, `Calendar {150, -80}` or `TextFrame {0, 0, "CENTER"}` into the saved table.
  - Turning a Remember toggle off resets that window's saved position.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first placement of each frame; on toggle off or Reset

### SV-M30 Options window saved table created; wrong-typed window fields ignored
- **Location:** `Options/Window/Window.lua:15-19`; `Libs/Krowi_Options/Krowi_Options.lua:229-238,271-287`
- **Trigger:** if-nil-then-set; validation on read
- **What it does:**
  - Creates `OptionsWindow` through `Table` and `.Seen` when nil.
  - Krowi_Options reads `Window` field by field, dropping a field of the wrong type or shape. On the next change it rewrites the whole block, so the dropped fields leave the file.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at each open of the options window; on each window-state change

### SV-M31 Map Verifier defaults and cursor repair; import replaces tables
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-89,1255-1264,636-642`; `SavedVariables/MapVerifier.lua:22-29`
- **Trigger:** if-nil-then-set; "fix" of a cursor on an unknown map; replace on import
- **What it does:**
  - `Whole` creates `KrowiAF_MapVerifier` when nil; `GetData` sets missing fields to their defaults.
  - On show, moves `Cursor` to the next known map id.
  - Import wipes and refills `Maps`, `Links`, `Expansions`, `ParentOverrides`, `NameOverrides` and `Comments`; cursor and range are kept.
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** at each use of the tool

### SV-M32 Taint diagnostics sessions capped
- **Location:** `TaintDiagnostics.lua:153-172`
- **Trigger:** if-nil-then-set; cap
- **What it does:** Creates `KrowiAF_DebugTable.TaintDiagnostics` through `Table` (and the variable if needed), then `.Sessions`; appends this session and trims to the newest 5.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load with `advanced.taintDiagnostics` on (default on)

### SV-M33 Test runner leftovers cleaned at login
- **Location:** `Tests/Tests.lua:594-625,115-119,514-530`
- **Trigger:** cleanup
- **What it does:**
  - Deletes `KrowiAF_DebugTable.TestRequest` through `Set`, written by a retired tool.
  - If `Tests.DebugSwitchedByRun` is set, clears it and sets `advanced.debugInfo` to false.
  - Trims `Tests.History` to 10 outside runs.
  - Drops a matrix plan whose step did not finish, or when in combat or with debug off; the feature switches are restored.
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** every login or reload

### SV-M34 Picture-run settings restored, old key names renamed
- **Location:** `Tests/Pictures.lua:838-875,879-885`
- **Trigger:** rename and restore at `PLAYER_LOGIN`
- **What it does:**
  - Writes each value in `KrowiAF_DebugTable.PicturesRestore` back with `Settings.Set`, only when `PicturesRestoreProfile` is the current options profile.
  - A key without a dot (pre-store name such as `"WarbandHeaderColor"`) is mapped through `Renames.Values["Achievements." .. key]`.
  - Then both keys are cleared through `Set`.
  - `Pictures` is kept at the newest 5 runs.
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** every login (restore); per picture run (cap)

### SV-M35 /kafwhere record list created, and cleared on request
- **Location:** `Globals.lua:197-200,240`; `SavedVariables/DebugTable.lua:28-42`
- **Trigger:** if-nil-then-set; cleanup on command
- **What it does:** `AddWhere` creates `KrowiAF_DebugTable` and `.Where` through `Table` and appends a record; there is no cap. `/kafwhere clear` deletes `Where` and prints how many records there were.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** per `/kafwhere` (debug mode)

### SV-M36 Faction filters reset to the logged-in character's faction
- **Location:** `Filters.lua:93-110`; called from `Gui/WindowFrames/FilterButton/FilterButton.lua:21-22`, which `Gui/Gui.lua:104` calls when the achievement window's GUI loads
- **Trigger:** setting `filtering.resetFactionFilters` (default true, `Settings/Declarations.lua:46`)
- **What it does:**
  - In the current filter profile's live `filters` object, sets `Faction = {Neutral = true, Alliance = <character is Alliance>, Horde = <character is Horde>}`.
  - It does this for the all-tabs filters, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[tab]`.
  - The change is saved at logout as part of the profile's diff (`Settings/Store.lua:361-373`). A filter profile shared by Alliance and Horde characters is therefore rewritten to the faction of whoever opened the window last.
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[name].filters`)
- **Runs:** once per session, when the achievement window's GUI loads

### SV-M37 Migration 4: the saved data converted to character ids
- **Location:** `Settings/Migrations.lua:326-355,364`; `Settings/Conversion.lua:41-404`
- **Trigger:** `KrowiAF_Settings.Version == 3` (version check)
- **What it does:**
  - **Build, apart from the saved tables** (`Settings/Conversion.lua:197-216`):
    - Registry: every `CharacterList` entry with a string GUID and a table value, in sorted GUID order, gets `Id` 1..n on a copy; `NextCharacterId = n + 1` (`:42-67`).
    - `Completed`: each record copied; `EarnedBy[guid] = epoch` becomes `EarnedBy[id] = epoch` (`:69-110`).
    - `NotCompleted`: each row becomes an array by id: an empty old slot `{}` → `true`; a slot with progress → the progress table, keeping only number indexes with number or boolean values; `false` for every id below the row's highest with no slot (`:112-161`).
    - `Watched`: `AccountWide` kept; `[guid] = true` → `[id] = true` (`:163-193`).
    - New `KrowiAF_Achievements.Version = 2`.
  - **Skipped and orphans.** An entry of a shape no code writes (a non-number achievement id, a non-table record or slot, a non-number date, a non-`true` watch, a non-criterion progress entry) is skipped and its path recorded. An entry keyed by a GUID the character list does not have is an orphan: dropped and counted (`Settings/Conversion.lua:9-10,92-100,128-133,177-187`).
  - **Round trip check.** The new tables are converted back to the old shape (`Settings/Conversion.lua:219-264`) and compared path by path with the old ones; a missing or `false` top-level table counts as empty, and skipped or dropped paths (and everything under them) are excused (`:283-324`). Any remaining difference raises: "the conversion's check found N differences, the first at <path>" (`Settings/Migrations.lua:344-346`).
  - **Placement, all or nothing** (`Settings/Conversion.lua:344-404`): every value goes into the file's existing tables key by key, so the tables keep their iteration order; a skipped or dropped entry is set to nil, so it is deleted from the file. Then `NextCharacterId`, `KrowiAF_Achievements.Version = 2`, `LastCompleted = nil`, the eight `DroppedKeys` (SV-034) deleted from `KrowiAF_SavedData`, `KrowiAF_SavedData.Version = 1`, and `Version = 1` on `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` when they exist. On a first install it makes both tables. On any error during placement, every change is undone in reverse order and the error raised again.
  - **On success:** `migrations.Skipped` holds the skipped paths (SV-035), a log line counts characters, skipped entries and orphans (`Settings/Migrations.lua:348-353`), and `Version = 4`.
  - **On failure** (an error or a difference): nothing in the saved data changed, `Version` stays 3, `MigrationFailed = {Step = 4, AddonVersion, Error}`, `migrations.ConversionFailed` is set (SV-M11), and the step runs again at every load, not only after an update. The session runs on stand-ins (SV-M39, SV-M40).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`, `KrowiAF_Settings`
- **Runs:** once, when it passes; at every load while it fails

### SV-M38 Migration 4 on an already converted file: format version stamped back
- **Location:** `Settings/Migrations.lua:333-342`
- **Trigger:** version check: `KrowiAF_Achievements.Version == 2` when migration 4 runs
- **What it does:** Converts nothing; sets `KrowiAF_SavedData.Version = 1` again (migration 1's `Clear` deleted it) and logs "migration 4: the saved data is converted already". Returns 0, so `Version = 4`.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** only when the settings store restarted from 0 (deleted or lost) while the saved data stayed converted

### SV-M39 Owner load: format check, table made, defaults, stand-ins, report
- **Location:** `SavedVariables/Owner.lua:153-230`; called at `Settings/Migrations.lua:442-446`
- **Trigger:** version check on each owned saved variable's `Version`; if-nil-then-set
- **What it does:**
  - A `Version` that is not a number counts as none. For `KrowiAF_SavedData`, `Version` is ignored while `KrowiAF_Settings.Version` < 1 (the old integrity manager's mark).
  - **Newer file** (`Version` > the owner's format): the owner works on a stand-in with its defaults for the session; nothing of that variable is read or saved. Logged as "the saved file is from a newer version".
  - **Missing table:** made for `KrowiAF_SavedData` and `KrowiAF_Achievements` (`Create`), with `Version` set to the current format; `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` stay nil.
  - **Waiting for its conversion** (format below the current one, no `Version` meaning 0 for `KrowiAF_SavedData` and 1 for `KrowiAF_Achievements`): `KrowiAF_Achievements` works wholly on a stand-in; `KrowiAF_SavedData` puts only `CharacterList` and `NextCharacterId` on a stand-in, the rest stays live. Nothing of the old shape is read or written. Logged as "not converted yet".
  - Applies the owner's `Defaults` to the live table (`CharacterList`; `Completed`, `NotCompleted`, `Watched`).
  - Reports, without deleting, top-level keys nothing declares and retired keys still saved.
  - Runs `AfterLoad` (`KrowiAF_SavedData`: `RebuildIds`, SV-026).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`
- **Runs:** every load

### SV-M40 Unconverted session: the Watch List read from the old shape
- **Location:** `Settings/Migrations.lua:447-453`; `Settings/Conversion.lua:405-427`
- **Trigger:** `KrowiAF_Achievements` owner `Unconverted` (migration 4 failed, or migration 1 waits or fails)
- **What it does:** Registers the logged-in character on the `KrowiAF_SavedData` stand-in (it gets id 1 there, since the stand-in has no `NextCharacterId`), then fills the stand-in's `Watched` from the old file: every `AccountWide = true` watch, and the logged-in character's own `[guid] = true` watches under its stand-in id. Other characters' watches are left out. Changes the player makes to the Watch List that session are not saved.
- **Saved variable(s):** `KrowiAF_Achievements` (read only), stand-ins of `KrowiAF_SavedData` and `KrowiAF_Achievements`
- **Runs:** every load while unconverted

### SV-M41 Registry: a character without an id gets the next one
- **Location:** `SavedVariables/SavedData.lua:78-87`; from `Upsert`, `Register` and `PutImportedCharacter` (`:100,119,260`)
- **Trigger:** if-nil-then-set on `CharacterList[guid].Id`
- **What it does:** Sets `Id = NextCharacterId or 1`, raises `NextCharacterId` by 1, and adds the id to the session lookups. `NextCharacterId` never goes down, so a deleted character's id is never reused.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first login of a new character, at its first import, or in an unconverted session for the logged-in character (on the stand-in)

## DATA
### DATA-M01 CharacterList created when missing
- **Removed:** at 19ea0037; the owner's defaults make `CharacterList` at each load, `SavedVariables/SavedData.lua:21` (SV slice)

### DATA-M02 Character record upsert and points reset
- **Location:** `Data/AchievementCache.lua:241-242`, `Krowi_AchievementFilter.lua:79`; the writes are the owner's `Upsert` and `ResetPoints` (`SavedVariables/SavedData.lua:91-107`, `:146-148`, SV slice)
- **Trigger:** if-nil-then-set plus overwrite
- **What it does:** creates `CharacterList[guid] = {}` when missing and gives a record without one the next registry `Id` (`SavedVariables/SavedData.lua:77-87`); overwrites `Name`, `Realm`, `Class`, `Faction` with the current values (keyed by GUID, so a rename or faction change under the same GUID updates the record); `Points = Points or -1`; at walk start `ResetPoints` then sets `Points = 0` before the walk adds this character's earned points again (`Data/AchievementCache.lua:85`)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** the upsert at every `PLAYER_LOGIN` before the data load (`Krowi_AchievementFilter.lua:79`) and again at every cache walk; the points reset at every cache walk (each login, and each Data Manager rebuild, `Features/DataManager/Characters.lua:105-106`)

### DATA-M03 KrowiAF_Achievements and its four sub-tables created when missing
- **Removed:** at 19ea0037; the owner's defaults make `Completed`, `NotCompleted` and `Watched` (`SavedVariables/Achievements.lua:24-28`); `LastCompleted` is no longer made and is retired (`:34`) (SV slice)

### DATA-M04 FirstCompletedOn keeps the earliest date
- **Removed:** at 19ea0037; now in the owner's `SetEarnedBy`, `SavedVariables/Achievements.lua:66`, `:75` (SV slice)

### DATA-M05 Earned achievement removes the character's progress record
- **Removed:** at 19ea0037; now in the owner's `SetEarnedBy`, which sets the character's slot to `false` instead of deleting it, `SavedVariables/Achievements.lua:77-81` (SV slice)

### DATA-M06 Progress record reset per walk
- **Removed:** at 19ea0037; the owner's `SetNotEarnedBy` keeps the slot's table and trims indices above the criteria count the walk passes (`SavedVariables/Achievements.lua:84-112`, called from `Data/AchievementCache.lua:57`) (SV slice)

### DATA-M07 LastCompleted rebuilt
- **Removed:** at 19ea0037; the list is in memory only, rebuilt by `SavedVariables/Achievements.lua:262-267`; the saved key is retired (`:34`) (SV slice)

### DATA-M08 Watched ids no longer in the data set are deleted
- **Location:** `Data/SpecialCategories.lua:52-64`; the write is the owner's `DropWatched` (`SavedVariables/Achievements.lua:330-332`, SV slice)
- **Trigger:** cleanup
- **What it does:** a `Watched[id]` whose id has no achievement object this session is set to nil, with every character's and the account-wide mark, whichever scope the Watch List shows
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every login after the cache walk (Watch List `LoadData`, `Data/SpecialCategories.lua:174-177`), on each Watch List sub-category redraw (`Options/Layout.lua:76`, which waits for the cache walk, `Options/Layout.lua:49-63`) and on each Watch List reload (`ReloadWatchedAchievements`, from `Options/Layout.lua:147` and `CopyAccountWideToCharacter`, `Data/SpecialCategories.lua:100`). The reload is gated only on the special categories (`Data/SpecialCategories.lua:69`), not on the walk, so a reload between `TriggerOnSpecialCategoriesLoaded` and the end of the walk would delete the marks of watched ids the walk has not created yet (game-known ids without data); code-evident, not verified in game

### DATA-M09 Empty Watched entry removed
- **Removed:** at 19ea0037; now in the owner's `SetWatched`, `SavedVariables/Achievements.lua:317-320` (SV slice)

### DATA-M10 Copy watched achievements to the current character
- **Location:** `Data/SpecialCategories.lua:94-101`; the write is the owner's `CopyWatchedToCharacter` (`SavedVariables/Achievements.lua:282-288`, SV slice)
- **Trigger:** player action (options button `Options/Layout.lua:153-159`, disabled while `categories.watchList.characterSpecific` is off)
- **What it does:** sets `Watched[id][characterId] = true` (the player's registry id) for every key of `Watched` (account-wide and other characters' entries alike, though the code comments say account-wide only), then reloads the Watch List, which runs DATA-M08; does nothing without a player GUID (`Data/SpecialCategories.lua:96-98`); deletes nothing itself
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on click

### DATA-M11 Clear watched achievements
- **Location:** `Data/SpecialCategories.lua:87-91`, `Data/SpecialCategoryAchievements.lua:166-171`; the write is the owner's `SetWatched` (`SavedVariables/Achievements.lua:290-321`, SV slice)
- **Trigger:** cleanup when a Watch List root empties; player action (`Options/Layout.lua:97`, the Watch List's clear-all, refused with a chat line before the special categories exist, `:88-91`)
- **What it does:** calls `SetWatched(achievement, false)` for every id in `Watched`: removes the current scope's mark (character id or `AccountWide`) and the entry when it becomes empty; for an id without an achievement object `SetWatched` returns at once, so those entries stay (`SavedVariables/Achievements.lua:293-295`)
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on unwatch when a Watch List root's `Achievements` or `Children` list is empty; on the options action

### DATA-M12 Excluded ids no longer in the data set are deleted
- **Location:** `Data/SpecialCategories.lua:33-39`; the write is the owner's `DropUnknownExcluded` (`SavedVariables/SavedData.lua:197-199`, SV slice)
- **Trigger:** cleanup
- **What it does:** `ExcludedAchievements[id] = nil` for an id with no achievement object this session
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login after the cache walk (Excluded `LoadData`, `Data/SpecialCategories.lua:225-228`), and on each Excluded rebuild from the options (`Options/Layout.lua:80`, `:191`)

### DATA-M13 Empty ExcludedAchievements table removed
- **Location:** `Data/SpecialCategoryAchievements.lua:244`; the write is the owner's `ClearExcluded(true)` (`SavedVariables/SavedData.lua:202-208`, SV slice)
- **Trigger:** cleanup
- **What it does:** `KrowiAF_SavedData.ExcludedAchievements = nil` when the table holds no key after an include (also when it was already nil)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each include once the special categories exist; an include in the load's first seconds returns before it (`Data/SpecialCategoryAchievements.lua:223-225`), leaving an empty table until the next include

### DATA-M14 Tab order clean-up
- **Location:** `Gui/Gui.lua:326-355`; the `Tabs`/`TabKeys` rows go through the owner's `RemoveAddonTabs` (`Gui/Gui.lua:340`, `SavedVariables/SavedData.lua:212-222`)
- **Trigger:** cleanup and renumbering
- **What it does:** for every addon in `tabs.order` that is neither `Blizzard_AchievementUI` nor loaded: removes its `tabs.order` and `tabs.show` entries and its rows in `KrowiAF_SavedData.Tabs` and `KrowiAF_SavedData.TabKeys`; then renumbers the remaining `tabs.order` entries 1..n in their old order
- **Saved variable(s):** the settings store (`tabs.order`, `tabs.show`; Settings slice) and `KrowiAF_SavedData` (`Tabs`, `TabKeys`)
- **Runs:** once per session, at the first `TabsOrderGetActiveKeys` (`Gui/Gui.lua:381-398`); a plugin addon disabled for one login loses its tab's order, visibility and binding row for good, and the indices of the other tabs shift

### DATA-M15 First-time swap of the two Achievements tabs
- **Location:** `Gui/Gui.lua:357-378`, `:388-394`
- **Trigger:** version-like flag (`FirstTimeSetUp.AchievementTabsSwitched` nil)
- **What it does:** finds the row indices of Blizzard's "Achievements" tab and the addon's "Achievements" tab in `KrowiAF_SavedData.Tabs` (read with `savedData.Get`, `Gui/Gui.lua:359`; both default 1 when not found) and writes each index as the other tab's `tabs.order` value (`Gui/Gui.lua:368-369`), sets `window.microButtonTab` to the addon's tab index (`:370`), sets `AchievementTabsSwitched = true` and `YBindingPending = true` (`:392-393`); errors are printed, not raised (`:373-378`), and the flags are set even after an error
- **Saved variable(s):** settings store (`tabs.order`, `window.microButtonTab`), `KrowiAF_SavedData.FirstTimeSetUp`
- **Runs:** once per account

### DATA-M16 Y key moved to the micro button's tab
- **Location:** `Gui/Gui.lua:419-432`
- **Trigger:** flag `FirstTimeSetUp.YBindingPending`
- **What it does:** rebinds Y from `TOGGLEACHIEVEMENT` to the micro button tab's binding in the account binding set and saves it; clears `YBindingPending` (also when Y was bound to something else)
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; the game's account key bindings
- **Runs:** at `PLAYER_LOGIN` until it succeeds or finds nothing to move

### DATA-M17 RememberLastPosition created when missing
- **Location:** `Gui/Gui.lua:444` (`savedData.Table("RememberLastPosition")`, `SavedVariables/Owner.lua:107-122`); on write, the owner's `SetPosition` (`SavedVariables/SavedData.lua:226-230`) called from `Gui/Gui.lua:15`, `Gui/MovableFrames.lua:51`, `Gui/TextFrame/TextFrameMixin.lua:54`
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_SavedData.RememberLastPosition = {}` when missing (and `KrowiAF_SavedData` itself when the read makes it, `SavedVariables/Owner.lua:112-115`); deletes nothing
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each position read or write

### DATA-M18 Default window positions written
- **Location:** `Gui/Gui.lua:14-20`, `:445-447`; `Gui/TextFrame/TextFrameMixin.lua:53-60`
- **Trigger:** if-nil-then-set (no saved entry) and reset
- **What it does:** a missing `AchievementWindow` entry becomes `{X = 96, Y = -116}`; `TextFrame` is overwritten with `{X = 0, Y = 0, Point = "CENTER"}` on every show of the text window
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at each positioning without a saved entry; text window: every show

### DATA-M19 Per-character achievement data deleted
- **Removed:** at 19ea0037; now the owner's `ClearCompletedForCharacter`, `ClearNotCompletedForCharacter` and `DeleteCharacter`, `SavedVariables/Achievements.lua:177-221` (SV slice)

### DATA-M20 Character record deleted
- **Removed:** at 19ea0037; now the owner's `Delete`, which also deletes the character's achievement records and watches, `SavedVariables/SavedData.lua:128-143` (SV slice)

### DATA-M21 FirstTimeSetUp created when missing
- **Location:** `Gui/Gui.lua:388` (`savedData.Table("FirstTimeSetUp")`, `SavedVariables/Owner.lua:107-122`)
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_SavedData.FirstTimeSetUp = {}` when missing; deletes nothing
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** once per session (first `TabsOrderGetActiveKeys`)

## WIN
### WIN-M01 Faction filters reset at window load
- **Location:** `Gui/WindowFrames/FilterButton/FilterButton.lua:22` (calls `Filters.lua:99-110`, defined in another slice)
- **Trigger:** `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`) when Blizzard's achievement window loads
- **What it does:** in the `filters` object, the root `Faction` and the `Faction` of `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]` become `{ Neutral = true, Alliance = <player is Alliance>, Horde = <player is Horde> }`, overwriting what the player set; nothing deleted
- **Saved variable(s):** `KrowiAF_Settings` (filter profile, `filters`)
- **Runs:** every session, at the first load of Blizzard_AchievementUI (`Gui/Gui.lua:104`)

### WIN-M02 Summary count fallback
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:341`
- **Trigger:** if-nil-then-default on read: `addon.Settings.Get("summary.numAchievements") or 25`
- **What it does:** uses 25 when the setting reads nil; writes nothing
- **Saved variable(s):** none
- **Runs:** every Summary update

### WIN-M03 Last completed list rebuild
- **Removed:** at 19ea0037; the list is no longer saved: `RefreshLastCompleted` keeps it in memory by GUID (`SavedVariables/Achievements.lua:223-272`), migration 4 deletes the old saved `KrowiAF_Achievements.LastCompleted` (`Settings/Conversion.lua:380`; retired key, `SavedVariables/Achievements.lua:34`), and the Summary's rebuild rule is now a runtime entry, WIN-100 (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-348`)

## GUI
### GUI-M01 KrowiAF_MapVerifier defaults
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-89`
- **Trigger:** if nil then set, on every `GetData()` call
- **What it does:** `addon.SavedVariables.MapVerifier.Whole()` creates `KrowiAF_MapVerifier` as `{}` if nil, without a `Version` (`SavedVariables/MapVerifier.lua:22-29`); `GetData` then sets each missing field: `Cursor=1`, `RangeStart=1`, `RangeEnd=3000`, and `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments` as `{}` (`Gui/MapVerifier/MapVerifierMixin.lua:79-87`). It deletes nothing. While the owner is detached (a saved `Version` above 1), the defaults go into the session's stand-in instead.
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** every time any Map Verifier function reads the data (on show and on every action), never at login

### GUI-M02 Map Verifier cursor auto-correction
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:189-194,1258-1262`
- **Trigger:** the saved `Cursor` is not a valid map id on this client
- **What it does:** sets `Cursor` to the next valid id after `Cursor - 1` within the cached range, and leaves it unchanged when there is none
- **Saved variable(s):** `KrowiAF_MapVerifier.Cursor`
- **Runs:** on every show and every `UpdateDisplay`

### GUI-M03 Calendar default position written
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280` (called from `Gui/Gui.lua:445-447`), through `addon.SavedVariables.SavedData.SetPosition` (`SavedVariables/SavedData.lua:225-232`)
- **Trigger:** `KrowiAF_SavedData.RememberLastPosition.Calendar` is nil when the calendar loads; also the Reset button and turning off "Remember frame position" (`Options/Layout.lua:363-367,568-577`)
- **What it does:** `SetPosition("Calendar", ...)` creates `KrowiAF_SavedData.RememberLastPosition` if nil, then overwrites `.Calendar` with `{X = 150, Y = -80}`. Any earlier position, including its `Point`, is lost. On the load path the table already exists: `SetFrameToLastPosition` made it empty on its read (`savedData.Table`, `Gui/Gui.lua:444`) before calling `ResetPosition`.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at `Blizzard_AchievementUI` load when the key is missing, and on the player's reset actions

## ER
### ER-M01 EventObservations created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:38`
- **Trigger:** if-nil-then-set
- **What it does:** `store = addon.SavedVariables.SavedData.Table("EventObservations")` on first use by the watcher or its debug log (`GetLog` calls `Store()`, `Features/EventReminders/Data/EventObserver.lua:300-302`): the owner makes `EventObservations = {}` when absent, and `KrowiAF_SavedData = {}` when that is absent too (`SavedVariables/Owner.lua:107-122`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first `Store()` call each session (watcher run or Data Manager log)

### ER-M02 Region and family entries created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:75-84`
- **Trigger:** if-nil-then-set
- **What it does:** creates `EventObservations[region] = {}` and `[region][familyKey] = {Seen = {}}` when an observation needs them.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new POI observation

### ER-M03 Observations trimmed to 64
- **Location:** `Features/EventReminders/Data/EventObserver.lua:183-186`
- **Trigger:** cleanup
- **What it does:** when a family/region already holds 64 observations, the oldest (`Seen[1]`) is removed before the new one is appended.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new observation

### ER-M04 Learned start ignored under a changed schedule
- **Location:** `Features/EventReminders/Data/EventObserver.lua:233`, `Features/EventReminders/Data/EventObserver.lua:141-147`, `Features/EventReminders/Data/EventObserver.lua:257`
- **Trigger:** version check (the family's definition string)
- **What it does:** a saved `Anchor`/`RotationAnchor` counts only when its `Definition` equals the family's current one; otherwise it is ignored (the shipped anchor is used) and overwritten, with the new `Definition`, at the next confirmation. Nothing is deleted.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** every lookup / every confirmation

### ER-M05 Active reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:760-776`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** marks the active login pass as run (ER-166), then empties the in-memory lists `shown.ActiveEventPopUpsShown` and `shown.ActiveEventChatMessagesShown` in place (`wipe`); then, for a channel whose trigger Show is off, records every currently active event as shown (EndTime or 9999999999).
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every login and reload, after `onLoginDelay`, while `eventReminders.enabled` is on

### ER-M06 Upcoming reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:786-816`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** empties the in-memory lists `shown.UpcomingCalendarEventPopUpsShown` and `shown.UpcomingCalendarEventChatMessagesShown` in place (`wipe`); for a channel whose Show is off, records each upcoming holiday's StartTime.
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every login and reload, after `onLoginUpcomingDelay`, while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on; the pass marks itself run (ER-166) while `eventReminders.enabled` alone is on (`Features/EventReminders/AlertSystem.lua:791`)

### ER-M07 Ended reminder records dropped
- **Location:** `Features/EventReminders/AlertSystem.lua:641-654`, `Features/EventReminders/AlertSystem.lua:708`
- **Trigger:** cleanup
- **What it does:** deletes every record in `shown.ActiveEventPopUpsShown` and `shown.ActiveEventChatMessagesShown` whose value (end time) is before now. The upcoming lists are not cleaned.
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every refresh tick

### ER-M08 Placeholder end time replaced by the real one
- **Location:** `Features/EventReminders/AlertSystem.lua:480-481`, `Features/EventReminders/AlertSystem.lua:507-508`
- **Trigger:** "fix" of old data
- **What it does:** a record holding 9999999999 (no end time known when reminded) is replaced with the event's EndTime once it has one (or stays 9999999999).
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** each pass over active events

### ER-M09 Per-event toggle defaults registered
- **Location:** `Features/EventReminders/EventOptions.lua:16-24`
- **Trigger:** if-nil-then-set (registered entry default)
- **What it does:** for every event id of the data, registers the default `not hideByDefault` for its map key; a profile with no saved entry reads that default. Nothing is written to the saved table.
- **Saved variable(s):** `KrowiAF_Settings` (read side only)
- **Runs:** every load, in the options build

## FEAT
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

## TEST
### TEST-M01 Retired TestRequest drop
- **Location:** `Tests/Tests.lua:600-603`
- **Trigger:** cleanup of a key left by the retired Request-GameTests.ps1
- **What it does:** `KrowiAF_DebugTable.TestRequest ~= nil` (read through the owner's `Get`) -> `Set("TestRequest", nil)`, without running it (`Tests/Tests.lua:601-602`); the key is still declared for `Tests/Tests.lua` so the owner accepts it (`SavedVariables/DebugTable.lua:15`)
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every login and reload (PLAYER_ENTERING_WORLD with isLogin or isReload)

### TEST-M02 Debug mode put back after an unfinished /kaftest run
- **Location:** `Tests/Tests.lua:612-617`
- **Trigger:** `KrowiAF_DebugTable.Tests.DebugSwitchedByRun` is true
- **What it does:** clears the flag in the table the owner's `Get("Tests")` handed out and sets `advanced.debugInfo` to false, printing a line (`Tests/Tests.lua:605,613-616`)
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings` (the account-scoped `advanced.debugInfo`, `Settings/Declarations.lua:25`)
- **Runs:** every login/reload, unless a matrix plan is pending (`Tests/Tests.lua:607-611`)

### TEST-M03 Lazy creation of the test tables
- **Location:** `Tests/Tests.lua:42`, `Tests/Tests.lua:106`, `Tests/Tests.lua:115`, `Tests/Tests.lua:482`, `Tests/Pictures.lua:361-365`, `Tests/Pictures.lua:880`, `SavedVariables/Owner.lua:105-138`
- **Trigger:** if-nil-then-set
- **What it does:** the owner's `Table` makes `KrowiAF_DebugTable` when missing and the key's table when missing, for `.Tests` (`Tests/Tests.lua:42`), `.Pictures` (`Tests/Pictures.lua:880`) and `.PicturesRestore` (`Tests/Pictures.lua:362`); `.PicturesRestoreProfile` is `Set` to `CurrentProfile("options")` when `Get` finds it nil (`Tests/Pictures.lua:363-365`; `Set` too makes `KrowiAF_DebugTable` when missing, `SavedVariables/Owner.lua:129-136`); `.Tests.Runs`, `.Tests.History`, `.Tests.Matrix` each `or {}` in place
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on first use (any `/kaftest login`, report, run or pictures step)

### TEST-M04 Pictures restore: old key rename
- **Location:** `Tests/Pictures.lua:850-859`
- **Trigger:** rename (a key without a dot, written by a run before the settings store, such as "WarbandHeaderColor")
- **What it does:** maps `key` -> `addon.Settings.Renames.Values["Achievements." .. key]`; a key with no mapping is skipped (its value is dropped with the journal at `Tests/Pictures.lua:860-861`)
- **Saved variable(s):** `KrowiAF_DebugTable.PicturesRestore` -> the settings store
- **Runs:** every PLAYER_LOGIN while a journal is left, and at the end of a pictures run

### TEST-M05 Stale matrix plan drop
- **Location:** `Tests/Tests.lua:524-531`
- **Trigger:** cleanup: `plan.Running == plan.Index` (a step began and never finished), or combat, or debug mode off at the step's login
- **What it does:** puts the feature switches back from `plan.Restore`, turns debug mode off if the plan turned it on, sets `Matrix.Pending = nil` (`Tests/Tests.lua:492-499`)
- **Saved variable(s):** `KrowiAF_DebugTable`, the options profile in `KrowiAF_Settings`/`KrowiAF_Options` (feature switches) and `advanced.debugInfo`
- **Runs:** 5 s after a login/reload with a pending plan on the plan's character

### TEST-M06 History trim
- **Location:** `Tests/Tests.lua:115-119`
- **Trigger:** cleanup (retention)
- **What it does:** removes the oldest `History` entries until `#History <= keep` (10, or more during a `/kaftest run` or a pending matrix, TEST-003)
- **Saved variable(s):** `KrowiAF_DebugTable.Tests.History`
- **Runs:** on every suite report

### TEST-M07 Pictures runs trim
- **Location:** `Tests/Pictures.lua:880-884`
- **Trigger:** cleanup (retention)
- **What it does:** appends the new run, then removes the oldest until 5 remain
- **Saved variable(s):** `KrowiAF_DebugTable.Pictures`
- **Runs:** at the start of every `/kaftest pictures` run

### TEST-M08 Reminder records created for the chat-pass scenarios
- **Removed:** at 19ea0037; the chat-pass scenarios write into the alert system's in-memory lists `alertSystem.Shown` and only remove their own entries (`Tests/Events.lua:541,564-567`; `Features/EventReminders/AlertSystem.lua:7-13`), so no saved table is made or cleared (TEST-036)

## LIBO
### LIBO-M01 Window block sanitised and rewritten on first window build
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:229-239,431-438`
- **Trigger:** first `GetFrame` in the session (first open of the window by any Krowi addon)
- **What it does:** `ReadWindow` copies only valid fields of `saved.Window`: `Point` only if `{anchor, anchor, number, number}`, `Size` only if `Size[2]` is a number (width coerced with `tonumber(...) or 0`), the four flags only if boolean, `Changed` only if a number; anything else (unknown keys, wrong types) is dropped. `WriteShared` then replaces `saved.Window` in every registered addon's table with a fresh copy of the chosen block (`Krowi_Options.lua:271-277,438`), deleting dropped keys from the saved data.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window` (and the equivalent table of every other loaded Krowi addon)
- **Runs:** once per session, at first window build

### LIBO-M02 Newest Window block wins across addons
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:258-268,378-381`
- **Trigger:** first need of the shared state; a tab registered after the window exists
- **What it does:** picks the `Window` block with the highest `Changed` among all tabs' tables (no `Changed` counts as 0; a tie keeps the first tab in name order) and uses it for the session; WriteShared (M01) copies it over the others. A tab registered after the window exists gets `saved.Window = copy of Shared()` overwriting its own (`Krowi_Options.lua:379-380`).
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window`
- **Runs:** once per session (plus once per late-registered tab)

### LIBO-M03 Height and position clamped on open
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:66`; `WindowLayout.lua:168-192`; `Libs/Krowi_Options/WindowMixin.lua:197`
- **Trigger:** window Init, every OnShow, UI scale / display size change
- **What it does:** height raised to at least 560 (`Libs/Krowi_Options/WindowMixin.lua:66`) and lowered to at most screen height / scale (`WindowLayout.lua:183-184`) on the frame only (Size is not rewritten). When `ApplyWidth(true)` changes the scale or width it re-anchors the window TOPLEFT to UIParent BOTTOMLEFT and saves that as `Point` (`WindowLayout.lua:174-180,191`), so simply opening the window on a different screen/scale can rewrite the saved Point.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.Point`, `.Changed`
- **Runs:** every show and on scale/resolution events while shown

### LIBO-M04 WideView missing means on
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:71`
- **Trigger:** Init with a block that has no `WideView` (pre-2.2 data or never toggled)
- **What it does:** treats nil as true; nothing is written until the player toggles it.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.WideView` (read only)
- **Runs:** every window build

### LIBO-M05 Select value repaired while the row is drawn
- **Location:** `Libs/Krowi_Options/RowMixins.lua:392-421`
- **Trigger:** a select option whose saved value is not among its current choices, is not nil, is not its default, and has no Placeholder and no Confirm
- **What it does:** calls the addon's `option:Set(default)` (or the first choice when there is no default) while the page draws the row, once per stale value (`Repaired`/`RepairedFrom` guard); lights the reload bar when the option needs a reload (`RowMixins.lua:418`, `ChangedQuietly` `:215-217`). The player is not told.
- **Saved variable(s):** whatever store the addon's option writes (KAF: through the AceConfig setter, `Options/Window/Source.lua:191-199`, into `addon.Settings`)
- **Runs:** every draw/refresh of such a row

## LIBS
### LIBS-M01 Minimap hide rewritten from minimap.showIcon
- **Location:** `Libs/Krowi_Util/Icon.lua:53`
- **Trigger:** every load, unconditional
- **What it does:** sets the saved `minimap.icon.hide` to `not minimap.showIcon` before registering the icon. Before: whatever `hide` was saved (possibly stale from a session where the icon was shown or hidden through the setting, since `Icon:Show/Hide` never write it). After: `hide` matches `minimap.showIcon`. Deletes nothing; `minimapPos` and `lock` untouched.
- **Saved variable(s):** `KrowiAF_Settings.Options.Profiles[<profile of the logged-in character>]["minimap.icon"]` (written back at logout as a difference from `{ hide = true }`)
- **Runs:** every load (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:45-46`)

## BULK
none (no file in this slice reads or writes a saved variable)

