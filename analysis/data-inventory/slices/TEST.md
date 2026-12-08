# Slice TEST

## Entries

### TEST-001 addon.Tests
- **Category:** RUNTIME
- **Location:** `Tests/Tests.lua:2-8`
- **Clients:** Retail, Classic (Tests/Files.xml is loaded unconditionally by `Krowi_AchievementFilter.toc:69`; no `.pkgmeta` ignore list was found in the tree)
- **Shape:** the in-game test registry. Every suite file adds itself to the four lookup tables and also hangs its own module table off `addon.Tests` (`addon.Tests.Escape`, `.Earned`, `.Events`, `.Features`, `.Filters`, `.Guide`, `.Help`, `.Memory`, `.Menu`, `.Navigation`, `.Obtainable`, `.Options`, `.Plugins`, `.PopUps`, `.Progress`, `.Schedules`, `.SpecialCategories`, `.Timeline`, `.Tooltip`, `.Tracking`, `.WorldMap`; for example `Tests/Escape.lua:2`, `Tests/Timeline.lua:2`).
  ```
  addon.Tests = {
    Suites    = { [suiteName: string] = function(argument) -> results, observations
                                        | function(done, argument) },   -- async form when Async[name]
    Ready     = { [suiteName] = function() -> ok: boolean, reason: string? },
    Async     = { [suiteName] = true },          -- datamanager, filters, memory, options, pictures, plugins, popups, scheduler, timeline, tracking
    FirstDraw = { [suiteName] = true },          -- only plugins, Retail only (Tests/Plugins.lua:384-386)
    Probes    = { scheduler = true, sources = true, pictures = true },   -- TEST-013
    MatrixStep, List, Run, RunEntriesOf = functions,
    <SuiteModule> = { Scenarios, Run, GameEnv, ... }   -- one per suite file
  }
  ```
  Registered suite names (the `/kaftest <suite>` keys): `datamanager` (`Tests/DataManager.lua:186`), `earned` (`Tests/Earned.lua:623`), `escape` (`Tests/Escape.lua:535`), `sources` (`Tests/EventSources.lua:154`), `events` (`Tests/Events.lua:955`), `features` (`Tests/Features.lua:374`), `filters` (`Tests/Filters.lua:826`), `guide` (`Tests/Guide.lua:812`), `help` (`Tests/Help.lua:267`), `memory` (`Tests/Memory.lua:480`), `menu` (`Tests/Menu.lua:528`), `navigation` (`Tests/Navigation.lua:618`), `obtainable` (`Tests/Obtainable.lua:192`), `options` (`Tests/Options.lua:1544`), `pictures` (`Tests/Pictures.lua:1254`), `plugins` (`Tests/Plugins.lua:387`), `popups` (`Tests/PopUps.lua:993`), `progress` (`Tests/Progress.lua:399`), `scheduler` (`Tests/Scheduler.lua:254`), `schedules` (`Tests/Schedules.lua:690`), `special` (`Tests/SpecialCategories.lua:762`), `timeline` (`Tests/Timeline.lua:1493`), `tooltip` (`Tests/Tooltip.lua:484`), `tracking` (`Tests/Tracking.lua:550`), `worldmap` (`Tests/WorldMap.lua:260`).
- **Default:** four empty tables (`Tests/Tests.lua:2-7`), filled while the suite files load in `Tests/Files.xml` order
- **Lifetime:** session; built at file load
- **Writers:** each suite file at load (lines above); `tests.Probes` (`Tests/Tests.lua:401`)
- **Readers:** `tests.Run` (`Tests/Tests.lua:150,163-164,226,237`), `tests.List` (`Tests/Tests.lua:45-52`), `FirstDrawFirst` (`Tests/Tests.lua:358`), `MatrixSuites` (`Tests/Tests.lua:405-406`), slash handler (`Tests/Tests.lua:581`); `addon.Tests.Events.Fixture` read by Timeline (`Tests/Timeline.lua:171`); `addon.Tests.MatrixStep` read by Memory (`Tests/Memory.lua:484`); `addon.Tests.NewInstall`/`FileExists` read but only set by the headless runner (`Tests/Options.lua:258,478`, `Tests/Help.lua:125`)
- **Flags:** none
- **Notes:** `Tests/SavedWrites.lua` loads before `Tests/Tests.lua` (`Tests/Files.xml:2-3`) and adds `addon.SavedWrites` (TEST-045 to TEST-049), which `tests.Run` wraps around every suite. The same suite files are shared with the headless runner outside the shipped tree; scenario tables (`Scenarios`, `Recorded`, `Target`) are STATIC test expectations and are not inventoried one by one.

### TEST-002 Runner constants (prefix, loginDelay, loginWait, retryDelay, keepRuns)
- **Category:** STATIC
- **Location:** `Tests/Tests.lua:28-32`
- **Clients:** Retail, Classic
- **Shape:** `prefix = "|cFF88CCFFKrowiAF Tests:|r "`; `loginDelay = 5` s after PLAYER_ENTERING_WORLD before a login run; `loginWait = 120` s a login run (or `/kaftest run` entry) keeps retrying a suite's Ready check; `retryDelay = 2` s between retries; `keepRuns = 10` History entries kept outside a `/kaftest run`.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found (constants)
- **Readers:** `Report` (`Tests/Tests.lua:74-85`), `tests.Run` (`Tests/Tests.lua:167-171,213`), `RunEntries` (`Tests/Tests.lua:298,309,321`), slash handler (`Tests/Tests.lua:583`), login handler (`Tests/Tests.lua:608-623`)
- **Flags:** none
- **Notes:** `waitSeconds == loginWait` is also used as the "first attempt" marker to print the waiting line once (`Tests/Tests.lua:167`).

### TEST-003 keep (History trim target)
- **Category:** RUNTIME
- **Location:** `Tests/Tests.lua:33`
- **Clients:** Retail, Classic
- **Shape:** number; how many runs `Report` trims `History` to.
- **Default:** `keepRuns` (10) (`Tests/Tests.lua:33`), re-set on every load/reload
- **Lifetime:** session
- **Writers:** `RunEntries` raises it to `max(keep, keepRuns + #entries)` (`Tests/Tests.lua:298`); back to `keepRuns` after a plain `/kaftest run` summary (`Tests/Tests.lua:309`); login handler sets `keepRuns + #plan.Steps * #plan.Suites` while a matrix is pending (`Tests/Tests.lua:608`)
- **Readers:** `Report` (`Tests/Tests.lua:117`)
- **Flags:** none
- **Notes:** a matrix step's `RunEntries` call goes through `onFinished` and never resets `keep` (`Tests/Tests.lua:305-308`), so it stays raised until the next reload.

### TEST-004 matrixStep
- **Category:** RUNTIME
- **Location:** `Tests/Tests.lua:34-39`
- **Clients:** Retail, Classic
- **Shape:** the current `/kaftest matrix` step table `{Name, Switches, SkipIdleMinute}` (a reference into `Matrix.Pending.Steps`, TEST-014), or nil.
- **Default:** nil (`Tests/Tests.lua:34`)
- **Lifetime:** session; set for one matrix step's suites
- **Writers:** `RunMatrixStep` (`Tests/Tests.lua:534,537`)
- **Readers:** `tests.MatrixStep` (`Tests/Tests.lua:37-39`) used by Memory (`Tests/Memory.lua:484-485`); `Report` (`Tests/Tests.lua:102,107,110`)
- **Flags:** none

### TEST-005 KrowiAF_DebugTable.Tests
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:41-43`
- **Clients:** Retail, Classic
- **Shape:** the test runner's root inside the debug saved variable; holds TEST-006, 007, 008, 011, 012, 014, 015, 016.
  ```
  KrowiAF_DebugTable.Tests = {
    LastRun = <Run>,                       -- TEST-006
    Runs = { [suiteName] = <Run> },        -- TEST-007
    History = { <Run>, ... },              -- TEST-008, oldest first
    RequestSummary = {Time, Lines},        -- TEST-011
    DebugSwitchedByRun = true?,            -- TEST-012
    Matrix = { Pending = <Plan>?, Last = <Summary>? },  -- TEST-014, TEST-015
    RunOnLogin = string?                   -- TEST-016
  }
  ```
- **Default:** created on the first `GetDb()` call, which is the saved-variable owner's `Table("Tests")` (`Tests/Tests.lua:41-43`): it makes the key's table and, when the variable is not saved yet, `KrowiAF_DebugTable` itself (`SavedVariables/Owner.lua:105-122`, `SavedVariables/DebugTable.lua:10`). The owner's load never makes the table (no `Create`, `SavedVariables/DebugTable.lua:3-4,5-19`)
- **Lifetime:** saved (`KrowiAF_DebugTable`, account; no per-character split except `Matrix.Pending.Character`). The key is declared with the module `Tests/Tests.lua` (`SavedVariables/DebugTable.lua:14`). When the saved file carries a `Version` above the owner's format 1, the owner works on a stand-in for the session and nothing the runner writes is saved (`SavedVariables/Owner.lua:162-173`)
- **Writers:** `GetDb` (`Tests/Tests.lua:41-43`); the login handler clears `DebugSwitchedByRun` in the table the owner's `Get` handed out (`Tests/Tests.lua:605,613-614`)
- **Readers:** every function in `Tests/Tests.lua` via `GetDb()`; the login handler reads it through the owner's `Get("Tests")`, which creates nothing (`Tests/Tests.lua:605,613,618`; `SavedVariables/Owner.lua:96-103`)
- **Flags:** none
- **Notes:** the login handler's clear at `Tests/Tests.lua:614` writes into the value `Get` handed out, which the owner file's header calls the saved-data-writes lint rule's to catch (`SavedVariables/Owner.lua:5-7`); here it is the key's own module. The saved-writes check never reports a change under this key: the key's module is outside `SavedVariables/`, so `Check` counts the whole key as the module's (`Tests/SavedWrites.lua:96-105`), and it is also listed in `skipped` (TEST-046). `GetDb()` runs before any debug-mode check in the slash handler's `login` branch (`Tests/Tests.lua:577-586`), so a player without debug mode who types `/kaftest login` or `/kaftest login off` creates `KrowiAF_DebugTable.Tests` (and `KrowiAF_DebugTable` itself) in their saved variables. `/kaftest matrix` does the same: `StartMatrix` calls `GetDb()` (`Tests/Tests.lua:459`) before its debug check (`Tests/Tests.lua:465`), and `/kaftest matrix stop` calls it in `StopMatrix` (`Tests/Tests.lua:502`). Nothing in the shipped tree ever deletes this table. The shipped readers of the run records are none: they are read by repo tooling outside the shipped tree (`.claude/tools/headless/read-tests.lua:19-20`, `.claude/tools/headless/read-runs.lua:40-51`, `.claude/release-gate.ps1:85`, `.claude/release-gate.ps1:110`).

### TEST-006 KrowiAF_DebugTable.Tests.LastRun
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:87-103`
- **Clients:** Retail, Classic
- **Shape:** the last reported suite run.
  ```
  {
    Suite = string,                 -- suite name, e.g. "escape"
    Argument = string?,             -- what followed the suite name (/kaftest options open); nil for a full run
    Version = string,               -- addon.Metadata.Version
    Build = string,                 -- GetBuildInfo() first return
    Time = "YYYY-MM-DD HH:MM:SS",   -- date()
    Passed, Failed, Skipped = number,
    Open = number,                  -- results with TargetMet == false
    Lines = { [i] = string },       -- each result's Line
    Notes = { [i] = string },       -- sparse; result.Notes
    GameOnly = { [i] = true },      -- sparse; steps the headless runner does not model
    Screenshots = { [i] = {Time = string, Failed = true?} },  -- sparse
    Observations = { string, ... },   -- CopyTable of the suite's observations; never nil now, it always holds a "saved-writes: ..." line
    MatrixStep = string?            -- matrix step name when run inside /kaftest matrix
  }
  ```
- **Default:** nil until the first report
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); replaced on every report
- **Writers:** `Report` (`Tests/Tests.lua:87`)
- **Readers:** `Report` (`Tests/Tests.lua:108,116`), `RunEntries` per-entry summary (`Tests/Tests.lua:322-330`); shipped tree otherwise not found (repo tool `.claude/tools/headless/read-tests.lua:20`)
- **Flags:** DUPLICATE (the same table object is also referenced as `Runs[name]` at `Tests/Tests.lua:108` and as the last element of `History` at `Tests/Tests.lua:116`)
- **Notes:** a result's `Status` is one of PASS/FAIL/SKIP; `counts[result.Status]` errors on any other value (`Tests/Tests.lua:67`). Every run now also carries the saved-writes check's result (TEST-049): one observation `saved-writes: ...` always (`Tests/Tests.lua:185-187,200,202`), and, when a saved path changed without an owner write, one extra result `{Name = "saved-writes", Status = "FAIL", Line = "<suite>/saved-writes: FAIL changed without an owner write: <paths>"}` that counts in `Failed` and in `Lines` (`Tests/Tests.lua:196-199`, `Tests/SavedWrites.lua:128-132`). A synchronous suite now reports only after the check's coroutine finishes, which can be frames later (`Tests/Tests.lua:194-208`).

### TEST-007 KrowiAF_DebugTable.Tests.Runs
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:104-109`
- **Clients:** Retail, Classic
- **Shape:** `{ [suiteName] = <Run> }` (Run as TEST-006): the latest full run of each suite, for the release preflight. A run with an `Argument` or inside a matrix step is not stored here.
- **Default:** `{}` on first report (`Tests/Tests.lua:106`)
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); one entry per suite name, never pruned
- **Writers:** `Report` (`Tests/Tests.lua:106-109`)
- **Readers:** not found in the shipped tree (repo tool `.claude/tools/headless/read-runs.lua:51`, called from `.claude/release-gate.ps1:85` for the release preflight, as `Tests/Tests.lua:104-105` states)
- **Flags:** DUPLICATE (of `LastRun` and a `History` entry, same table, `Tests/Tests.lua:87`, `Tests/Tests.lua:108`, `Tests/Tests.lua:116`)
- **Notes:** never pruned: an entry for a suite that is later removed stays in the file.

### TEST-008 KrowiAF_DebugTable.Tests.History
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:115-119`
- **Clients:** Retail, Classic
- **Shape:** array of `<Run>` (TEST-006), oldest first.
- **Default:** `{}` on first report (`Tests/Tests.lua:115`)
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); trimmed from the front to `keep` (TEST-003) entries on every report: 10 normally, `10 + #entries` during a `/kaftest run`, `10 + steps * suites` while a matrix is pending
- **Writers:** `Report` (`Tests/Tests.lua:115-119`)
- **Readers:** not found in the shipped tree (repo tool `.claude/tools/headless/read-tests.lua:19`)
- **Flags:** DUPLICATE (last element is the same table as `LastRun`, `Tests/Tests.lua:116`)

### TEST-009 statusColors
- **Category:** STATIC
- **Location:** `Tests/Tests.lua:54-58`
- **Clients:** Retail, Classic
- **Shape:** `{PASS = "|cFF00FF00", FAIL = "|cFFFF0000", SKIP = "|cFFFFFF00"}`: chat colour per result status.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Report` (`Tests/Tests.lua:74`)
- **Flags:** none

### TEST-010 summaryPanel
- **Category:** UI
- **Location:** `Tests/Tests.lua:259-291`
- **Clients:** Retail, Classic
- **Shape:** an unnamed frame on `UIParent`, strata `FULLSCREEN_DIALOG`, `TOP` 0,-120, black 0.9 background, one `GameFontHighlightLarge` font string 1200 wide; size 1232 x (text height + 32). Shows a run's summary lines.
- **Default:** nil; created lazily on the first summary (`Tests/Tests.lua:262-273`)
- **Lifetime:** session; shown, then hidden by a 20 s timer (`Tests/Tests.lua:288-290`); position not persisted
- **Writers:** `ShowSummary` (`Tests/Tests.lua:261-291`)
- **Readers:** `ShowSummary`
- **Flags:** none
- **Notes:** one second after showing it the runner takes a `Screenshot()`, writes RequestSummary, runs `onShown` (debug mode back off) and calls `KrowiGameInput.Done()` (`Tests/Tests.lua:277-287`).

### TEST-011 KrowiAF_DebugTable.Tests.RequestSummary
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:278`
- **Clients:** Retail, Classic
- **Shape:** `{Time = "YYYY-MM-DD HH:MM:SS", Lines = {string, ...}}`: the summary panel's lines.
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); overwritten on each summary, never cleared
- **Writers:** `ShowSummary` timer (`Tests/Tests.lua:277-278`)
- **Readers:** not found (nothing in the worktree outside `analysis/` reads `RequestSummary`; the only other hit is the library's own test addon writing its own copy, `Libs/Krowi_Options/Tests/Krowi_OptionsTests/Tests/Runner.lua:188`)
- **Flags:** LEAK (saved state that is never read: dead data) ; UNCLEAR (Hypothesis: it was the answer half of the retired Request-GameTests.ps1 handshake, paired with the retired `TestRequest` of TEST-M01, and outlived its reader)

### TEST-012 KrowiAF_DebugTable.Tests.DebugSwitchedByRun
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:382`
- **Clients:** Retail, Classic
- **Shape:** `true` or nil: a `/kaftest run` turned debug mode (`advanced.debugInfo`) on and has not reached its summary yet.
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); set at run start, cleared at the summary or at the next login/reload
- **Writers:** `StartRun` sets it (`Tests/Tests.lua:382`); `RunEntries` summary callback clears it (`Tests/Tests.lua:315`); login handler clears it directly in the table the owner's `Get("Tests")` handed out (`Tests/Tests.lua:605,614`)
- **Readers:** login handler (`Tests/Tests.lua:613`)
- **Flags:** none
- **Notes:** a persisted undo journal for one setting: if the run never finishes (an error in a timer) the next login puts `advanced.debugInfo` back to false (`Tests/Tests.lua:612-617`). It is skipped while a matrix plan is pending, because the login handler returns early (`Tests/Tests.lua:607-611`). `/kaftest matrix` does not set it (`Tests/Tests.lua:465-472`); the matrix keeps its own `DebugSwitched` in the plan.

### TEST-013 tests.Probes
- **Category:** STATIC
- **Location:** `Tests/Tests.lua:401`
- **Clients:** Retail, Classic
- **Shape:** `{scheduler = true, sources = true, pictures = true}`: game-only probes left out of `/kaftest matrix`.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found (set once)
- **Readers:** `MatrixSuites` (`Tests/Tests.lua:406`)
- **Flags:** none

### TEST-014 KrowiAF_DebugTable.Tests.Matrix.Pending
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:458-489`
- **Clients:** Retail, Classic
- **Shape:** the `/kaftest matrix` plan, carried across the reloads between steps.
  ```
  {
    Steps = { {Name = "all-on"|"all-off"|"<Feature>-alone",
               Switches = { [featureName] = boolean },
               SkipIdleMinute = true?}, ... },     -- MatrixSteps (Tests/Tests.lua:414-440)
    Suites = { suiteName, ... },                   -- every suite but Probes, FirstDraw ones first
    Index = number,                                -- current step, 1-based
    Restore = { [featureName] = boolean },         -- switches before the plan
    DebugSwitched = boolean,                       -- the plan turned advanced.debugInfo on
    Started = "YYYY-MM-DD HH:MM:SS",
    Results = { {Name, Runs, Passed, Failed, Skipped}, ... },  -- one per step
    Character = "Name-Realm",                      -- UnitName("player") .. "-" .. GetRealmName()
    Running = number?                              -- step index in progress
  }
  ```
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable`, account; scoped to `Character`), from `/kaftest matrix` until the last step, `/kaftest matrix stop` or a drop
- **Writers:** `StartMatrix` (`Tests/Tests.lua:477-483`); `Report` adds counts to `Results[Index]` (`Tests/Tests.lua:110-114`); `RunMatrixStep` (`Tests/Tests.lua:532,538-540,558`); `DropMatrix` (`Tests/Tests.lua:497`)
- **Readers:** `StartMatrix` (`Tests/Tests.lua:460`), `StopMatrix` (`Tests/Tests.lua:502`), `RunMatrixStep` (`Tests/Tests.lua:516-564`), login handler (`Tests/Tests.lua:605-610`)
- **Flags:** none
- **Notes:** each step writes the feature switches through `addon.Features.SetSwitch` (`Tests/Tests.lua:442-446`, `Features.lua:462-467`), that is, into the player's current options profile; they take effect after a reload. A plan whose step began but never finished (`Running == Index`) is dropped on the next login, as is a plan found in combat or with debug mode off (`Tests/Tests.lua:524-531`). On another character it waits and prints a line at every login (`Tests/Tests.lua:520-523`). A crash writes no saved variables, so a step can run twice (`Tests/Tests.lua:512`).

### TEST-015 KrowiAF_DebugTable.Tests.Matrix.Last
- **Category:** PERSISTED
- **Location:** `Tests/Tests.lua:546-557`
- **Clients:** Retail, Classic
- **Shape:** the record of the last completed matrix.
  ```
  { Time, Started = string, Version, Build = string,
    Steps = <Plan.Results>,       -- the plan's Results table
    Suites = number,              -- count of suites
    Passed, Failed, Skipped = number,
    Complete = boolean }          -- every step ran every suite
  ```
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); replaced by each completed matrix
- **Writers:** `RunMatrixStep` (`Tests/Tests.lua:557`)
- **Readers:** not found in the shipped tree (repo tool `.claude/tools/headless/read-runs.lua:40-41`, called from `.claude/release-gate.ps1:110`)
- **Flags:** none
- **Notes:** `Matrix = Matrix or {}` creates the container (`Tests/Tests.lua:482`).

### TEST-016 KrowiAF_DebugTable.Tests.RunOnLogin
- **Category:** SETTING
- **Location:** `Tests/Tests.lua:577-586`
- **Clients:** Retail, Classic
- **Shape:** a suite name (string) or nil. Set with `/kaftest login <suite>`, cleared with `/kaftest login`, `/kaftest login off`.
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable.Tests`, account)
- **Writers:** slash handler (`Tests/Tests.lua:579,582`)
- **Readers:** login handler (`Tests/Tests.lua:618-624`)
- **Flags:** none
- **Notes:** the write has no debug-mode gate. The login run then calls `tests.Run(name, loginWait)` 5 s after each login/reload, which refuses with "enable debug mode first" while debug mode is off (`Tests/Tests.lua:159-161`), so a player who typed it gets that chat line on every login until `/kaftest login off`. Skipped while a matrix plan is pending (`Tests/Tests.lua:607-611`).

### TEST-017 /kaftest slash command
- **Category:** EXTERNAL
- **Location:** `Tests/Tests.lua:566-592`
- **Clients:** Retail, Classic
- **Shape:** `SLASH_KAFTEST1 = "/kaftest"`, `SlashCmdList.KAFTEST`. Sub-commands:
  - `/kaftest <suite> [what]`: `tests.Run(suite, nil, nil, nil, what)` (`Tests/Tests.lua:587-588`)
  - `/kaftest run <entry>[, <entry> ...]`: `StartRun` (`Tests/Tests.lua:569-570`, `Tests/Tests.lua:366-392`)
  - `/kaftest matrix` / `/kaftest matrix stop` (`Tests/Tests.lua:571-576`)
  - `/kaftest login <suite|off>` (TEST-016)
  - no argument: usage line with the suite list (`Tests/Tests.lua:590`)
- **Default:** registered at file load for every player
- **Lifetime:** session
- **Writers:** `Tests/Tests.lua:566-567`
- **Readers:** the game's slash dispatcher
- **Flags:** none
- **Notes:** gates: a single suite needs debug mode and no combat (`Tests/Tests.lua:155-162`); `run` and `matrix` need debug mode or the kit's marker `KrowiGameInput`, in which case they switch debug mode on themselves (`Tests/Tests.lua:374-385`, `Tests/Tests.lua:465-472`). Once its gates pass, a suite starts only after the saved-writes copy (TEST-048), run as a coroutine resumed once a frame (`Sliced`, `Tests/Tests.lua:122-136,210`); combat is checked again after the copy (`Tests/Tests.lua:215-222`), and the suite then runs under `xpcall` with `CallErrorHandler` (`Tests/Tests.lua:225-236`). A suite that raises there is never reported and `onDone` is never called, so a `/kaftest run` stops at it (`Tests/Tests.lua:231-236`). Suites also call other addon slash handlers directly: `SlashCmdList.KAF("")` (`Tests/Options.lua:1237`) and `SlashCmdList.KAFTIMELINE()` (`Tests/Timeline.lua:380,1144`).

### TEST-018 loginFrame (PLAYER_ENTERING_WORLD)
- **Category:** EXTERNAL
- **Location:** `Tests/Tests.lua:594-625`
- **Clients:** Retail, Classic
- **Shape:** an unnamed frame registered for `PLAYER_ENTERING_WORLD` (`Tests/Tests.lua:595`); acts only when `isLogin or isReload`. In order: drops the retired `KrowiAF_DebugTable.TestRequest` through the owner's `Get`/`Set` (TEST-M01); reads `Tests` through the owner's `Get` (`Tests/Tests.lua:605`); with a pending matrix plan sets `keep` and schedules `RunMatrixStep` after 5 s and returns; else undoes a debug switch left by an unfinished run (TEST-M02); else schedules the `RunOnLogin` suite after 5 s.
- **Default:** registered at file load, for every player
- **Lifetime:** session
- **Writers:** `Tests/Tests.lua:594-596`
- **Readers:** the game's event dispatch
- **Flags:** none
- **Notes:** for a player who never ran a test, every branch is a read through the owner's `Get`, which creates nothing (`SavedVariables/Owner.lua:96-103`), and `Set("TestRequest", nil)` runs only when the key holds a value (`Tests/Tests.lua:601-602,605,613,618`).

### TEST-019 KrowiGameInput handshake
- **Category:** EXTERNAL
- **Location:** `Tests/Tests.lua:284-286`, `Tests/Tests.lua:375`, `Tests/Tests.lua:388-390`, `Tests/Tests.lua:452-454`, `Tests/Tests.lua:484-486`
- **Clients:** Retail, Classic
- **Shape:** a global table owned by Krowi_ClaudeKit's marker addon (dev only, not in this repo). Fields used:
  - `KrowiGameInput.Done()`: the run is done or a matrix step is set (`Tests/Tests.lua:285,453`)
  - `KrowiGameInput.Clear()`: drop an old done or a served request (`Tests/Tests.lua:389,485`; `Tests/Options.lua:1310`; `Tests/Timeline.lua:1128`; `Tests/Pictures.lua:1110,1117`)
  - `KrowiGameInput.ClickAt(frame, x, y) -> boolean`: a real click (`Tests/Options.lua:944`; `Tests/Timeline.lua:1084`)
  - `KrowiGameInput.HoverAt(frame, x, y) -> boolean` (`Tests/Options.lua:994`; `Tests/Pictures.lua:771`)
  - `KrowiGameInput.PressKey(key)`: a real key press, "M" to open the world map (`Tests/Pictures.lua:767-769`)
  - its presence alone: lets `/kaftest run` and `/kaftest matrix` turn debug mode on (`Tests/Tests.lua:375,466`)
- **Default:** nil for players (the marker addon is not shipped)
- **Lifetime:** session (owned by the other addon)
- **Writers:** not found in this repo
- **Readers:** the lines above; step `Hover(kit)` callbacks in Options, Timeline, Pictures (`Tests/Options.lua:1403-1404`, `Tests/Timeline.lua:1398-1399`, `Tests/Pictures.lua:1129-1130`)
- **Flags:** none

### TEST-020 Step-runner state machines (live, runToken, steps, settle/afterShot/mouseWait)
- **Category:** RUNTIME
- **Location:** `Tests/Options.lua:691-699`, `Tests/PopUps.lua:830-834`, `Tests/Tracking.lua:171-177`, `Tests/Timeline.lua:1026-1033`, `Tests/Pictures.lua:12-26`
- **Clients:** Retail, Classic (Timeline steps with `RetailOnly` are skipped on Classic, `Tests/Timeline.lua:1416-1419`)
- **Shape:** each async suite with game steps keeps one `live` table for the run in progress and a `runToken` counter. `After(seconds, func)` wraps `C_Timer.After` and drops the callback when `live` is gone or the token changed (`Tests/Options.lua:710-717` and the same in each file: `Tests/PopUps.lua:845-851`, `Tests/Tracking.lua:221-227`, `Tests/Timeline.lua:1044-1050`, `Tests/Pictures.lua:42-48`). Per step: `Run` -> optional `Mouse` poll every 0.25 s for up to 30 s, asking `KrowiGameInput` via `Hover` -> `Check` -> `Screenshot()` -> next step. Combat (`PLAYER_REGEN_DISABLED`) stops the run; Options, Tracking and Timeline then wait for `PLAYER_REGEN_ENABLED` to restore.
  ```
  live = {
    Results, Observations = tables,  Finish = done callback,
    StepIndex, StepName, Shot = {Time, Failed?},
    -- Options: SavedBefore (deep copy of KrowiAF_SavedData.OptionsWindow), WasShown, AllSteps, Click{Asked,Refused,UpAt,UpOn,Missed}, Hovered, SettingsSteps, Levels, Reopened, FirstOpen, Landing
    -- PopUps: SavedDetails = {[calendarEventId] = EventDetails|false}
    -- Tracking: Before = {trackedId...}, Done, Target, Clicked
    -- Timeline: Saved (Snapshot, TEST-034), AchievementShown, Click
    -- Pictures: Steps, Run (TEST-038 element), DebugEnabled, WindowWasShown, Scene, Look, SceneMenu, PopoutsBefore, CalendarMonth, FadedSideButtons
  }
  ```
  Timings: Options settle 1, afterShot 1, mouseWait 30, poll 0.25, clickHold 1 (`Tests/Options.lua:691-694`); PopUps 1/1 (`Tests/PopUps.lua:830-831`); Tracking 1.5/1 (`Tests/Tracking.lua:171-172`); Timeline 1/1/30/0.25/1 (`Tests/Timeline.lua:1026-1028`); Pictures settle 1.5, afterShot 1.5, mouseWait 30, poll 0.25 (`Tests/Pictures.lua:12-17`).
- **Default:** `live` nil, `runToken` 0
- **Lifetime:** session; one run at a time (each Ready check refuses while `live` is set, e.g. `Tests/Options.lua:1488-1490`)
- **Writers:** each suite's `Suites.<name>` entry and `RunStep`/`Finish`/`Stop` (`Tests/Options.lua:1315-1455,1562-1569`; `Tests/PopUps.lua:897-949,995-1000`; `Tests/Tracking.lua:430-513,554`; `Tests/Timeline.lua:1322-1446,1503`; `Tests/Pictures.lua:959-978,1137-1186,1269-1283`)
- **Readers:** same functions
- **Flags:** none
- **Notes:** everything the runners put back at `Finish` is held only in `live`, in memory; a `/reload` or logout mid-run loses it (see TEST-021, 026, 033, 034, 035). Pictures is the only runner that journals its setting changes in the saved variables (TEST-039).

### TEST-021 Step-runner banners and their event handlers
- **Category:** UI
- **Location:** `Tests/Options.lua:1457-1485`, `Tests/PopUps.lua:951-973`, `Tests/Tracking.lua:515-537`, `Tests/Timeline.lua:1448-1476`, `Tests/Pictures.lua:1188-1234`, `Tests/Plugins.lua:308-322`
- **Clients:** Retail, Classic
- **Shape:** an unnamed frame per suite on `UIParent`, strata `DIALOG`, 620x26 (Pictures 720x26), black 0.85 background, `GameFontHighlight` text "Krowi's Achievement Filter test n/N: <step>". Places: Options above the options window (`Tests/Options.lua:1443-1444`), PopUps `TOP` 0,-120, Tracking above `AchievementFrame` (`Tests/Tracking.lua:564-565`), Timeline `TOP` 0,-8, Pictures `TOP` 0,-4, Plugins `TOP` 0,-40. Pictures adds `backdrop` (full-screen black/pink, strata BACKGROUND), `mask` (FULLSCREEN, four black side textures), `centre` (1x1 at CENTER) (`Tests/Pictures.lua:1188-1211`).
  Events registered while a run is live: `SCREENSHOT_FAILED` (marks `live.Shot.Failed`), `PLAYER_REGEN_DISABLED` (stop), `PLAYER_REGEN_ENABLED` (restore after combat; Options, Tracking, Timeline), `GLOBAL_MOUSE_UP` (click landed; Options, Timeline): `Tests/Options.lua:1348`, `Tests/Options.lua:1573-1574`, `Tests/Options.lua:985`; `Tests/PopUps.lua:1012-1013`; `Tests/Tracking.lua:471`, `Tests/Tracking.lua:566-567`; `Tests/Timeline.lua:1123`, `Tests/Timeline.lua:1359`, `Tests/Timeline.lua:1507-1508`; `Tests/Pictures.lua:1307-1308`.
- **Default:** nil; created lazily on the first run of the suite
- **Lifetime:** session; positions not persisted; events unregistered at `Finish`
- **Writers:** each `CreateBanner`/`CreateFrames`/`SetBanner`
- **Readers:** the runners
- **Flags:** none
- **Notes:** the Plugins banner has no run token: `gameEnv.Shot` shows it, takes the screenshot after `C_Timer.After(0.2)` and hides it and moves on after `C_Timer.After(1)` (`Tests/Plugins.lua:325-335`, timers at `Tests/Plugins.lua:327` and `Tests/Plugins.lua:330`).

### TEST-022 testGuid and the Data Manager import round trip
- **Category:** RUNTIME
- **Location:** `Tests/DataManager.lua:10`, `Tests/DataManager.lua:81-129`
- **Clients:** Retail, Classic (`log-read-only` scenario Retail only, `Tests/DataManager.lua:21,207-210`)
- **Shape:** `testGuid = "Player-0-KAFTEST"`; a made-up character named "KAF Test" on realm "Test", copied from the player's own `CharacterList` entry, with one earned and one unearned non-account-wide achievement (`Tests/DataManager.lua:63-79,96-104`), encoded and imported through `addon.DataManager.ImportCharacter` (`Features/DataManager/Transfer.lua:112-145`). Before the import it reads through the owners' `Get` and saves `CharacterList[testGuid]` (the reference, not a copy), a deep copy of `KrowiAF_Achievements.Completed[earnedId]` and of `NotCompleted[unearnedId]`, and `KrowiAF_SavedData.NextCharacterId` (`Tests/DataManager.lua:90-95`); after it puts all four back through the owners' test restores (`Tests/DataManager.lua:122-125`). The checks read the records by the made-up character's registry id, `CharacterList[testGuid].Id`, not by its GUID (`Tests/DataManager.lua:111-120`).
- **Default:** none
- **Lifetime:** synchronous within one call; the import itself is `pcall`-protected (`Tests/DataManager.lua:107`)
- **Writers:** `observe.ImportRoundtrip`, through the import: `KrowiAF_SavedData.CharacterList[testGuid]` and `NextCharacterId` (the import gives the made-up character the next registry id, `PutImportedCharacter`, `SavedVariables/SavedData.lua:252-265`, `GiveId` at `SavedVariables/SavedData.lua:78-87`), `KrowiAF_Achievements.Completed[earnedId]` (`FirstCompletedOn`, `EarnedBy[<id>]`, `SetEarnedBy`, `SavedVariables/Achievements.lua:56-82`), `KrowiAF_Achievements.NotCompleted[unearnedId][<id>]` (`SetNotEarnedBy` and `SetCriteriaProgress`, `SavedVariables/Achievements.lua:87-112`, `SavedVariables/Achievements.lua:114-128`); then the restores: `SavedData.RestoreCharacter(testGuid, character, nextCharacterId)`, which also rebuilds the id lookup (`SavedVariables/SavedData.lua:239-247`, `RebuildIds` at `SavedVariables/SavedData.lua:56-65`), and `Achievements.RestoreRecord` for each record (`SavedVariables/Achievements.lua:334-339`)
- **Readers:** the same function's checks (`Tests/DataManager.lua:111-120`)
- **Flags:** none
- **Notes:** the restore assigns the deep copies, so `Completed[earnedId]` and `NotCompleted[unearnedId]` become new table objects. Putting `NextCharacterId` back hands the made-up character's id to the next real character; the two records that held it are restored, so nothing keyed by it is left. `RestoreCharacter` and `RestoreRecord` exist only for this suite (their comments, `SavedVariables/SavedData.lua:239-240`, `SavedVariables/Achievements.lua:334-335`). Everything runs in one call, so no reload can land between the write and the restore. The text window used is `addon.Gui.TextFrame:Get("Data Manager test")`; the step refuses while `KrowiAF_TextFrame` is shown (`Tests/DataManager.lua:35-42`). The Retail-only `log-read-only` scenario (`observe.LogReadOnly`, `Tests/DataManager.lua:136-165`) opens the first Data Manager log read-only in the text window, inserts a letter, then Enter, waiting `settle = 0.2` s after each through `C_Timer.After` (`Tests/DataManager.lua:133`, `Tests/DataManager.lua:158`, `Tests/DataManager.lua:161`), and hides the window (`Tests/DataManager.lua:147-152`). Unlike the step runners' `After` (TEST-020) these two timers check no `live` table or run token.

### TEST-023 Escape suite game environment (gameMenuShown, armed, shownByScenario, previewOwner)
- **Category:** RUNTIME
- **Location:** `Tests/Escape.lua:44`, `Tests/Escape.lua:107-114`, `Tests/Escape.lua:248-311`
- **Clients:** Retail, Classic
- **Shape:** `escape.FrameKeys` (STATIC list: Tooltip, OptionsPicture, Options, Text, MapVerifier, CalendarSide, Calendar, RewardPreview, Achievements, GameMenu; `Tests/Escape.lua:44`); `gameMenuShown` boolean, an emulated game menu (`Tests/Escape.lua:107-141`); `armed` ("popup"|"menu"|"dropdown"|nil); `shownByScenario` set; `observations` list (also `escape.Observations`); `getters` map key -> frame (`Tests/Escape.lua:261-271`); `previewOwner` / `previewAchievementId`, a stand-in owner frame parented to `AchievementFrame` so the reward preview can pin (`Tests/Escape.lua:276-308`).
- **Default:** `gameMenuShown = false`, others nil/empty
- **Lifetime:** session; `gameEnv.Reset` clears per scenario (`Tests/Escape.lua:508-533`)
- **Writers:** `gameEnv.Arm`, `gameEnv.Show`, `escape.PressEscape`, `gameEnv.Reset`
- **Readers:** `escape.Run` and `OutsideState` (`Tests/Escape.lua:433-498`)
- **Flags:** none
- **Notes:** `escape.PressEscape` calls Blizzard's `CloseAllWindows()` from addon code (`Tests/Escape.lua:128,139`). `previewOwner` is an addon frame added as a child of Blizzard's `AchievementFrame` and stays for the session (hidden).

### TEST-024 StaticPopupDialogs["KrowiAF_TestEscape"] and KrowiAF_TestDropdown
- **Category:** EXTERNAL
- **Location:** `Tests/Escape.lua:248`, `Tests/Escape.lua:392-399`, `Tests/Escape.lua:413`
- **Clients:** Retail, Classic (dropdown branch only where `ToggleDropDownMenu` exists, `Tests/Escape.lua:410`)
- **Shape:** an entry added to Blizzard's global `StaticPopupDialogs` table: `{text = "<Title> escape test", button1 = "Close", hideOnEscape = true, whileDead = true, timeout = 0}`; a named global frame `KrowiAF_TestDropdown` from `UIDropDownMenuTemplate`.
- **Default:** created on the first "popup"/"dropdown" arm
- **Lifetime:** session; never removed
- **Writers:** `gameEnv.Arm` (`Tests/Escape.lua:392,413`)
- **Readers:** `StaticPopup_Show/Visible/Hide` (`Tests/Escape.lua:399-400,512-513`), `OutsideState` (`Tests/Escape.lua:447`)
- **Flags:** none

### TEST-025 SpecialCategories fakes and snapshot
- **Category:** RUNTIME
- **Location:** `Tests/SpecialCategories.lua:37-38`, `Tests/SpecialCategories.lua:126`, `Tests/SpecialCategories.lua:171-203`, `Tests/SpecialCategories.lua:533-576`
- **Clients:** Retail, Classic
- **Shape:** `namePrefix = "KAF Test "`, `fakeIds = {A = 999999001, B = 999999002, N = 999999003}`, `holidayFakeId = 999999004` (STATIC). `CreateFakes` makes categories -9990001..-9990003 and three Achievement objects registered into the live `addon.Data.Achievements` (`Tests/SpecialCategories.lua:171-186`). The scenarios watch, exclude and track them through `addon.WatchAchievement`, `addon.ExcludeAchievement`, `addon.TrackingAchievements[id]` (`Tests/SpecialCategories.lua:130-165`), so `KrowiAF_Achievements.Watched[9999990xx]` and `KrowiAF_SavedData.ExcludedAchievements[9999990xx]` are written; each kind's `Saved` check reads them through the owners' `Get` (`Tests/SpecialCategories.lua:138,149-152`), and the kinds' refills call `addon.SpecialCategories.LoadWatchedAchievements` / `ReloadWatchedAchievements` (`Tests/SpecialCategories.lua:140,384`). `snapshot = {Watched = CopyTable(<Watched>), Excluded = CopyTable(<ExcludedAchievements>)?, WatchListSub, ExcludedSub, ExcludedShow, TrackingSub}`, read through the owners' `Get` (`Tests/SpecialCategories.lua:550-557`).
- **Default:** nil
- **Lifetime:** synchronous within one `/kaftest special` call
- **Writers:** `CreateFakes`, `ResetFake` (clears the saved entries through the owner writes `Achievements.DropWatched` and `SavedData.Include`, `Tests/SpecialCategories.lua:196-203`; `SavedVariables/Achievements.lua:330-332`, `SavedVariables/SavedData.lua:189-194`), `DestroyFakes`, `gameEnv.Setup`/`Teardown`
- **Readers:** `special.Run` (`Tests/SpecialCategories.lua:492-512`)
- **Flags:** none
- **Notes:** `Teardown` puts the snapshot copies back through the test-only owner writes `Achievements.RestoreWatched` and `SavedData.RestoreExcluded`, which assign them, so the `KrowiAF_Achievements.Watched` and `KrowiAF_SavedData.ExcludedAchievements` table objects are still replaced (`Tests/SpecialCategories.lua:566-567`; `SavedVariables/Achievements.lua:341-345`, `SavedVariables/SavedData.lua:234-237`). `RestoreExcluded(nil)` removes `ExcludedAchievements` when the player had none. The four layout settings are restored through the real option setters (`Tests/SpecialCategories.lua:568-571`); the Excluded sub-categories setter flips instead of setting, so the suite writes the opposite value first (`Tests/SpecialCategories.lua:579-582`). `Teardown` is not `pcall`-protected (`Tests/SpecialCategories.lua:508-509`), though every scenario inside is. The load scenarios that switch profiles ("Other"/"Default") and replace `addon.LoadState.StillLoading` are SKIPped in game (`Tests/SpecialCategories.lua:672-691,762-767`).

### TEST-026 Navigation snapshot, test tab frame and history injection
- **Category:** RUNTIME
- **Location:** `Tests/Navigation.lua:437`, `Tests/Navigation.lua:464-475`, `Tests/Navigation.lua:496-520`, `Tests/Navigation.lua:546-593`, `Tests/Navigation.lua:609-616`
- **Clients:** Retail, Classic (`TitanTabSwitch` acts on Wrath only, `Tests/Navigation.lua:596-598`)
- **Shape:** `snapshot = {Shown, Tab = {addonName, tabName}?}`; `optionPath = "Layout.args.Header.args.BrowserHistory.args.Track"` (STATIC); `otherFrame`, a named global frame `KrowiAF_TestTabFrame` with `numTabs = 0` (`Tests/Navigation.lua:589-590`); a temporary record `{CategoryId, AchievementId = <first unknown id>}` appended to `addon.BrowsingHistory` records and `history.Index` moved, both put back in the same call (`Tests/Navigation.lua:561-571`).
- **Default:** nil
- **Lifetime:** synchronous per suite call; `KrowiAF_TestTabFrame` stays for the session
- **Writers:** `gameEnv.Setup`, `gameEnv.Teardown`, `gameEnv.ToggleOption` (sets Track off then always on, `Tests/Navigation.lua:496-503`), `gameEnv.SetCategoriesWidthOffset` (`window.categoriesFrameWidthOffset`, restored by `RunLayoutScenario`, `Tests/Navigation.lua:214-243`)
- **Readers:** `navigation.Run`
- **Flags:** none
- **Notes:** `ToggleOption` always leaves Track Achievement Browser History on; Setup refuses to run while it is off (`Tests/Navigation.lua:458-460`), so it ends as it started.

### TEST-027 WorldMap snapshot and the miniWorldMap CVar
- **Category:** EXTERNAL
- **Location:** `Tests/WorldMap.lua:185-258`
- **Clients:** Retail, Classic
- **Shape:** `snapshot = {Shown, Maximized, Strata, MiniWorldMap = GetCVar("miniWorldMap")}`; steps call `SetCVar("miniWorldMap", "1"|"0")`, `ToggleWorldMap()`, maximize/minimize, `WorldMapFrame:SetFrameStrata`, `addon.Gui.WorldMapButton:SetFrameStrata("HIGH")`.
- **Default:** nil
- **Lifetime:** the CVar is saved by the game client (outside the addon's saved variables); restored twice in `Teardown` (`Tests/WorldMap.lua:245,256`)
- **Writers:** `Open` (`Tests/WorldMap.lua:204`), `gameEnv.Teardown`
- **Readers:** `gameEnv.Setup` (`Tests/WorldMap.lua:185`)
- **Flags:** none
- **Notes:** the routine sets a CVar despite the repo's own rule against it (noted as predating the rule in `.claude/rules/taint.md`). It also calls `HideUIPanel`/`ShowUIPanel(WorldMapFrame)` from addon code (`Tests/WorldMap.lua:195,251-253`) and prints that the map stays tainted until a reload on Classic (`Tests/WorldMap.lua:263-264`).

### TEST-028 Earned suite constants, snapshot and counter swaps
- **Category:** RUNTIME
- **Location:** `Tests/Earned.lua:22-23`, `Tests/Earned.lua:98-120`, `Tests/Earned.lua:355-364`, `Tests/Earned.lua:479-490`, `Tests/Earned.lua:540-621`
- **Clients:** Retail, Classic
- **Shape:** `earned.Achievement = 862`, `earned.EventsAchievement = 605` (STATIC). `snapshot = {Shown, Tab, Flags = {AchievementEarnedUpdateSummaryFrameOnNextShow, ...AchievementsFrameOnNextShow}, Tracked = {[id] = IsTracked}, Selected = {[tabName] = SelectedCategory}}` (`Tests/Earned.lua:564-583`). `Count` swaps `addon.Objects.Category.GetAchievementNumbers` and `addon.GetAchievementNumbers` for counters and restores them after a `pcall` (`Tests/Earned.lua:99-120`). `DuringDataLoad` clears `addon.SpecialCategories.CurrentZone` and runs the call through `addon.LoadState.WithSpecialCategoriesNotLoaded` (`Tests/Earned.lua:355-364`).
- **Default:** nil
- **Lifetime:** synchronous within one call
- **Writers:** `gameEnv.Setup`/`Teardown`; `RunScenario` clears both earn flags and `AlwaysVisible` of achievements 862 and 605 before each scenario (`Tests/Earned.lua:487-490`); `addon.MarkEarnedInWindow` (`Data/AchievementCache.lua:267-284`)
- **Readers:** `earned.Run`
- **Flags:** none
- **Notes:** `AlwaysVisible` on 862 and 605 is cleared and never restored (`Tests/Earned.lua:488-490`). The earned steps mark these achievements earned in the window without the player earning them; only runtime flags change, the saved data is untouched (`Data/AchievementCache.lua:267-284`).

### TEST-029 Filters suite fakes, WithValues and WithFakes
- **Category:** RUNTIME
- **Location:** `Tests/Filters.lua:17-18`, `Tests/Filters.lua:78-102`, `Tests/Filters.lua:160-201`, `Tests/Filters.lua:797-828`
- **Clients:** Retail, Classic
- **Shape:** `fakeBaseId = 999999300`, `fakePatch = "040003"` (STATIC). Fake Achievement objects (not registered in `addon.Data.Achievements`) with `fakeInfo`/`fakePrevious` lookups. `WithValues(values, call)` sets each `{Key = setting, Value}` through `addon.Settings.Set` or `{Object, Field, Value}` directly, runs `call` in `pcall`, and restores in reverse order. Objects written directly: `addon.Settings.GetObject("search")` fields SearchNames, SearchIds, SearchDescriptions, SearchRewards, SearchCriteria (`Tests/Filters.lua:285-291`); `addon.Settings.GetObject("filters")` (the saved filters profile) fields EarnedBy, Ignore, CollapseSeries (`Tests/Filters.lua:338,385,474-480,510-533,573-580`); each tab's `Filters.SortBy.Criteria` and `Filters.CollapseSeries` (`Tests/Filters.lua:544,583`); `addon.Gui.SelectedTab` (`Tests/Filters.lua:578`); settings `searchBox.excludeExcluded`, `searchBox.onlySearchFiltered`, `advanced.placeholdersFilter`, `categories.watchList.ignoreFilters` (`Tests/Filters.lua:292-293,337,455,577`). `WithFakes` swaps `addon.GetAchievementInfo`, `addon.GetAchievmentName`, `addon.GetPreviousAchievement` (`Tests/Filters.lua:171-201`).
- **Default:** none
- **Lifetime:** synchronous per scenario; scenarios run one per frame through `C_Timer.After(0, Next)` (`Tests/Filters.lua:797-823`) so a "script ran too long" cut cannot fall between a set and its restore
- **Writers:** the scenario steps
- **Readers:** the scenario steps
- **Flags:** none
- **Notes:** the direct field writes go into the saved variable tables behind the settings store (the profile objects), bypassing `addon.Settings.Set`; they are restored the same way. `addon.GetAchievmentName` is spelled so in the addon.

### TEST-030 Guide stand-ins and savedOptions
- **Category:** RUNTIME
- **Location:** `Tests/Guide.lua:743-810`
- **Clients:** Retail, Classic (Ready check needs achievement 60962 on Retail, `Tests/Guide.lua:736-741`)
- **Shape:** `savedOptions = {["guides.<field>"] = {Value = old}}` for each option a scenario sets (field name lower-camel-cased: `ExpandedRow` -> `guides.expandedRow`, `Tests/Guide.lua:779-786`); stand-in frames on `UIParent`: `otherRow`, `sidePanelStandIn` (10x10, registered through `addon.Gui.RegisterSidePanel`, `Tests/Guide.lua:416-417`), `anchor` (100x20 at CENTER, given an `.Achievement` field), `objectivesStandIn` (400x20, hidden).
- **Default:** nil
- **Lifetime:** synchronous; stand-in frames stay for the session
- **Writers:** `gameEnv.SetOptions`, `gameEnv.Teardown` (restores settings, hides `Krowi_Tooltip`, clears `anchor.Achievement`)
- **Readers:** `guide.Run`
- **Flags:** none
- **Notes:** `sidePanelStandIn` is registered into the addon's side-panel chain and never unregistered (`Tests/Guide.lua:417`).

### TEST-031 Menu placeholder stand-in and recorder swaps
- **Category:** RUNTIME
- **Location:** `Tests/Menu.lua:291`, `Tests/Menu.lua:328-348`, `Tests/Menu.lua:437-448`, `Tests/Menu.lua:473-514`
- **Clients:** Retail, Classic
- **Shape:** `highestIdToScan = 100000` (STATIC). When no placeholder is registered, an `Achievement` object with `DoesNotExist = true` is put into `addon.Data.Achievements[<first unknown id>]` and removed by the returned cleanup (`Tests/Menu.lua:342-347`). A hidden holder frame with one texture `probe` checks picture files (`Tests/Menu.lua:437-448`). `gameEnv.Click` swaps `addon.Gui.RightClickMenu.TransmogSets.OpenJournal` and `.Print` for recorders and sets `rightClickMenu.transmogSets.openJournal` to false or resets it to default, then restores both (`Tests/Menu.lua:497-509`). Other swaps: `popup.ShowExternalLink` (`Tests/Menu.lua:189`), `slot.Opener` (`Tests/Menu.lua:397`).
- **Default:** nil
- **Lifetime:** synchronous; the probe frame stays for the session
- **Writers:** `finders.placeholder`, `gameEnv.HasPicture`, `gameEnv.Click`
- **Readers:** `menu.Run`
- **Flags:** none
- **Notes:** the restore in `gameEnv.Click` runs after `pcall(entry.Func)` (`Tests/Menu.lua:507-509`).

### TEST-032 Memory idle-minute probe (idleFrame, measuring)
- **Category:** EXTERNAL
- **Location:** `Tests/Memory.lua:420-495`
- **Clients:** Retail, Classic
- **Shape:** `idleSeconds = 60`; `idleEvents = {AREA_POIS_UPDATED, PLAYER_ENTERING_WORLD, UPDATE_ALL_UI_WIDGETS, ZONE_CHANGED_NEW_AREA, CRITERIA_UPDATE, EVENT_SCHEDULER_UPDATE}`; one reusable `idleFrame` registering those events and an `OnUpdate` heap watcher for 60 s; `measuring` flag blocks a second run.
- **Default:** nil
- **Lifetime:** session; unregistered after the minute (`Tests/Memory.lua:453-455`)
- **Writers:** `ObserveIdleMinute`, `Suites.memory`
- **Readers:** `Ready.memory` (`Tests/Memory.lua:469-477`)
- **Flags:** none
- **Notes:** the suite runs `collectgarbage("collect")` (a short freeze) and calls the live jobs many times against the real state (`Tests/Memory.lua:253-310`): `probe.SweepOnce` (`TaintDiagnostics.lua:198-200`), `memory.RefreshEvents`, `EventScheduler.OnSchedulerUpdate`, `EventScheduler.ReadForTest`, and `EventObserver.RunOnce` (`Tests/Memory.lua:275-276`, scenario `observer-run` at `Tests/Memory.lua:56`, Retail). The observer's store is `KrowiAF_SavedData.EventObservations`, taken once through the owner's `Table` and kept in the local `store`, unless a test model is set (`Features/EventReminders/Data/EventObserver.lua:31,35-40`; the key is declared for that module, `Features/EventReminders/Data/EventObserver.lua:5`), so in game this job can write learned observations exactly as the feature's own 300 s run does. Two jobs open and close the event timeline once, as the player would (`Tests/Memory.lua:245-251`). A matrix single-feature step skips the minute (`Tests/Memory.lua:484-488`).

### TEST-033 Tracking: the player's tracked achievements
- **Category:** EXTERNAL
- **Location:** `Tests/Tracking.lua:276-407`, `Tests/Tracking.lua:550-569`
- **Clients:** Retail, Classic
- **Shape:** `live.Before` = the tracked ids before the run (`Tests/Tracking.lua:554`). Steps fill the game tracker to `MAX_TRACKED_ACHIEVEMENTS` with untouched achievements through `AddTrackedAchievement`, may track an earned one, press a row's Track (`row:ToggleTracking()`), and untrack through `C_ContentTracking.StopTracking` (Retail) or `RemoveTrackedAchievement` (Classic) (`Tests/Tracking.lua:276-378`). `Restore` untracks everything the run added and re-tracks `Before` (`Tests/Tracking.lua:387-407`).
- **Default:** none
- **Lifetime:** game-side tracking (server/character state, outside the addon's saved variables); restore held only in `live` (in memory)
- **Writers:** the steps; `Restore` at `Finish`, or after combat ends (`Tests/Tracking.lua:463-476`)
- **Readers:** `Finish` reports which ones the game would not take back (`Tests/Tracking.lua:437-446`)
- **Flags:** none
- **Notes:** a completed achievement the player tracked before can stay untracked: the game refuses to track it again (`Tests/Tracking.lua:439-441`). A `/reload` mid-run leaves the tracker as the run left it.

### TEST-034 Timeline models, Snapshot and Restore
- **Category:** RUNTIME
- **Location:** `Tests/Timeline.lua:43-54`, `Tests/Timeline.lua:146-191`, `Tests/Timeline.lua:393-410`, `Tests/Timeline.lua:951-1006`, `Tests/Timeline.lua:1503`
- **Clients:** Retail, Classic (most scenarios Retail only)
- **Shape:** STATIC model values: `now = 1800000100`, `europe = 3`, `untilReset = 417500`, `otherPoi = 99001`, `otherName = "Test Rift: Northern Shore"`, `poiNames`, `leftOut`, `fixedLanes`, `windowKeys` (the six `eventReminders.timeline.*` keys offsetX, offsetY, width, height, showUntracked, hideCompleted). Model sources `timelineSource`, `schedulesSource`, `schedulerSource` (its `GetScheduledEvents` returns `addon.Tests.Events.Fixture()` plus four occurrences of poi 99001) are injected into the live feature through `Timeline.UseSourceForTest`, `EventSchedules.UseSourceForTest`, `EventScheduler.UseSourceForTest` (`Tests/Timeline.lua:186-191`); mutable model state `shiftDown`, `clockOffset`, `onIsland`, `bossUp`, `othersListed`. `Snapshot()` = `{Settings = {[windowKey] = value}, Shown, Entries = {{trackKey, eventId, value}, ...}}` for every event of every type (`Tests/Timeline.lua:951-963`).
- **Default:** nil
- **Lifetime:** the scenarios: synchronous, restored after a `pcall` (`Tests/Timeline.lua:988-1006`); the live steps: `live.Saved`, restored at `Finish` (in memory)
- **Writers:** `Prepare` (sets showUntracked/hideCompleted off, every lane's event toggles on, `Tests/Timeline.lua:393-410`); scenario kinds set offsets/size (`Tests/Timeline.lua:871-874`), toggles (`Tests/Timeline.lua:837-838`), event entries (`Tests/Timeline.lua:212,481`); step `untracked-click` sets showUntracked off, hideCompleted off and Siege's lane untracked (`Tests/Timeline.lua:1239-1244`); `Restore` (`Tests/Timeline.lua:965-983`)
- **Readers:** `timelineTests.Run`, `Finish` (`Tests/Timeline.lua:1332`)
- **Flags:** none
- **Notes:** `describe.Pins` swaps `addon.Gui.Guide.Waypoint.GetCurrentActions` for a recorder inside a `pcall` (`Tests/Timeline.lua:543-583`). Tracking entries are written through `addon.Settings.SetEntry` to `eventReminders.calendarEvents`, `.widgetEvents` or `.worldEvents` by event type (`Tests/Timeline.lua:199-215`). A `/reload` during the live steps leaves those settings as the step set them. The `show-hide` scenarios (Retail and Classic, `Tests/Timeline.lua:134-137`) call the timeline window's own `OnHide` then `OnShow` scripts directly under `pcall` (`describe.ShowHide`, `Tests/Timeline.lua:900-909`; the scripts at `Features/EventReminders/Timeline/Timeline.lua:1815`, `Features/EventReminders/Timeline/Timeline.lua:1837`), so the window's event registrations go through a hide and a show while it stays shown. `ToggleAchievementWindow` reads `KrowiAF_SavedData.Tabs` through the owner's `Get` (`Tests/Timeline.lua:1064-1066`).

### TEST-035 PopUps: details snapshot, alert caps and option nudges
- **Category:** RUNTIME
- **Location:** `Tests/PopUps.lua:20-122`, `Tests/PopUps.lua:168-175`, `Tests/PopUps.lua:199-201`, `Tests/PopUps.lua:260-278`, `Tests/PopUps.lua:288-413`, `Tests/PopUps.lua:854-876`, `Tests/PopUps.lua:995-1000`
- **Clients:** Retail, Classic
- **Shape:** STATIC option paths `location = "Features.EventReminders.Settings.PopUps.Location."`, `sideButtonsAnchor = "Features.EventReminders.Settings.General.Style.SideButtonsAnchor"`. `SaveDetails()` = `{[calendarEventId] = EventDetails or false}` (`Tests/PopUps.lua:108-114`); `SetMaxAlerts(2)` stores and overwrites `maxAlerts` on the addon's two alert subsystems (`Tests/PopUps.lua:89-102`); `ClearPopUps` empties `queuedAlerts` and hides active pop-ups (`Tests/PopUps.lua:75-86`). In-game scenarios set the options through their option-table setters (`Node(path).set`) and back: Y offset +1 (`Tests/PopUps.lua:168-175`), AppliesTo (`Tests/PopUps.lua:306-309`), side-buttons anchor (`Tests/PopUps.lua:260-278`), and the Show/Hide placeholder buttons (`Tests/PopUps.lua:321,357-365,854-876`).
- **Default:** none
- **Lifetime:** the scenarios: synchronous; `live.SavedDetails` restored at `Finish` (`Tests/PopUps.lua:902`)
- **Writers:** the scenarios and steps above
- **Readers:** the same
- **Flags:** none
- **Notes:** `only-reminders` restores AppliesTo without a `pcall` around `NudgeOffset` (`Tests/PopUps.lua:306-309`). The scenarios that create and delete the profiles `KrowiAF_Tests_PopUps` / `KrowiAF_Tests_SideButtons`, set `eventReminders.enabled`, hook `AlertFrame.UpdateAnchors` with `hooksecurefunc` or reload the addon are all behind `env.Reload`/`env.ShowGameToast`, which only the headless runner provides (`Tests/PopUps.lua:473-500`, `Tests/PopUps.lua:572-593`, `Tests/PopUps.lua:596-629`, `Tests/PopUps.lua:630-643`, `Tests/PopUps.lua:721-782`; the `hooksecurefunc(AlertFrame, "UpdateAnchors", Pin)` is at `Tests/PopUps.lua:608`). The run hides every event reminder showing at the time (`Tests/PopUps.lua:1014`).

### TEST-036 Events and Schedules: forced toggles, fixture and chat-pass records
- **Category:** RUNTIME
- **Location:** `Tests/Events.lua:75-78`, `Tests/Events.lua:159`, `Tests/Events.lua:423-437`, `Tests/Events.lua:486-531`, `Tests/Events.lua:539-574`, `Tests/Events.lua:821-898`, `Tests/Schedules.lua:599-664`
- **Clients:** Retail, Classic (world/widget toggles Retail only, `Tests/Events.lua:825`, `Tests/Schedules.lua:601`)
- **Shape:** `surgeOrder = {8938, 8936, 8939, 8937, 8940}` and the Curse Surge fixture `events.Fixture()` (STATIC, `Tests/Events.lua:75-78,159`). `ForceToggles` saves and forces on `eventReminders.enabled`, `eventReminders.worldEvents[surge pois]`, `eventReminders.widgetEvents[4731]` (`Tests/Events.lua:821-836`); Schedules forces on the world/widget entries of its scenarios (`Tests/Schedules.lua:599-614`). The fixture is loaded into the live scheduler cache (`scheduler.LoadForTest`, `Tests/Events.lua:876`) and the real data reloaded after (`gameEnv.Restore` -> `scheduler.Reset()` + `EnsureData()`, `Tests/Events.lua:918-922`). The date-line scenarios set `eventReminders.dateTimeFormat.startTimeAndEndTime`, `.timeDisplay.line1`, `.line2`, `.compact` and swap `addon.MonthNames`, `addon.WeekdayNames`, `alertSystem.LocalizeDateNames` (`Tests/Events.lua:486-525`). `DescribeChatPasses` writes test events `kaftest-chat-<i>` into the alert system's in-memory lists `alertSystem.Shown.ActiveEventPopUpsShown` / `ActiveEventChatMessagesShown` (`Features/EventReminders/AlertSystem.lua:7-13`) and swaps `alertSystem.Print`, then removes its entries (`Tests/Events.lua:539-567`).
- **Default:** none
- **Lifetime:** synchronous; the scenario loop is `pcall`-protected and the toggles restored after it (`Tests/Events.lua:880-893`; `Tests/Schedules.lua:651-662`)
- **Writers:** as listed
- **Readers:** the scenarios
- **Flags:** none
- **Notes:** `DescribeChatPasses` calls the real `ForgetEndedReminders(now)` (`Tests/Events.lua:560`), which also prunes the player's own ended entries from those two lists (`Features/EventReminders/AlertSystem.lua:651-653`); the lists live in memory only, made at file load (`Features/EventReminders/AlertSystem.lua:5-13`; the active ones also wiped at PLAYER_ENTERING_WORLD while reminders are on, `Features/EventReminders/AlertSystem.lua:754-763`), so no saved data changes. The date-line scenario's setting restore is not `pcall`-protected: the `pcall` covers only the text call (`Tests/Events.lua:513-523`).

### TEST-037 Small swaps: Features, Progress, Tooltip
- **Category:** RUNTIME
- **Location:** `Tests/Features.lua:148-158`, `Tests/Features.lua:216-225`, `Tests/Progress.lua:123-153`, `Tests/Progress.lua:175-178`, `Tests/Tooltip.lua:303-320`, `Tests/Tooltip.lua:433-482`
- **Clients:** Retail, Classic
- **Shape:** Features swaps `addon.IsCustomModifierKeyDown`, the feature target's `Open` and `Toggle` for recorders and calls `KrowiAF_RunBinding` (`Tests/Features.lua:148-158,216-225`). Progress swaps `addon.GetAchievementInfo` and a `filters.GetFilters`, and sets `categories.tooltip.showNotObtainable` around a `pcall` (`Tests/Progress.lua:123-153`, `Tests/Progress.lua:175-178`); in game `gameEnv.TooltipOwner` makes one unnamed 1x1 frame on `UIParent` at CENTER, once per session, as the tooltip owner (`Tests/Progress.lua:285-292`). Tooltip creates `anchor` and a stand-in `categoryButton` on `UIParent` (`Tests/Tooltip.lua:303-320`) and clears the Blizzard global `GetItemInfo` while a scenario shows a tooltip, restoring it at `Teardown` (`Tests/Tooltip.lua:440-445,469-474`).
- **Default:** none
- **Lifetime:** synchronous
- **Writers:** as listed
- **Readers:** as listed
- **Flags:** none
- **Notes:** the Tooltip run prints that the global `GetItemInfo` stays tainted until the next reload (`Tests/Tooltip.lua:488-489`). Only clients that still have the global (12.1.0 with deprecation fallbacks) get the write (`Tests/Tooltip.lua:439-445`).

### TEST-038 KrowiAF_DebugTable.Pictures
- **Category:** PERSISTED
- **Location:** `Tests/Pictures.lua:18`, `Tests/Pictures.lua:879-885`, `Tests/Pictures.lua:1269-1283`, `Tests/Pictures.lua:1046-1063`, `Tests/Pictures.lua:969`
- **Clients:** Retail, Classic
- **Shape:** the last 5 `/kaftest pictures` runs, oldest first. A run is inserted when it starts and filled in place, so a `/reload` mid-run keeps what it took.
  ```
  KrowiAF_DebugTable.Pictures = {
    { Time = "YYYY-MM-DD HH:MM:SS", Build = string, Client = "Retail"|"Classic",
      Screen = {Width, Height},          -- GetPhysicalScreenSize()
      UIScale = number,                  -- UIParent:GetEffectiveScale()
      Shots = { { Name = <picture name>, Time = string, PinkTime = string?,
                  Left, Right, Top, Bottom = px, Width, Height = UI units,
                  Inner = {Left, Right, Top, Bottom} }, ... },
      Finished = true? }, ...
  }
  ```
- **Default:** `{}` on the first run, made by the owner's `Table("Pictures")`, which also makes `KrowiAF_DebugTable` when missing (`Tests/Pictures.lua:880`; `SavedVariables/Owner.lua:105-122`; key declared for `Tests/Pictures.lua` at `SavedVariables/DebugTable.lua:16`)
- **Lifetime:** saved (`KrowiAF_DebugTable`, account); trimmed to `keepRuns = 5` (`Tests/Pictures.lua:18,882-884`)
- **Writers:** `SaveRun` (`Tests/Pictures.lua:879-885`), `Shoot` (`Tests/Pictures.lua:1046-1047,1062`), `Finish` (`Tests/Pictures.lua:969`)
- **Readers:** not found in the shipped tree (repo tool `.claude/tools/Make-HelpPictures.ps1`, header lines 7-8)
- **Flags:** none

### TEST-039 KrowiAF_DebugTable.PicturesRestore and PicturesRestoreProfile
- **Category:** PERSISTED
- **Location:** `Tests/Pictures.lua:357-370`, `Tests/Pictures.lua:838-875`
- **Clients:** Retail, Classic
- **Shape:** an undo journal for the settings the pictures run changes: `PicturesRestore = {[settingKey] = playerValue}` (first value seen per key), `PicturesRestoreProfile = <options profile name>`. Keys written: `achievements.temporarilyObtainableHeaderColors`, `achievements.warbandHeaderColor` (`Tests/Pictures.lua:381-382`), `rewardPreview.defaultWidth`, `rewardPreview.defaultHeight` (set to their declared defaults, `Tests/Pictures.lua:668-669`).
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_DebugTable`, account; tied to one options profile); cleared when restored
- **Writers:** `SetForRun`, through the owner's `Table("PicturesRestore")` and, when no profile is noted yet, `Set("PicturesRestoreProfile", <current options profile>)` (`Tests/Pictures.lua:360-370`; keys declared for `Tests/Pictures.lua` at `SavedVariables/DebugTable.lua:17-18`); `RestoreOptions` clears both through `Set(key, nil)` (`Tests/Pictures.lua:860-861`)
- **Readers:** `RestoreOptions` (`Tests/Pictures.lua:841-868`), called from `Restore` at the end of a run (`Tests/Pictures.lua:922`) and at every `PLAYER_LOGIN` (TEST-040)
- **Flags:** none
- **Notes:** on a login with another options profile current, the values wait (`Tests/Pictures.lua:846-849`), with no limit on how long. A pre-settings-store key without a dot is mapped through `addon.Settings.Renames.Values["Achievements." .. key]` (TEST-M04).

### TEST-040 restoreAtLogin (PLAYER_LOGIN)
- **Category:** EXTERNAL
- **Location:** `Tests/Pictures.lua:870-875`
- **Clients:** Retail, Classic
- **Shape:** an unnamed frame registered for `PLAYER_LOGIN`; on the event unregisters itself and calls `RestoreOptions()`.
- **Default:** registered at file load for every player
- **Lifetime:** once per login/reload
- **Writers:** `Tests/Pictures.lua:870-875`
- **Readers:** game event dispatch
- **Flags:** none
- **Notes:** for a player with no `KrowiAF_DebugTable` it returns at once: the owner's `Get("PicturesRestore")` creates nothing (`Tests/Pictures.lua:842-845`; `SavedVariables/Owner.lua:96-103`).

### TEST-041 Pictures run constants and the DebugEnabled swap
- **Category:** RUNTIME
- **Location:** `Tests/Pictures.lua:12-21`, `Tests/Pictures.lua:1286-1291`, `Tests/Pictures.lua:919-921`
- **Clients:** Retail, Classic
- **Shape:** STATIC: `pictureAchievement = 42328`, `pictureExpansion = addon.L["Mists of Pandaria"]`, timings (TEST-020), `monthCursor = addon.Gui.Calendar.MonthCursor` captured at load (`Tests/Pictures.lua:21`). During a run `addon.Diagnostics.DebugEnabled` is replaced by a function returning false (in memory only) and put back in `Restore`.
- **Default:** the swap holds `live.DebugEnabled = <original function>`
- **Lifetime:** session; for the run's duration
- **Writers:** `Suites.pictures` (`Tests/Pictures.lua:1288-1291`), `Restore` (`Tests/Pictures.lua:919-921`)
- **Readers:** every `addon.Diagnostics.DebugEnabled()` caller during the run
- **Flags:** none
- **Notes:** while the swap is in place, `/kaftest <suite>` itself reports debug mode as off (`Tests/Tests.lua:159`). A `/reload` drops the swap (it is not saved). `Restore` also puts back the calendar month, closes pop-outs the run opened, and hides the achievement window if it was closed before (`Tests/Pictures.lua:887-923`).

### TEST-042 Options run: the options window's saved state
- **Category:** RUNTIME
- **Location:** `Tests/Options.lua:1293-1305`, `Tests/Options.lua:1559-1569`
- **Clients:** Retail, Classic
- **Shape:** `live.SavedBefore` = deep copy of `addon.Options.Window.Controller:GetSaved()`, which is `KrowiAF_SavedData.OptionsWindow`, taken through the owner's `Table("OptionsWindow")` = `{Window = <library's shared place, size, help pane, search ticks>, LastSection = sectionId, Seen = {[sectionId] = version}}` (`Options/Window/Window.lua:9-19,112,122`; key declared for that module at `SavedVariables/SavedData.lua:35`); `live.WasShown = LastSection` when the window was open.
- **Default:** none
- **Lifetime:** in memory for the run; at `Finish` the saved table is wiped and refilled from the copy in place (`Tests/Options.lua:1300-1304`)
- **Writers:** `Suites.options`, `Restore`
- **Readers:** `Restore`
- **Flags:** none
- **Notes:** the run opens sections (which writes `Seen` and `LastSection`), clicks Blizzard's game menu and Settings buttons through the kit, and clicks Clear all / Include all / Reset Profile then No, never Yes (`Tests/Options.lua:737-744`, `Tests/Options.lua:795-830`); for Clear all and Include all it counts the leaves of `KrowiAF_Achievements.Watched` and `KrowiAF_SavedData.ExcludedAchievements`, read through the owners' `Get`, before and after, to prove No kept them (`wipeCases`, `Tests/Options.lua:777-781`). The restore's wipe-and-refill of `OptionsWindow` is not a saved-writes failure: the key's module is outside `SavedVariables/`, so the check counts it as that module's (`Tests/SavedWrites.lua:96-105`). A `/reload` mid-run leaves `OptionsWindow` as the run left it. Profile create/copy/delete (`KrowiAF_Tests_ProfileA/B`) is headless only (`Tests/Options.lua:257-258`). The key-binding scenarios run on a model through `gui:UseBindingsForTest` and never touch real bindings (`Tests/Options.lua:44-73`).

### TEST-043 Scheduler probe (probeFrame, calling, running)
- **Category:** EXTERNAL
- **Location:** `Tests/Scheduler.lua:20-21`, `Tests/Scheduler.lua:135-166`, `Tests/Scheduler.lua:253-288`
- **Clients:** Retail (needs `C_EventScheduler`, `Tests/Scheduler.lua:154-156`)
- **Shape:** `waitSeconds = 10`, `managerFields = {"timer", "warnings", "blockRefresh"}`, `rawLines = 12`, `coiledIsle = 2512`, `curseSurges = {8936..8940}` (STATIC); one reusable `probeFrame` registered for `EVENT_SCHEDULER_UPDATE` for the run (`Tests/Scheduler.lua:256-265`); `calling` label, `firedDuring` per call, `firedAfter` count, `running` flag.
- **Default:** nil
- **Lifetime:** session; the frame stops listening after the 10 s wait or on error (`Tests/Scheduler.lua:163-166,270,279`)
- **Writers:** `Suites.scheduler`, `Call`
- **Readers:** `Ready.scheduler`
- **Flags:** none
- **Notes:** results are observations only, no scenarios; it calls `C_EventScheduler.RequestEvents` from addon code (`Tests/Scheduler.lua:249`).

### TEST-044 Plugins snapshot and preset marks
- **Category:** RUNTIME
- **Location:** `Tests/Plugins.lua:196-236`, `Tests/Plugins.lua:361-374`, `Tests/Plugins.lua:384-386`
- **Clients:** Retail (scenarios); Classic runs one read-only scenario (`Tests/Plugins.lua:40-42`)
- **Shape:** `snapshot = {[tabName] = {Category, Achievement}}` of the addon tab buttons' `SelectedCategory`/`SelectedAchievement`; `Preset` sets `AlwaysVisible = true` on the picked category path and the tab's selection, and returns an undo for the marks (`Tests/Plugins.lua:220-236`).
- **Default:** nil
- **Lifetime:** across timers within the run (async), restored at `Teardown`
- **Writers:** `Preset`, `gameEnv.Teardown`
- **Readers:** same
- **Flags:** none
- **Notes:** needs Zygor Guides Viewer and the achievement window not loaded yet, so it is meant for `/kaftest login plugins` (`Tests/Plugins.lua:238-249`); `FirstDraw.plugins` is set on Retail only (`Tests/Plugins.lua:384-386`).

### TEST-045 addon.SavedWrites.Pending
- **Category:** STATIC
- **Location:** `Tests/SavedWrites.lua:11-12`, `Tests/SavedWrites.lua:19-21`
- **Clients:** Retail, Classic (`Tests/Files.xml:2`, loaded for every player)
- **Shape:** `addon.SavedWrites = {Pending, Start, Check, Report}`; `Pending = { [path: string] = true }`: saved-variable paths still written directly while their area moves to its owner; a change under one is reported as pending, not failed.
  ```
  Pending = {}   -- empty; example of a key form: ["KrowiAF_SavedData.Tabs"] = true
  ```
- **Default:** `{}` (`Tests/SavedWrites.lua:21`)
- **Lifetime:** static
- **Writers:** not found (only the declaration)
- **Readers:** `Diff` (`Tests/SavedWrites.lua:65-67`)
- **Flags:** none
- **Notes:** empty at baseline, so the pending branch of `Diff` and the observation's "pending" list never fill in game (`Tests/SavedWrites.lua:126-127`). `Check(session, {Strict = true})` would ignore it; the in-game runner never passes options (`Tests/Tests.lua:194`).

### TEST-046 skipped (the runner's own records)
- **Category:** STATIC
- **Location:** `Tests/SavedWrites.lua:16-17`
- **Clients:** Retail, Classic
- **Shape:** `{ ["KrowiAF_DebugTable.Tests"] = true }`: paths `Diff` leaves out, since the runner writes them around every suite.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Diff` (`Tests/SavedWrites.lua:62-64`)
- **Flags:** UNCLEAR (Hypothesis: a guard kept from before the key was declared; it cannot take effect now)
- **Notes:** `Diff` tests the logged paths first (`Tests/SavedWrites.lua:58-61`), and `Check` marks every declared key whose module is outside `SavedVariables/` as logged (`Tests/SavedWrites.lua:99-105`); `Tests` is declared for `Tests/Tests.lua` (`SavedVariables/DebugTable.lua:14`), so the path is always counted as covered before the `skipped` test is reached.

### TEST-047 yieldEvery and visited
- **Category:** RUNTIME
- **Location:** `Tests/SavedWrites.lua:23-33`
- **Clients:** Retail, Classic
- **Shape:** `yieldEvery = 2000` (STATIC): tables copied or compared between two yields; `visited`: a counter shared by `Copy` and `Diff`, reset to 0 at each yield. `Step()` yields only when called inside a coroutine (`coroutine.running()`).
- **Default:** `visited = 0` (`Tests/SavedWrites.lua:24`)
- **Lifetime:** session; the counter carries over between checks (it is never reset at `Start`)
- **Writers:** `Step` (`Tests/SavedWrites.lua:25-33`)
- **Readers:** `Step`, called from `Copy` (`Tests/SavedWrites.lua:36`) and `Diff` (`Tests/SavedWrites.lua:57`)
- **Flags:** none
- **Notes:** the in-game runner resumes the coroutine once a frame through `C_Timer.After(0)` (`Sliced`, `Tests/Tests.lua:122-136`), so a copy or compare of about 2000 tables runs per frame; the runner's comment says this keeps Krowi's 6.5 MB file under the game's script time limit (`Tests/Tests.lua:180-182`).

### TEST-048 The saved-writes session (copy before, write log during)
- **Category:** RUNTIME
- **Location:** `Tests/SavedWrites.lua:35-52`, `Tests/Tests.lua:180-240`
- **Clients:** Retail, Classic
- **Shape:** made by `savedWrites.Start` in a coroutine before each suite, held in the local `session` of `tests.Run` until the check after it.
  ```
  session = {
    Before = { [ownerName: string] = <deep copy of the owner's table> | <its non-table value> },  -- example: ["KrowiAF_SavedData"] = {...}
    Log = {
      Paths = { path, ... },          -- each saved path an owner write, Table or Set named while the log ran, e.g. "KrowiAF_Achievements.Watched[60962]"
      Seen  = { [path] = true }       -- added by StartWriteLog (SavedVariables/Owner.lua:308-311)
    }
  }
  ```
  The owners copied are those made through `addon.SavedVariables.New`, in load order: `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier` (`SavedVariables/Files.xml:2-6`, `SavedVariables/Owner.lua:286,291-293`). `KrowiAF_Settings` and the three legacy variables (`KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, a plain table at `SavedVariables/Legacy.lua:6-12`, not made through `New`) are not copied or checked. A detached owner's copy is its stand-in (`SavedVariables/Owner.lua:88-90`).
- **Default:** nil
- **Lifetime:** in memory, from `Start` (before the suite) to `Check` (after it reports); for an async suite across the whole run, with a full copy of the four saved variables held all that time
- **Writers:** `savedWrites.Start` (`Tests/SavedWrites.lua:44-52`), which also starts the write log: every owner's write functions, `Table` and `Set` are replaced by wrappers that add the paths they change (`SavedVariables/Owner.lua:232-274`, `SavedVariables/Owner.lua:308-315`); the log is stopped by `Check` (`Tests/SavedWrites.lua:91`), by `tests.Run` when combat began during the copy (`Tests/Tests.lua:216-219`) or when the suite raised (`Tests/Tests.lua:231-234`); the owners' plain functions come back once no log is active (`SavedVariables/Owner.lua:317-329`)
- **Readers:** `savedWrites.Check` (`Tests/SavedWrites.lua:90-115`), called from `tests.Run`'s `Finish` (`Tests/Tests.lua:184-209`)
- **Flags:** none
- **Notes:** when the copy raises, the suite still runs without a check and its run gets the observation "saved-writes: no check, the copy before the suite did not run" (`Tests/Tests.lua:186-193,212-214`). An async suite that errors later inside a timer never calls `Finish`, so its log is never stopped: the owners' functions stay wrapped and the log keeps collecting every distinct path written until the next reload (`SavedVariables/Owner.lua:298-306`; nothing else calls `StopWriteLog` in the shipped tree). Two overlapping checks (a login run while another suite's copy runs) each get every path (`SavedVariables/Owner.lua:295-297`).

### TEST-049 The saved-writes check result and its report
- **Category:** RUNTIME
- **Location:** `Tests/SavedWrites.lua:54-133`
- **Clients:** Retail, Classic
- **Shape:** `Check` compares each owner's copy with its table now, below the owner's name, and returns:
  ```
  {
    Unlogged = { path, ... },        -- sorted; changed with no logged path at or above it
    Pending = { path, ... },         -- sorted; changed under a TEST-045 key
    PendingKeys = { [key] = true },
    Covered = number                 -- logged paths Diff reached
  }
  ```
  A path counts as logged when the write log named it or it is a declared key whose module is outside `SavedVariables/` (the feature's or module's own table: in `KrowiAF_SavedData` Tabs, TabKeys, RememberLastPosition, FirstTimeSetUp, OptionsWindow, EventObservations, AchievementPopouts, LastPopoutPosition; in `KrowiAF_DebugTable` TaintDiagnostics, Tests, TestRequest, Pictures, PicturesRestore, PicturesRestoreProfile; every key of `KrowiAF_MapVerifier`; `Tests/SavedWrites.lua:96-105`, `SavedVariables/SavedData.lua:31-35`, `Features/EventReminders/Data/EventObserver.lua:5`, `Features/PopOut/AchievementPopout.lua:9-10`, `SavedVariables/DebugTable.lua:13-18`, `SavedVariables/MapVerifier.lua:6,13-16`). Of the declared keys, only those declared for `SavedVariables/` files (CharacterList, NextCharacterId, ExcludedAchievements, Completed, NotCompleted, Watched, Where) can fail the check; any other top-level key (`Version`, the runner's and retired keys, an undeclared one) can too. `Report(suiteName, result)` returns a FAIL result `{Name = "saved-writes", Status = "FAIL", Line = "<suite>/saved-writes: FAIL changed without an owner write: <paths>"}` or nil, and always the observation `"saved-writes: <Covered> changed through owner writes; written directly, pending: <keys|none>"` (`Tests/SavedWrites.lua:120-133`), which go into the run (TEST-006).
- **Default:** none
- **Lifetime:** in memory, one per suite run; the FAIL line and the observation are saved with the run (TEST-006, TEST-007, TEST-008)
- **Writers:** `savedWrites.Check` (`Tests/SavedWrites.lua:90-115`), `Diff` (`Tests/SavedWrites.lua:56-87`)
- **Readers:** `savedWrites.Report` (`Tests/SavedWrites.lua:120-133`), `tests.Run`'s `Finish` (`Tests/Tests.lua:194-208`)
- **Flags:** none
- **Notes:** `Covered` counts every logged path `Diff` reaches, changed or not, so the observation's "changed through owner writes" overstates: a module's key that did not change is counted too (`Tests/SavedWrites.lua:58-61`). A table where there was none (or the reverse) is reported as the one path, not its leaves (`Tests/SavedWrites.lua:68,79-86`). A check that raised adds the observation "saved-writes: the check did not run: <error>" and the run still reports (`Tests/Tests.lua:201-207`). The check never fails a run for the runner's own records (TEST-046, TEST-005).

### TEST-050 Events: login stories (the session put back to before the login passes)
- **Category:** RUNTIME
- **Location:** `Tests/Events.lua:60-69`, `Tests/Events.lua:147-152`, `Tests/Events.lua:576-696`, `Tests/Events.lua:793-798`
- **Clients:** Retail, Classic; the two holiday stories need the headless calendar model and are skipped in game (`Tests/Events.lua:794-795`)
- **Shape:** `BeforeLoginPasses` saves and empties the four lists of `alertSystem.Shown` (ER-018, ER-019, ER-023, ER-024), saves `alertSystem.LoginPassRan` (ER-166) and sets both marks false, swaps the four event-start triggers of `alertSystem.Triggers` (ER-008) for fixed chat-only ones, swaps `alertSystem.Print` for a line counter, and saves `eventReminders.upcomingCalendarEvents.enabled` (`Tests/Events.lua:578-607`). The stories run the refresh's reminder step (`RemindOnRefresh`) and the login passes on test events `kaftest-login-1` and `kaftest-login-2` or the model's holiday; the holiday stories set that setting (`Tests/Events.lua:639-666`).
- **Default:** none
- **Lifetime:** synchronous; the story runs under `pcall`, and `RestoreSession` puts back the lists, marks, triggers, `Print` and the setting after it, also when it raised (`Tests/Events.lua:609-624`, `Tests/Events.lua:678-687`)
- **Writers:** as listed
- **Readers:** the three `LoginPass` scenarios (`Tests/Events.lua:147-152`) through `TellLoginStory` (`Tests/Events.lua:671-696`)
- **Flags:** none
- **Notes:** in game the active story calls the real active login pass, which may start the refresh ticker (`Features/EventReminders/AlertSystem.lua:778-782`). A normal login has started it already unless every login reminder is off (`Tests/Events.lua:668-670`); then it keeps running after the run until the next reload. The setting is written and restored through `addon.Settings.Set` (`Tests/Events.lua:623`).

## Migrations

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

## Suggestion candidates

### TEST-C01 Keep test commands and their login hooks out of the player build
- **Current behaviour:** `/kaftest` is registered for every player (TEST-017), and two login handlers run for everyone (TEST-018, TEST-040). `/kaftest login <suite>` writes `RunOnLogin` without a debug-mode check (`Tests/Tests.lua:577-586`), and `/kaftest login off`, `/kaftest matrix` and `/kaftest matrix stop` create `KrowiAF_DebugTable.Tests` before any check (`Tests/Tests.lua:459`, `Tests/Tests.lua:502`, `Tests/Tests.lua:579`); a player without debug mode then gets "enable debug mode first" in chat on every login until `/kaftest login off` (TEST-016).
- **Proposed behaviour:** for the rebuild, ship the in-game test routines as a separate dev-only addon or module that players never load, or at least gate every sub-command, `login` included, behind debug mode.
- **Why more intuitive for the player:** players never see or trip over a developer command, and never get a repeating chat line they cannot explain.
- **Impact on existing saved data:** `KrowiAF_DebugTable.Tests`, `.Pictures` and `.PicturesRestore*` could be dropped once; a pending `PicturesRestore` should be applied first so a player's colour and size settings are not lost.
- **Risk:** none for players; Krowi's own tooling (Run-GameTests.ps1, the release gate) needs the dev module loaded.

### TEST-C02 A debug-data cleanup
- **Current behaviour:** test records accumulate in `KrowiAF_DebugTable` with no shipped way to clear them: `Runs` one per suite forever (TEST-007), `History` 10+, `Pictures` 5, `Matrix.Last`, `RequestSummary` (never read, TEST-011).
- **Proposed behaviour:** a "Clear debug data" action next to the debug options, or automatic expiry by age.
- **Why more intuitive for the player:** a player who once turned on debug mode for a bug report can get their saved-variables file back to normal size.
- **Impact on existing saved data:** none needed; the action deletes.
- **Risk:** removes runs the release gate reads; only on Krowi's machine would that matter.

### TEST-C03 Undo journal for every in-game test that changes the player's state
- **Current behaviour:** Pictures journals its setting changes in the saved variables (TEST-039). Options (window saved state, TEST-042), Timeline (six settings and event toggles, TEST-034), Tracking (game tracked achievements, TEST-033) and the matrix's DebugSwitched aside, keep their undo only in memory, so a `/reload`, crash or disconnect mid-run leaves the player's settings, tracker or options-window state as the test left it.
- **Proposed behaviour:** any routine that changes player state writes its undo before the first change and applies it at the next login, as Pictures does.
- **Why more intuitive for the player:** the player's settings are never changed by a test they did not finish.
- **Impact on existing saved data:** none.
- **Risk:** an old journal applied on a later login could overwrite a change the player made in between, unless it is tied to the session or a time window.

## Files read
- `Tests/Tests.lua` full
- `Tests/Files.xml` full
- `Tests/DataManager.lua` full
- `Tests/EventSources.lua` full
- `Tests/Scheduler.lua` full
- `Tests/Pictures.lua` skimmed: read 1-60, 155-194, 340-380, 830-1315 (the runner, persistence and restore in full); the step definitions 400-830 only through greps for settings writes, saved variables, globals, frames and events
- `Tests/Options.lua` skimmed: read 36-75, 180-340, 670-800, 1290-1584 (the live-step runner and restore in full); scenario bodies and the Settings steps 800-1290 through greps
- `Tests/Timeline.lua` skimmed: read 1-214, 380-410, 530-570, 915-1130, 1200-1489 (models, snapshot/restore and runner); scenario bodies through greps
- `Tests/Tracking.lua` skimmed: read 150-570 (the whole runner); scenarios before line 150 through greps
- `Tests/PopUps.lua` skimmed: read 20-180, 255-1016 (everything but lines 180-255, the side-button helpers, grepped)
- `Tests/Events.lua` skimmed: read 340-364, 395-424, 480-610, 670-827; scenario tables and the other stories through greps
- `Tests/Escape.lua` skimmed: read 240-538; the headless-shared model (1-240) through greps
- `Tests/SpecialCategories.lua` skimmed: read 126-204, 365-775; observation helpers (204-365) through greps
- `Tests/Earned.lua` skimmed: read 95-124, 225-294, 350-364, 475-633; remaining scenario bodies through greps
- `Tests/Navigation.lua` skimmed: read 437, 455-628; scenario model through greps
- `Tests/Filters.lua` skimmed: read 60-104, 160-204, 480-510, 770-828; scenario bodies through greps
- `Tests/Guide.lua` skimmed: read 730-815; scenario bodies through greps
- `Tests/Menu.lua` skimmed: read 291, 320-354, 430-532; scenario bodies through greps
- `Tests/Memory.lua` skimmed: read 1-40, 236-315, 415-495; the rest of the scenario table and helpers through greps
- `Tests/Progress.lua` skimmed: read 120-154; rest through greps
- `Tests/Tooltip.lua` skimmed: read 430-490; rest through greps
- `Tests/Features.lua` skimmed: read 140-234, 340-380; rest through greps
- `Tests/Plugins.lua` skimmed: read 1-60, 190-392; scenario runner (60-190) through greps
- `Tests/Schedules.lua` skimmed: read 590-693; scenario bodies through greps
- `Tests/WorldMap.lua` skimmed: read 185-264; scenario model through greps
- `Tests/Help.lua` skimmed: read 1-30, 255-273; it reads only `addon.Options.Window.Help` (greps found no writes)
- `Tests/Obtainable.lua` skimmed: greps only (no saved variable, global, settings write, frame, event, timer or slash command found)
- `Tests/SavedWrites.lua` full (new at 19ea0037)
- Update to 19ea0037: `git diff 71729da4 19ea0037` read for every changed file of the slice (`Tests/DataManager.lua`, `EventSources.lua`, `Events.lua`, `Files.xml`, `Options.lua`, `Pictures.lua`, `SpecialCategories.lua`, `Tests.lua`, `Timeline.lua`); then `Tests/Tests.lua` and `Tests/DataManager.lua` read in full again, and the changed regions of the others (`Tests/Pictures.lua` 352-385, 834-892; `Tests/Events.lua` 515-560; `Tests/SpecialCategories.lua` 126-205, 488-512, 530-590; `Tests/Timeline.lua` 895-912, 1225-1255; `Tests/Options.lua` 774-786, 1290-1310). Owner code read for the writers and readers: `SavedVariables/Owner.lua` full, `SavedVariables/DebugTable.lua` full, parts of `SavedVariables/SavedData.lua`, `SavedVariables/Achievements.lua`, `SavedVariables/MapVerifier.lua`, `SavedVariables/Legacy.lua`
- Update to cab85000 (#522): `git diff 19ea0037 cab85000 -- Tests/Events.lua` read; the login stories are TEST-050; citations into unchanged lines moved by script
- Every file in the list was grepped again at 19ea0037 for direct `KrowiAF_*` saved-variable names (only `Tests/SavedWrites.lua:17` and comments remain) and for `addon.SavedVariables.` uses
- Every file in the list was grepped for `KrowiAF_*`, `SLASH_`/`SlashCmdList`, `hooksecurefunc`/`HookScript`, `RegisterEvent`, `CreateFrame`, `C_Timer`, `KrowiGameInput`, `SetCVar`/`C_CVar`, `_G[`, settings writes (`[Ss]ettings.(Set|SetEntry|Reset|SetProfile|DeleteProfile)`, `.set(`, `SetOption`, `GetObject`), function swaps (`x.Y = function`, `*ForTest`), and top-level global assignments (none: every `steps`, `RunStep`, `SetBanner` is forward-declared local). Reason for skimming: the prompt allows skimming scenario bodies; the state the shipped test code holds is in the runner files and helpers read above.

## Notes
- The whole `Tests/` folder ships to players: `Krowi_AchievementFilter.toc:69` loads `Tests\Files.xml` on every client and there is no `.pkgmeta` ignore list in the tree.
- `KrowiAF_DebugTable` now has one owner, `SavedVariables/DebugTable.lua:5-25`, which declares every key with the module that writes it; besides this slice's keys: `.Where` (written by `AddWhere` from `Globals.lua:240`, removed whole by `ClearWhere` for `/kafwhere clear`, `SavedVariables/DebugTable.lua:27-42`) and `.TaintDiagnostics` (`TaintDiagnostics.lua:154-170`, read by `Options/General.lua:209`). `ClearWhere` is the only shipped code that removes part of `KrowiAF_DebugTable`; nothing wipes it whole, and its retired keys are reported, never deleted (`SavedVariables/DebugTable.lua:20-23`, `SavedVariables/Owner.lua:213-226`).
- Test seams defined outside this slice that the suites drive in game: `Timeline.UseSourceForTest/ReadForTest/DropLanesForTest/SetHeightForTest/ApplySettingsForTest/ClearEndedForTest`, `EventSchedules.UseSourceForTest`, `EventScheduler.UseSourceForTest/LoadForTest/HandleEventForTest/Reset`, `EventObserver.UseSourceForTest/GetObservationsForTest`, `TrackingSlots.UseSourceForTest`, `Gui:UseBindingsForTest`, `LoadState.WithSpecialCategoriesNotLoaded`, `Settings.WithDefaults` (called at `Tests/Timeline.lua:186-191`, `Tests/Events.lua:250,429-432`, `Tests/Schedules.lua:209,472,531`, `Tests/Tracking.lua:119-121`, `Tests/Options.lua:52,206`, `Tests/Earned.lua:358`). The workers owning `Features/EventReminders/` and `Gui/` should list these as part of their objects.
- The reminder lists `ActiveEventPopUpsShown`, `ActiveEventChatMessagesShown` and the two upcoming ones are in memory now (`Features/EventReminders/AlertSystem.lua:5-13`, exposed as `alertSystem.Shown` for the Events suite at `Features/EventReminders/AlertSystem.lua:13`), wiped at PLAYER_ENTERING_WORLD (`Features/EventReminders/AlertSystem.lua:762-763`); their old saved keys are retired in `KrowiAF_SavedData` and deleted by migration 4 (`SavedVariables/SavedData.lua:39-47`). The Events suite writes into them (TEST-036).
- `Tests/EventSources.lua:113-140` reads `KrowiAF_SavedData.EventObservations` through the owner's `Get` (written by the observer through its cached `Table`, `Features/EventReminders/Data/EventObserver.lua:35-40`) and only reads.
- `Tests/SpecialCategories.lua:566-567` and `Tests/DataManager.lua:123-125` replace saved tables (`KrowiAF_Achievements.Watched`, `KrowiAF_SavedData.ExcludedAchievements`, single `Completed`/`NotCompleted` entries) with copies, now through the test-only owner writes `RestoreWatched`, `RestoreExcluded`, `RestoreRecord` and `RestoreCharacter` (`SavedVariables/Achievements.lua:334-345`, `SavedVariables/SavedData.lua:234-247`); any module that cached a reference to the old table keeps the old one. The worker owning `SavedVariables/` should list these four as test seams.
- The test write log is a seam in `SavedVariables/Owner.lua:232-284,295-329`: while a suite runs, every owner's write functions, `Table` and `Set` are wrapped (TEST-048); a module that captured one of them in a local before the suite bypasses the log. The worker owning `SavedVariables/` should list it.
- `Tests/` still ships and loads for every player (`Krowi_AchievementFilter.toc:69`); `Tests/SavedWrites.lua` adds `addon.SavedWrites` at load for everyone, but does nothing until a `/kaftest` suite runs (`Tests/SavedWrites.lua:11-23`).
- The Krowi_Options library's own test addon writes the same `RequestSummary` shape into its own saved variable (`Libs/Krowi_Options/Tests/Krowi_OptionsTests/Tests/Runner.lua:188`); it is not loaded by this addon's `.toc`.