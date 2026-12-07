## ROOT
### ROOT-M01 Browsing history left by 100.3 and older
- **Location:** `BrowsingHistory.lua:9-13`
- **Trigger:** cleanup of a field older versions wrote and never read
- **What it does:** creates `KrowiAF_SavedData` as `{}` if nil, then sets `KrowiAF_SavedData.BrowsingHistory = nil` (deleting whatever records were there)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (ADDON_LOADED, `Krowi_AchievementFilter.lua:50`)

### ROOT-M02 Tab tables created if missing
- **Location:** `Api/TabDataApi.lua:165-168`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData`, `.TabKeys`, `.Tabs` each set to `{}` when nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, once per tab registration (ADDON_LOADED)

### ROOT-M03 New tabs appended to the saved tab list
- **Location:** `Api/TabDataApi.lua:23-36,172-175`
- **Trigger:** a registered tab not found in `KrowiAF_SavedData.Tabs`
- **What it does:** appends `{AddonName, Name, BindingName}` to `Tabs` and its label to `TabKeys`; the new index becomes the tab's default order. An existing tab keeps its index and its old `BindingName` and label (never updated)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (ADDON_LOADED); only changes data for a new tab

### ROOT-M04 Micro-button tab index past the end
- **Location:** `Globals.lua:289-298`
- **Trigger:** `window.microButtonTab > #KrowiAF_SavedData.Tabs`
- **What it does:** after the tab cleanup (`Gui/Gui.lua:385-402`), sets `window.microButtonTab` to the index of KAF's Achievements tab. An index that is in range but points at a different tab after a removal is left alone
- **Saved variable(s):** `KrowiAF_Settings` (`window.microButtonTab`)
- **Runs:** every login (PLAYER_LOGIN), on a change of the micro-button option (`Options/General.lua:348-351`) and after an options-profile switch (`Options/General.lua:564-567`)

### ROOT-M05 Taint diagnostics sessions created and trimmed
- **Location:** `TaintDiagnostics.lua:153-174`
- **Trigger:** if-nil-then-set; cap
- **What it does:** creates `KrowiAF_DebugTable`, `.TaintDiagnostics`, `.Sessions` when nil; appends this session; removes the oldest sessions until at most 5 remain
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load while `advanced.taintDiagnostics` is on (default on)

### ROOT-M06 /kafwhere table created
- **Location:** `Globals.lua:236-237`
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_DebugTable` and `.Where` when nil
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on each `/kafwhere` in debug mode

### ROOT-M07 Excluded achievements table created
- **Location:** `Objects/Achievement.lua:137-149`
- **Trigger:** if-nil-then-set
- **What it does:** `Exclude` creates `KrowiAF_SavedData.ExcludedAchievements` when nil; `Include` returns early when it is nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each exclude/include

### ROOT-M08 Faction filters reset to the character's faction
- **Location:** `Filters.lua:93-110`, called from `Gui/WindowFrames/FilterButton/FilterButton.lua:22`
- **Trigger:** `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`)
- **What it does:** in the current filter profile, in the root set, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]`: `Faction.Neutral = true`, `Faction.Alliance = addon.Faction.IsAlliance`, `Faction.Horde = addon.Faction.IsHorde`, overwriting whatever the player set
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[<profile>].filters`)
- **Runs:** once per session, when Blizzard's achievement window loads and the filter button is made (`Gui/Gui.lua:104`)

### ROOT-M09 Minimap icon hide flag rewritten
- **Location:** `Krowi_AchievementFilter.lua:47-49`, `Libs/Krowi_Util/Icon.lua:52-54`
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

## SET
### SET-M01 Settings store structure fill
- **Location:** `Settings/Store.lua:543-553`
- **Trigger:** if-nil-then-set
- **What it does:** `root.Account = root.Account or {}`; for each of `Options` and `Filters`: the section, its `Profiles` and `ProfileOf` tables created when missing; the character's current profile (`ProfileOf[character]` or "Default") created as `{}` when missing. Deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load (ADDON_LOADED, through `Settings/Migrations.lua:398`)

### SET-M02 First weekday of the calendar filled from the game
- **Location:** `Options/Layout.lua:19-30`, called from `Options/Layout.lua:32-36` (mayLoad true) and `Options/Layout.lua:1423-1425` (mayLoad false)
- **Trigger:** if-unset-then-set (value outside 1..7, the declared -1)
- **What it does:** when `calendar.firstWeekDay` is not 1..7: at login loads `Blizzard_Calendar` if needed (commented "breaks Blizzard_Calendar", `Options/Layout.lua:27`) and sets the current options profile's value to `CALENDAR_FIRST_WEEKDAY`; after a profile switch, copy or reset it does so only when `Blizzard_Calendar` is already loaded, else leaves -1 for the next login.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["calendar.firstWeekDay"]`)
- **Runs:** every load (options PostLoad) and after every options-profile action

### SET-M03 Search preview count clamped to the window height
- **Location:** `Options/Layout.lua:385-390`, called from `Options/Layout.lua:392-397` and `Options/Layout.lua:1429`
- **Trigger:** clamp
- **What it does:** recomputes the slider max of `searchBox.numberOfSearchPreviews` (`17 + floor(heightOffset / 29)`, `Options/Options.lua:100-103`); when the saved count is above it, sets the count to the max.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["searchBox.numberOfSearchPreviews"]`)
- **Runs:** on every change of `window.achievementFrameHeightOffset`, and after an options-profile action before the achievement window loaded. Not at login: PostLoad only sets the max (`Options/Layout.lua:35`).

### SET-M04 Options window saved table
- **Location:** `Options/Window/Window.lua:15-20`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.OptionsWindow = KrowiAF_SavedData.OptionsWindow or {}` and `.Seen = .Seen or {}`. Deletes nothing.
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
- **Location:** `Settings/Migrations.lua:360-379,383-399`; called at `Krowi_AchievementFilter.lua:24`
- **Trigger:** version check (`Version` < n), at `ADDON_LOADED` before any setting is read
- **What it does:**
  - Builds `sv` from the six saved variables and walks `Steps` in order.
  - Step 1 always runs its own function (`RunFirst`), which returns "current" once `Version` ≥ 1.
  - Step n > 1 runs only when `Version == n-1`. The walk stops at the first step that does not reach its number, or on "failed", "error" or "waiting".
  - Afterwards it assigns `KrowiAF_Settings = sv.Settings or {}`, writes back `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` (nil once cleared), and calls `Store.Load`.
  - A first install walks all three steps in one load (1, then 2, then 3).
- **Saved variable(s):** `KrowiAF_Settings`, `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions` (`KrowiAF_SavedData` and `KrowiAF_Achievements` are changed in place)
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
- **What it does:** Sets `KrowiAF_SavedData.AlertSystem` to nil (the pop-ups' grow direction before #188), plus `CalendarEventsCache`, `CalendarEventsCacheTest`, `DFHashVerify`, `VerifyHash`, `ElvUISkin`, `GW2_UISkin`, `FeaturesTutorial`, `WatchedAchievements`, `ActiveEvents` and `DebugTable`.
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
- **Saved variable(s):** `KrowiAF_Achievements`, `KrowiAF_SavedData`
- **Runs:** once; the mark persists until the clear removes `Verifications`

### SV-M07 Migration 1, step: old variables and DataIntegrityManager marks cleared
- **Location:** `Settings/Migrations.lua:129-135`
- **Trigger:** migration 1 passed with `ClearOld`
- **What it does:** `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` become nil. `KrowiAF_SavedData.Build`, `.Version`, `.Fixes` and `.Verifications` become nil.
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
  - **Per code, unread leaves never pass:** `Touched()` is false for "unread" records and `Matches` is always false for them. A file with any unread leaf therefore fails at every update, so migrations 2 and 3 never run, and `migrations.Failed` prints the chat line every session (`Krowi_AchievementFilter.lua:80-82`).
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
- **Location:** `Settings/Migrations.lua:335-351`
- **Trigger:** an error in step n > 1
- **What it does:**
  - On an error: `MigrationFailed = {Step = n, AddonVersion, Error}`. `Version` stays n-1, so the step runs again at the next load.
  - On a later pass, the record is removed if its `Step` is n.
  - No chat line.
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
- **Location:** `BrowsingHistory.lua:9-13`
- **Trigger:** cleanup
- **What it does:** Creates `KrowiAF_SavedData` if nil and sets `KrowiAF_SavedData.BrowsingHistory = nil`.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (`Krowi_AchievementFilter.lua:50`)

### SV-M15 Tab registry: tables created and new tabs appended
- **Location:** `Api/TabDataApi.lua:160-183,23-36`
- **Trigger:** if-nil-then-set
- **What it does:**
  - Creates `KrowiAF_SavedData`, `.TabKeys` and `.Tabs` when nil.
  - Appends `{AddonName, Name, BindingName}` and `"<addon display> - <tab display>"` for a tab not yet listed.
  - An existing row is never updated.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, per registered tab (`Krowi_AchievementFilter.lua:32`)

### SV-M16 Tab order clean-up: tabs of unloaded addons removed, order renumbered
- **Location:** `Gui/Gui.lua:326-360,384-402`
- **Trigger:** cleanup at the first `TabsOrderGetActiveKeys` of a session (`Globals.lua:290`, `Api/TabDataApi.lua:86,101`)
- **What it does:**
  - For each addon in `tabs.order` (registered defaults plus the current profile's saved entries) other than Blizzard's and not loaded:
    - `RemoveEntries("tabs.order")` and `RemoveEntries("tabs.show")` in the current profile.
    - `tremove` of its rows from `KrowiAF_SavedData.Tabs` and `TabKeys`.
  - Then rewrites `tabs.order` as 1..n in sort order; only values that differ from the registered default are saved.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** once per session

### SV-M17 First-time set-up: KAF's Achievements tab swapped with Blizzard's
- **Location:** `Gui/Gui.lua:362-375,392-398`
- **Trigger:** if-nil-then-set on `KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched`
- **What it does:**
  - Swaps the `tabs.order` of Blizzard's and KAF's "Achievements" tabs and sets `window.microButtonTab` to KAF's index, in the current options profile only.
  - Sets `AchievementTabsSwitched = true` and `YBindingPending = true`.
  - Errors are printed and swallowed (`:377-382`).
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Settings`
- **Runs:** once per account

### SV-M18 First-time set-up: Y key moved to the micro button's tab
- **Location:** `Gui/Gui.lua:420-436`
- **Trigger:** `FirstTimeSetUp.YBindingPending`
- **What it does:**
  - At `PLAYER_LOGIN`, when the account binding set is active and the player is out of combat: if Y is bound to `TOGGLEACHIEVEMENT` and the micro button's tab has another command, it rebinds Y and saves the account bindings.
  - Then it clears `YBindingPending`. A refused bind leaves it set.
- **Saved variable(s):** `KrowiAF_SavedData` (plus the game's key bindings)
- **Runs:** at every login until done

### SV-M19 Micro button tab index repaired
- **Location:** `Globals.lua:289-297`
- **Trigger:** "fix" of an out-of-range index
- **What it does:** If `window.microButtonTab > #KrowiAF_SavedData.Tabs`, it sets it to KAF's Achievements tab's index.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every login (`Krowi_AchievementFilter.lua:93`)

### SV-M20 Character list created and the logged-in character upserted
- **Location:** `Data/SavedData/CharacterData.lua:6-21`; `Data/AchievementCache.lua:222-223`
- **Trigger:** if-nil-then-set; refresh
- **What it does:**
  - Creates `CharacterList` if nil.
  - Rewrites the current GUID's `Name`, `Realm`, `Class` and `Faction`.
  - Sets `Points` to -1 if nil, then to 0 when the walk starts; the walk sums the points again.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (`CharacterData.Load`); every cache walk

### SV-M21 Achievement records' tables created
- **Location:** `Data/SavedData/AchievementData.lua:18-24`
- **Trigger:** if-nil-then-set
- **What it does:** Creates `KrowiAF_Achievements`, `.Completed`, `.NotCompleted`, `.LastCompleted` and `.Watched` when nil.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every load

### SV-M22 Progress record replaced at each walk; removed once earned
- **Location:** `Data/SavedData/AchievementData.lua:45-53,70-76`
- **Trigger:** cleanup during the cache walk
- **What it does:**
  - Each walk sets `NotCompleted[id][guid] = {}` before refilling it.
  - When the character earns the achievement, its `NotCompleted[id][guid]` is deleted.
  - Empty `NotCompleted[id]` tables are not removed.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk, and on each earn

### SV-M23 Watched list: unknown ids deleted, empty entries removed
- **Location:** `Data/SavedData/AchievementData.lua:249-252,261-281`
- **Trigger:** cleanup
- **What it does:**
  - When the Watch List loads or reloads, every `Watched` id not in `addon.Data.Achievements` is deleted.
  - Removing the last flag of an id deletes the id.
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** at the special categories' load (`Data/SpecialCategories.lua:100-103`) and at each reload of the list (`Options/Layout.lua:76,147`)

### SV-M24 Excluded list: unknown ids deleted, the table removed when empty
- **Location:** `Data/SpecialCategories.lua:6-18,25-27`; `Data/SpecialCategoryAchievements.lua:244-249`; `Options/Layout.lua:199-218`
- **Trigger:** cleanup
- **What it does:**
  - Ids not in `addon.Data.Achievements` are deleted when the Excluded list loads.
  - An emptied `ExcludedAchievements` becomes nil after an include.
  - "Include all" sets it to nil.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at load of the Excluded list; on each include

### SV-M25 Data Manager: Ignore, Delete and Import
- **Location:** `Features/DataManager/Characters.lua:89-136`; `Features/DataManager/Transfer.lua:96-136`
- **Trigger:** player action; if-nil-then-set on import
- **What it does:**
  - **Ignore:** sets `Ignore` and the three `ExcludeFrom*` flags, and deletes the character's `NotCompleted` entries.
  - **Un-ignore:** clears them and re-walks the cache when it is the logged-in character.
  - **Ticking a tooltip box:** clears `Ignore`.
  - **Delete:** removes the `CharacterList` entry plus its `EarnedBy`, `NotCompleted` and `LastCompleted`; `Watched` is not touched.
  - **Import:** replaces the `CharacterList` entry, fills a missing `Name` and `Realm` from the GUID (the server id and the hex id, as SV-M05), and writes the earned dates and progress.
- **Saved variable(s):** `KrowiAF_SavedData`, `KrowiAF_Achievements`
- **Runs:** on the player's action

### SV-M26 Event reminder records: reset per session, placeholder fixed, ended ones forgotten
- **Location:** `Features/EventReminders/AlertSystem.lua:459-475,491-504,626-639,726-790`
- **Trigger:** cleanup and "fix" of a placeholder
- **What it does:**
  - **At login or reload** (after the delay, reminders on): the two active-event tables are set to `{}`, and the two upcoming tables to `{}` with the upcoming toggle on. Events of a trigger that is off are pre-marked as shown.
  - **Placeholder fix:** a record holding the placeholder `9999999999` is overwritten with the event's real end time once known.
  - **Every refresh:** active-event records whose end time has passed are deleted.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login or reload; every refresh tick

### SV-M27 Event observations: tables created, list capped, stale learned starts ignored
- **Location:** `Features/EventReminders/Data/EventObserver.lua:34-40,74-83,181-185,228-235`
- **Trigger:** if-nil-then-set; cap; definition check
- **What it does:**
  - Creates `EventObservations`, `[region]` and `[family] = {Seen = {}}` when missing.
  - Keeps the newest 64 observations per family.
  - A learned `Anchor` whose saved `Definition` differs from the current schedule definition is not used, but it stays saved.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every 300 s while reminders are on (Retail)

### SV-M28 Pop Out records: table created, log capped, cyclic chain broken, closed ones removed
- **Location:** `Features/PopOut/AchievementPopout.lua:26-37,62-65,220-231,297-316`
- **Trigger:** if-nil-then-set; cap; "fix" of a cyclic `SnappedParentId`; cleanup
- **What it does:**
  - Creates `AchievementPopouts` when nil.
  - `PopoutLifecycleLog` is kept at the newest 40 lines.
  - At load, a `SnappedParentId` chain that loops is cut at the entry found (`SnappedParentId = nil`).
  - A pop-out the player closes loses its saved entry. A pop-out hidden for another reason keeps it.
  - Ids not in the data are kept (`:283-291`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at load and logout (log); at load (cycle fix); on close

### SV-M29 Window positions: created and reset to fixed defaults
- **Location:** `Gui/Gui.lua:13-20,443-457`; `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-281`; `Gui/TextFrame/TextFrameMixin.lua:53-61`; `Options/Layout.lua:346-366,549-576`
- **Trigger:** if-nil-then-set
- **What it does:**
  - Creates `RememberLastPosition` when nil.
  - A missing position calls the frame's `ResetPosition`. That writes `AchievementWindow {96, -116}`, `Calendar {150, -80}` or `TextFrame {0, 0, "CENTER"}` into the saved table.
  - Turning a Remember toggle off resets that window's saved position.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first placement of each frame; on toggle off or Reset

### SV-M30 Options window saved table created; wrong-typed window fields ignored
- **Location:** `Options/Window/Window.lua:15-20`; `Libs/Krowi_Options/Krowi_Options.lua:229-238,271-287`
- **Trigger:** if-nil-then-set; validation on read
- **What it does:**
  - Creates `OptionsWindow` and `.Seen` when nil.
  - Krowi_Options reads `Window` field by field, dropping a field of the wrong type or shape. On the next change it rewrites the whole block, so the dropped fields leave the file.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at each open of the options window; on each window-state change

### SV-M31 Map Verifier defaults and cursor repair; import replaces tables
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-90,1256-1265,637-643`
- **Trigger:** if-nil-then-set; "fix" of a cursor on an unknown map; replace on import
- **What it does:**
  - Sets missing fields to their defaults.
  - On show, moves `Cursor` to the next known map id.
  - Import wipes and refills `Maps`, `Links`, `Expansions`, `ParentOverrides`, `NameOverrides` and `Comments`; cursor and range are kept.
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** at each use of the tool

### SV-M32 Taint diagnostics sessions capped
- **Location:** `TaintDiagnostics.lua:153-174`
- **Trigger:** if-nil-then-set; cap
- **What it does:** Creates `KrowiAF_DebugTable.TaintDiagnostics.Sessions`, appends this session, and trims to the newest 5.
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load with `advanced.taintDiagnostics` on (default on)

### SV-M33 Test runner leftovers cleaned at login
- **Location:** `Tests/Tests.lua:533-563,117-121,453-470`
- **Trigger:** cleanup
- **What it does:**
  - Deletes `KrowiAF_DebugTable.TestRequest`, written by a retired tool.
  - If `Tests.DebugSwitchedByRun` is set, clears it and sets `advanced.debugInfo` to false.
  - Trims `Tests.History` to 10 outside runs.
  - Drops a matrix plan whose step did not finish, or when in combat or with debug off; the feature switches are restored.
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** every login or reload

### SV-M34 Picture-run settings restored, old key names renamed
- **Location:** `Tests/Pictures.lua:837-873,877-885`
- **Trigger:** rename and restore at `PLAYER_LOGIN`
- **What it does:**
  - Writes each value in `KrowiAF_DebugTable.PicturesRestore` back with `Settings.Set`, only when `PicturesRestoreProfile` is the current options profile.
  - A key without a dot (pre-store name such as `"WarbandHeaderColor"`) is mapped through `Renames.Values["Achievements." .. key]`.
  - Then both keys are cleared.
  - `Pictures` is kept at the newest 5 runs.
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings`
- **Runs:** every login (restore); per picture run (cap)

### SV-M35 /kafwhere record list created
- **Location:** `Globals.lua:236-238`
- **Trigger:** if-nil-then-set
- **What it does:** Creates `KrowiAF_DebugTable` and `.Where` and appends a record; there is no cap.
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

## DATA
### DATA-M01 CharacterList created when missing
- **Location:** `Data/SavedData/CharacterData.lua:7`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.CharacterList = KrowiAF_SavedData.CharacterList or {}`; deletes nothing
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:41`)

### DATA-M02 Character record upsert and points reset
- **Location:** `Data/SavedData/CharacterData.lua:10-21`, `Data/AchievementCache.lua:222-223`
- **Trigger:** if-nil-then-set plus overwrite
- **What it does:** creates `CharacterList[guid] = {}` when missing; overwrites `Name`, `Realm`, `Class`, `Faction` with the current values (keyed by GUID, so a rename or faction change under the same GUID updates the record); `Points = Points or -1`, then `Points = 0` before the walk adds this character's earned points again
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every cache walk (each login, and each Data Manager rebuild)

### DATA-M03 KrowiAF_Achievements and its four sub-tables created when missing
- **Location:** `Data/SavedData/AchievementData.lua:19-23`
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_Achievements`, `.Completed`, `.NotCompleted`, `.LastCompleted`, `.Watched` when nil; deletes nothing
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every load

### DATA-M04 FirstCompletedOn keeps the earliest date
- **Location:** `Data/SavedData/AchievementData.lua:37-43`
- **Trigger:** "fix" of old data on each write
- **What it does:** `FirstCompletedOn = min(FirstCompletedOn, epoch)`; an earlier date from any character replaces a later one; a per-character `EarnedBy[guid]` date is never changed once set (`:46`)
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk and every earn

### DATA-M05 Earned achievement removes the character's progress record
- **Location:** `Data/SavedData/AchievementData.lua:48-52`
- **Trigger:** cleanup
- **What it does:** when a character has earned an achievement, `NotCompleted[id][guid]` is set to nil; the achievement-level table stays even when empty
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk and every earn

### DATA-M06 Progress record reset per walk
- **Location:** `Data/SavedData/AchievementData.lua:70-76`
- **Trigger:** overwrite
- **What it does:** `NotCompleted[id][guid] = {}` replaces the previous record before the criteria are written again; criteria indices that no longer exist go
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every cache walk and every earn, for not-completed, non-account-wide achievements of a character not marked `Ignore`

### DATA-M07 LastCompleted rebuilt
- **Location:** `Data/SavedData/AchievementData.lua:185-193`
- **Trigger:** overwrite
- **What it does:** `LastCompleted[guid]` replaced by a newly built list (DATA-045)
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** at every summary update unless the saved list's length equals `summary.numAchievements`, the update is not an earn and the list was built once this session (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:340-348`); in practice the first summary build of each session, after each earn, and whenever the length differs

### DATA-M08 Watched ids no longer in the data set are deleted
- **Location:** `Data/SavedData/AchievementData.lua:277-279`
- **Trigger:** cleanup
- **What it does:** a `Watched[id]` whose id has no achievement object this session is set to nil, with every character's and the account-wide mark
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every login after the cache walk (Watch List `LoadData`), and on each Watch List reload (`ReloadWatchedAchievements`, from `Options/Layout.lua:147` and `CopyAccountWideToCharacter`). The reload is gated only on the special categories (`Data/SavedData/AchievementData.lua:288`), not on the walk, so a reload between `TriggerOnSpecialCategoriesLoaded` and the end of the walk would delete the marks of watched ids the walk has not created yet (game-known ids without data); code-evident, not verified in game

### DATA-M09 Empty Watched entry removed
- **Location:** `Data/SavedData/AchievementData.lua:249-252`
- **Trigger:** cleanup
- **What it does:** after an unwatch, `Watched[id]` is set to nil when it holds no key
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on each unwatch

### DATA-M10 Copy watched achievements to the current character
- **Location:** `Data/SavedData/AchievementData.lua:214-223`
- **Trigger:** player action (options button)
- **What it does:** sets `Watched[id][currentGuid] = true` for every key of `Watched` (account-wide and other characters' entries alike); deletes nothing
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on click

### DATA-M11 Clear watched achievements
- **Location:** `Data/SavedData/AchievementData.lua:255-259`, `Data/SpecialCategoryAchievements.lua:166-171`
- **Trigger:** cleanup when a Watch List root empties; player action (`Options/Layout.lua:97`)
- **What it does:** calls `SetWatched(false)` on every id with an achievement object: removes the current scope's mark (character or `AccountWide`) and the entry when it becomes empty; ids without an object are left
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on unwatch when a Watch List root's `Achievements` or `Children` list is empty; on the options action

### DATA-M12 Excluded ids no longer in the data set are deleted
- **Location:** `Data/SpecialCategories.lua:11-17`
- **Trigger:** cleanup
- **What it does:** `ExcludedAchievements[id] = nil` for an id with no achievement object this session
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login after the cache walk (Excluded `LoadData`), and on each Excluded rebuild from the options (`Options/Layout.lua:80`, `:191`)

### DATA-M13 Empty ExcludedAchievements table removed
- **Location:** `Data/SpecialCategoryAchievements.lua:244-249`
- **Trigger:** cleanup
- **What it does:** `KrowiAF_SavedData.ExcludedAchievements = nil` when it holds no key after an include
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each include

### DATA-M14 Tab order clean-up
- **Location:** `Gui/Gui.lua:326-360`
- **Trigger:** cleanup and renumbering
- **What it does:** for every addon in `tabs.order` that is neither `Blizzard_AchievementUI` nor loaded: removes its `tabs.order` and `tabs.show` entries and its rows in `KrowiAF_SavedData.Tabs` and `KrowiAF_SavedData.TabKeys`; then renumbers the remaining `tabs.order` entries 1..n in their old order
- **Saved variable(s):** the settings store (`tabs.order`, `tabs.show`; Settings slice) and `KrowiAF_SavedData` (`Tabs`, `TabKeys`)
- **Runs:** once per session, at the first `TabsOrderGetActiveKeys` (`Gui/Gui.lua:385-402`); a plugin addon disabled for one login loses its tab's order, visibility and binding row for good, and the indices of the other tabs shift

### DATA-M15 First-time swap of the two Achievements tabs
- **Location:** `Gui/Gui.lua:362-398`
- **Trigger:** version-like flag (`FirstTimeSetUp.AchievementTabsSwitched` nil)
- **What it does:** finds the row indices of Blizzard's "Achievements" tab and the addon's "Achievements" tab in `KrowiAF_SavedData.Tabs` (both default 1 when not found) and writes each index as the other tab's `tabs.order` value (`Gui/Gui.lua:363-373`), sets `window.microButtonTab` to the addon's tab index, sets `AchievementTabsSwitched = true` and `YBindingPending = true`; errors are printed, not raised (`:377-382`)
- **Saved variable(s):** settings store (`tabs.order`, `window.microButtonTab`), `KrowiAF_SavedData.FirstTimeSetUp`
- **Runs:** once per account

### DATA-M16 Y key moved to the micro button's tab
- **Location:** `Gui/Gui.lua:423-436`
- **Trigger:** flag `FirstTimeSetUp.YBindingPending`
- **What it does:** rebinds Y from `TOGGLEACHIEVEMENT` to the micro button tab's binding in the account binding set and saves it; clears `YBindingPending` (also when Y was bound to something else)
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; the game's account key bindings
- **Runs:** at `PLAYER_LOGIN` until it succeeds or finds nothing to move

### DATA-M17 RememberLastPosition created when missing
- **Location:** `Gui/Gui.lua:14`, `:448`; `Gui/MovableFrames.lua:51`; `Gui/TextFrame/TextFrameMixin.lua:54`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.RememberLastPosition = ... or {}`
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each position read or write

### DATA-M18 Default window positions written
- **Location:** `Gui/Gui.lua:13-20`, `:449-451`; `Gui/TextFrame/TextFrameMixin.lua:53-61`
- **Trigger:** if-nil-then-set (no saved entry) and reset
- **What it does:** a missing `AchievementWindow` entry becomes `{X = 96, Y = -116}`; `TextFrame` is overwritten with `{X = 0, Y = 0, Point = "CENTER"}` on every show of the text window
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at each positioning without a saved entry; text window: every show

### DATA-M19 Per-character achievement data deleted
- **Location:** `Data/SavedData/AchievementData.lua:128-148`
- **Trigger:** cleanup (player action in the Data Manager, `Features/DataManager/Characters.lua:111`, `:135`)
- **What it does:** `ClearCompletedForCharacter` removes `Completed[id].EarnedBy[guid]` for every id (`FirstCompletedOn` is kept, even when only that character set it); `ClearNotCompletedForCharacter` removes `NotCompleted[id][guid]` for every id (empty id tables stay); `DeleteForCharacter` does both and removes `LastCompleted[guid]`
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on the Data Manager action

### DATA-M20 Character record deleted
- **Location:** `Data/SavedData/CharacterData.lua:27-29`
- **Trigger:** cleanup
- **What it does:** `KrowiAF_SavedData.CharacterList[guid] = nil`
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** not found (no caller in the shipped tree)

### DATA-M21 FirstTimeSetUp created when missing
- **Location:** `Gui/Gui.lua:392`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.FirstTimeSetUp = KrowiAF_SavedData.FirstTimeSetUp or {}`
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
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:340-348` (calls `Data/SavedData/AchievementData.lua:185-192`, another slice)
- **Trigger:** the saved list for this character is not a table, or its length differs from `summary.numAchievements`, or the update comes from `ACHIEVEMENT_EARNED`, or it is the first Summary update of the session
- **What it does:** replaces `KrowiAF_Achievements.LastCompleted[<character GUID>]` with a freshly built list of the character's last completed achievement ids
- **Saved variable(s):** `KrowiAF_Achievements` (per character inside, keyed by GUID)
- **Runs:** on Summary show and update, when the trigger holds. The rebuilt list starts from the game's `GetLatestCompletedAchievements` cut to the setting, adds this session's newly earned ids up to the setting, then up to the setting's number of the character's own earned ids by date with no cap on the total (`Data/SavedData/AchievementData.lua:150-192`), so its length can differ from the setting and the trigger then holds on every update

## GUI
### GUI-M01 KrowiAF_MapVerifier defaults
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-90`
- **Trigger:** if nil then set, on every `GetData()` call
- **What it does:** creates `KrowiAF_MapVerifier` as `{}` if nil, then sets each missing field: `Cursor=1`, `RangeStart=1`, `RangeEnd=3000`, and `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments` as `{}`. It deletes nothing.
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** every time any Map Verifier function reads the data (on show and on every action), never at login

### GUI-M02 Map Verifier cursor auto-correction
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:190-195,1259-1263`
- **Trigger:** the saved `Cursor` is not a valid map id on this client
- **What it does:** sets `Cursor` to the next valid id after `Cursor - 1` within the cached range, and leaves it unchanged when there is none
- **Saved variable(s):** `KrowiAF_MapVerifier.Cursor`
- **Runs:** on every show and every `UpdateDisplay`

### GUI-M03 Calendar default position written
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-281` (called from `Gui/Gui.lua:449-451`)
- **Trigger:** `KrowiAF_SavedData.RememberLastPosition.Calendar` is nil when the calendar loads; also the Reset button and turning off "Remember frame position" (`Options/Layout.lua:362-366,567-576`)
- **What it does:** creates `KrowiAF_SavedData.RememberLastPosition` if nil, then overwrites `.Calendar` with `{X = 150, Y = -80}`. Any earlier position, including its `Point`, is lost.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at `Blizzard_AchievementUI` load when the key is missing, and on the player's reset actions

## ER
### ER-M01 EventObservations created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:36`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.EventObservations = KrowiAF_SavedData.EventObservations or {}` on first use by the watcher or its log.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first `Store()` call each session (watcher run or Data Manager log)

### ER-M02 Region and family entries created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:74-83`
- **Trigger:** if-nil-then-set
- **What it does:** creates `EventObservations[region] = {}` and `[region][familyKey] = {Seen = {}}` when an observation needs them.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new POI observation

### ER-M03 Observations trimmed to 64
- **Location:** `Features/EventReminders/Data/EventObserver.lua:182-185`
- **Trigger:** cleanup
- **What it does:** when a family/region already holds 64 observations, the oldest (`Seen[1]`) is removed before the new one is appended.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new observation

### ER-M04 Learned start ignored under a changed schedule
- **Location:** `Features/EventReminders/Data/EventObserver.lua:232`, `Features/EventReminders/Data/EventObserver.lua:140-146`, `Features/EventReminders/Data/EventObserver.lua:256`
- **Trigger:** version check (the family's definition string)
- **What it does:** a saved `Anchor`/`RotationAnchor` counts only when its `Definition` equals the family's current one; otherwise it is ignored (the shipped anchor is used) and overwritten, with the new `Definition`, at the next confirmation. Nothing is deleted.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** every lookup / every confirmation

### ER-M05 Active reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:731-747`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** replaces `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` with `{}`; then, for a channel whose trigger Show is off, records every currently active event as shown (EndTime or 9999999999).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login and reload, after `onLoginDelay`, while `eventReminders.enabled` is on

### ER-M06 Upcoming reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:757-783`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** replaces `UpcomingCalendarEventPopUpsShown` and `UpcomingCalendarEventChatMessagesShown` with `{}`; for a channel whose Show is off, records each upcoming holiday's StartTime.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login and reload, after `onLoginUpcomingDelay`, while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on

### ER-M07 Ended reminder records dropped
- **Location:** `Features/EventReminders/AlertSystem.lua:626-639`, `Features/EventReminders/AlertSystem.lua:680`
- **Trigger:** cleanup
- **What it does:** deletes every record in `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` whose value (end time) is before now. The upcoming tables are not cleaned.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every refresh tick

### ER-M08 Placeholder end time replaced by the real one
- **Location:** `Features/EventReminders/AlertSystem.lua:465-466`, `Features/EventReminders/AlertSystem.lua:492-493`
- **Trigger:** "fix" of old data
- **What it does:** a record holding 9999999999 (no end time known when reminded) is replaced with the event's EndTime once it has one (or stays 9999999999).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** each pass over active events

### ER-M09 Per-event toggle defaults registered
- **Location:** `Features/EventReminders/EventOptions.lua:16-24`
- **Trigger:** if-nil-then-set (registered entry default)
- **What it does:** for every event id of the data, registers the default `not hideByDefault` for its map key; a profile with no saved entry reads that default. Nothing is written to the saved table.
- **Saved variable(s):** `KrowiAF_Settings` (read side only)
- **Runs:** every load, in the options build

## FEAT
### FEAT-M01 Imported character: name and realm from the GUID
- **Location:** `Features/DataManager/Transfer.lua:110-116`
- **Trigger:** if-nil-then-set on import
- **What it does:** when the imported `Character` has no `Name` or `Realm`, splits the GUID on "-" and sets `Realm` to the second part and `Name` to the third. For a `Player-<server id>-<hex id>` GUID this gives the numeric server id as realm and the hex id as name, not a readable name.
- **Saved variable(s):** `KrowiAF_SavedData.CharacterList`
- **Runs:** on every successful import

### FEAT-M02 AchievementPopouts table creation
- **Location:** `Features/PopOut/AchievementPopout.lua:62-65`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData.AchievementPopouts = KrowiAF_SavedData.AchievementPopouts or {}`
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every call of `SavedPopouts()` (open, move, close, Load)

### FEAT-M03 Pop Out entry creation on open
- **Location:** `Features/PopOut/AchievementPopout.lua:127-131`
- **Trigger:** if-nil-then-set
- **What it does:** with persistence on, writes `{}` for an achievement opened without a saved entry, so a later snap can save its parent.
- **Saved variable(s):** `KrowiAF_SavedData.AchievementPopouts`
- **Runs:** every Pop Out open

### FEAT-M04 Pop Out lifecycle log creation and cap
- **Location:** `Features/PopOut/AchievementPopout.lua:31-36`
- **Trigger:** if-nil-then-set; cleanup
- **What it does:** creates `PopoutLifecycleLog` as `{}`, appends a line, then removes the oldest lines until 40 remain.
- **Saved variable(s):** `KrowiAF_SavedData.PopoutLifecycleLog`
- **Runs:** at ADDON_LOADED (Start), after the data load (Load) and at PLAYER_LOGOUT, while Pop Out is started

### FEAT-M05 PopoutHideDebug creation
- **Location:** `Features/PopOut/AchievementPopout.lua:221`
- **Trigger:** if-nil-then-set
- **What it does:** creates `PopoutHideDebug` as `{}`; never pruned.
- **Saved variable(s):** `KrowiAF_SavedData.PopoutHideDebug`
- **Runs:** on every Pop Out hide

### FEAT-M06 Cyclic SnappedParentId repair
- **Location:** `Features/PopOut/AchievementPopout.lua:297-316`
- **Trigger:** "fix" of old data
- **What it does:** walks each saved entry's `SnappedParentId` chain through the saved table; when it loops back on an id already seen, sets that entry's `SnappedParentId` to nil (logs a debug line).
- **Saved variable(s):** `KrowiAF_SavedData.AchievementPopouts`
- **Runs:** every login with persistence on and at least one saved Pop Out (after the data load)

## TEST
### TEST-M01 Retired TestRequest drop
- **Location:** `Tests/Tests.lua:539-542`
- **Trigger:** cleanup of a key left by the retired Request-GameTests.ps1
- **What it does:** `KrowiAF_DebugTable.TestRequest ~= nil` -> set to nil, without running it
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every login and reload (PLAYER_ENTERING_WORLD with isLogin or isReload)

### TEST-M02 Debug mode put back after an unfinished /kaftest run
- **Location:** `Tests/Tests.lua:550-555`
- **Trigger:** `KrowiAF_DebugTable.Tests.DebugSwitchedByRun` is true
- **What it does:** clears the flag and sets `advanced.debugInfo` to false, printing a line
- **Saved variable(s):** `KrowiAF_DebugTable`, `KrowiAF_Settings` (the account-scoped `advanced.debugInfo`, `Settings/Declarations.lua:25`)
- **Runs:** every login/reload, unless a matrix plan is pending (`Tests/Tests.lua:545-549`)

### TEST-M03 Lazy creation of the test tables
- **Location:** `Tests/Tests.lua:42-43`, `Tests/Tests.lua:108`, `Tests/Tests.lua:117`, `Tests/Tests.lua:421`, `Tests/Pictures.lua:361-363`, `Tests/Pictures.lua:878-879`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_DebugTable = KrowiAF_DebugTable or {}`; `.Tests`, `.Tests.Runs`, `.Tests.History`, `.Tests.Matrix`, `.Pictures`, `.PicturesRestore` each `or {}`; `.PicturesRestoreProfile = or CurrentProfile("options")`
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on first use (any `/kaftest login`, report, run or pictures step)

### TEST-M04 Pictures restore: old key rename
- **Location:** `Tests/Pictures.lua:849-858`
- **Trigger:** rename (a key without a dot, written by a run before the settings store, such as "WarbandHeaderColor")
- **What it does:** maps `key` -> `addon.Settings.Renames.Values["Achievements." .. key]`; a key with no mapping is skipped (its value is dropped with the journal at `Tests/Pictures.lua:859`)
- **Saved variable(s):** `KrowiAF_DebugTable.PicturesRestore` -> the settings store
- **Runs:** every PLAYER_LOGIN while a journal is left, and at the end of a pictures run

### TEST-M05 Stale matrix plan drop
- **Location:** `Tests/Tests.lua:463-470`
- **Trigger:** cleanup: `plan.Running == plan.Index` (a step began and never finished), or combat, or debug mode off at the step's login
- **What it does:** puts the feature switches back from `plan.Restore`, turns debug mode off if the plan turned it on, sets `Matrix.Pending = nil` (`Tests/Tests.lua:431-438`)
- **Saved variable(s):** `KrowiAF_DebugTable`, the options profile in `KrowiAF_Settings`/`KrowiAF_Options` (feature switches) and `advanced.debugInfo`
- **Runs:** 5 s after a login/reload with a pending plan on the plan's character

### TEST-M06 History trim
- **Location:** `Tests/Tests.lua:117-121`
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
- **Location:** `Tests/Events.lua:527-529`, `Tests/Events.lua:552-561`
- **Trigger:** if-nil-then-set, then cleanup
- **What it does:** `ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` get `or {}`; after the scenario the `kaftest-chat-<i>` entries are removed and a table the scenario created is set back to nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** each chat-pass scenario of `/kaftest events`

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
- **Runs:** every load (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:47-48`)

## BULK
none (no file in this slice reads or writes a saved variable)

