# Plan: The lists on the change signal
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/SpecialCategoryAchievements.lua`, `Data/SpecialCategories.lua`, `Data/Data.lua`, `Data/AchievementCache.lua` (`addon.MarkAchievementChanged`).
- `Options/Layout.lua`: the layout options of the special categories.
- `Gui/Gui.lua` and the three frame mixins.
- `Tests/Window.lua`, `Tests/SpecialCategories.lua`, `.claude/tools/headless/run-tests.lua`.

## Order of work
1. The scenarios, recorded on the build of step 3.
2. The lists and the load on the signal; results file.
3. The layout options, a fix of its own; results file.
4. Fewer counts per watch and exclusion; results file, and a fault planted for each mark.
5. Documents, reviews, the game.

## Risks
- **A list whose counts nobody marks shows an old number.** The results file has a "stale" section per sequence, which compares every kept count with a full one.

## Proof
**Outside the game (2026-12-26).** Results file: step 3 against the signal, 225 of 226 sections equal, the other named in the brief; the later two commits equal to it. `window` 54, `special` 48 on each client, no open target. The four new `special` lines and `load-excluded-hidden` fail on the build before. Left out on purpose: the achievement's own mark (6 `window` and 4 `earned` lines fail), the lists that do not link back (`exclude-zone`, `earn-zone` fail; the other suites did not see it, so both were added).

decided: none beyond what `Get-AffectedSuites.ps1` prints, because the top level of the three frame mixins only names the kinds, which the `window` and `earned` suites run through.

**In the game (26 and 27 December 2026, Retail 12.1.7 and Mists 5.5.4, commit `3e7258ac`).** `special` 27, `window` 41, `earned` 17, `options` 46, `progress` 6, `popups` 14, `filters` 16, `merged` 39, `navigation` 17 and 18 passed, none failed, no Lua error.

Its own check, a throwaway build on top (two logins a game), for what those suites cannot do there. On both games every list, number and star was right, and none of the kept counts (1298 on Retail, 584 on Mists, more after a search) differed from a full one:
- an achievement watched and another excluded in the seconds between the special categories and the cache: each listed once, and again after the next login;
- Show Sub Categories of both lists before the window was ever opened, then the first open; the window opened during the login load;
- a typed search with its full results, an exclusion and inclusion there, another tab, the window closed and opened again;
- Character Specific on and off (the star goes and comes back), another settings profile and back, then both undone.

Not seen in the game, held by the headless `special` scenarios only: that Show Sub Categories changes the tree of a window never opened, and the header points of a window opened during the load.

An earn, the filters, the filter profile and the exclusions with the window open, closed, on another tab and on the Summary are the `window` and `earned` suites'.

Times against main `32d5b707`, eight rounds on Retail and four on Mists: excluding 72.5 to 21.3 ms on Retail and 20.55 to 7.3 on Mists, watching 73.25 to 7.6 and 20.1 to 5.9. Opening with nothing changed 32.35 against 32.6 and 17.75 against 17.5; the brief's "each of two runs" is not met word for word there, since single Retail runs reach 34.3 where main's slowest is 33.8, so the medians of all runs decide. Folding a category open on Retail 2.7 against 2.6, one step of the clock, gone in step 5. All numbers: [the plan of the whole](../2026-12-25-facts-progress-results/plan.md), *Steps 1 to 5: the times before and after*.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| A window opened during the load on a Blizzard tab kept partial points in its header | `HookSetPointsText` sets them once the cache is built | none: the start over belonged to the addon's own tabs |
| Include all while the cache is built stopped at an achievement without an object | It asks for the built cache; `before-cache-include-all` | `Tests/SpecialCategories.lua` (the time between the special categories and the cache has its own scenarios) |
| A watch or an exclusion in that time was listed twice (older) | Saved for the end of the load; `before-cache-watch`, `before-cache-exclude` | `Tests/SpecialCategories.lua` (as above) |
| A watched achievement in no category stopped the load, and watching from a chat link before the window was opened gave an error (older) | docs/work/2026-12-26-login-lists-stop | `docs/work/2026-12-26-login-lists-stop/plan.md` |
| The star stayed after Character Specific (older) | The load of the list clears it; `character-specific` | none: one place sets and clears it now |
| The achievement list stayed old after the merge threshold changed (older) | Step 5 | none: that option is not on the signal before it |