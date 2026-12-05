# Plan: a settings-profile switch applies the window's settings
Brief: [brief.md](brief.md). Status: building

## The settings that follow at once (D1 A, D2 A+B)

Each gets a listener on `addon.Settings.OnChange` doing the frame work its row's setter did; the row keeps `addon.Settings.Row`'s plain set.

| Key | Frame work (from the setter) | Group |
|---|---|---|
| `window.movable` | `addon.MakeWindowMovable` / `MakeWindowStatic` | 17 |
| `window.rememberPosition.achievementWindow` | turned off: `AchievementFrame:ResetPosition()` | 17 |
| `window.rememberPosition.calendar` | turned off: `KrowiAF_AchievementCalendarFrame:ResetPosition()` | 17 |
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

31 keys. Left as they are: the date and time format (`StartTimeAndEndTimeCustomSet`: only saves), the rows `RefreshOptions` already applies without a guard (header, tabs and tab spacing, the special categories and their sub-category rows, Character Specific through the Watch List redraw, search previews, the micro button's tab), and rows that only save.

**Found while listing:** `calendar.firstWeekDay` defaults to -1 and `layout.PostLoad` (`Options/Layout.lua:15-24`) replaces it with the game's first weekday at login. A new or reset profile has -1 until the reload, so the calendar draws its weeks from the wrong day. The listener runs the same normalisation, as the reload would (decided by the session: it is part of "the window shows the new profile as a reload would").

## Files that change

- `Options/Layout.lua`: the frame work of the 29 Layout keys out of their setters into `Apply` functions registered with `OnChange`; their rows on the plain set; `RefreshOptions` loses the 17 guarded setter calls and keeps the rest.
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
- **`profile-switch-window`**: switch to it, Copy From it, Reset it; a key counts as applied when its frame work ran more often than on a switch between two profiles that differ in nothing (`RefreshOptions`' own calls, the baseline). The two Remember Position keys switch the other way (their work runs only when turned off). Line: `switch=N/31 copy=N/31 reset=N/31`.
- **`profile-switch-same`**: a switch between two profiles that both hold every key's other value: no frame work beyond the baseline (`extra=0`), so nothing recentres.
- **`profile-switch-before-load`**: the window not loaded, each key differing alone: the switch, its way back, a copy and a reset raise nothing (`errors=0`); Remember Position turned off loads the window to reset its place, as its row does (`loads=4`: two keys, the way back and the reset); and a new profile's first weekday is a weekday, not -1 (`weekday=1`).

**Recorded today (2026-12-05, both clients):** `switch=0/31 copy=0/31 reset=0/31`, `extra=0`, `errors=0 loads=0 weekday=-1`. Committed before the fix.

## Risks

- **A listener before the window loads** (a switch right after `/reload`): each listener checks its frame; `profile-switch-before-load` and the `settings` suite's own switches (`old-file-same-values`, `second-login` switch profiles on a boot without the window).
- **A Set at load** (`PostLoad`'s first weekday, `SetMaxNumberOfSearchPreviews`) now fires listeners before the frames exist: the same guards.
- **Several redraws in one switch** (up to 11 keys call `ForceUpdate`): a switch is a click, not a job; accepted, no timer (the `background-jobs` rule).
- **Skins** (ElvUI, GW2_UI) on resized frames: the same calls the rows make today; in game.
- **Taint:** the same calls as the rows, from the same click; `krowi:taint-reviewer`.

## Proof

- `lua.exe run-tests.lua "$PWD" settings` (and `options`, `popups`, `special`, `store`) with `-client Retail` and `-client Classic`: no FAIL; the four new lines at `Target`.
- `Check-Repo.ps1`: clean.

## Owed in game (the client was not available to this session)

To be run together with the other WoW sessions' owed runs, in one client window (Krowi, 2026-12-05: "schedule tests together with other wow sessions"); listed in the group's shared notes.
- Check after: 2026-12-06 | Done when 6 | the before-run on this branch's base (`main`): `Run-GameTests.ps1 options, special, popups` on Retail, green
- Check after: 2026-12-06 | Done when 6 | Krowi's look on Retail: a switch to a profile with another width, Movable off and the minimap icon off; the window follows without a reload
- Check after: 2026-12-06 | Done when 6 | `Run-GameTests.ps1 options, special, popups` on Retail and Mists on this branch, green; `Read-GameErrors.ps1` no new row; then the merge