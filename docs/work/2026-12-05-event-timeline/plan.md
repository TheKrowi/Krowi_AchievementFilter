# Plan: The Event Timeline, a window with the coming hours of every event and holiday
Brief: [brief.md](brief.md). Status: accepted

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Features/EventReminders/Timeline/Timeline.lua` (from the spike): its texts to `addon.L`, the game's day and month names, the lanes Decision 2 leaves out and the "Seen" kind removed, Mists' Holidays-only lanes and Classic's tracked-achievement read, the remembered place, size and toggles with their resets, `Open`/`Toggle`/`ResetPosition`/`ResetSize` for the entry points. Split into more files under `Timeline/` if it reads better (each listed in `Features/EventReminders/Files.xml`, in load order).
- `Features/EventReminders/Timeline/Button.lua` (new): the achievement window's button beside the calendar button, made at the registry's `AfterAchievementUI` part.
- `Features/EventReminders/Menu/OpenTimeline.lua` (new) and `Menu/Files.xml`: the "Event Timeline" entry of the pop-ups' and side buttons' menu.
- `Features/EventReminders/Options.lua`: Open Event Timeline, Reset Position and Reset Size.
- `Features/EventReminders/EventReminders.lua`: the timeline's start (slash command, the icon's slot, the button part), the settings' defaults where the feature declares its own.
- `Features/EventReminders/Help.lua`: the help block.
- `Features/EventReminders/Data/EventObserver.lua`: the two comments naming the deleted Data Manager file.
- `Features/EventReminders/AlertFrame/AlertFrameMixin.lua`, `AlertSystem.lua`, `Data/CustomWidgetEventTimers.lua`, `Data/EventScheduler.lua`, `Data/EventSchedules.lua`, `Files.xml`: from the spike.
- `DataAddons/Retail/10_Dragonflight/EventData.lua`, `EventSchedules.lua`: from the spike (the six lead-up rows).
- `Slots.lua`, `Icon.lua`: the minimap icon's actions slot; shift-click and the tooltip line.
- `Plugins/ElvUI/EventReminders.lua`, `Plugins/GW2_UI/EventReminders.lua`, `Plugins/EllesmereUI/EventReminders.lua`: the button's place and skin.
- `Localization/<locale>.lua`, 11 files: the new phrases below the `AUTOGENTOKEN` marker.
- `Tests/Timeline.lua` (new), `Tests/Files.xml`, `Tests/README.md`; `Tests/Events.lua`, `Schedules.lua`, `PopUps.lua`, `Memory.lua`, `Options.lua`, `Features.lua`, `Help.lua` as their lines move.
- `.claude/tools/headless/run-tests.lua` (`suites.timeline` and the models), `.claude/tools/headless/snapshots/*.Retail.txt`, `.claude/tools/headless/options-env.lua` if the whole-addon env needs a stub, `.claude/tools/Check-Repo.jobs`.
- `docs/architecture.md` (file map, the new slot), `docs/backlog.md` (the Data Manager hand-over bullet removed, folding expansions added), `docs/how-to/add-event.md` (spike), `_Packaging/Changelog.md`.

## Order of work
1. **Before-run** on Retail with `main`'s build: `Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 events, options, popups`; Krowi's OK first while Krowi plays in the client.
2. **The spike in:** cherry-pick `4470c041`, resolve the test files against `main`, re-record the `options` suite's count and hash; headless `events`, `schedules`, `options`, `popups`, `features`, `memory`, `settings`, `help` on both clients, `load-data.lua Both`, `Check-Repo.ps1 -ChangedOnly`. Commit.
3. **Lanes:** Decision 2's eight lanes and the "Seen" kind out; main's calendar guard read (drop the spike's own `CalendarFrame` check if the core's covers the band); Mists builds only the Holidays band, Classic's menus and tracked list, the mark's atlas checked. Commit.
4. **Texts:** every chrome text an `addon.L` key, enUS and the 10 translations; day and month names from `CALENDAR_WEEKDAY_NAMES` / `CALENDAR_FULLDATE_MONTH_NAMES`. Commit.
5. **Settings:** place, size, Show untracked, Hide completed in the settings store; Reset Position and Reset Size. Commit.
6. **Entry points:** the menu entry, the options buttons, the slash command, the icon slot, the achievement window's button and its three skin parts; the help block. Commits by entry point.
7. **Suites:** `timeline` (headless both clients, in game with its steps), the data functions' scenarios (`schedules`, `events`, `popups`, `memory`). Commit.
8. **Docs and changelog:** architecture, backlog, the EventObserver comments, the changelog lines. Commit.
9. **Look gate:** deploy to Retail, Krowi's look (each entry point, the button plain and skinned, a tracked achievement's mark); then Mists.
10. **Full runs** (Done when 6-8), Retail then Mists; `/code-review`, `krowi:taint-reviewer`; fixes.
11. **Ship:** push, PR, merge; `krowi:localization` export; back to `main`; this worktree removed.

## Risks
- **The spike's base is 37 commits old:** the test files conflict (`run-tests.lua` changed by 391 lines on `main`). Step 2 runs every affected suite before anything new goes in.
- **Mists:** `addon.Data.Events` may hold no World or Widget table there, Krowi_Menu's Classic builder differs, `C_ContentTracking` reads no achievements on Classic, the mark's atlas may be missing, the header of Classic's achievement window lays out differently. Step 3 guards the data, step 9 shows the rest to Krowi, the suite runs on Classic.
- **Taint:** the button is a child of `AchievementFrame.Header` (as the calendar button); the window's tooltips and menus. `krowi:taint-reviewer` at step 10; GameTooltip hidden only through `IsOwned`.
- **Translations:** 10 languages written here; CurseForge translators can correct them after the export. The `feature-texts` rule proves presence, not quality.
- **Memory:** `KeepOthers` keeps more scheduler rows after the first open; the `memory` scenario measures it.
- **Load order:** a split of `Timeline.lua` must keep each file after what it uses (`Files.xml`).
- **The feature boundary:** `Icon.lua` reads a slot and names no feature; `feature-boundary` lints it.

## Proof
- Done when 1: `git log` shows the cherry-pick; Done when 6's runs.
- Done when 2: `lua.exe .claude\tools\headless\run-tests.lua "$PWD" timeline` (and `-client Classic` as the runner takes it): every scenario passes.
- Done when 3: `run-tests.lua` with `schedules`, `events`, `popups`, `memory`: the new scenarios pass.
- Done when 4: `Run-GameTests.ps1 timeline` and `-Client Classic`; `Read-GameTests.ps1`: no FAIL, holiday scenarios SKIP with their reason, screenshots per step.
- Done when 5: `Check-Repo.ps1` (`feature-texts` clean); a grep of `Features/EventReminders/Timeline/` for `(SetText|AddLine|CreateTitle|CreateButton|CreateCustomCheckbox|AddDoubleLine)\([^)]*"[A-Z]`, for English values in the legend and note tables, and for `%a`/`%b` in `date(` formats: none.
- Done when 6: the headless suites listed in the brief on both clients, `load-data.lua Both` 0 problems, the snapshot diff only the six rows.
- Done when 7: `run-tests.lua features`, `Check-Repo.ps1` (`feature-boundary`), `Run-GameTests.ps1 -Matrix` on Retail and Mists, the memory after login with Event Reminders off and on.
- Done when 8: `Run-GameTests.ps1 events, schedules, options, popups, features` on Retail and Mists; `Read-GameErrors.ps1` no new or bumped row.
- Done when 9: `Check-Repo.ps1` 0 errors; the review findings in the PR.
- Done when 10: the changelog diff.
- Done when 11: `Sync-Localization.ps1 -Export` output with the two lines.

## Follow-ups
- Check after: 2026-12-06 | Rollout 9 | the spike's worktree and branch removed: `Remove-Worktree.ps1 spike-2026-12-05-event-timeline -DeleteBranch` from the main checkout, run by the next session (this one started in that worktree)

## Results
- **Step 1, before-run** (2026-12-05, Retail 12.1.7, `main`'s build `267fdd54`, nothing to deploy): `Run-GameTests.ps1 events, options, popups`: events 28 passed, 0 failed, 5 skipped; options 38 / 0 / 1; popups 13 / 0 / 12. The 12 lines that differ from headless are SKIPs (headless only) and game-only lines. `Read-GameErrors.ps1`: only session 940's two load warnings from the Krowi_Options two-copy gate (15:29, KAF's folder renamed for that run).
- **Step 2, the spike in** (`533e7362`, cherry-pick of `4470c041`): conflicts only in `Tests/Options.lua` and `run-tests.lua`'s settings scenarios, both merged from the two sides' changes. `options` re-recorded: 404 options, hash `90adfd23` (410 / `abe6431f` on `main`, less the six lead-up toggles). `settings`: `renames-by-option` match 351, missing 6, retired 2; `defaults-unchanged` differ 6, retired 2; `rows-round-trip` 351 (Classic unchanged). Headless on both clients: `options`, `settings`, `events`, `schedules`, `popups`, `features`, `memory`, `help` pass (memory's two open targets, `event-refresh-poi-on-map` and `event-refresh-widget-active`, are `main`'s); `load-data.lua Both` 0 problems; the snapshots regenerate unchanged; `Check-Repo.ps1 -ChangedOnly` 0 errors.
- **Step 3, lanes and Mists** (`353f9efd`): Retail's lanes built at the first open (`RetailLanes`), the eight of Decision 2 out with the "Seen" colour; Mists builds the Holidays band alone, reads `GetTrackedAchievements()` and marks a tracked achievement with Classic's Track tick (Classic has no Waypoint-MapPin atlas, `AchievementButtonExtraIconFactory.lua:207`). The spike's `CalendarFrame` check stays: the core's guard leaves the cache unbuilt while the calendar is open, and the check keeps the holiday lanes instead of dropping them meanwhile.
- **Step 4, texts** (`1e95aa52`, `4902fc32`): 54 phrases in all 11 base locale files; dates from `CALENDAR_WEEKDAY_NAMES` and `CALENDAR_FULLDATE_MONTH_NAMES` through three ordering keys, so Korean and Chinese put the date before the weekday. The literal grep of Done when 5 finds nothing. The achievement lines were reworded after the first in-game look ("All 1 achievements earned").
- **Step 5, settings** (`ab19cae8`): six settings, not the brief's "four": the place is two numbers (the window's top centre against the screen's) and the size two. `settings` re-recorded: `defaults-unchanged` new=6. Saved after a drag (the game's layout cache turned off for it), a resize and a toggle; Edit off at every open. The smoke run caught a `FitButton` used before its local was declared (a nil global in game).
- **Step 6, entry points** (`e1601a42`): **departure from the brief, corrected:** pop-ups have no right-click menu (a right click closes them, `AlertFrameMixin.lua` `OnClick`), so the menu entry is in the side buttons' menu only. Options: Open Event Timeline, Reset Position and Reset Size (`options` 407 / `4503992d`, Classic 309 / `d4fa7d4c`); the button beside the calendar button with its ElvUI, GW2_UI and EllesmereUI parts; Shift + Left click through the new `IconClicks` slot; the help block. Headless `features`, `help`, `popups`, `settings`, `plugins`, `events`, `menu` pass on both clients.
- **In game, Retail, before the look** (2026-12-05 18:40): `/kaftimeline`, the achievement window's button, and the side button menu's entry each open the window; `Read-GameErrors.ps1` 0 rows after the `/reload`. Look page: https://claude.ai/artifact/CFrkrMRC9PTGPYNu9Jc6km
- **Step 9, look gate, Retail** (2026-12-05): the first button ("horrible but in the right spot", Krowi) redone in the calendar button's own gold ring with the clock inside, traced by a dark circle (`d57f3b7e`); Krowi: "Looks good". Still owed: the button under ElvUI, GW2_UI and EllesmereUI (an addon ticked at character select by Krowi), a tracked achievement's mark.
- **Step 9, look gate, Mists** (2026-12-05 21:06, Mists 5.5.4): the window shows the Holidays band alone (Darkmoon Faire on, Feast of Winter Veil on 15 December); BugGrabber 0 rows after the reloads. Two changes from the look (`6b0668e1`): an empty lane's note now starts right of the now line, which ran through it; and Classic's header holds the search box right of the calendar button, where the button sat under it, so three placements were captured in game and Krowi picked the button right of the search box, at the header's right end ("right of the search box, on the header's right end"). Look page: https://claude.ai/artifact/CFrkrMRC9PTGPYNu9Jc6km
- **Step 10, reviews** (2026-12-05, before the in-game runs, which Krowi scheduled for 00:21): `krowi:taint-reviewer` found no new taint and no secret-value use; its one low note, for the PR: in follow mode (ElvUI, GW2_UI, EllesmereUI's mover, Dominos Roll) `HoldBack(true)` hides the follow pop-ups through Blizzard's pool reset, which runs `AlertFrame:UpdateAnchors()` on KAF's stack, the path `HideAlerts` already takes; Krowi's call whether follow pop-ups should only fade instead. `/code-review` (xhigh) found 9: 8 fixed in `eb0d8b62` (the run's toggle snapshot now covers every event, the help, changelog and architecture name a side button's menu and the clock button at the top of the window, the edit hint, ended scheduler-only lanes, the hour grid in half-hour time zones, the steps' edit mode and reload note, a comment); 1 open: the three skins' placement of the button on Mists, to check in game with a skin addon ticked.
- **Step 7, suites** (`dca925cc`): `timeline` headless 21 Retail / 9 Classic; the data functions' scenarios in `schedules` (3), `events` (2), `popups` (1), `memory` (2); main merged in (`f61b720d`, #465's locale and changelog lines kept, a "Timeline Reset" phrase for the two option buttons whose shared "Reset" #465 removed).