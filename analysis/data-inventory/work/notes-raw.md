## ROOT
- `Api/Files.xml:2` loads `Api.lua`; the file is `Api/API.lua`, found only because the file system ignores case.
- `Data/TooltipData.lua:4` and `DataAddons/Shared/TooltipData.lua:2` both set `addon.Data.TooltipData = {}`; the second wins (load order `Krowi_AchievementFilter.toc:59,61`).
- `Settings/Migrations.lua:294-332` (migration 3) drops the `Refresh` and `Ignore` flags older versions saved in filter profiles; the Settings slice owns it.
- `Tests/Tests.lua:42-44,540-556` and `Tests/Pictures.lua:361-364,878-880` write `KrowiAF_DebugTable.Tests`, `.TestRequest`, `.Pictures`, `.PicturesRestore`, `.PicturesRestoreProfile` into the shipped saved variable (Tests are in the `.toc`, line 68).
- Other slash commands outside this slice: `/kaf` (`Options/Window/Window.lua:147`), `/kaftest` (`Tests/Tests.lua:505`), `/kaftimeline` (`Features/EventReminders/Timeline/Timeline.lua:1899`).
- `Options/General.lua:194-205` installs another `WorldMapFrame.OnMapChanged` print hook each time the option is used with debug mode off.
- The Zygor plugin (`Plugins/ZygorGuidesViewer.lua:3-4`) targets an addon absent from `## OptionalDeps`. `Plugins/AchievementsTabFixes.lua:28-29,56-60` is KAF's own plugin: it declares `plugins.achievementsTabFixes.renameExplorationDragonIslesCategory` and replaces `addon.Data.LoadBlizzardTabAchievements` with a wrapper (Retail).
- `Options/General.lua:565-567` defines a global function `RefreshOptions`.
- This slice's `Api/` writes into tables the Data slice owns: `addon.Data.Achievements` and `AchievementIds` (`Api/AchievementDataApi.lua:39-40`), `Categories` (`Api/CategoryDataApi.lua:27`), `BuildVersions` (`Api/BuildVersionDataApi.lua:74`), `Events` (`Api/EventDataApi.lua:38`), `Maps` (`Api/ZoneDataApi.lua:39`).
- `addon.Gui.Tabs` (written by `KrowiAF_RegisterTabButton`, `Api/API.lua:157-158`) is created in `Gui/Gui.lua:2-5`.
- Feature-declared settings beyond the switches (`Defaults` in `AddOptions`, declared at `Features.lua:143-151,155-157`) belong to the Features slice.
- `KrowiAF_SelectAchievement` and `KrowiAF_SelectCategory` set and clear `AlwaysVisible` on achievement and category objects around a redraw (`Api/API.lua:23,57,113-127`); an error in between leaves it set until the next select of that achievement.

## SET
- Every option row of this slice is also written by the options window's section Defaults (`Options/Window/Model.lua:247-261`) and by settings-profile copy/reset (`Settings/Store.lua:466-510`); the store saves a value only when it differs from its declared default (`Settings/Store.lua:190-195`).
- Settings declared outside this slice into the same store (FEAT and others should list them): feature switches and feature settings (`Features.lua:89,146-148`), `filters` and `search` objects in the filters system (`Filters.lua:51`, `SearchOptions.lua:17`), `plugins.achievementsTabFixes.renameExplorationDragonIslesCategory` (`Plugins/AchievementsTabFixes.lua:29`), `plugins.instanceAchievementTracker.addToRightClickMenu` (`Plugins/InstanceAchievementTracker.lua:13`).
- `addon.ChangeAchievementMicroButtonOnClick` silently resets `window.microButtonTab` when it is past the end of `KrowiAF_SavedData.Tabs` (`Globals.lua:291-296`), and `AssignProperTabsOrder` deletes `tabs.order`/`tabs.show` entries and tab records of unloaded tab addons (`Gui/Gui.lua:326-360`): whoever owns `Gui/Gui.lua` and `Globals.lua` should list these under Migrations.
- `KrowiAF_SavedData.RememberLastPosition` (account-wide) is read on window load regardless of the profile-scoped remember settings (`Gui/Gui.lua:443-456`); writers in `Gui/Gui.lua:13-20`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-281`, `Gui/MovableFrames.lua:49-57`, `Gui/TextFrame/TextFrameMixin.lua:53-57`.
- `KrowiAF_SavedData.FirstTimeSetUp` (`AchievementTabsSwitched`, `YBindingPending`) is written at `Gui/Gui.lua:392-397`.
- `Gui/Collections/` is never loaded (`Gui/FilesModern.xml:12` commented out), yet still holds readers of `categories.indentation` and `categories.mouseWheelPanScalar`.
- The Excluded "Include all" button sets `KrowiAF_SavedData.ExcludedAchievements = nil` (`Options/Layout.lua:207,217`); the owner of that saved data should list it as a writer.
- `addon.TooltipData.Load` is commented out (`Krowi_AchievementFilter.lua:52`), so `Data/TooltipData.lua`'s hooks never run.
- `Options/Window/Map.lua:67` hard-codes five tab columns for the special-categories grid while `categories.shownOnTab` has one column per tab in `addon.TabsOrder`, plugins' tabs included.

## SV
- How writers and readers were found: greps over the shipped tree for each saved-variable name; for `Version|Upgrade|Migrat|Convert|wipe(` (no other saved-data upgrade found); for `MigrationFailed`; for the call counts of `addon.Settings.<op>(`; for every rename target key; and for each `Settings.Set(` and `SetEntry(` outside `Options/`, `Tests/` and `Settings/` (the load-time ones are SV-M16, SV-M17 and SV-M19).
- `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:167` reads `KrowiAF_SavedData.CharacterList[...].Points`, but `Gui/Collections/Files.xml` is commented out of `Gui/FilesModern.xml:12`, so it never loads.
- `Gui/Gui.lua:110` writes `AchievementFrame.ResetPosition`, a field on a Blizzard frame (taint rule; the GUI slice should list it).
- `Data/SavedData/AchievementData.lua:225-253`: `SetWatched(..., false)` indexes `Watched[id]` without a nil check (`:244,246`).
- `Filters.lua:36`: `SortBy.Criteria` default is the localised `addon.L["Default"]`, a translated string used as a stored value.
- `Features/EventReminders/AlertSystem.lua:540,578`: `ShowUpcomingCalendarEventPopUp` can index `KrowiAF_SavedData.UpcomingCalendarEventPopUpsShown` before this session created it, when the upcoming toggle is turned on mid-session.
- `Options/Layout.lua:267-268`: `categories.shownOnTab` is keyed by tab position (`tabIndex`), not by tab name; the special-categories slice should confirm what that index counts.
- `Tests/Files.xml` loads for every player (`Krowi_AchievementFilter.toc:68`). Its login handlers (`Tests/Tests.lua:533-563`, `Tests/Pictures.lua:868-873`) run in every session.

## DATA
- Read outside the slice for writers/readers (not inventoried): `Krowi_AchievementFilter.lua` (full), `Api/BuildVersionDataApi.lua`, `Api/SeasonDataApi.lua`, `Api/ZoneDataApi.lua`, `Api/EventDataApi.lua`, `Api/TooltipDataApi.lua`, `Api/PetBattleLinkDataApi.lua` (full), `Objects/Achievement.lua:100-184`, `Options/Layout.lua:256-295`, `:330-360`, `Settings/Migrations.lua:60-110`, `:270-310`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:330-359`, `Features/DataManager/Transfer.lua:100-144`, `Plugins/AchievementsTabFixes.lua:45-61`, `DataAddons/Shared/PetBattleLinkData.lua:1-8`.
- Category rule used here: player-built achievement lists (Watch List `KrowiAF_Achievements.Watched`, `KrowiAF_SavedData.ExcludedAchievements`) are PERSISTED, not SETTING; only options-panel values are SETTING. Other slices should use the same rule.
- `KrowiAF_SavedData.ExcludedAchievements` is also written per id in `Objects/Achievement.lua:137-149` (Objects slice); entry DATA-049 covers it here, so merge rather than double count.
- `KrowiAF_SavedData.Tabs` / `TabKeys` are defined in `Api/TabDataApi.lua:25-33`, `:167-168` (Api slice) and pruned here (`Gui/Gui.lua:340-345`, DATA-M14).
- `addon.Data.PetBattleLinkData`, `TransmogSetData`, `CustomCriteriaData` are created by data files (`DataAddons/Shared/PetBattleLinkData.lua:2`, `DataAddons/Shared/TransmogSetData.lua:2`, `DataAddons/Shared/CustomCriteriaData.lua:2`); `addon.Data.Seasons` by `Api/SeasonDataApi.lua:25-28`.
- Settings read by this slice but declared in `Settings/Declarations.lua` (Settings slice): `categories.trackingAchievements.doLoad`/`.showSubCategories` (`:41-42`), `categories.watchList.characterSpecific`/`.showSubCategories` (`:43`, `:45`), `categories.excluded.show`/`.showSubCategories` (`:35-36`), `categories.tooltip.showNotObtainable` (`:40`), `categories.shownOnTab` (`:120`, defaults injected by `Data/SpecialCategories.lua:255`), `summary.numAchievements` (`:68`), `tabs.spacing`/`tabs.show`/`tabs.order` (`:69`, `:118-119`), `tooltips.temporarilyObtainable.*` (`:90-93`), `unitTooltips.criteria.*` (`:94-97`), `window.*` (`:98-113`), `worldMap.addAddonName`/`.showIcon` (`:114-115`).
- `Settings/Migrations.lua:72-104` (Settings slice) deletes dead `KrowiAF_SavedData` keys and drops account-wide records from `KrowiAF_Achievements` on Retail; `:286-289` drops `RememberLastPosition.DataManager`.
- `Plugins/AchievementsTabFixes.lua:56-60` wraps `addon.Data.LoadBlizzardTabAchievements` on Retail; it works because `Data/Data.lua:178` reads the function at `PLAYER_LOGIN`, after plugins load.
- The calendar walk (`Data/EventData.lua:96-108`) changes the game's selected calendar month as a side effect; the Event reminders feature reads the same cache (`Features/EventReminders/...`).
- `KrowiAF_SpecialFrame` (the Escape proxy and the event frame) is created in `Krowi_AchievementFilter.lua:15`, root slice.
- `Gui/Collections/` is commented out of `Gui/FilesModern.xml:12`; its reads of `CharacterList` (`Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:167`) never run.

## WIN
- Conventions of this file: "Retail, Classic" = Retail plus Wrath, Cata and Mists (`Libs/Krowi_Util/Krowi_Util.lua:20-28`); every slice file loads on both through `Gui/WindowFrames/FilesModern.xml` and `Gui/WindowFrames/FilesClassic.xml` (same files except line 4); `HeaderDetails` branches are runtime layout branches. Options settings live at `KrowiAF_Settings.Options.Profiles[<profile>][<key>]`, the `filters` and `search` objects at `KrowiAF_Settings.Filters.Profiles[<profile>]` (`Settings/Store.lua:540-553`), objects written as a diff at logout (`Settings/Store.lua:361-366`, `Settings/Store.lua:556-559`).
- Filters slice: `SortBy.Criteria` defaults to `addon.L["Default"]` (`Filters.lua:36`) while the menu writes 'Default' (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194`).
- Filters slice: `Filters:RefreshFilters` updates `addon.Tabs[t].Filters` only (`Filters.lua:134-141`); the tab buttons' copies stay on the old tables (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:58`).
- Gui slice: `ResetView` indexes `gui.SelectedTab.Categories[1]` (`Gui/Gui.lua:180`), the copy that is nil when the window loaded before the categories (WIN-025).
- Objects slice: achievement objects get display-cache fields from the rows (`IsTracked`, `IsCompleted`, `IsAccountWide`, WIN-009) and from search (`Name`, WIN-077); category objects get `NotHidden`, `NotCollapsed`, `CountsDirty` writes here (WIN-045, WIN-046, WIN-089).
- Data slice: `addon.AchievementEarnedUpdateSummaryFrameOnNextShow` / `...AchievementsFrameOnNextShow` are set at `Data/AchievementCache.lua:249-250` and consumed here (WIN-034, WIN-098).
- Saved data slice: `KrowiAF_Achievements.LastCompleted` (`Data/SavedData/AchievementData.lua:22`, `Data/SavedData/AchievementData.lua:147`, `Data/SavedData/AchievementData.lua:185-192`) is rebuilt from the Summary (WIN-M03); `KrowiAF_SavedData.CharacterList[*].ExcludeFromHeaderTooltip` is written by the Data Manager (`Features/DataManager/Characters.lua:13`, `Features/DataManager/Characters.lua:58`) and read by the points tooltip.
- Calendar slice: `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:31` (`AlwaysHideBorder`) sets a flag shared with the Summary's list, whose border then does not come back after the list was once empty (WIN-037).
- Side buttons: no file of this slice defines one; the window's side buttons are the Event Reminders feature's (`Features/EventReminders/SideButtonSystem.lua`, `Features/EventReminders/SideButton/SideButtonMixin.lua`).
- Collections slice: `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:7`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:42`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:118-133` repeat the tab and category code of this slice (category rows, `NotHidden`, tab selection fields).
- After window load the module tables `addon.Gui.Search`, `FilterButton`, `AchievementsFrame`, `CategoriesFrame`, `SummaryFrame`, `AchievementsObjectives` are set to nil (`Gui/WindowFrames/Search/Search.lua:22`, `Gui/WindowFrames/FilterButton/FilterButton.lua:24`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:13`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua:11`, `Gui/WindowFrames/SummaryFrame/SummaryFrame.lua:13`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua:7`).
- Global names made here besides the `KrowiAF_` frames: `AchievementFrameTab<N>` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:49`), `ExtraIcon<n>` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:27`), the fonts `AchievementPointsFontHighlight` / `AchievementPointsFontHighlightSmall` (`Gui/WindowFrames/AchievementButton/AchievementButton.xml:5-10`), `AchievementFrameHeaderLeftDDLInset` (`Gui/WindowFrames/AchievementFrameHeader.lua:15`); global write `AchievementFrameTab_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:42`).
- Options set by changing a live settings object (sort priority, sort reverse, filter menu) fire no settings change event (`Settings/Store.lua:348-349`).

## GUI
- Settings this slice reads, declared in `Settings/Declarations.lua` and inventoried there:
  - calendar: `calendar.firstWeekDay` (`:31`, default -1, replaced at login by the game's `CALENDAR_FIRST_WEEKDAY` in `Options/Layout.lua:15-30`, which may load `Blizzard_Calendar`), `calendar.lockAchievementMonth` (`:32`), `calendar.lockMonth` (`:33`), `calendar.mouseWheelPanScalar` (`:34`);
  - window: `window.calendarButton.offsetX/Y` (`:100-101`), `window.rememberPosition.calendar` (`:108`);
  - guides: `guides.*` (`:47-53`);
  - tooltips: `tooltips.*` (`:70-92`);
  - categories: `categories.indentation` and `categories.mouseWheelPanScalar` (used only by the unloaded Collections code).
- `advanced.experimental.collectionsAchievementWindow` (`Settings/Declarations.lua:26`, account scope, renamed from `Experimental.CollectionsAchievementWindow` in `Settings/Renames.lua:117,196`) has no options row (grep of `Options/`), and its only reader is the unloaded `Gui/Collections/Collections.lua:51`: a dead setting.
- `gui:SetFrameToLastPosition` (`Gui/Gui.lua:443-457`) never checks a frame's "remember position" setting; it applies any stored position. It belongs to the slice that owns `Gui/Gui.lua`.
- `addon.MakeMovable` derives the setting key `window.rememberPosition.<lowerFirst(name)>` from the position key at run time (`Gui/MovableFrames.lua:49`), a string-built settings key.
- The calendar's earn dates are stored at 12:00 of the earn date (`Data/SavedData/AchievementData.lua:26-35`), and `GetEarnedByCharacterWithinDateRange` falls back to `FirstCompletedOn` (`:117`): relevant to the SavedData slice.
- The `BetterWardrobe` integration (the transmog set link to BetterWardrobe's window) is in `Plugins/BetterWardrobe.lua:3-25` and `Features/RightClickMenu/TransmogSets.lua:10-19`, outside this slice.
- `/kafmapverify` is registered in `Globals.lua:136-139` (`SLASH_KAFMV1`), outside this slice.
- ElvUI skinning hooks the calendar with `hooksecurefunc(KrowiAF_AchievementCalendarFrame, "SetToday", ...)` (`Plugins/ElvUI.lua:540`), so `SetToday` is a public contract for skins (`FrameMixin.lua:328`).
- `KrowiAF_SavedData.CharacterList[guid]` fields read by the tooltip: `Name`, `Realm`, `Class`, `Faction` (a numeric enum), `ExcludeFromEarnedByAchievementTooltip`, `ExcludeFromMostProgressAchievementTooltip` (written by `Features/DataManager/Characters.lua:14-22,56-60`); `KrowiAF_Achievements.NotCompleted[id][guid][criteriaIndex] = true|number` (`Data/AchievementCache.lua:41`).

## ER
- The three load-order files hold no data objects (`Features/Files.xml:3-7`, `Features/EventReminders/Files.xml:3-19`, `Features/EventReminders/Menu/Files.xml:3-5`).
- The feature makes no `C_Calendar` call of its own: it reads the calendar only through the core cache (`addon.EventData.GetNextEventOccurance`, `Data/EventData.lua:144-152`). Aura API reads: not found.
- Settings renames from the old AceDB `EventReminders.*` keys to `eventReminders.*`: `Settings/Renames.lua:69-116`, maps `Settings/Renames.lua:204-206` (settings-store slice).
- Legion assault toggles merged into 5175: `Settings/Migrations.lua:51-66`; `KrowiAF_SavedData.AlertSystem` (pre-#188 grow direction copy) deleted at `Settings/Migrations.lua:77`; `ActiveEvents` in the dead SavedData keys list at `Settings/Migrations.lua:69-70`.
- `Options/Options.lua:21` still declares AceDB defaults `profile.EventReminders = {}`; check whether anything reads it (options slice).
- The core calendar cache (`Data/EventData.lua:37-57,112`) holds the only calendar secret-value probe; the feature reads its occurrences unprobed (`Features/EventReminders/Data/EventData.lua:38,62`, `Features/EventReminders/AlertSystem.lua:543,567`).
- `KrowiAF.EventSchedules` families (`Api/EventDataApi.lua:19`, `DataAddons/Retail/*/EventSchedules.lua`) get runtime fields `Key` and `Definition` written by this slice (ER-062): the data slice should not treat them as data fields.
- Event objects (`Objects/Event.lua:16-28`) get runtime fields `EventDetails`, `_EventDetails`, `UpcomingEventDetails` from this slice (ER-036, ER-037).
- `Features/EventReminders/AlertSystem.lua:247` uses `AlertFrame:AddQueuedAlertFrameSubSystem` in follow mode, against the workspace rule (shared CLAUDE.md, alert toasts).
- Skin plugins hook `SetUpAlert`, `SideButtonSystem.Refresh` and `Timeline.LoadButton` (`Plugins/ElvUI/EventReminders.lua:107-116`, `Plugins/GW2_UI/EventReminders.lua:108-118`, `Plugins/EllesmereUI/EventReminders.lua:135-137`) (plugins slice).

## FEAT
- `KrowiAF_SavedData.CharacterList` and `KrowiAF_Achievements.Completed/NotCompleted/LastCompleted` are defined outside this slice (`Data/SavedData/CharacterData.lua:6-29`, `Data/SavedData/AchievementData.lua:18-24`); the Data Manager reads and writes them (FEAT-005 to FEAT-008, FEAT-020).
- `characters.Delete` removes the list entry, earned dates, progress and `LastCompleted[guid]` but not character-specific watch-list marks `KrowiAF_Achievements.Watched[id][guid]` (`Features/DataManager/Characters.lua:132-137`, `Data/SavedData/AchievementData.lua:144-148,232-237`).
- The plugin registry `KrowiAF.PluginsApi.Plugins` (`Api/PluginsApi.lua:3-7`) is walked with `next`, so plugin Load, options and menu-line order is undefined; its single event frame passes every registered event to every plugin (`Api/PluginsApi.lua:9-21`).
- Plugins load before the localization (`Krowi_AchievementFilter.toc:35,37`) and run nothing at file load except registration.
- Retired settings `dataManager.mouseWheelPanScalar` and `window.rememberPosition.dataManager` (the old Data Manager window) are handled by `Settings/Migrations.lua:266-268`; the old keys of this slice's settings are renamed in `Settings/Renames.lua:27-42,118-142`.
- `Slots.lua:16` writes an `Owner` field into every entry table a feature adds (menu entries, modifiers, row icons, data fields).
- Every Pop Out ever opened in a session keeps a global frame `KrowiAF_AchievementPopout<id>` (`Features/PopOut/AchievementPopout.lua:68-69`).

## TEST
- The whole `Tests/` folder ships to players: `Krowi_AchievementFilter.toc:68` loads `Tests\Files.xml` on every client and there is no `.pkgmeta` ignore list in the tree.
- `KrowiAF_DebugTable` has three other owners outside this slice: `.Where` (`Globals.lua:236-238`), `.TaintDiagnostics` (`TaintDiagnostics.lua:154-172`, read by `Options/General.lua:209`). No shipped code ever wipes `KrowiAF_DebugTable`.
- Test seams defined outside this slice that the suites drive in game: `Timeline.UseSourceForTest/ReadForTest/DropLanesForTest/SetHeightForTest/ApplySettingsForTest/ClearEndedForTest`, `EventSchedules.UseSourceForTest`, `EventScheduler.UseSourceForTest/LoadForTest/HandleEventForTest/Reset`, `EventObserver.UseSourceForTest/GetObservationsForTest`, `TrackingSlots.UseSourceForTest`, `Gui:UseBindingsForTest`, `LoadState.WithSpecialCategoriesNotLoaded`, `Settings.WithDefaults` (called at `Tests/Timeline.lua:178-183`, `Tests/Events.lua:234,413-416`, `Tests/Schedules.lua:209,472,531`, `Tests/Tracking.lua:119-121`, `Tests/Options.lua:52,206`, `Tests/Earned.lua:358`). The workers owning `Features/EventReminders/` and `Gui/` should list these as part of their objects.
- `Features/EventReminders/AlertSystem.lua:731-732` replaces `KrowiAF_SavedData.ActiveEventPopUpsShown` and `ActiveEventChatMessagesShown` with new tables at every PLAYER_ENTERING_WORLD; the Events suite writes into them too (TEST-036).
- `Tests/EventSources.lua:113-140` reads `KrowiAF_SavedData.EventObservations` (written by `Features/EventReminders/Data/EventObserver.lua:36-37`) and only reads.
- `Tests/SpecialCategories.lua:565-566` and `Tests/DataManager.lua:121-122` replace saved tables (`KrowiAF_Achievements.Watched`, `KrowiAF_SavedData.ExcludedAchievements`, single `Completed`/`NotCompleted` entries) with copies; any module that cached a reference to the old table keeps the old one.
- The Krowi_Options library's own test addon writes the same `RequestSummary` shape into its own saved variable (`Libs/Krowi_Options/Tests/Krowi_OptionsTests/Tests/Runner.lua:188`); it is not loaded by this addon's `.toc`.

## LIBO
- Entries are numbered in the order of `LIBO.files.txt`, then line order; entries of a file whose objects are built in one file and driven in another sit under the builder file except where the brief's focus put them with the saved key.
- `Libs/Krowi_Options/Localization/*.lua` (11 locales + `Shared.lua`) loads at `Libs/Krowi_Options/Krowi_Options.xml:8` but is not in any list I was given: the phrase table `lib.L` is uninventoried here.
- KAF's saved table for the window is `KrowiAF_SavedData.OptionsWindow` = `{ Window, LastSection, Seen = { [sectionId] = version } }`, made on demand by `Saved()` (`Options/Window/Window.lua:15-20`); `Seen` is KAF's own (written `Options/Window/Window.lua:123`, read `:37`).
- The Blizzard Settings > AddOns stub page that opens the window is KAF's (`Options/Window/Stub.lua:10-45`); other entry points: `/kaf [section]` (`Options/Window/Window.lua:147-150`), minimap icon (`Icon.lua:25`), filter menu (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:213`), feature links (`Features/EventReminders/Options.lua:781`, `Features/PopOut/Options.lua:74`, `Features/DataManager/DataManager.lua:18`).
- KAF post-hooks `SettingsPanel` OnShow/OnHide to refresh the window (`Options/Window/Help/ShowMe.lua:494-503`): a Blizzard hook outside this slice.
- `Tests/Options.lua:1293-1305` wipes and restores the whole `KrowiAF_SavedData.OptionsWindow` table (Window block included) after an in-game test run.

## LIBS
- `Libs/Files.xml:12` loads `Libs/Krowi_Options/Krowi_Options.xml` (the options window library), which is not in this slice's file list; whoever owns it should cover it, including its locale attachment through `KROWI_LIBMAN:GetCurrentLibrary(true)` (`Libs/Krowi_Options/Localization/enUS.lua:9`).
- `Libs/Krowi_Util/Localization/*` and `Libs/Krowi_PopupDialog/Localization/*` are loaded (`Libs/Krowi_Util/Krowi_Util.xml:20`, `Libs/Krowi_PopupDialog/Krowi_PopupDialog.xml:8`) but excluded from this slice.
- `addon.Options.Defaults` (`Options/Options.lua:21`) is written by `InjectOptions:AddDefaults` and, per the comment at `Options/Options.lua:19-20`, never read.
- `minimap.icon` is profile-scoped by default (`Settings/Store.lua:134`), and the settings worker should note that the LibDBIcon binding is never refreshed on profile switch/copy/reset (LIBS-045).
- The root `Icon.lua:20` reads `KrowiAF_SavedData.Tabs[...]` directly for the icon's left click (other slice).
- `Plugins/EllesmereUI.lua:860` hooks `Krowi_ProgressBarMixin.UpdateTextures`, a library mixin global.
- `Tests/Menu.lua:187-193` swaps `Krowi_PopupDialog_2.ShowExternalLink` at runtime during a test and puts it back.

## BULK
- Method for the bulk data: the files were not read line by line. Every data file was executed for both clients through the repo's headless environment (`.claude/tools/headless/client-env.lua`, the same file list and `[AllowLoadGameType]` gates as the game, Classic = Mists) by scratch scripts that wrap the builders and `setmetatable` to attribute every record and category node to its file, then drive the real login pipeline (`Data/Data.lua:188-214`) and count the resulting objects (inv.lua, inv2.lua, inv3.lua). `load-data.lua <root> Both` reports 0 problems (Retail 143 files, 87 patch keys, 8789 achievements; Classic 83 files, 45 keys, 2752). Locale files were executed against a recording table (loc.lua); code references were matched by receiver (`addon.L`, `local L = addon.L`, `Util.L`, `lib.L`). Scripts are in the session scratchpad (`bulk\`), not in the repo.
- The data API's drop sites report to `addon.Data.LoadDiagnostics`: Retail 286 reports (171 distinct ids, all Classic-only ids named by Shared files, by design); Classic 4525 `UnregisteredAchievement` (2393 ids, Retail-only ids in Shared trees and zones) and 331 `UnscheduledVersion` (323 ids). For the LoadDiagnostics worker: `Data/LoadDiagnostics.lua`.
- `Api/ApiDocumentation.lua` defines a live-looking `KrowiAF.AchievementData["03_00_02_Example1"]` and `KrowiAF.CategoryData.Example1` (`Api/ApiDocumentation.lua:3,100`) but is not in `Api/Files.xml`, so it never loads.
- `Api/CustomCriteriaApi.lua:21,27,37` writes three globals (`KrowiAF_origGetAchievementCriteriaInfo`, `...ById`, `...NumCriteria`) that the custom criteria rows call (`DataAddons/Retail/07_Legion/CustomCriteriaData.lua:10-11`).
- `Gui/PetBattleLinks/MenuEntry.lua:94` reads `addon.Data.PetBattleLinkData[id].Text`, a field the API never sets (`Api/PetBattleLinkDataApi.lua:37-40`); the same file defines `AddData` as a global function (`Gui/PetBattleLinks/MenuEntry.lua:71`).
- `Libs/Krowi_PopupDialog/Localization/Shared.lua:11` and `Libs/Krowi_Util/Localization/Shared.lua:11` test `not lib and not lib.L` (errors when `lib` is nil).
- `Localization/Shared.lua:4` writes through whatever write proxy the last locale file left in `addon.L`; on enUS that proxy refuses overwrites (BULK-023).
- The `.toc` (`Krowi_AchievementFilter.toc`) loads `DataAddons\Loaders\Files.xml` after both client folders; the loaders mutate the registered rows in place at file load by inserting the processing function at index 1 (`DataAddons/Loaders/EventData.lua:3-9`).

