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