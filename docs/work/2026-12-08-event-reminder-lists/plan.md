# Plan: event reminders shown twice around the login pass
Brief: [brief.md](brief.md). Status: building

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

## Follow-ups
None.