# Plan: Fewer layers between KAF and the game
Brief: [brief.md](brief.md), signed by Krowi on 2026-12-06 with the [layers deep dive](https://claude.ai/artifact/PH1yFz95ATDY86TY7nJiYy). Status: done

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
- In game, before-run on Retail (12.1.7, 2026-12-06 18:24-18:29, main 4cc42ac3 plus the tests, 3c96850b): 23 suites; failed only `pictures/calendar` (Tests/Pictures.lua:713 reads `addon.Gui.Calendar`, which Gui/AchievementCalendar/Calendar.lua:47 sets to nil: a test bug on main) and `timeline/live-untracked-click` (game only: the kit's click landed and changed nothing); `plugins` skips (no Zygor); no Lua error of this session; `filters/count-reads-once` "no" as recorded, the two garbage lines SKIP by design. 0 lines differ from headless.
- In game, after-run on Retail (12.1.7, 18:37-18:42, the branch rebased on main 4cc42ac3): every suite the same counts as the before-run, the same two failures only, no Lua error of this session, 0 lines differ from headless; `filters/count-reads-once` "yes". The filters observations, per listing or row over the first 300 real achievements (obtainable state left out), before then after:

  | Retail 12.1.7 | Before | After |
  |---|---|---|
  | Count: garbage, time | 1,957 bytes, 0.0106 ms | 102 bytes, 0.0065 ms |
  | Sort by Completion | 4,524 bytes, 0.0401 ms | 102 bytes, 0.0253 ms |
  | Sort by Points | 4,525 bytes, 0.0422 ms | 103 bytes, 0.0287 ms |

  The 102 bytes left in game are the game's own strings (headless, with them kept, it is 0).
- In game, before-run on Mists (5.5.4, 18:51-18:56, 3c96850b): 23 suites; failed only `pictures/calendar` (the same test bug); no Lua error from this addon in BugGrabber; 0 lines differ from headless; `filters/count-reads-once` "no". Observations: count 1,953 bytes and 0.0092 ms a listing; sort by Completion 4,520 bytes and 0.0336 ms a row; by Points 4,520 bytes and 0.0390 ms.
- In game, after-run on Mists (5.5.4, 19:00-19:05, the branch): every suite the same counts as the before-run, only `pictures/calendar` failed, no Lua error from this addon, 0 lines differ from headless; `filters/count-reads-once` "yes". Observations: count 97 bytes and 0.0056 ms a listing; sort by Completion 98 bytes and 0.0203 ms a row; by Points 98 bytes and 0.0259 ms.
- In game, the login load's memory on Retail 12.1.7 (Krowi: "Measure now"): a `/reload`, 150 s for the login load to finish, then KAF's figure (`GetAddOnMemoryUsage`) before and after a full `collectgarbage("collect")`, written to `KrowiAF_DebugTable.WalkMem` and read after the next `/reload`. Today's code (3c96850b) at 20:05: 192,285 KB, then 66,923 KB after the collection, so 125,362 KB of garbage. The branch at 20:01: 80,905 KB, then 66,913 KB, so 13,992 KB of garbage. The live data is the same; the figure right after login is about 111 MB lower. Headless the walk went from about 1.3 KB of garbage per id to none and writes the same saved data (walk-saved-data, earn-saved-data). One earlier reading (19:57) was discarded: its opening `/reload` was refused, so it was taken long after the load.

## Follow-ups
None: every Done when check was proven before the merge. Krowi looked at the window on Retail ("Looks fine, merge", 2026-12-06). Left for the release gate: the `/kaftest matrix` on Retail and Mists, since `Features/DataManager/Transfer.lua` changed.