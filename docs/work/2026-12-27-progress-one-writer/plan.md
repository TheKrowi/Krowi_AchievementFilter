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
Not run yet.

## Follow-ups
None yet.