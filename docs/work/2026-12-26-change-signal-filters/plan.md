# Plan: The filters on the change signal
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Filters.lua`: `Set`; the profile switch fires. `Gui/Gui.lua`: `RefreshFilterProfile` goes.
- `Data/Changes.lua`: a wait per kind, `ChangeKinds` per frame.
- `Gui/WindowFrames/FilterButton/`: the menu calls `Set`.
- `Tests/Filters.lua`, `Tests/Window.lua`, `Tests/Earned.lua`.

## Order of work
1. The kinds and their waits, then the writer, then its callers.
2. Results file against the build of step 2.
3. Documents, lint names, reviews, the game.

## Risks
- **A redraw on its way when a test starts** makes the test wait for it. The window suite puts the player's profile back inside its own waits.

## Proof
**Outside the game (2026-12-26).** Results file, step 2's branch against this one: 226 sections, all equal. `window` 38, `earned` 17: the four `filter-*-closed` lines meet their target. The number of reads is the same in every sequence.

decided: none for the shared load: `Data/Changes.lua` and the top level of `Gui.lua`, `AchievementsFrameMixin.lua` and `CategoriesFrameMixin.lua` run at every login, so in every suite.

**In the game (2026-12-26, Retail 12.1.7 and Mists 5.5.4, commit `f1716bd4`).** Every suite passes on both. Times, the old build and this one in turns, four rounds a game: a filter click 69.4 to 53.3 ms on Retail and 23.5 to 18.6 on Mists. The rest is equal or lower, but for one line where **the rule of the brief was not met**: on Mists a switch to another tab with nothing changed took 19.6 ms against 19.2 (the slowest old run 19.4). Its cause and fix are step 1's finding 8. **Measured again** with that fix, on main `32d5b707` against commit `f69f77b6` (26 and 27 December, eight rounds a game): a filter click 71.15 to 53.8 ms on Retail and 23.0 to 18.7 on Mists. A switch to another tab on Mists 19.7 ms against 19.25, within main's own runs, gone in step 4. Folding a category open on Mists 1.4 against 1.3 and, on Retail, what an earn tells the closed window 0.1 against 0.0: each one step of the clock. All numbers: [the plan of the whole](../2026-12-25-facts-progress-results/plan.md), *Steps 1 to 5: the times before and after*. The suites passed again on both games.
decided: merged with those 0.1 ms, because the five steps ship together.

## Follow-ups
- The search box can show its old results after a filter click (`docs/backlog.md`).

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| An order written above the tabs would mark every count (no caller does) | `Filters.lua` (`Set`) | none: said at the function |
| No scenario mixed two kinds | `earn-then-order` | [Tests/Earned.lua](../../../Tests/Earned.lua): `earn-then-order` |
| The search keeps old results after a filter click; older than this change | [docs/backlog.md](../../backlog.md) | none: one missed call, in the backlog |