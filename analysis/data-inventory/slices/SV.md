# Slice SV

## Entries

### SV-001 KrowiAF_DebugTable
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; owner `SavedVariables/DebugTable.lua:5-25`; loaded at `Settings/Migrations.lua:445`. The owner never makes the table at load (no `Create`, `SavedVariables/DebugTable.lua:5-24`); `Table` makes it at the first write (`SavedVariables/Owner.lua:107-122`).
- **Clients:** Retail, Classic (the `.toc` loads `SavedVariables/Files.xml`, `Globals.lua`, `TaintDiagnostics.lua` and `Tests/Files.xml` on every client, `Krowi_AchievementFilter.toc:32,41,45,69`)
- **Shape:** account-wide debug and test store, format version 1 (`SavedVariables/DebugTable.lua:8`). Nothing in it is per character, except that some records name the character in a text field. Every key is declared with the one file that writes it (SV-030); writers go through the owner's `Table`, `Set` or its write functions `AddWhere` and `ClearWhere`.
  ```
  {
    Version = 1?,                               -- only when the table existed when migration 4 ran (Settings/Conversion.lua:389-391); a table made later has none
    Where = {                                   -- /kafwhere records, appended, never trimmed (SavedVariables/DebugTable.lua:28-32); /kafwhere clear deletes the key (:35-42)
      [n] = { Note: string?, Time: "YYYY-MM-DD HH:MM:SS", Build: string, Name, Realm (or "<secret>"),
              Class: classFile, ClassId: number, Faction: "Alliance"|"Horde"|"Neutral",
              MapId?, MapName?, ParentMapId?, CanSetUserWaypoint?, MapWidthYards?, MapHeightYards?, X?, Y? (percent, 1 decimal),
              Target = { Name, NpcId? }?, AreaPois = { {Id, Name, Description, X, Y, Atlas, LinkedMapId} } | "error: ..." }
    },                                          -- Globals.lua:203-238
    TaintDiagnostics = {
      Sessions = {                              -- newest last, at most 5 (TaintDiagnostics.lua:19,168-171)
        [n] = { StartedAt, Client = "<version>.<build>", Character = "<name>-<realm>",
                Addons = { "<name> (<version>)" },
                Baseline = { {Target, Key, TaintedBy} },
                Detections = { {WallClock, Zone, WorldMapShown, AchievementFrameShown, TooltipOwner, Target, Key, TaintedBy} },  -- max 30
                Errors = { {WallClock, ..., Message, Stack, Count} } }                                                         -- max 15
      }
    },
    Tests = {                                   -- Tests/Tests.lua:41-43
      LastRun = { Suite, Argument, Version, Build, Time, Passed, Failed, Skipped, Open, Lines, Notes, GameOnly, Screenshots,
                  Observations, MatrixStep },   -- Tests/Tests.lua:87-103
      Runs = { [suiteName] = <LastRun> },       -- Tests/Tests.lua:106-109
      History = { <LastRun>, ... },             -- last 10 outside a /kaftest run (Tests/Tests.lua:32,115-119)
      RequestSummary = { Time, Lines = { string } },  -- the /kaftest run summary (Tests/Tests.lua:278)
      Matrix = { Pending = { Steps, Suites, Index, Restore, DebugSwitched, Started, Results, Character = "<name>-<realm>", Running? },
                 Last = { Time, Started, Version, Build, Steps, Suites, Passed, Failed, Skipped, Complete } },  -- Tests/Tests.lua:477-483,545-558
      RunOnLogin = string?,                     -- a suite name (Tests/Tests.lua:579-582)
      DebugSwitchedByRun = true?                -- Tests/Tests.lua:382
    },
    TestRequest = any?,                         -- legacy; dropped at every login (Tests/Tests.lua:601-603)
    Pictures = { <run record>, ... },           -- last 5 runs (Tests/Pictures.lua:18,880-884)
    PicturesRestore = { [settingKey] = value }?,-- the player's values while a picture run changed them (Tests/Pictures.lua:360-370)
    PicturesRestoreProfile = string?,           -- options profile name those values belong to (Tests/Pictures.lua:363-365)
    -- retired keys, reported in debug mode and never deleted: Children, CustomObjectivesSpike, KeepShownOnClick, Text, WalkMem, jsonString
  }
  ```
- **Default:** nil until the first writer runs (`SavedVariables/DebugTable.lua:28-32`, `TaintDiagnostics.lua:154`). With `advanced.taintDiagnostics` on, which is its default (`Settings/Declarations.lua:29`), a session record is written at every load (`TaintDiagnostics.lua:182-189`). Every player therefore gets this table.
- **Lifetime:** saved (`KrowiAF_DebugTable`, account). A file whose `Version` is above 1 is left untouched: the owner works on an unsaved stand-in for the session (`SavedVariables/Owner.lua:162-173`).
- **Writers:**
  - `/kafwhere` through `AddWhere`, and `/kafwhere clear` through `ClearWhere` (`Globals.lua:192-248`, `SavedVariables/DebugTable.lua:28-42`)
  - `StartSession`, `Report`, `RecordError` (`TaintDiagnostics.lua:153-172,38-59,102-128`), through `Table("TaintDiagnostics")` (`TaintDiagnostics.lua:154`)
  - Tests `Report` (`Tests/Tests.lua:87-119`), the run summary (`Tests/Tests.lua:278`), `StartRun` (`Tests/Tests.lua:382`), `StartMatrix`, `DropMatrix` and `RunMatrixStep` (`Tests/Tests.lua:458-559`), `/kaftest login` (`Tests/Tests.lua:577-583`), the login handler (`Tests/Tests.lua:594-625`), all through `GetDb` = `Table("Tests")` (`Tests/Tests.lua:41-43`) or `Get` and `Set`
  - `SetForRun`, `RestoreOptions` and `SaveRun` (`Tests/Pictures.lua:360-370,841-868,879-885`)
  - Migration 4 stamps `Version = 1` (`Settings/Conversion.lua:389-391`)
- **Readers:**
  - `taintProbe.HasData` (`TaintDiagnostics.lua:202-206`) and `ExportTaintDiagnostics` (`Options/General.lua:207-213`)
  - The Tests login handler (`Tests/Tests.lua:601-624`), `RunMatrixStep` (`Tests/Tests.lua:514-559`), `StartMatrix` (`Tests/Tests.lua:459-460`), `RunEntries` (`Tests/Tests.lua:322`)
  - `RestoreOptions` (`Tests/Pictures.lua:842-861`)
  - The owner's load reads `Version` and reports undeclared and retired keys (`SavedVariables/Owner.lua:153-230`)
  - The test write check copies the whole table around every suite (`Tests/SavedWrites.lua:44-51`)
  - Not found in game: `Where`, `Pictures`, `Tests.Runs`, `Tests.History`, `Tests.RequestSummary`, `Tests.Matrix.Last`
- **Flags:** LEAK (saved data the addon never reads: `Where` grows without a cap until `/kafwhere clear`, plus `Pictures`, `Tests.Runs`, `Tests.History`, `Tests.RequestSummary` and `Tests.Matrix.Last`. Hypothesis: they are written for the maintainer's out-of-game tools, which `SavedVariables/DebugTable.lua:12-16`, `Tests/Tests.lua:19-21,104` and `Tests/Pictures.lua:9` name.) ; LEAK (the taint diagnostics, on by default, save loaded-addon lists, character names, error messages and stacks of every session into every player's file. The only in-game reader is the export button.) ; LEAK (the six retired keys are reported in debug mode but nothing deletes them, `SavedVariables/DebugTable.lua:20-23`, `SavedVariables/Owner.lua:215-226`)
- **Notes:**
  - `KrowiAF_SavedData.DebugTable` was an older home of this data. Migration 1 deletes it (`Settings/Migrations.lua:69-70,78`).
  - `TaintDiagnostics` writes `Character` as `"<name>-<realm>"` (`TaintDiagnostics.lua:161`), a third character-key format next to the GUID and `"<name> - <realm>"` (see SV-002, SV-004).
  - The owner's own comment says a player has no debug table unless a debug tool ran (`SavedVariables/DebugTable.lua:3-4`). Per code that is not so: the taint diagnostics are on by default and write it at every load (`Settings/Declarations.lua:29`, `TaintDiagnostics.lua:182-187`).
  - The login handler clears `Tests.DebugSwitchedByRun` by writing into the table `Get` handed out (`Tests/Tests.lua:605,613-614`), not through `Table` or `Set`.

### SV-002 KrowiAF_Settings
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; produced by `migrations.Load` (`Settings/Migrations.lua:421-455`); loaded and maintained by the settings store (`Settings/Store.lua:540-560`)
- **Clients:** Retail, Classic (`Settings/Files.xml` is in the `.toc` for every client, `Krowi_AchievementFilter.toc:31`)
- **Shape:** the settings store: every option, the filter menu, the search toggles and the profile choices. It stores only values that differ from their declared default (`Settings/Store.lua:7,185-198,243-274,361-373`). It has three scopes:
  - account: `Account`
  - options profile: `Options.Profiles[name]`
  - filter profile: `Filters.Profiles[name]`

  A character picks a profile per system through `ProfileOf`, keyed by `"<UnitName> - <GetRealmName>"` (`Settings/Store.lua:542,550`); a character on "Default" has no `ProfileOf` entry (`Settings/Store.lua:459`). It also carries the migration runner's count, which the saved-data owners read (`Settings/Migrations.lua:442-446`).
  ```
  {
    Version = 4,                     -- migrations run; absent = 0 (Settings/Migrations.lua:4,249,385); today's top is 4 (Settings/Migrations.lua:360-365)
    MigrationFailed = {              -- only while a migration fails
      AddonVersion = "107.1",        -- addon.Metadata.Version at the failure (Settings/Migrations.lua:238,255,378)
      Error = string?,               -- with stack (Settings/Migrations.lua:37-39)
      Step = number?,                -- absent means migration 1; 2, 3 or 4 for a later one (Settings/Migrations.lua:369-378)
      Paths = { <record> }?,         -- migration 1's failing records {Section, Profile, Path, System, Character, Variable} (Settings/Check.lua:133-157)
      Touched = { ["account:<key>" | "options:<profile>:<key>" | "options:<profile>:*" | "filters:<profile>:filters" | "profileOf:<system>:<character>"] = true },  -- migration 1 only (Settings/Store.lua:103-117)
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
          ["categories.shownOnTab"] = { ["WatchList"] = { [3] = false } },                     -- [category][tab index] (Options/Layout.lua:268-269)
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
- **Default:** `{}` when absent after the migrations (`Settings/Migrations.lua:435`). `Store.Load` then creates `Account`, `Options` and `Filters`, each with `Profiles` and `ProfileOf`, plus an empty table for the logging-in character's current profile in each system (`Settings/Store.lua:543-553`). On a first install, migration 1 builds `{Account={}, Options={Profiles={},ProfileOf={}}, Filters={...}}` and sets `Version` (`Settings/Migrations.lua:109-111,248-251`); migrations 2 to 4 then raise it to 4 in the same load.
- **Lifetime:** saved (`KrowiAF_Settings`, account; options and filters per named profile, chosen per `"<name> - <realm>"`). Objects are live tables, written back as diffs at `PLAYER_LOGOUT` (`Settings/Store.lua:533-536,556-560`).
- **Writers:**
  - `migrations.Run` and its steps (`Settings/Migrations.lua:206-262,270-292,301-324,374-389`); `migrations.Load` assigns the global (`Settings/Migrations.lua:435`)
  - Store: `Set` (`Settings/Store.lua:185-198`), `SetEntry` (`:243-274`), `RemoveEntries` (`:289-301`), `Flush`/`Save` (`:361-373,533-536`), `SetProfile` (`:453-463`), `CopyProfile` (`:466-479`), `DeleteProfile` (`:482-499`), `ResetProfile` (`:502-510`), `Touch` (`:106-117`)
  - Callers: 73 `addon.Settings.Set(` sites and 16 `SetEntry(` sites across the shipped tree. The profile operations are called only from `Options/Profiles.lua:18-28`.
- **Readers:**
  - The store: `Get` (`Settings/Store.lua:173-182`), `GetEntry` (`:228-235`), `Entries` (`:305-327`), `GetObject` (`:333-358`), `Profiles` and `CurrentProfile` (`:438-450`)
  - Callers: 319 `Settings.Get(`, 36 `GetEntry(`, 8 `Entries(` and 50 `GetObject(` sites
  - `migrations.Run` reads `Version` and `MigrationFailed` (`Settings/Migrations.lua:207-208,215,405-408`); `Store.Load` reads `MigrationFailed.Touched` (`Settings/Store.lua:555`)
  - `migrations.Load` hands `Version` to every saved-data owner's load (`Settings/Migrations.lua:442-446`); the `KrowiAF_SavedData` owner ignores that file's own `Version` while it is below 1 (`SavedVariables/Owner.lua:156-158`)
  - A migration-4 failure record reaches the login's chat line and error through `migrations.ConversionFailed` (`Settings/Migrations.lua:379-381`, `Krowi_AchievementFilter.lua:87-91`)
- **Flags:** DUPLICATE (while migration 1 is failing or waiting, the same values sit in the old `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions`, which are kept: `Settings/Migrations.lua:216-228,255-261`; see SV-003, SV-005, SV-006) ; DUPLICATE (the search toggles are copied into every filter profile's `search` at migration, `Settings/Check.lua:94-101,145-147,187-188`, from one old `SearchOptions.profiles.Default`)
- **Notes:**
  - `"<name> - <realm>"` uses `GetRealmName()` (`Settings/Store.lua:542`, `Settings/Migrations.lua:426`), which is not the GUID or character-id key of SV-004 or SV-007. A renamed or transferred character loses its profile choice. Per code: `ProfileOf` lookup by the new name falls back to "Default" (`Settings/Store.lua:550`).
  - The two profile systems are independent: a character has an options profile and a filter profile (`Settings/Store.lua:11,545-553`).
  - `Store.Load` creates the current profile's table every load, so an empty `Profiles.Default = {}` exists for every account (`Settings/Store.lua:551`).
  - An object is saved only if it was built this session (`Settings/Store.lua:361-364`). Its stored diff is replaced by `Diff(object, default)`, which can be nil and then removes the key (`:366`).
  - `filters.SortBy.Criteria` defaults to the localised `addon.L["Default"]` (`Filters.lua:36`), so the saved diff depends on the client language.
  - Migration 1 rewrites `eventReminders.worldEvents[5175]` as `true` even when that equals the default (`Settings/Migrations.lua:63`), and raw `check.Move` writes bypass the store's default-pruning (`Settings/Check.lua:201-206`).
  - Migration 4's failure record has no `Touched`, so the store tracks nothing for it (`Settings/Migrations.lua:369-378`).
- **See also:** SET-171

### SV-003 KrowiAF_Options
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only in `Settings/Migrations.lua:422-423,115` and `Settings/Check.lua:88,122`; assigned back at `Settings/Migrations.lua:436`; listed, with no key handed out, in `SavedVariables/Legacy.lua:6-13` (SV-032)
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
- **Lifetime:** saved (`KrowiAF_Options`, account; per AceDB profile). Set to nil once migration 1 passes with clearing on (`Settings/Migrations.lua:130-131,251,197,436`).
- **Writers:** `migrations.Load` reassigns it from `sv.Options`: unchanged, or nil after `Clear` (`Settings/Migrations.lua:436`). No other writer was found.
- **Readers:** `ReadOld` copies `profiles` (`Settings/Migrations.lua:114-118`); `check.Old` reads `profileKeys` and walks the rest for unread leaves (`Settings/Check.lua:81-130`).
- **Flags:** DUPLICATE (of SV-002 `Options` while migration 1 has not passed) ; LEAK (while migration 1 fails or waits, the table is kept but nothing reads it except the retry at the next addon version, `Settings/Migrations.lua:216-228`)
- **Notes:**
  - Old value paths with no row in `Renames` ("no-row") are not carried and do not fail; they are logged and lost at the clear (`Settings/Check.lua:169-198,225-228`).
  - Account-scope keys are carried only from the profile of the character that logs in first after the update. The same keys in other profiles are not carried ("account") (`Settings/Renames.lua:193`, `Settings/Check.lua:192-195`).
  - The Legion Assault merge runs on a copy, never on this table (`Settings/Migrations.lua:115-116`).

### SV-004 KrowiAF_SavedData
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; owner `SavedVariables/SavedData.lua:11-51` (SV-025); loaded at `Settings/Migrations.lua:443`. On a first install migration 4 makes it (`Settings/Conversion.lua:363-368`), or the owner's load does (`SavedVariables/Owner.lua:174-184`, `Create`).
- **Clients:** Retail, Classic. `EventObservations` is written on Retail only (`Features/EventReminders/Data/EventObserver.lua:240`).
- **Shape:** account-wide addon state, format version 1 (`SavedVariables/SavedData.lua:14`). Per-character data inside it is keyed by player GUID (`CharacterList`); each character carries the registry's `Id`, by which `KrowiAF_Achievements` keys its records (SV-007). Every top-level key is declared with the one file that may write it; the core's in `SavedVariables/SavedData.lua:23-36`, the features' own through `DeclareKey` while their files load (`Features/EventReminders/Data/EventObserver.lua:5`, `Features/PopOut/AchievementPopout.lua:9-10`).
  ```
  {
    Version = 1,                                         -- the format; stamped by migration 4 (Settings/Conversion.lua:388); see Notes for its double use
    NextCharacterId = 4,                                 -- the next id to give; starts at 1, only grows (SavedVariables/SavedData.lua:78-87; Settings/Conversion.lua:66)
    CharacterList = {
      ["Player-1084-0A1B2C3D"] = {
        Id = 1,                                          -- registry id, never reused (SavedVariables/SavedData.lua:78-87,128-143)
        Name = "Krowi", Realm = "Frostmane",             -- UnitFullName (SavedVariables/SavedData.lua:101-102)
        Class = "DRUID",                                 -- class file (SavedVariables/SavedData.lua:103)
        Faction = 1|2|nil,                               -- KrowiAF.Enum.Faction (Alliance 1, Horde 2; Api/AchievementDataApi.lua:4-7); nil for Neutral (SavedVariables/SavedData.lua:104)
        Points = 12345,                                  -- -1 new; reset to 0 and summed at each cache walk (SavedVariables/SavedData.lua:105,123-126,146-148; Data/AchievementCache.lua:84-86,241-242)
        Ignore = true?,                                  -- SavedVariables/SavedData.lua:166-175
        ExcludeFromHeaderTooltip = true?, ExcludeFromEarnedByAchievementTooltip = true?, ExcludeFromMostProgressAchievementTooltip = true?  -- SavedVariables/SavedData.lua:152-175; Features/DataManager/Characters.lua:13-17
      }
    },
    ExcludedAchievements = { [achievementId] = true }?,  -- nil when empty (SavedVariables/SavedData.lua:180-208)
    Tabs = { [i] = { AddonName = "Blizzard_AchievementUI", Name = "Achievements", BindingName = "TOGGLEACHIEVEMENT" } },  -- Api/TabDataApi.lua:33
    TabKeys = { [i] = "Blizzard - Achievements" },       -- localised display text, parallel to Tabs (Api/TabDataApi.lua:34)
    FirstTimeSetUp = { AchievementTabsSwitched = true, YBindingPending = true? },     -- Gui/Gui.lua:388-393,431
    RememberLastPosition = {
      AchievementWindow = { X = 96, Y = -116, Point = nil },  -- Gui/Gui.lua:15-18; Gui/MovableFrames.lua:51-55 writes {X, Y, Point}
      Calendar = { X = 150, Y = -80 },                       -- Gui/AchievementCalendar/Frame/FrameMixin.lua:275-278
      TextFrame = { X = 0, Y = 0, Point = "CENTER" },        -- Gui/TextFrame/TextFrameMixin.lua:54-58
      DataManager = {...}                                    -- legacy, dropped by migration 2
    },
    OptionsWindow = {                                                     -- Options/Window/Window.lua:15-19
      Seen = { [sectionId] = "107.1" },                                   -- Options/Window/Window.lua:122
      LastSection = "general",                                            -- Libs/Krowi_Options/WindowPage.lua:155
      Window = { Point = {p, rp, x, y}, Size = {w, h}, PaneCollapsed, SearchAll, SearchBroad, WideView, Changed = time() }  -- Libs/Krowi_Options/Krowi_Options.lua:66-71,229-287
    },
    EventObservations = {                                                 -- declared by Features/EventReminders/Data/EventObserver.lua:5; written at :36-41,75-84
      [regionId] = { [familyKey] = { Seen = { {Start = epoch, Id = areaPoiId, Name = string?} },  -- max 64 (Features/EventReminders/Data/EventObserver.lua:17,182-186)
                                     Anchor = epoch?, RotationAnchor = epoch?, Definition = any? } }   -- Features/EventReminders/Data/EventObserver.lua:147
    },
    AchievementPopouts = { [achievementId] = { Point, RelativePoint, X, Y, Width?, SnappedParentId? } },  -- declared Features/PopOut/AchievementPopout.lua:9; written :24-26,88-92,146-155,182-210
    LastPopoutPosition = { Point, RelativePoint, X, Y, AchievementId },   -- declared Features/PopOut/AchievementPopout.lua:10; written :212-219
    -- runner keys, read and cleared only by migration 1: Build, Version (as the old integrity manager's mark), Fixes = { MergeLegionAssaultToggles = true },
    --   Verifications = { AchievementsData = true }                       -- SavedVariables/SavedData.lua:38; Settings/Migrations.lua:90-104,130-134,211
    -- retired keys, reported in debug mode by the owner, deleted only by migration 1 (the first eleven) or migration 4 (the rest):
    --   CalendarEventsCache, CalendarEventsCacheTest, DFHashVerify, VerifyHash, ElvUISkin, GW2_UISkin, FeaturesTutorial, WatchedAchievements,
    --   ActiveEvents, DebugTable, AlertSystem, Characters, BrowsingHistory, ActiveEventPopUpsShown, ActiveEventChatMessagesShown,
    --   UpcomingCalendarEventPopUpsShown, UpcomingCalendarEventChatMessagesShown, PopoutHideDebug, PopoutLifecycleLog   -- SavedVariables/SavedData.lua:39-49
  }
  ```
- **Default:** made at `ADDON_LOADED`: on a first install migration 4 puts `{CharacterList = {}, NextCharacterId = 1, Version = 1}` in place (`Settings/Conversion.lua:363-368,388`, `Settings/Migrations.lua:438`); the owner's load makes `{Version = 1}` if the table is still nil and adds `CharacterList = {}` when absent (`SavedVariables/Owner.lua:174-184,210-212`, `SavedVariables/SavedData.lua:21`). Every other key is created by its first writer through `Table`, `Set` or a write function.
- **Lifetime:** saved (`KrowiAF_SavedData`, account; `CharacterList` per GUID; `EventObservations` per region; `RememberLastPosition`, `AchievementPopouts` and `OptionsWindow` account-wide). Below format 1 (migration 4 not run or failed), `CharacterList` and `NextCharacterId` live on an unsaved stand-in for the session while the rest stays live (`SavedVariables/SavedData.lua:18`, `SavedVariables/Owner.lua:185-209`; SV-M39). A file whose `Version` is above 1 is left untouched and the whole table is a stand-in (`SavedVariables/Owner.lua:162-173`).
- **Writers:**
  - The registry: `Upsert` (`SavedVariables/SavedData.lua:91-107`), called at `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:79`) and at each cache walk (`Data/AchievementCache.lua:241`); `Register` (`SavedVariables/SavedData.lua:110-121`, from `Settings/Migrations.lua:452`); `AddPoints` and `ResetPoints` (`SavedVariables/SavedData.lua:123-126,146-148`, from `Data/AchievementCache.lua:84-86,242`); `Delete` (`SavedVariables/SavedData.lua:130-143`, from `Features/DataManager/Characters.lua:118-121`); `SetCharacterShown` and `SetCharacterIgnored` (`SavedVariables/SavedData.lua:152-175`, from `Features/DataManager/Characters.lua:90-107`); `PutImportedCharacter` (`SavedVariables/SavedData.lua:252-265`, from `Features/DataManager/Transfer.lua:125`)
  - Exclusions: `Exclude` and `Include` (`SavedVariables/SavedData.lua:180-194`, from `Objects/Achievement.lua:137-145`); `DropUnknownExcluded` (`:197-199`, from `Data/SpecialCategories.lua:38`); `ClearExcluded` (`:202-208`, from `Data/SpecialCategoryAchievements.lua:244`, `Options/Layout.lua:207,218`)
  - Tabs: `GetIndexOrInsertTab` through `Table("Tabs")` and `Table("TabKeys")` (`Api/TabDataApi.lua:24-38`); `RemoveAddonTabs` (`SavedVariables/SavedData.lua:214-222`, from `Gui/Gui.lua:340`)
  - `TabsOrderGetActiveKeys` through `Table("FirstTimeSetUp")` (`Gui/Gui.lua:380-398`), `MoveYToMicroButtonTab` (`Gui/Gui.lua:419-432`)
  - Positions: `SetPosition` (`SavedVariables/SavedData.lua:225-232`), from `ResetAchievementWindowPosition` (`Gui/Gui.lua:14-20`), `MakeMovable` OnMouseUp (`Gui/MovableFrames.lua:45-57`), the calendar's and the text frame's `ResetPosition` (`Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`, `Gui/TextFrame/TextFrameMixin.lua:53-60`); `SetFrameToLastPosition` makes the empty `RememberLastPosition` through `Table` (`Gui/Gui.lua:444`)
  - Event observations: `EventObserver` through `Table("EventObservations")` (`Features/EventReminders/Data/EventObserver.lua:36-41,75-84,147,177-186`)
  - Pop Out through `Table("AchievementPopouts")` and `Set("LastPopoutPosition")` (`Features/PopOut/AchievementPopout.lua:24-26,88-92,146-155,182-219,256-275`)
  - Options window `Saved` through `Table("OptionsWindow")` (`Options/Window/Window.lua:15-19,122`), Krowi_Options `SetShared` and `WriteShared` (`Libs/Krowi_Options/Krowi_Options.lua:271-287`), `LastSection` (`Libs/Krowi_Options/WindowPage.lua:155`)
  - Migrations 1, 2 and 4 (`Settings/Migrations.lua:74-107,130-135,286-290`; `Settings/Conversion.lua:344-404`)
  - Test seams only: `RestoreExcluded`, `RestoreCharacter` (`SavedVariables/SavedData.lua:235-247`, from `Tests/SpecialCategories.lua:567`, `Tests/DataManager.lua:123`)
- **Readers:**
  - Tabs and TabKeys: `Api/API.lua:44`, `Api/TabDataApi.lua:26,92,106`, `Globals.lua:293-300`, `Gui/Gui.lua:359-367,383,397,405`, `Icon.lua:20`, `Options/General.lua:50`, `Options/Layout.lua:1066-1067`, `Options/Window/Help/ShowMe.lua:177`, `Options/Window/Source.lua:405`, `Tests/Timeline.lua:1065`
  - FirstTimeSetUp: `Gui/Gui.lua:390,403,420-421`
  - RememberLastPosition: `Gui/Gui.lua:444-451`
  - ExcludedAchievements: `Data/SpecialCategories.lua:29-42`, `Options/Layout.lua:210-215`
  - CharacterList: `Data/AchievementCache.lua:91`, `SavedVariables/Achievements.lua:40-42`, `Features/DataManager/Characters.lua:52,98`, `Features/DataManager/Options.lua:63-65`, `Features/DataManager/Transfer.lua:41,120,214`, `Gui/AchievementTooltip/BlizzardDefault.lua:51,56`, `Gui/AchievementTooltip/MostProgress.lua:100,135`, `Gui/WindowFrames/AchievementFrameHeader.lua:37,234`
  - The registry's lookups through `IdOf` (SV-026): `SavedVariables/Achievements.lua:38`, `Data/SpecialCategories.lua:51`, `Features/DataManager/Transfer.lua:18`, `Gui/AchievementTooltip/MostProgress.lua:48`
  - EventObservations: `Features/EventReminders/Data/EventObserver.lua:230-236,300-302`
  - Pop Out: `Features/PopOut/AchievementPopout.lua:88,103,117,150,162,232-285`
  - OptionsWindow: `Options/Window/Window.lua:36,50`, `Libs/Krowi_Options/Krowi_Options.lua:229-238,258-268`
  - Migration 1 (`Settings/Migrations.lua:75-106,210-211`); migration 4 (`Settings/Conversion.lua:42-67`)
  - The owner's load: `Version` and the report of undeclared and retired keys (`SavedVariables/Owner.lua:153-230`)
  - Test suites, read and restore only: `Tests/DataManager.lua:91-125`, `Tests/EventSources.lua:113`, `Tests/Options.lua:781`, `Tests/SpecialCategories.lua:150,201,552,567`, `Tests/Timeline.lua:1065`; the write check copies the whole table (`Tests/SavedWrites.lua:44-51`)
- **Flags:** LEAK (`RememberLastPosition.TextFrame` only ever holds the reset constant, because the text frame has no `window.rememberPosition.textFrame` setting and so its drag never saves, `Gui/MovableFrames.lua:47-50`, `Gui/TextFrame/TextFrameMixin.lua:16,53-60`) ; LEAK (`Tabs` and `TabKeys` rows of addons no longer loaded stay when the current options profile has no saved `tabs.order` entry for them; see Notes) ; LEAK (a top-level key no code declares is only reported in debug mode and never deleted, `SavedVariables/Owner.lua:213-223`) ; DUPLICATE (of `Tabs[i]`: `TabKeys[i]` is its display string, `Api/TabDataApi.lua:33-35`) ; DUPLICATE (of SV-002 `ProfileOf` keys: character identity is stored here by GUID with `Name` and `Realm`, and there as `"<name> - <realm>"`, `Settings/Store.lua:542`) ; UNCLEAR (Hypothesis: `Tabs[i].BindingName` is a cache of the tab's registration data; it is read only for the Y-key move, `Gui/Gui.lua:405`, and never updated after insert, `Api/TabDataApi.lua:32-36`)
- **Notes:**
  - **Version's double use.** Before migration 1 has run, `Version` is the old integrity manager's mark, which the owner ignores while `KrowiAF_Settings.Version` < 1 (`SavedVariables/SavedData.lua:16`, `SavedVariables/Owner.lua:156-158`). Migration 1's `Clear` deletes it (`Settings/Migrations.lua:133`). Migration 4 then writes it as the format version, and writes it again when it finds `KrowiAF_Achievements` already converted (`Settings/Migrations.lua:336-339`), which covers a deleted settings store that makes migration 1 run and clear it again.
  - **Tab rows outlive their addon.** `AssignProperTabsOrder` walks only the addons that `addon.Settings.Entries("tabs.order")` lists. That is every default registered this session plus every saved entry of the current options profile (`Gui/Gui.lua:328`, `Settings/Store.lua:305-317`). A tab addon not loaded this session has no registered default, so its `Tabs` and `TabKeys` rows are removed only when the current profile saved a non-default order for it (`Gui/Gui.lua:337-340`). `tremove` shifts every later index (`SavedVariables/SavedData.lua:214-222`). The index-valued settings `window.microButtonTab` and `window.tabPriority.tab` (`Settings/Declarations.lua:104,111`) and other profiles' `tabs.order` entries are not shifted with it. `Globals.lua:293-299` repairs only `microButtonTab > #Tabs`.
  - `TabKeys` texts are localised once, when the tab is first inserted (`Api/TabDataApi.lua:34`), and are never refreshed.
  - **Name and realm from a GUID.** Migration 1 and the Data Manager import fill a missing `Name` and `Realm` from the GUID. For `"Player-<server id>-<hex id>"`, the captures are `"Player"`, `<server id>` and `<hex id>`. `Realm` therefore becomes the numeric server id and `Name` the hex player id, not the real names (`Settings/Migrations.lua:83-85`, `SavedVariables/SavedData.lua:261-263`).
  - `CharacterList[guid].Realm` comes from `UnitFullName` (`SavedVariables/SavedData.lua:102`) and `ProfileOf` keys from `GetRealmName` (`Settings/Store.lua:542`). Whether the two spell a realm differently (spaces) is not verified here.
  - **Ids.** Migration 4 numbers the existing characters 1..n in sorted GUID order (`Settings/Conversion.lua:52-66`); a later character gets `NextCharacterId` at its first `Upsert` or `Register` (`SavedVariables/SavedData.lua:78-87`). A deleted character's id is never given again; the character gets a new id if it logs in again (`SavedVariables/SavedData.lua:128-143`, `Features/DataManager/Characters.lua:116-117`). An import keeps the id the GUID already has (`SavedVariables/SavedData.lua:256-260`).
  - The four event reminder `*Shown` lists, `PopoutHideDebug` and `PopoutLifecycleLog` are no longer written; they live in memory (`Features/EventReminders/AlertSystem.lua:5-13`) or are gone, and migration 4 deletes the saved copies (`Settings/Conversion.lua:337-338,383-387`). `BrowsingHistory` and `Characters` likewise.
  - The Pop Out tables are account-wide, but `popOut.persistAcrossSessions`, `popOut.rememberSize` and `popOut.rememberLastPosition` are profile settings (`Features/PopOut/AchievementPopout.lua:12-22`). Saved pop-outs reopen on any character whose profile has persistence on (`Features/PopOut/AchievementPopout.lua:227-251`).
  - `RememberLastPosition` is account-wide while its toggles are per options profile, as the code's own comment says (`Options/Layout.lua:343-346`). `SetFrameToLastPosition` uses the saved place whether the toggle is on or not (`Gui/Gui.lua:439-452`).
  - `MapVerifier` calls `SetFrameToLastPosition(self, "MapVerifier")` (`Gui/MapVerifier/MapVerifierMixin.lua:1256`), but no writer of `RememberLastPosition.MapVerifier` was found. Its `ResetPosition` writes nothing (`Gui/MapVerifier/MapVerifierMixin.lua:1266-1269`).
  - `KrowiAF_SavedData.OptionsWindow.Window` is written whole into every Krowi addon's own table on each change; the newest `Changed` wins (`Libs/Krowi_Options/Krowi_Options.lua:255-287`). It is a DUPLICATE across addons by design.
  - Features declare their keys while their files load, also when switched off, so their saved data is not reported as undeclared (`SavedVariables/SavedData.lua:5-6`, `Features/PopOut/AchievementPopout.lua:8-10`).

### SV-005 KrowiAF_Filters
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only at `Settings/Migrations.lua:422-423` and `Settings/Check.lua:89-90,123`; assigned back at `Settings/Migrations.lua:436`; listed in `SavedVariables/Legacy.lua:6-7` (SV-032)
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
- **Writers:** `migrations.Load` reassigns it (`Settings/Migrations.lua:436`).
- **Readers:** `check.Old` and `check.Records`. Each profile's leaves move verbatim under `Filters.Profiles[name].filters.<old path>` (`Settings/Check.lua:89-90,140-144,187-188`).
- **Flags:** DUPLICATE (of SV-002 `Filters.Profiles[*].filters` while migration 1 has not passed) ; LEAK (the working flags `Ignore` and `Refresh` were written onto the live tables and saved, `Settings/Migrations.lua:294-298`; migration 3 drops them from the new store, not from this table)
- **Notes:** A filter-profile choice of `"Default"` is not written to `ProfileOf` (`Settings/Check.lua:204`).

### SV-006 KrowiAF_SearchOptions
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; read only at `Settings/Check.lua:91,124-129`; assigned back at `Settings/Migrations.lua:436`; listed in `SavedVariables/Legacy.lua:6-7` (SV-032)
- **Clients:** Retail, Classic
- **Shape:** the legacy AceDB search toggles, read only.
  ```
  { profileKeys = { ["<name> - <realm>"] = "Default" },
    profiles = { Default = { SearchIds = false, SearchNames = true, SearchDescriptions = true, SearchCriteria = false, SearchRewards = false } } }
  ```
- **Default:** nil on installs that never had it.
- **Lifetime:** saved (`KrowiAF_SearchOptions`, account). Only `profiles.Default` is read (`Settings/Check.lua:91`). Nil once migration 1 passes (`Settings/Migrations.lua:131`).
- **Writers:** `migrations.Load` (`Settings/Migrations.lua:436`)
- **Readers:** `check.Old` and `check.Records` copy `profiles.Default`'s leaves into every old filter profile, or into "Default" when there is none (`Settings/Check.lua:94-101,145-147`).
- **Flags:** DUPLICATE (of SV-002 `Filters.Profiles[*].search` while migration 1 has not passed)
- **Notes:**
  - Any other search profile, and any `profileKeys` value other than "Default", is an "unread" leaf. Every such leaf is a failing record (`Settings/Check.lua:124-129`).
  - The search toggles followed no profile before; now they follow the filter profile (`SearchOptions.lua:16-17`).

### SV-007 KrowiAF_Achievements
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; owner `SavedVariables/Achievements.lua:15-36` (SV-027); loaded at `Settings/Migrations.lua:444`; made by migration 4 on a first install (`Settings/Conversion.lua:373-374`) or by the owner's load (`SavedVariables/Owner.lua:174-184`)
- **Clients:** Retail, Classic
- **Shape:** per-achievement completion and progress for every character the account logged in with (or imported), format 2 (`SavedVariables/Achievements.lua:5-12,18`). Every per-character record is keyed by the registry's character id (`KrowiAF_SavedData.CharacterList[guid].Id`, SV-004); the owner's functions take GUIDs and map them through `IdOf` (`SavedVariables/Achievements.lua:38`). Format 1 (no `Version`) keyed the same records by GUID and also saved `LastCompleted`.
  ```
  {
    Version = 2,                                  -- Settings/Conversion.lua:210,381; SavedVariables/Owner.lua:179-182 on a new table
    Completed = {
      [5313] = {
        FirstCompletedOn = 1700000000,            -- noon local time of the earliest earn date seen (SavedVariables/Achievements.lua:44-53,65-66)
        IsAccountWide = true?,                    -- read only (SavedVariables/Achievements.lua:137-139); see Flags
        EarnedBy = { [1] = 1700000000, [3] = 1710000000 }   -- by character id; absent for account-wide achievements; {} when only others earned it (:67-75)
      }
    },
    NotCompleted = {
      [5313] = {                                  -- the achievement's row, slot n for character id n
        [1] = false,                              -- earned by that character, or no entry (conversion fill, SetEarnedBy)
        [2] = true,                               -- not earned, no criteria progress saved
        [3] = { [1] = 12, [2] = true },           -- not earned: criteria progress by criteria index; quantity when reqQuantity > 1, else completed flag (Data/AchievementCache.lua:58-61)
        -- nil: never written, or cleared by Ignore or Delete
      }
    },
    Watched = { [achievementId] = { AccountWide = true?, [characterId] = true? } }   -- SavedVariables/Achievements.lua:290-321
  }
  ```
- **Default:** `{Completed={}, NotCompleted={}, Watched={}}` with `Version = 2` on a new table (`SavedVariables/Achievements.lua:24-28`, `SavedVariables/Owner.lua:174-184`, `Settings/Conversion.lua:206-214`), at `ADDON_LOADED` (`Krowi_AchievementFilter.lua:24`).
- **Lifetime:** saved (`KrowiAF_Achievements`, account; character parts keyed by character id). The logged-in character's parts are rewritten on every cache walk: the login load and re-walks from the Data Manager (`Data/AchievementCache.lua:221-258`, `Features/DataManager/Characters.lua:104-107`), and per earn (`Data/AchievementCache.lua:286-294`). Below format 2 (migration 4 not run or failed) the whole table is left in its old shape and the owner works on an unsaved stand-in for the session (`SavedVariables/Achievements.lua:19-21`, `SavedVariables/Owner.lua:187-199`; SV-M39, SV-M40). Above format 2 likewise (`SavedVariables/Owner.lua:162-173`).
- **Writers:**
  - `SetEarnedBy`, `SetNotEarnedBy` and `SetCriteriaProgress` (`SavedVariables/Achievements.lua:56-128`), called from `Data/AchievementCache.lua:57-60,83` and `Features/DataManager/Transfer.lua:132-143`
  - `ClearNotCompletedForCharacter` (`SavedVariables/Achievements.lua:201-206`), from `Features/DataManager/Characters.lua:101`; `ClearCompletedForCharacter` (`:194-199`), no caller found
  - `DeleteCharacter` (`SavedVariables/Achievements.lua:209-221`), from the registry's `Delete` (`SavedVariables/SavedData.lua:138`)
  - `SetWatched` (`SavedVariables/Achievements.lua:290-321`, from `Objects/Achievement.lua:147-153` and `Data/SpecialCategories.lua:87-91`), `CopyWatchedToCharacter` (`:282-288`, from `Data/SpecialCategories.lua:94-101`), `DropWatched` (`:330-332`, from `Data/SpecialCategories.lua:63`)
  - `RestoreWatched` (`SavedVariables/Achievements.lua:343-345`): the stand-in Watch List while unconverted (`Settings/Migrations.lua:449-453`), and the special suite's teardown (`Tests/SpecialCategories.lua:566`); `RestoreRecord` (`:336-339`), test only (`Tests/DataManager.lua:124-125`)
  - Migration 1 (`Settings/Migrations.lua:90-106`); migration 4 (`Settings/Conversion.lua:372-382`)
- **Readers:**
  - `IsEarnedById`, `IsEarnedByCharacter`, `GetEarnedByCharacter` and `GetEarnedByCharacterWithinDateRange` (`SavedVariables/Achievements.lua:131-175`)
  - `GatherCharacter` (`Features/DataManager/Transfer.lua:17-57`)
  - `Gui/AchievementTooltip/BlizzardDefault.lua:33,74`, `Gui/AchievementTooltip/MostProgress.lua:47-48,96`, `Gui/AchievementTooltip/OtherFaction.lua:17`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:463`
  - `LoadWatchedAchievements` (`Data/SpecialCategories.lua:45-66`), `ClearWatchedAchievements` (`Data/SpecialCategories.lua:87-91`)
  - `IsWatchedBy` (`SavedVariables/Achievements.lua:324-327`): no caller found
  - Migration 4 reads the old shape (`Settings/Conversion.lua:69-193`); `StandInWatched` reads the old `Watched` while unconverted (`Settings/Conversion.lua:407-427`)
  - Test suites, read and restore only: `Tests/DataManager.lua:92-93,112-113,124-125`, `Tests/Options.lua:779`, `Tests/SpecialCategories.lua:138,200,551,566`; the write check copies the whole table (`Tests/SavedWrites.lua:44-51`)
- **Flags:** UNCLEAR (Hypothesis: older versions wrote `Completed[id].IsAccountWide`. `IsEarnedById` returns `FirstCompletedOn` when it is set, `SavedVariables/Achievements.lua:137-139`, and migration 4 carries it over, `Settings/Conversion.lua:83-87`, but no writer on a saved record was found; `achievement.IsAccountWide` at `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:528` is the runtime object. Without it, an account-wide achievement's record has no `EarnedBy`, so `IsEarnedById` returns `false`, `SavedVariables/Achievements.lua:67-69,141-142`. The Earned By tooltip handles account-wide achievements before calling it, `Gui/AchievementTooltip/BlizzardDefault.lua:65-72`) ; DUPLICATE (of the earliest `EarnedBy` date: for non-account-wide achievements `FirstCompletedOn` equals it, `SavedVariables/Achievements.lua:66,75`) ; LEAK (dead data: a row slot that turned `false` on an earn, and a row with no `true` or table slot left, is never removed, `SavedVariables/Achievements.lua:77-81,186-192`; the conversion writes `false` into every id gap below a row's highest id, `Settings/Conversion.lua:150-156`)
- **Notes:**
  - **Rows.** A row converted by migration 4 is a dense array up to its highest id, `false` in the gaps (`Settings/Conversion.lua:150-156`). Runtime writes leave holes: `nil` after Ignore or Delete (`SavedVariables/Achievements.lua:186-192`), so a row is read by id and never with `#` (`SavedVariables/Achievements.lua:8-11`).
  - **Progress kept in place.** A walk no longer resets the slot: `SetNotEarnedBy` keeps an existing progress table and only drops indexes above the achievement's current criteria count; a count of 0 turns it into `true` (`SavedVariables/Achievements.lua:87-112`). `SetCriteriaProgress` then overwrites indexes 1..n (`:114-128`). An import starts the slot over (`fresh`, `Features/DataManager/Transfer.lua:139`).
  - **Earned.** When the character earns it, its slot becomes `false` if it was `true` or a table (`SavedVariables/Achievements.lua:77-81`); before format 2 the entry was deleted.
  - An ignored character keeps its `Completed` dates and points; only its progress is deleted (`Features/DataManager/Characters.lua:94-102`). Its slots are not written while it is ignored (`SavedVariables/Achievements.lua:90,117`, `Data/AchievementCache.lua:91`), nor for account-wide achievements.
  - On Retail, migration 1 strips account-wide ids from the `NotCompleted` records once (`Settings/Migrations.lua:89-106`); Classic keeps them.
  - `GetEarnedByCharacter` returns every completed achievement, including ones only other characters earned, dated with `FirstCompletedOn` (`SavedVariables/Achievements.lua:149-159`). The summary's last-completed list and the calendar read it (`SavedVariables/Achievements.lua:249-260`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:463`).
  - `CopyWatchedToCharacter` adds the current id to every `Watched` id, including ids only another character watched (`SavedVariables/Achievements.lua:282-288`).
  - **Watch list visibility.** Which list shows depends on the profile setting `categories.watchList.characterSpecific` (`SavedVariables/Achievements.lua:301-315`, `Data/SpecialCategories.lua:50-61`), so switching options profile changes the shown Watch List.
  - **Watched clean-up timing.** `LoadWatchedAchievements` deletes any watched id not in `addon.Data.Achievements` when it runs (`Data/SpecialCategories.lua:62-64`). Whether ids the cache adds later as uncategorized (`Data/AchievementCache.lua:24-26,76-79`) are present then was not verified.
  - **Import dates.** Import writes earn dates with `wasEarnedByMe = true`; the account-wide flag comes from the importing client (`Features/DataManager/Transfer.lua:128-136`). An import over an existing character keeps its id (`SavedVariables/SavedData.lua:256-260`) and does not clear that id's older `EarnedBy` dates or the slots of achievements the export does not list; an older earn date wins (`SavedVariables/Achievements.lua:75`).
  - The export strips the `Id` and writes a `true` slot as `{}` (`Features/DataManager/Transfer.lua:13-57`), so the exchange text holds no ids.
  - `LastCompleted` is no longer saved; it is in memory (SV-028), and migration 4 deletes the saved one (`Settings/Conversion.lua:380`).
- **See also:** DATA-042

### SV-008 KrowiAF_MapVerifier
- **Category:** PERSISTED
- **Location:** `Krowi_AchievementFilter.toc:7`; owner `SavedVariables/MapVerifier.lua:6-29` (SV-031); loaded at `Settings/Migrations.lua:446`; made by `Whole` (`SavedVariables/MapVerifier.lua:22-29`) at the tool's first `GetData()` (`Gui/MapVerifier/MapVerifierMixin.lua:77-89`)
- **Clients:** Retail, Classic (`Gui/FilesModern.xml:17`, `Gui/FilesClassic.xml:16`)
- **Shape:** a debug-only maintainer tool's state (it opens only in debug mode, `Gui/MapVerifier/MapVerifierMixin.lua:1273-1280`), format version 1 (`SavedVariables/MapVerifier.lua:10`).
  ```
  { Version = 1?,                                                          -- only when it existed when migration 4 ran (Settings/Conversion.lua:392-394)
    Cursor = 1, RangeStart = 1, RangeEnd = 3000,                           -- Gui/MapVerifier/MapVerifierMixin.lua:8-9,79-81
    Maps = { [uiMapId] = "Zone"|"City"|"Continent"|"Dungeon"|"Raid"|"Delve"|"ClassHall"|"Battleground"|"Scenario"|"Error"|"StartingZone"|"TaxiAndAdventure"|"Skip" },  -- Gui/MapVerifier/MapVerifierMixin.lua:47-51,335
    Expansions = { [uiMapId] = "Vanilla"|...|"Midnight"|"Cross" },        -- Gui/MapVerifier/MapVerifierMixin.lua:69-73,355
    Links = { [uiMapId] = primaryUiMapId }, ParentOverrides = { [uiMapId] = uiMapId },
    NameOverrides = { [uiMapId] = string }, Comments = { [uiMapId] = string } }
  ```
- **Default:** `{}` from `Whole` (`SavedVariables/MapVerifier.lua:22-29`), then the fields of the shape above from `GetData()` (`Gui/MapVerifier/MapVerifierMixin.lua:77-89`)
- **Lifetime:** saved (`KrowiAF_MapVerifier`, account). A file whose `Version` is above 1 is left untouched and the tool works on a stand-in (`SavedVariables/Owner.lua:162-173`).
- **Writers:** `NavigateTo`, `SetVerdict` and `SetExpansion` (`Gui/MapVerifier/MapVerifierMixin.lua:327-370`); the button handlers (`Gui/MapVerifier/MapVerifierMixin.lua:707-1225`); `ImportCSV` (`Gui/MapVerifier/MapVerifierMixin.lua:636-642`); `OnShow` (`Gui/MapVerifier/MapVerifierMixin.lua:1259-1262`); migration 4 stamps `Version` (`Settings/Conversion.lua:392-394`)
- **Readers:** `BuildValidIdsCache`, `FindNext` and `UpdateDisplay` (`Gui/MapVerifier/MapVerifierMixin.lua:96-319`); `BuildExportCSV` (`Gui/MapVerifier/MapVerifierMixin.lua:395-428`); the owner's load (`SavedVariables/Owner.lua:153-230`)
- **Flags:** none
- **Notes:** Its canonical copy is a repo file, which the import replaces it with and the export writes back (`Gui/MapVerifier/MapVerifierMixin.lua:372-375`). It is never created for a player who does not open the tool. `Whole` assigns the global itself and never sets `Version` (`SavedVariables/MapVerifier.lua:22-29`).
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
- **Notes:** With it false, migration 1 runs every load without setting `Version` or clearing the old tables, and no later migration runs (`Settings/Migrations.lua:16-19,394-395`).

### SV-010 migrations.Log
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:22,25-27`
- **Clients:** Retail, Classic
- **Shape:** an array of text lines, e.g. `"migration 4: 12 characters, 0 entries skipped, 3 orphans dropped"` (`Settings/Migrations.lua:353`).
- **Default:** `{}` (`Settings/Migrations.lua:22`)
- **Lifetime:** session
- **Writers:** `Log` (`Settings/Migrations.lua:25-27`), from `Settings/Migrations.lua:105,138,160-163,192,213,219,226,241,252,259,340,353,382,387`
- **Readers:** `Diagnostics.Load` prints each line in debug mode (`Diagnostics.lua:41-43`)
- **Flags:** none
- **Notes:** The owners keep their own log lines apart (SV-023), printed right after these (`Diagnostics.lua:45-49`).

### SV-011 migrations.Failed
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:23`
- **Clients:** Retail, Classic
- **Shape:** nil, or a reference to `KrowiAF_Settings.MigrationFailed` (SV-002) when migration 1 failed or waits.
- **Default:** nil (`Settings/Migrations.lua:23`)
- **Lifetime:** session
- **Writers:** `Settings/Migrations.lua:201,218,225,240,258`. A failure of migration 2, 3 or 4 does not set it (`Settings/Migrations.lua:369-384`); migration 4 sets `migrations.ConversionFailed` instead (SV-036).
- **Readers:** `LoadPlayerLogin` prints the "Settings Move Failed" line once per session (`Krowi_AchievementFilter.lua:82-84`)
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
- **Flags:** DUPLICATE (the same ten names, with `AlertSystem`, are in the owner's `Retired` list, `SavedVariables/SavedData.lua:43-46`)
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
- **Location:** `Settings/Migrations.lua:360-365`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [1] = { Name = "the old settings moved into the settings store", Own = RunFirst },
    [2] = { Name = "the Data Manager window's saved values dropped", Run = DropDataManagerWindow },
    [3] = { Name = "the filters' working flags dropped", Run = DropFilterFlags },
    [4] = { Name = "the saved data converted to character ids", Run = ConvertSavedData, Tell = true } }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `migrations.Run` (`Settings/Migrations.lua:398-417`); `RunStep` reads `Tell` (`Settings/Migrations.lua:379-381`)
- **Flags:** none
- **Notes:** Entry n sets `Version` n. Only entry 1 may be `Own` (`Settings/Migrations.lua:357-359`). `Tell` makes a failure reach the player through `migrations.ConversionFailed` (SV-036).

### SV-017 context (migrations.Load)
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:425-433`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { Character = "<UnitName> - <GetRealmName>", AddonVersion = addon.Metadata.Version,
    IsMainline = addon.Util.IsMainline, IsAccountWide = function(id) -> bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT }
  ```
- **Default:** built at each call of `migrations.Load` (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:24`)
- **Lifetime:** session (local to one call)
- **Writers:** `migrations.Load` (`Settings/Migrations.lua:425-433`); `Retry` wraps it with the first run's character (`Settings/Migrations.lua:170`)
- **Readers:**
  - `RunFirst`, `SavedDataSteps` and `Retry` (`Settings/Migrations.lua:91-98,206-261,168-203`); `RunStep` (`Settings/Migrations.lua:378`)
  - `check.Old` reads `Character` (`Settings/Check.lua:93`)
- **Flags:** none
- **Notes:** Calls `UnitName`, `GetRealmName` and `addon.GetAchievementInfo` at `ADDON_LOADED`. For an id the game does not know, `addon.GetAchievementInfo` returns flags `0` (`Globals.lua:109-114`), so `IsAccountWide` returns false and does not raise. Next to it, `migrations.Load` builds `sv`, the saved variables by short name, now also with `DebugTable` and `MapVerifier`, which only migration 4 touches (`Settings/Migrations.lua:422-424`, `Settings/Conversion.lua:389-394`).

### SV-018 addon.Settings.Renames.Values
- **Category:** STATIC
- **Location:** `Settings/Renames.lua:8-192`
- **Clients:** Retail, Classic
- **Shape:** 183 rows mapping an old options-profile value path to a new key, e.g. `["Window.Movable"] = "window.movable"`. The file is generated (`Settings/Renames.lua:3-5`).
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `check.Home` (`Settings/Check.lua:29`); `RestoreOptions` maps an old picture-run key `"Achievements.<key>"` (`Tests/Pictures.lua:853-856`)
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

### SV-022 owners (addon.SavedVariables)
- **Category:** RUNTIME
- **Location:** `SavedVariables/Owner.lua:9-12,286-293`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:32`, `SavedVariables/Files.xml:2-7`)
- **Shape:** the list of every owner `savedVariables.New` made, in load order: `{ <KrowiAF_SavedData owner>, <KrowiAF_Achievements owner>, <KrowiAF_DebugTable owner>, <KrowiAF_MapVerifier owner> }` (`SavedVariables/Files.xml:3-6`). `addon.SavedVariables` also holds `PathPart`, `Path`, `New`, `Owners`, `StartWriteLog`, `StopWriteLog` and the four owners by name (`SavedData`, `Achievements`, `DebugTable`, `MapVerifier`) plus `Legacy` (SV-032).
- **Default:** `{}` (`SavedVariables/Owner.lua:12`), filled as the files load
- **Lifetime:** session
- **Writers:** `savedVariables.New` (`SavedVariables/Owner.lua:286`)
- **Readers:** `Owners()` (`SavedVariables/Owner.lua:291-293`), from `Diagnostics.Load` (`Diagnostics.lua:45-49`) and the test write check (`Tests/SavedWrites.lua:46,100`); `StartWriteLog` and `StopWriteLog` (`SavedVariables/Owner.lua:308-329`)
- **Flags:** none
- **Notes:** `KrowiAF_Settings` has no owner here; it stays with the settings store (`Settings/Store.lua`). `SavedVariables/Files.xml` loads right after `Settings/Files.xml` (`Krowi_AchievementFilter.toc:31-32`), so every later file can name an owner.

### SV-023 owner state (savedVariables.New)
- **Category:** RUNTIME
- **Location:** `SavedVariables/Owner.lua:60-68,153-230`
- **Clients:** Retail, Classic
- **Shape:** per owner, the fields and upvalues its load sets:
  ```
  owner = { Name = "KrowiAF_SavedData", FormatVersion = 1,
            Log = { "saved data: retired keys still saved: Characters, PopoutHideDebug" },  -- report lines (SavedVariables/Owner.lua:167,194,208,222,225)
            Detached = false,      -- true: the whole table is a stand-in this session (a newer file, or Converts = "all" while unconverted)
            Unconverted = false }  -- true: the saved table is below FormatVersion and waits for migration 4
  upvalues: keys = { [key] = "<file that may write it>" }  -- spec.Keys plus DeclareKey (SavedVariables/Owner.lua:62-65,71-75)
            standIn  -- {} with the owner's Defaults, used instead of the global, never saved (SavedVariables/Owner.lua:66,163,190)
            pending, pendingStandIn  -- the keys waiting for their conversion and their stand-in (SavedVariables/Owner.lua:67,200-203)
            writes   -- [functionName] = describe(...), the paths a write changes, for the test log only (SavedVariables/Owner.lua:68,143-146)
            originals -- the plain functions while a test write log runs (SavedVariables/Owner.lua:234-284)
  ```
- **Default:** `Log = {}`, `Detached = false`, `Unconverted = false`, no stand-in (`SavedVariables/Owner.lua:61,66-68`); reset at every `Load` (`SavedVariables/Owner.lua:154`)
- **Lifetime:** session; set once per `ADDON_LOADED` by `owner.Load` (`Settings/Migrations.lua:443-446`)
- **Writers:** `owner.Load` (`SavedVariables/Owner.lua:153-230`), `DeclareKey` (`:71-75`), `Write` (`:143-146`), `StartWriteLog`/`StopWriteLog` (`:235-284`)
- **Readers:** `Get`, `Table`, `Set`, `Data` (`SavedVariables/Owner.lua:88-138`); `Unconverted` at `Settings/Migrations.lua:449`; `Log` at `Diagnostics.lua:45-49`; `Declared`, `Name` and `Data` in `Tests/SavedWrites.lua:46-47,100-107`
- **Flags:** none
- **Notes:**
  - `Get`, `Table` and `Set` raise on a key no one declared (`SavedVariables/Owner.lua:97-138`). `DeclareKey` refuses `Version`, runner and retired keys (`:73`).
  - `Get` hands out the live table, not a copy (`SavedVariables/Owner.lua:5-6,96-103`); a caller that writes into it bypasses the owner (see SV-001 Notes, `Tests/Tests.lua:613-614`). `Table` makes the key and, when the variable does not exist, the variable (`:107-122`).
  - `ModuleOf` (`SavedVariables/Owner.lua:83-85`): no caller found outside `SavedVariables/`.

### SV-024 activeLogs (test write log)
- **Category:** RUNTIME
- **Location:** `SavedVariables/Owner.lua:295-329`
- **Clients:** Retail, Classic
- **Shape:** `{ [log] = true }`, each `log = { Paths = { "KrowiAF_SavedData.CharacterList[\"Player-1-0A\"]" , ... }, Seen = { [path] = true } }` (`SavedVariables/Owner.lua:299-310`); paths are built by `savedVariables.Path` (`:19-38`).
- **Default:** `{}` (`SavedVariables/Owner.lua:298`)
- **Lifetime:** session; only while an in-game test suite runs
- **Writers:** `StartWriteLog` and `StopWriteLog` (`SavedVariables/Owner.lua:308-329`), from `Tests/SavedWrites.lua:50,91` and `Tests/Tests.lua:218,233`
- **Readers:** `AddToLogs` (`SavedVariables/Owner.lua:299-306`); the check (`Tests/SavedWrites.lua:93`)
- **Flags:** none
- **Notes:** While a log runs, every owner's write functions, `Table` and `Set` are replaced by wrappers that add their paths; outside a test the plain functions run (`SavedVariables/Owner.lua:232-284`). The suite runner wraps every suite in this check, including login runs (`Tests/Tests.lua:180-241`).

### SV-025 KrowiAF_SavedData owner declaration (Keys, Runner, Retired)
- **Category:** STATIC
- **Location:** `SavedVariables/SavedData.lua:11-50`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { FormatVersion = 1, Unversioned = 0, RunnerVersion = true, Create = true,
    Converts = { CharacterList = true, NextCharacterId = true },
    Defaults = function(sv) sv.CharacterList = sv.CharacterList or {} end,
    AfterLoad = RebuildIds,
    Keys = { CharacterList = "SavedVariables/SavedData.lua", NextCharacterId = "SavedVariables/SavedData.lua",
             ExcludedAchievements = "SavedVariables/SavedData.lua", Tabs = "Api/TabDataApi.lua", TabKeys = "Api/TabDataApi.lua",
             RememberLastPosition = "Gui/Gui.lua", FirstTimeSetUp = "Gui/Gui.lua", OptionsWindow = "Options/Window/Window.lua" },
             -- plus EventObservations (Features/EventReminders/Data/EventObserver.lua:5), AchievementPopouts and
             -- LastPopoutPosition (Features/PopOut/AchievementPopout.lua:9-10) through DeclareKey
    Runner = { Build, Version, Fixes, Verifications },
    Retired = { 19 keys: see SV-004's shape } }
  ```
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** `DeclareKey` adds keys while the feature files load (`SavedVariables/Owner.lua:71-75`)
- **Readers:** the owner's accessors and load (`SavedVariables/Owner.lua:97-230`); the test write check (`Tests/SavedWrites.lua:100`)
- **Flags:** DUPLICATE (the retired list repeats `deadSavedDataKeys` and `conversion.DroppedKeys`, `Settings/Migrations.lua:69-70`, `Settings/Conversion.lua:337-338`; see SV-013, SV-034)
- **Notes:** `Tabs` holds the index the settings `window.microButtonTab`, `window.tabPriority.tab` and `tabs.order` store (`SavedVariables/SavedData.lua:29-30`).

### SV-026 idToGuid, guidToId (character registry lookups)
- **Category:** RUNTIME
- **Location:** `SavedVariables/SavedData.lua:9,56-75`
- **Clients:** Retail, Classic
- **Shape:** `idToGuid = { [1] = "Player-1084-0A1B2C3D" }`, `guidToId = { ["Player-1084-0A1B2C3D"] = 1 }`
- **Default:** `{}` each (`SavedVariables/SavedData.lua:9`); filled by `RebuildIds` at the owner's load (`SavedVariables/SavedData.lua:22,56-65`)
- **Lifetime:** session; rebuilt at the load and by `RestoreCharacter` (`SavedVariables/SavedData.lua:246`)
- **Writers:** `RebuildIds` (`SavedVariables/SavedData.lua:56-65`), `GiveId` (`:78-87`), `Delete` (`:139-141`)
- **Readers:** `IdOf` and `GuidOf` (`SavedVariables/SavedData.lua:68-75`). `IdOf` is read by `SavedVariables/Achievements.lua:38` (every per-character record), `Data/SpecialCategories.lua:51`, `Features/DataManager/Transfer.lua:18`, `Gui/AchievementTooltip/MostProgress.lua:48`. `GuidOf`: no caller found.
- **Flags:** DUPLICATE (of `KrowiAF_SavedData.CharacterList[guid].Id`, SV-004; kept so `IdOf` is one lookup, `SavedVariables/SavedData.lua:9`)
- **Notes:** `RebuildIds` reads `Get("CharacterList")`, which is the stand-in while `KrowiAF_SavedData` is unconverted, so the lookups then know only the stand-in's characters (`SavedVariables/Owner.lua:101`). A character new to the file has no id until its `Upsert` at `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:77-79`); `IdOf` returns nil before that.

### SV-027 KrowiAF_Achievements owner declaration
- **Category:** STATIC
- **Location:** `SavedVariables/Achievements.lua:15-36`
- **Clients:** Retail, Classic
- **Shape:** `{ FormatVersion = 2, Unversioned = 1, Create = true, Converts = "all", Defaults = <Completed, NotCompleted, Watched = {} each>, Keys = { Completed, NotCompleted, Watched = "SavedVariables/Achievements.lua" }, Retired = { LastCompleted = true } }`
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the owner's accessors and load (`SavedVariables/Owner.lua:97-230`)
- **Flags:** none
- **Notes:** `Converts = "all"`: below format 2 the whole table is a stand-in (`SavedVariables/Owner.lua:189-199`); unlike the other owners, the retired-key report never runs then.

### SV-028 lastCompleted (the Summary's latest achievements)
- **Category:** RUNTIME
- **Location:** `SavedVariables/Achievements.lua:225-272`
- **Clients:** Retail, Classic
- **Shape:** `{ [characterGuid] = { achievementId, ... } }`: the game's latest completed list cut to `summary.numAchievements`, then this session's earns, then this character's earned-by list newest first (`SavedVariables/Achievements.lua:227-267`).
- **Default:** `{}` (`SavedVariables/Achievements.lua:225`)
- **Lifetime:** session (format 1 saved it as `KrowiAF_Achievements.LastCompleted`)
- **Writers:** `RefreshLastCompleted` (`SavedVariables/Achievements.lua:262-267`), from `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:346`
- **Readers:** `GetLastCompleted` (`SavedVariables/Achievements.lua:270-272`), from `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:342,353`
- **Flags:** none
- **Notes:** Keyed by GUID, not id. `AddFromEarnedByCharacter` takes at most `summary.numAchievements` entries of the earned-by list but checks only for duplicates, so the list can exceed that count (`SavedVariables/Achievements.lua:249-260`).

### SV-029 newAchievementsEarned
- **Category:** RUNTIME
- **Location:** `SavedVariables/Achievements.lua:235-247,275-277`
- **Clients:** Retail, Classic
- **Shape:** `{ achievementId, ... }`, newest first
- **Default:** `{}` (`SavedVariables/Achievements.lua:235`)
- **Lifetime:** session
- **Writers:** `RegisterNewAchievementEarned` (`SavedVariables/Achievements.lua:275-277`), from `addon.OnAchievementEarned` (`Data/AchievementCache.lua:293`)
- **Readers:** `AddNewAchievementsEarned` (`SavedVariables/Achievements.lua:236-247`)
- **Flags:** none
- **Notes:** Never trimmed during a session.

### SV-030 KrowiAF_DebugTable owner declaration
- **Category:** STATIC
- **Location:** `SavedVariables/DebugTable.lua:5-24`
- **Clients:** Retail, Classic
- **Shape:** `{ FormatVersion = 1, Keys = { Where = "SavedVariables/DebugTable.lua", TaintDiagnostics = "TaintDiagnostics.lua", Tests = "Tests/Tests.lua", TestRequest = "Tests/Tests.lua", Pictures, PicturesRestore, PicturesRestoreProfile = "Tests/Pictures.lua" }, Retired = { Children, CustomObjectivesSpike, KeepShownOnClick, Text, WalkMem, jsonString } }`; no `Create`, no `Defaults`, no `Converts`.
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the owner's accessors and load (`SavedVariables/Owner.lua:97-230`)
- **Flags:** none
- **Notes:** The retired keys come from "the census of 2026-12-07" (`SavedVariables/DebugTable.lua:20`); nothing deletes them.

### SV-031 KrowiAF_MapVerifier owner declaration
- **Category:** STATIC
- **Location:** `SavedVariables/MapVerifier.lua:6-18`
- **Clients:** Retail, Classic
- **Shape:** `{ FormatVersion = 1, Keys = { Cursor, RangeStart, RangeEnd, Maps, NameOverrides, ParentOverrides, Links, Expansions, Comments = "Gui/MapVerifier/MapVerifierMixin.lua" } }`, plus the write function `Whole` (`SavedVariables/MapVerifier.lua:22-29`)
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the owner's load (`SavedVariables/Owner.lua:153-230`); `Whole` from `Gui/MapVerifier/MapVerifierMixin.lua:78`
- **Flags:** none
- **Notes:** none

### SV-032 addon.SavedVariables.Legacy
- **Category:** STATIC
- **Location:** `SavedVariables/Legacy.lua:6-13`
- **Clients:** Retail, Classic
- **Shape:** `variables = { KrowiAF_Options = "Settings/Migrations.lua", KrowiAF_Filters = "Settings/Migrations.lua", KrowiAF_SearchOptions = "Settings/Migrations.lua" }`, exposed as `Legacy = { Log = {}, Declared = function() return next, variables, nil end }`
- **Default:** as in the file
- **Lifetime:** static
- **Writers:** not found
- **Readers:** not found in the shipped tree outside `SavedVariables/Legacy.lua`
- **Flags:** UNCLEAR (Hypothesis: it exists so every `.toc` saved variable has an owner for the `saved-data` lint, `SavedVariables/Legacy.lua:3-5`; no game code reads it, and it is not in `Owners()`, `SavedVariables/Owner.lua:286`)
- **Notes:** It hands out no key; the three tables are still read only by migration 1 (SV-003, SV-005, SV-006).

### SV-033 conversion.Fault
- **Category:** RUNTIME
- **Location:** `Settings/Conversion.lua:14`
- **Clients:** Retail, Classic
- **Shape:** nil, or `"build"`, `"compare"` or `"place"`
- **Default:** nil (`Settings/Conversion.lua:14`)
- **Lifetime:** session
- **Writers:** not found in the shipped tree (the conversion suite sets it, `Settings/Conversion.lua:14`)
- **Readers:** `Build`, `Compare`, `Place` raise when it names them (`Settings/Conversion.lua:198-200,284-286,369-371`)
- **Flags:** none
- **Notes:** A test seam; in play it is always nil.

### SV-034 conversion.DroppedKeys
- **Category:** STATIC
- **Location:** `Settings/Conversion.lua:337-338`
- **Clients:** Retail, Classic
- **Shape:** `{ "Characters", "BrowsingHistory", "ActiveEventPopUpsShown", "ActiveEventChatMessagesShown", "UpcomingCalendarEventPopUpsShown", "UpcomingCalendarEventChatMessagesShown", "PopoutHideDebug", "PopoutLifecycleLog" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `conversion.Place` (`Settings/Conversion.lua:383-387`)
- **Flags:** DUPLICATE (these eight are also in the owner's `Retired` list, `SavedVariables/SavedData.lua:46-48`)
- **Notes:** none

### SV-035 migrations.Skipped
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:330,348`
- **Clients:** Retail, Classic
- **Shape:** nil, or the sorted list of paths migration 4 left out, e.g. `{ "Completed[5313].EarnedBy[\"Player-1-0A\"]", "NotCompleted[\"x\"]" }` (`Settings/Conversion.lua:56,79-104,123-143,173-179,332`)
- **Default:** nil (`Settings/Migrations.lua:330`)
- **Lifetime:** session
- **Writers:** `ConvertSavedData` after a successful place (`Settings/Migrations.lua:348`)
- **Readers:** `LoadPlayerLogin` reports each path to the load diagnostics as `SavedDataEntrySkipped` (`Krowi_AchievementFilter.lua:92-95`), printed in the debug summary (`Data/LoadDiagnostics.lua:96-103`)
- **Flags:** none
- **Notes:** Only the load that converts sets it; the skipped entries are gone from the file after that load (`Settings/Conversion.lua:350-361`).

### SV-036 migrations.ConversionFailed
- **Category:** RUNTIME
- **Location:** `Settings/Migrations.lua:367,380`
- **Clients:** Retail, Classic
- **Shape:** nil, or a reference to `KrowiAF_Settings.MigrationFailed = { Step = 4, AddonVersion, Error }` (SV-002)
- **Default:** nil (`Settings/Migrations.lua:367`)
- **Lifetime:** session
- **Writers:** `RunStep` for a failing step with `Tell` (`Settings/Migrations.lua:379-381`)
- **Readers:** `LoadPlayerLogin` (`Krowi_AchievementFilter.lua:87-91`): prints "Your saved data could not be converted to the new format. Your data is safe and kept as it was. Please report this on CurseForge or GitHub." (`Localization/enUS.lua:9`) and sends the error to `CallErrorHandler`, at every login and reload while it fails
- **Flags:** none
- **Notes:** none

## Migrations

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

## Suggestion candidates

### SV-C01 Settings that point at account-wide data, stored per profile
- **Current behaviour:** Three settings scopes don't match the data they act on:
  - The window positions are account-wide (SV-004 `RememberLastPosition`), but "Remember position" is a per-profile toggle (`Settings/Declarations.lua:107-108`). The code itself notes the mismatch (`Options/Layout.lua:343-346`).
  - Saved pop-outs are account-wide, but persistence is a per-profile toggle (`Features/PopOut/AchievementPopout.lua:12-22,227-251`).
  - The Excluded list is account-wide only (SV-004), while the Watch List can be per character through a per-profile toggle (SV-007, `SavedVariables/Achievements.lua:301-315`, `Data/SpecialCategories.lua:50-61`).
- **Proposed behaviour:** Each remembered place, open pop-out and list has one stated scope that matches its toggle. For example: positions and pop-outs per character, or account-wide with an account-wide toggle; Watch List and Excluded with the same per-character/account choice.
- **Why more intuitive for the player:** A toggle changed on one character no longer moves windows or reopens pop-outs on another. Switching profile no longer swaps which Watch List is shown.
- **Impact on existing saved data:** Positions and pop-outs would be copied to every character, or kept account-wide. The Watch List's mixed keys (`AccountWide` plus character ids) need sorting into the chosen scope.
- **Risk:** Players who rely on one shared place or list across characters would need to set it per character.

### SV-C02 First-run tab swap and Y key only for the first character's profile
- **Current behaviour:** The swap of KAF's and Blizzard's Achievements tabs and the micro-button tab are written into the current options profile only. The "done" mark is account-wide (SV-M17, `Gui/Gui.lua:357-371,388-394`). Characters on another profile keep Blizzard's tab on the micro button (default `window.microButtonTab = 1`, `Settings/Declarations.lua:104`).
- **Proposed behaviour:** The first-run defaults apply to every profile, or the default order itself puts KAF's tab where the swap puts it.
- **Why more intuitive for the player:** Every character opens the same window from the micro button and Y.
- **Impact on existing saved data:** Profiles without saved `tabs.order` entries would change behaviour; saved entries stay.
- **Risk:** A player who deliberately uses Blizzard's tab on a second profile keeps it only where they saved it.

### SV-C03 Tabs identified by position in an account-wide list
- **Current behaviour:** Settings name tabs by their index in the account-wide `KrowiAF_SavedData.Tabs`: `window.microButtonTab`, `window.tabPriority.tab` and the defaults of `tabs.order`. A session without a tab addon can delete that addon's rows, shifting every later index without adjusting those settings. Rows are deleted only when the current profile saved an order for them (SV-M16, `Gui/Gui.lua:337-340`). The tab labels are localised once and never refreshed (`Api/TabDataApi.lua:34`).
- **Proposed behaviour:** Store a tab as `addon` plus `tab name` everywhere, keep its settings while the addon is merely disabled, and build labels at display time.
- **Why more intuitive for the player:** Disabling a tab addon for one session no longer resets its order or visibility, or moves the micro button to another tab. Labels follow the game language.
- **Impact on existing saved data:** Convert the index settings to names through the `Tabs` list once.
- **Risk:** Low; a tab whose addon was removed for good would need an explicit clean-up.

### SV-C04 Settings import can stay failed forever, with a chat line every session
- **Current behaviour:** A leaf the migration does not read (an AceDB `global`/`char` section, a search profile other than Default) fails at every load. It also fails at every update, because retries never pass "unread" records. While that lasts, the old tables are kept, migrations 2 to 4 never run (so the saved data stays unconverted, SV-C10), and the "Settings Move Failed" line prints every session (SV-M08, `Settings/Check.lua:102-129,208-211`, `Krowi_AchievementFilter.lua:82-84`).
- **Proposed behaviour:** The rebuild imports legacy settings once, best effort: what it can map is carried, the rest is dropped (or listed once). It never blocks or repeats a message.
- **Why more intuitive for the player:** No recurring warning about something the player cannot fix.
- **Impact on existing saved data:** The rebuild reads `KrowiAF_Settings` (and `KrowiAF_Options` etc. where still present) once and then removes them.
- **Risk:** An unmapped value of a long-removed option is lost; today it is also not used.

### SV-C05 Profile choice keyed by name and realm
- **Current behaviour:** A character's options and filter profile choice is keyed `"<name> - <realm>"` (`Settings/Store.lua:542,550`), while its achievement data is keyed by the registry's character id, found through the GUID (SV-004, SV-007). A renamed or transferred character silently falls back to the "Default" profile. Its old `ProfileOf` entries, one in `Options` and one in `Filters`, stay under the old name and are never read again.
- **Proposed behaviour:** Key per-character choices by the same character identity as the character data, keeping the name only for display.
- **Why more intuitive for the player:** Settings survive a name change or realm transfer.
- **Impact on existing saved data:** Map `ProfileOf` keys to characters through `CharacterList` (`Name`, `Realm`), noting the realm spelling differs (`GetRealmName` vs `UnitFullName`).
- **Risk:** Entries with no matching character in `CharacterList` would need keeping by name until that character logs in.

### SV-C06 Diagnostics written into every player's file
- **Current behaviour:** Taint diagnostics are on by default and save loaded addons, character names, errors and stacks each session for every player; nothing reads them in game except the export button (SV-001, `Settings/Declarations.lua:29`).
- **Proposed behaviour:** Collect diagnostics only when the player turns them on (or in debug mode), capped, and clear them when turned off.
- **Why more intuitive for the player:** Smaller saved files; no hidden logging.
- **Impact on existing saved data:** Drop the old taint sessions.
- **Risk:** Krowi loses the passive reports from players who never turned anything on.
- **Now in the legacy addon:** the Pop Out's `PopoutHideDebug` stacks and 40-line lifecycle log are no longer written, and migration 4 deletes them (`Features/PopOut/AchievementPopout.lua:182-191`, `Settings/Conversion.lua:337-338,383-387`). The taint diagnostics are unchanged.

### SV-C07 Deleting or ignoring a character leaves data behind
- **Current behaviour:** Ignore removes only progress; earned dates and points stay (SV-M25, `Features/DataManager/Characters.lua:94-102`). Saved records of removed achievements stay in `Completed` and `NotCompleted` (no clean-up found). An import over an existing character keeps its older records (SV-007 Notes).
- **Proposed behaviour:** Delete removes everything of that character. The Data Manager states what Ignore keeps.
- **Why more intuitive for the player:** A deleted character is fully gone; a re-imported one starts clean.
- **Impact on existing saved data:** none beyond what migration 4 already did.
- **Risk:** None for current characters.
- **Now in the legacy addon:** Delete removes the character's `Watched` entries along with its earned and progress records (`SavedVariables/SavedData.lua:130-143`, `SavedVariables/Achievements.lua:209-221`), and migration 4 dropped the orphaned watches of characters deleted earlier (`Settings/Conversion.lua:182-187`). `LastCompleted` is no longer saved (SV-028).

### SV-C08 Name and realm filled with GUID parts
- **Current behaviour:** A character without a name or realm, after the old-data migration or a Data Manager import, gets its realm set to the numeric server id and its name set to the hex player id from the GUID. The Data Manager and tooltips then show those (SV-M05, SV-M25, `SavedVariables/SavedData.lua:261-263`).
- **Proposed behaviour:** Leave name and realm unknown and show a placeholder until that character logs in, which rewrites them (`SavedVariables/SavedData.lua:101-102`).
- **Why more intuitive for the player:** No hex strings in place of a character name.
- **Impact on existing saved data:** Names that match the GUID's hex part can be cleared.
- **Risk:** None.

### SV-C09 Shared filter profile rewritten to the last character's faction
- **Current behaviour:** With "Reset faction filters" on (the default), each session sets the faction filters of the current filter profile to the logged-in character's faction, and the change is saved (SV-M36, `Filters.lua:93-110`). Alliance and Horde characters sharing a filter profile overwrite each other's faction choice, and a faction filter the player set by hand lasts only until the next session.
- **Proposed behaviour:** Keep the faction filter per character, or derive "my faction" at run time without writing it into the shared profile.
- **Why more intuitive for the player:** A filter set by hand stays, and one character no longer changes another's view.
- **Impact on existing saved data:** Saved `Faction` values in filter profiles could be dropped or kept as the hand-set value.
- **Risk:** Players who rely on the automatic switch per character get it at run time instead; none lose a stored choice that is not overwritten today.

### SV-C10 An unconverted session shows only the logged-in character and saves none of its records
- **Current behaviour:** While migration 4 fails (or migration 1 waits), the character list and every achievement record are stand-ins for the session (SV-M39, SV-M40). Per code, the Data Manager, the header's character tooltip, the Earned By and Most Progress tooltips list only the logged-in character (`SavedVariables/Owner.lua:101`, `Features/DataManager/Characters.lua:52`, `Gui/AchievementTooltip/BlizzardDefault.lua:56`); other characters' watches are hidden; Watch List changes and the login walk's results are not saved. With a failed conversion, a chat line and a Lua error appear at every login (SV-036, `Krowi_AchievementFilter.lua:87-91`). Not verified in game.
- **Proposed behaviour:** The rebuild converts legacy records best effort, skipping what it cannot read and saying so once, so it never needs to run a session on stand-ins.
- **Why more intuitive for the player:** Other characters never disappear from tooltips and the Data Manager because one entry of the file is odd.
- **Impact on existing saved data:** Today a file whose check fails stays wholly in its old shape and is retried at every load (SV-M37); best effort would convert the rest of such a file at once. Entries of an unreadable shape are already dropped today when the conversion passes (`Settings/Conversion.lua:350-361`).
- **Risk:** In a file that fails the round-trip check, the entries that cause the difference would be lost instead of kept for a fixed version.

## Files read
- `analysis/data-inventory/BRIEF.md` full
- `analysis/data-inventory/slices/SV.files.txt` full
- `UPDATE-BRIEF.md` (the update brief) full
- `touched-SV.tsv` (the citation list) full
- `SavedVariables/Files.xml` full
- `SavedVariables/Owner.lua` full
- `SavedVariables/Legacy.lua` full
- `SavedVariables/SavedData.lua` full
- `SavedVariables/Achievements.lua` full
- `SavedVariables/DebugTable.lua` full
- `SavedVariables/MapVerifier.lua` full
- `Settings/Conversion.lua` full
- `Settings/Migrations.lua` full
- `Settings/Renames.lua` full (first pass; unchanged)
- `Settings/Store.lua` full (first pass; unchanged)
- `Settings/Check.lua` full (first pass; unchanged)
- `Settings/Declarations.lua` full (first pass; unchanged)
- `SearchOptions.lua` full (first pass; unchanged)
- `Options/Profiles.lua` full (first pass; unchanged)
- `Tests/Files.xml` full (first pass) and the diff
- `Settings/Files.xml` skimmed: the diff (Conversion.lua added before Migrations.lua)
- `Krowi_AchievementFilter.lua` skimmed: lines 1-130 of 133
- `Krowi_AchievementFilter.toc` skimmed: the diff and a grep of the cited lines
- `BrowsingHistory.lua` skimmed: the diff
- `Data/AchievementCache.lua` skimmed: lines 1-100, 236-294 and the diff (saved-data calls only)
- `Api/TabDataApi.lua` skimmed: the diff and lines 1-40, 85-110, 160-180
- `TaintDiagnostics.lua` skimmed: lines 150-206 and the diff
- `Gui/MovableFrames.lua` full (first pass) and the diff
- `Features/PopOut/AchievementPopout.lua` skimmed: lines 1-30, 180-285 and the diff
- `Features/EventReminders/Data/EventObserver.lua` skimmed: the diff and a grep of every saved-data use
- `Features/EventReminders/AlertSystem.lua` skimmed: the diff (the `*Shown` lists moved to memory)
- `Features/DataManager/Characters.lua` skimmed: lines 10-18, 85-121 and the diff
- `Features/DataManager/Transfer.lua` skimmed: lines 1-60, 108-145 and the diff
- `Features/DataManager/Options.lua` skimmed: the diff
- `Data/SpecialCategories.lua` skimmed: lines 1-101, 170-230 and the diff
- `Data/SpecialCategoryAchievements.lua` skimmed: the diff
- `Data/LoadDiagnostics.lua` skimmed: the diff
- `Diagnostics.lua` skimmed: lines 30-60 and the diff
- `Filters.lua` skimmed: lines 1-170 (first pass; the validation logic is another slice's)
- `Gui/Gui.lua` skimmed: the diff and the first pass's lines 1-40, 320-474
- `Gui/MapVerifier/MapVerifierMixin.lua` skimmed: lines 76-92, 1255-1282, a grep of functions and `d.` uses, and the diff
- `Gui/AchievementTooltip/BlizzardDefault.lua` skimmed: the diff and lines 65-74
- `Gui/AchievementTooltip/MostProgress.lua` skimmed: the diff
- `Gui/AchievementTooltip/OtherFaction.lua` skimmed: the diff
- `Gui/WindowFrames/AchievementFrameHeader.lua` skimmed: the diff
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua` skimmed: the diff
- `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua` skimmed: the diff
- `Gui/WindowFrames/FilterButton/FilterButton.lua` skimmed: lines 10-25 (first pass; `ResetFilters` caller)
- `Gui/AchievementCalendar/Frame/FrameMixin.lua` skimmed: the diff
- `Gui/TextFrame/TextFrameMixin.lua` skimmed: the diff
- `Gui/FilesModern.xml` skimmed: grep for the GUI parts holding saved data (first pass)
- `Gui/FilesClassic.xml` skimmed: grep for the GUI parts holding saved data (first pass)
- `Libs/Krowi_Options/Krowi_Options.lua` skimmed: lines 60-99, 215-294 (first pass; the saved-table contract and the shared window block)
- `Objects/Achievement.lua` skimmed: the diff
- `Globals.lua` skimmed: lines 186-248 and the diff
- `Options/General.lua` skimmed: the diff
- `Options/Layout.lua` skimmed: the diff
- `Options/Window/Window.lua` skimmed: the diff
- `Tests/Tests.lua` skimmed: lines 84-120, 270-282, 458-625 and the diff
- `Tests/Pictures.lua` skimmed: the diff and a grep of `DebugTable`
- `Tests/SavedWrites.lua` skimmed: lines 1-60 (it only copies and compares)
- `Tests/DataManager.lua` skimmed: a grep of its owner calls
- `Tests/EventSources.lua` skimmed: a grep of its owner calls
- `Tests/Options.lua` skimmed: a grep of its owner calls
- `Tests/SpecialCategories.lua` skimmed: a grep of its owner calls
- `Tests/Timeline.lua` skimmed: a grep of its owner calls
- `Localization/enUS.lua` skimmed: line 9 (the conversion failure text)
- `Data/SavedData/CharacterData.lua` at 71729da4 full (deleted since; to map its objects)
- `Data/SavedData/SavedData.lua` at 71729da4 full (deleted since)
- `Data/SavedData/AchievementData.lua` at 71729da4 skimmed: lines 1-60 (deleted since)
## Notes
- For slice DATA, where the deleted `Data/SavedData/*` objects went: `SavedData.Load` and `CharacterData.Load` → the owners' load (SV-M39, `Settings/Migrations.lua:442-446`) and `Defaults` (`SavedVariables/SavedData.lua:21`); `CharacterData.Upsert`, `AddPoints`, `Delete` → SV-004 and SV-M20/SV-M25 (`SavedVariables/SavedData.lua:91-148`); `AchievementData.Load` → SV-M21; `SetEarnedBy`, `SetNotEarnedBy`, `SetCriteriaProgress`, `IsEarnedByCharacter`, `GetEarnedByCharacter*`, `Clear*ForCharacter`, `DeleteForCharacter` → SV-007 (`SavedVariables/Achievements.lua:56-221`); `LastCompleted` functions → SV-028, SV-029; `SetWatched`, `CopyAccountWideToCharacter` → SV-007 (`SavedVariables/Achievements.lua:282-321`); `LoadWatchedAchievements`, `ReloadWatchedAchievements`, `ClearWatchedAchievements`, `CopyAccountWideToCharacter` → `Data/SpecialCategories.lua:45-101` (SV-M23); `ignoreAchievementIds` and `IgnoreAchievement` → `Data/AchievementCache.lua:7-21`.
- `Features/EventReminders/AlertSystem.lua:5-13`: the four reminder `*Shown` lists are now a module table (`eventReminderAlertSystem.Shown`), no longer saved; the event reminders slice should hold that entry. The old note that `ShowUpcomingCalendarEventPopUp` could index a nil saved table no longer applies.
- `Data/LoadDiagnostics.lua:31-34,96-103`: new kind `SavedDataEntrySkipped`, reported from `Krowi_AchievementFilter.lua:92-95`.
- `Localization/enUS.lua:9` (and every locale file): new string "Saved Data Conversion Failed".
- `Tests/SavedWrites.lua` (new, `Tests/Files.xml:2`): around every suite, copies every owned saved variable, logs the owners' writes and fails a path changed without one; it loads for every player with the rest of `Tests/Files.xml` (`Krowi_AchievementFilter.toc:69`).
- `Krowi_AchievementFilter.lua:79`: `Upsert` of the logged-in character now runs at `PLAYER_LOGIN`, before the login walk; `addon.Data.SavedData.Load()` is gone from `ADDON_LOADED`.
- `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:167` reads `CharacterList[...].Points` through the owner, but `Gui/Collections/Files.xml` is commented out of `Gui/FilesModern.xml:12`, so it never loads.
- `Gui/Gui.lua:110` writes `AchievementFrame.ResetPosition`, a field on a Blizzard frame (taint rule; the GUI slice should list it).
- `SavedVariables/Achievements.lua:309-317`: `SetWatched(achievement, false)` indexes `Watched[achievement.Id]` without a nil check, so clearing the watch of an achievement nobody watches raises.
- `SavedVariables/Achievements.lua:282-288,302`: `CopyWatchedToCharacter` and `SetWatched` index with `IdOf(...)`, which is nil for a character with no id yet; per code that raises "table index is nil". The `Upsert` at `PLAYER_LOGIN` gives the id before the player can click (`Krowi_AchievementFilter.lua:77-79`).
- `SavedVariables/Achievements.lua:194-199,324-327`, `SavedVariables/SavedData.lua:73-75`, `SavedVariables/Owner.lua:83-85`: `ClearCompletedForCharacter`, `IsWatchedBy`, `GuidOf` and `ModuleOf` have no caller in the shipped tree.
- `Filters.lua:36`: `SortBy.Criteria` default is the localised `addon.L["Default"]`, a translated string used as a stored value.
- `Options/Layout.lua:268-269`: `categories.shownOnTab` is keyed by tab position (`tabIndex`), not by tab name; the special-categories slice should confirm what that index counts.
- `Tests/Files.xml` loads for every player (`Krowi_AchievementFilter.toc:69`). Its login handlers (`Tests/Tests.lua:594-625`, `Tests/Pictures.lua:870-875`) run in every session.
- How writers and readers were found: greps over the shipped tree (`Libs/` and `Tests/` included) for each saved-variable name, which outside `SavedVariables/` and `Settings/Migrations.lua` now appear only in comments and in `Tests/SavedWrites.lua:17`, for `SavedVariables.(SavedData|Achievements|DebugTable|MapVerifier)`, `DeclareKey`, `ConversionFailed`, `Skipped`, `Unconverted`, `IsAccountWide =`, and for every owner write function's name.