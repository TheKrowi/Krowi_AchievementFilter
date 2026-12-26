# Plan: The lists on the change signal
Brief: [brief.md](brief.md). Status: accepted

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

**In the game.** To be filled in.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| A window opened during the load on a Blizzard tab kept partial points in its header | `HookSetPointsText` sets them once the cache is built | none: the start over belonged to the addon's own tabs |
| Include all while the cache is built stopped at an achievement without an object | It asks for the built cache; `before-cache-include-all` | `Tests/SpecialCategories.lua`: the time between the special categories and the cache has its own scenarios |
| A watch or an exclusion in that time was listed twice (older) | Saved for the end of the load; `before-cache-watch`, `before-cache-exclude` | `Tests/SpecialCategories.lua`: as above |
| A watched achievement in no category stopped the load, and watching from a chat link before the window was opened gave an error (older) | docs/work/2026-12-26-login-lists-stop | `docs/work/2026-12-26-login-lists-stop/plan.md` |
| The star stayed after Character Specific (older) | The load of the list clears it; `character-specific` | none: one place sets and clears it now |
| The achievement list stayed old after the merge threshold changed (older) | Step 5 | none: that option is not on the signal before it |