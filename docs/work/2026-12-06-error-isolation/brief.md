# Brief: one error costs only itself (login cache walk, feature start, hidden failures)
Asked by Krowi (maintainer), 2026-12-04, through the deep dive's work item 4 ([docs/backlog.md](../../backlog.md), "From the deep dive", item 4, "Error isolation"), rows 41, 42 and 43 of [docs/codebase-analysis.md](../../codebase-analysis.md) (row 43 takes in row 30); [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe). Drafted overnight on 2026-12-06 by a session the "KAF rebuild plan" session started.
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "Signed"; merged through [#476](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/476) on the headless proof, the in-game runs of Done when 10 moved to the next release gate: "merge now, postpone tests to release gate")

## What you want and why

Three places where one error does more damage than it should, or where the damage stays hidden. Nothing triggers any of them today, as far as anyone knows. The point is that the next data slip, Blizzard API change or feature bug costs one achievement, one feature or one tooltip line, not the rest of the session, and that it shows up in a bug report.

**Row 41: the login cache walk** (`Data/AchievementCache.lua:133-157`, every client). At each login the addon walks every achievement id up to the highest one it knows (above 60 000), then 20 000 more to catch new ones (`maxGapSize`, `:102`). An error at one id ends the walk. The error goes to the game's error handler, and the load still finishes (#337's hardening, [docs/work/337-handynotes-categories](../337-handynotes-categories/)). Every id after the failing one is skipped for the session. What a player sees after such an error:
- **Points:** the character's total is reset to 0 at the start (`:179`) and summed per id, so a partial total is saved. The Data Manager then shows too few points for this character until a login whose walk completes.
- **Uncategorized:** achievements the game has and KAF's data lacks are missing from Uncategorized.
- **Saved progress:** the earned dates and criteria progress of the skipped ids are not refreshed. Other characters' tooltips ("earned by") show last session's state.
- **Required for:** the meta-criteria links are missing. Once [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467) merges, the walk's partial list is the one handed out for the whole session.

**Row 42: starting the features** (`Features.lua:302-326`, `Slots.lua:66-70, 81-88`, every client):
- The switch read, the data-field loop and the help wiring (`WireHelp`) run unprotected inside `StartAll`, at `ADDON_LOADED`. An error there leaves `StartAll`, and with it the rest of the addon's load (`Krowi_AchievementFilter.lua:37-48`: plugins, saved data, the minimap icon). The later features never start.
- A `Start` that fails halfway counts as "not started", yet keeps what it already added: its slot entries (a row part, a menu entry, a row modifier) and its own frames and events. Event reminders, for example, register their listener before they load the side buttons (`Features/EventReminders/EventReminders.lua:60-73`). If the side buttons fail, the login pop-ups still show while the feature counts as off. Its help page then tells the player to enable a switch that is already on.
- The core calls the features' row parts, row icons and row modifiers unprotected (`Slots.lua:66-70`, `81-88`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:231-233`). One feature's broken row part breaks the achievement list's rows.

**Row 43: error handlers that hide a failure.** Row 43 counts 69 error-handling sites in product code: 21 report, 39 are silent by design, and these 6 hide a failure. This session checked the 6 sites at `f35c4534`, not the whole count:
- **The tooltip's transmog sets section** (`Gui/AchievementTooltip/TransmogObjectives.lua:9`, `:211`; Retail only, since Classic data has no transmog sets). Row 30 is a set or source the client does not know: `GetSetPrimaryAppearances` returns nothing (`MayReturnNothing`) or `GetSourceInfo` returns nil (`:37-41`), and the section's coroutine errors. `coroutine.resume` swallows the error, so the tooltip stays on "Collecting data". `GET_ITEM_INFO_RECEIVED` stays registered for the session, and each item event resumes the dead coroutine. That breaks the job's own `Check-Repo.jobs` line ("only while an achievement tooltip waits for item data").
- **The options window's Defaults button** (`Options/Window/Model.lua:245`, `:247`, every client). A row whose check or reset errors is skipped without a word. `:248` (`GetNeedsReload`) is not protected at all.
- **Blizzard's event scheduler** (`Features/EventReminders/Data/EventScheduler.lua:126-131`). In effect Retail only: Mists has the API (`wow-ui-source\classic`, `EventSchedulerUIDocumentation.lua`), but only Retail's Midnight event rows use the scheduler as their source (`DataAddons/Retail/12_Midnight/EventData.lua`), so nothing calls it on Mists. Every error from `C_EventScheduler` reads as "no data", so the current expansion's reminders can stop with nothing printed, even in debug mode.
- **A row's computed default** (`Options/Window/Source.lua:263`, every client). An option whose get errors with the settings at their defaults silently has no default: no "Default value" check, and the Defaults button skips it.

The outcome you want: after any one of these errors, the rest works, and the error reaches BugSack or debug mode instead of vanishing.

## Done when

1. **The cache walk skips only the failing id.** An error for one id leaves every later id handled, the finish callbacks run once, and the error reaches the handler once. An error at every id is reported once, not 80 000 times. Shown by the `isolation` suite's `cache-error-one-id` and `cache-error-every-id` on Retail and Classic: `Recorded` equals `Target`.
2. **A feature that errors anywhere in its start costs only itself.** The switch read, `Start`, the data fields and the help wiring all run protected. The later features start and the rest of `ADDON_LOADED` runs. Shown by `feature-switch-read-error`.
3. **A failed `Start` leaves nothing that acts on its own** (decision 1): its slot entries are dropped, and no listener or timer of its own runs. Blizzard hooks it placed before the error stay (see decision 1's limit). Shown by `feature-start-fails-halfway` (owned entries 0, row parts 0), plus the order of `Start` in each feature under `Features/` (reviewed; listed in the plan).
4. **The help page of a feature that failed to start says so** (decision 2). Shown by `feature-help-after-failed-start`, and by the new phrase in all 11 locale files (`feature-texts` rule).
5. **The core's row slots survive a broken entry.** A row part, row icon or row modifier that raises is reported, and the others still run. Shown by `row-part-error` (the row icons and modifiers by scenarios of the same shape, added in the build).
6. **The transmog section ends cleanly on an unknown set.** The unknown set or source is skipped, a real error is reported with its stack, and the event is released. Shown by `transmog-unknown-set`, and a `memory`-suite line for the event handler if the job's `Check-Repo.jobs` reason changes.
7. **The other hidden failures report the way decision 3 says.** The Defaults button, the event scheduler and the computed default. Shown by a scenario per site in the build: the `options` suite for `Model.lua` and `Source.lua`, the `events` suite's scheduler model (`UseSourceForTest`) for `EventScheduler.lua`.
8. **No background job allocates more.** The per-id and per-row protection uses the task runner's allocation-free pattern (`Data/TaskRunner.lua:6-29`: the call and its error through file-level variables, never a closure). Shown by the `memory` suite headless and in game, and by `Check-Repo.ps1` (`background-jobs` rule).
9. **Checks:** `Check-Repo.ps1 -ChangedOnly` clean; headless suites green on Retail and Classic (`isolation`, `loader`, `features`, `options`, `events`, `tooltip`, `memory`); `/code-review` and `krowi:taint-reviewer` findings fixed or listed in the PR.
10. **In game, before the merge** (owed to the joint batch of the KAF sessions, after the clients are free):
    - the before-run on `main` and then the branch, Retail then Mists: `Run-GameTests.ps1 features, options, tooltip, events, memory`;
    - the `/kaftest matrix` on Retail and Mists, and the memory after login with every feature off and on (`.claude/rules/features.md`: every `Features/` change owes both);
    - no new `Read-GameErrors.ps1` row.
11. **The docs follow:** three `### Fixed` changelog lines (draft under Rollout), rows 30, 41, 42 and 43 marked done in `docs/codebase-analysis.md`, item 4 marked done in `docs/backlog.md`, the `features.md` rule on what a `Start` may leave, and the `isolation` suite in the runner's header.
12. **After the merge** (follow-up): the CurseForge export of the new phrase (standing permission), with every translation.

## Root cause

- **Row 41.** `HandleAchievements` (`Data/AchievementCache.lua:133-157`) calls `addon.GetAchievementInfoTable(i)` and `HandleAchievement` for each id directly inside the coroutine. An error unwinds the whole coroutine; `ResumeCache` (`:119-130`) reports it and calls `FinishCache` with what was walked so far. The finish callbacks (`:111-113`) and the delay callbacks (`:148-150`) also run unprotected, so one raising callback skips the ones after it. The protection can wrap only the per-id work: Lua 5.1 cannot yield across `pcall`/`xpcall`, so the `coroutine.yield()` at `:152` stays outside it.
- **Row 42.** `features.StartAll` (`Features.lua:295-327`) puts only `record.Start` and `record.OnNotStarted` under `xpcall`. `IsOn(record)` (`:308`, which reads the settings store), the `AddField` loop (`:316-318`) and `WireHelp(record)` (`:325`) are bare. An error in the `AddField` loop also leaves `features.Starting` set, so later slot entries would be credited to that feature (`Slots.lua:15`).
  - A failed `Start` sets `started[name] = false`, but `Slots.Add` has already filed its entries under `owned[name]` and in the slot lists (`Slots.lua:14-23`); nothing removes them. Frames, events and hooks a `Start` made are its own, and the registry cannot see them.
  - The help wiring then adds the "off" line (`:285-288`).
  - `RowParts.Load`, `RowModifiers.Handle` and the row icon loop call each entry directly.
- **Row 43.**
  - `transmogCriteriaHelper:OnEvent` (`:7-11`) and `AddTransmogCriteriaAsync` (`:209-212`) ignore `coroutine.resume`'s first return. The event is unregistered only on the coroutine's success path (`:205`) or when the owner changed (`:66-74`).
  - `model.ResetSection` drops the `pcall` results (`Options/Window/Model.lua:244-248`).
  - `CallScheduler` turns a failed call into `nil` (`EventScheduler.lua:128-130`); its `source.Report` exists but prints forced to every player's chat (`:31`), so it is not used for this.
  - `Option:ComputeDefault` keeps no error (`Source.lua:263`). `addon.Settings.WithDefaults` re-raises the get's error at level 0 (`Settings/Store.lua:525`), so the report has the message but no stack.

The `isolation` suite (`.claude/tools/headless/run-tests.lua`, headless only, added with this brief) records each of these today, on Retail and Classic: 7 scenarios, all `PASS` against `Recorded`, all open against `Target`.

## Decisions

### Decision 1: what a feature whose `Start` failed leaves running

In game, a feature that errors halfway through its start. Today it counts as off while parts of it work: a menu entry, a row part, event reminders' login pop-ups.

1. **(Recommended) Nothing that acts on its own.**
   - The registry drops every slot entry the feature added: a new `Slots.Drop(owner)` over the owner list it already keeps.
   - Each `Start` starts what runs by itself last, after everything that can fail: its event listeners, timers and the Pop Out's logout log (`Features/PopOut/AchievementPopout.lua:43-47`, `StartLog`). The right-click menu already sets its opener last for this reason (`Features/RightClickMenu/RightClickMenu.lua:16`). The rule goes into `.claude/rules/features.md`.
   - Event reminders' `Start` is reordered: the listener after the side buttons and the timeline.
   - **The limit:** a frame or a Blizzard hook placed before the error stays, because `hooksecurefunc` cannot be undone. Today that means the pop-ups' alert holder and its four post-hooks on `AlertFrame` (`Features/EventReminders/AlertSystem.lua:217-237`), and the side buttons' Show and Hide hooks on their anchor (`SideButtonSystem.lua:109-121`). They only restack, show or refresh the feature's own frames, so with no pop-up queued and no button attached they change nothing a player sees.
   - Player sees, every client: the feature does nothing, as if its switch were off, and its help page says it could not start (decision 2). The error is in BugSack.
   - Cost: one function in `Slots.lua`, an ordering rule, one feature reordered. The rule is not enforced; a review checks it.
2. **Slot entries only.** The registry drops the slot entries; frames and events a `Start` made stay.
   - Player sees: no menu entries or row parts of the broken feature. A listener it registered before the error still runs (event reminders' pop-ups would still show).
   - Cost: the same function, no rule.
3. **A `Stop` per feature** that undoes its own start, called by the registry after a failure.
   - Player sees the same as option 1.
   - Cost: the four features with a `Start` (the Data Manager has none) each write and test an undo path that only runs after a bug. That is more code than the order rule for no visible gain, and the Blizzard hooks still could not be undone.

Without a decision: option 2's half is the least that row 42 asks for, and the listener case stays.

**Recommendation: 1.** It gives the player a clear state ("not running") for the least code. The order rule is how the right-click menu already works.

**Answer:** 1 (Krowi, 2026-12-06: "D1A").

### Decision 2: what the help page says for a feature that failed to start

In game, the options window's help pane for that feature. Today it shows the "off" line ("{feature} is disabled. Enable it at the top of this section and reload."), though the switch is on.

1. **(Recommended) A line of its own:** "The {feature} feature could not start. Please report this, with the Lua errors from BugSack." It follows the tab text #337 added ("Categories failed to load"). There is no Show me, as for a feature that is off.
   - Player sees, every client: that line on top of each of the feature's help pages, only after a failed start.
   - Cost: one new phrase, drafted in all 11 locale files (the `feature-texts` rule wants it; agent drafts, through the language's word for "feature"), and exported to CurseForge after the merge.
2. **No line at all.** The page shows as for a started feature, without Show me.
   - Player sees: nothing explains why Show me is gone or why the feature does nothing.
   - Cost: none.
3. **Keep the "off" line** (today).
   - Player sees: an instruction to enable a switch that is already on.
   - Cost: none.

Without a decision: option 3 stays, which is wrong.

**Recommendation: 1.** Lua errors are hidden on a default client, so for most players this line is the only sign that something broke. #337 set the precedent of a "please report" text for a load failure.

**Answer:** 1 (Krowi, 2026-12-06: "D2A").

### Decision 3: where the four hidden failures of row 43 go

On a default client Lua errors are hidden, so "the error handler" means players with BugSack (or Lua errors on) and what reaches issue reports. Debug mode means Krowi and players who turn it on. Neither adds a translated string: debug lines are English, as all of them are.

1. **(Recommended) Per site, by whose fault it is:**
   - The error handler for the addon's own bugs: the transmog section's coroutine error, with its stack, as `Data/AchievementCache.lua:124` does, and a row whose Defaults reset errors (the others still reset; `GetNeedsReload` protected too).
   - Debug mode only (`addon.Diagnostics.Debug`) for the two that can fail for reasons that are not the addon's bug:
     - a `C_EventScheduler` call that errors: the game's own API, one line per failed call, at most one ask in 300 s;
     - an option whose get cannot run on the defaults: a get may read more than settings, which the throwaway layer does not hold. One line per option, once a session, with the message (no stack exists). Whether any option fails so today is not known; the build checks it with the options suite.
   - Player sees: BugSack users get an entry for the two real bugs. Everyone else sees no change, except that the transmog tooltip no longer hangs (row 30's guards: an unknown set or source is skipped).
2. **All to the error handler.**
   - Player sees: BugSack users would also get entries for Blizzard's scheduler failing, and for options whose get legitimately cannot run on defaults, each looking like a KAF bug.
3. **All to debug mode only.**
   - Player sees: nothing changes on any client, and the two real bugs never reach an issue report.

Without a decision: the six sites keep hiding.

**Recommendation: 1.** The handler is for the addon's own mistakes. A Blizzard API that fails, or a check that is allowed to fail, should not fill BugSack. Row 43's own advice reads the same ("the error handler, or `Diagnostics.Debug` at least").

**Answer:** 1 (Krowi, 2026-12-06: "D3A").

### Decided by the session

- **The cache walk skips the failing id and goes on.** This is the choice you made for the login load's tasks in #337 ([docs/work/337-handynotes-categories/spec.md](../337-handynotes-categories/spec.md), "Skip that one task, carry on with the next"), applied per id.
  - **The first failing id is reported** with its stack. Later ones are counted, and the count is printed in debug mode when the walk ends. The load's diagnostics (`Data/LoadDiagnostics.lua`) print before the walk ends, so they cannot carry it. Reason: a fault that is not one id's data (a Blizzard API change) would otherwise call the handler and `debugstack` tens of thousands of times inside the login, at real cost, for one BugSack entry anyway.
  - **The finish and delay callbacks each run protected,** so `addon.LoadState`'s cache trigger always runs.
- **`StartAll` runs each feature's whole body under one `xpcall`**, as `BuildOptions` does (`Features.lua:249`). `features.Starting` is cleared on every path. The help wiring of each feature is protected on its own, so a feature's broken help page cannot stop it from starting.
- **The row slots protect each entry and keep it after an error.** Row parts, row icons and row modifiers are reported every time. Reason: an error can depend on one achievement's data, and dropping the entry would take the feature's icon off every row for the session. BugGrabber counts repeats instead of adding rows.
  - The calls use the allocation-free pattern, because the row icon loop runs on every row draw while scrolling.
  - `Slots.AchievementData.Handle` needs nothing: it runs inside a data-load task, which the runner already protects.
- **One branch and one PR, a commit per row.** Reason: rows 42 and 43 both touch `Features/` (the registry, `EventScheduler.lua`, event reminders' `Start`). That owes the matrix run on Retail and Mists and the memory check once per PR (`.claude/rules/features.md`). Three PRs would run that batch two or three times for one review's worth of change.
- **The transmog section's wait for item data is left as it is.** Only its failure paths change: row 30's two guards, the reported error, the released event. The `while equipLoc == nil` wait (`:42-45`) and the "Collecting data" line stay.

## Rollout

1. This branch (`fix/2026-12-06-error-isolation`) in its worktree, the work folder, and the `isolation` suite recording today's behaviour (done with this draft).
2. **Merge order first.** Rebase on `main` once [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467) has merged (it edits `FinishCache`, beside `ResumeCache`, in the same file), and once the event timeline branch has merged or been rebased over (below).
3. `plan.md`, then each row test first: the scenarios already record row 41, 42 and part of 43. The build adds those for the row icons and modifiers and for the three other row-43 sites (`options`, `events`), commits them, then fixes the code and sets `Recorded` to `Target`. Row 41, then 42, then 43, a commit each. Then the phrase in 11 locale files and the `features.md` rule.
4. The checks of Done when 9, then push and open the PR (not merged yet).
5. **Gated, in the joint batch:** the in-game before-run on `main`, then the branch's runs and the matrix of Done when 10, Retail then Mists. It needs a free PC: `Send-GameInput.ps1 -State` idle, the batch queue's turn.
6. Merge with a merge commit once 10 passes. Then the CurseForge export (standing permission), the closing commit, back to `main`.

Draft changelog lines (`### Fixed`):
- An error while loading one achievement at login no longer stops the rest: points, Uncategorized, saved progress and Required for stay complete.
- A feature that fails to start no longer leaves parts of itself running, and its help page says it could not start.
- The transmog sets section of the achievement tooltip no longer stays on "Collecting data" for a set the game does not know.

## Undo

- Revert the merge commit. No saved variable, setting or migration is touched, so nothing outlives the revert.
- The new phrase stays on CurseForge after a revert, which is harmless. Removing it there is `krowi:localization -Delete`, which asks first.
- The `isolation` suite goes with the revert, or stays as a record of the old behaviour if its `Recorded` lines are set back.

## Areas of concern

- **Data leaving the machine, money, live devices, anything irreversible:** none. A push of this branch, a PR, and after the merge the CurseForge export of one phrase (standing permission, 2026-12-04).
- **Taint and secret values:** the change wraps addon code only. No new hook, no Blizzard frame touched, no `SetScript` on a Blizzard frame. Wrapping a call in `xpcall` adds no taint.
  - The scheduler keeps its existing guards (no call in combat or with the world map shown, the "update inside the call" stop).
  - `krowi:taint-reviewer` runs, since event handlers (`TransmogObjectives.lua`) and GUI code (the row slots) change.
- **Retail, Mists and Forever:** rows 41 and 42 and the options sites run on every client. The transmog section and the event scheduler run on Retail only. Proven headlessly on Retail and Classic, and in game on Retail and Mists. KAF does not load on Forever yet.
- **Plugins and skins on the frames involved:** plugin parts of a feature install only for a started feature (`addon.Features.IsStarted`, `Plugins/*/EventReminders.lua`, `PopOut.lua`). A feature whose start failed was already "not started" for them, so nothing changes there. Dropping its slot entries makes the core agree with the plugins.
- **Saved variables and migrations:** none. The cache walk writes the same saved data, now complete.
- **Every locale:** one new phrase (decision 2, option 1), drafted in all 11 locale files and exported after the merge. Debug lines stay English.
- **The data snapshots and the headless pipeline:** unchanged. The `isolation` suite is new, and the `options`, `events` and `memory` suites gain scenarios.
- **Background jobs that allocate:** the row icon loop runs while scrolling and the transmog handler is a listed job. Both get the allocation-free pattern, proven by the `memory` suite (Done when 8).
- **Embedded libraries:** none.
- **Player-facing text:** the new help line and three changelog lines; wording in this brief.
- **Departures:**
  - **The before-run** (the playbook's in-game run before a GUI fix starts) waits for the joint batch, because the clients are taken tonight. The headless `isolation` suite reproduces each behaviour meanwhile.
  - **Krowi's look:** the help line shows only after a failed start, which no client produces without a code change. The look of the help line is its wording in decision 2, not an in-game look.

### Rules nothing enforces

- Run only the suites the change can affect (listed in Done when 9 and 10).
- The in-game before-run, moved to the joint batch.
- A feature's `Start` registers its own events, timers and listeners last (decision 1, option 1), checked at review only.

## Overlap with open work

| Work | Shared files | What it means here |
|---|---|---|
| [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467) Required for (row 40) | `Data/AchievementCache.lua` (`FinishCache` and a new getter beside it), `run-tests.lua` (`loader` suite), `Tests/README.md` (the `loader` line), `_Packaging/Changelog.md`, `docs/codebase-analysis.md` | **Merges first.** This branch rebases on it and wraps the walk around its `builtCriteriaCache`. Its fix makes row 41 matter more: a cut-short walk's partial list becomes the session's Required for list. The `isolation` suite and its README line sit away from its hunks. |
| [#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468) filters suite | `run-tests.lua`, `Tests/README.md`, `_Packaging/Changelog.md`, and at closing `docs/codebase-analysis.md` and `docs/backlog.md` | No code shared, no order needed. Text-only rebases of the changelog and the two docs. |
| [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) profile switch | `run-tests.lua`, `Tests/README.md`, `_Packaging/Changelog.md`, `docs/codebase-analysis.md`, `docs/backlog.md` | The same as #468. |
| `feature/2026-12-05-event-timeline` (no PR yet) | `Slots.lua` (a new `IconClicks` slot), `Features/EventReminders/EventReminders.lua` (`Start` gains the timeline and an icon click), `Features/EventReminders/Data/EventScheduler.lua` (other regions than `CallScheduler`), `run-tests.lua` (inside `suites.features`) | **Merges before this build's row-42 commit, or the build rebases over it.** `Slots.Drop` covers its new slot through the owner list. Event reminders' reordered `Start` keeps its timeline lines, with the listener after them. |
| Row 44 Transmog Sets taint, rows 46-48 client fixes | none, by the files their rows name (`Features/RightClickMenu/TransmogSets.lua`, `WowheadLink.lua`, the tab factory, `AchievementsObjectives.lua`). Their local branches (`fix/2026-12-06-transmog-sets-taint`, `fix/2026-12-06-client-fixes`, `fix/2026-12-06-early-categories`) held only their briefs, or nothing, on 2026-12-06 | Independent; recheck their diffs at the build's rebase. |

## Needs you

- **Decisions 1, 2 and 3,** then your signature. The signature covers:
  - the branch and its worktree, and the files in Rollout and Done when;
  - the headless runs, and pushing this branch and opening its PR;
  - the in-game runs in the joint batch when the PC is free;
  - the merge once Done when 10 passes, and the CurseForge export of the new phrase.
- Nothing else unless an in-game run fails in a way this brief did not foresee.

## Out of scope

- The 39 error handlers that are silent by design (row 43's count), and the 21 that report.
- Showing a failed feature's state anywhere but its help page (a switch row that says "failed", a chat line at login).
- Refreshing the transmog tooltip when a failure ends its wait, and the wait itself.
- Other unprotected loops in the core that the deep dive did not rank (they go to `docs/codebase-analysis.md` if the build meets one).
- Rows 44 and 46-48 and the rest of the deep dive's items.