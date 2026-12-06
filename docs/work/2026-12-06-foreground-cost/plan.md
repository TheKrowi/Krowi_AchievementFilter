# Plan: Fewer layers between KAF and the game
Brief: [brief.md](brief.md), signed by Krowi on 2026-12-06 with the [layers deep dive](https://claude.ai/artifact/PH1yFz95ATDY86TY7nJiYy). Status: accepted

## Files that change
- Tests first: `Tests/Filters.lua` (count-reads-once, count-garbage, sort-garbage), `.claude/tools/headless/run-tests.lua` (the `walk` suite; the filters model keeps its strings).
- A: `Globals.lua`, `Filters.lua`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`, `Tests/Filters.lua`.
- B: `Data/AchievementCache.lua`, `Data/SavedData/AchievementData.lua`, `Features/DataManager/Transfer.lua`, `Options/General.lua`, `Settings/Migrations.lua`, `Gui/AchievementTooltip/DebugInfo.lua`, `Globals.lua` (`/kafait`), `Gui/WindowFrames/AchievementButton/TrackingSlots.lua`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua`, `Options/Window/Help/ShowMe.lua`, `Tests/Pictures.lua`, `Tests/Tracking.lua`, `Tests/DataManager.lua`, the headless model (`client-env.lua`, `run-tests.lua`: the game's `bit` and two flag constants, the stubs of `isolation`, `loader`, `import`, `tracking`); `Objects/Flags.lua` deleted.
- C: `Globals.lua` (`GetActiveCovenant`), `Api/TabDataApi.lua`; `Objects/Tab.lua` deleted.
- The rule: `CLAUDE.md`, `.claude/tools/Check-Repo.ps1`, `.claude/tools/Check-Repo.dropped-layers`, `.claude/tools/README.md`, `docs/codebase-analysis.md`, `_Packaging/Changelog.md`.

## Order of work
1. Tests first (06e8b113): the new scenarios recorded on today's code (Recorded "no" where a target waits).
2. A (8df7ed02), B (4df72141), C (21f2583f), the rule (621bc824); after each, every headless suite on both clients.
3. `Check-Repo.ps1` full run, `/code-review`, `krowi:taint-reviewer`.
4. In game, when the client is free (batch-queue.md line 7): the before-run from the worktree `test-2026-12-06-foreground-cost-before` (06e8b113), then the after-run from this branch, Retail then Mists, every suite but `scheduler` and `sources`.
5. A look for Krowi (one screenshot page of the window on Retail), PR, merge.

## Risks
- An achievement the game does not know: the placeholder path used to mark it `DoesNotExist`; the walk now does it itself (walk-saved-data, id 8).
- `Filters.Validate`'s second return: callers that take only the first are unchanged (checked: API.lua, the list build, the search, the tests).
- Plugins: ElvUI and EllesmereUI read `button.accountWide`, which stays `true` or `nil`.
- In game the `filters` garbage lines SKIP by design (the game's own strings add garbage) while headless they PASS; `Read-GameTests.ps1` marks them as differing. The in-game bytes and milliseconds are in the run's observations.

## Proof
- Headless before-run (on origin/main 7f27d0d8 plus the brief): every suite on Retail and Classic, 0 failed; memory (Retail) 2 open targets from before. After the tests commit: filters 16 passed per client (3 open), walk 3 passed (1 open).
- Headless after A, B and C: every suite on both clients 0 failed; filters 16 passed, 0 open; walk 3 passed, 0 open (walk-saved-data and earn-saved-data unchanged from today's output).
- `Check-Repo.ps1` full: 0 errors. The `dropped-layers` rule fails on a planted `addon.GetAchievementInfoTable(1)` and passes its name in a comment.
- `/code-review` (medium): 3 findings, none blocking (plan.md shape, fixed here; the in-game SKIP by design; a pre-existing IsAccountWide finding, out of scope).
- `krowi:taint-reviewer`: no findings. Nothing writes a Blizzard global, frame field or `C_` table; no hook added; Blizzard's call paths unchanged; no new operation on a game value (every comparison was on main already). `ACHIEVEMENT_FLAGS_ACCOUNT` and `EVALUATION_TREE_FLAG_PROGRESS_BAR` are defined, with the deleted file's values, on live, ptr, forever, classic (Mists), classic_titan and classic_era.
- In game: owed (step 4).

## Follow-ups
None yet; the in-game runs come before the merge.