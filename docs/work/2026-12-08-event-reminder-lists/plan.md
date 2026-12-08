# Plan: event reminders shown twice around the login pass
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/EventReminders/AlertSystem.lua`: the refresh's reminder step as `eventReminderAlertSystem:RemindOnRefresh(currentTime, activeEvents, upcomingCalendarEvents)`; an optional event list on both login passes (also for their pre-marking); the marks table `loginPassRan` (`Active`, `Upcoming`), exposed as `eventReminderAlertSystem.LoginPassRan`; then the fix: each login pass sets its mark, `RemindOnRefresh` reminds a kind only once its mark is set.
- `Tests/Events.lua`: kind `LoginPass` with three stories; it puts the session back to "before the login pass" (the four lists and the two marks emptied), swaps the event-start triggers for chat-only test triggers and `Print` for a counter, and restores all of it afterwards.
- `.claude/tools/headless/run-tests.lua`: nothing new is needed if the calendar model (`env.Calendar`) gives the holiday an occurrence; the upcoming stories run on it and SKIP in game.
- `_Packaging/Changelog.md`: one Fixed line.
- `docs/work/2026-12-08-event-reminder-lists/`: this folder.

## Order of work
1. The extraction, with no behaviour change, plus the three scenarios with Recorded set to today's behaviour; headless `events` green; commit (the reproduction).
2. The fix; Recorded set to Target for the two case 1 scenarios; changelog; headless `events`, `popups`, `memory`; `Check-Repo.ps1 -ChangedOnly`; commit.
3. `krowi:taint-reviewer`, `/code-review`; fix or list.
4. In game: `Send-GameInput.ps1 -State`; Retail, then Mists: `Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 events, popups`, `Read-GameErrors.ps1`.
5. PR, merge, back to `main`, worktree and branch removed; the backlog items from the brief's Out of scope.

## Risks
- In game the scenario runs the real login pass, which empties the real lists: the scenario copies and restores them and the marks, also when a step raises (pcall).
- The real login pass calls `StartRefresh("Alerts")`: in game the ticker already runs after a normal login; if the player has every login reminder off, the test leaves the ticker running for the session. Noted in the scenario comment.
- The calendar model may give no occurrence for its holiday, which would make the upcoming stories green on nothing: the Recorded "refresh 1" of step 1 shows it does.

## Proof
- `lua.exe .claude/tools/headless/run-tests.lua <worktree> events` (and `popups`, `memory`): every scenario PASS; after step 1 the two case 1 scenarios show target open, after step 2 met.
- `Check-Repo.ps1 -ChangedOnly`: no error.
- `Run-GameTests.ps1 events, popups` on Retail and Mists, `Read-GameTests.ps1`: no FAIL; `Read-GameErrors.ps1`: no new KAF row.

## Results (2026-12-08)
- Test first: commit 810bf2ee recorded "refresh 1, login 1" for both case 1 scenarios (target open), headless Retail and Classic; after the fix (7dd7337c) every target is met. `popups` and `memory` headless unchanged (memory's 2 open targets were open before). `Check-Repo.ps1 -ChangedOnly`: 0 errors, 0 warnings.
- Reviews: `krowi:taint-reviewer` found no hazard. `/code-review` found no bug in the change; three earlier problems and the test's ticker side effect went to `docs/backlog.md`, and the login timer's error shutting event-start reminders was already accepted in the brief.
- In game, Retail 12.1.7: `events` 29 passed, 0 failed, 7 skipped, `active-refresh-before-login` PASS in game; `popups` 14 passed; no KAF error. Mists 5.5.4: `events` 12 passed, 0 failed, 5 skipped, the same scenario PASS; `popups` 14 passed; no new KAF error. A first Retail run tested the old build (an earlier deploy was cut short) and is not counted.
- The upcoming scenarios SKIP in game: they need the headless calendar model.

## Follow-ups
None.