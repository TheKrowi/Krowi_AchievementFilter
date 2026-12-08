# Brief: event reminders shown twice, or all at once, around the login pass
Asked by Krowi (maintainer), from the re-baselined data and state inventory on `main` 19ea0037 (entries ER-018, ER-023 and ER-024 in `analysis/data-inventory/slices/ER.md` on branch `analysis/2026-12-08-data-inventory`). Source: idea (an analysis finding), a regression of [#520](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/520).
Status: done (signed by Krowi, 2026-12-08: "brief signed, it works autonomously, pc should be free", relayed by the legacy audit session)

## What you want and why
Event reminders say each event or holiday once per session. Two rare paths break that since stage 3 of the saved-data owners work ([#520](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/520)) moved the "already reminded" lists from saved data into memory:

1. **Twice after a login or reload.** A player with a long "Delay for Active Events" or "Delay for Upcoming Holidays" and a short "Refresh Interval" opens the achievement window or the world map before the delay ends. The side buttons start the refresh, which reminds every running event (and every holiday within Days Ahead) through the "When an event starts" settings; when the delay ends, the login reminders show them all again.
2. **All holidays at once when Upcoming Holidays is turned on mid-session.** Its row says a reload is needed, but the refresh reads the switch live: at the next refresh every holiday within Days Ahead is reminded.

The saved-data owners release waits on this fix.

## Done when
1. A refresh before the login pass reminds no active event; the login pass reminds it once; a refresh after it reminds only an event that was not reminded yet. Evidence: `events` scenario `active-refresh-before-login`, Recorded "refresh 1, login 1, refresh after 1" before the fix, "refresh 0, login 1, refresh after 1" after.
2. The same for upcoming holidays, with their own login pass. Evidence: `events` scenario `upcoming-refresh-before-login` (headless only: it needs the calendar model), "refresh 1, login 1, refresh after 0" before, "refresh 0, login 1, refresh after 0" after.
3. Upcoming Holidays turned on mid-session, after a login with it off, reminds each holiday within Days Ahead once at the next refresh, as today (Decision 1 B), and the fix for case 1 does not change that. Evidence: `events` scenario `upcoming-switched-on-mid-session` (headless only), "refresh after switching on 1, again 0" before and after.
4. The other suites that load `AlertSystem.lua` stay green: `popups`, `memory`, headless; `Check-Repo.ps1 -ChangedOnly` is clean.
5. In game, `Run-GameTests.ps1 events, popups` passes on Retail and Mists (scenario 1 runs there; 2 and 3 SKIP), and `Read-GameErrors.ps1` shows no new KAF row.
6. Reviews: `krowi:taint-reviewer` and `/code-review`; findings fixed or listed in the PR.
7. The PR is merged into `main`.

## Root cause
- The login passes `ShowActiveEventsOnPlayerEnteringWorld` and `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:736-764`, `:766-800`) run after `eventReminders.onLoginDelay` and `onLoginUpcomingDelay` (`Features/EventReminders/EventReminders.lua:34-45`; default 5 s and 6 s, up to 600 s, `Features/EventReminders/Options.lua:39-40`). Each first empties its lists (`AlertSystem.lua:741-742`, `:771-772`), then reminds what the login settings allow.
- The refresh ticker is also started by the side buttons when their window shows (`Features/EventReminders/SideButtonSystem.lua:113` -> `AlertSystem.lua:708-713`). Its period is `refreshInterval` (default 60 s, minimum 1 s). A tick before the login pass reminds through the event-start settings (`AlertSystem.lua:688-689`) into the lists, which the login pass then empties and fills again: case 1.
- `ShowUpcomingCalendarEvents` and `Refresh` read `eventReminders.upcomingCalendarEvents.enabled` live (`AlertSystem.lua:588`, `:682`), but its login pass returns before anything when it is off (`AlertSystem.lua:767-769`). Switched on later, the refresh finds the upcoming lists empty: case 2.
- Before #520 the lists were in `KrowiAF_SavedData`. The early refresh read last session's records, so case 1 doubled only events that started since the last logout (107.1 has it in that weaker form). Case 2 reminded only the holidays not reminded the last session the switch was on.

## Decisions
**Decision 1: Upcoming Holidays turned on mid-session.** What should a player see who turns Upcoming Holidays on without a reload?
- **A. Nothing until the next reload or login, as the row's "reload required" says (recommended).** Then the reload's holiday reminders show as set. Costs nothing beyond the fix for case 1.
- **B. Each holiday within Days Ahead once, at the next refresh (within Refresh Interval).** This is what the game does today; the row's text then says something that is not true, and the burst comes through the "When an event starts" settings for holidays that did not just start.

Without a decision the scenario has no target. Recommended A: it matches the option's own text, and the event-start reminders then only remind what started during the session.
Answer: B (Krowi, 2026-12-08, relayed by the legacy audit session: "B"). Case 2 needs no fix; a scenario keeps today's behaviour.

**Decided by the session:**
- The refresh reminds nothing of a kind (active events, upcoming holidays) until that kind's login pass has run this session; the side-button callbacks and the clean-up of ended records keep running. Why: the login pass is what decides, by the login settings, what the player sees for events already running at login. Reminding them earlier through the event-start settings is what doubles them. The alternative, keeping what the early refresh recorded across the login pass, would show running events through the event-start settings even when the player turned login reminders off.
- One mark per kind, set at the start of its login pass, before the returns for "nothing to show". A pass with every login trigger off still opens the event-start reminders. Upcoming's mark is set also when its switch is off at login (before that return), so turning it on later reminds at the next refresh (Decision 1 B).
- The refresh's reminder step becomes a method of its own (`RemindOnRefresh`) that the `events` suite calls, and the login passes take an optional event list, as `ShowActiveEvents` already does, so the scenarios run on test events and never on the player's real ones. The marks are exposed as the lists are (`eventReminderAlertSystem.Shown`), so a scenario can reset and restore them.
- A changelog line under Fixed for case 1: 107.1 players with a long login delay could already see an event twice. Case 2 gets none: its behaviour does not change.

## Rollout
1. Work folder and brief (this commit), signed by Krowi.
2. Test first: the extraction (`RemindOnRefresh`, the optional event lists, the marks table, with no behaviour change), the three scenarios with Recorded set to today's behaviour, and their headless model; committed while green on the buggy behaviour.
3. The fix in `AlertSystem.lua`; Recorded set to Target; changelog line.
4. Headless `events`, `popups`, `memory`; `Check-Repo.ps1 -ChangedOnly`.
5. Reviews: `krowi:taint-reviewer`, `/code-review`.
6. In game on Retail, then Mists: `Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 events, popups`, `Read-GameErrors.ps1`.
7. PR against `main` (`Caused by #520`), merged by the session; back to `main`, worktree and branch removed.

No release: the saved-data owners release (`krowi:release`) stays on Krowi's go.

## Undo
- Steps 1-5: revert the branch's commits, or drop the branch before the merge.
- Step 6: the next deploy of `main` replaces the build in the game.
- Step 7: `git revert -m 1 <merge>` on `main`; no saved variable or migration changes, so nothing in players' files to undo.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none (an addon change; the PR text goes to GitHub as always).
- Taint and secret values: none expected. No Blizzard frame, hook or protected API is touched; the change reads addon tables only. `krowi:taint-reviewer` checks it.
- Every client the TOCs claim (Retail, Mists; Forever does not load KAF): the code is the same on both; run in game on both.
- Blizzard API changes: none.
- Other addons on the same frames: none; no frame changes.
- Saved variables and migrations: none; the lists and the marks are in memory only.
- Every locale: no new or changed string.
- Embedded libraries: none.
- Data snapshots and the headless pipeline: no data change; the `events` suite gains a model step.
- Background jobs that allocate: the refresh ticker (`Check-Repo.jobs`, `memory/event-refresh`) gains two table-field reads per tick and allocates nothing more; the `memory` suite runs.
- Player-facing text: one changelog line, in the changelog's style.
- If the login timer raises before its pass (`EventScheduler.EnsureData` runs first, `EventReminders.lua:36`), the active mark stays unset and event-start reminders stay off for that session. Today the same error already loses the login reminders; it shows in BugGrabber.

### Rules nothing enforces
- Run only the suites the change can affect (`events`, `popups`, `memory`).
- The scenarios came before the fix (the commit order shows it).
- The style of the changelog line.

## Needs you
- Decision 1 and the signature.
- A client start for the in-game runs on Retail and Mists, if `Send-GameInput.ps1 -State` shows input in the last 5 minutes.

The signature covers: the branch `fix/2026-12-08-event-reminder-lists` and its worktree, the files above (`AlertSystem.lua`, `Tests/Events.lua`, `.claude/tools/headless/run-tests.lua`, `_Packaging/Changelog.md`, this folder), the deploys to Retail and Mists, the in-game runs, pushing the branch, the PR and its merge.

## Out of scope
- Whether a login with every login trigger off ever starts the refresh (`AlertSystem.lua:759-763` return before `StartRefresh`), so event-start reminders depend on the side buttons then. It predates #520; checked and, if real, noted in `docs/backlog.md`.
- An upcoming record written for a holiday beyond Days Ahead keeps it quiet for the session once it comes within Days Ahead (`AlertSystem.lua:557-558`); predates #520.
- The Upcoming Holidays row's "reload required" note (`Features/EventReminders/Options.lua:224`), which is not true for turning it on, given Decision 1 B. Changing it is a text change in every locale; it goes to `docs/backlog.md`.
- The release of the saved-data owners work.