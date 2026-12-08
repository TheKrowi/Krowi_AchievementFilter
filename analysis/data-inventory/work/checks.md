# Merge checks

Slices present: ROOT, SET, SV, DATA, WIN, GUI, ER, FEAT, TEST, LIBO, LIBS, BULK

## Counts per category

- STATIC : 220
- SETTING : 270
- PERSISTED : 32
- RUNTIME : 306
- UI : 161
- EXTERNAL : 129

## Entries without a valid category

none

## Entries removed since 71729da4 (ids kept, in no category file)

- `DATA-042` KrowiAF_Achievements (DATA): at 19ea0037; `KrowiAF_Achievements` now has one owner, `SavedVariables/Achievements.lua:15-36` (format 2, defaults for `Completed`, `NotCompleted`, `Watched` at `:24-28`, `LastCompleted` retired at `:34`), inventoried by the SV slice
- `DATA-043` KrowiAF_Achievements.Completed (DATA): at 19ea0037; `KrowiAF_Achievements.Completed` is owned by `SavedVariables/Achievements.lua` (format at `:7`, `SetEarnedBy` `:56-82`, readers `:131-175`, per-character clears `:177-221`), keyed by the registry's character id, inventoried by the SV slice
- `DATA-044` KrowiAF_Achievements.NotCompleted (DATA): at 19ea0037; `KrowiAF_Achievements.NotCompleted` is owned by `SavedVariables/Achievements.lua` (format at `:8-11`, one row per achievement with a slot per character id; `SetNotEarnedBy` `:87-112`, `SetCriteriaProgress` `:114-128`), written by the walk at `Data/AchievementCache.lua:55-62`, inventoried by the SV slice
- `DATA-045` KrowiAF_Achievements.LastCompleted (DATA): at 19ea0037; the list is no longer saved: the saved key is retired (`SavedVariables/Achievements.lua:34`) and the Summary's list lives in memory per GUID (`SavedVariables/Achievements.lua:223-272`), inventoried by the SV slice
- `DATA-046` KrowiAF_Achievements.Watched (DATA): at 19ea0037; `KrowiAF_Achievements.Watched` is owned by `SavedVariables/Achievements.lua` (format at `:12`, keyed by character id; writes `:279-345`), inventoried by the SV slice; its loading moved into this slice's `Data/SpecialCategories.lua:43-101` (DATA-052, DATA-M08, DATA-M10, DATA-M11)
- `DATA-047` newAchievementsEarned (DATA): at 19ea0037; the session's earned list is `newAchievementsEarned` in `SavedVariables/Achievements.lua:235` (written by `RegisterNewAchievementEarned`, `:275-277`, from `Data/AchievementCache.lua:293`), inventoried by the SV slice
- `DATA-048` KrowiAF_SavedData.CharacterList (DATA): at 19ea0037; `KrowiAF_SavedData.CharacterList` is the character registry owned by `SavedVariables/SavedData.lua` (key `:25`, default `:21`, ids `:53-87`, `Upsert` `:91-107`, `AddPoints` `:123-126`, `Delete` `:130-143`, `ResetPoints` `:146-148`), inventoried by the SV slice; this slice's walk calls `Upsert`, `ResetPoints` and `AddPoints` (`Data/AchievementCache.lua:241-242`, `:85`) and reads `Ignore` (`:91`)
- `FEAT-024` KrowiAF_SavedData.PopoutLifecycleLog (FEAT): at 19ea0037; the log and its writers are gone from `Features/PopOut/AchievementPopout.lua` (nothing took their place). The key is a retired key of the saved data's owner (`SavedVariables/SavedData.lua:39-48`), deleted from old files by migration 4 (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).
- `FEAT-025` logoutLogFrame (PLAYER_LOGOUT listener) (FEAT): at 19ea0037; the feature's Start no longer starts a log or any listener (`Features/PopOut/PopOut.lua:11-15`), and nothing took its place.
- `FEAT-028` KrowiAF_SavedData.PopoutHideDebug (FEAT): at 19ea0037; `OnPopoutHide` no longer records a stack (`Features/PopOut/AchievementPopout.lua:182-191`), and nothing took its place. The key is a retired key of the saved data's owner (`SavedVariables/SavedData.lua:39-48`), deleted from old files by migration 4 (`Settings/Conversion.lua:336-338,383-387`, `Settings/Migrations.lua:331-355,364`).

## Coverage: listed files not in any Files read

none

## Coverage: files read by more than one slice

- `Api/API.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Api/BuildVersionDataApi.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Api/EventDataApi.lua`: ROOT (full); ER (full (outside the slice: event enums and `KrowiAF.EventSchedules`))
- `Api/TabDataApi.lua`: ROOT (full); SV (skimmed: the diff and lines 1-40, 85-110, 160-180); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `BrowsingHistory.lua`: ROOT (full); SV (skimmed: the diff)
- `Data/AchievementCache.lua`: SV (skimmed: lines 1-100, 236-294 and the diff (saved-data calls only)); DATA (full)
- `Data/Data.lua`: ROOT (skimmed: outside the slice; read lines 275-290 for the chain links); DATA (full)
- `Data/EventData.lua`: DATA (full); ER (skimmed: outside the slice; lines 120-152 and a grep for the calendar occurrence shape)
- `Data/LoadDiagnostics.lua`: SV (skimmed: the diff); DATA (full)
- `Data/SavedData/AchievementData.lua`: SV (at 71729da4 skimmed: lines 1-60 (deleted since)); WIN (skimmed at `71729da4` (deleted at `19ea0037`; its code is in `SavedVariables/Achievements.lua`))
- `Data/SpecialCategories.lua`: ROOT (skimmed: outside the slice; read lines 25-45, 154-240 for the exclusions' load); SV (skimmed: lines 1-101, 170-230 and the diff); DATA (full)
- `Data/SpecialCategoryAchievements.lua`: SV (skimmed: the diff); DATA (full)
- `DataAddons/Retail/10_Dragonflight/EventSchedules.lua`: ER (full (outside the slice: the schedule family schema)); BULK (skimmed: by script (87 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read))
- `DataAddons/Shared/TabData.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); BULK (full)
- `Diagnostics.lua`: ROOT (full); SV (skimmed: lines 30-60 and the diff)
- `Features/DataManager/Characters.lua`: SV (skimmed: lines 10-18, 85-121 and the diff); FEAT (full)
- `Features/DataManager/Options.lua`: SV (skimmed: the diff); FEAT (full)
- `Features/DataManager/Transfer.lua`: SV (skimmed: lines 1-60, 108-145 and the diff); FEAT (full)
- `Features/EventReminders/AlertSystem.lua`: SV (skimmed: the diff (the `*Shown` lists moved to memory)); ER (full)
- `Features/EventReminders/Data/EventObserver.lua`: SV (skimmed: the diff and a grep of every saved-data use); ER (full)
- `Features/PopOut/AchievementPopout.lua`: SV (skimmed: lines 1-30, 180-285 and the diff); FEAT (full)
- `Filters.lua`: ROOT (full); SV (skimmed: lines 1-170 (first pass; the validation logic is another slice's)); WIN (full: filter defaults and rules (outside the slice))
- `Globals.lua`: ROOT (full); SV (skimmed: lines 186-248 and the diff)
- `Gui/AchievementCalendar/Frame/FrameMixin.lua`: SV (skimmed: the diff); GUI (full)
- `Gui/AchievementTooltip/BlizzardDefault.lua`: SV (skimmed: the diff and lines 65-74); GUI (full)
- `Gui/AchievementTooltip/MostProgress.lua`: SV (skimmed: the diff); GUI (full)
- `Gui/AchievementTooltip/OtherFaction.lua`: SV (skimmed: the diff); GUI (full)
- `Gui/FilesClassic.xml`: SV (skimmed: grep for the GUI parts holding saved data (first pass)); DATA (full)
- `Gui/FilesModern.xml`: SV (skimmed: grep for the GUI parts holding saved data (first pass)); DATA (full)
- `Gui/Gui.lua`: ROOT (skimmed: outside the slice; read lines 1-112 and 320-419 (again 330-410 at 19ea0037) for the tab list cleanup and button registration); SV (skimmed: the diff and the first pass's lines 1-40, 320-474); DATA (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Gui/MapVerifier/MapVerifierMixin.lua`: SV (skimmed: lines 76-92, 1255-1282, a grep of functions and `d.` uses, and the diff); GUI (full)
- `Gui/MovableFrames.lua`: SV (full (first pass) and the diff); DATA (full)
- `Gui/TextFrame/TextFrameMixin.lua`: SV (skimmed: the diff); DATA (full)
- `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`: SV (skimmed: the diff); WIN (full)
- `Gui/WindowFrames/AchievementFrameHeader.lua`: SV (skimmed: the diff); WIN (full)
- `Gui/WindowFrames/FilterButton/FilterButton.lua`: ROOT (full); SV (skimmed: lines 10-25 (first pass; `ResetFilters` caller)); WIN (full)
- `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua`: ROOT (full); WIN (full)
- `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua`: ROOT (full); WIN (full)
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`: SV (skimmed: the diff); WIN (full)
- `Krowi_AchievementFilter.lua`: ROOT (full); SV (skimmed: lines 1-130 of 133); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Krowi_AchievementFilter.toc`: ROOT (full); SV (skimmed: the diff and a grep of the cited lines); ER (full (outside the slice: load order and clients))
- `Libs/Krowi_Menu/Krowi_MenuBuilder.lua`: ROOT (skimmed: outside the slice; read lines 19-45 and 187-200 for how a radio is checked); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); LIBS (full)
- `Libs/Krowi_Options/Krowi_Options.lua`: SV (skimmed: lines 60-99, 215-294 (first pass; the saved-table contract and the shared window block)); LIBO (full)
- `Libs/Krowi_Util/Icon.lua`: ROOT (full); LIBS (full)
- `Libs/Krowi_Util/Krowi_Util.lua`: ROOT (skimmed: outside the slice; read lines 30-82 for the table helpers); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); LIBS (full)
- `Localization/enUS.lua`: SV (skimmed: line 9 (the conversion failure text)); BULK (skimmed: by script (1426 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker))
- `Objects/Achievement.lua`: ROOT (full); SV (skimmed: the diff)
- `Objects/Event.lua`: ROOT (full); ER (full (outside the slice: the event object's fields))
- `Options/General.lua`: ROOT (skimmed: outside the slice; read lines 186-224, 336-355 and 555-567); SET (full); SV (skimmed: the diff)
- `Options/Layout.lua`: SET (full); SV (skimmed: the diff); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Options/Profiles.lua`: SET (full); SV (full (first pass; unchanged)); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Options/Window/Window.lua`: SET (full); SV (skimmed: the diff)
- `Plugins/AchievementsTabFixes.lua`: ROOT (full); FEAT (full)
- `SavedVariables/Achievements.lua`: ROOT (skimmed: outside the slice; read lines 14-18 and 280-320 for the format and SetWatched); SV (full)
- `SavedVariables/DebugTable.lua`: ROOT (full (outside the slice: Where, TaintDiagnostics)); SV (full)
- `SavedVariables/Legacy.lua`: ROOT (full); SV (full)
- `SavedVariables/MapVerifier.lua`: ROOT (skimmed: outside the slice; read lines 1-10); SV (full)
- `SavedVariables/Owner.lua`: ROOT (full (outside the slice: Get, Table, Set, Write, Load, Owners)); SV (full); ER (skimmed: outside the slice; lines 60-245 for `DeclareKey`, `Get`, `Table`, `Set`, `Load` and the stand-in)
- `SavedVariables/SavedData.lua`: ROOT (full (outside the slice: Tabs, TabKeys, ExcludedAchievements, Upsert)); SV (full); ER (full (outside the slice: the owner of `KrowiAF_SavedData`, its declared and retired keys))
- `SearchOptions.lua`: ROOT (full); SV (full (first pass; unchanged)); WIN (full: search toggle defaults (outside the slice))
- `Settings/Check.lua`: SET (full); SV (full (first pass; unchanged))
- `Settings/Conversion.lua`: ROOT (skimmed: outside the slice; read lines 330-350 for the keys the conversion deletes); SET (not read: SV slice's file (loaded by `Settings/Files.xml:5`)); SV (full); ER (skimmed: outside the slice; lines 320-390 for the keys migration 4 deletes)
- `Settings/Declarations.lua`: SET (full); SV (full (first pass; unchanged)); WIN (full: setting defaults (outside the slice))
- `Settings/Enum.lua`: SET (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Settings/Files.xml`: SET (full); SV (skimmed: the diff (Conversion.lua added before Migrations.lua))
- `Settings/Migrations.lua`: ROOT (skimmed: outside the slice; read lines 95-199, 292-455 for the legacy variables, migrations 3 and 4, the conversion-failure cue and the owners' load); SET (skimmed: SV slice's file; read lines 1-399 only to understand root keys, Touched and when `KrowiAF_Options` is cleared, and at 19ea0037 the diff (migration 4, the owners' load at 419-455), not inventoried); SV (full); ER (skimmed: outside the slice; lines 40-80 for the Event reminders migrations, 320-389 for migration 4)
- `Settings/Renames.lua`: SET (skimmed: SV slice's file; grepped for two keys only); SV (full (first pass; unchanged))
- `Settings/Store.lua`: ROOT (skimmed: outside the slice; read lines 11-169, 333-383 and 530-561 for where objects are saved); SET (full); SV (full (first pass; unchanged)); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); ER (skimmed: outside the slice; lines 1-30, 128-287 and 530-561 read for the saved path and map semantics)
- `TaintDiagnostics.lua`: ROOT (full); SV (skimmed: lines 150-206 and the diff)
- `Tests/DataManager.lua`: SV (skimmed: a grep of its owner calls); TEST (full)
- `Tests/Events.lua`: ER (skimmed: outside the slice; lines 515-558 for the suite's use of `eventReminderAlertSystem.Shown`); TEST (skimmed: read 340-364, 395-424, 480-610, 670-827; scenario tables and the other stories through greps)
- `Tests/EventSources.lua`: SV (skimmed: a grep of its owner calls); TEST (full)
- `Tests/Files.xml`: SV (full (first pass) and the diff); TEST (full)
- `Tests/Options.lua`: SV (skimmed: a grep of its owner calls); TEST (skimmed: read 36-75, 180-340, 670-800, 1290-1584 (the live-step runner and restore in full); scenario bodies and the Settings steps 800-1290 through greps)
- `Tests/Pictures.lua`: SV (skimmed: the diff and a grep of `DebugTable`); TEST (skimmed: read 1-60, 155-194, 340-380, 830-1315 (the runner, persistence and restore in full); the step definitions 400-830 only through greps for settings writes, saved variables, globals, frames and events)
- `Tests/SavedWrites.lua`: SV (skimmed: lines 1-60 (it only copies and compares)); TEST (full (new at 19ea0037))
- `Tests/SpecialCategories.lua`: SV (skimmed: a grep of its owner calls); TEST (skimmed: read 126-204, 365-775; observation helpers (204-365) through greps)
- `Tests/Tests.lua`: ROOT (, `Tests/Pictures.lua` skimmed: outside the slice; read the debug-table writes only); SV (skimmed: lines 84-120, 270-282, 458-625 and the diff); TEST (full)
- `Tests/Timeline.lua`: SV (skimmed: a grep of its owner calls); TEST (skimmed: read 1-214, 380-410, 530-570, 915-1130, 1200-1489 (models, snapshot/restore and runner); scenario bodies through greps)

## Citations that do not resolve (3 of 9134)

- `wow-ui-source/classic/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`: no such file
- `wow-ui-source/live/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`: no such file

## Citations by a bare file name several shipped files share (0, not checked)

none

## Floors: occurrences in shipped code and how many lines an entry cites

Third-party libraries (LibDeflate, LibSerialize, LibDBIcon, CallbackHandler, LibDataBroker, MetaLua, AceLocale, LibStub) are counted but not listed.

- RegisterEvent : 67 occurrences, 67 within 2 lines of a citation
- hooksecurefunc : 84 occurrences, 84 within 2 lines of a citation
- HookScript : 50 occurrences, 50 within 2 lines of a citation
- SetScript : 42 occurrences, 42 within 2 lines of a citation
- CreateFrame : 181 occurrences, 181 within 2 lines of a citation
- SlashCommand : 7 occurrences, 7 within 2 lines of a citation
- Timer : 39 occurrences, 39 within 2 lines of a citation
- SavedVariable : 35 occurrences, 35 within 2 lines of a citation

## Floors: uncited lines in addon and Krowi library code