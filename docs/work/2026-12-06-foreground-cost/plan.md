# Plan: Fewer layers between KAF and the game

Brief: [brief.md](brief.md), signed by Krowi on 2026-12-06 with the [layers deep dive](https://claude.ai/artifact/PH1yFz95ATDY86TY7nJiYy).

## Order of work
1. Tests first (commit 06e8b113): `filters` count-reads-once, count-garbage, sort-garbage (Recorded today's "no"); the headless `walk` suite: walk-saved-data and earn-saved-data (Recorded = Target = today's output), walk-garbage ("no").
2. A: `Globals.lua` (`addon.GetAchievementInfo` returns the flags number; its commented-out code goes), `Filters.lua` (Validate reads locals and returns the earned state; `AutoValidate` goes; the rules a list of functions), `Globals.lua` `GetAchievementNumbers` (uses Validate's earned state), the row draw (`AchievementButtonMixin.lua`), the list build (`AchievementsFrameMixin.lua`), the filters fake (`Tests/Filters.lua`).
3. B: `Data/AchievementCache.lua` (the walk and an earn read the game into locals), `Data/SavedData/AchievementData.lua` (writers take values), `Features/DataManager/Transfer.lua`, `Options/General.lua`, `Settings/Migrations.lua`, `Gui/AchievementTooltip/DebugInfo.lua`, `/kafait`, the direct `Flags:New` users (`TrackingSlots.lua`, `AchievementsObjectivesMixin.lua`, `ShowMe.lua`, `Tests/Pictures.lua`, `Tests/Tracking.lua`, `Tests/DataManager.lua`), the headless stubs (`isolation`, `loader`, `import`, `tracking`), then `GetAchievementInfoTable` and `Objects/Flags.lua` deleted.
4. C: `addon.GetActiveCovenant`, `Objects/Tab.lua` (`Api/TabDataApi.lua` makes plain tables; headless users).
5. The rule: `CLAUDE.md` Code style bullet; `dropped-layers` lint rule and list file; `.claude/tools/README.md`; `docs/codebase-analysis.md` section 7 and row 55; changelog.
6. Headless: every suite on both clients, compared with the before-run; `Check-Repo.ps1`; `/code-review`; `krowi:taint-reviewer`.
7. In game, when the PC is free: the before-run from a worktree at 06e8b113 (today's code with the new tests), then the after-run from this branch, Retail then Mists, every suite but `scheduler` and `sources`.

## Before-run, headless (2026-12-06, on origin/main 7f27d0d8 plus the brief)
Every suite on Retail and Classic: 0 failed. memory (Retail) has 2 open targets, unchanged since before this work. After the tests commit: filters 16 passed per client (3 open), walk 3 passed per client (1 open: walk-garbage).

## Risks
- The walk's unknown ids: today the placeholder path marks an achievement in the data as `DoesNotExist`; the new walk must do it itself (walk-saved-data covers id 8).
- `Filters.Validate`'s second return value: every caller that takes only the first is unchanged.

## Follow-ups
(none yet)