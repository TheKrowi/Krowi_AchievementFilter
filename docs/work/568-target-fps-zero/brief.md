# Brief: The login load runs in one frame when targetFPS is 0
Asked by Krowi (maintainer). Source: [#568](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/568), found while reviewing [#567](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/567).
Status: done (signed by the agent, 2026-12-26)

## What you want and why
The login load works in slices of half a frame, so the game keeps drawing. With `targetFPS` at 0 the slice has no end and the game stands still once: 377 to 440 ms on Krowi's PC, in five runs out of five. Wanted: the load is always spread over frames.

## Done when
1. **With `targetFPS` at 0 or without a value the load is sliced,** by the actual frame rate, by 60 when that is 0 too, always within 8 to 200. Evidence: `loader` `slice-data-load` and `slice-cache-walk`.
2. **With a `targetFPS` of 8 to 200 nothing changes.** Evidence: the `60` and `30` cases of the same scenarios, and every headless suite as before.
3. **In the game, on Retail and Mists, `targetFPS` 0 no longer loads in one frame,** and the login gives no Lua error. Evidence: the frame times of a `/reload`, as in the issue. Before the merge, after 109.0 is out.

## Root cause
- `500 / (tonumber(C_CVar.GetCVar("targetFPS")) or GetFrameRate())` in `Data/TaskRunner.lua` and `Data/AchievementCache.lua`: 0 is true in Lua, so the sum is `500 / 0`, infinite.
- The fallback's name is wrong. The game has `GetFramerate` (`wow-ui-source/live`, `ClientDocumentation.lua`), so without a value the load would raise an error before its first task. The headless models stubbed the wrong name too, which hid it.

## Decisions
- **What replaces a missing or 0 target?** The actual frame rate, and 60 only when that is 0 as well (Krowi, 2026-12-26: "I would still keep the function", "if everything would be 0, we still can fall back to, let's say, 60 FPS").

Decided by the session:
- **One function, `addon.GetFrameBudget`,** for both loads and the benchmark, instead of the same sum three times.
- **The rate that counts stays within 8 to 200 FPS,** the range of the game's own slider: a slice of 62.5 to 2.5 ms. The frame rate is read once, while the loading screen ends; a reading of 1 would allow 500 ms, the whole load. The first login on Mists read 1000, which would allow 0.5 ms and stretch the load over hundreds of frames. No choice made with the slider changes.

Brief check: not run; a bug fix of a few lines whose cases are the scenarios above.

## Rollout
One pull request into `main`, merged after 109.0 is released. The release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: reads one CVar and the frame rate, writes nothing.
- Retail, Mists and Forever: the same code; both functions exist on Retail and Mists.
- Plugins and skins, saved variables and migrations, every locale, the data snapshots: none.
- Background jobs that allocate: none; the budget is read once per load.

## Needs you
None.

## Out of scope
- The one step of the load that takes 62 to 115 ms in a single frame at any `targetFPS`.
- The other points of #567: #569, #570, #571 and #572.