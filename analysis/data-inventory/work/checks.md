# Merge checks

Slices present: ROOT, SET, SV, DATA, WIN, GUI, ER, FEAT, TEST, LIBO, LIBS, BULK

## Counts per category

- STATIC : 212
- SETTING : 270
- PERSISTED : 44
- RUNTIME : 288
- UI : 161
- EXTERNAL : 130

## Entries without a valid category

none

## Coverage: listed files not in any Files read

none

## Coverage: files read by more than one slice

- `Api/API.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Api/BuildVersionDataApi.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Api/EventDataApi.lua`: ROOT (full); ER (full (outside the slice: event enums and `KrowiAF.EventSchedules`))
- `Api/TabDataApi.lua`: ROOT (full); SV (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `BrowsingHistory.lua`: ROOT (full); SV (full)
- `Data/AchievementCache.lua`: SV (full); DATA (full)
- `Data/Data.lua`: ROOT (skimmed: outside the slice; read lines 275-290 for the chain links); DATA (full)
- `Data/EventData.lua`: DATA (full); ER (skimmed: outside the slice; lines 120-152 and a grep for the calendar occurrence shape)
- `Data/SavedData/AchievementData.lua`: SV (full); DATA (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Data/SavedData/CharacterData.lua`: SV (full); DATA (full)
- `Data/SavedData/SavedData.lua`: SV (full); DATA (full)
- `Data/SpecialCategories.lua`: SV (skimmed: lines 1-110); DATA (full)
- `Data/SpecialCategoryAchievements.lua`: SV (skimmed: lines 230-260); DATA (full)
- `DataAddons/Retail/10_Dragonflight/EventSchedules.lua`: ER (full (outside the slice: the schedule family schema)); BULK (skimmed: by script (87 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read))
- `DataAddons/Shared/TabData.lua`: ROOT (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); BULK (full)
- `Diagnostics.lua`: ROOT (full); SV (skimmed: lines 34-44 (grep context))
- `Features/DataManager/Characters.lua`: SV (full); FEAT (full)
- `Features/DataManager/Options.lua`: SV (skimmed: lines 55-104); FEAT (full)
- `Features/DataManager/Transfer.lua`: SV (full); FEAT (full)
- `Features/EventReminders/AlertSystem.lua`: SV (skimmed: lines 440-790 (every use of the saved `*Shown` tables)); ER (full)
- `Features/EventReminders/Data/EventObserver.lua`: SV (full); ER (full)
- `Features/EventReminders/EventReminders.lua`: SV (skimmed: lines 1-80 (when the `*Shown` resets run)); ER (full)
- `Features/EventReminders/SideButtonSystem.lua`: SV (skimmed: lines 100-150 (refresh ticker start)); ER (full)
- `Features/PopOut/AchievementPopout.lua`: SV (full); FEAT (full)
- `Filters.lua`: ROOT (full); SV (skimmed: lines 1-170 and the grep of its settings and flag uses; the validation logic is another slice's); WIN (full: filter defaults and rules (outside the slice))
- `Globals.lua`: ROOT (full); SV (skimmed: lines 109-134 and 150-310 (`addon.GetAchievementInfo`, `/kafwhere`, micro button tab))
- `Gui/AchievementCalendar/Frame/FrameMixin.lua`: SV (skimmed: lines 268-283); GUI (full)
- `Gui/AchievementTooltip/BlizzardDefault.lua`: SV (skimmed: lines 14-78); GUI (full)
- `Gui/AchievementTooltip/MostProgress.lua`: SV (skimmed: lines 15-49); GUI (full)
- `Gui/FilesClassic.xml`: SV (skimmed: grep for the GUI parts holding saved data); DATA (full)
- `Gui/FilesModern.xml`: SV (skimmed: grep for the GUI parts holding saved data); DATA (full)
- `Gui/Gui.lua`: ROOT (skimmed: outside the slice; read lines 1-112 and 320-419 for the tab list cleanup and button registration); SV (skimmed: lines 1-40, 320-474 (positions, tabs, first-time set-up)); DATA (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Gui/MapVerifier/MapVerifierMixin.lua`: SV (skimmed: lines 1-99, 320-429, 612-651, 1250-1281 and a grep of every `d.` use); GUI (full)
- `Gui/MovableFrames.lua`: SV (full); DATA (full)
- `Gui/TextFrame/TextFrameMixin.lua`: SV (skimmed: lines 45-61); DATA (full)
- `Gui/WindowFrames/AchievementFrameHeader.lua`: SV (skimmed: lines 30-54); WIN (full)
- `Gui/WindowFrames/FilterButton/FilterButton.lua`: ROOT (full); SV (skimmed: lines 10-25 (`ResetFilters` caller)); WIN (full)
- `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua`: ROOT (full); WIN (full)
- `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua`: ROOT (full); WIN (full)
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`: SV (skimmed: lines 335-356); WIN (full)
- `Krowi_AchievementFilter.lua`: ROOT (full); SV (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Krowi_AchievementFilter.toc`: ROOT (full); SV (full); ER (full (outside the slice: load order and clients))
- `Libs/Krowi_Menu/Krowi_MenuBuilder.lua`: ROOT (skimmed: outside the slice; read lines 19-45 and 187-200 for how a radio is checked); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); LIBS (full)
- `Libs/Krowi_Options/Krowi_Options.lua`: SV (skimmed: lines 60-99, 215-294 (the saved-table contract and the shared window block)); LIBO (full)
- `Libs/Krowi_Util/Icon.lua`: ROOT (full); LIBS (full)
- `Libs/Krowi_Util/Krowi_Util.lua`: ROOT (skimmed: outside the slice; read lines 30-82 for the table helpers); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); LIBS (full)
- `Objects/Achievement.lua`: ROOT (full); SV (skimmed: lines 130-161 (Exclude, Include, Watch))
- `Objects/Event.lua`: ROOT (full); ER (full (outside the slice: the event object's fields))
- `Options/General.lua`: ROOT (skimmed: outside the slice; read lines 186-224, 336-355 and 555-567); SET (full); SV (skimmed: lines 195-234 (taint export))
- `Options/Layout.lua`: SET (full); SV (skimmed: lines 60-294, 338-362, 538-577 (Watch List, Excluded, positions, `shownOnTab`)); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Options/Profiles.lua`: SET (full); SV (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Options/Window/Window.lua`: SET (full); SV (skimmed: lines 1-60, 95-149 (the saved table and its uses))
- `Plugins/AchievementsTabFixes.lua`: ROOT (full); FEAT (full)
- `SearchOptions.lua`: ROOT (full); SV (full); WIN (full: search toggle defaults (outside the slice))
- `Settings/Check.lua`: SET (full); SV (full)
- `Settings/Declarations.lua`: SET (full); SV (full); WIN (full: setting defaults (outside the slice))
- `Settings/Enum.lua`: SET (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited)
- `Settings/Files.xml`: SET (full); SV (full)
- `Settings/Migrations.lua`: ROOT (skimmed: outside the slice; read lines 95-199 and 350-400 for the legacy variables); SET (skimmed: SV slice's file; read lines 1-399 only to understand root keys, Touched and when `KrowiAF_Options` is cleared, not inventoried); SV (full); ER (skimmed: outside the slice; lines 40-80 for the Event reminders migrations)
- `Settings/Renames.lua`: SET (skimmed: SV slice's file; grepped for two keys only); SV (full)
- `Settings/Store.lua`: ROOT (skimmed: outside the slice; read lines 11-169, 333-383 and 530-561 for where objects are saved); SET (full); SV (full); WIN (skimmed: outside the slice, read only for the writers, readers and defaults cited); ER (skimmed: outside the slice; lines 1-30, 128-287 and 530-561 read for the saved path and map semantics)
- `TaintDiagnostics.lua`: ROOT (full); SV (full)
- `Tests/Files.xml`: SV (full); TEST (full)
- `Tests/Pictures.lua`: SV (skimmed: lines 352-376, 835-894 (saved-variable uses only)); TEST (skimmed: read 1-60, 155-194, 340-380, 830-1315 (the runner, persistence and restore in full); the step definitions 400-830 only through greps for settings writes, saved variables, globals, frames and events)
- `Tests/Tests.lua`: SV (skimmed: lines 15-54, 80-124, 245-324, 395-563 (every `KrowiAF_DebugTable` use)); TEST (full)

## Citations that do not resolve (3 of 8265)

- `wow-ui-source/classic/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`: no such file
- `wow-ui-source/live/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`: no such file

## Citations by a bare file name several shipped files share (0, not checked)

none

## Floors: occurrences in shipped code and how many lines an entry cites

Third-party libraries (LibDeflate, LibSerialize, LibDBIcon, CallbackHandler, LibDataBroker, MetaLua, AceLocale, LibStub) are counted but not listed.

- RegisterEvent : 68 occurrences, 68 within 2 lines of a citation
- hooksecurefunc : 84 occurrences, 84 within 2 lines of a citation
- HookScript : 50 occurrences, 50 within 2 lines of a citation
- SetScript : 43 occurrences, 43 within 2 lines of a citation
- CreateFrame : 182 occurrences, 182 within 2 lines of a citation
- SlashCommand : 7 occurrences, 7 within 2 lines of a citation
- Timer : 38 occurrences, 38 within 2 lines of a citation
- SavedVariable : 234 occurrences, 234 within 2 lines of a citation

## Floors: uncited lines in addon and Krowi library code