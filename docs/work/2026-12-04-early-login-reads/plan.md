# Plan: One load state for the login load, and no error from watching, excluding, the map button or "show all results" right after a login
Brief: [brief.md](brief.md). Status: done

Built on #337's branch (`fix/337-loader-hardening`, PR #450), not after it: at #337's look gate (2026-12-04) Krowi said "fix it immidiatly, with the load things we discussed, not this temporary fix". #337's own flag (`addon.Data.TasksLoaded`) goes onto the load state, and what the look gate showed is fixed in the same change (Departures).

## Files that change
- `Data/LoadState.lua` (new), first in `Data/Files.xml`: the three moments, each a question, a ContinueOn and a Trigger; the waiting functions run under `xpcall` with `CallErrorHandler`; a test seam that runs a function as in the gap (`WithSpecialCategoriesNotLoaded`); `StillLoading(text, vars)`, the chat line.
- `Data/Data.lua`:
  - the category group ends with `TriggerOnCategoriesLoaded`;
  - the end of the load (`PostLoadOnPlayerLogin`) becomes a last task group, one task per step, so the runner protects each: diagnostics and the summary slider's max, `LoadBlizzardTabAchievements`, `SpecialCategories:Load`, `TriggerOnSpecialCategoriesLoaded`, the cache build (its finish: `SpecialCategories.LoadData`, the recount, the window refresh, `TriggerOnCacheBuilt`, the trace), the guide's NPC names;
  - `TasksLoaded`, `EventsLoaded`, `IsLoaded` removed.
- `Features.lua`: `DataLoaded` runs through `ContinueOnSpecialCategoriesLoaded`, registered once at `StartAll`.
- `Data/SpecialCategories.lua`: `Load` skips a tab without categories (a tab whose tree failed).
- `Data/SpecialCategoryAchievements.lua`: watch, unwatch, exclude, include save, then say the chat line and return while the special categories are not loaded.
- `Gui/WorldMapButton/WorldMapButtonMixin.lua`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua`: the chat line and return, before anything else.
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`: the tab's text (no categories: failed or not loaded yet) shown from `Update` as well as `OnShow`, so a tab switch shows it, and the achievements list cleared then; `AreCategoriesLoaded` for "failed".
- `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua`: a tab without categories clears the list instead of keeping the last tab's.
- The old flags' readers: `Features/EventReminders/Data/EventObserver.lua`, `EventScheduler.lua`, the test runner (`Tests/`), `Options/Layout.lua:60,165`, `Data/SavedData/AchievementData.lua:290`.
- `Localization/*.lua` (11): two texts, "Still loading try again" and "Still loading change shows in {list}".
- Tests: `loader` suite (`load-state`, `special-tree-error-special-categories`), `earned` suite (four actions in the gap, `Tests/Earned.lua` and its headless model), `window-text-after-failure` on the load state.
- Harness: `.claude/tools/headless/client-env.lua` loads `Data/LoadState.lua` (its file list); `options-env.lua` and the `earned` model load and trigger it where they model the end of the load.
- `_Packaging/Changelog.md`: the Fixed line.

## Order of work
1. This plan; #337's plan gets its departure.
2. Test first: the scenarios above with `Recorded` as today (errors, or the file missing), committed.
3. `Data/LoadState.lua`, the harness lines, the end of the load as tasks, the old flags moved.
4. `SpecialCategories:Load`, the window, the four guards, the texts.
5. `Recorded` set to `Target`; every headless suite on both clients; `load-data.lua Both`; snapshots; `Check-Repo.ps1`.
6. Code review and `krowi:taint-reviewer`.
7. Look gate again on Retail with the forced failure (local only): the tab's text, the list cleared, the other tabs' special categories present; then the in-game suites with the release gate.

## Risks
- The end of the load in tasks: the runner may yield between them, so a frame can draw between `SpecialCategories:Load` and the cache build. That gap existed between the data tasks already; the window reads the load state.
- The features' after-load now runs inside `TriggerOnSpecialCategoriesLoaded`; one that errors no longer stops the others (it did before).
- The test runner (`/kaftest`) waits for `IsLoaded`; it now asks `IsCacheBuilt`.
- `coFinished` stays inside the cache: the cache can be rebuilt (a setting), while a moment happens once a session.

## Proof
Done when 1 to 7 of the brief; the look gate's screenshot on the artifact page.

## Departures
- Built on #337's branch at Krowi's word (above).
- The look gate on Retail (2026-12-04, Specials forced to fail inside its parse) showed two more things, both fixed here:
  - `SpecialCategories:Load` raised on the tab without categories (`Data/SpecialCategories.lua:172`, BugGrabber), and since the whole end of the load was one unprotected finish callback, nothing after it ran: no special categories on any tab, no features' after-load, no cache build.
  - The categories list kept the last tab's categories (`CategoriesFrameMixin:Update` returned early), and the tab's text was set only in `OnShow`, so a tab switch while the window was open showed the last tab's text ("This category has no achievements").
- The not-loaded text no longer asks the player to reopen the window (Krowi, 2026-12-04): the end of the load already redraws an open window. An earlier redraw when the categories arrive was built and dropped at Krowi's word (it only saved a few seconds).
- `coFinished` is not replaced: it is the cache's own state per build; `IsCacheBuilt` is the session's first build.

## Results
- Headless: every suite green on Retail and Classic; the scenarios reproduced each gap before the fix (loader, earned) and meet their targets; `load-data.lua Both` 0 problems; snapshots unchanged; `Check-Repo.ps1` 0 errors.
- `krowi:taint-reviewer`: none found (the three removed `LoadAddOn` calls an improvement).
- Look gate on Retail 12.1.7 (2026-12-04): with Specials forced to fail, the other tabs keep their special categories and Specials shows its text on the first click; approved by Krowi.
- In game with the 107.1 release gate: every required suite and the matrix green on Retail and Mists, no addon error. Shipped in 107.1 with #450.

## Follow-ups
Check after: 2026-12-11 | build | PR #450 is merged; `main` merged into this branch; the plan written and the build done from the brief's Rollout 3 | proven 2026-12-04: built on #337's branch at Krowi's word, so it ships with #450