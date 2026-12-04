# Brief: One load state for the login load, and no error from watching, excluding, the map button or "show all results" right after a login
Asked by Krowi (maintainer). Source: backlog, scope B of [docs/work/2026-11-13-window-before-data](../2026-11-13-window-before-data/spec.md) (noted by Krowi, 2026-11-13); picked up for 107.2 on 2026-12-04; the load state is Krowi's idea of 2026-12-04.
Status: signed (Krowi, 2026-12-04)

## What you want and why
For about two seconds after every login or `/reload`, the achievement window already shows achievements, but the special categories (Watch List, Excluded, Selected Zone, Search Results, ...) do not exist yet. Four player actions in those seconds raise a Lua error ("attempt to get length of field ... (a nil value)") and stop halfway:
- watch or unwatch an achievement (right-click menu, or its modifier click on the row);
- exclude or include an achievement (the same two ways);
- the world map's achievement button;
- the search box's "show all results".

The 2026-11-13 fix (107.0) covered the same gap for Current Zone, the reported case. These four have never been reported; they are the rest of that gap.

Behind them is a wider weakness: each piece of code that needs some part of the login load checks for it its own way (five flags today, plus "is this list still nil?"), and code that forgets to check errors in the gap. Krowi's idea: one place that knows how far the load is, which the core and the features ask, the way Blizzard's own code asks `IsLoggedIn()` and waits with `EventUtil.ContinueOnPlayerLogin`.

The outcome: no error in the gap, the player's watch or exclude is not lost, and every check of "is the data loaded yet?" goes through one load state.

## Done when
1. **The load state** (`addon.LoadState`, internal) answers and waits for three moments of the login load (Decision 1). Test first, the `loader` suite (`run-tests.lua loader`, headless, Retail and Classic):
   - each question is false before its Trigger and true after;
   - a ContinueOn registered before the Trigger runs once at the Trigger, and one registered after runs at once;
   - a second Trigger does nothing;
   - a waiting function that errors goes to the error handler, and the ones after it still run.
2. **The five checks of today use it**: `addon.Data.TasksLoaded` (#337), `EventsLoaded`, `IsLoaded`, the cache's `coFinished`, and the `addon.SpecialCategories.WatchList == nil` tests in `Options/Layout.lua:60`, `:165` and `Data/SavedData/AchievementData.lua:290`. The feature registry's `AfterDataLoad` runs through `ContinueOnSpecialCategoriesLoaded`. `git grep` finds none of the old flags.
3. **The four actions**, test first: four scenarios in the `earned` suite (`Tests/Earned.lua`), each running one action before `TriggerOnSpecialCategoriesLoaded` as in the gap. `Recorded` is `error` before the fix; `Target` is no error and the action's chat line (decision 3), and `Recorded` equals it after the fix, headless on Retail and Classic.
4. A watch or exclude made in the gap is in the Watch List or Excluded once the load is done (a scenario reads the saved state and the list after the end of the load).
5. After the load, everything works as today: every headless suite green on both clients with its scenarios unchanged (the features suite included); `load-data.lua Both` 0 problems; the snapshots unchanged.
6. In game, Retail and Mists: `/kaftest earned, special, navigation, features` green, `Read-GameErrors.ps1` no new row (with the next release gate if not before; the gap cannot be hit on purpose with the kit's input, as on 2026-11-13).
7. `Check-Repo.ps1 -ChangedOnly` 0 errors; `krowi:taint-reviewer` on the diff finds nothing.

## Root cause
`addon.SpecialCategories:Load()` (`Data/SpecialCategories.lua:190-202`) creates each special category's list, and runs only at the end of the login load (`PostLoadOnPlayerLogin`, `Data/Data.lua`). The tabs' own categories exist earlier, from the category data task, so the window can show achievements in between: the same gap as `docs/work/2026-11-13-window-before-data/spec.md`, Root cause.

Every read below takes the length of a list that is still `nil` in the gap:
- watch: `addon.WatchAchievement`, `Data/SpecialCategoryAchievements.lua:162`; unwatch: `addon.ClearWatchAchievement`, `:152`;
- exclude: `addon.ExcludeAchievement`, `:235`; include: `addon.IncludeAchievement`, `:219`;
- the map button: `KrowiAF_WorldMapButtonMixin:OnClick`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:25`;
- "show all results": `ShowSearchResultsAsCategory`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:6`.

The callers of watch and exclude are the right-click menu (`Features/RightClickMenu/More.lua:17-48`) and the row's modifier clicks (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:133-147`). Watch and exclude save the choice first (`achievement:Watch()`, `:Exclude()`, `Objects/Achievement.lua:140-152`), and the end of the load builds the Watch List and Excluded from what is saved (`LoadWatchedAchievements`, `Data/SavedData/AchievementData.lua:285`; `LoadExcludedAchievements`, `Data/SpecialCategories.lua:25`). So with a guard the choice is kept and shows once the load is done. Tracking is Blizzard's own and not affected.

The checks of the load today, each its own: `addon.Data.EventsLoaded` (`Data/Data.lua:131`, read by `Features/EventReminders/Data/EventObserver.lua:46` and `EventScheduler.lua:59`), `addon.Data.IsLoaded` (`:147`, the test runner), `addon.Data.TasksLoaded` (#337, the window text), `coFinished` (`Data/AchievementCache.lua:100`, local), and "the Watch List or Excluded list is nil" (`Options/Layout.lua:60`, `:165`, `Data/SavedData/AchievementData.lua:290`), which reads as "the window is not loaded yet".

Not reproduced in game: the kit's input reaches the game only after the load (2026-11-13). Headless, the four actions raise the error in the gap.

## Decisions
**1. The load state.** Answered by Krowi, 2026-12-04: internal for now (not on `KrowiAF.*` for other addons until a plugin needs it), in Blizzard's style: "I would go with blizz style", then "Yes" to this shape.
- Blizzard's pattern (`Blizzard_SharedXML/EventUtil.lua`, Retail and Mists): a question per moment (`IsLoggedIn()`, `C_CVar.AreCVarsLoaded()`), a ContinueOn that runs its function at once if the moment has passed and else once when it comes (`EventUtil.ContinueOnPlayerLogin`, `ContinueOnVariablesLoaded`), and a Trigger the owner calls once (`EventUtil.TriggerOnVariablesLoaded`), which runs every waiting function and ignores any later call. The same idea as a browser's `document.readyState` and jQuery's `ready`, which run a late listener at once.
- KAF's version, `Data/LoadState.lua`, three moments of the login load:

  | Question | Wait | Trigger (called once, by `Data/Data.lua`) | True from |
  |---|---|---|---|
  | `AreCategoriesLoaded()` | `ContinueOnCategoriesLoaded(fn)` | `TriggerOnCategoriesLoaded()` | the category build has run (a tree that failed included, #337) |
  | `AreSpecialCategoriesLoaded()` | `ContinueOnSpecialCategoriesLoaded(fn)` | `TriggerOnSpecialCategoriesLoaded()` | the special categories exist and the features' after-load has run |
  | `IsCacheBuilt()` | `ContinueOnCacheBuilt(fn)` | `TriggerOnCacheBuilt()` | everything is counted and filled |

- The waiting functions run each under `xpcall` with `CallErrorHandler`, as Blizzard runs its own through `secureexecuterange` and as #337 runs the load's tasks: one that errors costs only itself. Own code, not Blizzard's `CallbackRegistryMixin`, which does not run a late listener.
- The old checks map onto it: `TasksLoaded` to `AreCategoriesLoaded`, `EventsLoaded` and the nil-list tests to `AreSpecialCategoriesLoaded`, `IsLoaded` and `coFinished` to `IsCacheBuilt`.

**2. What does a player see who does one of the four actions in those two seconds?**
- **A. (Recommended) No error; nothing more.** Watch and exclude are saved and show in the Watch List or Excluded once the load is done, a second or two later. The map button and "show all results" do nothing until then; a second click works. Cost: one line per action, `if not addon.LoadState.AreSpecialCategoriesLoaded() then return end` (watch and exclude return after saving).
- **B. As A, plus a chat line "still loading, try again in a moment"** for the map button and "show all results". The player knows why the click did nothing. Cost: a new text in all 11 languages and its export; a line most players never see.

Without a decision the errors stay possible, as today. Recommendation A: the gap is two seconds that no player has reported, and a click that does nothing once is what the Current Zone key already does since 107.0.

Answered by Krowi, 2026-12-04: **B**, "user should be aware of their actions".

**3. Watch and exclude in the gap** (follows from 2). They save the choice before they read the list, so a "try again" line would invite a second click that undoes the first.
- Refuse all four, one "try again" line (recommended): nothing changes in the gap; one text.
- Save watch and exclude, with a line of their own (chosen): the change is kept and shows in its list once loaded; the map button and "show all results" keep the "try again" line. Two texts; a second click in the gap still undoes the first, and the line says what happened.

Answered by Krowi, 2026-12-04: **save, with their own line**.

The player sees, in the gap, in the chat frame (decided by the session: `addon.Util` print with the addon's name, as the addon's other chat lines; the texts in all 11 languages, exported to CurseForge with Krowi's go):
- the map button, "show all results": "{addonName} is still loading. Try again in a moment.";
- watch, unwatch, exclude, include: "{addonName} is still loading. Your change shows in {list} once it has loaded.", with `{list}` the existing "Watch List" or "Excluded" text.

Decided by the session:
- The guards go inside the four functions, where the lists are read, not at their callers, so the right-click menu, the modifier clicks and any later caller are covered by one guard each.
- `Data/LoadState.lua` loads before `Features.lua` (the registry waits through it); its place in the `.toc` and `Files.xml` and the load order are in the plan.
- The headless pipeline loads `Data/LoadState.lua` too (`.claude/tools/headless/client-env.lua`, its file list), since `Data/Data.lua` calls the Triggers. That is a harness change: its plan is approved before the build (`WowPlaybook.md`), which this signature covers.

## Rollout
1. Branch `fix/2026-12-04-early-login-reads`, this folder, the brief signed.
2. The build starts once #337 (PR #450) is merged, since it replaces #337's `TasksLoaded` and triggers the categories after #337's per-tree tasks: `main` merged into this branch first.
3. Test first (Done when 1 and 3), then the load state, the old checks moved onto it, the four guards, then `Recorded` set to `Target`.
4. Headless suites, lint, taint review, `/code-review`.
5. PR into `main`, merged by the session; a `### Fixed` line under the next version: "Watching or excluding an achievement, the world map button and Show all results no longer give an error right after logging in".
6. In game with the next release gate (gated: the release is Krowi's go).

## Undo
Revert the merge commit; nothing is saved differently, so no migration and nothing to clean up.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none expected; addon code only, no hook, no Blizzard frame or global touched. `CallErrorHandler` only calls the error handler (#337's taint review). The map button's `HideUIPanel(WorldMapFrame)` stays after the guard, so a click in the gap no longer closes the map. The taint reviewer checks the diff.
- Retail, Mists and Forever: the same files on Retail and Mists; the headless scenarios run on both. Forever does not load KAF.
- Plugins and skins on the frames involved: none; the frames are unchanged. The load state is internal; no plugin API changes.
- The features: the registry's after-load moves onto `ContinueOnSpecialCategoriesLoaded`, at the same moment as today; the `features` suite and the matrix check it.
- Saved variables and migrations: none; watch and exclude save as today.
- Every locale: two new texts (decision 3), in all 11 languages in the same change, exported to CurseForge with Krowi's go.
- The data snapshots and the headless pipeline: snapshots unchanged; the pipeline's file list gains `Data/LoadState.lua` (harness, above).
- Background jobs that allocate: none added; a Trigger runs once per session.

### Rules nothing enforces
- The gap cannot be hit in game on purpose, so Done when 3 and 4 rest on the headless scenarios (the 2026-11-13 method).
- New code that needs the login load asks `addon.LoadState`; nothing stops a new flag. A line in `.claude/rules/` (data) says so; a lint rule only if one comes back.

## Needs you
- The signature (decisions 1 to 3 are answered).
- The CurseForge export of the two new texts.
- After that, only the release (107.2 or later), as always.

The signature covers: this branch and worktree, the new `Data/LoadState.lua`, the edits in the files above, `Tests/Earned.lua`, the `loader` suite and the headless pipeline's file list, the plan of that harness change, the headless runs, pushing this branch, the PR and its merge.

## Out of scope
- The load state on `KrowiAF.*` for other addons (later, when a plugin needs it).
- The Data Manager's import guards (their own brief).
- A load that shows the special categories sooner.
- The other backlog items of 2026-11-13.