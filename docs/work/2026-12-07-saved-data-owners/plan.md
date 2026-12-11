# Plan: one owner per saved variable, and a leaner saved file
Brief: [brief.md](brief.md), signed by Krowi, 2026-12-07. Status: stages 1-3 merged ([#514](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/514), [#518](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/518), [#520](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/520)); stage 4, the release, waits on Krowi's go (Krowi, 2026-12-08: "Release later this week")

The agent's working file. Four stages (brief, Rollout), each a PR off `main` merged by the session once its checks pass.

| Stage | Branch | Worktree | Closes (Done when) |
|---|---|---|---|
| 1 Owners and the rule | `feature/2026-12-07-saved-data-owners` (this branch: it already carries the brief, so stage 1's PR brings the work folder to `main`) | this one | 1, 8 (check only), 9 (baseline), 2 (rule and log built, exceptions listed), 14 (in part) |
| 2 Every access through its owner | `feature/2026-12-07-saved-data-owners-2`, off `main` after stage 1's merge | `New-Worktree.ps1 feature/2026-12-07-saved-data-owners-2` | 2, 3, 14 (in part) |
| 3 The new formats and the conversion | `feature/2026-12-07-saved-data-owners-3`, off `main` after stage 2's merge | `New-Worktree.ps1 feature/2026-12-07-saved-data-owners-3` | 3 (the last two entries), 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 |
| 4 Release (gated) | `main`, through `krowi:release` on Krowi's go | main checkout | Follow-ups |

Stage 2 lands as one PR with one commit per area (characters, achievements, excluded, tabs, windows, debug and map verifier, Pop Out, Event reminders, Data Manager, tests), each commit removing that area's ignore entries, so a bisect or a revert can stop at an area.

## Files that change

### Stage 1: owners and the rule (no data changes)

New (9):
- `SavedVariables/Files.xml`: `Owner.lua`, `SavedData.lua`, `Achievements.lua`, `DebugTable.lua`, `MapVerifier.lua`, `Legacy.lua`, in that order.
- `SavedVariables/Owner.lua`: the one constructor the five owners share (`addon.SavedVariables.New(spec)`): the declared keys with their owning module, `DeclareKey(key, module)` for a feature's keys, `Declared()`, `Get(key)` (the live value, for reading; creates nothing), `Table(key)` and `Set(key, value)` (only for a key's own module: a feature, the options window), `Load(sv, settingsVersion)` (binds the live table, or a stand-in when the format check fails, and logs undeclared and retired keys), `Log`, `FormatVersion`, `Detached`, and the test seams `StartWriteLog(log)`/`StopWriteLog()`. As #511 decided, a key absent today stays absent until today's code writes it (no declared table made up front), and the live table is handed out, never a proxy. A sixth file the brief does not name (see Open questions, 2).
- `SavedVariables/SavedData.lua`: moved from `Settings/SavedData.lua` (#511), with `Data/SavedData/CharacterData.lua`'s `Upsert`, `AddPoints` and `Delete`. Declares in its key table the core's keys with their module: `CharacterList`, `ExcludedAchievements`, `Tabs`, `TabKeys`, `RememberLastPosition`, `FirstTimeSetUp` (this file), `OptionsWindow` (`Options/Window/Window.lua`, handed to Krowi_Options). The runner and retired keys as today.
- `SavedVariables/Achievements.lua`: the storage half of `Data/SavedData/AchievementData.lua`: `Load`'s four keys declared (`Completed`, `NotCompleted`, `LastCompleted`, `Watched`); the writes `SetEarnedBy`, `SetNotEarnedBy`, `SetCriteriaProgress`, `ClearCompletedForCharacter`, `ClearNotCompletedForCharacter`, `DeleteForCharacter`, `SetWatched`, `CopyAccountWideToCharacter` (its write half), `RefreshLastCompleted`, `RegisterNewAchievementEarned`; the reads `IsEarnedByCharacter`, `GetEarnedByCharacter`, `GetEarnedByCharacterWithinDateRange`. Its two reads of `CharacterList[guid].Ignore` go through `SavedData.Get("CharacterList")` from the start, so the move adds no exception. `FormatVersion = 1`.
- `SavedVariables/DebugTable.lua`: declares `Where` (`Globals.lua`), `TaintDiagnostics` (`TaintDiagnostics.lua`), `Tests`, `TestRequest`, `Pictures`, `PicturesRestore`, `PicturesRestoreProfile` (`Tests/`), and any further key the census of the PC's files finds (Order of work, 1.2). Never creates `KrowiAF_DebugTable` for a player who has none.
- `SavedVariables/MapVerifier.lua`: declares `Cursor`, `RangeStart`, `RangeEnd`, `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments`, owned by `Gui/MapVerifier/MapVerifierMixin.lua`. Never creates the table for a player.
- `SavedVariables/Legacy.lua`: `KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions` declared migration-only (module `Settings/Migrations.lua`, no keys handed out), so the census and the rule know all eight.
- `Tests/SavedWrites.lua`: the snapshot (copy of the owned saved variables), the diff (paths that changed, absent and empty entries told apart) and the cover check against a write log; the in-game runner and the headless runner load the same file.
- `.claude/tools/headless/bench-playtime.lua`: the play-time benchmark (Proof, Done when 9), built here so its first run is on `main` before any owner change (Measurement).

Moved or deleted (5): `Settings/SavedData.lua` (to `SavedVariables/SavedData.lua`), `Data/SavedData/Files.xml`, `Data/SavedData/SavedData.lua`, `Data/SavedData/CharacterData.lua`, `Data/SavedData/AchievementData.lua`.

Where each function of the two old files lands (the non-storage ones leave the owners; `addon.Data` does not exist yet when `SavedVariables/` loads, so the namespace is `addon.SavedVariables.<Owner>`):

| Function | Lands in |
|---|---|
| `CharacterData.Load`, `Upsert`, `AddPoints`, `Delete` | `SavedVariables/SavedData.lua` (`Load` into the owner's `Load`) |
| `AchievementData.Load`, the writes and reads listed above | `SavedVariables/Achievements.lua` |
| `IgnoreAchievement` and its id list | `Data/AchievementCache.lua`, its only caller |
| `LoadWatchedAchievements`, `ReloadWatchedAchievements`, `ClearWatchedAchievements`, the reload half of `CopyAccountWideToCharacter`, `LoadAchievements`' walk | `Data/SpecialCategories.lua`, next to the Excluded loader (they touch frames: `KrowiAF_CategoriesFrame`, `addon.Gui`) |
| `LoadAchievements`' clean-up of ids no longer in the data (`sourceTable[id] = nil`) | an owner write `Achievements.DropUnknownWatched(id)` |

Edited (about 33):
- `Krowi_AchievementFilter.toc`: `SavedVariables\Files.xml` right after `Settings\Files.xml`, before `Api\Files.xml` (whose `TabDataApi.lua` names the owner at load).
- `Settings/Files.xml` (drops `SavedData.lua`), `Data/Files.xml` (drops the `SavedData\Files.xml` include).
- `Settings/Migrations.lua`: `migrations.Load` hands every owner its saved variable after the run (`CheckFormats`: the format check, Done when 8); comment on the step list says a format change bumps the owner's `FormatVersion` in the same migration.
- `Krowi_AchievementFilter.lua`: the owners' `Load` in place of `addon.SavedData.Load()` and `addon.Data.SavedData.Load()`.
- `Diagnostics.lua`: prints every owner's `Log`.
- The 11 callers of `addon.Data.SavedData` (21 calls): `Data/AchievementCache.lua`, `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Features/DataManager/Characters.lua`, `Features/DataManager/Transfer.lua`, `Gui/AchievementCalendar/Frame/FrameMixin.lua`, `Gui/AchievementTooltip/BlizzardDefault.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`, `Krowi_AchievementFilter.lua`, `Objects/Achievement.lua`, `Options/Layout.lua`.
- The declarations: `Api/TabDataApi.lua`, `Data/SpecialCategories.lua`, `Gui/Gui.lua`, `Options/Window/Window.lua` lose their `DeclareKey` lines (the core's keys are declared in `SavedVariables/SavedData.lua`); `Features/EventReminders/AlertSystem.lua`, `Features/EventReminders/Data/EventObserver.lua`, `Features/PopOut/AchievementPopout.lua` keep theirs, with the module as a path the rule reads.
- `Tests/Tests.lua` (the write log and the snapshot around each suite: a `saved-writes` FAIL line on an unlogged change, else an observation), `Tests/Files.xml` (`SavedWrites.lua` before `Tests.lua`), `Tests/SpecialCategories.lua` (its two calls renamed).
- `.claude/tools/Check-Repo.ps1`: `saved-data` covers the four owned variables (`KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`), named only in their owner file and `Settings/Migrations.lua`; every key named through an owner is declared there, every declared key is named; the new `saved-data-writes` rule (no assignment, `tinsert`, `tremove` or `wipe` into a record taken from an owner outside the key's module, local tracking modelled on `blizzard-frames` in `.claude/tools/headless/blizzard-api.lua`); `settings-direct` exempts `SavedVariables/Legacy.lua` (it names the three old variables as whole words); both rules in `$alwaysOn`.
- `.claude/tools/Check-Repo.ignore`: 43 of the 45 `saved-data` entries kept (the two of `Data/SavedData/AchievementData.lua` and `CharacterData.lua` go with those files), plus today's other direct names (`KrowiAF_Achievements` in `Transfer.lua`, `MostProgress.lua`, `OtherFaction.lua`, `SummaryFrameMixin.lua`; `KrowiAF_DebugTable` in `Globals.lua`, `TaintDiagnostics.lua`, `Options/General.lua`; `KrowiAF_MapVerifier` in `MapVerifierMixin.lua`) and today's record writes (`saved-data-writes`: `Characters.lua` flags and `Ignore`, `AchievementCache.lua` `character.Points = 0`, `Transfer.lua`'s `CharacterList` assignment, `Gui.lua`'s `tremove` on `Tabs` and `TabKeys`, `Data/SpecialCategories.lua`'s clean-up of excluded ids no longer in the data). `AchievementButtonMixin.lua` needs no entry: its two lines are commented-out code, which the rule skips. No other allowlist names the moved files (`Check-Repo.globals`, `.jobs`, `.blizzard-api`, `.dropped-layers` checked: only `.jobs` names `Data/AchievementCache.lua`, which stays).
- `.claude/tools/README.md`: both rules' lines.
- `.claude/tools/headless/run-tests.lua`: the new headless suite `owners`; the six `loadAddonFile("Data/SavedData/...")` sites (lines 623, 5714, 5857-5858, 5970-5971) load the owners; the `settings` suite's four `saveddata-*` scenarios on the new namespace, `Recorded` unchanged.
- `.claude/tools/headless/options-env.lua`: the owners' `Load` step after the migrations; `ctx.StartWriteLog()`/`ctx.CheckWrites()` for whole-addon boots.
- `Tests/README.md` (the `owners` suite, the `saved-writes` check), `docs/architecture.md` (load order: `SavedVariables/`, `Data/SavedData/` gone), `CLAUDE.md` (*Saved variables*: one owner per variable, the two rules; within 16 KB and 200 lines).

What stays for stage 2: 43 `saved-data` entries and the new ones above; every key on `SavedWrites.lua`'s `Pending` list (written directly, reported, not failed); no `Version` stamped anywhere.

### Stage 2: every access through its owner (no format changes)

Each area adds its write functions to the owner, moves its files to them and removes its ignore entries. Write sites, not ignore entries, set the work:

| Area | Files | Owner writes added |
|---|---|---|
| Characters | `Data/AchievementCache.lua` (`Ignore` read, `character.Points = 0`), `Features/DataManager/Characters.lua` (flags, `Ignore`), `Features/DataManager/Options.lua`, `Features/DataManager/Transfer.lua` (`CharacterList[guid] = data.Character`), `Gui/AchievementTooltip/BlizzardDefault.lua`, `Gui/AchievementTooltip/MostProgress.lua`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua`, `Gui/WindowFrames/AchievementFrameHeader.lua` | `SavedData`: `ResetPoints`, `SetCharacterFlag`, `SetCharacterIgnored`, `PutImportedCharacter`; reads through `Get("CharacterList")` |
| Achievements | `Features/DataManager/Transfer.lua` (`GatherCharacter`), `Gui/AchievementTooltip/MostProgress.lua`, `Gui/AchievementTooltip/OtherFaction.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua` (the two commented lines deleted) | reads through `Achievements.Get(...)` |
| Excluded | `Objects/Achievement.lua`, `Data/SpecialCategories.lua` (also its clean-up of ids no longer in the data), `Data/SpecialCategoryAchievements.lua`, `Options/Layout.lua` | `SavedData`: `Exclude`, `Include`, `ClearExcluded`, `DropUnknownExcluded` |
| Tabs | `Api/API.lua`, `Api/TabDataApi.lua`, `Globals.lua`, `Gui/Gui.lua`, `Icon.lua`, `Options/General.lua`, `Options/Layout.lua`, `Options/Window/Help/ShowMe.lua`, `Options/Window/Source.lua` | `SavedData`: `AddTab`, `RemoveAddonTabs`, `EnsureTabTables` |
| Windows | `Gui/Gui.lua`, `Gui/AchievementCalendar/Frame/FrameMixin.lua`, `Gui/MovableFrames.lua`, `Gui/TextFrame/TextFrameMixin.lua`, `Options/Window/Window.lua` (takes `OptionsWindow` through `Table`, hands it to Krowi_Options) | `SavedData`: `SetPosition`, `SetFirstTimeSetUp` |
| Debug and map verifier | `Globals.lua` (`Where`), `TaintDiagnostics.lua`, `Options/General.lua`, `Gui/MapVerifier/MapVerifierMixin.lua` | `DebugTable`: `AddWhere`; the rest by module through `Table` (Open questions, 5) |
| Pop Out | `Features/PopOut/AchievementPopout.lua` | the feature's own functions, its tables through `SavedData.Table` |
| Event reminders | `Features/EventReminders/AlertSystem.lua`, `Features/EventReminders/Data/EventObserver.lua` | the same |
| Tests | `Tests/DataManager.lua` (restores through the owner writes), `Tests/SpecialCategories.lua`, `Tests/Options.lua`, `Tests/Events.lua`, `Tests/EventSources.lua`, `Tests/Pictures.lua`, `Tests/Tests.lua` | none: `Tests/` stays out of the lint; its writes into another module's key go through that module's writes, so the snapshot check holds them |

Plus: `SavedVariables/SavedData.lua`, `Achievements.lua`, `DebugTable.lua`; `Tests/SavedWrites.lua` (its list of keys still written directly emptied, area by area); `.claude/tools/Check-Repo.ignore` (every `saved-data` and `saved-data-writes` entry gone, except `BrowsingHistory.lua`'s two, Open questions, 4); `.claude/tools/headless/run-tests.lua` (scenarios whose fixtures wrote saved data directly); `.claude/tools/Check-Repo.ps1` and `.claude/tools/README.md` (the `saved-data` texts no longer say today's uses are in the ignore file); `docs/backlog.md` (#511's two lines: the grandfathered files done, the retired keys pointed at stage 3); `docs/codebase-analysis.md` (row 62 fixed). About 50 files.

What stays for stage 3: `BrowsingHistory.lua`'s two entries (Open questions, 4); every format; the dropped keys still written (`LastCompleted`, the reminder lists, the Pop Out logs).

### Stage 3: the new formats and the conversion

New (3): `Settings/Conversion.lua` (migration 4's work, beside `Check.lua` for migration 1: build apart, convert back, compare, report skipped entries), `.claude/tools/headless/convert-files.lua` (the round trip over every KAF saved file on this PC, counts only), `.claude/tools/Test-Conversion.ps1` (finds the files under `H:\World of Warcraft\*\WTF\Account\*\SavedVariables\Krowi_AchievementFilter.lua`, copies each to the scratchpad, runs the round trip, prints counts).

Edited (about 45):
- `SavedVariables/SavedData.lua`: the registry: `Id` per `CharacterList` entry, `NextCharacterId`, the id-to-GUID lookup built at `Load` (not saved), `Upsert` gives a new character the next id, `Delete` clears its id everywhere through `Achievements.DeleteCharacter(id)`; `FormatVersion = 1`, absent before the conversion.
- `SavedVariables/Achievements.lua`: `NotCompleted` rows by character id (Risks, rows), `Completed[id].EarnedBy` and `Watched[id]` keyed by id, `LastCompleted` gone (in memory, Summary), `DeleteCharacter(id)`, `FormatVersion = 2`.
- `SavedVariables/DebugTable.lua`: `ClearWhere`.
- `Settings/Files.xml` (`Conversion.lua` before `Migrations.lua`), `Settings/Migrations.lua` (step 4: the conversion, also deleting `LastCompleted`, the four reminder lists, `PopoutHideDebug`, `PopoutLifecycleLog`, `Characters` and `BrowsingHistory`; stamping `Version` on each owned table that exists; the failure record and its cue for the chat line).
- `Settings/Migrations.lua`'s `Load` also assigns `sv.SavedData` and `sv.Achievements` back to their globals, since migration 4 creates them at the current version on a first install (today it assigns only the settings variables).
- `Tests/Memory.lua` and the `memory` model in `run-tests.lua`: a `cache-walk` scenario, what one login walk allocates and keeps (none exists today; `Check-Repo.jobs` lists the walk as running once), Recorded on stage 2's `main` (a new `{}` per not-earned achievement), Target the in-place walk.
- `BrowsingHistory.lua` (its nil at every load goes into migration 4) and its two ignore entries.
- `Data/AchievementCache.lua` (the walk by id, in place), `Data/LoadDiagnostics.lua` (kind `SavedDataEntrySkipped`, not in `defectKinds`), `Data/SpecialCategories.lua` (Watch List by id), `Options/Layout.lua` (`CopyAccountWideToCharacter` by id).
- `Features/DataManager/Transfer.lua` (export: ids back to GUIDs, the record without `Id`; import: GUID to id, a known character keeps its id), `Features/DataManager/Characters.lua` (delete clears `Watched` too).
- `Features/EventReminders/AlertSystem.lua` (the four lists in file locals), `Features/PopOut/AchievementPopout.lua` (`PopoutHideDebug`, `PopoutLifecycleLog` no longer written; their declarations retired).
- `Gui/AchievementTooltip/MostProgress.lua` (slot `true` scores 0 as `{}` does today), `Gui/AchievementTooltip/BlizzardDefault.lua`, `Gui/AchievementCalendar/Frame/FrameMixin.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua` (the latest list in memory).
- `Globals.lua`: `/kafwhere clear` (debug mode only).
- `Krowi_AchievementFilter.lua`: the failure chat line at `PLAYER_LOGIN`, beside the settings move's.
- `Localization/<locale>.lua` for the 11 locales: the failure line.
- `Tests/DataManager.lua`, `Tests/Events.lua`, `Tests/SpecialCategories.lua`.
- `.claude/tools/headless/run-tests.lua`: the `conversion` suite; the `settings` suite's `Version=3` lines and `CurrentStore` to 4; `owners`, `characters`, `import` scenarios on the new format.
- `.claude/tools/headless/bench-playtime.lua`: the new format's input (the same saved file, converted by the branch's own migration).
- Docs: `CLAUDE.md`, `docs/architecture.md`, `.claude/tools/README.md`, `Tests/README.md`, `docs/codebase-analysis.md` (the LEAK and DUPLICATE rows closed), `.claude/rules/data.md` (the `GuideData` line: `/kafwhere clear` once a guide is written), `_Packaging/Changelog.md` (faster loading; an older KAF cannot read the converted file).

What stays for stage 4: Forever and Classic Era (Follow-ups); inventory suggestion S-045 and the S-numbers the brief lists as still open.

### Stage 4: release
No file of its own beyond the release commit `krowi:release` makes.

## Order of work

### Stage 1
1. **Before anything changes, on `main`'s code:**
   1. Play-time baseline: write `bench-playtime.lua` against entry points that exist on `main` and on every stage (tooltip sections' `Add`, `addon.OnAchievementEarned`, the cache walk, `addon.DataManager.Characters.Sorted`, `GatherCharacter` and `EncodeCharacter`, Watch List load and a watch toggle, the Summary's refresh), run it on `main` at `ac020ec6` (the code under this brief; this branch adds only the work folder) with a copy of Krowi's Retail file in the scratchpad: five rounds, median and spread per path, and each path's output (tooltip lines, list, export text) kept for Done when 15.
   2. Census, keys and counts only: every KAF saved file on this PC (all clients), the top-level keys of all eight variables, so the declarations miss nothing (`KrowiAF_DebugTable` and `KrowiAF_MapVerifier` have never had one).
   3. In-game before-run on Retail: `Deploy.ps1 -WhatIf`, deploy `main`, `Run-GameTests.ps1 datamanager, special, tooltip, options, earned, memory`; no FAIL, no unexplained difference.
2. **Scenarios first** (suite `owners` in `run-tests.lua`, headless only; Recorded on today's code):
   - `owners-boot-same`: a census-shaped file of all eight variables on a current store, booted and logout-saved; the tables the logout leaves. Recorded today; must not move (the differential proof that stage 1 changes no data).
   - `owners-declared`: per saved variable, the declared keys against the keys a scripted session writes under the write log (the login walk on modelled achievements, a watch and an exclude, a window move, a tab registration, a Data Manager delete, a `/kafwhere`). Recorded `no owners`; Target `SavedData: declared=written ... Achievements: ... DebugTable: ... MapVerifier: ...` (Done when 1).
   - `owners-format`: per owner, the format check: absent accepted as today's format, equal accepted, higher (a newer KAF's file) detached with the table untouched and a log line; a `KrowiAF_SavedData.Version` left by the old integrity manager while migration 1 waits is not read as a format version. Recorded `no owners`, Target the four outcomes (Done when 8, the check).
   - `write-log-foreign`: a write through an owner function is logged and passes; a planted `KrowiAF_SavedData.Tabs[1] = nil` and a planted write into a record handed out for reading each fail with the path named. Recorded `no log`, Target `owner=covered planted=Tabs[1],CharacterList[...].Points` (Done when 2, tests).
3. **The owners**: `Owner.lua`, then the five files, moving the two `Data/SavedData` files' functions per the landing table; `Files.xml`, `.toc`, `Migrations.lua`, `Krowi_AchievementFilter.lua`, `Diagnostics.lua`; the 11 callers and the declarations. `options-env.lua` and `run-tests.lua` load paths.
4. **The write log and snapshots**: `Tests/SavedWrites.lua`, `Tests/Tests.lua` (per suite: snapshot sliced over frames before, check after; keys still written directly are reported, not failed, from the `Pending` list in `SavedWrites.lua`), `options-env.lua`'s `ctx.CheckWrites()`, the same check in the headless run loop for every suite that booted the addon. An unlogged change adds one FAIL line (`saved-writes`) naming the paths; a clean check adds only an observation, never a PASS, so a run that skipped every scenario still passes nothing (`Run-GameTests.ps1` and the release gate judge green by "passed something").
5. **The rule**: `Check-Repo.ps1`, the ignore entries, `README.md`. Proven on planted lines in a scratchpad copy of the tree (one per finding kind), never committed.
6. **Docs**: `CLAUDE.md`, `docs/architecture.md`, `Tests/README.md`.
7. **Checks**: `Check-Repo.ps1` whole tree; headless `owners`, `settings`, `store`, `special`, `characters`, `import`, `features`, `isolation`, `loader`, `memory`, Retail and Classic; `bench-playtime.lua` on the branch against the step 1.1 baseline; `krowi:taint-reviewer` on `Tests/Tests.lua` and the moved files that touch frames (`Data/SpecialCategories.lua`); `/code-review`.
8. **In game**, Retail then Mists, same character: census of the saved file after a `/reload` on `main` and on the branch (the same top-level keys and counts in all eight); `Run-GameTests.ps1 datamanager, special, tooltip, options, earned, memory, features` (no `saved-writes` FAIL; the observations list only pending keys); `Run-GameTests.ps1 -Matrix` (the PR touches `Features/`) and the memory after login with every feature off and on; `Read-GameErrors.ps1`.

### Stage 2
1. In-game before-run on `main` (stage 1 merged): the same suites as stage 1, step 8.
2. Per area, in the table's order: a scenario where the area's behaviour is not yet covered (characters: `characters` suite's `ignore-wipes` and `list-after-delete` already are; tabs: an `owners` scenario that a plugin tab registers and is removed again with the same `Tabs`/`TabKeys`; windows: a position saved and read back), then the owner writes, then the files, then the area's ignore entries and its keys out of `Pending`. Headless suites of the area green on both clients after each commit.
3. Tests: `Tests/DataManager.lua` and `Tests/SpecialCategories.lua` restore through owner writes; the in-game write check strict for every key (`Pending` empty).
4. Checks: `Check-Repo.ps1` whole tree with no `saved-data` or `saved-data-writes` entry left but `BrowsingHistory.lua`'s; the headless suites of every area, Retail and Classic; `bench-playtime.lua` against the baseline (no path slower, outputs equal); `krowi:taint-reviewer` on the Event reminders, Pop Out, window and tooltip files; `/code-review`.
5. In game, Retail then Mists: `Run-GameTests.ps1 datamanager, special, tooltip, options, earned, memory, events, popups, timeline, features`, the matrix, memory off and on, `Read-GameErrors.ps1`.

### Stage 3
0. In-game before-run on `main` (stage 2 merged), Retail: `Run-GameTests.ps1 datamanager, tooltip, special, earned, events, popups, options, memory`; no FAIL, no unexplained difference.
1. **Facts first:** `Test-Conversion.ps1` in count mode on every KAF file on the PC: characters, rows, empty `{}` slots, `NotCompleted`/`Completed`/`Watched` GUIDs with no `CharacterList` entry (orphans), broken entries. Decides Open questions 7 before the code.
2. **Scenarios first** (Recorded on stage 2's `main`):
   - `conversion` suite (headless only): `convert-roundtrip-synthetic` (empty file, missing keys, a string where a table belongs, 120 characters, a file from before migration 1, a Classic file with account-wide records), `convert-roundtrip-broken` (generated broken data: never raises, every broken entry reported), `convert-fails-at-<step>` (a forced failure at build, at the compare and at the put-in-place: the converted keys unchanged byte for byte, the chat line once per load, the logged-in character's window and tooltip sections working, nothing written to the old keys at logout), `convert-retries` (the failure, then a load with the fault gone converts), `convert-first-install` (no saved variables: both made at the current version, no stand-ins, no line), `convert-migration1-waiting` (a file whose migration 1 waits: stand-ins, the settings line only), `registry-add`, `registry-delete` (no other id changes, no entry left in `NotCompleted`, `Completed`, `Watched`), `registry-import-known` (keeps its id), `registry-import-new` (next id), `export-unchanged` (an export made on `main`'s format imports and exports again equal, Open questions, 6), `format-versions` (per owner, Done when 8), `kafwhere-clear` (debug mode clears `Where` only; off, nothing). Recorded `old format` on stage 2's code; Target the brief's.
   - `owners-declared` Target: `LastCompleted`, the four reminder lists and the two Pop Out logs no longer written.
3. **The registry**, then **`Achievements.lua`'s formats**, then every reader and writer (walk, tooltips, Summary, calendar, Watch List, Data Manager), the clean-ups, `/kafwhere clear`.
4. **The conversion** (`Settings/Conversion.lua`, migration 4) and **the failure path** (stand-in tables, the line, BugSack, the retry), its text in the 11 locales (`krowi:localization` export after the merge, the standing permission).
5. **Round trips:** the `conversion` suite on both clients; `Test-Conversion.ps1` on every real file (counts only in any report).
6. **Measurements:** `bench-playtime.lua` against the stage 1 baseline and against stage 2's `main`; the loading-screen timer (Measurement).
7. **Docs** (Done when 14) and the changelog line.
8. **Checks:** `Check-Repo.ps1` whole tree; headless `conversion`, `owners`, `settings`, `store`, `special`, `characters`, `import`, `features`, `isolation`, `loader`, `memory`, `events`, `popups`, `earned`, Retail and Classic; `krowi:taint-reviewer` on the Event reminders, the walk and the chat line; `/code-review`.
9. **In game** (Done when 13), with the backup and restore of Risks: Retail then Mists, Krowi's account file converted by the build, and a one-character file (Open questions, 9): login with no new `Read-GameErrors.ps1` row; `Run-GameTests.ps1 datamanager, tooltip, options, memory, events, special, earned, popups, features`; the matrix and memory off and on; then the files restored and `main` redeployed before anything else runs.

### Stage 4
`krowi:release` on Krowi's go: the release gate's in-game runs on Retail and Mists, the dry-run zip for Krowi, the upload. Then the follow-ups.

## Risks

- **Load order.** `SavedVariables/` loads before `Api/`, `Data/` and `Features/`, so the owners cannot name `addon.Data` or `addon.Gui` at file load; runtime calls are fine. Features declare their keys while their files load (#511's rule kept): a declaration writes into the owner's table only, no frame, hook or event (`.claude/rules/features.md`). Guard: `owners-declared` with Event reminders and the Pop Out off.
- **Feature boundary.** The owners name no feature: a feature's keys and module come in through `DeclareKey`. `SavedData.lua` keeps the core's keys only. Guard: `feature-boundary` whole tree.
- **Taint.** No new hook on Blizzard frames. `ReloadWatchedAchievements` (frames) moves file, unchanged; the failure line is a `print` at `PLAYER_LOGIN`; the snapshot slicing in `Tests/Tests.lua` uses `C_Timer` only in debug mode. `krowi:taint-reviewer` per stage.
- **Classic.** Migration 1 keeps account-wide records on Classic, so Classic rows are fuller; the round trip includes a Classic file and the real Mists files. `IsMainline` branches in `IgnoreAchievement` move with it.
- **Plugins.** None touched; their tabs go through `Tabs`/`TabKeys`, whose shape stays (Decision 8). The tab scenario in stage 2 covers a plugin tab's add and removal.
- **The migration runner.** The walk stops at the first step that does not pass: a file whose migration 1 waits for an update never reaches migration 4, so its `KrowiAF_Achievements` stays unconverted. The owners decide by the format version stored in their own variable, not by `KrowiAF_Settings.Version`, so those files run on stand-ins and say so (Open questions, 3). A failing migration 4 keeps `KrowiAF_Settings.Version` at 3 and stops every later migration until it passes; `RunStep` already retries at the next load, but sets no `migrations.Failed`, so the conversion carries its own cue for the line.
- **All or nothing across two variables.** The conversion changes `KrowiAF_Achievements` and `KrowiAF_SavedData.CharacterList` (plus `NextCharacterId`). Both are built apart and put in place together, after the in-game round trip passed; on a failure neither global is touched, and the owners run on stand-in tables that are never assigned to the globals, so the logout writes the old keys back unchanged. The other `KrowiAF_SavedData` keys (tabs, positions) keep working and saving: "file unchanged" in Done when 7 means the converted keys.
- **Time and memory of the conversion.** Built apart, the old and new data sit in memory together once (21 + 6 MB on Krowi's file) and the round trip doubles the walk; about 250 ms offline estimate, at `ADDON_LOADED` inside the loading screen. Measured in game on Krowi's file (the largest known) in stage 3, step 9; above 1 s it goes back to the plan.
- **`NotCompleted` rows.** A row is padded with `false` up to the highest id written, so it stays an array (a hole would move it into the hash part and the file would write `[n] =` keys). Delete sets the slot `false`, never shifts. The walk writes in place: `true` where no progress, an existing progress table reused and overwritten slot by slot, no new `{}` per achievement per login as `SetNotEarnedBy` makes today. An achievement later earned sets `false`. Readers index by id, never `#`. Guard: the new `cache-walk` scenario in the `memory` suite (stage 3), the round trip.
- **Downgrade.** An older KAF does not error on the new file (an array row takes a GUID key), but mixes GUID keys into it; when the player updates again, the readers index by id and never see them. Not supported (Decision 5); the changelog says so.
- **The test write log costs players nothing.** No wrapper and no branch in a write function for players: `StartWriteLog` swaps the owner's write functions for logging ones only while a test runs (in-game runner, debug mode) or a headless boot asks. A caller that cached a write function in a local at load bypasses the log; the snapshot then shows an unlogged change and the suite fails, so the bypass fails loud, never silent.
- **Snapshot cost in game.** Copying Krowi's 6.5 MB file (114,000 tables before stage 3) in one script can run past the game's limit (`Tests/README.md` records "script ran too long" on a 7 MB file). The copy and the compare run sliced over frames, before and after the suite; measured in stage 1, step 8. If a suite's run doubles, a suite declares the variables it touches and only those are copied.
- **Krowi's real file in stage 3's in-game runs.** The stage 3 build converts the game's own file, and `main`, a peer's deploy or Krowi's next play on `main` cannot read it. Before the first start: a hashed backup of `Krowi_AchievementFilter.lua` and `.bak` per account and client in the scratchpad (the spike's restore order: after the last `-Quit`, results out first, files back, hashes compared, `main` redeployed). No other build is deployed between. Krowi's OK given (Open questions, 8).
- **Parallel sessions.** Other sessions change `Check-Repo.ps1` (`$alwaysOn`) and the ignore file: each rule stays in one block; rebase before each merge. `ListAgents` before every deploy.
- **Localization.** The failure line in all 11 locales in stage 3 (`feature-texts` does not see a core text; review checks it).

## Proof

| Done when | Stage | Evidence and expected output |
|---|---|---|
| 1 One owner per variable | 1 (core moves), 3 (keys retired) | The files; `run-tests.lua ... owners`: `owners-declared` met (declared = written per variable), Retail and Classic. |
| 2 The owner writes | 1 built, 2 closed | `Check-Repo.ps1` 0 errors; planted lines in a scratchpad copy (a direct name, a write into a handed-out record, an undeclared key through an owner) give three findings; `write-log-foreign` met; no `saved-writes` FAIL in any in-game or headless suite run with `Pending` empty (stage 2). |
| 3 No exceptions | 2 (3 for `BrowsingHistory.lua`) | `Check-Repo.ignore` holds no `saved-data` or `saved-data-writes` line; `Check-Repo.ps1` whole tree clean. |
| 4 Registry | 3 | `registry-add`, `registry-delete`, `registry-import-known`, `registry-import-new` met. |
| 5 Formats | 3 | The owners' declarations; `owners-declared` without the dropped keys; the round trip. |
| 6 Loses nothing | 3 | `conversion` suite met on both clients; `Test-Conversion.ps1`: every file on the PC converts and converts back equal, entry by entry, empty and absent kept apart, apart from the brief's drops (Decision 7) and orphans (Open questions, 7), with counts only in the report; `Tests/README.md` row. |
| 7 Failure is safe | 3 | `convert-fails-at-*`, `convert-retries` met; the locale lines. |
| 8 Format versions | 1 (check), 3 (Achievements 2) | `owners-format` and `format-versions` met. |
| 9 Nothing slower | 1 baseline, 2, 3 | `bench-playtime.lua` table here and in each PR: every path's median within the spread of `main`'s five rounds, or faster. |
| 10 Loading screen | 3 | `SavedVarsToAddonLoaded` before and after (Measurement), target about 50 ms warm from 107-116; Lua memory after login about 15 MB lower. |
| 11 Exchange unchanged | 3 | `export-unchanged` met (Open questions, 6). |
| 12 `/kafwhere clear` | 3 | `kafwhere-clear` met; the `.claude/rules/data.md` line. |
| 13 In game | 3 | Retail and Mists, Krowi's converted file and a one-character file: no new `Read-GameErrors.ps1` row; `datamanager`, `tooltip`, `options`, `memory`, `events` (and the rest listed) green. |
| 14 Docs | 1, 2, 3 | The files listed per stage. |
| 15 Same for the player | 1, 2, 3 | `bench-playtime.lua`'s outputs equal to `main`'s for every path but the two Decision 7 changes; `owners-boot-same` in stages 1 and 2. |
| 16 Checks | each | `Check-Repo.ps1` clean; the suites per stage; `krowi:taint-reviewer`; `/code-review` fixed or listed in the PR. |

## Measurement

- **Play-time baseline** (Done when 9, 15): `bench-playtime.lua <checkout> <savedFile>` run from this branch's copy against a checkout of `main` at `ac020ec6` (before any owner change) and against each stage. Input: a copy of Krowi's Retail `Krowi_AchievementFilter.lua` in the scratchpad, never committed; on stage 3 the script runs the branch's migration on it first. Paths: earned-by tooltip, Most Progress, other faction, `OnAchievementEarned`, the cache walk (criteria progress is written there), Data Manager list and export, Watch List load and toggle, Summary refresh. Five rounds; a path counts as slower only beyond `main`'s spread.
- **Loading-screen timer** (Done when 10): the spike's `Bench/Start.lua`, `Bench/Marks/M01-M27.lua`, `Bench/DataStart.lua`, `Bench/DataEnd.lua`, `Bench/End.lua`, the `.toc` lines and the counters in `Data/TaskRunner.lua`, from local branch `spike/2026-12-07-data-load-bench` (worktree `.claude/worktrees/spike-2026-12-07-data-load-bench`), applied to a throwaway branch on top of `main` and on top of stage 3, never committed to either. Retail, Krowi on Frostmane, every addon off but KAF, BugGrabber, BugSack and KrowiGameInput (the spike's `AddOns.txt` backup and restore, scratchpad `bench\`): one login and three reloads each; `SavedVarsToAddonLoaded` median and range, `mem:` marks for the memory. Baseline already measured: 107-116 ms warm, 134-145 ms cold (spike plan, runs A and B).

## Open questions (proposed answers; settled before the stage that needs them)

Session review, 2026-12-07: answers 1-7 and 9-12 accepted as proposed (mechanics, decided by the session). 8 answered by Krowi, 2026-12-07: "You can do with my save files whatever you need as long as they don't get lost" (the game's own files may be used in any stage's runs, always under the hashed backup and restore).

1. **Namespace.** `addon.SavedVariables.SavedData`, `.Achievements`, `.DebugTable`, `.MapVerifier`, `.Legacy`, used through file locals (`local savedData = addon.SavedVariables.SavedData`). `addon.SavedData` (#511) moves with it; its uses (the load, the debug log, 15 declarations in 8 files) change in stage 1 anyway.
2. **A shared `Owner.lua`.** Five owners need the same declare, load, check and log code; one constructor is "one place for a decision several callers share" (`CLAUDE.md`, Call the game directly). Proposed: keep it, the brief's five files hold the declarations and writes.
3. **`Version` in `KrowiAF_SavedData`** is the runner key of the old integrity manager until migration 1's clear removes it. Proposed: the owner reads `KrowiAF_SavedData.Version` as a format version only once `KrowiAF_Settings.Version >= 1`; nothing stamps any `Version` in stages 1-2 (absent is today's format, so stage 1 writes no data); migration 4 stamps `SavedData = 1`, `Achievements = 2`, and `1` on `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` only where the table exists; a nil `KrowiAF_SavedData` or `KrowiAF_Achievements` (a first install) is created at the current version (`convert-first-install`). After it, an absent version on `KrowiAF_SavedData` or `KrowiAF_Achievements` means "not converted": stand-ins and the line. A file whose migration 1 waits gets the stand-ins too, without the conversion line (the settings line already tells that player).
4. **`BrowsingHistory.lua`'s two entries** cannot go in stage 2: the key is retired and `Set` errors on it. Proposed: migration 4 deletes `BrowsingHistory` and `Characters` (as #511's owner comment promises), and stage 3 removes the line and its two entries.
5. **Debug and tool keys** (`TaintDiagnostics`, `Tests`, `Pictures*`, the whole `KrowiAF_MapVerifier`): proposed as the features' pattern, each declared with its module and taken through `Table`, since only that tool writes them; `Where` gets the owner writes `AddWhere` and `ClearWhere` (it has the clear).
6. **"Byte for byte" export (Done when 11).** `GatherCharacter` fills its lists in `next` order and exports the whole `CharacterList` record, which gains `Id`. Proposed: stage 3 step 1 checks headlessly on `main` whether export, import, export is byte-stable today; if it is, the export strips `Id` and keeps the order; if not, the comparison is on the decoded data with the lists sorted by id, and the PR says so.
7. **Orphans:** GUIDs in `NotCompleted`, `Completed` or `Watched` with no `CharacterList` entry, which no reader shows today. Proposed: dropped and counted like the stale `Watched` entries (Decision 7), listed in the round trip's expected drops. If the count in stage 3, step 1 is not zero on Krowi's files, ask Krowi before building.
8. **The game's own file in stage 3** (answered: yes, never lost). The signature covers converting copies in the scratchpad, never the game's own file, yet Done when 10 and 13 need the converted file in game. Proposed: the spike's backup, run, restore protocol on Retail and Mists, asked once before the first stage 3 start.
9. **The one-character account** (Done when 13). Proposed: a one-character file put in place of a WoW1 file (Krowi's own) while the client is closed, under the same backup and restore; or another account of Krowi's if he names one. Never a Doomhammer character.
10. **Watch List while the conversion fails.** Proposed: the session's stand-in is seeded read-only from the old `Watched` (its `AccountWide` entries and the logged-in GUID's), so the player sees the list; changes that session are not saved.
11. **Snapshot granularity in game.** The brief says "each step"; the in-game suites return all lines at once. Proposed: per suite in game, per boot or scenario headlessly; a suite that needs it finer wraps a step in `tests.SavedStep(name, fn)`.
12. **Writes the log cannot see.** `StartWriteLog` wraps the owners' functions, but a feature (Pop Out, Event reminders), a tool (taint diagnostics, map verifier, the test runner's own `KrowiAF_DebugTable.Tests`) and Krowi_Options (`OptionsWindow`) write tables they took through `Table`. Proposed: in test mode `Table(key)` logs "handed to <module>", and a change under such a key counts as that module's; a write into it from any other module is the lint's to catch (`saved-data-writes`). The runner's own `Tests` key is left out of the snapshot.

## Log

- 2026-12-07, stage 1, step 1.2 (census, keys and counts only, 14 KAF files on this PC: Retail 5, PTR 3, XPTR 2, Mists
  1, Mists PTR 2, beta 1): every `KrowiAF_SavedData` key is declared, a runner key or retired. `KrowiAF_DebugTable`
  holds six keys no code writes any more (`Children`, `CustomObjectivesSpike`, `KeepShownOnClick`, `Text`, `WalkMem`,
  `jsonString`): retired in its owner, reported, never deleted. `KrowiAF_SavedData.Version` is a string (an addon
  version) in 11 files, so the format check reads only a number.
- Stage 1, step 1.1: `bench-playtime.lua` built (subagent) and run three times on a frozen copy of `main` at `ac020ec6`
  (scratchpad `bench\main-ac020ec6\`, input a copy of Krowi's Retail file): medians move 2-8 % between runs of `main`
  itself, so a stage is judged against the pooled band of those runs, frozen `main` and the stage run back to back, not
  against one run's spread. Outputs of the three runs byte-identical.
- Stage 1, step 2, changes to the scenarios as planned: `owners-declared` reports each owner's declared keys rather than
  declared against written (the write check around every suite, in game and headless, holds "written is declared");
  `owners-boot-empty` and `owners-boot-no-watched` added (the defaults a load makes; DebugTable and MapVerifier never
  made for a player). `options-env.lua` now models the data layer's load of the defaults at `ADDON_LOADED`.
- Stage 1, steps 3-6 done: owners in `SavedVariables/`, `Data/SavedData/` and `Settings/SavedData.lua` gone, the
  `IgnoreAchievement` list moved into `Data/AchievementCache.lua` (the isolation suite's two cache scenarios now fail an
  id at the game's read, the old seam being that function); the write check around every in-game suite
  (`Tests/Tests.lua`, sliced over frames) and every headless whole-addon boot (`options-env.lua`, checked by the run
  loop); `saved-data` over the four owned variables, `saved-data-writes`, proven on planted lines (a direct key, a write
  into a `Get` record, a `tinsert` into a `Get`, an undeclared key, a call to `Data()`). Headless: every suite green
  on both clients; the owners suite's three boot scenarios unchanged from `main`, so no data change.
- Stage 1, play-time on the branch against the pooled `main` band: every median at or under `main`'s, outputs
  byte-identical; the Watch List load faster (109 to 74 ms: the setting and the GUID read once per load, not per entry).
  A headless boot starts the write log, which wraps the owner writes, so the benchmark stops it right after its boot.
- Stage 1, step 7: whole-tree lint clean; `krowi:taint-reviewer` found nothing for players, one test-only gap (combat
  can start during the sliced copy), fixed; `/code-review` (high) gave 7 findings, 5 fixed (overlapping write checks,
  combat after the copy, an async suite's error leaving the log on, the lint keeping a redeclared local, a luals
  warning), 2 left: the walk's direct `Ignore` read (stage 2, characters), the snapshot's memory in game (measured
  below).
- 2026-12-07 15:58: the first before-run on `main` was logged out by the wowgate session's proof run on VM 127 (same
  Battle.net account). Krowi gave this session the priority; every other session was asked to start no client until
  this one is done. Krowi's files restored from the backup (hashes equal) before the runs started again.
- Stage 1, step 8, Retail (Krowi on Frostmane, files backed up and restored, `main` redeployed after): `main`
  `datamanager, special, tooltip, options, earned, memory` all pass; the branch the same plus `features`, all pass, no
  `saved-writes` FAIL, pending keys none in every suite, no Lua error; the census after a `/reload` identical to
  `main`'s (keys and counts of all eight). Matrix: 1838 passed, 2 failed, both `timeline/live-untracked-click` (the
  kit's click changed nothing; `main`'s run of 2026-12-06 failed it the same way), no `saved-writes` FAIL. Memory: the
  snapshot held around a suite shows as about 35 MB more live (105.7 against 70.6 MB); the idle minute is unchanged
  (222 against 215 KB a minute) and the suite passes.
- Stage 1, step 8, Mists: `main` and the branch the same suites, all pass, no `saved-writes` FAIL, pending none, no Lua
  error, census identical. Matrix: 1518 passed, 4 failed, all `live-lua-errors` (tracking and timeline, two steps) on
  one error `main` already has on Mists: `Features/EventReminders/Timeline/Timeline.lua:1846` unregisters
  `VIGNETTES_UPDATED`, an event Mists does not have (from the surge-end-delay work, commits 54b6cc48 and fd77c6fa; this
  branch does not touch that file); no `saved-writes` FAIL. Krowi's files restored on both clients (hashes equal),
  `main` deployed to both, the other sessions told the account is free.

- 2026-12-07: stage 1 merged ([#514](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/514)). The Mists timeline
  error went to a session of its own (Krowi: "move mists timeline error in a separate session"). Stage 2 started on
  `feature/2026-12-07-saved-data-owners-2`; Krowi: "start stage 2, do not take control of the pc": no game client,
  deploy or input from this session during stage 2, so its in-game steps (Order of work, stage 2, steps 1 and 5) wait
  for Krowi's word; everything headless runs.
- Stage 2, areas in commits: characters and achievements (one commit, they share the Data Manager and the tooltips),
  excluded, tabs and windows (one commit, both go through `Gui/Gui.lua`), the features (Pop Out, Event reminders), then
  debug tools, the Map Verifier and the tests. Departures from the plan's table, all owner-side:
  - writes added: `ResetPoints`, `SetCharacterShown`, `SetCharacterIgnored`, `PutImportedCharacter`, `Exclude`,
    `Include`, `DropUnknownExcluded`, `ClearExcluded`, `RemoveAddonTabs`, `SetPosition`, `AddWhere`; `DropUnknownWatched`
    renamed `DropWatched`; for the suites' put-backs `RestoreWatched`, `RestoreExcluded`, `RestoreCharacter`,
    `RestoreRecord`;
  - the tab registry (`Api/TabDataApi.lua`), the window shell (`Gui/Gui.lua`), the options window and the features
    take their own keys through `Table` and `Set` rather than through new owner writes (they are the keys' modules);
  - the Map Verifier owns every key of its variable and writes them in place, so its owner has `Whole()`, the
    module's handle on the whole table (the lint treats it as `Table`); `Where`'s module is now its owner, as only
    `AddWhere` writes it;
  - the write log names the shallowest table a write may make (`Exclude` the whole key, `SetNotEarnedBy` the row):
    the strict check caught both; `Table` and `Set` make each key's path once and a log keeps each path once, so the
    Event reminders' refresh allocates nothing more under a test;
  - headless rigs: `client-env.lua` loads `SavedVariables/` (its addon table answers a missing field with a stub, so the
    Event reminders' records went into a stub); the memory, earned, isolation and runner rigs load or stub the owners;
    the boot scenarios count the Pop Out log on a copy, not in the saved table (the check caught that write).
  - Result: `Check-Repo.ignore` keeps only `BrowsingHistory.lua`'s two `saved-data` entries (stage 3); `Pending` is
    empty; every headless suite green on both clients with no `saved-writes` FAIL; whole-tree lint clean;
    `krowi:taint-reviewer` found nothing.
- Stage 2, play-time: the PC was under load (the wowgate run on its VM), so `main` and the branch ran alternated, two
  pairs at a time. Outputs byte-identical every time. The Most Progress tooltip read the progress table once per
  character and the other-faction tooltip twice per tooltip: both now read it once, and `Get`, `Table` and `Set` check
  the key inline (one call fewer per read). The Watch List load stays faster (about 70 against 105 ms). Two traps
  found in the benchmark itself, both fixed in `bench-playtime.lua`: the branch always ran second (a reverse pair
  showed the watch toggle's 12 % was run order), and a headless boot now leaves the write check's copy of the whole
  saved file as garbage, which the first paths timed (the tooltips) paid for while frozen `main`'s boot has no such
  copy; the script now collects after the boot. Final pairs in both orders (branch-main, main-branch): every path's
  median inside the other's range or faster, the load of the PC moving `main` itself by up to 20 % between runs.
- Stage 2, `/code-review` (high): 3 findings; fixed: a key another file owns now counts as that file's write in the
  check (a module that took its table through `Table` before a suite began, such as the watcher's store, would have
  failed the strict check in game), `ExcludedAchievements`' module is its owner; stated in the PR: the in-game runs.
  Rebased on `main` (the Mists timeline fix); the force-push was refused, so the PR is
  [#518](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/518) from `feature/2026-12-07-saved-data-owners-2b`.
- 2026-12-07 18:25, Krowi: "run the tests now, you have prio, wowgate has to wait". Files of both clients backed up.
  Retail (Krowi on Frostmane): `main` (fe0e9fee) `datamanager, special, tooltip, options, earned, memory, events, popups,
  timeline, features` all pass (its observation: `EventObservations` written directly, as on stage 1); the branch the
  same, all pass but `timeline/live-untracked-click`, the step #517 fixed on `main` after the branch was cut; no
  `saved-writes` FAIL, nothing pending, no Lua error, census identical to `main`'s. Matrix: 1840 passed, 2 failed, both
  that step. Retail files restored (hashes equal), `main` redeployed.
- 19:12: Krowi stopped the Mists run ("stopping your run, i need the pc") while its `main` pass was entering the world:
  no suite ran on Mists. Mists files restored (hashes equal), `main` on both clients. Owed: stage 2 on Mists (the same
  suites on `main` and the branch, and the matrix).
- Stage 2 merged as [#518](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/518) (7d03f095). Stage 3 on
  `feature/2026-12-07-saved-data-owners-3`.
- 2026-12-07 22:45, Krowi: "pc is free so you can finish off stage 2". Stage 2's owed Mists runs, after the merge
  (Krowi on Frostmane, files backed up and restored, hashes equal): the code before stage 2 (fe0e9fee) and `main`
  (7d03f095) each ran `datamanager, special, tooltip, options, earned, memory, events, popups, timeline, features`, every
  suite passing on both; no `saved-writes` FAIL, nothing pending; census identical; the matrix on `main` 1524 passed, 0
  failed; no new Lua error (the one row is the VIGNETTES_UPDATED error of 17:56, before #515). `main` stays deployed.
- Stage 3, step 1 (facts; `Test-Conversion.ps1`, counts only, 14 KAF files: Retail 5 of two accounts, PTR 3, XPTR 2,
  beta 1, Mists 1 from its backup copy since its client ran, Mists PTR 2): 136 characters; `NotCompleted` 41,236 rows,
  445,927 slots, 335,102 of them empty `{}`, 50 empty rows; `Completed` 60,729 records, 39,604 earned-by entries.
  **No orphans** (no GUID in `NotCompleted`, `Completed` or `Watched` without a `CharacterList` entry) and **no broken
  entry** of any kind in any file, so Open questions 7 needs no answer from Krowi: the conversion still drops and counts
  orphans and broken entries, and the synthetic and broken files test it. Facts the formats must keep: a criterion's
  value is a number (the quantity, when it needs more than one) or a boolean (whether it is done); some records hold an
  empty `EarnedBy` `{}`; 12 of the 14 files are older than migration 1 (no `KrowiAF_Settings`), so migration 4 reaches
  them only after migration 1 passes.
- Stage 3, step 1, Open questions 6 (main's code on a copy of Krowi's Retail file, each of the 34 characters exported,
  imported into a file without it, exported again): byte-equal 0 of 34, because `GatherCharacter` fills its lists in
  `next` order and LibSerialize writes a map's keys in `next` order too (its `stable` option is off), neither of which
  the importing file's tables keep; decoded and compared field by field, with the two lists sorted by id, 34 of 34
  equal. So, as proposed: the export keeps its code (no sort, no stable mode), the record goes out without `Id`, and
  `export-unchanged` compares a `main` export with the branch's export of the imported character on the decoded data,
  deep, the lists sorted by id; the PR says the text itself is not byte-stable, on `main` either.
- Stage 3, step 2: the `conversion` suite (17 scenarios) recorded on stage 2's code, the new format as target, committed
  before the build; `owners-declared`'s target. Then the build; every target met, Recorded set to it.
- Stage 3, departures from the file list:
  - The conversion puts its values into the file's own tables key by key (`Conversion.Place`, an undo log for the all or
    nothing), not new tables: a new table iterates in another order, and the first benchmark pair showed what that
    changes for the player: which names the earned-by tooltip shows up to its limit (334 output lines differed) and
    the Summary's ties at its 50th place. With the values put in place every path's output is byte-identical to
    `main`'s, the export text included.
  - A table that waits for its conversion: `KrowiAF_Achievements` stands in whole, `KrowiAF_SavedData` only for
    `CharacterList` and `NextCharacterId` (`Owner.lua`, `Converts`), so tabs, window places and the features' records
    keep working and saving while it fails.
  - The walk's memory: `walk-again-in-place` in the `walk` suite (a second walk makes no slot table anew; on stage 2's
    code all four were made anew), not a `cache-walk` scenario in `Tests/Memory.lua`; the walk runs once per login,
    and the slot identity says more than a byte count.
  - `docs/codebase-analysis.md` has no LEAK or DUPLICATE rows (those are the inventory's, on its analysis branch): row
    62 is closed instead.
  - The failure line's error goes to `CallErrorHandler` (the `krowi:taint-reviewer`'s suggestion: BugSack then shows
    the right frame), as the walk reports its own.
- Stage 3, step 5: `Test-Conversion.ps1 -RoundTrip` on all 14 KAF files on the PC: 0 differences, 0 skipped, 0
  orphans; Krowi's 34-character Retail file in 375 ms offline. The synthetic and 200 generated broken files: never
  raised, every planted entry reported.
- Stage 3, step 6, play-time (`bench-playtime.lua`, four pairs, order alternated, Krowi's Retail file): outputs
  byte-identical on every path in all eight runs. Medians inside `main`'s range or faster but the cache walk (151-160
  against 144-151 ms) and the Watch List load (72-79 against 67-73 ms): `IdOf` went through the owner's `Get` and the
  list on every call; it is now one lookup in a GUID-to-id table the registry keeps (measured again below).
- Stage 3, `krowi:taint-reviewer`: nothing found.
- Stage 3, Done when 10, the loading-screen timer (the spike's Start, DataStart, DataEnd and End files on throwaway
  worktrees of `main` and the branch, never committed; Retail, Krowi on Frostmane, only KAF, BugGrabber, BugSack and
  KrowiGameInput on; files backed up and restored, hashes equal), 2026-12-07 23:37-23:40. A first try at 23:22 stopped
  at the world entry: the character was in Talebound, where the kit's marker does not show; Krowi closed the client and
  logged into the normal world. `SavedVarsToAddonLoaded`, `main`: 108 login, 102-119 reloads; branch: 113 login (the
  old file), 67-76 reloads (the converted one), about 35 % less, short of the brief's about 50 ms. The conversion
  itself, once, in the first login's `ADDON_LOADED` handlers: 587 ms (the brief guessed about 250). Addon memory after
  the load: 79.4 MB on `main`, 60.7 MB on the branch (about 19 MB less). No error of KAF's in either.
- Stage 3, `/code-review` (high): 3 findings, all fixed. A character new to the file had no id until the login walk,
  so a watch in the first seconds raised (the record and id now from `PLAYER_LOGIN`); migration 4 on an already
  converted file (the settings store gone, every migration run again) would have failed at every load, and migration
  1 clears `KrowiAF_SavedData.Version` in that case (it now returns at once on `KrowiAF_Achievements` at format 2 and
  stamps the other back; `convert-twice`); the changelog line split.
- Stage 3, Done when 13, in game, 2026-12-07 23:43 to 2026-12-08 00:40 (Krowi: "pc is free"; Krowi on Frostmane, files
  backed up and restored per client, hashes equal, `main` deployed again after): on Retail and Mists, `main` and then the
  branch (whose first login converted Krowi's file) ran `datamanager, special, tooltip, options, earned, memory,
  events, popups, timeline, features`: every suite the same on both, 0 failed, no `saved-writes` FAIL, nothing pending,
  no Lua error of KAF's (Mists lists only the VIGNETTES_UPDATED row of 17:56, before #515). The census differs only as
  intended: the four versions and `NextCharacterId` added; `LastCompleted`, the four reminder lists and the two Pop Out
  logs gone. The matrix on the converted file: Retail 1842 passed, 0 failed; Mists 1524 passed, 0 failed. A
  one-character file (the WoW4 account's, from before migration 1) in place of Krowi's on Retail: one login ran
  migrations 1 to 4, then 2 characters, version 4, no error of KAF's.
- Stage 3, play-time again after the id lookup (four pairs): outputs byte-identical; the cache walk now inside `main`'s
  range; the Watch List load (66-76 against 62-72 ms) and the Data Manager's gather (108-113 against 105-108 ms, a copy
  of the record without its `Id` per export) a few percent above `main`'s medians, their ranges overlapping, inside the
  PC's run-to-run noise (up to 20 % between runs of `main` itself).
- Stage 3, `Check-Repo.ps1` whole tree: 0 errors.

## Follow-ups

Check after: 2026-12-21 | stage 4 | ask Krowi whether 108.0 is ready to release (`krowi:release`, main checkout). Held on 2026-12-11, Krowi: "not yet, we want to add a lot more to it and it should probably also be 108 as there are some huge changes in it"; the changelog's entry is now 108.0. The new string and its 10 translations are on CurseForge since 2026-12-08
Check after: 2026-12-21 | Done when 13 | the release (stage 4) gate's in-game runs on WoW Forever, once KAF loads there (no 16001 in the `.toc` yet), or noted as not yet: a converted file logs in with no new `Read-GameErrors.ps1` row
Check after: 2026-12-21 | Done when 13 | Classic Era at the release gate, or noted as not reachable: KAF's file on Era converts and loads with no new row
Check after: 2026-12-28 | Done when 7 | a week after the release: `Read-GameErrors.ps1` on Retail and Mists, GitHub issues and the CurseForge comments page (from `README.md`) for the conversion's failure line or a conversion error report; none, or each one a work item