# Plan: Progress has one writer
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Filters.lua`: the rows' rule, next to `IsEarned`.
- `Objects/Achievement.lua`: `GetEarnedState`; `GetPartOfAChainIDs` goes.
- `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`, `AchievementButtonExtraIconFactory.lua`.
- `Gui/AchievementTooltip/BlizzardDefault.lua`, `MostProgress.lua`, `Objectives.lua`; `Features/TransmogSets/Help.lua`.
- `Data/AchievementCache.lua`, `Data/SpecialCategories.lua`, `SavedVariables/Achievements.lua`.
- `Tests/Tooltip.lua`, `Tests/Tracking.lua`, `Tests/Earned.lua`, `Tests/Window.lua`; `.claude/tools/headless/run-tests.lua`, `bench-playtime.lua`.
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

## Follow-ups
None yet.