# Architecture reference

The rules (the two namespaces, the three-phase boot, background jobs, a stub on taint) are in `CLAUDE.md`, and the rules for one area of code (data, events, features, localization, settings, taint, tests, release) are in `.claude/rules/`. This file is the load order, the file map and the mechanics behind them, read when a task touches that part of the code.

## Load order

The WoW client reads `Krowi_AchievementFilter.toc`, which defines the **exact load order**. Files load sequentially in the order listed in the `.toc` and the nested `Files.xml` manifests, and a file can only use what earlier files defined. Every new `.lua` file must be added to the right `Files.xml` or it silently never loads (the `files-xml` rule). The order is:

1. `Libs/Files.xml` — bundled libraries, the options window's `Krowi_Options` among them
2. `Settings/Files.xml` — the settings store (`Store.lua`), the rename table, the migration runner and its check, the core's declarations; first after the libraries, so every later file can declare and read settings
3. `SavedVariables/Files.xml` — one owner per saved variable (docs/work/2026-12-07-saved-data-owners): `Owner.lua` (the constructor the owners share: declared keys, `Get`, `Table`, `Set`, the format check at load with the stand-ins of a table not converted yet, the test write log), then the owners of `KrowiAF_SavedData` (`SavedData.lua`: the character registry with its ids, excluded achievements, tabs, window places, the features' records), `KrowiAF_Achievements` (`Achievements.lua`: earned dates, progress and the Watch List, keyed by character id; the Summary's latest list in memory), `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`, and `Legacy.lua` naming the three settings variables only migration 1 reads; before `Api/`, whose tab registry and the features declare their keys while they load. `Settings/Migrations.lua` hands each owner its variable at `ADDON_LOADED`
4. `Api/Files.xml` — public API (`KrowiAF`), enums, data registration functions and builders
5. `Plugins/Files.xml` — plugin integrations (BetterWardrobe, ElvUI, GW2_UI, InstanceAchievementTracker, ZygorGuidesViewer, AchievementsTabFixes, EllesmereUI)
6. `Localization/` in the `.toc` itself — `Locale.lua` (KAF's text table, `addon.L`), `enUS.lua`, the player's own language's file only (`[AllowLoadTextLocale: <lang>]`), then `Shared.lua` (docs/work/2026-12-09-locale-one-file)
7. `Krowi_AchievementFilter.lua`, `Globals.lua`, `Slots.lua` — the core's extension points for the features
8. `Diagnostics.lua`, `TaintDiagnostics.lua`, `Options/Files.xml`, `Features.lua` (the feature registry), `Libs/Krowi_Util/Icon.lua`, `Icon.lua`
9. `Objects/Files.xml`
10. `Filters.lua`, `SearchOptions.lua`
11. `Gui/FilesModern.xml` (Retail) or `Gui/FilesClassic.xml` (Classic), then `Features/Files.xml` — one folder per switchable feature — and on Retail `Features/ModernWindow/Files.xml`
12. `Data/Files.xml`
13. `DataAddons/Shared/Files.xml`, then `DataAddons/Retail/Files.xml` or `DataAddons/Classic/Files.xml`
14. `DataAddons/Loaders/Files.xml` — `PrepareEntries.lua`, which gives the bare data entries their processor function
15. `Tests/Files.xml`

Game-version-conditional loading uses `[AllowLoadGameType mainline]` and `[AllowLoadGameType wrath, cata, mists]` directives in the `.toc`.

### Root files

| File | Purpose |
|------|---------|
| `Krowi_AchievementFilter.toc` | Metadata and load manifest (Interface versions, SavedVariables, OptionalDeps) |
| `Krowi_AchievementFilter.lua` | Entry point: event handling (`ADDON_LOADED`, `PLAYER_LOGIN`), load orchestration |
| `Globals.lua` | Shared utilities: achievement chain helpers, `addon.GetAchievementInfo`/`GetAchievementInfoTable`, custom-criteria wrappers, zone lookup, modifier keys, month and weekday names |
| `Bindings.xml` | Key bindings for tab toggles and browsing history |
| `Filters.lua`, `SearchOptions.lua` | Filter definitions (completion, faction, reward type, sort, build version); which fields a search covers (IDs, names, descriptions, ...) |
| `Diagnostics.lua`, `TaintDiagnostics.lua` | Debug/trace logging controlled by options; taint probing helpers |
| `Icon.lua` | Minimap / data broker icon |

### Key directories

| Directory | Purpose |
|-----------|---------|
| `Api/` | Public API (`KrowiAF`, created in `API.lua`): enums, data registration functions, fluent builders, `PluginsApi`; `ApiDocumentation.lua` holds example data structures |
| `Objects/` | Metatable classes: `Achievement`, `Category`, `Event`, `Tab`, `BuildVersion`, `Flags`, `CompareFunc`, `SaturationStyle` |
| `Gui/` | All UI code (`FilesModern.xml` Retail, `FilesClassic.xml` Classic), one sub-folder per feature; `BlizzardOverrides.lua` holds every FrameXML override, API polyfill and hook on Blizzard's frame |
| `Data/` | Runtime data: task runner, registry (`Data.lua`), `LoadDiagnostics`, achievement cache, temporary obtainability, events, tooltips, special categories |
| `SavedVariables/` | One owner per saved variable besides the settings (`addon.SavedVariables.<Owner>`, docs/work/2026-12-07-saved-data-owners): the declared keys and their modules, the write functions, the format check at load, the test write log |
| `DataAddons/` | All **data definitions** (achievement, category, zone, tooltip, transmog set, pet battle link, guide, build version, event, custom criteria) per expansion (`01_Vanilla/` to `12_Midnight/`): `Shared/` identical on both clients, `Retail/` and `Classic/` client-specific, `Loaders/` the post-processing that wires them into the runtime |
| `Settings/` | The settings store (`addon.Settings`, docs/work/2026-11-25-settings-store): every setting declared once and read and written by key, two profile systems (options, filters), the account scope, the logout save; the migration runner for every saved variable (`Migrations.lua`, which replaced `Data/DataIntegrityManager.lua`) with its rename table and check, and the saved-data conversion to character ids (`Conversion.lua`, migration 4); the core dropdowns' saved numbers by name (`Enum.lua`, `addon.Enum`) |
| `Options/` | The option rows, as tables in AceConfig's shape, held by name in `options.Registry`; `Window/` maps them onto the options window's 22 feature sections and wires the window (`/kaf`, `addon.Options.Open`, the Settings > AddOns stub) |
| `Plugins/` | Third-party addon integrations; the plugin API is `Api/PluginsApi.lua` (`KrowiAF.PluginsApi`) |
| `Localization/` | One file per locale (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`), `Locale.lua` (the text table), `Shared.lua` helpers and Blizzard's own strings |
| `Libs/` | Vendored libraries, several of them git submodules of `TheKrowi/*` repos, the options window (`Krowi_Options`, registered as `Krowi_Options_2`, with its own translations) among them. **Do not edit `Libs/` unless asked**; fixes belong upstream, in `Krowi_Libraries` |
| `Media/` | Texture assets (`.blp`) |
| `Tests/` | The `/kaftest` runner and the scenario suites it shares with the headless runner; loaded last, only active in debug mode |
| `_Packaging/` | Changelog, release notes, CurseForge description. Not loaded by the game |
| `docs/`, `raw/`, `.claude/` | Non-code material; offline tooling, skills, subagents, hooks and path rules. Not loaded by the game, not shipped |

## File map

### Features: `Features.lua`, `Slots.lua`, `Features/`

KAF splits into a core and switchable features (docs/work/2026-11-08-feature-split-poc, release 106). Each feature lives in `Features/<Name>/` and registers while its files load; loading them makes nothing.

- **The registry** (`Features.lua`, `addon.Features`): `Register{Name, Title, Switch, Default, Hosts, Start, OnNotStarted, AfterDataLoad, AfterAchievementUI}`, `AddOptions`, `AddHelp`, `AddDataFields`, `AddDataKind`. `StartAll` runs at `ADDON_LOADED` right after `addon.Options:Load` and starts every feature whose switch (a saved path in the profile, on unless the feature registers `Default = false`) is on, and every feature registered without `Switch`, which is always on and has no switch row; a switch takes effect after a reload. `AddOptions` only records a feature's options; `BuildOptions`, called once at `ADDON_LOADED`, builds every feature's in turn: its defaults, its rows, rows beside the switch (`Beside`, never greyed), rows built after the rest (`Late`), rows in a core group (`Into`) and its section or sections (`Section`, `Sections`), or its switch and rows on top of a section of the core (`Section = {Joins = id}`). `AddHelp` takes one page per call; `Attach` puts a Show me of its own kind on the page of a started feature. `AchievementUILoaded`, called once Blizzard's achievement window has loaded, runs each started feature's `AfterAchievementUI`. A feature's settings and help pages are there whether it is on or off: its first section opens with the switch, and its other rows grey out while the switch is off. `AddDataKind` describes a kind of data the feature alone reads; the login load (`Data/DataLoader.lua`) leaves it out while the feature is not started. `Hosts` names the slot a feature reads (the right-click menu's `AchievementMenu`); a row that acts only through that slot greys out by `IsHostOn(slot)`.
- **The slots** (`Slots.lua`, `addon.Slots`): the core's extension points, filled from a feature's `Start`, each entry tagged with its owner; a part of the core not split yet may add its entry when its file loads, with no owner. `AchievementData.AddField` takes the builder's fields the core does not process itself (the reward ids); `RowIcons.Add` draws icons on the achievement rows after the built-in ones; `RowBlocks.Add` shows a block under the selected row's objectives and returns the height it adds (the guide block); `TooltipSections.Add` adds a section to the achievement tooltip after the core's own, by `Order` (the guide; the core's debug lines come last); `HeaderButtons.Add` puts a button on the achievement window's header, in the row `Gui/HeaderButtons.lua` places by `Order` (the calendar, the event timeline), and `MovableFrames.Add` a window that moves with Make windows movable; `TabFrames.Add` makes something on the achievement window outside that row, and a frame its `Make` returns shows on the addon's own tabs only (the browsing history's arrows); `SelectionWatchers.Add` hears of each achievement selected or let go in the list of any achievement window; `PointsClicks.Add` takes a click on the points at the top of a window (the Data Manager); an entry's `MakeIn` makes one more button or frame for another achievement window; `RowParts.Add` adds a part to each achievement row when the row is made (the menu button); `RowModifiers.Add` takes a modifier click on a row after the core's own modifiers (Pop Out's); `AchievementMenu.Add` adds entries to the achievement's right-click menu, merged by `Order`; `TooltipObjectives.Add` puts an entry's own lines in place of the criteria under the tooltip's Objectives progress, for the achievements it handles; `DataManagerTabs.Add` adds a debug log to the Data Manager, one row per entry in its section on Retail in debug mode, opened read-only in the text window (the name keeps "tabs" from the Data Manager's old window); `IconClicks.Add` takes a modifier with the minimap icon's left click (`Modifier`, `Label`, `Run`), which `Icon.lua` runs and lists in the icon's tooltip (the event timeline's Shift click). A slot may have a host feature that reads its entries: the right-click menu hosts `AchievementMenu`, sets its opener with `SetOpener`, and the core opens it with `AchievementMenu.Open(caller, achievement)`, which does nothing while the menu is off or for an achievement the addon does not register. `Gui/SidePanels.lua` is the side-panel service the reward preview and the guide panel share.
- **The boundary:** the core names nothing a feature defines and a feature names nothing another defines (the `feature-boundary` lint rule); Tests are exempt.
- **The proofs:** the `features` suite (headless: two whole-addon boots, off and on, with every file's load watched; in game: the state the switches give, and the memory), the `feature-boundary` rule and `/kaftest matrix`.
- **Reward preview** (`Features/RewardPreview/`) is the first: the registration and `Start` (`RewardPreview.lua`), its public API and data fields (`Api.lua`), the entries' lookups (`Data.lua`), the window, a template made at start (`Window.xml`, `Window.lua`, `WindowMixin.lua`), the row icons, the menu entry, the settings and the help page.
- **Right-click menu** (`Features/RightClickMenu/`, docs/work/2026-11-09-right-click-menu) is the second: the registration and `Start` (`RightClickMenu.lua`), the menu with its own sections (`AchievementMenu.lua`, Wowhead, Go to and its parts, More), the row's menu button (`RowButton.xml`, `RowButton.lua`), the settings and the help page. The event reminder side button's menu is Event reminders' own (`Features/EventReminders/Menu/`).
- **Pop Out** (`Features/PopOut/`, docs/work/2026-11-09-pop-out) is the third: the registration and `Start` (`PopOut.lua`: the lifecycle log's first line and logout listener, the menu entry, the modifier entry), the snapping (`SnapFrame.xml`, `SnapFrameMixin.lua`), the windows (`AchievementPopout.lua`, `AchievementPopoutMixin.lua`, the template in `AchievementPopout.xml`), the menu entry, the modifier (`Modifier.lua`), the settings and the help page. Its restore of the last session's Pop Outs is its `AfterDataLoad`: the registry runs it for a started feature from `Features.DataLoaded()`, which `Data/Data.lua` calls once `addon.Data.Achievements` is filled. Its modifier row also shows with the core's modifiers in Keys and clicks, put there with `AddOptions`' `Into`, each place with a button to the other (Krowi_Options 2.1). EllesmereUI's skin of it is a part of that plugin in a file of its own (`Plugins/EllesmereUI/PopOut.lua`, `AddPart`), which the boundary rule gives to the feature.
- **Event reminders** (`Features/EventReminders/`, docs/work/2026-11-12-event-reminders) is the fourth: the registration, `Start` (the pop-ups' alert container, the listener for `PLAYER_ENTERING_WORLD` and Blizzard_Calendar, the side buttons on the world map, the Data Manager's log) and `AfterAchievementUI` (the side buttons on the achievement window) in `EventReminders.lua`; the event sources and their timers (`Data/`: `addon.EventReminders.EventData`, `EventScheduler`, `EventSchedules`, `EventObserver`, `CustomWidgetEventTimers`, `CustomWorldEventTimers`); the pop-ups (`AlertSystem.lua`, `AlertFrame/`), the side buttons (`SideButtonSystem.lua`, `SideButton/`) and their menu (`Menu/`, with Open Event Timeline in `OpenTimeline.lua`); the event timeline (`Timeline/`, docs/work/2026-12-05-event-timeline): its window, made at the first open and drawing the hours ahead of every event whose times KAF knows, from the fixed schedules, the scheduler, the soup's computed times and the core's calendar cache (`Timeline.lua`, `addon.EventReminders.Timeline`, `/kaftimeline`), and its button in the achievement window's header row (`Button.lua`, through `Slots.HeaderButtons`); the settings in two sections, Event reminders and Reminder events (`Options.lua`, the per-event toggles in `EventOptions.lua`, built `Late`) and a help page for each (`Help.lua`). The calendar cache and each event's next occurrence stay in the core (`Data/EventData.lua`), since the achievement tooltip's Not obtainable lines read them too; so do the event data tables and enums (`Api/EventDataApi.lua`). ElvUI, GW2_UI and EllesmereUI skin it through a part each (`Plugins/<Plugin>/EventReminders.lua`).
- **Data Manager** (`Features/DataManager/`, docs/work/2026-12-05-data-manager) is the fifth and the first without a switch: the registration and `AfterAchievementUI`, which sets the click on the header's points (`DataManager.lua`); the characters' list, its sort, the tooltip flags, Ignore and Delete in a module without frames that the headless `characters` suite models (`Characters.lua`); the export and import through the core's text window (`Transfer.lua`); its section under Achievement window, the characters drawn as a Krowi_Options `Table` element with Import above it and, on Retail in debug mode, a row per `DataManagerTabs` log (`Options.lua`); and its help page (`Help.lua`).
- **Transmog Sets** (`Features/TransmogSets/`, docs/work/2026-12-25-transmog-feature): the registration, `Start` and the check which sets the character can use (`TransmogSets.lua`), its data kind and `KrowiAF.AddTransmogSetData` (`Api.lua`; the table the data files fill stays in `Api/TransmogSetDataApi.lua`), the tooltip's lines (`Tooltip.lua`), the menu entry (`MenuEntry.lua`), the settings and the help page. Only Retail has the data.
- **Pet Battle Links** (`Features/PetBattleLinks/`, docs/work/2026-12-25-pet-battle-links): the registration and `Start` (`PetBattleLinks.lua`), its data kind and the `KrowiAF` functions that add links (`Api.lua`; the table the data files fill stays in `Api/PetBattleLinkDataApi.lua`), the menu entry Xu-Fu's Pet Guides (`MenuEntry.lua`), its switch and the help page.
- **Achievement guides** (`Features/AchievementGuides/`, docs/work/2026-12-25-guides-feature): the registration, `Start` and the step after the data load that asks the client for the NPC names (`AchievementGuides.lua`), its data kind and `KrowiAF.AddGuideData` (`Api.lua`; the table the data files fill and its builder `KrowiAF.Guide` stay in `Api/`), the steps as lines for every surface (`Steps.lua`, `addon.Gui.Guide`), their layout and the block under a selected row (`Content.lua`), the side panel (`Panel.lua`), the row icon (`RowIcon.lua`), the tooltip's section (`Tooltip.lua`), the menu entry (`MenuEntry.lua`), the settings and the help page. Only Retail has guides. Placing a waypoint is the core's (`Gui/Waypoint.lua`), as the event timeline does it too, so its setting stays usable while guides are off.
- **Achievement calendar** (`Features/AchievementCalendar/`, docs/work/2026-12-25-calendar-feature): the registration (`AchievementCalendar.lua`), the month it shows (`MonthCursor.lua`), its button and frame, made with the achievement window (`Button.lua`, `Frame/`, `DayButton/`, `SideFrame/`), the settings and the help page. A switch new in 109.0, `calendar.enabled`; the other keys are the ones the settings had. The achievements earned per date are the core's. ElvUI, GW2_UI and EllesmereUI skin it through a part each (`Plugins/<Plugin>/AchievementCalendar.lua`).
- **Browsing history** (`Features/BrowsingHistory/`, docs/work/2026-12-25-browsing-history-feature): the registration (`BrowsingHistory.lua`), the achievements selected this session (`Records.lua`), the back and forward arrows (`Buttons.lua`, `Buttons.xml`), the section with its switch and the two key bindings (`Options.lua`) and the help page. Its switch is the setting that always showed the arrows, `window.trackBrowsingHistory`, which also hides and shows made arrows at once. ElvUI, GW2_UI and EllesmereUI skin it through a part each (`Plugins/<Plugin>/BrowsingHistory.lua`).
- **World map button** (`Features/WorldMapButton/`, docs/work/2026-12-25-world-map-button-feature): the registration (`WorldMapButton.lua`), the button through Krowi_WorldMapButtons with its count, tooltip and click (`Button.lua`, `ButtonMixin.lua`, `Button.xml`), the settings, the help page and its Show me, a secure button that opens the map (`ShowMe.lua`). Its switch is the setting it always had, `worldMap.showIcon`, which also hides and shows a made button at once. Its rows join the core's section World map and minimap. The Selected Zone category it fills is the core's.
- **Modern window** (`Features/ModernWindow/`, docs/work/2026-12-28-modern-window): an achievement window in a frame of the addon's own, off by default and not for players yet. The registration and the minimap icon's Ctrl click (`ModernWindow.lua`), what it has open (`Window.lua`), its category list, which selects and folds as today's does and draws its own rows (`Categories.lua`), its achievement list (`Achievements.lua`), the start page in its place for a tab's Summary (`StartPage.lua`; `Gui/SummaryContents.lua` has the numbers for both windows), its tabs along the bottom edge, in the order and with the switches of the options (`Tabs.lua`), the buttons between the two windows (`Switching.lua`), the filter button, whose menu is the one of today's (`FilterButton.lua`; `Gui/WindowFrames/FilterButton/FilterButtonMenu.lua` holds it for both), the search box, whose results take the place of the achievements on the right (`Search.lua`; `Gui/AchievementSearch.lua` does the finding for both windows), the frame, made at its first opening (`Frame.lua`), and the switch, one row in the core's debug group that shows in debug mode only (`Options.lua`: `Into` with a `MapEntry`, no section and no help page). Its files load on Retail alone, by their own line in the `.toc`. It never loads Blizzard_AchievementUI and reads nothing of it but whether `AchievementFrame` exists and where it stands.

### `Api/`

The public API surface: the `KrowiAF` global, created in `Api/API.lua`; the enums; the data registration functions (`AchievementDataApi`, `CategoryDataApi`, ...); the fluent builders (`AchievementDataBuilder`, `CategoryDataBuilder`, `ZoneDataBuilder`, `BuildVersionDataBuilder`); and `PluginsApi`. `ApiDocumentation.lua` holds example data structures.

### `Gui/`

All UI code, split into `FilesModern.xml` (Retail) and `FilesClassic.xml` (Classic).

| File or folder | Role |
|---|---|
| `Gui.lua` | the tabs, the sub-frames, the reshaping of `AchievementFrame` |
| `Windows.lua` | what each achievement window has open: its tab and, per tab, the selected category and achievement and the categories folded open; its parts, and showing a category or an achievement in it (`addon.Windows`) |
| `FramesForClosing.lua` | Escape handling |
| `BlizzardOverrides.lua` | `addon.OverwriteFunctions`, `addon.LoadBlizzardApiChanges`, `addon.HookFunctions`: the FrameXML functions the addon replaces, the polyfills for removed API and the hooks on Blizzard's achievement frame, all run in boot phase 2 |
| `MovableFrames.lua` | `addon.MakeMovable`, `MakeWindowMovable`, `MakeWindowStatic` |
| `WindowFrames/` | AchievementsFrame, CategoriesFrame, FilterButton, Search, SummaryFrame, AchievementButton, ... |
| `AchievementTooltip/`, `FloatingAchievementTooltip/`, `Collections/` | one folder per feature |
| `Waypoint.lua` | places a map pin, super-tracked POI or TomTom waypoint by the Waypoint setting, for the achievement guides and the event timeline |

### `Data/`

Runtime data management.

| File or folder | Role |
|---|---|
| `TaskRunner.lua` | `addon.StartTasksGroups`, the frame-budgeted task-group runner, and `addon.GetFrameBudget`, how long the load may work in one frame; a task marked `CanPause` stops at `addon.PauseLoad()` when that is spent and goes on in the next frame |
| `Data.lua` | the central registry; runs the login load |
| `LoadDiagnostics.lua` | `addon.Data.LoadDiagnostics`, the collector every drop site in the data API reports to; each task group starts with a `SetSource` task so a report names its data file, and the summary prints in debug mode after login |
| `DataLoader.lua` | `addon.DataLoader`, one description per kind of data; queues the data chunks as task groups |
| `AchievementCache.lua` | `addon.BuildCacheAsync`, the coroutine that walks every achievement id after the data load, plus `ResetCache` and `OnAchievementEarned` |
| `Counts.lua` | `addon.Counts`, the one place that counts the categories: a count is kept per top-level category until something it depends on changed. Whoever changes something calls `AllChanged`, `FiltersChanged(filterTable)` or `category:MarkCountsDirty()`; whoever draws calls `Refresh(category)` |
| `Changes.lua` | `addon.Changes`, the signal that tells the window something it shows changed: whoever changes something calls `Fire(kind)` ("Earned", "Filters", "Order", "Lists", "Loaded", "Looks", "Summary"); a frame names the kinds it shows in `ChangeKinds`, calls `Listen(self)` in its OnLoad, is redrawn through its `OnChanged` after the kind's wait while visible, and asks `HasMissed(self)` when it shows |
| `TemporaryObtainable.lua` | resolves an achievement's temporary-obtainable records to Past/Current/Future |
| `EventData.lua` | the calendar cache, each event's next occurrence and the realm's UTC offset, which the achievement tooltip and Event reminders read |
| `TooltipData.lua` | tooltip data |
| `SpecialCategories.lua` | the special category matrix: Summary, Watch List, Excluded, ...; the Watch List's loading from `KrowiAF_Achievements.Watched` |
| `SpecialCategoryAchievements.lua` | `addon.WatchAchievement`, `ExcludeAchievement`, `IncludeAchievement`, ...: adding achievements to the special categories and building their mirrored sub-category trees |

The saved variables themselves are kept by their owners in `SavedVariables/` (load order, 3), which `Data/SavedData/` held before 2026-12-07.

The cache build, the special category trees, the task runner, the Blizzard overrides and the movable-window helpers lived in `Globals.lua` until 2026-09-19 (`docs/codebase-analysis.md`, THE UGLY §3).

### `Options/`

The option rows as tables in AceConfig's shape: `General.lua`, `Layout.lua`, `Profiles.lua`, `Plugins.lua`, `Credits.lua`; each row names its setting's key (`addon.Settings.Row`), and `Options.lua` is the addon's own options shell (it replaced Krowi_Util's `Options/Options.lua` with the settings store). The options window draws them (docs/work/2026-10-25-options-revamp). `Options.lua`'s `options.Registry` holds them by name for `KrowiAF_GetOptions` and the plugins; it replaced AceConfig's registry, and AceConfig itself is no longer loaded (docs/work/2026-11-25-leave-aceconfig). The headless `settings` suite (`Tests/README.md`) guards their keys, defaults and the move of the old settings.

`Window/` is the addon's side of the options window:
- `Map.lua`: the 22 feature sections in three groups, and where each AceConfig option shows in them.
- `Source.lua`: turns map entries into the window's rows and option objects: label, description, value, derived default, disabled and hidden, through the options' own get and set.
- `Model.lua`: what the `options` suite asks without drawing (coverage, round trip, fingerprint, defaults, changed lines, search, section reset).
- `Window.lua`: hands all of it to the `Krowi_Options` library (`Libs/`); holds the landing rule, the New marks, the Overview, `addon.Options.Open` and `/kaf`.
- `Stub.lua`: the one Settings > AddOns page, with the button that opens the window.
- `Changelog.lua`: generated at release by `.claude/tools/Build-ChangelogLua.ps1`, the Overview's copy of the changelog's top entry.

### `Libs/`

Vendored libraries: no Ace3 library of the addon's own; AceLocale comes with Krowi_Util, which and the other `Krowi_*` libraries use it for their own texts, KAF's own no longer (docs/work/2026-12-09-locale-one-file) (AceTimer, AceSerializer and AceEvent went in docs/work/2026-11-25-unused-ace, AceGUI and AceConfigDialog in docs/work/2026-11-25-leave-acegui, AceConfig and AceDBOptions in docs/work/2026-11-25-leave-aceconfig, AceDB in docs/work/2026-11-25-settings-store), LibStub, CallbackHandler, LibDataBroker, LibDBIcon, LibDeflate, LibSerialize, MetaLua, and the `Krowi_*` libraries. `Krowi_Menu`, `Krowi_ProgressBar`, `Krowi_WorldMapButtons`, `Krowi_Util`, `Krowi_PopupDialog` and `Krowi_Options` are git submodules pointing at `TheKrowi/*` repos, which is why fixes belong upstream, in `Krowi_Libraries`.

`Krowi_Options` (`Krowi_Options_2`) is the options window, addon-neutral and translated on its own CurseForge project; it was made here and became a library of its own in 2.0 (docs/work/2026-11-04-krowi-options-library). `WindowMixin.lua`/`WindowFrame.lua` hold the window: navigation, the page of rows, the help pane or its strip with tooltips, search, Defaults asked inside the window, the reload bar, resizing and the saved place. `RowMixins.lua`/`RowFrames.lua` hold one row type per element: check box, slider, dropdown, button, text box, key binding, note, heading, grid, tab list, link. Its frames are built in Lua, each list row hung on its list's frame as `frame.Row`.

## Data chunk execution

Data files declare bare tables and never call processing functions:

```lua
KrowiAF.AchievementData["11_01_00"] = {   -- key = EE_PP_SS (expansion, major, minor); "_S" suffix = Shared
    Ach(41234):Mount(),                    -- V2 fluent builder, Api/AchievementDataBuilder.lua
}
```

- `Data/DataLoader.lua` describes each kind of data once (`Kinds`: its name, its owner, the kinds it refers to, when it is needed, its processor function) and does the loading. A new kind of data is a new line there, or an `AddDataKind` call in the feature that alone reads it.
- `DataAddons/Loaders/PrepareEntries.lua` (loaded last) has it prepend the processor function at index 1 of each bare entry (e.g. `KrowiAF.AddEventData`).
- At login `QueueTasks` pushes each kind's groups into `TasksGroups`, a kind after the ones it refers to; the runner (`addon.StartTasksGroups`, `Data/TaskRunner.lua`) calls `entry[1](unpack(rest))`.
- For achievements it also inserts `{KrowiAF.SetAchievementPatch, major, minor, patch}` derived from the table key (first-party data files never write that line themselves), and `Ach()` entries resolve to `KrowiAF.AddAchievementData`, which constructs `addon.Objects.Achievement`.
- The task groups run at `PLAYER_LOGIN` (boot phase 3), yielding on a per-frame time budget. The category trees and Blizzard's own tab pause inside their task; a tab gets its `Categories` when its tree is whole.
- After the achievement walk the special lists fill as one more task group (`data.FillListsAfterWalk`, `Data/Data.lua`), whose last task says loaded (`docs/work/2026-12-27-data-load`).

Shared and client files write into the same `KrowiAF.AchievementData` table, so the same key in both would make the later file overwrite the earlier one's entries; that is why a Shared file adds `_S` to its keys. The suffix has no meaning at runtime: `DataLoader.lua` reads the patch from the first three parts of the key.

## Objects and obtainability

`Achievement` (`Objects/`) carries patch, faction, reward type, PvP/season flags, and a list of temporary-obtainable records; `Data/TemporaryObtainable.lua` resolves those to Past/Current/Future using season anchors registered via `KrowiAF.AddSeasonData`. Every `Obtainable()` form: `docs/obtainability.md`.

## External references

Grep the local clones of Blizzard's UI source first (`..\wow-ui-source\live`, `..\wow-ui-source\classic`, kept by the kit's `Update-UiSource.ps1`, `-Branch ptr2` and others on request) for FrameXML, secure templates and `Blizzard_APIDocumentationGenerated` (signatures and secret-value flags), and never run anything from them. The export can lag a live patch. The web rows are the fallback.

| Resource | URL |
|----------|-----|
| Warcraft Wiki (API reference) | https://warcraft.wiki.gg/wiki/Warcraft_Wiki |
| FrameXML browser — Retail | https://www.townlong-yak.com/framexml/live |
| FrameXML browser — Classic | https://www.townlong-yak.com/framexml/classic |
| WoW UI source (GitHub) — Retail | https://github.com/Gethe/wow-ui-source/tree/live/Interface/AddOns |
| GlobalStrings — Retail (enUS) | https://www.townlong-yak.com/framexml/live/Helix/GlobalStrings.lua |
| GlobalStrings — Classic (enUS) | https://www.townlong-yak.com/framexml/classic/Helix/GlobalStrings.lua |
| GlobalStrings — Retail (other locales) | https://www.townlong-yak.com/framexml/live/Helix/GlobalStrings.lua/`<LOCALE>` (e.g. `/FR`, `/DE`, `/ES`, `/PT`, `/RU`, `/CN`, `/TW`, `/KR`) |
| WoW UI bug tracker | https://github.com/Stanzilla/WoWUIBugs |
| wow.tools.local (local game DB) | http://localhost:5000 — API query reference: `.claude/skills/verify-achievement-data/API.md` |