# Plan: The login load runs in one frame when targetFPS is 0
Brief: [brief.md](brief.md). Status: accepted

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

## Follow-ups
None.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| A very low frame rate, read while the loading screen ends, would still allow the whole load in one slice | `Data/TaskRunner.lua`, `GetFrameBudget`: at least 8 FPS; the `0/1` and `1/60` cases | `loader` `slice-data-load`, `slice-cache-walk` |
| The first login on Mists read 1000 FPS: slices of 0.5 ms would stretch the load (found in the game run) | `Data/TaskRunner.lua`, `GetFrameBudget`: at most 200 FPS; the `0/1000` case | the same scenarios |