# Brief: Watching, excluding, the map button and "show all results" right after a login give no error
Asked by Krowi (maintainer). Source: backlog, scope B of [docs/work/2026-11-13-window-before-data](../2026-11-13-window-before-data/spec.md) (noted by Krowi, 2026-11-13); picked up for 107.2 on 2026-12-04.
Status: draft

## What you want and why
For about two seconds after every login or `/reload`, the achievement window already shows achievements, but the special categories (Watch List, Excluded, Selected Zone, Search Results, ...) do not exist yet. Four player actions in those seconds raise a Lua error ("attempt to get length of field ... (a nil value)") and stop halfway:
- watch or unwatch an achievement (right-click menu, or its modifier click on the row);
- exclude or include an achievement (the same two ways);
- the world map's achievement button;
- the search box's "show all results".

The 2026-11-13 fix (107.0) covered the same gap for Current Zone, the reported case. These four have never been reported; they are the rest of that gap. The outcome: no error, and the player's action is not lost.

## Done when
1. Test first: four scenarios in the `earned` suite (`Tests/Earned.lua`), each running one action with its special category list removed for the one call, as in the gap. `Recorded` is `error` before the fix and equals `Target` after it, headless on Retail and Classic (`run-tests.lua earned`).
2. A watch or exclude made in the gap is in the Watch List or Excluded once the load is done; the scenario reads the saved state and the list after the end of the load runs.
3. After the load, all four actions work as today: the `earned`, `special` and `navigation` suites stay green headless on both clients, with their scenarios unchanged.
4. In game, Retail and Mists: `/kaftest earned` green, `Read-GameErrors.ps1` shows no new row. (With the 107.2 release gate if not before; the gap cannot be hit on purpose with the kit's input, as on 2026-11-13.)
5. `Check-Repo.ps1 -ChangedOnly` 0 errors; `krowi:taint-reviewer` on the diff finds nothing.

## Root cause
`addon.SpecialCategories:Load()` (`Data/SpecialCategories.lua:190-202`) creates each special category's list, and runs only at the end of the login load (`PostLoadOnPlayerLogin`, `Data/Data.lua`). The tabs' own categories exist earlier, from the category data task, so the window can show achievements in between: the same gap as `docs/work/2026-11-13-window-before-data/spec.md`, Root cause.

Every read below takes the length of a list that is still `nil` in the gap:
- watch: `addon.WatchAchievement`, `Data/SpecialCategoryAchievements.lua:162`; unwatch: `addon.ClearWatchAchievement`, `:152`;
- exclude: `addon.ExcludeAchievement`, `:235`; include: `addon.IncludeAchievement`, `:219`;
- the map button: `KrowiAF_WorldMapButtonMixin:OnClick`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:25`;
- "show all results": `ShowSearchResultsAsCategory`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:6`.

The callers of watch and exclude are the right-click menu (`Features/RightClickMenu/More.lua:17-48`) and the row's modifier clicks (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:133-147`). Watch and exclude save the choice first (`achievement:Watch()`, `:Exclude()`, `Objects/Achievement.lua:140-152`), and the end of the load builds the Watch List and Excluded from what is saved (`LoadWatchedAchievements`, `Data/SavedData/AchievementData.lua:285`; `LoadExcludedAchievements`, `Data/SpecialCategories.lua:25`). So with a guard the choice is kept and shows once the load is done. Tracking is Blizzard's own and not affected: the Tracking category is built from `addon.TrackingAchievements` at the end of the load.

Not reproduced in game: the kit's input reaches the game only after the load (2026-11-13). Headless, removing a list for one call raises the error as in the gap.

## Decisions
**What does a player see who does one of these in those two seconds?**
- **A. (Recommended) No error; nothing more.** Watch and exclude are saved and show in the Watch List or Excluded once the load is done, a second or two later. The map button and "show all results" do nothing until then; a second click works. Cost: four early returns where the lists are read, the same guard as Current Zone's.
- **B. As A, plus a chat line "still loading, try again in a moment"** for the map button and "show all results". The player knows why the click did nothing. Cost: a new text in all 11 languages and its export; a line most players never see.
- **C. Create every special category's list empty when the file loads.** No guard at the call sites, and any later reader is covered too. But `Options/Layout.lua:60`, `:165` and `Data/SavedData/AchievementData.lua:290` read a missing list as "the window is not loaded yet" and load Blizzard_AchievementUI then; those would need another signal and their own tests. Wider than these four reads.

Without a decision nothing changes: the errors stay possible, as today. Recommendation A: it is the 107.0 Current Zone fix applied to the rest, and the gap is two seconds that no player has reported.

Decided by the session: the guards go where each list is read (inside the four functions), not at their callers, so the right-click menu, the modifier clicks and any later caller are covered by one guard each.

## Rollout
1. Branch `fix/2026-12-04-early-login-reads`, this folder, the brief signed.
2. Test first (Done when 1), then the guards, then `Recorded` set to `Target`.
3. Headless suites, lint, taint review, `/code-review`.
4. PR into `main`, merged by the session; a `### Fixed` line under the next version: "Watching or excluding an achievement, the world map button and Show all results no longer give an error right after logging in".
5. In game with the next release gate (gated: the release is Krowi's go).

## Undo
Revert the merge commit; nothing is saved differently, so no migration and nothing to clean up.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none expected; four early returns in addon code, no hook, no Blizzard frame or global touched. The map button's `HideUIPanel(WorldMapFrame)` stays where it is, after the guard, so a click in the gap no longer closes the map. The taint reviewer checks it.
- Retail, Mists and Forever: the same files on Retail and Mists; the headless scenarios run on both. Forever does not load KAF.
- Plugins and skins on the frames involved: none; the frames are unchanged.
- Saved variables and migrations: none; watch and exclude save as today.
- Every locale: none with A or C; B adds one text in 11 languages.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.

### Rules nothing enforces
- The gap cannot be hit in game on purpose, so Done when 1 and 2 rest on the headless scenarios, which remove a list for one call (the 2026-11-13 method).

## Needs you
- The decision above, then the signature.
- After that, only the release (107.2 or later), as always.

The signature covers: this branch and worktree, the edits in the files above and `Tests/Earned.lua`, the headless runs, pushing this branch, the PR and its merge.

## Out of scope
- The Data Manager's import guards (their own brief).
- A load that shows the special categories sooner.
- The other backlog items of 2026-11-13.