# Plan: The filters on the change signal
Brief: [brief.md](brief.md). Status: accepted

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

**In the game (2026-12-26, Retail 12.1.7 and Mists 5.5.4, commit `f1716bd4`).** Every suite passes on both. Times, the old build and this one in turns, four rounds a game: a filter click 69.4 to 53.3 ms on Retail and 23.5 to 18.6 on Mists. The rest is equal or lower, but for one line where **the rule of the brief was not met**: on Mists a switch to another tab with nothing changed took 19.6 ms against 19.2 (the slowest old run 19.4). Its cause and fix are step 1's finding 8. **To be measured again with that fix before this merges.**

## Follow-ups
- The search box can show its old results after a filter click (`docs/backlog.md`).

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| An order written above the tabs would mark every count (no caller does) | `Filters.lua` (`Set`) | none: said at the function |
| No scenario mixed two kinds | `earn-then-order` | [Tests/Earned.lua](../../../Tests/Earned.lua): `earn-then-order` |
| The search keeps old results after a filter click; older than this change | [docs/backlog.md](../../backlog.md) | none: one missed call, in the backlog |