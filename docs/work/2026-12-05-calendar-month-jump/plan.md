# Plan: Blizzard's calendar no longer jumps back to the current month when you leave an instance with it open
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/EventData.lua`:
  - `BuildCalendarEventsCache` returns before `calendarEventsCache = {}` while `CalendarFrame and CalendarFrame:IsShown()`;
  - a wait in `addon.LoadState`'s style: `IsCalendarEventsCacheBuilt()`, `ContinueOnCalendarEventsCacheBuilt(func)`; the waiting functions run under `xpcall` with `CallErrorHandler` at the end of the next build that succeeds.
- `Data/SpecialCategories.lua`: Time Limited's fill becomes `specialCategories.LoadTimeLimitedAchievements()` (named like `LoadTrackingAchievements`), which the matrix's `LoadData` calls; when the cache is not built by the end of it, it waits, and on the next frame (`C_Timer.After(0, ...)`) adds the achievements that read Current and are not listed yet, recounts the Time Limited categories, marks their top level dirty and refreshes the view when `AchievementFrame` is shown.
- `Tests/Events.lua`: kind `CalendarMonth`, three scenarios (`calendar-open-after-restriction`, `calendar-closed-after-restriction`, `calendar-not-loaded`); SKIP without `env.Calendar`.
- `Tests/SpecialCategories.lua`: kind `TimeLimited`, three scenarios (`time-limited-calendar-open-at-login`, `time-limited-restricted-at-login`, `time-limited-normal-login`), run apart from the membership scenarios; SKIP without `env.Calendar`.
- `.claude/tools/headless/run-tests.lua`: `ModelCalendar`, one model both suites use: a selected month that `SetAbsMonth` and `SetMonth` move, one holiday on today's date, a `CalendarFrame` that exists or not and is shown or not (shown selects today's month, as Blizzard's `OnShow` does), secret values through `canaccessvalue`, `C_Timer.After` queued until `RunTimers`, and a fresh `Data/EventData.lua` per story. The special suite also gets a model of the obtainable state for its holiday fake (a holiday with no cached occurrence reads as Past, else Current).
- `.claude/tools/headless/options-env.lua`: a hidden `CalendarFrame` (only if the whole-addon suites show it is needed: the guard must not read a stub as shown).
- `Tests/README.md`: the two suites' rows.
- `_Packaging/Changelog.md`: 107.2, `### Fixed`.

## Order of work
1. Baseline: the affected suites on the unchanged code, kept in the scratchpad to diff (Done when 3).
2. Test first: the model and the six scenarios with `Recorded` as the unchanged code behaves; commit.
3. The guard, the wait, Time Limited's late fill; `Recorded` set to `Target`; changelog; commit.
4. The suites of Done when 3 on both clients, diffed against the baseline; `load-data.lua Both`; `Check-Repo.ps1 -ChangedOnly`.
5. `/code-review`, `krowi:taint-reviewer`; fixes.
6. In game, Retail then Mists: `Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 events, obtainable, special`, `Read-GameErrors.ps1`.
7. Push, PR, merge; back to `main`; worktree removed.

## Risks
- **The whole-addon loads (`options-env.lua`)** answer `CalendarFrame` with a stub whose `IsShown()` is truthy: the cache would never build there, and Time Limited would wait. Step 4's diff shows it; the model gets a hidden frame if a line moves.
- **The late fill inside a draw:** the build can run inside a row draw or a recount; the fill waits a frame so it never changes a list being drawn.
- **A list that differs per tab:** every Time Limited category gets the same adds, so the first one says what is listed already.
- **Re-running `Data/EventData.lua`** in the runner replaces `addon.EventData` and the global `KrowiAF_GetUtcOffsetSeconds`; readers look both up at call time, and each story puts the suite's own back after it.

## Proof
- Done when 1 and 2: `run-tests.lua events` and `run-tests.lua special`, Retail and Classic: before the fix the six lines PASS on the buggy `Recorded` with the target open; after it PASS with the target met.
- Done when 3: the baseline diff, `load-data.lua Both`.
- Done when 4: `Check-Repo.ps1 -ChangedOnly` 0 errors; the reviews' findings in the PR.
- Done when 5: `Read-GameTests.ps1` per client (no FAIL, the six SKIP with their reason), `Read-GameErrors.ps1` no new row.

## Departures
- Time Limited's fill moved into `specialCategories.LoadTimeLimitedAchievements()` in a commit of its own before the scenarios, with no change in behaviour, so the scenarios can run it alone (the matrix's other loaders need the whole data load).
- The Time Limited lines count the tabs' categories that hold the fake ("at login 0 of 2, later 2 of 2", two tabs in the headless model), where the brief wrote "at login 0, later 1".

## Results
- Before the fix (commit `7f46e759`): the six scenarios PASS on today's behaviour, targets open (`calendar-open-after-restriction` "month +0, holiday found"; `time-limited-calendar-open-at-login` "at login 2 of 2, later 2 of 2"; `time-limited-restricted-at-login` "at login 0 of 2, later 0 of 2"), Retail and Classic.
- After the fix (commit `0720823c`): all six meet their targets on both clients.
- Mutation: the guard moved after `calendarEventsCache = {}` fails `calendar-closed-after-restriction` ("month +2, holiday not found") and `time-limited-calendar-open-at-login` ("later 0 of 2").
- Baseline diff, both clients: `events` and `special` differ only by their new lines; `memory`, `schedules`, `options`, `help`, `popups`, `features`, `settings` identical (also after the closed `CalendarFrame` in `options-env.lua`); `earned`, `loader`, `progress`, `obtainable` green; `load-data.lua Both` 0 problems; `Check-Repo.ps1 -ChangedOnly` 0 errors, 0 warnings.
- `/code-review`: one nit. The late fill's refresh is guarded by `AchievementFrame` rather than the addon's own frames. Kept: phase 2 builds them in the same `ADDON_LOADED` dispatch that creates `AchievementFrame` (or at `PLAYER_LOGIN`), always before the late fill, which comes after the login load.
- In game, 2026-12-05, `Run-GameTests.ps1 events, obtainable, special` on this branch's deploy:
  - Retail 12.1.7: `events` 28 passed, 5 skipped; `obtainable` 9 passed; `special` 27 passed, 3 skipped.
  - Mists 5.5.4: `events` 11 passed, 3 skipped; `obtainable` 9 passed; `special` 27 passed, 3 skipped.
  - Both: 0 failed. The only differences from headless are the six new scenarios' SKIPs, plus Retail's two older POI SKIPs.
  - `Read-GameErrors.ps1`: no addon error from these runs. Retail's two "failure to load: missing" rows are from 15:29, before this deploy, when another checkout's files were being replaced.
  - The deploys replaced the event timeline spike's build on Retail (`Features\EventReminders\Timeline\Timeline.lua` and older Data Manager files deleted). On Mists they removed `Libs\Krowi_Options\Krowi_Options.toc` and `LICENSE` left by a library deploy.
- `krowi:taint-reviewer`: none found (the guard only reads `CalendarFrame`; the waiters are the addon's own, protected and only run after a successful build; the late fill writes only the addon's own categories; `RefreshView` from the timer reaches no state its existing callers in `Data/SpecialCategoryAchievements.lua` do not). Its optional tidy-up, refreshing only while the window is shown as `Data/Data.lua:155` does, is not taken: with the window hidden, `ForceUpdate` marks the list for its next show (`updateOnNextShow`), without which a selected Time Limited would show its cached list from before the fill.

## Follow-ups
None: nothing is left to prove after the merge (brief, Done when).