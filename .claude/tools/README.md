# Offline tooling

The tooling every Krowi repo shares lives in Krowi_ClaudeKit (`E:\World of Warcraft Addon Development\Krowi_ClaudeKit`, private): the vendored Lua 5.1.5, the guard and post-edit hooks, `Deploy`, `Get-RepoState`, the game readers, the worktree tools, `Update-UiSource`, `Find-Symbol`, `Strip-Semicolons`, `Get-WowBuilds`, the deprecated-API classifier, and the release and work-item skills. Its `README.md` and `WowAddons.md` ("The kit's tools") describe them, and each script documents its parameters in its comment header. This repo enables the kit's `krowi` plugin and keeps here only what is its own, listed below.

Everything runs offline and installs nothing: PowerShell plus the kit's Lua. A new check that only this repo needs goes here and uses that interpreter; anything another repo could use goes into the kit. `.claude/` is excluded from the release zip (any dot-directory is) and from `Deploy.ps1`, so nothing in it reaches players or the game folder.

The everyday commands and the rules these tools enforce are in `CLAUDE.md` (Build and checks) and `.claude/rules/`; this file is the reference behind them. Below, `$kit` stands for `E:\World of Warcraft Addon Development\Krowi_ClaudeKit`; Claude Code's permission rules match the commands only with that path written out.

| Tool | What it does |
|---|---|
| `KitPath.ps1` | finds the kit for the scripts below (next to the main checkout, or `$env:KROWI_CLAUDEKIT` to test a kit worktree) and throws when it is missing |
| `Check-Repo.ps1` | the repo lint; `Check-Repo.globals`, `Check-Repo.jobs`, `Check-Repo.ignore`, `Check-Repo.removed-api` and `Check-Repo.deprecated-api` are its data files; `.claude/blizzard-api.allow` is the Blizzard-API rules' allowlist |
| `WorkItems.ps1`, `Test-WorkItems.ps1` | the `work-items` rule, which `Check-Repo.ps1` dot-sources, and its test: every folder in `fixtures/work-items/pass` gives no finding, every folder in `fixtures/work-items/fail` exactly the findings the test lists (one of each shape) |
| `LocaleComplete.ps1`, `Test-LocaleComplete.ps1`, `Check-Repo.locale-skip` | the `locale-complete` rule, which `Check-Repo.ps1` dot-sources, its test (`fixtures/locale-complete/pass` gives no finding, `fail` exactly the two the test lists) and its skip list (WrathClassic's dungeon names the game gives outside Titan) |
| `LocaleUnused.ps1`, `Test-LocaleUnused.ps1` | the `locale-unused` rule, which `Check-Repo.ps1` dot-sources, with the prefixes the code builds keys from at run time, and its test (`fixtures/locale-unused/pass` gives no finding, `fail` exactly the five the test lists) |
| `LocaleMissing.ps1`, `Test-LocaleMissing.ps1` | the `locale-missing` rule, which `Check-Repo.ps1` dot-sources, and its test (`fixtures/locale-missing/pass` gives no finding, `fail` exactly the three the test lists) |
| `headless/load-data.lua` | the data load for both clients, headless |
| `headless/run-tests.lua` | the scenario suites in `Tests/`, headless |
| `headless/results-file.lua` | the counts, lists, Summary and search hits of the achievement window in a file, to compare an old and a new build (*Comparing two builds*) |
| `headless/window-model.lua` | the achievement window on a whole-addon load, for `results-file.lua` and the `window` suite |
| `headless/selection.lua` | loads the tests' way to what a tab has selected (`Tests/Selection.lua`) into a headless run; it also works on a checkout from before that file, for `results-file.lua` and `bench-playtime.lua` |
| `headless/snapshot-categories.lua` | the category tree baselines in `headless/snapshots/` |
| `headless/snapshot-data.lua` | the achievement, zone and registry baselines in `headless/snapshots/` |
| `headless/data-format.lua` | the per-achievement lines of the data snapshot (ACH, TIP, TRANSMOG, PETBATTLE, GUIDE, EVENT), shared by `snapshot-data.lua` and `show-achievement.lua` |
| `Show-Achievement.ps1` | everything about one or more achievement ids per client, in one call, over `headless/show-achievement.lua`; see One achievement below |
| `headless/client-env.lua` | the sandboxed client environment `load-data.lua`, both snapshots and `show-achievement.lua` share |
| `headless/read-tests.lua`, `headless/read-runs.lua` | read the `/kaftest` results from the saved variables, for `Read-GameTests.ps1` and the release gate; a narrowed matrix run prints as `narrowed\|...`, which the gate never takes for a whole one |
| `Test-Conversion.ps1`, `headless/convert-files.lua` | every KAF saved file on the PC (`H:\World of Warcraft\*\WTF\Account\*`, or `-Files`), copied first, for the saved-data conversion (docs/work/2026-12-07-saved-data-owners, stage 3): the default counts characters, rows, empty slots, orphans and broken entries; `-RoundTrip` runs this checkout's `Settings/Conversion.lua` on each, converts back and compares (0 differences or it fails). Counts only, never a value or a GUID |
| `Compare-SavedSettings.ps1`, `headless/saved-settings.lua` | a player's saved settings of this addon around a change (docs/work/2026-11-25-leave-aceconfig): `-Snapshot <dir>` copies each account's file with a dump of its settings (`KrowiAF_Options`, `KrowiAF_Filters`, `KrowiAF_SearchOptions`, `KrowiAF_SavedData.Tabs`), `-Compare <dir>` says whether the files are still the same, `-Options <dir> -Checkout <path> -Label <name> [-Against <name>]` writes every option's value in every profile as that checkout reads the snapshot, and compares two such reads; snapshots go in the scratchpad |
| `headless/settings-proof.lua` | the saved-settings proof's functions, headless only (the `settings` suite, the fixture writer, `saved-settings.lua`): a sorted dump of a value, the hash, the three databases' defaults, and which saved keys each option writes (`SavedKeys` sets every option, so it never runs in game) |
| `headless/write-settings-fixture.lua` | wrote the settings suite's old file (`headless/fixtures/settings-baseline-<client>.lua` and its `-values.lua`) on the code before the settings store, which it needs (AceDB), so it no longer runs; the files are frozen: every option off its value in two profiles, filters and search options changed, logged out as AceDB does |
| `headless/settings-store.lua` | a real settings store (`Settings/Store.lua`) loaded on its own, with given declarations and saved table, for the `store` suite and the suites that need settings without a whole-addon boot; `Logout()` runs its logout save. `Runner()` loads the migration runner alone (`Settings/Renames.lua`, `Check.lua`, `Migrations.lua`) |
| `headless/settings-dryrun.lua` | migrates a real saved-variables file in memory and runs migration 1's check, writing nothing: the result, the records, the failures, the old values not carried and the time (`lua.exe ... settings-dryrun.lua <repo root> <file> [character]`); never commit a player's file or its output |
| `headless/write-option-paths.lua` | froze which old saved paths each option writes (`headless/fixtures/settings-option-paths-<client>.lua`) and the old defaults (`settings-old-defaults-<client>.lua`) from the code before the settings store, for `renames-cover`, `renames-by-option` and `defaults-unchanged` (docs/work/2026-11-25-settings-store); refuses unless both give the hashes the old code recorded, so it is not run again |
| `headless/generate-renames.lua` | writes `Settings/Renames.lua`, the rename table migration 1 moves the old options with: explicit rows for the paths the frozen fixtures list, plus the map and object specs; refuses on a shared key, a wrong map depth or a row that differs from the work item's `renames.md` |
| `Read-GameTests.ps1` | the last `/kaftest` run from the client's saved variables, against the headless run; game-only steps marked `g` with their screenshot paths, `-Run <n>` for an older kept run |
| `Run-GameTests.ps1` | a whole in-game run with the kit's game-input tools: starts or reloads the client (one at a time), enters the world, types `/kaftest run <entries>`, waits for the marker's "done" while serving the hovers and keys the suites ask for, then closes a client it started with the kit's `-Quit` (its logout writes the saved variables; no `/reload` first) or `/reload`s any other (or with `-KeepOpen`), waits until the game has written the saved variables since (up to 60 s), and prints `Read-GameTests.ps1` per entry and BugGrabber's errors; writes nothing into the game's files and deploys nothing (deploy first); `-Matrix` for the matrix, `-Matrix -Steps ... -Suites ...` for the narrowed one `Get-AffectedSuites.ps1` prints |
| `Get-AffectedSuites.ps1`, `Get-AffectedSuites.reach`, `headless/coverage.lua`, `Test-AffectedSuites.ps1` | which suites a branch's changes reach, in game per client, the matrix steps, and what it leaves to the session; see Which suites a change reaches below |
| `Make-HelpPictures.ps1` | the options window's help pictures from the last `/kaftest pictures` run: cuts each recorded rectangle out of its screenshot (stacking a picture taken in parts), gives a side where the frame ends in the run's black its whole edge (a border or the tabs' art up to 24 px past the cut) and 50 px of black that fades out (`-Margin`), a side that cuts through content a soft edge (`-Fade`), judging each side along the frames' own length (the room a step's `More` adds beside them does not count), as the old tutorial pictures had, scales it to at most 1024 px (sharp in the pane's enlarged view) and writes a power-of-two RLE TGA into `Media/Help/` and the sizes into the generated `Options/Window/Help/Pictures.lua`; `-Preview <dir>` for PNGs to look at (also with `-WhatIf`), `-Verbose` for each side's finding, `-Only`, `-WhatIf` |
| `headless/read-pictures.lua` | reads the pictures runs from the saved variables, for `Make-HelpPictures.ps1`: each shot's cut and, from 2026-10-30, the frames' own rectangle inside it |
| `Update-DeprecatedApi.ps1` | rebuilds `Check-Repo.deprecated-api` from the wow-ui-source clones, for the clients the `.toc` lists |
| `Build-ChangelogLua.ps1` | writes `Options/Window/Changelog.lua`, the options window's Overview copy of the changelog's top entry (English, without dev notes); run at release, `-Check` is the release gate's test that it is current |
| `Check-Anniversary.ps1` | from 1 October to 31 December, whether this year's WoW's Nth Anniversary is in the data (its holiday id in the WoW's Anniversary event row, its achievement, its place in Events > WoW's Anniversary); the release gate fails while it is not; `-Date` judges another day |
| `../release-gate.ps1` | this repo's release check, which the kit's release preflight runs: the options window's changelog, a green in-game run (failed nothing, passed something) of every scenario suite but the probes (`scheduler`, `sources`, `pictures`) on the newest Retail and Mists build since the suite's file last changed, a green full `/kotest` run of Krowi_Options' test addon once per client version, and a green `/kaftest matrix` run since `Features/` last changed (`.claude/rules/release.md`) |

## Lua 5.1.5

The kit carries Lua 5.1.5 (`$kit\tools\lua51\lua.exe`, `luac.exe`), the exact interpreter WoW embeds; its `lua51/README.md` documents the provenance. Prefer it over any Lua on PATH: Lua 5.4 and LuaJIT accept syntax the game rejects. A syntax check of one file, several, or the whole tree (about 0.4 s for 400 files; it strips the UTF-8 BOM first because WoW tolerates one and stock Lua 5.1 does not):

```powershell
& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\check-syntax.lua" "Globals.lua" "Data\Data.lua"
```

## Language server (`.luarc.json`)

`.luarc.json` at the repo root configures the Lua language server for any editor: Lua 5.1, the non-addon folders and `Libs/` ignored, the checks that stay off (`undefined-field` and the type-mismatch family; the code has no type annotations), and `diagnostics.globals`. The WoW API, `C_*` namespaces, widget API and the Blizzard FrameXML frames come from the VS Code extension `ketho.wow-api`, with Numy's FrameXML annotations switched on in `.vscode/settings.json`; the extension writes its library path into the user settings, so nothing machine-specific lives in the repo. That leaves `diagnostics.globals` with only what no annotation covers (what belongs there: `CLAUDE.md`, Build and checks). The `luarc` lint rule keeps that list exact (every entry read by an addon file, none assigned by one, sorted), and the `luals` rule runs the language server tree-wide in a full lint.

## Repo lint (`Check-Repo.ps1`)

```powershell
& ".claude\tools\Check-Repo.ps1"               # whole tree with luals, about 90 s (luals 30 s, unit-tests 10 s, feature-boundary 6 s, zone-decisions 4 s; 2026-11-27); -Verbose prints per-rule timings
& ".claude\tools\Check-Repo.ps1" -ChangedOnly  # only files changed against HEAD, errors instead of warnings, about 22 s; -Luals adds the language-server run; the Stop hook skips it when nothing changed since its last clean run
```

`-ChangedOnly` is what the Claude Code Stop hook runs. Warnings on changed files are promoted to errors, so pre-existing debt does not block work while new debt does. Each finding prints as `<path>:<line>: [<rule>] <severity>: <message>`, and the exit code is 1 when any error was found. Without the kit (a contributor's clone) the rules that need no Lua still run, and the `kit` rule names the ones that did not. The script's comment header gives each rule's severity.

| Rule | What it checks |
|---|---|
| `files-xml` | every `.lua` is registered in the `.toc` or a `Files.xml` chain, and every registered file exists; a file whose registration is commented out in an XML is treated as intentionally disabled |
| `section-order` | a right-click menu sub-section registers with `GetLastSection().Sections`, so in its `Files.xml` it loads directly after its parent section (one with a `Sections` table) or after its sibling sub-sections; anything in between becomes the "last section" and the sub-section fails to load (always on) |
| `dup-id` | an achievement id is registered once per client (Shared counts for both) |
| `client-copy` | no file path under both `DataAddons/Retail/` and `DataAddons/Classic/` (`Files.xml` aside) unless `Check-Repo.clientcopies` lists it with a reason, never a byte-identical pair, and no achievement both clients register from their own files with the same snapshot record: what both share lives in `DataAddons/Shared/` (docs/work/2026-12-06-classic-data-shared) |
| `saved-variables` | every saved variable the code initialises is declared in the `.toc` |
| `lua-syntax` | every `.lua` parses under Lua 5.1 |
| `globals` | no assignment to an undeclared global (from `luac -l`); the deliberate FrameXML overrides and API polyfills are allowlisted per file in `Check-Repo.globals` |
| `removed-api` | no addon file reads a Blizzard global the Retail client no longer has (listed in `Check-Repo.removed-api`); always tree-wide |
| `deprecated-api` | no addon file reads a Blizzard global that a client the `.toc` lists has only as a `Blizzard_Deprecated*` alias, or not at all (generated list `Check-Repo.deprecated-api`); names the replacement; always tree-wide; a name `removed-api` lists is reported there only |
| `set-cvar` | no addon file sets a CVar (`SetCVar`, `SetCVarBitfield`, `C_CVar.Set*`, `C_CVar.Reset*`): every `CVAR_UPDATE` handler then runs under the addon's taint; `Tests/` included, since a test routine runs in the player's game; the existing cases are listed in `.claude/blizzard-api.allow` (below). These four rules are the kit's (`tools/blizzard-api.lua`, `tools/BlizzardApi.ps1`, tested by its `tests/Test-BlizzardApi.ps1`): `Check-Repo.ps1` feeds the tracker the `luac -l` listing of the `globals` rule, and the kit's edit hook runs them on each edited file |
| `c-namespace-write` | no addon file assigns into a `C_*` table; shim a missing API into a file-local function |
| `blizzard-frames` | no addon file writes a field on a Blizzard frame or table, sets a script on one (`SetScript`), hooks one (`HookScript`), or hooks a Blizzard table's method or function with `hooksecurefunc`, unless `.claude/blizzard-api.allow` lists the case with its reason (`<path glob> <kind> <name>  # reason`; `foreign <name>` for another addon's global). Blizzard's is every global that is not `KrowiAF*`, `Krowi*`, `KROWI_*`, `Lib*`, a Lua library, `SlashCmdList`, `StaticPopupDialogs` or `foreign`; a Blizzard function the addon replaces stays Blizzard's. A register tracker over the `luac -l` listing (the kit's `tools/blizzard-api.lua`) sees direct uses and locals set in straight-line code, keeping a value across a branch only where every path agrees; a frame reached through a parameter, an upvalue or a table, or kept across a loop, is not seen. An allowlist line that matches nothing is an error (docs/work/2026-12-07-blizzard-api-lint) |
| `c-api` | no addon file reads a `C_X.Y` the Retail client lacks (no such function or namespace any more), against the kit's list built from the `wow-ui-source` live clone (its API documentation plus what its own code calls outside the deprecation files; rebuilt when `Update-UiSource.ps1` moves the clone); a warning when only a newer PTR clone lacks it; always tree-wide, like `removed-api`. A function the game has but neither documents nor calls itself goes into `.claude/blizzard-api.allow` as `capi` |
| `library-names` | every library name addon code and `Libs/Libs.lua` pass to `LibStub(` or `KROWI_LIBMAN:GetLibrary(` is registered by a `NewLibrary(` call in `Libs/` (a literal, or a local set to one in the same file); a silent lookup (`, true`) and a call in a comment are left alone; always tree-wide, because a library rename breaks call sites nobody touched; a warning and no check when a submodule has no Lua files (a checkout made without them) |
| `options-templates` | nothing in the options window's library, `Libs/Krowi_Options/` (a warning when it is not checked out), inherits Blizzard's Settings templates other than `SettingsFrameTemplate`, a `KeyBindingFrameBinding*` template or `UIPanelButtonTemplate`, mixes in a `Settings*Mixin`, or names `SettingsPanel`, `SettingsTooltip`, `SettingsInbound`, `SettingsCallbackRegistry` or `KeybindListener` (comments left out): one `SettingsCategoryListTemplate` made by addon code makes every category click in Esc > Options run tainted, and the others write Blizzard's settings tooltip, callback registry, key listener or GameTooltip (docs/work/2026-10-30-options-settings-look) |
| `feature-boundary` | the core names nothing a feature defines, and a feature names nothing another feature defines (docs/work/2026-11-08-feature-split-poc). A feature is a folder `Features/<Name>/`; a skin file `Plugins/<Plugin>/<Name>.lua` belongs to feature `<Name>`; every other own Lua and XML file outside `Tests/` is the core. A feature's names are the `addon.*` and `KrowiAF.*` paths it assigns or defines functions on (unless a core file defines the same path), its `KrowiAF_*` globals, the frame names it passes to `CreateFrame` and every `name=` in its XML. A name counts as a whole word or dotted path; comments are not code; a name reached through a local alias of a core table is not caught. Always tree-wide, since a move can break a file nobody touched |
| `feature-texts` | every text a feature shows is in every language (Krowi, 2026-11-11; docs/work/2026-11-11-feature-texts-every-language): each key a feature's files (under `Features/`, its skin files `Plugins/<Plugin>/<Name>.lua`, and the registry `Features.lua`) read as a literal `L["..."]`, or as a quoted enUS key in a file that looks keys up at run time (`L[key]`), has a line in every language: `Localization/<lang>.lua` or one of its namespaces (`<lang>.Plugins.lua`, `<lang>.WrathClassic.lua`), or `Localization/Shared.lua`. `= true` in a translated file counts (an English word on purpose, such as German "Pop Out"); comments, in the locale files too, and keys built from parts are not seen. Each file reports its own uses. Always tree-wide, since a removed locale line breaks a feature nobody touched |
| `locale-complete` | every enUS text has a line in every language (Krowi, 2026-12-06; docs/work/2026-12-06-translation-sweep): each key of `Localization/enUS.lua` has a line in each language's file (one file per language since docs/work/2026-12-09-locale-one-file; a namespace file `<lang>.<Namespace>.lua` is checked the same way), below the `AUTOGENTOKEN` line, except the keys `Check-Repo.locale-skip` lists as `<namespace> <key>`. `= true` counts; keys compare ordinally. Always tree-wide |
| `locale-unused` | every enUS text is read by code (Krowi, 2026-12-09; docs/work/2026-12-09-locale-unused-texts): each key of `Localization/enUS.lua` and its namespaces, below the `AUTOGENTOKEN` line, is quoted (`"..."` or `'...'`) in the addon's own Lua outside comments, `Libs/`, `Tests/` and the language files (`Shared.lua` counts), or starts with a prefix `LocaleUnused.ps1` lists because the code builds those keys at run time (`"EJ_GetInstanceInfo" .. id`, `"ElvUI " .. name`). A text read only by a test or a comment is unread. Remove an unread text from every language; a new run-time prefix gets its line in `LocaleUnused.ps1`. Always tree-wide |
| `locale-missing` | every literal key the code reads has a text (Krowi, 2026-12-09, "with typo check added"; docs/work/2026-12-09-locale-one-file): each `L["..."]` or `addon.L["..."]` (either quote) in the files `locale-unused` reads, comments left out, has a line in `Localization/enUS.lua` or an `L["..."] =` in `Localization/Shared.lua`; otherwise players see the key itself, in every language. A key read through a variable or built from parts is not seen. The message names the key, so `Check-Repo.ignore` excepts one key in one file (a file whose `L` is `addon.Util.L`). Always on |
| `dropped-layers` | no name listed in `Check-Repo.dropped-layers` in addon code or tests, comments left out: layers removed because they only renamed or reshaped the game's values (`CLAUDE.md`, Code style, "Call the game directly"; docs/work/2026-12-06-foreground-cost), each listed with what to use instead. It catches only the names listed, not a new reshaping layer; the review and the `CLAUDE.md` bullet carry that |
| `window-refresh` | only the window's own code (`Gui/`, `Api/API.lua`) and `Tests/` call `Update`, `ForceUpdate`, `OnChanged` or `OnShow` on `KrowiAF_CategoriesFrame`, `KrowiAF_AchievementsFrame` or `KrowiAF_SummaryFrame`; everything else fires its kind of change (`Data/Changes.lua`, docs/work/2026-12-26-change-signal-looks); comments left out. A call through an alias, a stored function or `SelectedTab:ShowSubFrames()` is not seen: the review looks for those | error |
| `window-selection` | what a tab has selected (`SelectedCategory`, `SelectedAchievement`, `Extend`) is read from its window's state (`Gui/Windows.lua`: a local `tab` or `state` that a window gave), never from the tab button or `addon.Gui.SelectedTab`; Lua and XML files, tests and headless tools included, `Tests/Selection.lua` not; comments left out (docs/work/2026-12-27-window-same-rules). `NotHidden` and `NotCollapsed` fail everywhere: what is folded open is asked of the state too (`IsExpanded`, `IsShown`). A button in a local named `tab` and an index by string are not seen: the review looks for those | error |
| `window-parts` | in `Gui/` and `Api/API.lua` a part of the achievement window (the category list, achievement list, Summary, objectives, search box with its previews, results and options button, filter button) is not reached by its global name, bare or through `_G`, scripts in XML included: a frame asks its own window (`addon.Windows.Of(frame)`, `Gui/Windows.lua`), and the public functions and Blizzard's hooks ask `addon.Windows.Today`. Naming the frame when it is made is no call; comments, mixins and templates are left out. Skins and features may use the names (docs/work/2026-12-27-window-same-rules) | error |
| `progress-writer` | no code reads or writes `.IsCompleted`, `.IsTracked` or `.IsAccountWide` after any name (a tooltip asks `achievement:GetEarnedState()`, tracking `IsTrackedAchievement`; docs/work/2026-12-27-progress-one-writer), except the `IsAccountWide` of a saved `record` and of a migration's `context` in the four files that have them; `.IsWatched` is written only in `SavedVariables/Achievements.lua` and `.IsExcluded` only in `Objects/Achievement.lua`, tests left out; comments left out. A field reached as `a["IsCompleted"]` or named in a table being made is not seen: the review looks for those | error |
| `collections-journal` | addon code leaves Blizzard's Collections journal to the player: no `WardrobeCollectionFrame:OpenTransmogLink` (called or replaced), `ToggleCollectionsJournal(`, `SetCollectionsJournalShown(`, `CollectionsJournal_SetTab(`, `TransmogUtil.OpenCollection*(` or `LoadAddOn("Blizzard_Collections")` outside `Tests/`. Opening it shows Blizzard's panel and switches its tab, which sets the `petJournalTab` CVar, so every `CVAR_UPDATE` handler runs tainted; a printed `transmogset` link opens it on the player's own click instead (docs/work/2026-12-06-transmog-sets-taint). The one call site behind the player's "Open Collections Journal" setting is in `Check-Repo.ignore` by name; comments are not code |
| `settings-panel-close` | addon code leaves Blizzard's Settings window to the player: no `SettingsPanel:Close(`, `:ExitWithCommit(`, `:ExitWithoutCommit(`, `:Hide(` or `HideUIPanel(SettingsPanel` outside `Tests/`. `Close` and `ExitWithCommit` commit the visit's settings and save the key bindings (`SaveBindings`, which fires `UPDATE_BINDINGS`), and the panel's `OnHide`, which a plain `Hide` runs too, saves again and updates the micro buttons, all under the addon's taint; `Close()` without `true` also goes back to the game menu through `ToggleGameMenu`, whose `SpellStopCasting` is forbidden from addon code (docs/work/2026-11-07-settings-panel-taint, which replaced the old `settings-close` rule that recommended `Close(true)`); comments are not code |
| `event-clock` | the event reminder and obtainability files (`Features/EventReminders/`, `Data/Event*.lua`, `Data/TemporaryObtainable.lua`) never call `time()`: the sources call an event active by the realm's clock, `GetServerTime()`, and a reminder that judged the end by the PC's clock printed "Active events:" with no line under it on every refresh while the two disagreed; the calendar's and obtainability's dates are true UTC seconds through `KrowiAF_GetUtcOffsetSeconds`, which reads the realm's clock too (docs/work/2026-10-28-active-events-chat-repeat); `time{...}`, which converts a date, stays allowed; case-sensitive; line comments are not code |
| `background-jobs` | every job addon code starts that can run with every window closed (an `OnUpdate` script set or hooked in Lua or XML, a `C_Timer.NewTicker`, a `TooltipDataProcessor.AddTooltipPostCall` or `OnTooltipSet*` hook, an event registration; `RegisterEvent:*` when the event is not a literal) is listed in `Check-Repo.jobs` with the `Tests/Memory.lua` scenario that measures what it allocates, or `-` and a comment saying why it does not run on its own (once, rarely, only while shown); the rule also reports a line naming an unknown scenario, a `-` without a reason and a line that matches no job any more; `Tests/` and `Libs/` are left out, comments are not code; always tree-wide. It does not see other `hooksecurefunc`/`HookScript` hooks (`WorldMapFrame`'s `OnMapChanged` runs on every map change) or a `C_Timer.After` callback that schedules itself again: a review checks those (docs/work/2026-10-18-memory-growth) |
| `luarc` | the `.luarc.json` globals list against what the code reads and assigns |
| `util-flags` | every `addon.Util.Is*` flag or check the addon reads is defined in `Libs/Krowi_Util` (`lib.IsX =` or `function lib.IsX(`); a missing one reads as nil and silently takes the other branch; always tree-wide; a warning and no check when the submodule is empty |
| `settings-direct` | only `Settings/` touches the settings' saved variables: no `db.profile` and no `KrowiAF_Settings`, `KrowiAF_Options`, `KrowiAF_Filters` or `KrowiAF_SearchOptions` elsewhere, as whole words (frame names such as `KrowiAF_SearchOptionsMenuButton` contain one); always tree-wide (docs/work/2026-11-25-settings-store) |
| `settings-keys` | every key a call to `addon.Settings` or `KAF_AddDefaultValueText` names literally is declared (`Declare("<key>"`, a feature's `Defaults`, a feature switch), and every declared key is used, literally or through a prefix the rule lists (`$settingsDynamic`: keys code builds, such as the pop-up fields); a typo fails at once, a swapped key does not (the settings suite's `renames-by-option` and `rows-round-trip` catch that); always tree-wide |
| `saved-data` | Each owned saved variable only through its owner (`SavedVariables/`: `KrowiAF_SavedData`, `KrowiAF_Achievements`, `KrowiAF_DebugTable`, `KrowiAF_MapVerifier`; `Settings/Migrations.lua` works on the raw tables): no `KrowiAF_<X>.<key>` and no bare `KrowiAF_<X>` elsewhere, no call to an owner's `Data()` outside `SavedVariables/`, every key a `Get`, `Table` or `Set` call names is declared by that owner (its `Keys` table, or `DeclareKey("<key>", "<module>")` in a feature), every declared key is named in its module; the files that still name a variable directly are in `Check-Repo.ignore` by file and key (bare references by the variable's name) and leave it as their areas move to the owners; a key added through a bare reference is not found, the owner's debug report at load names it; Tests/ and comments left out; always tree-wide (docs/work/2026-12-07-saved-data-owners) |
| `saved-data-writes` | No assignment, `tinsert`, `tremove` or `wipe` into a record an owner handed out, outside the key's module: what `Get("<key>")` returned, what an owner function returned (`Upsert`'s record), and a local taken from either by index or by a `for` loop; local tracking within a file by name, so an alias passed through a function is not seen; `SavedVariables/` and Tests/ left out; always tree-wide (docs/work/2026-12-07-saved-data-owners) |
| `settings-choices` | a dropdown's numbers go by name (`.claude/rules/settings.md`): no `Settings.Get("<key>")` compared with a bare number, and no bare number default in a declaration or a feature's `Defaults` that is no slider's (no `Min`), except the keys `$settingsIndexes` lists (the weekday, the tab indexes, the search previews); always tree-wide |
| `luals` | the Lua language server's own diagnostics tree-wide; only on full runs or with `-Luals`, and only when the VS Code extensions `sumneko.lua` and `ketho.wow-api` are installed; pre-existing findings are warnings, findings in changed files errors |
| `bom`, `line-endings` | no UTF-8 byte order mark, CRLF only (`.editorconfig`); in the addon files and in the `.md` and `.ps1` files outside `Libs/`, listed through git so the worktrees under `.claude/` stay out |
| `semicolon` | no trailing semicolon on an added line (changed files only) |
| `enus-autogen` | no locale string added above the `AUTOGENTOKEN` marker in any locale file |
| `lookup-placeholders` | the `_*.ps1` skill scripts are committed with their placeholders empty (`$Ids`/`$Terms`/`$Names` = `@()`, `$Table`/`$Name` = `""`), `param()` defaults included |
| `pinned-build` | no skill or `raw/` script types a game build; builds come from the kit's `Get-WowBuilds.ps1` |
| `instructions` | `CLAUDE.md` stays within 16 KB and 200 lines, each `.claude/rules/*.md` within 8 KB and opens with `---` frontmatter holding a `paths:` key (without it a rule loads into every call); always on |
| `zone-decisions` | the zone-decisions log `raw/ZoneDataDecisions.md` agrees with the ZoneData files |
| `mapverifier` | the Map Verifier CSV `raw/MapVerifier.csv` is valid and in canonical form |
| `work-items` | the work-item folders under `docs/work/`: folder name, titles, status line, required headings; a `brief.md` and `plan.md` from the global `ai-native-sdlc` skill's `templates/`, or in a folder from before 2026-11-30 its `intent.md`, `spec.md` and `plan.md`; in folders from `$LessonRulesFrom` on, a signed brief's `Brief check:` line under *Decisions* and a done plan's *Review findings* table, each lesson a repo file that exists, `<Repo>: <path>` or `none: <why>` (`WorkItems.ps1`, tested by `Test-WorkItems.ps1`) |
| `category-node-shape` | no V1 category node starts with a boolean (`{ name, true, ... }`, never `{ true, name, ... }`) |
| `category-snapshot` | the category tree each client builds matches the baseline in `headless/snapshots/` |
| `data-snapshot` | the achievements, zone placements and registries each client builds match their baselines in `headless/snapshots/` |
| `data-load` | the headless data pipeline (below), including two checks across the clients: `client-placement` (an achievement both clients register that the addon's tree places on one client and on none of its categories on the other) and `client-own-category` (a client's own category file listing an id that client does not register) |
| `unit-tests` | the headless test suites behave as their scenarios' `Recorded` fields say |
| `changelog` | a reminder when addon code changed without a `_Packaging/Changelog.md` line |
| `kit` | a warning when Krowi_ClaudeKit is missing, naming the rules that need its Lua and did not run |

A deliberate exception goes in `Check-Repo.ignore` (one `<rule or *> <path glob>` per line) with a comment.

## Headless data pipeline (`headless/load-data.lua`)

`load-data.lua` runs the data load for both clients in the kit's Lua with WoW globals stubbed: it loads `Api/`, `Objects/`, `Data/Data.lua` and `DataAddons/` in toc order inside a sandboxed environment per client (built by `client-env.lua`), then drives the real task groups the way `LoadOnPlayerLogin` does. In about 0.5 s it reports, with file and line:

- unknown builder methods, misspelled enum members, non-numeric ids and seasons, malformed or mis-suffixed patch keys;
- duplicate registrations (including AutoFactionSplit mirrors), unregistered build versions, missing injection targets, and a duplicate check that no longer refuses one or builds its message for every achievement (`duplicate-id`);
- every drop the data API reports to `addon.Data.LoadDiagnostics`: references to achievements no data file registers, an event bound to a missing category, a V1 category node no parser branch takes, an `Obtainable()` that matches no form or uses an unknown anchor word.

An id that exists only on the other client and is referenced from a Shared file is skipped by design, as the game does. A metatable proxy on the achievement registry cross-checks the collector: a lookup of an unregistered id that no drop site reported fails as a "silent drop site", so a new skip cannot go quiet.

A `Version` anchor that does not resolve is an error on Retail, the reference timeline, where every patch Retail shipped is registered. On Classic it is content the client has not reached yet: the summary line per client counts those anchors and the achievements they leave obtainable with no end scheduled, and `-v` lists them. Extend the stubs in `runClient` when a new WoW global is used at load time.

```powershell
& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" ".claude\tools\headless\load-data.lua" "$PWD" Both     # what the lint runs; -v lists stubbed globals
# Retail or Classic alone also works, but then every Shared reference to an id that only the other client registers is reported (about 1200 lines on Classic); only Both cross-checks
```

The background of the collector and the anchor timeline is `docs/data-design-review.md` §5.1 and §5.2.

## Category snapshot (`headless/snapshot-categories.lua`)

Writes the category tree each client builds (node paths, sibling order, flags, achievement placement, orphans) to `headless/snapshots/CategoryTree.<client>.txt`. The `category-snapshot` lint rule regenerates it and fails on any difference; an intended change is regenerated with `-write` (the default mode; `-check` and `-stdout` also exist) and committed with the code that caused it, never absorbed silently. Design and history: `docs/how-to/migrate-category-data.md`.

## Data snapshot (`headless/snapshot-data.lua`)

The sibling of the category snapshot, for everything else the pipeline builds, as three files per client under `headless/snapshots/`:

- **`Achievements.<client>.txt`**: one line per achievement with its patch, faction and the other faction's id, reward types, PvP and realm-first flags, its `Obtainable()` records as declared, its reward previews, custom criteria and events. `=>` shows where a Version anchor lands on that client. The achievement's tooltip, transmog set and pet battle link entries follow it.
- **`Zones.<client>.txt`**: one line per zone placement.
- **`Registries.<client>.txt`**: build versions, the content timeline, season anchors and events.

A baseline changes only when the data does. Anchors are never resolved against today's date, and names from `addon.L` are left out. A refactor that builds the same objects, such as moving a block to Shared or rewriting an AutoFactionSplit as two FactionSplits, gives a zero diff.

The `data-snapshot` lint rule runs it with `-check` (about 0.3 s). It reports each difference as `<file>:<line>: achievement 33: faction Alliance -> Horde` or `zone 616: gone 9045`. An intended change is regenerated with `-write` and committed with the data that caused it.

```powershell
& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" ".claude\tools\headless\snapshot-data.lua" "$PWD" Both -check   # -write regenerates, -stdout prints
```

The per-achievement lines come from `headless/data-format.lua`, which `show-achievement.lua` prints too, so the two cannot drift apart.

## One achievement (`Show-Achievement.ps1`)

The first call for any question about one achievement: a wrong obtainable range, a state, which client has it, why it sits where it does. It loads each client headlessly, as the data snapshot does, then `Data/TemporaryObtainable.lua` on top, and prints per id and client, in about a quarter of a second for both clients:

- `source`: the file and line of the `Ach(<id>)` data line, the line and its patch key (an `AutoFactionSplit` mirror points at its partner's line);
- `snapshot`: the line `Achievements.<client>.txt` records, from the same formatter: patch, faction and the other faction's id, reward types, flags, each `Obtainable()` record with where its Version anchors land (`A=>B`), previews, custom criteria, events;
- `state`: what the real `GetObtainableState` returns at `-AsOf` (default now) and `-Build` (default the newest patch the `.toc` declares for the client); and per record (`record n`) the was/is/will be of its tooltip line. Where the game would ask its calendar (an event) or its season API (a season side without an anchor), the line names that event or season instead, since neither is known offline;
- `category`, `zone` (with the name from `raw/MapVerifier.csv`), `event`, `tooltip`, `transmog`, `petbattle`, `guide`: the other places that name the id, in the snapshots' line forms;
- `load`: what the data load reported about the id, such as an `UnscheduledVersion` anchor or an `UnregisteredAchievement` reference.

The clock reads a date as a UTC day and does not snap a season or `Reset` anchor to a region's weekly reset, so a boundary can be hours off a given region's. `-Db` adds the name, the description and the builds the id exists on (wow.tools.local through `.claude\skills\add-zone-data\_lookup_ids.ps1`, starting the server when it is down); `-History` the commits that changed the `Ach(<id>)` line under `DataAddons/` (`git log -G`, which also catches a line changed in place), with the changed lines.

```powershell
& ".claude\tools\Show-Achievement.ps1" 5313                                 # both clients; 5313,8246 for several
& ".claude\tools\Show-Achievement.ps1" 5313 -Client Classic -Build 5.4.8    # the state on another patch (-Build needs -Client)
& ".claude\tools\Show-Achievement.ps1" 40661 -AsOf 2024-12-01               # the state on another day
& ".claude\tools\Show-Achievement.ps1" 5313,8246 -Db -History               # plus the game database and the git history
```

## Comparing two builds (`headless/results-file.lua`)

For a change that should leave every number and list as it was: write a file per checkout with the same copy of the script, then compare them (`$lua`: the kit's `tools\lua51\lua.exe`). Half a minute per file for both clients; the header explains the model and the sections. `-numbers` also prints how often each change read an achievement from the game, which is exact.

```powershell
& $lua ".claude\tools\headless\results-file.lua" <old checkout> -out <old file> -numbers
& $lua ".claude\tools\headless\results-file.lua" "$PWD" -out <new file> -numbers
& $lua ".claude\tools\headless\results-file.lua" -compare <old file> <new file>
```

`drawn` sections are what a player sees; `stale` names what kept an old count after a change; `raw` is a count made with another tab selected. The files are not kept: a data patch changes them.

## Headless test suites (`headless/run-tests.lua`)

Runs the scenario suites from `Tests/` against modelled WoW frames and FrameXML; `-check` is the `unit-tests` lint form. Everything about the suites, the scenarios and the in-game runner is in `Tests/README.md`.

## Which suites a change reaches (`Get-AffectedSuites.ps1`)

Run it when the code is done (docs/work/2026-12-12-affected-suites; its `plan.md` holds the full spec):

```powershell
& ".claude\tools\Get-AffectedSuites.ps1"                 # the diff from the merge base with main to the working tree
& ".claude\tools\Get-AffectedSuites.ps1" -Json           # the same as JSON
& ".claude\tools\Test-AffectedSuites.ps1"                # its tests: one fixture per rule, about a minute
```

- **How it knows:** it runs every suite of `headless/run-tests.lua` on both clients under `headless/coverage.lua`, a wrapper that records which functions of which addon file each suite calls (the runner itself is unchanged, so a past tree can be measured with `-Root`). The measurement takes about half a minute and is kept in `%TEMP%\KrowiAF-coverage\` until any code, test or headless file changes; one with a suite that raised is used once and not kept.
- **What it prints:** the suites to run in game per client, each with its reason, and a `Run-GameTests.ps1` line; the matrix steps (`all-on`, `all-off`, `<Feature>-alone`) and suites, with a `Run-GameTests.ps1 -Matrix -Steps ... -Suites ...` line; the headless suites, as information (the Stop hook runs them all); **For the session to decide**; and what selects nothing.
- **The rules,** first match per changed path: docs, raw, packaging, Markdown, `.claude/` and comment-only edits select nothing; data selects no in-game suite (the snapshots and the pipeline prove it); locales select `help`; the shared load (`Tests/` files that are no suite's own, the `.toc`, a `Files.xml`, `Libs/`, a deleted or renamed Lua file, one that does not compile) goes to the session; a suite's own file selects it; Lua code selects the suites that ran the changed function (a top-level line: the suites that load the file), except code that every suite loading the file also runs, which is the shared load and goes to the session (Krowi, 2026-12-13); XML selects the suites that run Lua beside it; anything else goes to the session.
- **For the session to decide:** the session reads each listed change, picks the suites for it, or none, and records `decided: <suites or none>, because <reason>` in its `plan.md` (Krowi, 2026-12-12: "we should have an agent work on this"). The full set runs before a release anyway.
- **`Get-AffectedSuites.reach`:** what the measurement cannot see, the steps only the game runs: `<suite> <path glob> [Retail|Mists]  # the step`. `Test-AffectedSuites.ps1` fails when a suite whose row in `Tests/README.md` says game only, or has game-only steps, has no line there; a suite whose game-only part is observations gets a `<suite> -` line.

## Deploy and the game loop

The kit's `Deploy.ps1` mirrors the checkout into a client's AddOns folder (`-Client Classic|Ptr|Xptr|...`; Xptr is `_xptr_`, the second test realm) and is the only deploy: the VS Code `fsdeploy` extension was uninstalled on 2026-10-21, and its keys left in `.vscode/settings.json` are dead. Run it with `-WhatIf` before an in-game check, since a reload on a stale install proves nothing.

The kit's `Read-GameErrors.ps1` prints the Lua errors BugGrabber recorded for this addon and this repo's `Read-GameTests.ps1` the last `/kaftest` run, marking every line that differs from the headless run. The game writes saved variables only on `/reload` or logout, so both show when the file was last written. The kit's `Read-GameScreenshot.ps1` lists the newest screenshots to open with the Read tool (`-Count 3 -Minutes 0`) and warns when the client saves tga, which the Read tool cannot display. This repo's commands are in `CLAUDE.md` (Build and checks), the kit's in the workspace `CLAUDE.md` (The kit's tools; `Read-GameErrors.ps1 -Hours 0 -All`).

## Parallel sessions

A parallel session works in its own worktree under `.claude/worktrees/<name>/`, made by the kit's `New-Worktree.ps1` and removed by its `Remove-Worktree.ps1` (the workspace rules in the kit's `WowAddons.md` say why and how). In this repo: each branch is merged through its own PR against `main`; once one is merged, `git pull` in the main checkout, where `main` is checked out, then `git rebase main` in each remaining worktree before its PR. Regenerate a conflicting snapshot with `-write` instead of merging it by hand, and keep both sides of a `Changelog.md` conflict.

## Blizzard UI source and deprecated globals (`Update-DeprecatedApi.ps1`)

The kit's `Update-UiSource.ps1` keeps read-only shallow clones of Gethe/wow-ui-source in `..\wow-ui-source\<branch>` next to the main checkout; the kit's `agents/taint-reviewer.md` describes their layout and the `ketho.wow-api` annotations. In this repo's code: Mists loads the `Cata/` variant of the achievement UI. `.claude/settings.json` grants Claude Code read access to the clones and the kit through `additionalDirectories`.

Blizzard keeps old global names alive as aliases in its `Blizzard_Deprecated*` addons, which load only while the `loadDeprecationFallbacks` CVar is on and which a later patch deletes. The `deprecated-api` rule reports any read of such a name, from the committed list `Check-Repo.deprecated-api`, so it runs offline.
- `Update-DeprecatedApi.ps1` rebuilds the list from the clones of the clients the `.toc`'s Interface line lists (12 `live`, 5 `classic`, 3 `classic_titan`, 2 `classic_anniversary`, 1 `classic_era`).
- The classification is the kit's `tools\DeprecatedApi.ps1`, which the kit's `Find-DeprecatedApi.ps1` uses too: a deprecation file is one under a `Blizzard_Deprecated*` or `Deprecated_*` addon or one whose code checks the CVar, a per-game variant counts only for its own game, and every other file shows what the client has for real. A name is "deprecated" on a client that has it only as an alias, "removed" on a client that has it nowhere, and skipped where it is real.
- A name a deleted file took with it stays listed, as removed, while no listed client has it. Names `Check-Repo.removed-api` lists are left to that rule.
- After `Update-UiSource.ps1 -Branch live, classic, classic_titan` on a patch day, run it and commit the diff. A run on unchanged clones writes the same bytes, and a missing clone stops it with the command to run.
- A deliberate exception goes in `Check-Repo.ignore` with a comment, narrowed to the one global with the optional third field (`deprecated-api <path glob> <name>`), so it does not hide a later read in the same file. Typical cases are a guarded fallback for a client without the new API, or a file only a client that has the name loads.

Known limits:
- The rule does not know which client loads a file, so a Classic-only file reading a name only Retail deprecated is an Error; give it a named ignore entry.
- A clone's `Mainline/` and `Classic/` subfolders are all read as that client's own code.
- A replacement Blizzard wrote as an expression, or only in a comment, shows as `-`.

```powershell
& ".claude\tools\Update-DeprecatedApi.ps1"              # -UiSource <folder> to read clones elsewhere
```

## Data-verification scripts (online)

Not offline tools, but listed here so the instructions can stay short. These PowerShell scripts under `.claude/skills/` and `raw/` query the local game-database server (wow.tools.local at `http://localhost:5000`). Each `SKILL.md` documents the workflow; `.claude/skills/verify-achievement-data/API.md` is the query reference, and the rule for the lookup scripts is in `.claude/rules/data.md` (Lookup scripts).

No script types a build. The kit's `Get-WowBuilds.ps1` picks the newest `wow` and `wow_classic` build from the server's local list, falling back to the remote list, and every lookup script dot-sources it after `.claude\tools\KitPath.ps1`; `-Client Classic` selects the Classic build where a script serves both, and `$env:KAF_RETAIL_PRODUCT = "wowxptr"` (or `"wowt"`) points Retail at a patch still on the PTR. Each lookup script takes its values as parameters (`-Ids`, `-Terms`, `-Names`, `-Table`/`-Name`); the parameter's default in the `param()` block is the placeholder, which can still be edited instead and must be reset afterwards (the `lookup-placeholders` rule).

```powershell
# Start the DB server if it is not running (waits up to 60 s)
& ".claude\skills\add-zone-data\_start_server.ps1"

# The builds every lookup resolves to
& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\Get-WowBuilds.ps1"

# Zone data: every Zone() entry (duplicates, map ids, ids exist on Retail or Classic) and the decisions log
# raw/ZoneDataDecisions.md against the files and the DB. Builds are resolved from the server, never typed.
& "raw\Evaluate-ZoneData.ps1"                                  # -SkipDbCheck for the offline part
& "raw\Evaluate-ZoneDataDecisions.ps1"                         # -SkipDb for the offline part (what Check-Repo runs)

# Verify a data file against the game DB (ids exist, faction splits, title rewards, comments)
& ".claude\skills\verify-achievement-data\Verify-AchievementData.ps1" "DataAddons\Retail\11_TheWarWithin\AchievementData.lua"
& ".claude\skills\verify-achievement-data\Verify-AchievementData.ps1" "<file>" -Checks id-exists,faction,title-reward,description-lang

# Compare every TransmogSetData.lua with the sets the game database counts for each achievement; -Ids lists the sets
& ".claude\skills\verify-achievement-data\Check-TransmogSets.ps1"                                              # -Ids 61843,63472 | -All

# Check every achievement in a patch block is placed in some CategoryData.lua
& ".claude\skills\add-category-data\_evaluate_coverage.ps1" -PatchKey 12_01_00 -AchievementFile "DataAddons\Retail\12_Midnight\AchievementData.lua"

# Batch ID lookup: id|Title|Reward|Faction|RewardItemID on one build, or id|Title|Description|builds= on both
& ".claude\skills\add-achievement-data\_lookup_ids.ps1" -Ids 6,62387                  # -Client Classic
& ".claude\skills\add-zone-data\_lookup_ids.ps1" -Ids 6,62387

# Reward ids for :Mount(), :Pet(), :HousingDecor(); holiday dates for Obtainable() windows; any table by name
& ".claude\skills\add-achievement-data\_lookup_mount_id.ps1" -Names "Kor'kron War Wolf"
& ".claude\skills\add-achievement-data\_lookup_pet_speciesid.ps1" -Names "Zesty"
& ".claude\skills\add-achievement-data\_lookup_housingdecor_id.ps1" -Names "Amani Forge"
& ".claude\skills\add-achievement-data\_lookup_holidays.ps1" -Terms "Brewfest"
& ".claude\skills\add-category-data\_lookup_name.ps1" -Table uimap -Name "Stormwind City"
& ".claude\skills\add-category-data\_lookup_rows.ps1" -Table uimapxmapart -Ids 118 -Column 3   # whole rows by an exact id in one column
```