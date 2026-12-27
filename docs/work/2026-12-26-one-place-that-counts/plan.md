# Plan: One place that counts
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/Counts.lua` (new): the counting out of `Objects/Category.lua` and `Globals.lua`, and the revisions. `AllChanged()`, `FiltersChanged(filterTable)`, `CategoryChanged(category)`, `IsCurrent(category)`, `Refresh(category)`.
- `Objects/Category.lua`, `Globals.lua`: without the counting. `category:MarkCountsDirty()` stays and passes the top-level category on.
- `Filters.lua`: `GetFilters` answers from the category's tab; the recount marks go; `RefreshFilters` redraws the open window.
- The places that marked: `Data/AchievementCache.lua`, `Data/Data.lua`, `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Features/WorldMapButton/ButtonMixin.lua`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua`, `Gui/Gui.lua`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua`, `Options/Layout.lua`.
- The places that read them: `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua`, `Api/API.lua`.
- The tab button without `Filters`: its factory, `Gui/Gui.lua`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`.
- Tests: `Tests/Filters.lua`, `Tests/Merged.lua`, `Tests/Window.lua`, `Tests/Earned.lua`, the headless models.

## Order of work
1. The results file and its numbers from the old build (`b3d2d8e2`).
2. The tests' helpers ask for the outcome, not the mark.
3. The counting file and the revisions.
4. The filter profile switch, its own commit.
5. The lint names, the documents.
6. The in-game times of the old build, then the new build: suites and times on Retail and Mists.

## Expected differences
Written before the first run of the new build.
- **raw** (20 sections): all change. With no tab and with another tab selected, a tab's tree is the one its *drawn* section holds.
- **stale:** the eight sections that name old numbers become `none`: `filter-merge`, `filter-current-zone`, `merge-threshold`, and both `profile-switch`, on each client where they are not `none` today (ten sections).
- **drawn, sequences:** `filter-merge`, `filter-current-zone`, `merge-threshold` and both `profile-switch` differ in the lines that held an old number, and only there.
- **everything else** is equal.
- **reads:** `filter-own-tab` less, since the special lists have filters of their own; `filter-other-tab` and `filter-current-zone` far less, since the open tab is not recounted; `profile-switch` from 0 to one tab; the rest not higher.

## Risks
- **A change nobody reports leaves an old number.** Until now `Update(true)` after every filter click hid such a case on the open tab. Each source of change in the plan of the whole has a sequence, and every sequence ends with the comparison against a full recount.
- **A test that counts nothing passes as "not higher".** The suites swap `addon.GetAchievementNumbers` and `category.GetAchievementNumbers`; the count calls both by those names. The numbers must stay of the old size.

## Proof
**Outside the game (2026-12-26).** Results file, `b3d2d8e2` against this branch: 226 sections, 190 equal, 36 differ, only of the kinds *Expected differences* names; every *stale* section is `none`, and in each of the ten *raw* pairs the tree is the same whatever tab is selected, each line of it a line of the *drawn* section (`raw default another selected` was right before). The profile switch also shows the character's own faction now (review finding 1).
- Reads, Retail / Mists: a filter click on the open tab 9796 / 2770 (was 9834 / 2807), on another tab 0 (was 9799 / 2807), on Current Zone 35 / 34 (was 9799 / 2807), a profile switch 8634 / 2582 (was 0, and wrong until a reload), the rest the same, but for one row in two of the Mists earn sequences (the marked achievement is counted too, finding 3).
- `AllChanged()` made to do nothing in a copy: 12 sections differ and `stale` names the old numbers, so the comparison sees a lost report.

decided: `worldmap`, because it is the one suite near the map button, whose `ButtonMixin.lua` no suite runs. None for the shared load, which every suite runs; the paths rule 6 lists (`API.lua` SelectCategory, the right-click menu's categories, the Search preview, the threshold option) are held by `earned`, the results file and `select-unmerged`.

**In the game (2026-12-26, Retail 12.1.7 and Mists 5.5.4, commit `cd9c7f1b`).** Every suite passes, but for Mists `window/filter-zone-closed`, where the game already does what the target asks (nothing counted while closed) and the recorded value is the old one; the third step records it. Times, the old build and this one in turns, four rounds a game: Retail filter click 69.4 to 57.7 ms, the rest equal or lower. Mists filter click 23.5 to 22.4, but **the rule of the brief was not met there**: a switch to another tab with nothing changed took 19.45 ms against 19.2 (the slowest old run 19.4), and opening the window with everything to count 33.45 against 32.8, from two of the four runs. The first is real (finding 8): 7645 VM instructions of the addon against 5470 in the headless window, 6919 after its fix. The second is not explained by the work done: that open runs 5% fewer instructions than before. **Measured again** with the fix, on main `32d5b707` against commit `ae32f557` (26 and 27 December, eight rounds a game): on Mists every line meets the rule of the brief, a switch to another tab 19.55 ms against 19.25 and opening with nothing changed 18.05 against 17.5, both within main's own runs and both gone in step 5. On Retail the one line above main's slowest run is what an earn tells the closed window, 0.0 to 0.1 ms, the smallest step of the clock. All numbers: [the plan of the whole](../2026-12-25-facts-progress-results/plan.md), *Steps 1 to 5: the times before and after*. The suites passed again on both games, but for the same old recorded value on Mists.
decided: merged with those small differences, because the five steps ship together and step 5 is not slower.

## Follow-ups
- Krowi_Util's `DelayFunction` clears its entry before it calls, so an error does not block the next refresh (finding 7): `docs/backlog.md`.
- Include All before the window was ever opened leaves `IsExcluded` on the achievements until a reload (older than this change): `docs/backlog.md`.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| 1. A new or reset filter profile holds the defaults, which show neither faction; followed at once, the open window hid the achievements of both until a reload | `Filters.lua` RefreshFilters resets the faction filters as the window's load does; `filters` `profile-new-faction` | none: a comparison with a full recount under the same filters cannot see wrong filters; the scenario now checks the filters themselves |
| 2. A link to an achievement read the merge before the recount that undid it and opened a category that does not list it | `Api/API.lua` counts first; `earned` `select-unmerged` | none: held by the scenario |
| 3. A count made while a link is followed left out the achievement it marks, and now stayed | `Filters.Validate` and `Data/Counts.lua`: a count does not see the mark; `filters` `counts-always-visible` | none: held by the scenario |
| 4. `sort-pick-keeps-recount` could not fail any more | `Tests/Filters.lua` `sort-pick-recounts-nothing` | none: a test whose mechanism goes is broken once on purpose again, as the playbook has it |
| 5. The summary raised an error on a filter change in the first seconds after login with Auto number of achievements on | `SummaryFrameMixin.lua` | none: an old gap, one guard |
| 6. The placeholders option changed the counts without a redraw (taint review; no taint found) | `Options/Layout.lua` redraws the list | none: one case |
| 7. A redraw that stops on an error in combat would block later filter clicks until a reload, as a filter click's does today (taint review) | not here: Krowi_Util's `DelayFunction` clears its entry only after the call; a follow-up | none: noted under Follow-ups |
| 8. Asking whether a count is still right looked the filter profile up once per category, on every tab switch | `Filters.lua` `GetFilters` reads the profile only for a special list; same answers | none: found by counting VM instructions of one tab switch outside the game, which tells a real 0.1 ms from noise |