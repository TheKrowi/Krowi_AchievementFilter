# Plan: Blizzard's calendar no longer jumps back to the current month when you leave an instance with it open
Brief: [brief.md](brief.md). Status: accepted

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
Not yet.

## Follow-ups
None: nothing is left to prove after the merge (brief, Done when).