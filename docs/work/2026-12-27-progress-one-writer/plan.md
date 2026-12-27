# Plan: Progress has one writer
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Filters.lua`: the rows' rule, next to `IsEarned`.
- `Objects/Achievement.lua`: `GetEarnedState`; `GetPartOfAChainIDs` goes.
- `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`, `AchievementButtonExtraIconFactory.lua`.
- `Gui/AchievementTooltip/BlizzardDefault.lua`, `MostProgress.lua`, `Objectives.lua`; `Features/TransmogSets/Help.lua`.
- `Data/AchievementCache.lua`, `Data/SpecialCategories.lua`, `SavedVariables/Achievements.lua`.
- `Tests/Tooltip.lua`, `Tests/README.md`, `Tests/Earned.lua`, `Tests/Window.lua`; `.claude/tools/headless/run-tests.lua`, `bench-playtime.lua`.
- `.claude/tools/Check-Repo.ps1` (`progress-writer`), `Check-Repo.dropped-layers`, `README.md`.

## Order of work
1. The scenarios, recorded on today's code: `earned-rule-*` passes, `earned-state-*` and `toggle-asks-game-*` fail.
2. The rule in one place; rows, tooltips and tracking on it.
3. The lint rule, with planted writes.
4. Reviews; the game.

## Risks
- **A tooltip that reads more from the game.** A few reads per tooltip; timed in game.
- **The changelog line** goes under 109.1, which waits for this step.

## Proof
**Outside the game (2026-12-27).** Before the change `earned-rule-*` passed 12 of 12 and `earned-state-*` failed 14 of 18 on each client: an achievement no row had shown always read "names, most progress, criteria", and after a row had drawn it, its tooltip read the target. `toggle-asks-game-*` failed the two cases where something else changed the tracking. After it all pass, and every other suite on both clients. Results file: 113 of 113 sections equal to main `ffbc9bd9` on each client. `progress-writer` fails on a planted read and write of the fields and on a planted write of `IsWatched` and of `IsExcluded`.

**In the game (27 December 2026, Retail 12.1.7 and Mists 5.5.4, commit `489a7dcd`).** `earned` 17 on both games, `tooltip` 36 and 32, `window` 52, `special` 27, `tracking` 17 and 16, `help` 5: none failed, no Lua error. With features off (all on, all off, Transmog Sets alone) `earned`, `features`, `special`, `tooltip`, `tracking` and `window`: none failed on either game. ElvUI, GW2_UI and EllesmereUI on Retail: `window`, `filters`, `earned` and `tooltip` pass, no Lua error, and the pictures of the list look as they should.

**Times,** main `ffbc9bd9` and this step in turns, six rounds on Retail and four on Mists (the PC was needed before the last ones); the middle of the runs, in ms, and main's slowest run in brackets:

| Action | Retail before | after | Mists before | after |
|---|---|---|---|---|
| open the window, everything to count | 95.6 (100.6) | 95.1 | 31.9 (32.2) | 31.95 |
| open the window, nothing changed | 33.1 (34.1) | 32.75 | 18.0 (18.2) | 18.35 |
| switch to another tab, nothing changed | 37.5 (39.0) | 36.9 | 19.9 (20.0) | 19.6 |
| 20 scrolls to a new page | 115.1 (117.6) | 115.4 | 69.95 (70.4) | 70.35 |
| 100 tooltips, earned | 928.7 (944.3) | 903.6 | 920.9 (933.3) | 908.1 |
| 100 tooltips, unearned | 738.1 (752.4) | 738.55 | 739.5 (747.3) | 740.6 |
| 100 tooltips, account-wide | 1313.95 (1331) | 1258.3 | 434.15 (436.9) | 430.25 |

The other actions of step 5's table are at or below main's slowest run too. **On one line the rule of the brief is not met:** opening with nothing changed on Mists, 18.35 ms where main's slowest run is 18.2. Nothing found in this step explains it: outside the game that action runs the same number of instructions in both builds (15,067). Only the rows it draws in the game differ, by at most one small function call more each, and 20 whole pages of new rows moved by 0.4 ms, within main's own runs.
decided: `help` too, because its Show me scene is the only one that picks the example of Transmog Sets.

## Review findings
Code review and `krowi:taint-reviewer`, 2026-12-27: no bug in addon code.

| Finding | Fixed in | Lesson |
|---|---|---|
| The suite's row had no name, so its template would name its parts after `UIParent` | `a46838b8` | none: one place, commented there |
| `progress-writer` took three kinds of reads for writes, saw only the first field of a double write, and let `record.IsAccountWide` through in every file | the commit after it | none: planted lines of each kind now prove the rule |
| The rule's row in the tools README and the suites' lines in the tests README were missing | same | none: named in the plan's list of files, which the review checks |
| The Transmog Sets example can now find none in one more case | brief | none: wanted, now written down |
| "names" in `earned-state-*` meant only "no account-wide line" | same | none: the test now looks for the line itself |

**Looked at once more before the merge:** an id the game does not know comes back from `addon.GetAchievementInfo` as a placeholder with flags 0, so a tooltip reads it as not earned and not account-wide; a reused row sets or clears its `accountWide` on every draw, before the icons.

## Follow-ups
None.