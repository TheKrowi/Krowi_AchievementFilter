# Brief: The Event Timeline, a window with the coming hours of every event and holiday
Asked by Krowi (maintainer). Source: idea; built as a spike on `spike/2026-12-05-event-timeline` (commit `4470c041`, no brief: "as we're still in analysis phase no brief is needed", Krowi, 2026-12-05), then "Write the brief" (Krowi, 2026-12-05).
Status: done (2026-12-06; signed by Krowi, 2026-12-05: "Sign")

## What you want and why
Today a player learns about an event only when it starts or is about to: a pop-up or a side button. To plan an evening they have to know or look up when each event comes next. Krowi saw the 24-hour timeline of the event table page and wanted it in game ("I love this view. I want something like this ingame", 2026-12-05).

The spike built it on Retail as `/kaftimeline`, and Krowi approved each round in the real client ("The timeline looks great", "looks good", "Looks good", 2026-12-05). What a player sees:
- **A window** the size of the talent window, resizable, with a lane per event grouped by expansion, newest first, and a Holidays band at the top for the calendar's holidays that are on or start within the reminders' Days Ahead. Each lane's bars run along an hour axis from now; the mouse wheel moves the hours ahead. Each lane says what is on now or when it comes next.
- **Clicks** do what a reminder's side button does: a left click opens the event's achievements in KAF's window; a right click sets which of the lane's events are tracked. The window's tracking is the same per-event tracking as the reminders' options and the side button's Stop tracking.
- **Show untracked** brings the untracked events back as dark bars; **Edit** lets the player pick: a click on a bar tracks or stops tracking that event, on a lane all of its events, on an expansion's header every event under it.
- **Achievements:** each lane shows how many of its achievements the player has earned ("7/12", a green tick when all are), a mark when one of them is tracked, and its tooltip lists the ones still to earn. **Hide completed** hides the lanes with nothing left.
- **Rows** keep two lines (name and next time) while the window's height gives each lane 36; with more lanes they turn to one line, and the window keeps the height the player set (no vertical scroll, which would take the mouse wheel from the hours).
- **Pop-ups** stay out of the way while the window is open, since it shows the same events ("Hide the pop-ups while the timeline is open. It shows the same events anyway.", Krowi, 2026-12-05); queued ones come once it closes.
- **The reminders stop reminding of lead-up phases** ("Siege on Dragonbane Keep, drop the gathering phase, drop from the entire system. same for Community Feast prep and eating. superbloom's next, azerotian archives next and soon. timerifts next", Krowi, 2026-12-05): the six rows Siege on Dragonbane Keep: Gathering, Community Feast: Next, Superbloom: Next, Azerothian Archives: Next and Soon and Time Rift: Next are gone from the data, the reminders and the options. The soup's eating never had a row of its own; only the cooking (Community Feast: Active) stays.

Where the times come from: KAF's fixed schedules, Blizzard's event scheduler, the soup's schedule and the calendar. The spike also drew six families from times seen on one EU account; those lanes go (Decision 2).

The outcome: Retail and Mists players (Mists with the Holidays band alone, Decision 4) open the window from the places Decision 1 names, see their events' coming hours and achievement progress in their own language, pick what they track there, and find the window as they left it after a reload (Decision 3).

## Done when
1. **The spike on `main`:** commit `4470c041` brought onto this branch, its conflicts with `main` resolved (the test files only: `Tests/Events.lua`, `Tests/Options.lua`, `.claude/tools/headless/run-tests.lua`), and the holiday band working with `main`'s calendar guard (`docs/work/2026-12-05-calendar-month-jump`). Evidence: the commits, and Done when 6.
2. **A `timeline` suite**, headless on Retail and Classic (`Tests/Timeline.lua`, its model in `.claude/tools/headless/run-tests.lua`), on the real data load and fixtures for the schedules, the scheduler, the soup and the calendar: the lanes and their order per expansion; one lane's bars from each source (a fixed schedule, the scheduler, the soup, a holiday, an event KAF has no row for) and no lane for the eight events Decision 2 leaves out; tracking (untracking one event of a group hides only its bars; Edit on a bar, a lane and an expansion; a second click puts it back); Show untracked and Hide completed; the achievement count of a lane; two lines or one at a given height; the remembered settings of Decision 3 read back, and its two resets putting place and size back to the default; the entry points of Decision 1 there with the feature on and absent with it off (the icon's slot and tooltip line included). Each scenario passes. Evidence: `run-tests.lua timeline` output.
3. **The new data functions** have scenarios in their own suites: `EventSchedules.ForEachWindow` in `schedules`, `EventScheduler.ForEachOccurrence` and `KeepOthers` in `events`, the pop-ups held back and let go in `popups`, the scheduler's wider read after the window was opened once and closed in `memory`. Evidence: the suites' output.
4. **The same in game on Retail and Mists:** a `/kaftest timeline` step set that opens the window from each entry point of Decision 1 (a pop-up's menu entry, the options button, the achievement window's button through the kit's click, the minimap icon's shift-click through its slot, the slash command), checks the lanes against the headless run, clicks Edit and Show untracked through the kit's clicks, takes a screenshot per step and puts every setting back. The Holidays band's scenarios SKIP in game, with the reason: test code cannot put a fixture calendar in place of the game's (and never opens Blizzard's calendar). `Run-GameTests.ps1 timeline` (and `-Client Classic`) has no FAIL and no unexplained difference from headless. Evidence: `Read-GameTests.ps1` output and the screenshots.
5. **Every text in every language:** each text the window, its menus, its tooltips and its entry points show is an `addon.L` key, translated in all 11 `Localization/<locale>.lua` files in this change, never English left in a language. Today the spike has 31 calls with an English literal (`SetText`, `AddLine`, menu titles and buttons), plus the legend and the lanes' notes. Day and month names come from the game's own translated names (`CALENDAR_WEEKDAY_NAMES`, `CALENDAR_FULLDATE_MONTH_NAMES`), since Lua's `date("%a %b")` writes English on every client. Evidence: the `feature-texts` lint rule passes; a grep of `Features/EventReminders/Timeline/` for an English literal in those calls, in the legend and note tables, and for `%a` or `%b` in a `date(` format finds none.
6. **Nothing else moves:** the suites the change can affect pass headless on both clients with their other lines unchanged: `events`, `schedules`, `options` (its counts and hash re-recorded for the six rows gone and the new entry points, each change named in its comment), `popups`, `features`, `memory`, `settings`, `help`; `load-data.lua Both` 0 problems, and the data snapshots changed only by the six rows gone. Evidence: the runs' output in `plan.md`.
7. **The feature's proofs** (`.claude/rules/features.md`): the `features` suite headless, the boundary rule, a `/kaftest matrix` run on Retail and Mists (`Run-GameTests.ps1 -Matrix`), and the addon's memory after login with Event Reminders off and on. Evidence: the runs.
8. **In game, Retail and Mists:** `Run-GameTests.ps1 events, schedules, options, popups, features` with no FAIL, and `Read-GameErrors.ps1` with no new or bumped row after the `/reload`, on each. Evidence: the runs' output.
9. `Check-Repo.ps1` 0 errors; `/code-review` and `krowi:taint-reviewer` on the diff, findings fixed or listed in the PR.
10. Changelog lines under 107.2 (the newest unreleased version): the window under `### Added`, the lead-up phases under `### Changed`.
11. **After the merge:** the new phrases exported to CurseForge with all their translations (`krowi:localization`, standing permission), its lines reading "CurseForge now has every enUS phrase" and "has them all". Done before the work closes.

## Decisions
**1. Where do players open the timeline?**
- **A. (Recommended) From the reminders, and nothing on Blizzard's frames.** An "Event Timeline" entry in the right-click menu of every pop-up and side button, a button "Open Event Timeline" on the Event Reminders options page, and `/kaftimeline`. While no pop-up or side button shows, only the options button and the slash command open it. Cost: one menu section and one options button, both inside the feature.
- **B. A, plus a small button on the achievement window** (by the Events tab or the search box), there at any time. Cost: a new frame on Blizzard's `AchievementFrame`, a taint review of its own, and a look at how the skin plugins (ElvUI and others) dress it.
- **C. A, plus the minimap icon** (a shift-click, and a line in its tooltip), there at any time. Cost: a new core slot for the icon's actions, since the core never names a feature (`feature-boundary`).

Without a decision the window can be opened only by its slash command, which few players find. Recommendation A: it reaches the timeline from the reminders it belongs to and touches no Blizzard frame; B or C can follow if players ask how to open it.

Answered by Krowi, 2026-12-05: **A, B and C** ("A with C and B like the calendar button, needs a look from me"). Decided by the session from that:
- **B's button** sits on the achievement window's header beside KAF's calendar button (`Gui/AchievementCalendar/Calendar.lua`), made the way that button is: a child of `AchievementFrame.Header`, anchored to the calendar button so it follows that button's offset settings and needs none of its own. It is made by the feature once Blizzard's achievement window loads (the registry's `AfterAchievementUI` part), on both clients (Decision 4). The skins that move and dress the calendar button (ElvUI, GW2_UI, EllesmereUI) place and dress it in their Event Reminders parts (`Plugins/<Plugin>/EventReminders.lua`). Its icon and place are Krowi's call at the look.
- **C's shift-click** reaches the feature through a new slot for the minimap icon's actions in `Slots.lua`, which `Icon.lua` reads for the click and the tooltip line; the addon compartment button shares the icon's click. The core names no feature.

**2. What do the six lanes whose times KAF does not know for sure show?** Theater Troupe, Dreamsurges, Researchers Under Fire, Fyrakk Assaults and Primal Storms have no schedule in KAF: the reminders read the map for them and the watcher only learns (`.claude/rules/events.md`). The spike drew them from what one EU account saw in six weeks (blue "Seen on EU only" bars), some rotation slots seen once. The covenant assaults have a shipped order, which that EU account saw right only about half the time.
- **A. (Recommended) Only what the game shows.** In every region these five lanes show a bar while the reminders see the event on the map, until its end, and "Next time not known yet" otherwise. The covenant lane follows the reminders' shipped order everywhere, so the window and the pop-ups always agree, both wrong on EU where the order is wrong until the learning work fixes it. Cost: the blue bars go, and a little code that reads the event the reminders hold.
- **B. As in the spike.** EU players see bars ahead from the times seen on that one account; every other region sees those five lanes empty with "Only seen on EU so far". On EU the covenant lane follows the seen order, so the window and the pop-ups name different covenants. Cost: patterns no other region confirms, shipped outside KAF's schedules and the watcher, so a wrong one stays wrong until a release.
- **C. No lanes for them** until the learning work ships. Cost: the window leaves out six events players may track.

Without a decision B ships, with times you said nothing proves for other regions ("We have data on EU now but nothing proves other regions are the same", 2026-12-05). Recommendation A: it shows nothing KAF does not know, and the learning work (its own brief) fills these lanes ahead once it confirms an order.

Answered by Krowi, 2026-12-05: **C** ("C"). The six lanes go, with the "Seen on EU only" colour and its legend entry; the events stay in the reminders and their options as today. Decided by the session from that: the two lanes that already show no times, Grand Hunts and Defending Azeroth Assaults (N'Zoth), go too, by the same rule (a lane only for an event whose times KAF knows); the learning work brings lanes back as it confirms each family.

**3. What does the timeline remember after a reload?**
- **A. (Recommended) Its place and size, Show untracked and Hide completed;** Edit always starts off, since it is for a short pick. Per profile, like every KAF setting. Cost: four settings in the settings store, new keys with defaults, so no migration.
- **B. Nothing,** as in the spike: every open starts at the default place and size, untracked hidden and completed shown.

Without a decision the spike's behaviour (B) ships. Recommendation A: a player who resized the window or hid their completed events expects to find it so.

Answered by Krowi, 2026-12-05: **A, with resets** ("Place, size, reset place, reset size, show untrackedhide completed"). Decided by the session from that: Reset Position and Reset Size are two buttons on the Event Reminders options page, beside Open Event Timeline; each puts its part back to the default (the talent window's place and size) at once when the window is open, and for its next open otherwise. Their names and descriptions follow `REVIEW.md` (Texts) and are in all 11 languages.

**4. Which clients get it?**
- **A. (Recommended) Retail only.** Mists players see no change: no menu entry, no button, no slash command. KAF has none of the world events on Mists, so the window would show only the Holidays band.
- **B. Retail and Mists,** where Mists shows the Holidays band and its achievement counts alone. Cost: the Classic layout checked and the timeline suite run on Mists, for little a Mists player gains.

Without a decision the spike's Retail-only guard ships (A). Recommendation A. Forever does not load KAF yet.

Answered by Krowi, 2026-12-05: **B** ("A", then "B sorry"). Decided by the session from that:
- **What Mists shows:** the Holidays band alone, with its achievement counts, tracking, Edit, Show untracked and Hide completed, and every entry point of Decision 1 (the reminders' menus, the options buttons, the achievement window's button beside the calendar button, the minimap icon, the slash command). The empty text says when no holiday is on or near.
- **Classic's differences**, each checked in the Mists build before it is relied on: Krowi_Menu's Classic menus (`modern = addon.Util.IsModern`), the tracked achievements from Classic's `GetTrackedAchievements()` where Retail has `C_ContentTracking`, the tracked mark's atlas (`Get-Atlas.ps1 -Client Classic`, another icon if it is missing), and the achievement window's header on Classic for the button's place. `PanelResizeButtonTemplate`, `ButtonFrameTemplate` and the game's day and month names exist on Mists (`wow-ui-source\classic`).

**Answered during the spike by Krowi, 2026-12-05** (recorded, not asked again):
- The six lead-up rows go from the whole system (quoted above).
- The pop-ups wait while the window is open (quoted above).
- A left click on an event closes the window and opens its achievements, as a side button does; right-click and Edit set the tracking the reminders' options set.
- Rows: two lines from 36, one line below, no vertical scroll ("Looks good").

**Decided by the session:**
- **Where it lives:** inside the Event Reminders feature (`Features/EventReminders/Timeline/`), which owns the events, their tracking and the side buttons it reuses; no switch of its own. It makes nothing until it is first opened (the window, its ticker and the scheduler's wider read start then), so a player who never opens it pays nothing.
- **Help:** one block on the Event Reminders help page saying what the window shows and where to open it, in all 11 languages; no Show me scene.
- **Saved toggles of the six lead-up rows** stay in players' saved files, unread; a migration to delete them would gain nothing and adds a one-way step.
- **The holiday band with `main`'s calendar guard:** the core cache now waits while Blizzard's calendar is open; the band reads the cache and shows a holiday once it is there, and the spike's own check of `CalendarFrame` goes if the core's covers it.
- **The before-run** (playbook, GUI behaviour): `Run-GameTests.ps1 events, options, popups` on Retail with `main`'s build, green before the spike comes in, so a later FAIL is the change's.
- **The Data Manager split's hand-over** (`docs/backlog.md`, "From the Data Manager split", bullet 3): two comments in `Features/EventReminders/Data/EventObserver.lua` (lines 246 and 302) still name the deleted `Gui/DataManager/Frame/FrameMixin.lua`; fixed here, since this work owns the feature, and the bullet removed.

## Rollout
1. The brief signed; commit.
2. The before-run on Retail with `main`'s build.
3. The spike commit brought in, conflicts resolved, the options suite's numbers re-recorded; commit.
4. The build: texts into `addon.L` in 11 languages and the game's day and month names, the decided entry points, lanes and settings, the help block, the suites of Done when 2-4, the EventObserver comments, `docs/architecture.md`'s file map, the changelog lines; commits by step.
5. **Gate: Krowi's look in Retail** (`WowAddons.md`, look first): deploy, open the window from each entry point; Krowi checks it, with one event achievement tracked so the lane's mark shows, and the achievement window's button in the plain interface and with a skin addon Krowi ticks at character select (ElvUI, GW2_UI or EllesmereUI), before any full run. Then the same look on Mists: the window with its Holidays band, Classic's menus and the button on Classic's achievement window.
6. The full runs of Done when 6-8, Retail then Mists, one client at a time.
7. `/code-review` and `krowi:taint-reviewer`; fixes.
8. Push the branch, PR against `main` linking this folder and listing the decisions taken without asking; merge with a merge commit.
9. The CurseForge export (Done when 11); back to `main`; this worktree and branch removed. The spike's worktree and branch stay until this session ends (it started there): a `Check after:` line in `plan.md` has the next session remove them (`Remove-Worktree.ps1 spike-2026-12-05-event-timeline -DeleteBranch`; the branch was never pushed).

The release is not part of this work: it goes through `krowi:release` on Krowi's go.

## Undo
- Steps 1-4 and 7: commits on the branch; dropped with the branch before the merge.
- Steps 2, 5, 6: the next deploy of `main` puts the old build back in each client.
- Step 8: `git revert -m 1 <merge commit>` on `main`. The new settings stay unread in saved files; the six lead-up rows come back with the revert.
- Step 9: the exported phrases stay on CurseForge unused until a later sync removes them (`Sync-Localization.ps1 -Delete`, which asks Krowi).

## Areas of concern
- Data leaving the machine: the branch and PR on GitHub; the new phrases on CurseForge (standing permission).
- Money: none.
- Live devices: the local game clients, Krowi's account; the kit starts and drives them, and asks first when Krowi used the PC in the last 5 minutes or plays in the client.
- Anything irreversible: none; the CurseForge phrases can be removed (Undo).
- Taint and secret values: the window is the addon's own frame, its tooltips `GameTooltip` hidden only when it owns it, its menus Krowi_Menu's; it reads `C_EventScheduler` only under the reminders' guards (no combat, no world map), the calendar only through the core cache, `C_ContentTracking.GetTrackedIDs` and `GetAchievementInfo`. Decision 1 B adds a button as a child of Blizzard's `AchievementFrame.Header`, as the calendar button is, with no field set on Blizzard's frame and no hook. The pop-ups' hold-back tells only KAF's own alert container to wait. `krowi:taint-reviewer` runs on the diff.
- Every client the TOCs claim: Retail gets the whole window; Mists gets it with the Holidays band alone (Decision 4), Classic's menus and tracked-achievement API, and loses none of its reminder rows (the six were Retail data); Forever does not load KAF yet.
- Blizzard API changes: none.
- Other addons, plugins and skins: the window is KAF's own and the skins do not dress it; the achievement window's button is placed and dressed by the ElvUI, GW2_UI and EllesmereUI Event Reminders parts, as the calendar button is by their core skins. The minimap icon is LibDBIcon's; only KAF's own click and tooltip code reads the new slot.
- The feature boundary: one new slot in `Slots.lua` for the icon's actions; `Icon.lua` names no feature (`feature-boundary` rule).
- Saved variables and migrations: four new settings with defaults (Decision 3), no migration; the six lead-up toggles stay unread.
- Every locale: the window's, the entry points' and the help block's phrases, each in all 11 languages in this change; the day and month names are the game's.
- Embedded libraries: none changed.
- Data snapshots and the headless pipeline: `Achievements.Retail.txt` and `Registries.Retail.txt` change by the six rows; the model grows fixtures for the timeline suite.
- Background jobs that allocate: the window's ticker runs only while it shows (`Check-Repo.jobs`); after the first open the scheduler's read also keeps the events KAF has no row for, in tables reused on each read, measured by the `memory` scenario of Done when 3.
- Player-facing text: the window's texts, the entry points, the help block, the changelog lines (`REVIEW.md`, Texts).

### Rules nothing enforces
- Only the suites the change can affect run (Done when 6-8 name them).
- The before-run comes before the spike comes in.
- Krowi's look before the full runs and the merge.
- The style of the new texts and changelog lines (`REVIEW.md`).
- A client start asks Krowi first when `Send-GameInput.ps1 -State` shows input in the last 5 minutes; a run in a client Krowi plays in waits for Krowi's OK.

## Needs you
- The signature, with Decisions 1-4 answered.
- Your look at step 5, Retail then Mists: the entry points, the achievement window's button plain and skinned, the remembered settings, the texts, a tracked achievement's mark.
- A client start only if `Send-GameInput.ps1 -State` shows you used the PC in the last 5 minutes, and any run while you play in the client (the before-run included): I ask first.

The signature covers: the branch `feature/2026-12-05-event-timeline` in its worktree; the spike commit brought onto it; the files under `Features/EventReminders/`, `Plugins/ElvUI/EventReminders.lua`, `Plugins/GW2_UI/EventReminders.lua`, `Plugins/EllesmereUI/EventReminders.lua`, `Slots.lua`, `Icon.lua`, `DataAddons/Retail/10_Dragonflight/EventData.lua` and `EventSchedules.lua`, `Localization/*.lua` (above and below the `AUTOGENTOKEN` marker for the new phrases), `Tests/`, `.claude/tools/headless/`, `.claude/tools/Check-Repo.jobs`, `docs/how-to/add-event.md`, `docs/architecture.md`, `docs/backlog.md`, `_Packaging/Changelog.md` and this folder; the headless suites; deploys to Retail and Mists and the in-game runs; pushing the branch, the PR and its merge; the CurseForge export.

## Out of scope
- Folding an expansion's lanes to its header: offered during the spike, not taken; to `docs/backlog.md`.
- Learning event times and rotations in game, hard-coding the rotations seen on EU, and fixing the covenant assault order: their own brief (the self-learning design waits for Krowi), which also brings back the lanes Decision 2 leaves out.
- A skin of the window itself; the skins dress only its achievement-window button.
- The timeline on Forever, which does not load KAF yet.