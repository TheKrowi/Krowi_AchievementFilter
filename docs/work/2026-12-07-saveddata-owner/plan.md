# Plan: an owner for KrowiAF_SavedData
Status: accepted

From the signed [brief.md](brief.md) (Krowi, 2026-12-07). Built in the kit worktree `feature-2026-12-07-saveddata-owner`.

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

## Risks

- `Diagnostics.lua` reads the owner's log: if the owner failed to load, `Diagnostics.Load` must not error (guard on the table).
- A feature file that declares at load must not make anything (`.claude/rules/features.md`): a declaration is a table write in the owner, no frame, hook or event.
- The sibling session adding taint lint rules may also change `Check-Repo.ps1`'s `$alwaysOn` list: keep the rule in one block; rebase before the merge.

## Follow-ups

None owed after the merge: no player-facing text, no release gate.