# Brief: Blizzard's calendar no longer jumps back to the current month when you leave an instance with it open
Asked by Krowi (maintainer), through the session that ran a `krowi:taint-reviewer` pass on the event timeline spike (`spike/2026-12-05-event-timeline`, not part of this work). Source: that review's finding, 2026-12-05.
Status: done (signed by Krowi, 2026-12-05; every Done when proven before the merge, see plan.md Results)

## What you want and why
A player who logs in or reloads inside a restricted place (a dungeon, raid or battleground under its encounter, Mythic+ or PvP restriction, or a map where chat is restricted), opens Blizzard's calendar there and pages to another month, sees the calendar jump back to the current month a moment after leaving. The addon did it: it rebuilds its holiday cache then, which pages Blizzard's calendar through 13 months and leaves it on today's. Retail and Mists alike. Not a taint problem, low severity, never reported by a player, but the addon should never move the calendar a player is looking at.

The outcome: the open calendar stays on the month the player picked, and the addon's holiday information (reminders, a holiday achievement's obtainable state, tooltip dates) is still right once the calendar closes. Time Limited, which is filled once at login, gets the current holidays' achievements as soon as the addon can read the calendar, instead of missing them until the next reload (Krowi, 2026-12-05: "catch edge").

## Done when
1. **Test first:** three scenarios in the `events` suite (`Tests/Events.lua`, its model in `.claude/tools/headless/run-tests.lua`), headless on Retail and Classic, each its own story from a fresh cache on a model of Blizzard's calendar (a selected month that `SetAbsMonth` and `SetMonth` move, and a `CalendarFrame` that is shown or not):
   - `calendar-open-after-restriction`: the first read is refused (a secret value, as in a restricted place); the calendar is opened and paged two months on; `PLAYER_ENTERING_WORLD` clears the refusal; a read. Line: the month the calendar is on and whether the read found the holiday. Before the fix `Recorded` is "month +0, holiday found"; `Target` is "month +2, holiday not found" (Decision 1, A).
   - `calendar-closed-after-restriction`: the same story, then the calendar closes and a read. "holiday found" before and after (the guard must leave the cache empty, not built empty).
   - `calendar-not-loaded`: no `CalendarFrame` (Blizzard's calendar not loaded yet), a read. "holiday found" before and after.

   The scenario commit comes before the fix; after the fix `Recorded` equals `Target` on all three. Evidence: `run-tests.lua events` output on both clients, and the two commits.
2. **Test first, the edge:** three scenarios in the `special` suite (`Tests/SpecialCategories.lua`), headless on Retail and Classic, on a fake holiday achievement whose holiday is going on, the real `Data/EventData.lua` on the same calendar model, and the real Time Limited load. Line: how many of it Time Limited holds right after the login load, then after the calendar can be read and something reads it (a row, a tooltip, the reminders' tick):
   - `time-limited-calendar-open-at-login` (the calendar open at the end of the login load, then closed): before the fix "at login 1, later 1" (the build pages the open calendar); `Target` "at login 0, later 1".
   - `time-limited-restricted-at-login` (a secret value at the login load, then `PLAYER_ENTERING_WORLD` on leaving): "at login 0, later 0" before the fix; `Target` "at login 0, later 1".
   - `time-limited-normal-login` (calendar closed and readable): "at login 1, later 1" before and after.
3. **Nothing else moves:** every suite whose setup loads `Data/EventData.lua` (`events`, `memory`, `schedules`), the `special` suite, and the whole-addon suites of `options-env.lua` (`options`, `help`, `popups`, `features`, `settings`) pass with their other lines unchanged, both clients; `load-data.lua Both` 0 problems. Evidence: the runs' output in `plan.md`.
4. `Check-Repo.ps1 -ChangedOnly` 0 errors; `/code-review` and `krowi:taint-reviewer` on the diff, findings fixed or listed in the PR.
5. **In game, Retail and Mists:** deploy, `Run-GameTests.ps1 events, obtainable, special`: no FAIL (the six new scenarios SKIP with their reason, see Decisions), and `Read-GameErrors.ps1` no new or bumped row. This proves the normal build and Time Limited's login load still work on both clients, with Blizzard's calendar loaded or not. Neither the month jump nor the edge is reproduced in game: both need a login inside a restricted place, or the calendar open in the first seconds after a login, which the kit cannot drive.
6. A changelog line under 107.2, `### Fixed`.

Nothing is left to prove after the merge.

## Root cause
- `addon.EventData.BuildCalendarEventsCache` (`Data/EventData.lua:80-106`) sets Blizzard's calendar to today's month (`:88`), walks 13 months with `C_Calendar.SetMonth(1)` (`:91-98`), and sets it back to today's month (`:100`), not to the month that was selected before.
- It runs whenever the cache is nil (`GetNextEventOccurance`, `:115-117`): before the session's first build, which is the end of the login load (Time Limited, `Data/SpecialCategories.lua:149`, through `Data/TemporaryObtainable.lua:174`), and after a build refused for secret values (`:38-41`, `:102-104`). `PLAYER_ENTERING_WORLD` clears the refusal (`Krowi_AchievementFilter.lua:116`) and nothing rebuilds until the next read: the reminders' refresh tick (`Features/EventReminders/AlertSystem.lua:528`, `:552`, `:754`, `:763`), a row draw (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`), a tooltip, a filter.
- Blizzard's calendar shows whichever month `C_Calendar` has selected: `CalendarFrame_Update` reads `C_Calendar.GetMonthInfo()` (`wow-ui-source\live\Interface\AddOns\Blizzard_Calendar\Mainline\Blizzard_Calendar.lua:1253`) and runs on `CALENDAR_UPDATE_EVENT_LIST` (`:1104-1105`; Mists `Classic\Blizzard_Calendar.lua:1105`). Its `OnShow` selects today's month (`:1142`; Mists `:1143`), so a build while it is closed changes nothing the player sees.
- The reminders have avoided this since 2023: they stop their calendar refresh while `CalendarFrame` is shown (commit `fc997604`, today `Features/EventReminders/Data/EventData.lua:16-24`). The core cache (split out in `53bb49ab`, 2026-01-18, and left in the core by `docs/work/2026-11-12-event-reminders`) has no such guard, and its other readers read it at any time.
- **The edge.** Time Limited is filled once, at the end of the login load (`Data/SpecialCategories.lua:142-163`), from each achievement's obtainable state. A holiday with no cached occurrence reads as Past on both sides (`Data/TemporaryObtainable.lua:540-552`, `:620-632`; `docs/obtainability.md`, "An event with no cached occurrence reads as Past"), so when the cache cannot be built at that moment, Time Limited misses the current holidays' achievements until the next reload. Today that happens after a login inside a restricted place; with the guard it also happens when Blizzard's calendar is open then. Every holiday record in the data is `Obtainable("Event", id)` (730, one holiday from start to end) or `Obtainable("Event", id, false)` (4, always Past), so a missing cache only ever leaves them out, never puts one in wrongly.

## Decisions
**1. What does the addon do when it needs its holiday cache while Blizzard's calendar is open?** Answered by Krowi, 2026-12-05: **A**, and the edge caught ("1A, catch edge").
- **A. (Recommended) Wait until the calendar closes.** The open calendar never moves. Right after leaving a restricted place with the calendar open, the holiday information that was missing inside stays missing until the calendar closes, then comes back at the next read: holiday reminders (which already wait for the calendar to close today), a holiday achievement's "obtainable now" colour and its tooltip dates. Cost: three lines in `Data/EventData.lua`. One edge: if the calendar is open at the very end of the login load (the first seconds after a login), Time Limited misses the current holiday's achievements until the next reload.
- **B. Build anyway, and put back the month the player was on.** The calendar ends on the player's month and the holiday information comes back at once. Cost: the addon still pages the open calendar through 13 months each time, which the reminders' guard has avoided since 2023; whether that closes an open event popup or selection cannot be tested without a restricted place.

Without a decision the calendar keeps jumping in that case. Recommendation A: it is what the reminders already do, it never touches the calendar while the player uses it, and the gap it leaves is the one the player already had inside the restricted place.

**Decided by the session:**
- **How the edge is caught.** `Data/EventData.lua` gets a wait in the style of `addon.LoadState` (Blizzard's `EventUtil`): `IsCalendarEventsCacheBuilt()` and `ContinueOnCalendarEventsCacheBuilt(func)`, which runs `func` at once when the cache is built, else once at the next build that succeeds; each waiting function runs protected (`xpcall`, `CallErrorHandler`). Time Limited fills as today, and when the cache was not built by the end of its load it waits; when the build comes, it adds the achievements that now read Current and are not in it yet, recounts its categories and, once the achievement window exists, refreshes the view (`addon.Gui:RefreshView`). Add only: a missing cache leaves holiday achievements out and never puts one in (Root cause). The fill runs on the next frame (`C_Timer.After(0, ...)`), because the build that triggers it can come from inside a row draw, which must not redraw the list it is drawing. The same wait catches a login inside a restricted place, today's way into the edge: leaving it out would take a check of its own, and you asked for the edge caught.
- **What triggers the late build:** the next read of a holiday's dates after the calendar closes, or after `PLAYER_ENTERING_WORLD` once the player leaves the restricted place: the reminders' tick (every refresh interval while they are on, the default), or a row, tooltip or count of a holiday achievement (the Events tab). With the reminders off, Time Limited waits until the player looks at a holiday achievement. No new timer, event or build on `PLAYER_ENTERING_WORLD`: the reads that exist come soon enough, and a new trigger would be code that runs on every zone change.
- **No rebuild hook when the calendar closes.** A hook on `CalendarFrame` from the core would be a new hook on a Blizzard frame (a decision of its own and a taint review), and the core cannot use the feature's.
- **Where the guard sits:** at the top of `BuildCalendarEventsCache`, before `calendarEventsCache = {}`, so every reader is covered and the cache stays nil, not empty. `CalendarFrame` is nil until Blizzard's calendar loads (load-on-demand), so it is checked first.
- **The scenarios' home:** the `events` suite, which already loads `Data/EventData.lua` and the reminders that read it, for the month; the `special` suite, which already loads the special categories on fake achievements, for Time Limited. The calendar model is one helper in `run-tests.lua` both use. All six run headless only and SKIP in game, with the reason: test code never opens Blizzard's calendar (its `OnShow` would run tainted), and the game's `C_Calendar` cannot be swapped for a model. A fresh cache comes from running `Data/EventData.lua` again in the runner, not from a reset added to shipped code.
- **The headless model:** in `options-env.lua` an unknown global such as `CalendarFrame` is a stub whose `IsShown()` answers a stub, which reads as shown, so the cache would never build in the whole-addon suites. It gets a hidden `CalendarFrame` there instead (not an absent one: the reminders' `LoadBlizzard_Calendar` hooks it there).
- **The before-run** (playbook, GUI behaviour) does not apply: the change is in `Data/` and adds no GUI code, and the new scenarios cannot run in game. Done when 5 is the in-game check.

## Rollout
1. The brief signed; commit.
2. The six scenarios with the buggy `Recorded`, and the calendar model; commit.
3. The guard, the wait and Time Limited's late fill; `Recorded` set to `Target`; the changelog line; commit.
4. The suites of Done when 3, `Check-Repo.ps1 -ChangedOnly`, `/code-review`, `krowi:taint-reviewer`.
5. Deploy to Retail, then Mists, one client at a time; `Run-GameTests.ps1 events, obtainable, special` and `Read-GameErrors.ps1` on each.
6. Push the branch, PR against `main` linking this folder, merge with a merge commit; back to `main`, worktree and branch removed.

The release is not part of this work: it goes through `krowi:release` on Krowi's go.

## Undo
- Steps 1-3: commits on the branch; dropped with the branch before the merge.
- Step 5: the next deploy of `main` puts the old build back in each client.
- Step 6: `git revert -m 1 <merge commit>` on `main`. No saved variables or data change.

## Areas of concern
- Data leaving the machine: the branch and the PR on GitHub only.
- Money, live devices: none.
- Anything irreversible: none.
- Taint and secret values: one read of `CalendarFrame:IsShown()` from addon code, no hook, no write, no new read of a secret value; the late fill refreshes only the addon's own frames, from a timer; `krowi:taint-reviewer` runs on the diff.
- Every client the TOCs claim (Retail, Mists; Forever does not load KAF yet): `Data/EventData.lua` and Time Limited run on both, `CalendarFrame` exists on both once Blizzard's calendar loads; Done when 5 runs both.
- Blizzard API changes: none.
- Other addons, plugins and skins on the same frames: KAF's plugins never touch Blizzard's calendar; another addon that pages `C_Calendar` is unaffected.
- Saved variables and migrations: none.
- Every locale: no new text.
- Embedded libraries: none.
- Data snapshots and the headless pipeline: no data change; the headless model grows a calendar model (`run-tests.lua`) and a hidden `CalendarFrame` (`options-env.lua`).
- Background jobs that allocate: the reminders' tick reaches the guard; one global read and a method call, no allocation. The late fill is a one-shot timer at most once a session, not a job; `Check-Repo.jobs` unchanged unless its `background-jobs` rule says otherwise.
- Player-facing text: one changelog line.

### Rules nothing enforces
- Only the suites the change can affect run (Done when 2 names them).
- The scenario commit comes before the fix (`unit-tests` checks the suites, not the order).
- The changelog line's style (`REVIEW.md`, Texts).
- A client start asks Krowi first when `Send-GameInput.ps1 -State` shows input in the last 5 minutes.

## Needs you
- The signature (Decision 1 answered).
- A client start for Done when 5 (Retail, then Mists, about 10 minutes each) only if `Send-GameInput.ps1 -State` shows you used the PC in the last 5 minutes.

The signature covers: the branch `fix/2026-12-05-calendar-month-jump` in its worktree; the files `Data/EventData.lua`, `Data/SpecialCategories.lua`, `Tests/Events.lua`, `Tests/SpecialCategories.lua`, `Tests/README.md`, `.claude/tools/headless/run-tests.lua`, `.claude/tools/headless/options-env.lua`, `_Packaging/Changelog.md` and this folder; the headless suites; deploys to Retail and Mists and the in-game runs; pushing the branch, the PR and its merge.

## Out of scope
- The reminders' own freeze while the calendar is open (`stopCalendarEventsRefresh`): stays as it is.
- The event timeline spike's own guard (`spike/2026-12-05-event-timeline`): its session's.
- Time Limited following holidays that start or end later in the session: it stays a login snapshot, as today; only the holidays it missed for want of a cache are added.