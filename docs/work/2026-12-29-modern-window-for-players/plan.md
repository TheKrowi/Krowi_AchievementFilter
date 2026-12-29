# Plan: What the modern window still needs before players get it
Brief: [brief.md](brief.md), with every row of today's window in [inventory.md](inventory.md). Status: accepted

## Files that change
Step 1 (the opened achievement):
- `Features/ModernWindow/Objectives.lua` (new): reads what an achievement has to show and draws it in one block of frames; in `Files.xml` before `Achievements.lua`.
- `Features/ModernWindow/Achievements.lua`: which achievement is open, the height of its row, the place of the list, and what is heard while one is open.
- `Tests/Modern.lua`: the `open-*` scenarios. `.claude/tools/headless/modern-model.lua`: lists that know the heights of their rows, and the size of a text. `.claude/tools/Check-Repo.jobs`.

Step 2 (the row):
- `Features/ModernWindow/Achievements.lua`: the marks, and the tick as a button. `Features/ModernWindow/Objectives.lua`: the features' blocks (`Slots.RowBlocks`).
- `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua`: a row may place its icons itself (`PlaceExtraIcon`). `TrackingSlots.lua`: `CanTrack`, the check `MakeRoom` already made. `Slots.lua`: comments.
- `Tests/Modern.lua`: the `row-*` scenarios. `modern-model.lua`: the tracker, keys held down, the mouse on a frame.

Step 3 (which window opens):
- `Slots.lua`, `AchievementWindows`: how a feature offers its window. `Gui/Windows.lua`, `For`: the one place that decides; `Prepare` and `Lists` per window.
- `Api/API.lua`, `Gui/BlizzardOverrides.lua`: the public functions and the two of Blizzard's that were replaced already. `Icon.lua`: a label that changes.
- Callers: the light rows, the menu, the reminders; and those that mean today's, by name: `Gui/Gui.lua`, the browsing history, `ShowMe.lua`, `Switching.lua`.
- `Features/ModernWindow/Choice.lua`: the choice, the toggle, the click with Ctrl. `Options.lua`: the row. Three texts in 11 languages.
- `Tests/Modern.lua`: the `opens-*` scenarios.

Step 4 (the history, the points and the title bar):
- `Slots.lua`: `HeaderButtons` and `TabFrames` make one more for another window (`MakeIn`); `SelectionWatchers` hears which window it was. `Gui/Windows.lua`: `GetFrame` per window, and `GetFront` for the keys.
- `Features/BrowsingHistory/`: a history and a pair of arrows for each window; today's arrows keep their names, which the skins read. `Features/AchievementCalendar/Button.lua`, `Features/EventReminders/Timeline/Button.lua`: one more button; the calendar itself is still made with today's window, whose Blizzard part its list needs.
- `Gui/WindowFrames/AchievementFrameHeader.lua`: the text and the tooltip of the points, asked by both windows. `OptionsMenuButtonMixin.lua`: tells its box of a pick.
- `Features/DataManager/DataManager.lua`: the click on the points through a slot (`PointsClicks`), for both windows.
- `Features/ModernWindow/Header.lua` (new), and its calls in `Frame.lua`, `GameTabs.lua`, `Compare.lua`, `Achievements.lua`, `Search.lua`.
- `Tests/Modern.lua`: `history-*`, `header-*`, `search-options`. `watchers` in the `windows` suite now expects the other window to be told.

Step 5 (the start page):
- `Gui/SummaryContents.lua` (new, both `Gui/Files*.xml`): which categories have a bar, their total and the latest achievements, asked by both windows; `SummaryFrameMixin.lua` draws today's from it.
- `Features/ModernWindow/StartPage.lua` (new): the page. `PlaceParts` alone decides how its two parts stand, for look choice J.
- `Features/ModernWindow/Window.lua`: what stands on the right, the page or the achievements. Its calls in `Frame.lua`, `GameTabs.lua`, `Categories.lua`, `Achievements.lua`, `Switching.lua`.
- `Gui/Windows.lua`: the modern window lists every category now, so `Lists`, `GetFirstCategory` and `HidesSummary` go, and `For` asks for the frame only; its callers.
- `Tests/Modern.lua`: the `start-*` scenarios; the others start on the Summary. `modern-model.lua`: a height that follows from two points. `window-model.lua`: today's bars show and hide.

The files of the later steps are listed when each starts.

## Order of work
1. Step 1 on `feature/2026-12-29-modern-players-1-objectives`, which stands on the player menu's branch ([PR 611](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/611)), as that one changes the same file.
2. Step 2: first the check to click, the marks and the scenarios with real clicks, then the contract for the slots, which changes the guide's block in today's window and so runs on Mists too.
3. Step 3, step 4, step 5, step 6, step 7 as the brief's *Rollout* says.

The reader of the objectives is the feature's own. Today's mixin draws while it reads and stays as it is; sharing one reader is a change to today's window with nothing to gain for the player.

## Risks
- **A row in view keeps its height:** Blizzard's list sizes a row only when it takes it (`ScrollBoxListView.lua`), so the row sets its own before the list is laid out again. The model raises when it did not.
- **The width of a text is not known headless** beyond six points a letter: `open-fits` in the game holds every part of every achievement of a category against its row.
- **The list jumps** when the open row above the clicked one closes: the scroll offset moves along; `open-stays-in-place`.
- **`SetFocusedAchievement`** is called from the addon's code, as today's window does.

## Proof
- Headless: `run-tests.lua "$PWD" modern -client Retail`, every suite with `-check`, the whole-tree lint.
- In the game: `Run-GameTests.ps1 -Matrix -Steps ModernWindow-alone -Suites modern` with today's suites after it, and pictures of an achievement of each kind.

## The round in the game (2026-12-29)
- **Suites, build A:** the whole matrix on Retail 5886 passed, 0 failed, none of the addon's errors; the whole matrix on Mists passed. The first runs of `modern` gave 11 failures, all faults of the scenarios. With another player as the target: 73 passed, `compare-game` among them (the answer after 106 ms, 2036 statistics in 8 ms).
- **By the kit's hand:** the calendar's button before today's window was ever open, the arrows in both windows, the search options menu, Escape, the tracker, `/achievements`, the micro button, a toast, the pet journal's button, the player menu (own menu, another player), a comparison with real players, GW2_UI. One fault: an amount of money was cut through its icon while comparing.
- **In a fight, build B, five fights:** no action of the addon blocked. First opening of a session 99 ms, the start page included; tabs 3 to 36 ms; the largest achievement opened in 11 ms; ticking, comparing, the guide (its map pin gone for the fight), the toast, the tracker, both windows at once, the calendar and the timeline all work. Blizzard's menu code still prints "Interface action failed because of an AddOn" in a fight for a title or divider an addon made: the filter menu, today's too, and in a player's menu once, for the divider of another addon (I Remember You), since this addon's entry has none. *Set Focus* from that menu worked in the fight.
- **Memory after login on Retail, the same saved file:** `main` 49,712 KB, build A with the switch off 50,163 KB, so 0.45 MB more. Compiled by Lua 5.1 the tests are 241 KB of it and the addon's code 142 KB. Switch on against off: 10 KB. A first reading of 1.6 MB more came from the test runs of the matrix in the saved file: measure two builds on the same saved file.
- **Not tried:** a guild achievement's toast, a party member's menu, the arrows' keys and mouse buttons by hand, the map with a tracked mount or appearance that has a source there, inspecting or marking from the player menu in a fight, criteria hidden in a real encounter, Mythic+ or PvP match.
- The look choices G, H, I and J have their pictures; the calm one of each is what the branch holds.

## Follow-ups
- **The round in the game, for steps 1 to 5 and Compare at once: [round.md](round.md)**, its order and commands. `Get-AffectedSuites.ps1` on step 5's branch names every suite it can select and every matrix step, on Retail and on Mists: the whole `Run-GameTests.ps1 -Matrix` on both. Decided for what it leaves to the session: `Api/API.lua` by `opens-ways` and by the kit's hand (below); no other suites, since the rest is the shared load, which each of them runs. Then the memory after login with the switch off and on.
- `Get-AffectedSuites.ps1` prints two lines that cannot run: one longer than the 255 characters the game takes, and `ModernWindow-alone` for Mists, which has no such feature and refuses the whole line.
- `bench-playtime.lua`: its paths `tooltip-earned-by` and `achievement-earned` stop on a missing `Name` in `BlizzardDefault.lua`, on step 4's code too. Speed of today's Summary, 20 refreshes on a real saved file: 120 and 123 ms before step 5, 130 and 137 ms after, so at most 0.9 ms more each, within the limit; the list is the same.
- In the game, step 5: every `start-*` scenario that runs there; the first opening of a session on the start page with Blizzard's part never loaded, and how long it takes; the page on the tab with the most bars, with the most latest achievements the setting allows; today's Summary on Retail and Mists, whose numbers moved to a file of their own.
- Step 5 waits for look choice J as well as for its round in the game.
- In the game, step 5, in a fight: the first opening of a session on the start page, which counts the tab and reads the latest achievements in one go. A "script ran too long" there is what docs/work/2026-10-25-toast-script-too-long was about.
- In the game, step 4: `header-buttons`, `header-tabs`; the title bar's look with long points and a long name while comparing; the arrows and keys with both windows open, after a click on each (which one is in front is read from the frame levels, which the model does not know); the calendar's button before today's window was ever open, also in a fight; the search options menu; the same in today's window on Retail and Mists, whose history, calendar and points code moved.
- Step 7: the skins dress today's arrows and buttons by name, so the modern window's own need theirs.
- In the game, step 3: `opens-ways`, `opens-toggles`; by hand of the kit with Modern chosen: a toast, the tracker, `/achievements`, a guild achievement, the pet journal's button (then today's window again: is the addon's tab right?), the micro button (not left pressed), one of each in a fight. The micro button stays unlit while the modern window is open: Blizzard's code looks at its own frame.
- The suites of today's window open it through the public functions, so `/kaftest` needs Classic chosen; before step 6 the runner sets it for the run.
- Step 6: `L["Achievements"]` in Korean reads as a section of the options, and is this window's title: give the title a text of its own.
- In the game, with a mount or appearance tracked that has a source on the zone's map: open and close the map, and click the tick in a fight. A blocked action there is today's window's too, and gets a work item of its own.
- In the game with GW2_UI: the marks on a row.
- In the game, step 2: `row-marks-as-todays`, `row-check-click`, `row-guide`; the guide's and the reward's side panels from a mark; a picture of a row with many marks. Clicks with a key held down are proven headlessly only: the kit's input has no such click.
- In the game, step 1: `open-fits`, `open-as-todays` and `open-most-objectives` have never run; opening one in a fight, with the game's news while it is open; whether criteria are ever hidden in a real encounter, Mythic+ or PvP match; the date of the other player beside an open row; memory with the switch off.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Step 1, code review: the date of the player compared with was tied to the middle of the row, which moves when the row grows | `Achievements.lua`, `open-compare-date` | none: a row that grows for the first time; the other parts were moved, this one missed |
| Step 1, code review: closing a high one by a click while scrolled down in it left the list far below it | `ToggleSelected`, `open-stays-in-place` | none: covered by the scenario now |
| Step 1, code review: a redraw or the game's news about an open one above the view moved what was being read | `KeepInPlace`, `open-stays-in-place` | none: covered by the scenario now |
| Step 1, taint review: nothing says whether the game ever hides criteria, and they were compared unprobed | `Objectives.lua` stays closed or as it was, `open-secrets`; the addon's own criteria (`Achievement:SetCustomCriteria`) reckon unprobed, as in today's window | none: no case seen |
| Step 1, taint review: the once-a-second check makes a table for the addon's own criteria | said so in the code and in `Check-Repo.jobs` | none |
| Step 2, code review: GW2_UI's skin gave each mark a second anchor | the skin leaves a row that places its own (`Plugins/GW2_UI/GW2_UI.lua`) | a shared function used by a new caller may be hooked by a skin: search `Plugins/` for it |
| Step 2, code review: a selected one was marked as shown for now after a search or a switch, though the filters show it | `modernWindow.LetThrough`, `row-shown-for-now` | none: the flag got its second reader here |
| Step 2, code review: the tick stayed after a menu took the mouse, since the row's edges were asked instead of where the mouse is | `IsHovered`, `row-check-mouse` | none: covered by the scenario now |
| Step 2, code review: the tick and the marks kept right clicks and held keys from the row | `row-parts-clicks` | none: covered by the scenario now |
| Step 2, both reviews: the guide's steps kept the map pin button of before a fight | drawn again at its start and end and at the opening, `row-guide` | none: covered by the scenario now |
| Step 2, code review: a panel opened from a mark stayed when Compare took the marks away | `row:UpdateOther`, `row-marks-compare` | none: covered by the scenario now |
| Step 2, taint review: tracking in a fight reaches the closed world map, whose pins may be refused there when a mount or appearance with a source on that map is tracked too | nothing: today's row does the same; tried in the game round | none until it is seen |
| Step 2, taint review: a pinned reward preview does not follow its row, in both windows | `docs/backlog.md` | none: older |
| Step 3, code review: an objective clicked in a Pop Out still opened today's | `AchievementsObjectivesMixin.lua`, `opens-ways` | search for `Windows.Of(` as well as the public functions when a way to open changes |
| Step 3, code review: Blizzard's statistics key and guild points went by *Toggle Window* and missed their tab | `RunWaiting`, `IsOpen`, `opens-blizzards-ways` | the scenario had switched the setting off: test with the defaults first |
| Step 3, code review: Reset View opened on an empty Watch List | the list picks its first itself (`ResetView`), `opens-toggles` | the scenario compared with the list the fault had changed: check what the player sees too |
| Step 3, code review: with Tab Priority a link went to a category below a Summary, which the modern one does not list | `SelectAchievement` asks `Lists`, `opens-tab-priority` | none: covered by the scenario now |
| Step 3, code review: the click with Ctrl did not reset the view | `ToggleOther`, `opens-toggles` | none: covered by the scenario now |
| Step 3, taint review: the pet journal's button selects a category instead of an achievement, in the hidden window | a hook after it opens today's, `opens-blizzards-ways` | look for what each Blizzard caller does after the call, not only the usual one |
| Step 3, taint review: the micro button stayed pressed | `Globals.lua` lets it go, `opens-blizzards-ways` | none: covered by the scenario now |
| Step 3, taint review: a click on a toast closes the other windows first, so the modern one closes and opens again and a comparison ends | nothing: Blizzard asks only its own window, and its function is not replaced | none: accepted |
| Step 4, code review: a click on the points did nothing, the Data Manager knew today's button only | a slot, `PointsClicks`, `header-points` | look for who sets a script on a frame of today's window when the modern one gets its like |
| Step 4, code review: the calendar's button raised when making the calendar had failed | `Button.lua` checks | none |
| Step 4, code review: two scenarios failed in the game with the other features off, as the matrix step has them | they skip then | a scenario that runs in the game names the features it needs |
| Step 4, taint review: the timeline's button took over Blizzard's tooltip | the addon's own, in both windows (`Timeline/Button.lua`) | the same finding as in the first version: a button that moves to a new place gets its tooltip looked at |
| Step 4, taint review: an error in the text of the points would have left the hook off | the text is read first | none |
| Step 4, taint review: the calendar's click loads Blizzard's part | said so in the brief's *Decisions* | none: the calendar needs it |
| Step 4, taint review: the title of the search options menu can print the game's "action failed" once in a fight | nothing: the same in today's window and in the right-click menu, which works | none: known |
| Step 5, both reviews: the latest achievements could miss one earned between the two windows' first openings | `SummaryContents.lua` keeps itself after which earn it read them, `start-earn-between` | what a frame remembered for itself is no longer its own once another shares it: move the memory along with the list |
| Step 5, both reviews: the tick on the start page did not follow the game's tracking | `modernWindow.FollowTracking`, `start-tracking` | a new list of the same rows needs what the first list hears for them |
| Step 5, taint review: the latest achievements were read twice for one draw when there are fewer than the setting asks | read once (`StartPage.lua`) | none |
| Step 5, taint review: nothing says whether the ids of the game's latest achievements can be secret | nothing: today's Summary reads them the same way | none: no case seen |
| The amounts of money, code review: their short form at the start and the end of a comparison, and the other's, was not covered | `compare-statistics` | none: covered by the scenario now |
| The amounts of money, taint review: none | | |
| Step 3, taint review: a parent the game keeps secret would raise in `FindWindow` | nothing: only the addon's own frames are passed | none: no caller can |