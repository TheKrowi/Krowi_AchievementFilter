# Plan: The login load runs in one frame when targetFPS is 0
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/TaskRunner.lua`: `addon.GetFrameBudget`, used by `StartTasksGroups`.
- `Data/AchievementCache.lua`, `Benchmark.lua`: use it.
- `.claude/tools/headless/`: the game's real function name in the models; two scenarios in `loader`.
- `.luarc.json`: the name the game does not have goes.
- `docs/architecture.md`, `docs/codebase-analysis.md`, `Tests/README.md`: the new function and scenarios.
- `_Packaging/Changelog.md`: one line under 109.1.

## Order of work
1. Scenarios first, committed on `main`'s code: the bug shows as `0/30=all` and `nil/30=error`.
2. The fix; both scenarios meet their target.
3. Review, pull request.
decided: `window` in game on both clients, and no suite for `Benchmark.lua` and `.luarc.json`, because neither is loaded by the addon.

4. After 109.0 (planned as 108.2) is released: update the branch, the changelog line, the game runs on Retail and Mists, the merge.

## Risks
- **The test results of 108.2, released as 109.0.** Deploying this build or running a suite would have replaced them, so nothing was deployed before that release.

## Proof
- **Reproduced in the game** (Retail 12.1.7, 108.2): the table in [#568](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/568#issuecomment-8096816475).
- **In the game with the fix** (2026-12-26, `targetFPS` 0, addon 109.0 plus this branch). Frames the load took, and the addon's longest time in one frame:

  | Client | Before, `/reload` | After, 3 `/reload`s | After, first login (final build) |
  |---|---|---|---|
  | Retail 12.1.7 | 1 frame, 379 ms | 24 to 26 frames, 100 to 111 ms | 19 frames, 110 ms |
  | Mists 5.5.4 | 1 frame, 263 ms | 18 frames, 36 to 37 ms | 42 frames in 0.9 s, 39 ms; `GetFramerate()` read 1000 |

  The usual frame took 8 ms; the longest one is the single long step the brief leaves out. The reloads ran before the limit of 200 FPS was added, which changes nothing at their reading of 60.
- **`/kaftest window`** on the final build: 33 passed, 0 failed, 1 skipped on Retail and on Mists. No new Lua error of the addon on either client.
- **Headless:** all 33 suites pass.

## Follow-ups
None.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| A very low frame rate, read while the loading screen ends, would still allow the whole load in one slice | `Data/TaskRunner.lua`, `GetFrameBudget`: at least 8 FPS; the `0/1` and `1/60` cases | `.claude/tools/headless/run-tests.lua` (`slice-data-load` and `slice-cache-walk`) |
| The first login on Mists read 1000 FPS: slices of 0.5 ms would stretch the load (found in the game run) | `Data/TaskRunner.lua`, `GetFrameBudget`: at most 200 FPS; the `0/1000` case | `.claude/tools/headless/run-tests.lua` (the same scenarios) |
| The work folder did not hold the game results | *Proof* above | none: they were still running |