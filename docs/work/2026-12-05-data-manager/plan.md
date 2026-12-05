# Plan: The Data Manager becomes a feature, redesigned, and no box in it deletes data without the player knowing
Brief: [brief.md](brief.md). Status: accepted

The agent's working file. No gate unless a layer adds one.

## Files that change
**Krowi_Options** (`Krowi_Libraries\Krowi_Options`, branch `feature/2026-12-05-table-kind`, its own work folder `docs/work/2026-12-05-table-kind`): the `Table` kind (`Kinds.lua`, `RowFrames.lua`, `RowMixins.lua`), its tests, `CLAUDE.md`, the changelog. KAF points `Libs/Krowi_Options` at that branch to build against it.

**KAF core**
- `Features.lua`: `Register` without `Switch` (no assert, no `Declare`, `IsOn` true, no switch row and no greyed group, `SetSwitch` a no-op, `List` gives `Switch = nil`). `Tests/Tests.lua` (the matrix skips a switchless feature), `Tests/Options.lua` (`FeatureSectionsLine`), `Tests/Features.lua` (`Known` with a switchless row), `run-tests.lua:2879`.
- `Gui/TextFrame/` (new, core): `TextFrame.xml`, `TextFrameMixin.lua` moved from `Gui/DataManager/TextFrame/`, and `addon.Gui.TextFrame` with `Get(...)` and `NewTextBox` moved from `Gui/DataManager/DataManager.lua:10-66`. Callers: `Options/General.lua:104, 177, 210, 218`, `MapVerifierMixin.lua`, `Plugins/ElvUI.lua:509`, `Plugins/EllesmereUI.lua:909`, `Tests/Escape.lua:345`, `Tests/DataManager.lua`.
- `Gui/MapVerifier/` (moved from `Gui/DataManager/MapVerifier/`, still core); `.claude/skills/sync-mapverifier/SKILL.md:9`, `_mapverifier_io.ps1:8`.
- `Options/Window/Source.lua`: a group `Kind = "Elements"` whose `Elements()` returns the window's elements as they are (`AddGroup`, `:494-508`).
- Out: `Gui/Gui.lua:108`, `Gui/MovableFrames.lua:25, 50, 69`, the header's `OnClick` (`AchievementFrameHeader.lua:136-138`), `Options/Layout.lua:320-329, 592-601, 652-668, 1528-1545, 1561, 1575, 1594`, `Options/Window/Map.lua:43, 60-62`, `Settings/Declarations.lua:46, 110` (`Settings/Renames.lua:65, 191` stay: it is generated and frozen, and migration 1 still moves older files' values into the two keys, which migration 2 then drops), `Plugins/ElvUI.lua:454-507` and `:626, 690`, `Plugins/EllesmereUI.lua:674-700` and `:852`, `.luarc.json:122`, `Gui/Files*.xml` (the folder include; the text window and Map Verifier included instead).
- `Settings/Migrations.lua`: the second migration (step 7 below).

**The feature, `Features/DataManager/`**
- `DataManager.lua`: registration (no switch), `Start` (nothing to make; the header click is set in `AfterAchievementUI`), `AfterAchievementUI` (the click on `KrowiAF_AchievementFrameHeaderButton` opens the options window at `datamanager`).
- `Characters.lua`: the non-frame module: the list from `KrowiAF_SavedData.CharacterList`, its sort (a column and a direction, flipped only by a title click), the three tooltip flags, Ignore (2C: `ClearNotCompletedForCharacter` only, points and earned dates kept), Delete (the character and its data; never the logged-in one), and `GatherCharacter`, `EncodeCharacter`, `ImportCharacter` moved from `Gui/DataManager/DataManager.lua:68-197`.
- `Options.lua`: `AddOptions` with `Sections`: the `datamanager` section (NavGroup `window`, Order after Calendar's 120), its groups: the `Table` (an `Elements` group built from `Characters.lua`), Import beside the heading (an execute), and in debug mode on Retail one row per `Slots.DataManagerTabs` entry that opens the text window read-only.
- `Help.lua`: the help page (`AddHelp`, Id `datamanager`), and each column's help text.
- `Files.xml`; `Features/Files.xml` gains it.

**Tests and tooling**
- `Tests/DataManager.lua`: the four scenarios of Done when 1 (headless model in `run-tests.lua`), `export-roundtrip`, `import-roundtrip` and `log-read-only` on the moved module and the core text window.
- `Tests/Escape.lua` (the Data Manager rows go; the text window stays), `Tests/Options.lua` (`position-rows`, fingerprint, `overview-cards`, `feature-sections`, the empty-headings check), `Tests/Help.lua` (`sections` gains `datamanager`), `Tests/Features.lua` (`tab` reads the slot's owner as before), `run-tests.lua` (escape fakes `:438-439`, navigation stub `:725`, the `import` suite's file path `:4149`).
- `.claude/release-gate.ps1:45, 47` (suite file unchanged); `Tests/README.md`.

**Texts and docs**: the locale files (new column help, card, help page; the missing translations of the old strings), `_Packaging/Changelog.md`, `docs/architecture.md:64, 70, 87`, `.claude/rules/features.md:11`, `OPTIONS.md`.

## Order of work
1. **Before-run:** deploy, `Run-GameTests.ps1 datamanager` on Retail (asked of Krowi first). Green before step 5.
2. **Krowi_Options `Table` kind**, on its branch, with its own plan; headless green. `Libs/Krowi_Options` here points at it.
3. **Core, behaviour unchanged** (one commit): switchless registration, the core text window, Map Verifier's folder, the list's logic moved out of the frame mixins into `Gui/DataManager/Characters.lua` (still core, used by today's window). Suites: `features`, `escape`, `options`, `import`, `datamanager` (headless where they run); lint clean.
4. **Test first** (one commit): the four scenarios in `Tests/DataManager.lua` and their headless model, run against step 3's unchanged logic, `Recorded` = today's behaviour, shown open against `Target`.
5. **The feature** (one commit per part): the folder with `Characters.lua` moved into it; the options section with the table and Import; the help page; the header click; the debug log rows; then the old window, its settings rows, skins and includes removed. The fixes: Ignore 2C, no Delete on the logged-in character, the sort kept across refreshes, the list read fresh on every draw. `Recorded` set to `Target`.
6. **Texts** in all 11 languages (`feature-texts`), including the old strings' gaps.
7. **The migration**: the settings runner holds migration 1 only (`Settings/Migrations.lua:199-255`, `Version` 0 or 1). The second migration drops `window.rememberPosition.dataManager` and `dataManager.mouseWheelPanScalar` from every profile and `KrowiAF_SavedData.RememberLastPosition.DataManager`, runs once, and raises `Version` to 2; the `settings` suite gets its scenario.
8. **Look gate:** deploy to Retail, Krowi checks the section in game.
9. Suites the change reaches, `/kaftest matrix` on Retail and Mists, memory after login, `Read-GameErrors.ps1`; `krowi:taint-reviewer` and `/code-review`.
10. Krowi_Options PR merged and 2.2 released (gated); `Libs/Krowi_Options` to the 2.2 tag; changelog; PR here, merged.
11. CurseForge export of the new texts; the retired ones' deletion asked.

## Progress
- 2026-12-05: Krowi_Options `Table` kind committed on `feature/2026-12-05-table-kind` (950ea77), its headless suites green (192 checks, `Table.lua` T1-T10); its in-game step and `/kotest all` wait for the game.
- 2026-12-05: step 3 committed (f628cb9e): switchless registration, the core text window, Map Verifier in `Gui/MapVerifier/`. Step 4 committed (81a3d890): `Gui/DataManager/Characters.lua` holds today's list logic and the headless `characters` suite records it, four scenarios open. Departure from step 3's wording: the old window keeps its own copy of the logic instead of calling the module, since the window goes in step 5; the module copies its code line for line.
- 2026-12-05 11:24: step 1, the before-run, green on Retail on this branch (core changes included): `datamanager` 3 passed, 0 failed (export-roundtrip, import-roundtrip, log-read-only), 0 differences from headless, `Read-GameErrors.ps1` 0 new rows. Run-GameTests closed the client at the end, counting it as kit-started.
- 2026-12-05: Krowi_Options' profiles change merged first (TheKrowi/Krowi_Options#19); the table branch is rebased onto it (be69256), Kinds and RowMixins at its minor 2, RowFrames raised to 2, one undated `## 2.2` entry; the table's button runs through its `RunExecute`.

- 2026-12-05: the section built (bb668174), translated (73016f65). Look gate on Retail, four rounds: cramped beside the help pane → Krowi's wide view in Krowi_Options (1618 px, the talent frame's width); then the lit row and column, a line under the titles, a "you" tag; then the column following the mouse and the titles in the option rows' font. Krowi: "Approved" (2026-12-05). The library's table step passed in game (23 passed); its wide-view step is not run yet.
- 2026-12-05: migration 2 (25dc0c01 the scenario first, ac48f856 the code): `Version` 1 to 2, the two keys out of every options profile and the account values, `RememberLastPosition.DataManager` out of `KrowiAF_SavedData`; a dry run in memory on Krowi's Retail and Classic WoW1 files and an older 2025 file: Version 1 (or none) to 2, one value dropped each. The settings suite's scenarios that read the version follow it.
- 2026-12-05: the old window out (137169e8): `Gui/DataManager/`, its declarations, rows, skins and includes, `KrowiAF_DataManagerFrame`; the transfer functions in `Features/DataManager/Transfer.lua`. Suites: `log-read-only` opens a slot entry in the text window; the escape scenarios that ran over the old window run over the options window (text) and Map Verifier (menu, dropdown, close button); the features suite knows the switchless Data Manager (switch checks behind `When = "Switch"`); the settings suite skips the retired option ids by name. No `Check-Repo.jobs` line: the section registers no event, it reads the list when drawn. Headless green: settings, store, import, escape, navigation, characters, features, options, help, plugins.
- 2026-12-05: departure from the brief (its migration bullet): `Settings/Renames.lua` keeps lines 65 and 191, as the session that started this one decided: the file is generated and frozen, and migration 2 drops what they move in. Reviews: `krowi:taint-reviewer` found nothing (one in-game check: a popup and the text window now share DIALOG strata); `/code-review` (high) four minor findings, listed in the PR. `Libs/Krowi_Options` moved to the library branch's c81823f (the wide view by default, Overview's cards five to a row there); `overview-cards` keeps counting three to a row, the game's page, since the library's WideView suite checks the wide view's five.
- 2026-12-05 13:00-13:24: in game, built against Krowi_Options c81823f. Retail 12.1.7: datamanager 3/0, options 38/0, escape 33/0, features 28/0, help 5/0; `/kaftest matrix` complete, 1600 passed, 0 failed. Mists 5.5.4: datamanager 2/0 (log-read-only Retail only), options 38/0, escape 32/0 (calendar-side skipped: no day with achievements this month), features 28/0, help 5/0; matrix complete, 1318 passed, 0 failed. `Read-GameErrors`: 0 rows from the addon on either client. Memory after a full collect: 68294 KB Retail, 17744 KB Mists (no threshold). The taint reviewer's check: on a 3440x1440 screen a notice popup and the raised text window do not overlap. Both clients closed.
- 2026-12-05: PR [#462](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/462) opened; `main` merged in for a `docs/backlog.md` conflict (3a9094aa). Krowi's go for the CurseForge deletion of the retired texts, relayed by the parent session: "Yes, delete both" (`Header tooltip`, and the ElvUI row `ElvUI Skin Data Manager`), and asked whether the row's description goes with its name: "Remove both". So three phrases: `Header tooltip`, `ElvUI Skin Data Manager`, `ElvUI Skin Data Manager Desc`; taken out of every repo locale file on this branch, deleted on CurseForge through `krowi:localization`. After the export of the new texts, once #462 is merged.
- 2026-12-05: `Libs/Krowi_Options` at the 2.2 tag (84e0889, released by the library's session after its two-copy gate on Retail, Mists, Forever, Era and Anniversary). Since c81823f, the build the in-game runs above used, the library changed `RowMixins.lua` (an execute cell without an atlas or icon draws no button; the Overview's cards end a gap before the page's scroll bar), `WindowMixin.lua` and `WindowPage.lua` (the reload bar's text wraps where it does not fit); both of the section's execute cells carry an atlas. Headless again, all green on both clients: characters, import, settings, store, features, options, escape, help, navigation, plugins. `Check-Repo.ps1` (whole tree): 0 errors, 0 warnings. Not run in game with KAF at 2.2: the release gate runs every client before 107.2 ships.
- Left: the merge; then the CurseForge export of the new texts and the deletion of the three phrases above, whose result is a comment on [#462](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/462).
- (superseded) Left: `Libs/Krowi_Options` to the 2.2 tag, the headless suites again, the merge; then the CurseForge export and the deletion above.
- (superseded) Left: the PR (opened, not merged until `Libs/Krowi_Options` is at the 2.2 tag); the CurseForge export after the merge.
- (superseded) Left: changelog and docs (this commit); the whole-tree lint; the reviews; the in-game runs on Retail and Mists; the PR, merged once `Libs/Krowi_Options` is at the 2.2 tag; the CurseForge export.
- (superseded) Left: the old window, its settings rows and skins out; the transfer functions into the feature; the suites (`Tests/DataManager.lua` log-read-only on the text window, `Tests/Escape.lua`, `Tests/Options.lua`, `Tests/Features.lua` with a switchless row, `run-tests.lua`); changelog and docs; headless suites, `/kaftest matrix` and the touched suites on Retail and Mists, `/kotest all` on Retail and Mists; reviews; both PRs; the 2.2 release (gated); the CurseForge exports.

## Risks
- **The registry without a switch** reaches the matrix, the options suite and the features suite: step 3 runs all three before anything else moves.
- **The options window's signature and search** with many character rows: `GetElements` runs on every keystroke of a search, so the table's elements are built from the saved list without API calls.
- **Load order:** the feature's section must exist at `BuildOptions` (`Krowi_AchievementFilter.lua:30`), and the header button exists only after Blizzard's window loads: the click goes in `AfterAchievementUI`.
- **Skins:** ElvUI and EllesmereUI skin the text window by hooking a getter whose name changes; both hooks move in step 3, in the same commit as the getter.
- **Pairing:** KAF's branch builds against an unreleased library; step 10 moves it to the release tag before the merge.
- **The migration runner** is hard-wired to one migration; step 7 changes it with a scenario first.

## Proof
- Done when 1: `lua.exe .claude\tools\headless\run-tests.lua "$PWD" datamanager` shows the four scenarios open after step 4 and met after step 5.
- Done when 2: `Run-GameTests.ps1 datamanager` green before step 5 (step 1).
- Done when 3: `Check-Repo.ps1` (the `feature-boundary` rule), headless `features`.
- Done when 4 to 6: headless `options`, `escape`, `help`, `features`, `datamanager`; in game `Run-GameTests.ps1 datamanager, options, escape, help` on Retail and Mists; Krowi's look (step 8).
- Done when 7: `Check-Repo.ps1` 0 errors.
- Done when 8: `Run-GameTests.ps1 -Matrix` on Retail and Mists, `Read-GameErrors.ps1`, memory after login with the window closed.
- Done when 9: the review outputs, findings fixed or listed in the PR.
- Done when 10: the Krowi_Options release's tag, `git submodule status` here.

## Follow-ups
No dated check. The code review's three minor findings left open are in `docs/backlog.md` (From the Data Manager split).