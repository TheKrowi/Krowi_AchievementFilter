# Slice SV

## Entries

### SV-001 KrowiAF_DebugTable
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; created lazily at `Globals.lua:236-238`, `TaintDiagnostics.lua:153-157`, `Tests/Tests.lua:41-45`, `Tests/Pictures.lua:360-363`, `Tests/Pictures.lua:877-880`
- **Clients:** Retail, Classic (the `.toc` loads `Globals.lua`, `TaintDiagnostics.lua` and `Tests/Files.xml` on every client, `Krowi_AchievementFilter.toc:40,44,68`)
- **Shape:** account-wide debug and test store. Nothing in it is per character, except that some records name the character in a text field. It has no single creator: each writer creates its own branch.
  ```
  {
    Where = {                                   -- /kafwhere records, appended, never trimmed (Globals.lua:236-238)
      [n] = { Note: string?, Time: "YYYY-MM-DD HH:MM:SS", Build: string, Name, Realm (or "<secret>"),
              Class: classFile, ClassId: number, Faction: "Alliance"|"Horde"|"Neutral",
              MapId?, MapName?, ParentMapId?, CanSetUserWaypoint?, MapWidthYards?, MapHeightYards?, X?, Y? (percent, 1 decimal),
              Target = { Name, NpcId? }?, AreaPois = { {Id, Name, Description, X, Y, Atlas, LinkedMapId} } | "error: ..." }
    },                                          -- Globals.lua:199-234
    TaintDiagnostics = {
      Sessions = {                              -- newest last, at most 5 (TaintDiagnostics.lua:19,170-173)
        [n] = { StartedAt, Client = "<version>.<build>", Character = "<name>-<realm>",
                Addons = { "<name> (<version>)" },
                Baseline = { {Target, Key, TaintedBy} },
                Detections = { {WallClock, Zone, WorldMapShown, AchievementFrameShown, TooltipOwner, Target, Key, TaintedBy} },  -- max 30
                Errors = { {WallClock, ..., Message, Stack, Count} } }                                                         -- max 15
      }
    },
    Tests = {                                   -- Tests/Tests.lua:41-45
      LastRun = { Suite, Argument, Version, Build, Time, Passed, Failed, Skipped, Open, Lines, Notes, GameOnly, Screenshots,
                  Observations, MatrixStep },   -- Tests/Tests.lua:89-105
      Runs = { [suiteName] = <LastRun> },       -- Tests/Tests.lua:108-111
      History = { <LastRun>, ... },             -- last 10 outside a /kaftest run (Tests/Tests.lua:32,117-121)
      Matrix = { Pending = { Steps, Suites, Index, Restore, DebugSwitched, Started, Results, Character = "<name>-<realm>", Running? },
                 Last = { Time, Started, Version, Build, Steps, Suites, Passed, Failed, Skipped, Complete } },  -- Tests/Tests.lua:416-422,485-497
      RunOnLogin = string?,                     -- a suite name (Tests/Tests.lua:518-521)
      DebugSwitchedByRun = true?                -- Tests/Tests.lua:321
    },
    TestRequest = any?,                         -- legacy; dropped at every login (Tests/Tests.lua:540-542)
    Pictures = { <run record>, ... },           -- last 5 runs (Tests/Pictures.lua:18,877-885)
    PicturesRestore = { [settingKey] = value }?,-- the player's values while a picture run changed them (Tests/Pictures.lua:360-369)
    PicturesRestoreProfile = string?            -- options profile name those values belong to (Tests/Pictures.lua:363)
  }
  ```
- **Default:** nil until the first writer runs (`Globals.lua:236`, `TaintDiagnostics.lua:154`). With `advanced.taintDiagnostics` on, which is its default (`Settings/Declarations.lua:29`), a session record is written at every load (`TaintDiagnostics.lua:184-191`). Every player therefore gets this table.
- **Lifetime:** saved (`KrowiAF_DebugTable`, account)
- **Writers:**
  - `/kafwhere` (`Globals.lua:192-246`)
  - `StartSession`, `Report`, `RecordError` (`TaintDiagnostics.lua:153-174,38-59,102-128`)
  - Tests `Report` (`Tests/Tests.lua:89-121`), `StartRun` (`Tests/Tests.lua:321`), `StartMatrix`, `DropMatrix` and `RunMatrixStep` (`Tests/Tests.lua:397-503`), `/kaftest login` (`Tests/Tests.lua:516-524`), the login handler (`Tests/Tests.lua:540-555`)
  - `SetForRun`, `RestoreOptions` and `SaveRun` (`Tests/Pictures.lua:360-369,840-866,877-885`)
- **Readers:**
  - `taintProbe.HasData` (`TaintDiagnostics.lua:204-207`) and `ExportTaintDiagnostics` (`Options/General.lua:207-212`)
  - The Tests login handler (`Tests/Tests.lua:540-562`), `RunMatrixStep` (`Tests/Tests.lua:453-503`), `StartMatrix` (`Tests/Tests.lua:399`), `RunEntries` (`Tests/Tests.lua:261`)
  - `RestoreOptions` (`Tests/Pictures.lua:841-859`)
  - Not found in game: `Where`, `Pictures`, `Tests.Runs`, `Tests.History`, `Tests.Matrix.Last`
- **Flags:** LEAK (saved data the addon never reads: `Where` grows without a cap, plus `Pictures`, `Tests.Runs`, `Tests.History` and `Tests.Matrix.Last`. Hypothesis: they are written for the maintainer's out-of-game tools, which `Globals.lua:155-158`, `Tests/Tests.lua:19-21,106` and `Tests/Pictures.lua:9` name.) ; LEAK (the taint diagnostics, on by default, save loaded-addon lists, character names, error messages and stacks of every session into every player's file. The only in-game reader is the export button.)
- **Notes:**
  - `KrowiAF_SavedData.DebugTable` was an older home of this data. Migration 1 deletes it (`Settings/Migrations.lua:69-70,78`).
  - `TaintDiagnostics` writes `Character` as `"<name>-<realm>"` (`TaintDiagnostics.lua:163`), a third character-key format next to the GUID and `"<name> - <realm>"` (see SV-002, SV-004).

### SV-002 KrowiAF_Settings
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; produced by `migrations.Load` (`Settings/Migrations.lua:383-399`); loaded and maintained by the settings store (`Settings/Store.lua:540-560`)
- **Clients:** Retail, Classic (`Settings/Files.xml` is in the `.toc` for every client, `Krowi_AchievementFilter.toc:31`)
- **Shape:** the settings store: every option, the filter menu, the search toggles and the profile choices. It stores only values that differ from their declared default (`Settings/Store.lua:7,185-198,243-274,361-373`). It has three scopes:
  - account: `Account`
  - options profile: `Options.Profiles[name]`
  - filter profile: `Filters.Profiles[name]`

  A character picks a profile per system through `ProfileOf`, keyed by `"<UnitName> - <GetRealmName>"` (`Settings/Store.lua:542,550`); a character on "Default" has no `ProfileOf` entry (`Settings/Store.lua:459`).
  ```
  {
    Version = 3,                     -- migrations run; absent = 0 (Settings/Migrations.lua:4,249,347); today's top is 3 (Settings/Migrations.lua:329-333)
    MigrationFailed = {              -- only while a migration fails
      AddonVersion = "107.1",        -- addon.Metadata.Version at the failure (Settings/Migrations.lua:238,255,343)
      Error = string?,               -- with stack (Settings/Migrations.lua:37-39)
      Step = number?,                -- absent means migration 1 (Settings/Migrations.lua:337-338,343)
      Paths = { <record> }?,         -- migration 1's failing records {Section, Profile, Path, System, Character, Variable} (Settings/Check.lua:133-157)
      Touched = { ["account:<key>" | "options:<profile>:<key>" | "options:<profile>:*" | "filters:<profile>:filters" | "profileOf:<system>:<character>"] = true },  -- Settings/Store.lua:103-117
      LegionMerged = boolean,        -- Settings/Migrations.lua:211,238,256
      Character = "<name> - <realm>" -- the character of the first run (Settings/Migrations.lua:169-170,238,256)
    }?,
    Account = { ["advanced.debugInfo"] = true, ... },   -- the six Scope="account" keys (Settings/Declarations.lua:25-30)
    Options = {
      Profiles = {
        ["Default"] = {
          ["window.movable"] = false,                   -- value keys (Settings/Declarations.lua:11-115; features via Features.lua:143-156; plugins)
          ["tabs.show"] = { ["Krowi_AchievementFilter"] = { ["Expansions"] = false } },        -- map, Depth 2 (Settings/Declarations.lua:118)
          ["tabs.order"] = { [addonName] = { [tabName] = <index into KrowiAF_SavedData.Tabs> } }, -- Settings/Declarations.lua:119
          ["categories.shownOnTab"] = { ["WatchList"] = { [3] = false } },                     -- [category][tab index] (Options/Layout.lua:267-268)
          ["eventReminders.worldEvents"] = { [5175] = true },                                  -- map, Depth 1 (Features/EventReminders/Options.lua:76-78)
          ["minimap.icon"] = { hide = false, minimapPos = 220 },                               -- object diff; LibDBIcon writes into it (Settings/Declarations.lua:126)
          ["tooltips.points.sortPriority"] = { [1] = 2 }, ["tooltips.points.sortReverse"] = { [1] = false },  -- object diffs
          ["popOut.enabled"] = false,                   -- a feature's switch (Features.lua:88-89)
        }
      },
      ProfileOf = { ["Krowi - Frostmane"] = "Alt profile" }
    },
    Filters = {
      Profiles = {
        ["Default"] = {
          filters = { <diff of the filter tree from Filters.lua:6-91> },   -- object, System "filters" (Filters.lua:51)
          search  = { SearchIds = true, ... }                               -- object, System "filters" (SearchOptions.lua:6-17)
        }
      },
      ProfileOf = { ["<name> - <realm>"] = "<profile>" }
    }
  }
  ```
- **Default:** `{}` when absent after the migrations (`Settings/Migrations.lua:396`). `Store.Load` then creates `Account`, `Options` and `Filters`, each with `Profiles` and `ProfileOf`, plus an empty table for the logging-in character's current profile in each system (`Settings/Store.lua:543-553`). On a first install, migration 1 builds `{Account={}, Options={Profiles={},ProfileOf={}}, Filters={...}}` and sets `Version` (`Settings/Migrations.lua:109-111,248-251`).
- **Lifetime:** saved (`KrowiAF_Settings`, account; options and filters per named profile, chosen per `"<name> - <realm>"`). Objects are live tables, written back as diffs at `PLAYER_LOGOUT` (`Settings/Store.lua:533-536,556-560`).
- **Writers:**
  - `migrations.Run` and its steps (`Settings/Migrations.lua:206-262,270-292,301-324,339-351`); `migrations.Load` assigns the global (`Settings/Migrations.lua:396`)
  - Store: `Set` (`Settings/Store.lua:185-198`), `SetEntry` (`:243-274`), `RemoveEntries` (`:289-301`), `Flush`/`Save` (`:361-373,533-536`), `SetProfile` (`:453-463`), `CopyProfile` (`:466-479`), `DeleteProfile` (`:482-499`), `ResetProfile` (`:502-510`), `Touch` (`:106-117`)
  - Callers: 73 `addon.Settings.Set(` sites and 16 `SetEntry(` sites across the shipped tree. The profile operations are called only from `Options/Profiles.lua:18-28`.
- **Readers:**
  - The store: `Get` (`Settings/Store.lua:173-182`), `GetEntry` (`:228-235`), `Entries` (`:305-327`), `GetObject` (`:333-358`), `Profiles` and `CurrentProfile` (`:438-450`)
  - Callers: 319 `Settings.Get(`, 36 `GetEntry(`, 8 `Entries(` and 50 `GetObject(` sites
  - `migrations.Run` reads `Version` and `MigrationFailed` (`Settings/Migrations.lua:207-208,215,367-370`); `Store.Load` reads `MigrationFailed.Touched` (`Settings/Store.lua:555`)
- **Flags:** DUPLICATE (while migration 1 is failing or waiting, the same values sit in the old `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions`, which are kept: `Settings/Migrations.lua:216-228,255-261`; see SV-003, SV-005, SV-006) ; DUPLICATE (the search toggles are copied into every filter profile's `search` at migration, `Settings/Check.lua:94-101,145-147,187-188`, from one old `SearchOptions.profiles.Default`)
- **Notes:**
  - `"<name> - <realm>"` uses `GetRealmName()` (`Settings/Store.lua:542`, `Settings/Migrations.lua:387`), which is not the GUID key of SV-004 or SV-007. A renamed or transferred character loses its profile choice. Per code: `ProfileOf` lookup by the new name falls back to "Default" (`Settings/Store.lua:550`).
  - The two profile systems are independent: a character has an options profile and a filter profile (`Settings/Store.lua:11,545-553`).
  - `Store.Load` creates the current profile's table every load, so an empty `Profiles.Default = {}` exists for every account (`Settings/Store.lua:551`).
  - An object is saved only if it was built this session (`Settings/Store.lua:361-364`). Its stored diff is replaced by `Diff(object, default)`, which can be nil and then removes the key (`:366`).
  - `filters.SortBy.Criteria` defaults to the localised `addon.L["Default"]` (`Filters.lua:36`), so the saved diff depends on the client language.
  - Migration 1 rewrites `eventReminders.worldEvents[5175]` as `true` even when that equals the default (`Settings/Migrations.lua:63`), and raw `check.Move` writes bypass the store's default-pruning (`Settings/Check.lua:201-206`).
- **See also:** SET-171

### SV-003 KrowiAF_Options
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only in `Settings/Migrations.lua:384-385,115` and `Settings/Check.lua:88,122`; assigned back at `Settings/Migrations.lua:397`
- **Clients:** Retail, Classic
- **Shape:** the legacy AceDB options database, read only, from before the settings store; no current code writes it. The shape below is as the migration reads it.
  ```
  {
    profileKeys = { ["<name> - <realm>"] = "<profile name>" },      -- Settings/Check.lua:88,148-150
    profiles = {
      ["Default"] = {                                              -- old option paths, e.g. Window = { Movable = false }, EventReminders = { WorldEvents = { [5177] = false } },
        ...                                                        -- Tabs = { [addon] = { [tab] = { Show = true, Order = 4 } } }, Minimap = { hide = false }
      }
    },
    <any other key, e.g. AceDB global/char>                        -- counted as "unread" leaves, each a failing record (Settings/Check.lua:102-122)
  }
  ```
- **Default:** nil on installs that never had it.
- **Lifetime:** saved (`KrowiAF_Options`, account; per AceDB profile). Set to nil once migration 1 passes with clearing on (`Settings/Migrations.lua:130-131,251,197,397`).
- **Writers:** `migrations.Load` reassigns it from `sv.Options`: unchanged, or nil after `Clear` (`Settings/Migrations.lua:397`). No other writer was found.
- **Readers:** `ReadOld` copies `profiles` (`Settings/Migrations.lua:114-118`); `check.Old` reads `profileKeys` and walks the rest for unread leaves (`Settings/Check.lua:81-130`).
- **Flags:** DUPLICATE (of SV-002 `Options` while migration 1 has not passed) ; LEAK (while migration 1 fails or waits, the table is kept but nothing reads it except the retry at the next addon version, `Settings/Migrations.lua:216-228`)
- **Notes:**
  - Old value paths with no row in `Renames` ("no-row") are not carried and do not fail; they are logged and lost at the clear (`Settings/Check.lua:169-198,225-228`).
  - Account-scope keys are carried only from the profile of the character that logs in first after the update. The same keys in other profiles are not carried ("account") (`Settings/Renames.lua:193`, `Settings/Check.lua:192-195`).
  - The Legion Assault merge runs on a copy, never on this table (`Settings/Migrations.lua:115-116`).

### SV-004 KrowiAF_SavedData
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; first created at `Api/TabDataApi.lua:166` (during `KrowiAF.InjectTabDataDynamicOptions`, `Krowi_AchievementFilter.lua:32`) and `BrowsingHistory.lua:10`
- **Clients:** Retail, Classic. `EventObservations` is written on Retail only (`Features/EventReminders/Data/EventObserver.lua:239`).
- **Shape:** account-wide addon state. Per-character data inside it is keyed by player GUID (`CharacterList`).
  ```
  {
    Tabs = { [i] = { AddonName = "Blizzard_AchievementUI", Name = "Achievements", BindingName = "TOGGLEACHIEVEMENT" } },  -- Api/TabDataApi.lua:31
    TabKeys = { [i] = "Blizzard - Achievements" },       -- localised display text, parallel to Tabs (Api/TabDataApi.lua:32)
    FirstTimeSetUp = { AchievementTabsSwitched = true, YBindingPending = true? },     -- Gui/Gui.lua:392-397,435
    RememberLastPosition = {
      AchievementWindow = { X = 96, Y = -116, Point = nil },  -- Gui/Gui.lua:14-18; MovableFrames.lua:52-56 writes {X, Y, Point}
      Calendar = { X = 150, Y = -80 },                       -- Gui/AchievementCalendar/Frame/FrameMixin.lua:275-279
      TextFrame = { X = 0, Y = 0, Point = "CENTER" },        -- Gui/TextFrame/TextFrameMixin.lua:54-59
      DataManager = {...}                                    -- legacy, dropped by migration 2
    },
    ExcludedAchievements = { [achievementId] = true }?,      -- nil when empty (Objects/Achievement.lua:145-149; Data/SpecialCategoryAchievements.lua:244-249)
    CharacterList = {
      ["Player-1084-0A1B2C3D"] = {
        Name = "Krowi", Realm = "Frostmane",                 -- UnitFullName (Data/SavedData/CharacterData.lua:14-15)
        Class = "DRUID",                                     -- class file (CharacterData.lua:16)
        Faction = 1|2|nil,                                   -- KrowiAF.Enum.Faction (Alliance 1, Horde 2; Api/AchievementDataApi.lua:4-7); nil for Neutral
        Points = 12345,                                      -- -1 new; reset to 0 and summed at each cache walk (Data/AchievementCache.lua:222-223,65-67)
        Ignore = true?,                                      -- Features/DataManager/Characters.lua:103-121
        ExcludeFromHeaderTooltip = true?, ExcludeFromEarnedByAchievementTooltip = true?, ExcludeFromMostProgressAchievementTooltip = true?  -- Characters.lua:12-16,89-98
      }
    },
    ActiveEventPopUpsShown = { [eventId] = endTime|9999999999 },          -- Features/EventReminders/AlertSystem.lua:459,464-475,731,739
    ActiveEventChatMessagesShown = { [eventId] = endTime|9999999999 },    -- AlertSystem.lua:491-504,732,745
    UpcomingCalendarEventPopUpsShown = { [eventId] = startTime },         -- AlertSystem.lua:540-551,761,771
    UpcomingCalendarEventChatMessagesShown = { [eventId] = startTime },   -- AlertSystem.lua:560-572,762,780
    EventObservations = {                                                 -- Features/EventReminders/Data/EventObserver.lua:34-40,74-83
      [regionId] = { [familyKey] = { Seen = { {Start = epoch, Id = areaPoiId, Name = string?} },  -- max 64 (EventObserver.lua:15,181-185)
                                     Anchor = epoch?, RotationAnchor = epoch?, Definition = any? } }   -- EventObserver.lua:146
    },
    AchievementPopouts = { [achievementId] = { Point, RelativePoint, X, Y, Width?, SnappedParentId? } },  -- Features/PopOut/AchievementPopout.lua:62-65,127-131,184-193,233-245
    LastPopoutPosition = { Point, RelativePoint, X, Y, AchievementId },   -- AchievementPopout.lua:253-259
    PopoutLifecycleLog = { "YYYY-MM-DD HH:MM:SS <event> <state>" },       -- max 40 (AchievementPopout.lua:26-37)
    PopoutHideDebug = { [achievementId] = "<debugstack>" },               -- AchievementPopout.lua:220-222
    OptionsWindow = {                                                     -- Options/Window/Window.lua:15-20
      Seen = { [sectionId] = "107.1" },                                   -- Options/Window/Window.lua:123
      LastSection = "general",                                            -- Libs/Krowi_Options/WindowPage.lua:155
      Window = { Point = {p, rp, x, y}, Size = {w, h}, PaneCollapsed, SearchAll, SearchBroad, WideView, Changed = time() }  -- Libs/Krowi_Options/Krowi_Options.lua:66-71,229-287
    },
    -- legacy keys only migration 1 touches:
    Build, Version, Fixes = { MergeLegionAssaultToggles = true }, Verifications = { AchievementsData = true },   -- Settings/Migrations.lua:90-104,130-134,211
    AlertSystem, CalendarEventsCache, CalendarEventsCacheTest, DFHashVerify, VerifyHash, ElvUISkin, GW2_UISkin,
    FeaturesTutorial, WatchedAchievements, ActiveEvents, DebugTable, BrowsingHistory                             -- Settings/Migrations.lua:69-78; BrowsingHistory.lua:11
  }
  ```
- **Default:** nil on first install; `{}` with `TabKeys = {}` and `Tabs = {}` at `ADDON_LOADED` (`Api/TabDataApi.lua:166-168`); `CharacterList = {}` at the saved-data load (`Data/SavedData/CharacterData.lua:6-8`, `Krowi_AchievementFilter.lua:41`). Every other key is created by its first writer.
- **Lifetime:** saved (`KrowiAF_SavedData`, account; `CharacterList` per GUID; `EventObservations` per region; `RememberLastPosition`, `AchievementPopouts` and `OptionsWindow` account-wide)
- **Writers:**
  - `RegisterTabDataOptions` and `GetIndexOrInsertTab` (`Api/TabDataApi.lua:23-36,160-183`)
  - `AssignProperTabsOrder` (`Gui/Gui.lua:337-345`), `TabsOrderGetActiveKeys` (`Gui/Gui.lua:385-402`), `MoveYToMicroButtonTab` (`Gui/Gui.lua:423-436`), `ResetAchievementWindowPosition` (`Gui/Gui.lua:13-20`), `SetFrameToLastPosition` (`Gui/Gui.lua:448`)
  - `MakeMovable` OnMouseUp (`Gui/MovableFrames.lua:45-58`); `ResetPosition` of the calendar (`Gui/AchievementCalendar/Frame/FrameMixin.lua:274-281`) and the text frame (`Gui/TextFrame/TextFrameMixin.lua:53-61`)
  - `achievement:Exclude` and `Include` (`Objects/Achievement.lua:137-149`); the Excluded clean-ups (`Data/SpecialCategories.lua:15`, `Data/SpecialCategoryAchievements.lua:248`, `Options/Layout.lua:207,217`)
  - `CharacterData.Load`, `Upsert`, `AddPoints` and `Delete` (`Data/SavedData/CharacterData.lua:6-28`); `BuildCacheAsync` (`Data/AchievementCache.lua:222-223`)
  - Data Manager: `SetShown` and `SetIgnored` (`Features/DataManager/Characters.lua:89-122`), `ImportCharacter` (`Features/DataManager/Transfer.lua:109-116`)
  - Event reminders (`Features/EventReminders/AlertSystem.lua:464-475,491-504,540-551,560-572,626-639,731-747,761-783`); `EventObserver` (`Features/EventReminders/Data/EventObserver.lua:34-40,74-83,146,176-185`)
  - Pop Out (`Features/PopOut/AchievementPopout.lua:26-37,62-65,127-131,184-193,220-259,297-316`)
  - Options window `Saved` (`Options/Window/Window.lua:15-20,123`), Krowi_Options `SetShared` and `WriteShared` (`Libs/Krowi_Options/Krowi_Options.lua:271-287`), `LastSection` (`Libs/Krowi_Options/WindowPage.lua:155`)
  - `BrowsingHistory:Load` (`BrowsingHistory.lua:10-11`)
  - Migrations 1 and 2 (`Settings/Migrations.lua:74-107,130-135,286-290`)
- **Readers:**
  - Tabs and TabKeys: `Api/API.lua:44`, `Api/TabDataApi.lua:25,90,104`, `Globals.lua:291-298`, `Gui/Gui.lua:364-371,387,401,409`, `Icon.lua:20`, `Options/General.lua:50`, `Options/Layout.lua:1065-1066`, `Options/Window/Help/ShowMe.lua:177`, `Options/Window/Source.lua:405`, `Tests/Timeline.lua:1044`
  - FirstTimeSetUp: `Gui/Gui.lua:394,407,424-425`
  - RememberLastPosition: `Gui/Gui.lua:449-456`
  - ExcludedAchievements: `Data/SpecialCategories.lua:26`, `Data/SpecialCategoryAchievements.lua:244-245`, `Options/Layout.lua:210-211`, `Objects/Achievement.lua:139`
  - CharacterList: `Data/AchievementCache.lua:72`, `Data/SavedData/AchievementData.lua:71,79`, `Features/DataManager/Characters.lua:51,90,104`, `Features/DataManager/Options.lua:63-65`, `Features/DataManager/Transfer.lua:37,104,205`, `Gui/AchievementTooltip/BlizzardDefault.lua:50,55`, `Gui/AchievementTooltip/MostProgress.lua:90,125`, `Gui/WindowFrames/AchievementFrameHeader.lua:36,233`
  - Event reminders: `Features/EventReminders/AlertSystem.lua:464-472,491-492,540,560`
  - EventObservations: `Features/EventReminders/Data/EventObserver.lua:229-235,299-301`
  - Pop Out: `Features/PopOut/AchievementPopout.lua:10,127,142,155,200,273-326`
  - OptionsWindow: `Options/Window/Window.lua:37,51`, `Libs/Krowi_Options/Krowi_Options.lua:229-238,258-268`
  - Migration 1 (`Settings/Migrations.lua:75-106,210-211`)
- **Flags:** LEAK (session state saved: the four event `*Shown` tables are replaced with `{}` at every login or reload once the reminders' delay has passed, `Features/EventReminders/EventReminders.lua:26-45`, `AlertSystem.lua:731-732,761-762`; their saved copies are read across sessions only in the cases in Notes) ; LEAK (saved, never read: `PopoutHideDebug`, with no cap and no reader, `Features/PopOut/AchievementPopout.lua:221-222`) ; LEAK (saved, never read in game: `PopoutLifecycleLog`, whose comment calls it a forensic log, `AchievementPopout.lua:7-8`) ; LEAK (`RememberLastPosition.TextFrame` only ever holds the reset constant, because the text frame has no `window.rememberPosition.textFrame` setting and so its drag never saves, `Gui/MovableFrames.lua:47-50`, `Gui/TextFrame/TextFrameMixin.lua:16,53-61`) ; LEAK (`Tabs` and `TabKeys` rows of addons no longer loaded stay when the current options profile has no saved `tabs.order` entry for them; see Notes) ; DUPLICATE (of `Tabs[i]`: `TabKeys[i]` is its display string, `Api/TabDataApi.lua:31-33`) ; DUPLICATE (of SV-002 `ProfileOf` keys: character identity is stored here by GUID with `Name` and `Realm`, and there as `"<name> - <realm>"`, `Settings/Store.lua:542`) ; UNCLEAR (Hypothesis: `Tabs[i].BindingName` is a cache of the tab's registration data; it is read only for the Y-key move, `Gui/Gui.lua:409`, and never updated after insert, `Api/TabDataApi.lua:30-34`)
- **Notes:**
  - **Event `*Shown` tables, cross-session reads.** These four keys are created only in `ShowActiveEventsOnPlayerEnteringWorld` and `ShowUpcomingCalendarEventsOnPlayerEnteringWorld`. Those run on login or reload after `eventReminders.onLoginDelay` or `onLoginUpcomingDelay`, and only with the reminders (and, for upcoming, the upcoming toggle) on (`Features/EventReminders/EventReminders.lua:34-45`, `AlertSystem.lua:726-732,756-762`). The refresh ticker reads them through `ShowActiveEvents`, `ShowUpcomingCalendarEvents` and `ForgetEndedReminders` (`AlertSystem.lua:663-688`). Besides the login path, the side buttons start that ticker whenever their anchor window (the achievement window or the world map) shows (`Features/EventReminders/SideButtonSystem.lua:107-113,145-149`, `AlertSystem.lua:698-712`). Per code, a ticker that runs before the login reset reads the previous session's saved tables, or indexes nil when they never existed. The same holds when the upcoming toggle is turned on mid-session (`AlertSystem.lua:540,578`). Neither path was tested.
  - **Tab rows outlive their addon.** `AssignProperTabsOrder` walks only the addons that `addon.Settings.Entries("tabs.order")` lists. That is every default registered this session plus every saved entry of the current options profile (`Gui/Gui.lua:328`, `Settings/Store.lua:305-317`). A tab addon not loaded this session has no registered default, so its `Tabs` and `TabKeys` rows are removed only when the current profile saved a non-default order for it (`Gui/Gui.lua:337-345`). `tremove` shifts every later index. The index-valued settings `window.microButtonTab` and `window.tabPriority.tab` (`Settings/Declarations.lua:104,111`) and other profiles' `tabs.order` entries are not shifted with it. `Globals.lua:291-297` repairs only `microButtonTab > #Tabs`.
  - `TabKeys` texts are localised once, when the tab is first inserted (`Api/TabDataApi.lua:32`), and are never refreshed.
  - **Name and realm from a GUID.** Migration 1 and the Data Manager import fill a missing `Name` and `Realm` from the GUID. For `"Player-<server id>-<hex id>"`, the captures are `"Player"`, `<server id>` and `<hex id>`. `Realm` therefore becomes the numeric server id and `Name` the hex player id, not the real names (`Settings/Migrations.lua:83-85`, `Features/DataManager/Transfer.lua:113-115`).
  - `CharacterList[guid].Realm` comes from `UnitFullName` (`Data/SavedData/CharacterData.lua:15`) and `ProfileOf` keys from `GetRealmName` (`Settings/Store.lua:542`). Whether the two spell a realm differently (spaces) is not verified here.
  - The Pop Out tables are account-wide, but `popOut.persistAcrossSessions`, `popOut.rememberSize` and `popOut.rememberLastPosition` are profile settings (`Features/PopOut/AchievementPopout.lua:50-60`). Saved pop-outs reopen on any character whose profile has persistence on (`AchievementPopout.lua:267-292`).
  - `RememberLastPosition` is account-wide while its toggles are per options profile, as the code's own comment says (`Options/Layout.lua:342-345`). `SetFrameToLastPosition` uses the saved place whether the toggle is on or not (`Gui/Gui.lua:443-457`).
  - `MapVerifier` calls `SetFrameToLastPosition(self, "MapVerifier")` (`Gui/MapVerifier/MapVerifierMixin.lua:1257`), but no writer of `RememberLastPosition.MapVerifier` was found. Its `ResetPosition` writes nothing (`MapVerifierMixin.lua:1267-1270`).
  - `KrowiAF_SavedData.OptionsWindow.Window` is written whole into every Krowi addon's own table on each change; the newest `Changed` wins (`Libs/Krowi_Options/Krowi_Options.lua:255-287`). It is a DUPLICATE across addons by design.

### SV-005 KrowiAF_Filters
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only at `Settings/Migrations.lua:384-385` and `Settings/Check.lua:89-90,123`; assigned back at `Settings/Migrations.lua:397`
- **Clients:** Retail, Classic
- **Shape:** the legacy AceDB filters database, read only.
  ```
  { profileKeys = { ["<name> - <realm>"] = "<profile>" },
    profiles = { ["Default"] = { EarnedBy = "Account", Faction = {...}, Tabs = { [tabName] = {...} }, CurrentZone = {...},
                                 Ignore = true?, Refresh = true?, ... } },          -- filter tree of Filters.lua:6-91
    <other keys: unread, failing> }
  ```
- **Default:** nil on installs that never had it.
- **Lifetime:** saved (`KrowiAF_Filters`, account; per AceDB profile). Nil once migration 1 passes with clearing on (`Settings/Migrations.lua:131`).
- **Writers:** `migrations.Load` reassigns it (`Settings/Migrations.lua:397`).
- **Readers:** `check.Old` and `check.Records`. Each profile's leaves move verbatim under `Filters.Profiles[name].filters.<old path>` (`Settings/Check.lua:89-90,140-144,187-188`).
- **Flags:** DUPLICATE (of SV-002 `Filters.Profiles[*].filters` while migration 1 has not passed) ; LEAK (the working flags `Ignore` and `Refresh` were written onto the live tables and saved, `Settings/Migrations.lua:294-298`; migration 3 drops them from the new store, not from this table)
- **Notes:** A filter-profile choice of `"Default"` is not written to `ProfileOf` (`Settings/Check.lua:204`).

### SV-006 KrowiAF_SearchOptions
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only at `Settings/Check.lua:91,124-129`; assigned back at `Settings/Migrations.lua:397`
- **Clients:** Retail, Classic
- **Shape:** the legacy AceDB search toggles, read only.
  ```
  { profileKeys = { ["<name> - <realm>"] = "Default" },
    profiles = { Default = { SearchIds = false, SearchNames = true, SearchDescriptions = true, SearchCriteria = false, SearchRewards = false } } }
  ```
- **Default:** nil on installs that never had it.
- **Lifetime:** saved (`KrowiAF_SearchOptions`, account). Only `profiles.Default` is read (`Settings/Check.lua:91`). Nil once migration 1 passes (`Settings/Migrations.lua:131`).
- **Writers:** `migrations.Load` (`Settings/Migrations.lua:397`)
- **Readers:** `check.Old` and `check.Records` copy `profiles.Default`'s leaves into every old filter profile, or into "Default" when there is none (`Settings/Check.lua:94-101,145-147`).
- **Flags:** DUPLICATE (of SV-002 `Filters.Profiles[*].search` while migration 1 has not passed)
- **Notes:**
  - Any other search profile, and any `profileKeys` value other than "Default", is an "unread" leaf. Every such leaf is a failing record (`Settings/Check.lua:124-129`).
  - The search toggles followed no profile before; now they follow the filter profile (`SearchOptions.lua:16-17`).

### SV-007 KrowiAF_Achievements
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; created at `Data/SavedData/AchievementData.lua:18-24`
- **Clients:** Retail, Classic
- **Shape:** per-achievement completion and progress for every character the account logged in with (or imported), keyed by player GUID.
  ```
  {
    Completed = {
      [5313] = {
        FirstCompletedOn = 1700000000,          -- noon local time of the earliest earn date seen (Data/SavedData/AchievementData.lua:26-43)
        EarnedBy = { ["Player-1084-0A1B2C3D"] = 1700000000 }   -- absent for account-wide achievements; {} when only others earned it (Data/SavedData/AchievementData.lua:56-68)
      }
    },
    NotCompleted = {
      [5313] = { ["Player-..."] = { [criteriaIndex] = number|boolean } }   -- quantity when reqQuantity > 1, else completed flag (Data/AchievementCache.lua:39-42)
    },
    LastCompleted = { ["Player-..."] = { achievementId, ... } },           -- at most summary.numAchievements (Data/SavedData/AchievementData.lua:150-193)
    Watched = { [achievementId] = { AccountWide = true?, ["Player-..."] = true? } }   -- Data/SavedData/AchievementData.lua:225-253
  }
  ```
- **Default:** `{Completed={}, NotCompleted={}, LastCompleted={}, Watched={}}` (`Data/SavedData/AchievementData.lua:19-23`), at `ADDON_LOADED` (`Krowi_AchievementFilter.lua:41`)
- **Lifetime:** saved (`KrowiAF_Achievements`, account; character parts keyed by GUID). The logged-in character's parts are rewritten on every cache walk: the login load and re-walks from the Data Manager (`Data/AchievementCache.lua:202-239`, `Features/DataManager/Characters.lua:118-121`), and per earn (`Data/AchievementCache.lua:267-275`).
- **Writers:**
  - `SetEarnedBy`, `SetNotEarnedBy` and `SetCriteriaProgress` (`Data/SavedData/AchievementData.lua:56-83`), called from `Data/AchievementCache.lua:38-41,64` and `Features/DataManager/Transfer.lua:123-134`
  - `ClearCompletedForCharacter`, `ClearNotCompletedForCharacter` and `DeleteForCharacter` (`Data/SavedData/AchievementData.lua:128-148`), from `Features/DataManager/Characters.lua:111,135`
  - `RefreshLastCompleted` (`Data/SavedData/AchievementData.lua:185-193`), from `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:346`
  - `SetWatched` and `CopyAccountWideToCharacter` (`Data/SavedData/AchievementData.lua:214-253`); the Watched clean-up in `LoadAchievements` (`Data/SavedData/AchievementData.lua:261-281`)
  - Migration 1 (`Settings/Migrations.lua:90-106`)
- **Readers:**
  - `IsEarnedByCharacter`, `GetEarnedByCharacter` and `GetEarnedByCharacterWithinDateRange` (`Data/SavedData/AchievementData.lua:89-126`)
  - `GatherCharacter` (`Features/DataManager/Transfer.lua:14-41`)
  - `Gui/AchievementTooltip/MostProgress.lua:22-25,42-45`, `Gui/AchievementTooltip/OtherFaction.lua:16`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:342,353`
  - `LoadWatchedAchievements` and `ReloadWatchedAchievements` (`Data/SavedData/AchievementData.lua:283-303`)
- **Flags:** LEAK (session cache saved: `LastCompleted` is rebuilt before its first use in each session, because `buildAtLeastOnce` starts nil, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-348`; entries of other characters are never read) ; LEAK (stale data: `Watched` flags keyed by a deleted character's GUID stay, because `DeleteForCharacter` does not touch `Watched`, `Data/SavedData/AchievementData.lua:144-148`) ; UNCLEAR (Hypothesis: older versions wrote `Completed[id].IsAccountWide`. `IsEarnedByCharacter` reads it, `Data/SavedData/AchievementData.lua:95`, and no writer on a saved record was found, so for an account-wide achievement the function returns `false`, such a record having no `EarnedBy`, `Data/SavedData/AchievementData.lua:60-62,99`. The Earned By tooltip handles account-wide achievements before calling it, `Gui/AchievementTooltip/BlizzardDefault.lua:64-71`) ; DUPLICATE (of the earliest `EarnedBy` date: for non-account-wide achievements `FirstCompletedOn` equals it, `Data/SavedData/AchievementData.lua:37-43,59`)
- **Notes:**
  - An ignored character keeps its `Completed` dates and points; only its progress is deleted (`Features/DataManager/Characters.lua:100-112`).
  - `NotCompleted[id][guid]` is reset to `{}` and refilled at every walk (`Data/SavedData/AchievementData.lua:74-75`). It is not written for ignored characters or account-wide achievements (`Data/SavedData/AchievementData.lua:71,79`).
  - On Retail, migration 1 strips account-wide ids from the `NotCompleted` records once (`Settings/Migrations.lua:89-106`); Classic keeps them.
  - `GetEarnedByCharacter` returns every completed achievement, including ones only other characters earned, dated with `FirstCompletedOn` (`Data/SavedData/AchievementData.lua:102-111`). The summary's last-completed list and the calendar read it (`Data/SavedData/AchievementData.lua:172-183`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:464`).
  - `CopyAccountWideToCharacter` adds the current GUID to every `Watched` id, including ids only another character watched (`Data/SavedData/AchievementData.lua:219-221`).
  - **Watch list visibility.** Which list shows depends on the profile setting `categories.watchList.characterSpecific` (`Data/SavedData/AchievementData.lua:233-237,268-276`), so switching options profile changes the shown Watch List.
  - **Watched clean-up timing.** `LoadAchievements` deletes any watched id not in `addon.Data.Achievements` when it runs (`Data/SavedData/AchievementData.lua:277-279`). Whether ids the cache adds later as uncategorized (`Data/AchievementCache.lua:57-60`) are present then was not verified.
  - **Import dates.** Import writes earn dates with `wasEarnedByMe = true`; the account-wide flag comes from the importing client (`Features/DataManager/Transfer.lua:119-127`).
- **See also:** DATA-042

### SV-008 KrowiAF_MapVerifier
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; created at `Gui/MapVerifier/MapVerifierMixin.lua:77-90`
- **Clients:** Retail, Classic (`Gui/FilesModern.xml:17`, `Gui/FilesClassic.xml:16`)
- **Shape:** a debug-only maintainer tool's state (it opens only in debug mode, `MapVerifierMixin.lua:1274-1281`).
  ```
  { Cursor = 1, RangeStart = 1, RangeEnd = 3000,                           -- MapVerifierMixin.lua:8-9,80-82
    Maps = { [uiMapId] = "Zone"|"City"|"Continent"|"Dungeon"|"Raid"|"Delve"|"ClassHall"|"Battleground"|"Scenario"|"Error"|"StartingZone"|"TaxiAndAdventure"|"Skip" },  -- :47-51,336
    Expansions = { [uiMapId] = "Vanilla"|...|"Midnight"|"Cross" },        -- :69-73,356
    Links = { [uiMapId] = primaryUiMapId }, ParentOverrides = { [uiMapId] = uiMapId },
    NameOverrides = { [uiMapId] = string }, Comments = { [uiMapId] = string } }
  ```
- **Default:** as in the shape above, created at the first `GetData()` (`MapVerifierMixin.lua:77-90`)
- **Lifetime:** saved (`KrowiAF_MapVerifier`, account)
- **Writers:** `NavigateTo`, `SetVerdict` and `SetExpansion` (`MapVerifierMixin.lua:328-371`); the button handlers (`MapVerifierMixin.lua:708-1226`); `ImportCSV` (`MapVerifierMixin.lua:637-643`); `OnShow` (`MapVerifierMixin.lua:1260-1263`)
- **Readers:** `BuildValidIdsCache`, `FindNext` and `UpdateDisplay` (`MapVerifierMixin.lua:97-320`); `BuildExportCSV` (`MapVerifierMixin.lua:396-429`)
- **Flags:** none
- **Notes:** Its canonical copy is a repo file, which the import replaces it with and the export writes back (`MapVerifierMixin.lua:373-376`). It is never created for a player who does not open the tool.
- **See also:** GUI-053

### SV-009 migrations.ClearOld
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:20`
- **Clients:** Retail, Classic
- **Shape:** boolean constant.
- **Default:** `true` (`Settings/Migrations.lua:20`)
- **Lifetime:** static
- **Writers:** not found (outside the declaration)
- **Readers:** `Settings/Migrations.lua:216,249,251,252`
- **Flags:** none
- **Notes:** With it false, migration 1 runs every load without setting `Version` or clearing the old tables, and no later migration runs (`Settings/Migrations.lua:16-19,357`).

### SV-010 migrations.Log
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:22,25-27`
- **Clients:** Retail, Classic
- **Shape:** an array of text lines, e.g. `"migration 2: the Data Manager window's saved values dropped (0)"` (`Settings/Migrations.lua:349`).
- **Default:** `{}` (`Settings/Migrations.lua:22`)
- **Lifetime:** session
- **Writers:** `Log` (`Settings/Migrations.lua:25-27`), from `:105,138,160-163,192,213,219,226,241,252,259,344,349`
- **Readers:** `Diagnostics.Load` prints each line in debug mode (`Diagnostics.lua:39-43`)
- **Flags:** none
- **Notes:** none

### SV-011 migrations.Failed
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:23`
- **Clients:** Retail, Classic
- **Shape:** nil, or a reference to `KrowiAF_Settings.MigrationFailed` (SV-002) when migration 1 failed or waits.
- **Default:** nil (`Settings/Migrations.lua:23`)
- **Lifetime:** session
- **Writers:** `Settings/Migrations.lua:201,218,225,240,258`. A failure of migration 2 or 3 does not set it (`Settings/Migrations.lua:335-338`).
- **Readers:** `LoadPlayerLogin` prints the "Settings Move Failed" line once per session (`Krowi_AchievementFilter.lua:79-82`)
- **Flags:** none
- **Notes:** none

### SV-012 legionAssaultZones
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:50`
- **Clients:** Retail, Classic
- **Shape:** `{ 5177, 5178, 5210 }`: Highmountain, Stormheim and Val'sharah event ids; 5175 (Azsuna) is kept.
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `MergeLegionAssaultToggles` (`Settings/Migrations.lua:59`)
- **Flags:** none
- **Notes:** none

### SV-013 deadSavedDataKeys
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:69-70`
- **Clients:** Retail, Classic
- **Shape:** `{ "CalendarEventsCache", "CalendarEventsCacheTest", "DFHashVerify", "VerifyHash", "ElvUISkin", "GW2_UISkin", "FeaturesTutorial", "WatchedAchievements", "ActiveEvents", "DebugTable" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `SavedDataSteps` (`Settings/Migrations.lua:78`)
- **Flags:** none
- **Notes:** none

### SV-014 dataManagerWindowKeys
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:268`
- **Clients:** Retail, Classic
- **Shape:** `{ "window.rememberPosition.dataManager", "dataManager.mouseWheelPanScalar" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `DropDataManagerWindow` (`Settings/Migrations.lua:274`)
- **Flags:** none
- **Notes:** These are the only two `Renames` targets that no shipped code outside `Settings/Renames.lua` and `Settings/Migrations.lua` names; checked with a grep for every rename target.

### SV-015 specialFilterTables
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:299`
- **Clients:** Retail, Classic
- **Shape:** `{ "CurrentZone", "SelectedZone", "TrackingAchievements" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `DropFilterFlags` (`Settings/Migrations.lua:317`)
- **Flags:** none
- **Notes:** none

### SV-016 migrations.Steps
- **Category:** STATIC
- **Location:** `Settings/Migrations.lua:329-333`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [1] = { Name = "the old settings moved into the settings store", Own = RunFirst },
    [2] = { Name = "the Data Manager window's saved values dropped", Run = DropDataManagerWindow },
    [3] = { Name = "the filters' working flags dropped", Run = DropFilterFlags } }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `migrations.Run` (`Settings/Migrations.lua:362-377`)
- **Flags:** none
- **Notes:** Entry n sets `Version` n. Only entry 1 may be `Own` (`Settings/Migrations.lua:326-328`).

### SV-017 context (migrations.Load)
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:386-394`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { Character = "<UnitName> - <GetRealmName>", AddonVersion = addon.Metadata.Version,
    IsMainline = addon.Util.IsMainline, IsAccountWide = function(id) -> bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT }
  ```
- **Default:** built at each call of `migrations.Load` (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:24`)
- **Lifetime:** session (local to one call)
- **Writers:** `migrations.Load` (`Settings/Migrations.lua:386-394`); `Retry` wraps it with the first run's character (`Settings/Migrations.lua:170`)
- **Readers:**
  - `RunFirst`, `SavedDataSteps` and `Retry` (`Settings/Migrations.lua:91-98,206-261,168-203`); `RunStep` (`Settings/Migrations.lua:343`)
  - `check.Old` reads `Character` (`Settings/Check.lua:93`)
- **Flags:** none
- **Notes:** Calls `UnitName`, `GetRealmName` and `addon.GetAchievementInfo` at `ADDON_LOADED`. For an id the game does not know, `addon.GetAchievementInfo` returns flags `0` (`Globals.lua:109-114`), so `IsAccountWide` returns false and does not raise.

### SV-018 addon.Settings.Renames.Values
- **Category:** STATIC
- **Location:** `Settings/Renames.lua:8-192`
- **Clients:** Retail, Classic
- **Shape:** 183 rows mapping an old options-profile value path to a new key, e.g. `["Window.Movable"] = "window.movable"`. The file is generated (`Settings/Renames.lua:3-5`).
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `check.Home` (`Settings/Check.lua:29`); `RestoreOptions` maps an old picture-run key `"Achievements.<key>"` (`Tests/Pictures.lua:852-854`)
- **Flags:** none
- **Notes:** `"DataManager.MouseWheelPanScalar"` and `"Window.RememberLastPosition.DataManager"` map to keys that migration 2 then deletes (`Settings/Renames.lua:65,191`, `Settings/Migrations.lua:264-268`).

### SV-019 addon.Settings.Renames.Account
- **Category:** STATIC
- **Location:** `Settings/Renames.lua:194-201`
- **Clients:** Retail, Classic
- **Shape:** a set of the six account-scope new keys: `advanced.debugInfo`, `advanced.experimental.collectionsAchievementWindow`, `advanced.placeholdersFilter`, `advanced.printMapInfo`, `advanced.taintDiagnostics`, `advanced.traceInfo`.
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `check.Home` (`Settings/Check.lua:30`)
- **Flags:** DUPLICATE (of `Scope = "account"` in `Settings/Declarations.lua:25-30`)
- **Notes:** Their value comes from the profile of the character that logs in first after the update (`Settings/Renames.lua:193`, `Settings/Check.lua:192-195`).

### SV-020 addon.Settings.Renames.Maps
- **Category:** STATIC
- **Location:** `Settings/Renames.lua:203-210`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { {Path={"EventReminders","CalendarEvents"}, Key="eventReminders.calendarEvents", Depth=1},
    {Path={"EventReminders","WorldEvents"},    Key="eventReminders.worldEvents",    Depth=1},
    {Path={"EventReminders","WidgetEvents"},   Key="eventReminders.widgetEvents",   Depth=1},
    {Path={"AdjustableCategories"},            Key="categories.shownOnTab",         Depth=2},
    {Path={"Tabs"}, Key="tabs.show",  Depth=2, Leaf="Show"},
    {Path={"Tabs"}, Key="tabs.order", Depth=2, Leaf="Order"} }
  ```
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `check.Home` (`Settings/Check.lua:36-41`)
- **Flags:** none
- **Notes:** Old entry keys keep their type; number keys stay numbers (`Settings/Renames.lua:202`).

### SV-021 addon.Settings.Renames.Objects
- **Category:** STATIC
- **Location:** `Settings/Renames.lua:212-216`
- **Clients:** Retail, Classic
- **Shape:** `AchievementPoints.Tooltip.Sort.Priority.*` → `tooltips.points.sortPriority`; `AchievementPoints.Tooltip.Sort.Reverse.*` → `tooltips.points.sortReverse`; `Minimap.*` → `minimap.icon`.
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `check.Home` (`Settings/Check.lua:31-35`)
- **Flags:** none
- **Notes:** `check.Home` tries Values first, then Objects, then Maps (`Settings/Check.lua:28-41`).

## Migrations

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

## Suggestion candidates

### SV-C01 Settings that point at account-wide data, stored per profile
- **Current behaviour:** Three settings scopes don't match the data they act on:
  - The window positions are account-wide (SV-004 `RememberLastPosition`), but "Remember position" is a per-profile toggle (`Settings/Declarations.lua:107-108`). The code itself notes the mismatch (`Options/Layout.lua:342-345`).
  - Saved pop-outs are account-wide, but persistence is a per-profile toggle (`Features/PopOut/AchievementPopout.lua:50-60,267-292`).
  - The Excluded list is account-wide only (SV-004), while the Watch List can be per character through a per-profile toggle (SV-007, `Data/SavedData/AchievementData.lua:233-237`).
- **Proposed behaviour:** Each remembered place, open pop-out and list has one stated scope that matches its toggle. For example: positions and pop-outs per character, or account-wide with an account-wide toggle; Watch List and Excluded with the same per-character/account choice.
- **Why more intuitive for the player:** A toggle changed on one character no longer moves windows or reopens pop-outs on another. Switching profile no longer swaps which Watch List is shown.
- **Impact on existing saved data:** Positions and pop-outs would be copied to every character, or kept account-wide. The Watch List's mixed keys (`AccountWide` plus GUIDs) need sorting into the chosen scope.
- **Risk:** Players who rely on one shared place or list across characters would need to set it per character.

### SV-C02 First-run tab swap and Y key only for the first character's profile
- **Current behaviour:** The swap of KAF's and Blizzard's Achievements tabs and the micro-button tab are written into the current options profile only. The "done" mark is account-wide (SV-M17, `Gui/Gui.lua:362-375,392-398`). Characters on another profile keep Blizzard's tab on the micro button (default `window.microButtonTab = 1`, `Settings/Declarations.lua:104`).
- **Proposed behaviour:** The first-run defaults apply to every profile, or the default order itself puts KAF's tab where the swap puts it.
- **Why more intuitive for the player:** Every character opens the same window from the micro button and Y.
- **Impact on existing saved data:** Profiles without saved `tabs.order` entries would change behaviour; saved entries stay.
- **Risk:** A player who deliberately uses Blizzard's tab on a second profile keeps it only where they saved it.

### SV-C03 Tabs identified by position in an account-wide list
- **Current behaviour:** Settings name tabs by their index in the account-wide `KrowiAF_SavedData.Tabs`: `window.microButtonTab`, `window.tabPriority.tab` and the defaults of `tabs.order`. A session without a tab addon can delete that addon's rows, shifting every later index without adjusting those settings. Rows are deleted only when the current profile saved an order for them (SV-M16, `Gui/Gui.lua:337-345`). The tab labels are localised once and never refreshed (`Api/TabDataApi.lua:32`).
- **Proposed behaviour:** Store a tab as `addon` plus `tab name` everywhere, keep its settings while the addon is merely disabled, and build labels at display time.
- **Why more intuitive for the player:** Disabling a tab addon for one session no longer resets its order or visibility, or moves the micro button to another tab. Labels follow the game language.
- **Impact on existing saved data:** Convert the index settings to names through the `Tabs` list once.
- **Risk:** Low; a tab whose addon was removed for good would need an explicit clean-up.

### SV-C04 Settings import can stay failed forever, with a chat line every session
- **Current behaviour:** A leaf the migration does not read (an AceDB `global`/`char` section, a search profile other than Default) fails at every load. It also fails at every update, because retries never pass "unread" records. While that lasts, the old tables are kept, migrations 2 and 3 never run, and the "Settings Move Failed" line prints every session (SV-M08, `Settings/Check.lua:102-129,208-211`, `Krowi_AchievementFilter.lua:79-82`).
- **Proposed behaviour:** The rebuild imports legacy settings once, best effort: what it can map is carried, the rest is dropped (or listed once). It never blocks or repeats a message.
- **Why more intuitive for the player:** No recurring warning about something the player cannot fix.
- **Impact on existing saved data:** The rebuild reads `KrowiAF_Settings` (and `KrowiAF_Options` etc. where still present) once and then removes them.
- **Risk:** An unmapped value of a long-removed option is lost; today it is also not used.

### SV-C05 Profile choice keyed by name and realm
- **Current behaviour:** A character's options and filter profile choice is keyed `"<name> - <realm>"` (`Settings/Store.lua:542,550`), while its achievement data is keyed by GUID (SV-004, SV-007). A renamed or transferred character silently falls back to the "Default" profile. Its old `ProfileOf` entries, one in `Options` and one in `Filters`, stay under the old name and are never read again.
- **Proposed behaviour:** Key per-character choices by GUID, as the character data is, keeping the name only for display.
- **Why more intuitive for the player:** Settings survive a name change or realm transfer.
- **Impact on existing saved data:** Map `ProfileOf` keys to GUIDs through `CharacterList` (`Name`, `Realm`), noting the realm spelling differs (`GetRealmName` vs `UnitFullName`).
- **Risk:** Entries with no matching character in `CharacterList` would need keeping by name until that character logs in.

### SV-C06 Diagnostics written into every player's file
- **Current behaviour:** These are saved for every player and none is read in game except the taint export:
  - Taint diagnostics are on by default and save loaded addons, character names, errors and stacks each session (SV-001, `Settings/Declarations.lua:29`).
  - The Pop Out keeps an uncapped `PopoutHideDebug` stack per achievement and a 40-line lifecycle log (SV-004).
- **Proposed behaviour:** Collect diagnostics only when the player turns them on (or in debug mode), capped, and clear them when turned off.
- **Why more intuitive for the player:** Smaller saved files; no hidden logging.
- **Impact on existing saved data:** Drop `PopoutHideDebug`, `PopoutLifecycleLog` and the old taint sessions.
- **Risk:** Krowi loses the passive reports from players who never turned anything on.

### SV-C07 Deleting or ignoring a character leaves data behind
- **Current behaviour:** Delete removes earned, progress and last-completed data, but not that character's `Watched` flags. Ignore removes only progress; earned dates and points stay (SV-M25, `Features/DataManager/Characters.lua:100-136`). Saved records of removed achievements stay in `Completed` and `NotCompleted` (no clean-up found).
- **Proposed behaviour:** Delete removes everything keyed by that GUID. The Data Manager states what Ignore keeps.
- **Why more intuitive for the player:** A deleted character is fully gone; a re-imported one starts clean.
- **Impact on existing saved data:** One pass removes `Watched` GUID keys with no `CharacterList` entry.
- **Risk:** None for current characters.

### SV-C08 Name and realm filled with GUID parts
- **Current behaviour:** A character without a name or realm, after the old-data migration or a Data Manager import, gets its realm set to the numeric server id and its name set to the hex player id from the GUID. The Data Manager and tooltips then show those (SV-M05, SV-M25).
- **Proposed behaviour:** Leave name and realm unknown and show a placeholder until that character logs in, which rewrites them (`Data/SavedData/CharacterData.lua:14-15`).
- **Why more intuitive for the player:** No hex strings in place of a character name.
- **Impact on existing saved data:** Names that match the GUID's hex part can be cleared.
- **Risk:** None.

### SV-C09 Shared filter profile rewritten to the last character's faction
- **Current behaviour:** With "Reset faction filters" on (the default), each session sets the faction filters of the current filter profile to the logged-in character's faction, and the change is saved (SV-M36, `Filters.lua:93-110`). Alliance and Horde characters sharing a filter profile overwrite each other's faction choice, and a faction filter the player set by hand lasts only until the next session.
- **Proposed behaviour:** Keep the faction filter per character, or derive "my faction" at run time without writing it into the shared profile.
- **Why more intuitive for the player:** A filter set by hand stays, and one character no longer changes another's view.
- **Impact on existing saved data:** Saved `Faction` values in filter profiles could be dropped or kept as the hand-set value.
- **Risk:** Players who rely on the automatic switch per character get it at run time instead; none lose a stored choice that is not overwritten today.

## Files read
- `analysis/data-inventory/BRIEF.md` full
- `analysis/data-inventory/slices/SV.files.txt` full
- `Settings/Migrations.lua` full
- `Settings/Renames.lua` full
- `Settings/Store.lua` full
- `Settings/Check.lua` full
- `Settings/Declarations.lua` full
- `Krowi_AchievementFilter.lua` full
- `Krowi_AchievementFilter.toc` full
- `SearchOptions.lua` full
- `BrowsingHistory.lua` full
- `Data/SavedData/AchievementData.lua` full
- `Data/SavedData/CharacterData.lua` full
- `Data/SavedData/SavedData.lua` full
- `Data/AchievementCache.lua` full
- `Api/TabDataApi.lua` full
- `TaintDiagnostics.lua` full
- `Gui/MovableFrames.lua` full
- `Features/PopOut/AchievementPopout.lua` full
- `Features/EventReminders/Data/EventObserver.lua` full
- `Features/DataManager/Characters.lua` full
- `Features/DataManager/Transfer.lua` full
- `Options/Profiles.lua` full
- `Filters.lua` skimmed: lines 1-170 and the grep of its settings and flag uses; the validation logic is another slice's
- `Gui/Gui.lua` skimmed: lines 1-40, 320-474 (positions, tabs, first-time set-up)
- `Options/Window/Window.lua` skimmed: lines 1-60, 95-149 (the saved table and its uses)
- `Libs/Krowi_Options/Krowi_Options.lua` skimmed: lines 60-99, 215-294 (the saved-table contract and the shared window block)
- `Features/EventReminders/AlertSystem.lua` skimmed: lines 440-790 (every use of the saved `*Shown` tables)
- `Features/EventReminders/EventReminders.lua` skimmed: lines 1-80 (when the `*Shown` resets run)
- `Gui/MapVerifier/MapVerifierMixin.lua` skimmed: lines 1-99, 320-429, 612-651, 1250-1281 and a grep of every `d.` use
- `Globals.lua` skimmed: lines 109-134 and 150-310 (`addon.GetAchievementInfo`, `/kafwhere`, micro button tab)
- `Tests/Tests.lua` skimmed: lines 15-54, 80-124, 245-324, 395-563 (every `KrowiAF_DebugTable` use)
- `Tests/Pictures.lua` skimmed: lines 352-376, 835-894 (saved-variable uses only)
- `Objects/Achievement.lua` skimmed: lines 130-161 (Exclude, Include, Watch)
- `Data/SpecialCategories.lua` skimmed: lines 1-110
- `Data/SpecialCategoryAchievements.lua` skimmed: lines 230-260
- `Options/Layout.lua` skimmed: lines 60-294, 338-362, 538-577 (Watch List, Excluded, positions, `shownOnTab`)
- `Options/General.lua` skimmed: lines 195-234 (taint export)
- `Features/DataManager/Options.lua` skimmed: lines 55-104
- `Gui/TextFrame/TextFrameMixin.lua` skimmed: lines 45-61
- `Gui/AchievementCalendar/Frame/FrameMixin.lua` skimmed: lines 268-283
- `Gui/WindowFrames/AchievementFrameHeader.lua` skimmed: lines 30-54
- `Gui/AchievementTooltip/BlizzardDefault.lua` skimmed: lines 14-78
- `Gui/AchievementTooltip/MostProgress.lua` skimmed: lines 15-49
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua` skimmed: lines 335-356
- `Diagnostics.lua` skimmed: lines 34-44 (grep context)
- `Settings/Files.xml` full
- `Tests/Files.xml` full
- `Gui/FilesModern.xml` skimmed: grep for the GUI parts holding saved data
- `Gui/FilesClassic.xml` skimmed: grep for the GUI parts holding saved data
- `Gui/WindowFrames/FilterButton/FilterButton.lua` skimmed: lines 10-25 (`ResetFilters` caller)
- `Features/EventReminders/SideButtonSystem.lua` skimmed: lines 100-150 (refresh ticker start)
## Notes
- How writers and readers were found: greps over the shipped tree for each saved-variable name; for `Version|Upgrade|Migrat|Convert|wipe(` (no other saved-data upgrade found); for `MigrationFailed`; for the call counts of `addon.Settings.<op>(`; for every rename target key; and for each `Settings.Set(` and `SetEntry(` outside `Options/`, `Tests/` and `Settings/` (the load-time ones are SV-M16, SV-M17 and SV-M19).
- `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:167` reads `KrowiAF_SavedData.CharacterList[...].Points`, but `Gui/Collections/Files.xml` is commented out of `Gui/FilesModern.xml:12`, so it never loads.
- `Gui/Gui.lua:110` writes `AchievementFrame.ResetPosition`, a field on a Blizzard frame (taint rule; the GUI slice should list it).
- `Data/SavedData/AchievementData.lua:225-253`: `SetWatched(..., false)` indexes `Watched[id]` without a nil check (`:244,246`).
- `Filters.lua:36`: `SortBy.Criteria` default is the localised `addon.L["Default"]`, a translated string used as a stored value.
- `Features/EventReminders/AlertSystem.lua:540,578`: `ShowUpcomingCalendarEventPopUp` can index `KrowiAF_SavedData.UpcomingCalendarEventPopUpsShown` before this session created it, when the upcoming toggle is turned on mid-session.
- `Options/Layout.lua:267-268`: `categories.shownOnTab` is keyed by tab position (`tabIndex`), not by tab name; the special-categories slice should confirm what that index counts.
- `Tests/Files.xml` loads for every player (`Krowi_AchievementFilter.toc:68`). Its login handlers (`Tests/Tests.lua:533-563`, `Tests/Pictures.lua:868-873`) run in every session.