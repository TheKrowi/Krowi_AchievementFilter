# Plan: a settings-profile switch applies the window's settings
Brief: [brief.md](brief.md). Status: done

## The settings that follow at once (D1 A, D2 A+B)

Each gets a listener on `addon.Settings.OnChange` doing the frame work its row's setter did; the row keeps `addon.Settings.Row`'s plain set.

| Key | Frame work (from the setter) | Group |
|---|---|---|
| `window.movable` | `addon.MakeWindowMovable` / `MakeWindowStatic` | 17 |
| `window.categoriesFrameWidthOffset` | `addon.Gui:SetAchievementFrameWidth()` | 17 |
| `window.achievementsFrameWidthOffset` | the same, and the summary's `Update` when it shows | 17 |
| `window.achievementFrameHeightOffset` | `SetMaxNumberOfSearchPreviews`, `addon.Gui:SetAchievementFrameHeight()` | 17 |
| `window.calendarButton.offsetX`, `offsetY` | the calendar button's `SetPoint` | 17 |
| `searchBox`, `summary`, `categories`, `achievements`, `calendar` `.mouseWheelPanScalar` | `wheelPanScalar` on the scroll box and bar | 17 |
| `categories.indentation` | `KrowiAF_CategoriesFrame.ScrollView:Layout()` | 17 |
| `categories.mergeSmallThreshold` | `KrowiAF_CategoriesFrame:Update(true)` | 17 |
| `minimap.showIcon` | `addon.Icon:Show()` / `Hide()` | 17 |
| `worldMap.showIcon` | `addon.Gui.WorldMapButton:Refresh()`, `SetPoints()` | 17 |
| `window.trackBrowsingHistory` | the two history arrows shown or hidden | B |
| `achievements.showAllianceFactionIcon`, `showHordeFactionIcon`, `factionIconAlpha`, `showTemporarilyObtainableIcon`, `temporarilyObtainableHeaderColors`, `showWarbandIcon`, `warbandHeaderColor` | summary on next show, `KrowiAF_AchievementsFrame:ForceUpdate()` | B |
| `guides.icon`, `expandedRow`, `actionStyle`, `waypointProvider` | the guide panel's `Render` when shown, summary on next show, `ForceUpdate` | B |
| `summary.numAchievements` | `KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow()` | B |
| `calendar.firstWeekDay` | `KrowiAF_AchievementCalendarFrame:Update()` | B |

29 keys. Remember Position (the achievement window's and the calendar's) stays on its row's own set, which resets the place when the player turns it off: a profile action leaves the window where it is (Krowi, 2026-12-06; see the departures). Left as they are: the date and time format (`StartTimeAndEndTimeCustomSet`: only saves), the rows `RefreshOptions` already applies without a guard (header, tabs and tab spacing, the special categories and their sub-category rows, Character Specific through the Watch List redraw, search previews, the micro button's tab), and rows that only save.

**Found while listing:** `calendar.firstWeekDay` defaults to -1 and `layout.PostLoad` (`Options/Layout.lua:15-24`) replaces it with the game's first weekday at login. A new or reset profile has -1 until the reload, so the calendar draws its weeks from the wrong day. A settings-profile action runs the same normalisation, as the reload would (decided by the session: it is part of "the window shows the new profile as a reload would").

## Departures from this plan while building

- **The weekday's normalisation runs in `RefreshOptions`, not in its change listener.** In the listener it also ran on the Defaults button, which writes the declared -1 on purpose: the `options` suite's `defaults-restore-acedb` and `changed-line` failed (the value came back as 1). `RefreshOptions` runs only after a settings-profile action, and calls it before its early return, so a switch before the window loads gets it too.
- **The settings proof reads a profile without a first weekday as the game's** (`SameByOption` in `run-tests.lua`): the old build left the fixture's `Second` profile at -1 after a switch, which a login would have replaced; a switch now does that. The exception takes exactly `CALENDAR_FIRST_WEEKDAY`, not any weekday (code review).
- **The rig's `Measure` stops counting after its call**: calls between two measurements had landed in the last measured table (the reset baseline), which made 13 keys look unapplied on reset. The corrected rig was run against the code before the fix (a copy of the worktree with `Options/` from the `test:` commit): `Recorded` holds there on both clients.
- **A profile action never loads Blizzard_Calendar** (taint review, important): `FixFirstWeekDay(mayLoad)` loads it only at login (`PostLoad`); `RefreshOptions` sets the game's first weekday only while Blizzard_Calendar is loaded, else the new profile keeps -1 until the next login. The before-load scenario reads it both ways and counts calendar loads (`weekday=-1/1 calendar-loads=0`; on the code before the fix it read -1 either way).
- **Remember Position left the listeners** (taint review finding, Krowi's answer A, 2026-12-06): as a listener, a switch to a profile with it off reset the account-wide remembered place for every character and profile, and loaded Blizzard's achievement window during the switch when it was not open. Its two rows have their old set back (reset only on the player's click); `profile-switch-window` counts the resets a switch, copy and reset cause with both turned off (`position-resets=0`; the listener build read 6), and `profile-switch-before-load` now reads `loads=0`.
- **The world map buttons library's button list** is made in the rig (its first `Add` makes it in game), since `SetPoints` now runs on a switch where `worldMap.showIcon` differs.

## Files that change

- `Options/Layout.lua`: the frame work of the 27 Layout keys out of their setters into listeners registered with `OnChange`; their rows on the plain set; `RefreshOptions` loses the 17 guarded setter calls, keeps the rest, and gives a new or reset profile the game's first weekday (`FixFirstWeekDay`, shared with `PostLoad`).
- `Options/General.lua`: the same for `minimap.showIcon` and `worldMap.showIcon`; `RefreshOptions` keeps the micro button.
- `.claude/tools/headless/run-tests.lua`: the `settings` suite's new scenarios.
- `_Packaging/Changelog.md`: a 107.2 line under Fixed.
- `docs/backlog.md`, `docs/codebase-analysis.md` row 51, `Tests/README.md` (the settings suite's line).

## Order of work

1. The scenarios, `Recorded` today, committed alone (`test:`).
2. The listeners and the rows; `RefreshOptions` trimmed.
3. `Recorded` set to `Target`; the suites on both clients; `Check-Repo.ps1`.
4. `krowi:taint-reviewer`, `/code-review`; fix or list.
5. The docs; push; the PR, not merged.

## The scenarios (`settings` suite, headless only)

On a whole-addon boot (`options-env.lua`) with Blizzard's achievement window loaded (`C_AddOns.IsAddOnLoaded` true for it) and the window's frames replaced by recorders: each listed key's frame work counts a call. For each key, a profile holding only that key at another value:
- **`profile-switch-window`**: switch to it, Copy From it, Reset it; a key counts as applied when its frame work ran more often than on a switch between two profiles that differ in nothing (`RefreshOptions`' own calls, the baseline). Then Remember Position, both on, turned off by a switch, a copy and a reset: no reset of the window's place. Line: `switch=N/29 copy=N/29 reset=N/29 position-resets=N`.
- **`profile-switch-same`**: a switch between two profiles that both hold every key's other value: no frame work beyond the baseline (`extra=0`), so nothing recentres.
- **`profile-switch-before-load`**: the window not loaded, each key differing alone: the switch, its way back, a copy and a reset raise nothing (`errors=0`) and load nothing (`loads=0`); and a new profile's first weekday is a weekday, not -1 (`weekday=1`).

**Recorded today (2026-12-05, both clients):** `switch=0/31 copy=0/31 reset=0/31`, `extra=0`, `errors=0 loads=0 weekday=-1`. Committed before the fix (the 31 then held Remember Position).

## Risks

- **A listener before the window loads** (a switch right after `/reload`): each listener checks its frame; `profile-switch-before-load` and the `settings` suite's own switches (`old-file-same-values`, `second-login` switch profiles on a boot without the window).
- **A Set at load** (`PostLoad`'s first weekday, `SetMaxNumberOfSearchPreviews`) now fires listeners before the frames exist: the same guards.
- **Several redraws in one switch** (up to 11 keys call `ForceUpdate`): a switch is a click, not a job; accepted, no timer (the `background-jobs` rule).
- **Skins** (ElvUI, GW2_UI) on resized frames: the same calls the rows make today; in game.
- **Taint:** the same calls as the rows, from the same click; `krowi:taint-reviewer`.

## Proof

- `lua.exe run-tests.lua "$PWD" settings` (and `options`, `popups`, `special`, `store`) with `-client Retail` and `-client Classic`: no FAIL; the four new lines at `Target`.
- `Check-Repo.ps1`: clean.

## Follow-ups

Owed in game before the merge (the client was not available to this session). To be run together with the other WoW sessions' owed runs, in one client window (Krowi, 2026-12-05: "schedule tests together with other wow sessions"); listed in the group's shared notes.
- **Done 2026-12-06 00:33**, the before-run on `main` (f35c4534), Retail 12.1.7: options 43 passed, special 27, popups 13, navigation 10, 0 failed; no new BugGrabber row (the two `failure to load: missing` warnings are from 2026-12-05 15:29, before the batch).
- **Done 2026-12-06 00:36**, this branch (8e3a7f71) on Retail: the same counts, 0 failed, no new error row. `main` then moved (#467 merged), so `origin/main` was merged in (6e165a5d; the changelog's two Fixed lines kept) and the headless `settings, options, tooltip, menu` ran green on both clients.
- **Done 2026-12-06 00:40**, the merged branch on Mists 5.5.4: options 43 passed, special 27, popups 13, navigation 11, 0 failed; 0 BugGrabber rows for the addon.
- **Done 2026-12-06 00:42**, the merged branch on Retail again: options 43, special 27, popups 13, navigation 10, 0 failed; no new error row. Both clients quit; `main` (3c714ace) deployed back to Retail and Mists, 612 files unchanged on each.
- **Done 2026-12-06 02:24**, after the batch: `main` 5de96b1b (#468, settings migration 3; #470, the event timeline) merged in (c8a24df1; the conflicts in `run-tests.lua`, `Tests/README.md`, the changelog, `docs/backlog.md` and `docs/codebase-analysis.md` kept both sides). Headless `settings` 26, `store` 8, `options` 32, `popups` 23, `special` 30, `navigation` 11, `help` 6, `features` 63, `filters` 13 on both clients, 0 failed; `Check-Repo.ps1` 0 errors. In game, Retail 12.1.7: options 43, special 27, popups 14, navigation 10, 0 failed; no new error row (the two rows from 01:21 and 01:54 are earlier slots', the later one a "script ran too long" in `Tests/Timeline.lua`).
- **Done 2026-12-06 02:27**, the same build on Mists 5.5.4: options 43, special 27, popups 14, navigation 11, 0 failed; 0 BugGrabber rows for the addon. Both clients quit; `main` (5de96b1b) deployed back to Retail and Mists from the main checkout.
- The in-game suites skip the profile switch itself (`options/profile-rows-act`, `popups/profile-switch`: headless only), so Krowi's look below is the only in-game check of the fix's behaviour.
- Proven 2026-12-06: Done when 6 | Krowi's look on Retail, on the branch with `main` d45a2538 merged in (c7b480ec): a switch, Copy From and Reset Profile with another width, Movable off, the minimap icon off and Remember Position off; "all looks good" (Krowi). Then the merge
- Found during the look, left to its own work item (Krowi, 2026-12-06): at Categories width offset 157 the history arrows lie over the categories list; session kaf-history-arrows finds out whether `main` has it too

Overnight slot: 2 in the shared batch queue (the parent's order, 2026-12-06: the filters branch's migration 3 goes last), started by the required-for session's "slot 2 go". Before the first deploy: merge `origin/main` into this branch and push. Before each client start: `Send-GameInput.ps1 -State` shows Krowi idle 5 minutes or more and no full-screen program; an unknown idle time stops the slot and is recorded here. After the slot: the client quit, `main`'s build deployed back from the main checkout, the queue row marked done, and "slot 3 go" to the event reminder schedules session (`local_02e79d06-4eca-4fd5-868f-854bb9326558`, which asked for it on 2026-12-06), the parent session copied.