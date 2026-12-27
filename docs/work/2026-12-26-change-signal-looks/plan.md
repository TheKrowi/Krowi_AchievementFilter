# Plan: The looks on the change signal
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/Changes.lua`: the kinds "Looks" and "Summary".
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`.
- `Options/Layout.lua`, `Features/AchievementGuides/Options.lua`, `Features/RewardPreview/Options.lua`.
- `Tests/Tests.lua` (`SetAtOnce`), `Tests/Window.lua`, `Tests/Merged.lua`, `Tests/Pictures.lua`, `.claude/tools/headless/run-tests.lua`.
- `.claude/tools/Check-Repo.ps1` (`window-refresh`), `Check-Repo.dropped-layers`, `README.md`.

## Order of work
1. The scenarios, recorded on the build of step 4.
2. The looks on the signal; results file.
3. The lint rule, with a planted call.
4. Reviews, the game.

## Risks
- **A look that is not drawn.** The marks were set by name; a kind missing in a frame's `ChangeKinds` would leave it old. Held by the `look-*` and `latest-*` scenarios.

## Proof
**Outside the game (2026-12-26).** Results file: 226 of 226 sections equal to step 4. `window` 65 scenarios on each client; with the width firing nothing, `width-onsummary` fails. `settings` `profile-switch-window` 29 of 29 for switch, copy and reset. A call of `ForceUpdate` planted in `Filters.lua` fails `window-refresh`.

decided: `merged` and `pictures` too, because their steps set a look and then scroll; the rest of what `Get-AffectedSuites.ps1` lists is the shared load.

**In the game (26 and 27 December 2026, Retail 12.1.7 and Mists 5.5.4, commit `7f5272e7`).** Step 4's suites, `window` 52, `features` 78 and 76, `help` 5, `timeline` 34 and 18, `menu` 15 and 11, `tracking` 17 and 16, `worldmap` 1 and 5, `memory` 7 and 5: none failed, no Lua error. Step 4's own check repeated on this build on both games: the same answers, no kept count wrong. With features off (all on, all off, the guides, the reward preview and the map button each alone), twelve suites: 1503 checks on Retail and 1478 on Mists, none failed. `pictures`: Retail 24 of 24; Mists 22 of 23, where `tooltip-earned-by` fails on main `32d5b707` too (backlog).

Times against main `32d5b707`, eight rounds a game: a filter click 71.15 to 53.6 ms on Retail and 23.0 to 18.4 on Mists, excluding 72.5 to 20.8 and 20.55 to 7.15, watching 73.25 to 7.6 and 20.1 to 6.35, opening with everything to count 99.45 to 94.95 and 33.3 to 31.0. One action is measurably slower: what an earn tells the closed window, timed over 9000 calls 0.012 ms on main and 0.024 here on Retail, 0.011 and 0.021 on Mists, once per earned achievement (an upper bound: the achievement was on the Watch List in the run here only). The earn as a whole, with the redraw, takes what it took. All numbers: [the plan of the whole](../2026-12-25-facts-progress-results/plan.md), *Steps 1 to 5: the times before and after*.

## Follow-ups
- The reward icon's two settings on `Settings.OnChange` (brief, Out of scope): with step 8, which touches the settings.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Two settings only the Summary shows redrew the achievement list too, which scrolls it to its top | The kind "Summary"; `latest-shown`, `width-shown` | `Tests/Window.lua` (a scenario says what must not be redrawn as well) |
| Steps of `merged` and `pictures` scrolled before the delayed redraw | `addon.Tests.SetAtOnce` | `Tests/Tests.lua` (the helper says when it is needed) |
| A row of the Summary out of view could keep its old color or star | Every row in view is drawn anew, as before this step | none: found by reading, the headless model draws no rows |
| `window-refresh` misses a call on the Summary's own list, and calls through an alias | The first is matched, the second named in the README | `.claude/tools/README.md` (what the rule does not see) |
| Five sentences of the brief said more than the code does | The brief | none: wording |
| Second review: with Merge Small Categories off, the threshold redrew the list and scrolled it to its top for nothing | `Options/Layout.lua`; `threshold-unmerged-shown`, seen failing first | [Tests/Window.lua](../../../Tests/Window.lua): `threshold-unmerged-shown` |
| Second review: the setup of the `merged` suite set a look without waiting for its redraw | `Tests/Merged.lua` (`SetupWindow`) | none: the helper was there, one use was missed |
| Second review: rows out of use keep an old look in the achievement list and in the calendar's day list; older than this step | [docs/backlog.md](../../backlog.md) | none: found by reading, the headless model draws no rows |