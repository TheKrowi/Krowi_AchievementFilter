# Plan: The change signal, earning first
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/Changes.lua` (new), `Data/Files.xml`.
- `Data/AchievementCache.lua`: an earn marks the counts and fires. `Gui/Gui.lua`: the profile switch fires.
- The three frames, their mixins and XML: listen in OnLoad, `OnChanged`, no event.
- Tests and harness: `Tests/Earned.lua`, `Tests/Window.lua`, the window model, `run-tests.lua`, `results-file.lua`, `bench-playtime.lua`.

## Order of work
1. The signal and the three frames; the test helpers follow, the scenarios stay.
2. Results file against the build of step 1.
3. The scenario with two windows.
4. Documents, lint names, reviews, the game.

## Risks
- **The order.** The achievement list reads the merges the category list counts. The order of redraw is the order the frames are made in, and the list asks for its category's count itself.
- **A frame that never hears of it.** `HasMissed` at every show catches a change that came while it was hidden.

## Proof
**Outside the game (2026-12-26).** Results file, step 1's branch against this one: 226 sections, all equal; every number of reads the same. `earned` 15, `window` 38, all as recorded on both clients; `unmerge-list` was "old" before the list asked for the count.

decided: none for the shared load: `Data/Files.xml`, `Data/Changes.lua` and the top level of `AchievementsFrameMixin.lua` run at every login, so in every suite.

**In the game (2026-12-26, Retail 12.1.7 and Mists 5.5.4, commit `4a454d03`).** Every suite passes, but for Mists `window/filter-zone-closed`, as in step 1. Times, the old build and this one in turns, four rounds a game: Retail nothing slower, a filter click 69.4 to 57.7 ms. On Mists **the rule of the brief was not met**: a switch to another tab with nothing changed 19.7 ms against 19.2 (the slowest old run 19.4), opening with nothing changed 18.25 against 17.75 (17.9), an earn with the window open 7.15 against 7.05 (7.1), folding a category open 1.4 against 1.3. The switch is real: the Summary asks for each category too, 9964 VM instructions of the addon in the headless window against 5470 before; 8512 with the cheaper lookup of step 1 (its finding 8). The last two are one step of the clock the game times with (0.1 ms). **Measured again** with that lookup, on main `32d5b707` against commit `13528a68` (26 and 27 December, four rounds on Retail, eight on Mists): Retail nothing slower. On Mists a switch to another tab 19.5 ms against 19.25 (within main's own runs), opening with nothing changed 17.75 against 17.5, an earn with the window open 7.2 against 7.1; the one line above main's slowest run is folding a category open, 1.5 against 1.3, to which this step adds one question, whether the category's count is still right; steps 4 and 5 ask it too and do not show it. All numbers: [the plan of the whole](../2026-12-25-facts-progress-results/plan.md), *Steps 1 to 5: the times before and after*. The suites passed again on both games, but for the same old recorded value on Mists.
decided: merged with those 0.2 ms, because the five steps ship together and step 5 is not slower.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| The achievement list reads the merges the category list counts: when that one errored or came later, the list stayed old, and opening again no longer repaired it | `AchievementsFrameMixin.lua` (`Update`) | [Tests/Window.lua](../../../Tests/Window.lua): `unmerge-list` |
| Three timers of the same length have no promised order | `Data/Changes.lua`, one timer | none: said at the code |
| An earn of one scenario left its redraw waiting, which made `window/earn-shown` fail once in the game | `Tests/Earned.lua` (`RunAndEndWaits`) | [Tests/Earned.lua](../../../Tests/Earned.lua): `earn-nothing-waiting` |