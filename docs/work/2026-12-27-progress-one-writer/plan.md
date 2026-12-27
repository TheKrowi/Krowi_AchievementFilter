# Plan: Progress has one writer
Brief: [brief.md](brief.md). Status: accepted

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
4. Reviews; the game after 109.1 is decided.

## Risks
- **A tooltip that reads more from the game.** A few reads per tooltip; timed in game.
- **The changelog line** waits in this plan until 109.1 is decided, since main's top entry is 109.1: "The tooltip of an achievement now shows whether it is account-wide and earned, also before it was shown in the list".

## Proof
**Outside the game (2026-12-27).** Before the change `earned-rule-*` passed 12 of 12 and `earned-state-*` failed 14 of 18 on each client: an achievement no row had shown always read "names, most progress, criteria", and after a row had drawn it, its tooltip read the target. `toggle-asks-game-*` failed the two cases where something else changed the tracking. After it all pass, and every other suite on both clients. Results file: 113 of 113 sections equal to main `ffbc9bd9` on each client. `progress-writer` fails on a planted read and write of the fields and on a planted write of `IsWatched` and of `IsExcluded`.

**In the game.** Waits for the decision on 109.1. Suites: earned, tooltip, window, special, tracking on both games, and the matrix steps all-on, all-off and TransmogSets-alone.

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

## Follow-ups
None yet.