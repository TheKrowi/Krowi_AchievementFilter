# Plan: an owner for KrowiAF_SavedData
Brief: [brief.md](brief.md), signed by Krowi, 2026-12-07. Status: accepted

Built in the kit worktree `feature-2026-12-07-saveddata-owner`.

## Files that change

- `Settings/SavedData.lua` (new), `Settings/Files.xml`: the owner.
- `Krowi_AchievementFilter.lua`: its load after the migrations. `Diagnostics.lua`: its debug lines.
- One `DeclareKey` line per key in `Data/SavedData/CharacterData.lua`, `Data/SpecialCategories.lua`, `Api/TabDataApi.lua`, `Gui/Gui.lua`, `Options/Window/Window.lua`, `Features/EventReminders/AlertSystem.lua`, `Features/EventReminders/Data/EventObserver.lua`, `Features/PopOut/AchievementPopout.lua`.
- `.claude/tools/Check-Repo.ps1`, `.claude/tools/Check-Repo.ignore`, `.claude/tools/README.md`: the `saved-data` rule.
- `.claude/tools/headless/run-tests.lua`, `.claude/tools/headless/options-env.lua`: the scenarios and the boot step.
- `CLAUDE.md`, `docs/architecture.md`, `Tests/README.md`, `docs/codebase-analysis.md` (row 62), `docs/backlog.md`.

## Order of work

1. **Scenarios first, on today's code** (`settings` suite in `.claude/tools/headless/run-tests.lua`, whole-addon boots through `options-env.lua`):
   - `saveddata-boot-same`: a census-shaped `KrowiAF_SavedData` (the 17 keys, `Characters`, one key migration 1 deletes) on a current settings store, booted and logout-saved; the resulting table, compacted. Recorded on today's code, it must not move when the owner lands: the differential proof of Done when 4.
   - `saveddata-declared`: the declared keys with Event reminders and Pop Out switched off (Done when 1). Today: no owner.
   - `saveddata-undeclared`: the debug lines naming undeclared keys, and whether `Characters` is still there after the logout save (Done when 3). Today: no owner, key kept.
   - `saveddata-access`: the owner's accessor on a booted addon: an undeclared key errors, `Get` of an absent key is nil and creates nothing, `Table` creates, `Set(key, nil)` clears.
2. **The owner**, `Settings/SavedData.lua` (in `Settings/Files.xml` after `Store.lua`): `DeclareKey(key, owner)` (not `Declare`, which the `settings-keys` rule reads as a setting), `IsDeclared`, `Declared`, `Get`, `Table`, `Set`, `Load` (creates the table, logs undeclared keys into `savedData.Log`), the runner's and the retired keys. `Krowi_AchievementFilter.lua` calls `Load` right after the migrations; `Diagnostics.Load` prints its log after the migrations' lines; `options-env.lua` gets the same step.
3. **Declarations** by each owner, at file load: `Data/SavedData/CharacterData.lua`, `Data/SpecialCategories.lua`, `Api/TabDataApi.lua`, `Gui/Gui.lua`, `Options/Window/Window.lua`, `Features/EventReminders/AlertSystem.lua`, `Features/EventReminders/Data/EventObserver.lua`, `Features/PopOut/AchievementPopout.lua`.
4. **The `saved-data` rule** in `.claude/tools/Check-Repo.ps1` (header block, rule, `$alwaysOn`), its ignore entries in `Check-Repo.ignore` (per file and key, the bare references their own), its line in `.claude/tools/README.md`.
5. **Docs:** `CLAUDE.md` *Saved variables*; `docs/architecture.md` load order; `Tests/README.md` (the `settings` suite's new scenarios); `docs/codebase-analysis.md` row for the deep dive's finding; `docs/backlog.md` lines for the grandfathered files and `TabKeys`' saved language.
6. **Checks:** `Check-Repo.ps1` whole tree; `settings`, `store`, `features` on Retail and Classic; `/code-review`.
7. **In game**, Retail then Mists, same character: `/reload` on `main`'s build and on the branch's, key census of the saved file after each, `Read-GameErrors.ps1`.

## Where the build differs from the brief's wording

- **16 declared keys, not 17.** Of the 17 keys today's code writes, `BrowsingHistory` is only ever set to nil (`BrowsingHistory.lua:11`), so it is in the owner's retired list, not declared; the brief counted it with the written keys.
- **The lint rule's "every declared key is named"** counts a direct `KrowiAF_SavedData.<key>` too, since no file calls the owner yet. `PopoutLifecycleLog`, written only through the Pop Out's alias, is named nowhere and has its own ignore entry, as Done when 2 allows.
- **The debug report names the retired keys still saved** as well as the undeclared ones, so a file holding `Characters` shows it (Done when 3) though `Characters` is listed as retired.

## Risks

- `Diagnostics.lua` reads the owner's log: if the owner failed to load, `Diagnostics.Load` must not error (guard on the table).
- A feature file that declares at load must not make anything (`.claude/rules/features.md`): a declaration is a table write in the owner, no frame, hook or event.
- The sibling session adding taint lint rules may also change `Check-Repo.ps1`'s `$alwaysOn` list: keep the rule in one block; rebase before the merge.

## Proof

- Done when 1, 3, 4 (headless): `lua.exe .claude\tools\headless\run-tests.lua <checkout> settings`: `saveddata-declared`, `saveddata-undeclared`, `saveddata-access` PASS with their targets met; `saveddata-boot-same` PASS on the Recorded value written on the code before the owner (commit 3d167768), on Retail and Classic.
- Done when 2: `Check-Repo.ps1` 0 errors; with three lines planted in Icon.lua and Filters.lua (a new key in a grandfathered file, a bare reference, an undeclared owner call), three `saved-data` findings (run 2026-12-07, files restored).
- Done when 4 (in game): the census script on the saved file after a `/reload` on `main`'s build and on the branch's, same character, same top-level keys; `Read-GameErrors.ps1` no new row; Retail and Mists. **Retail, 2026-12-07:** the install matched `main` 71729da4 exactly (`Deploy.ps1 -WhatIf` from the main checkout: 0 to copy); Krowi's `/reload` wrote account #1's file at 10:23:40 (16 top-level keys, the 16 declared, nothing else); the branch rebased on that `main` deployed (12 files, none deleted); Krowi's `/reload` wrote it at 10:24:56: the same 16 keys with the same entry counts; BugGrabber written with it, 0 Krowi_AchievementFilter errors. Mists goes to the release gate (Krowi, 2026-12-07: "retail only, mists before release").
- Done when 6: `Check-Repo.ps1` whole tree clean (the changelog warning stays: nothing a player sees changes); `/code-review`.

## Follow-ups

- Check after: 2026-12-08 | Done when 4 | this build on Mists (a `/reload` with the census before and after on the same character, or the release gate's in-game run): the same top-level keys, `Read-GameErrors.ps1` 0 Krowi_AchievementFilter errors; merged with Retail proven only (Krowi, 2026-12-07: "retail only, mists before release") | proven 2026-12-08: Mists 5.5.4, account #1, through the in-game `events, popups` run of docs/work/2026-12-08-event-reminder-lists (`main` 19ea0037 with that fix, which touches no saved key). Before the deploy the file held 15 top-level keys (written by the build before stage 1, 2026-12-06); after the run's `/reload` (13:48) 11. Gone: the four reminder lists and `PopoutHideDebug`, `PopoutLifecycleLog`, which stage 3's migration 4 deletes; added: `Version` and `NextCharacterId` (format 1). The other nine keys kept their entry counts (`CharacterList` 3, `Tabs` 8, `TabKeys` 8, ...). So the same keys as on Retail, less the ones the later stages retire on purpose. `Read-GameErrors.ps1`: no new Krowi_AchievementFilter row (its one match is a timeline test error of 2026-12-07 17:56), and the popups suite's BugGrabber step found none this session