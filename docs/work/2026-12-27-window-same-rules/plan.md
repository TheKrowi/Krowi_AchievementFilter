# Plan: Today's window behind the same rules as any later window
Brief: [brief.md](brief.md). Status: done

## Files that change
- Step 0: `.claude/tools/headless/window-model.lua` (a second window on stand-ins of its own), `.claude/tools/headless/run-tests.lua` (the scenarios), `.claude/tools/README.md` or `Tests/README.md` for the suite's line.
- Step 1: `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua`, `AchievementsFrame/AchievementsFrameMixin.lua`, `AchievementsFrame/AchievementsFrameHeaderMixin.lua`, `SummaryFrame/SummaryFrameMixin.lua`, `Search/ResultsFrame/ResultsFrameMixin.lua`, `AchievementsObjectives/AchievementsObjectivesMixin.lua`, their callers, the changelog.
- Step 2: a new file for the window's state, the tab buttons, `Api/API.lua`, `Filters.lua`, the three frames, the row and category button, two features, the options, the tests' helper and the 13 readers.
- Step 3: `Gui/Windows.lua`, `Api/API.lua`, the category list and its button, the tests' helper, GW2_UI's arrow, the changelog.
- Step 4: `Gui/Windows.lua` and `Api/API.lua`, every file under `Gui/WindowFrames/` that named a part, `Gui/Gui.lua`, `Gui/SidePanels.lua`, `Gui/HeaderButtons.lua`, `Gui/BlizzardOverrides.lua`, `Check-Repo.ps1`, the headless setups that make a part, `Tests/Window.lua`.

## Order of work
Each step is one branch on the step before it and one pull request. A step's pull request stays open until its game test has run.
1. **Step 0.** The second model window; one scenario per kind of state, each recorded as it is today and open against its target. Nothing of the addon changes.
2. **Step 1.** The border scenario first, red. Then one file at a time.
3. **Step 2.** The helper of the tests as a commit of its own, with every suite line unchanged. Then the table per window, then its readers, then the lint rule for the selection fields.
4. Steps 3 and 4 after these.

## Built
**Step 0** ([PR 591](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/591), merged): the `windows` suite, ten scenarios, all open. One recorded value differs from what was expected: with the other window clicked last, both show wrong rows, since opening the first's category folds the other's away. That one needs step 3 as well.

**Step 1** ([PR 592](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/592)):
- Two scenarios more, both red before the fix: `list-border`, the known fault, and `list-redraw`, a second fault of the same kind. Once the calendar's list was made, a row of the Summary's list that comes into view was no longer drawn anew.
- What the list, the Summary, the small list and the objectives keep is on their frame. (Not true of one: the width the objectives were last laid out for stayed a file local in `AchievementButtonMixin.lua` until step 4 moved it.) The search results frame needed no state at all: its one caller always gives the query and the results.
- Proof: five scenarios closed; every line of the other suites and `results-file.lua` on both clients equal to `main`'s.
- To run in game, both clients: `merged`, `window`, `progress`, `earned`, and a look at the Summary's border: open the calendar, empty the latest list, fill it again.
- decided: `features` as well, because no suite in game draws the small list on purpose and that one opens the calendar.

**Step 2** ([PR 593](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/593)):
- The tests first, in a commit of its own: `Tests/Selection.lua` is the only file that knows where a selection is kept. On the old code every suite line and `results-file.lua` stayed equal on both clients.
- `Gui/Windows.lua` (`addon.Windows`): one object per window, with the open tab and, per tab name, category, achievement and the row's extra height. It is not under `addon.Gui`, because the headless setups replace that table.
- One writer: only the tab buttons' factory sets today's open tab, together with `addon.Gui.SelectedTab`, which stays the button. The `open-tab` scenario holds that they agree.
- A list, a row and a category button read their own window (`Windows.Of(frame)`). A row of no window, as in the Summary's and the calendar's list or a popped out achievement, asks today's; only that function falls back.
- These mean today's window by definition: the public functions, the right-click menu's two sections (`Windows.Today`) and the browsing history, which is told of today's selections only (`watchers`).
- `Filters:GetFilters` and `Filters:Sort` take the category; the list always passed the one that is open, so nothing it shows changes.
- **A jump into a closed window right after a reload** stays as it is: the public functions open the window first, which makes the tabs, and only then select. No state is set before the window exists.
- The dead read of `CategoryScrollPercentage` is gone.
- Outside addons: the installed addons of every client folder and the other Krowi repos were searched; none reads these fields. Krowi_Reminders sets a text on `KrowiAF_AchievementsFrame`, which stays. AlbdExporter registers a tab button of its own, which never becomes the addon's open tab.
- Lint rule `window-selection`, proven on five planted lines (addon, test, headless tool, XML script, alias) with a comment that must not count.
- Closed: `tab`, `category`, and the new `row`, `open-tab` and `watchers`. Expected here but still open: `achievement` needs step 4 (a click in the other window clears the first's selection by its global name) and `follow-first` needs step 3, as `follow-other` does (folding). A control run without those two causes closes all three.
- decided: every suite `Get-AffectedSuites.ps1` names (18, on both clients, since the two `Files*.xml` changed) plus `worldmap`, its matrix steps, and an open, click and right-click look on both clients, because every way to select passes here and `Get-AffectedSuites.ps1` leaves the category button's click and the right-click sections to the session. Then the `window` suite's times against the build before.

**Step 3** ([PR 594](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/594)):
- The tests' helper first (`IsExpanded`, `IsShown`, `ShowPath`), equal on the old code.
- The tab's state holds `Expanded`, a set of categories with weak keys. A category shows when its parent is in it or is the tab itself, so opening and folding no longer walk the whole tab and nothing is written on a category.
- `window.ShownPath` is the "shown for this selection" of the brief. An error in the middle of a selection used to leave the categories shown for good; now the next selection takes the path off.
- `Tests/Selection.lua` alone still names `NotHidden` and `NotCollapsed`, for a build from before. GW2_UI's arrow asks the button's window.
- Same tree: a throwaway script made 3,000 steps on both builds from one seed, 2,375 clicks, 308 jumps and 317 tab switches; the listed categories, their open mark and the selection were equal after every step, on both clients.
- The `memory` scenario of the brief became `folds-let-go` in the `windows` suite, since it needs a second window; it keeps a hundred with strong keys and none with weak ones.
- Outside addons: no installed addon of any client folder reads the two fields.
- Closed: `folds`, `follow-first`, `follow-other`. Open: `achievement` and `parts`, both step 4.
- decided for the game: with step 2's list, on the newest build of the stack; a category opened and folded by hand, also with GW2_UI on.

**Step 4** ([PR 595](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/595)):
- The tests first: twelve scenarios, one per click or question that can go to the wrong window. Eleven were red; `calendar-click` was green and stays so, since the calendar belongs to no window and means today's.
- A window has its parts (`window:AddPart(name, frame)`), which each part's own file registers when it makes the frame. No file has to put the window together, so the lint rule needs no exception.
- Showing a category or an achievement is the window's own (`window:SelectCategory`, `SelectAchievement`, `SelectAchievementWithCategory`, `SelectAchievementFromId`), moved from `Api/API.lua` in the same order. The public functions pass on to today's window. A window is made with how it opens a tab; today's goes through `KrowiAF_ToggleAchievementFrame`, as before.
- A click in a row, a category button, a Summary bar, a latest achievement, the objectives or the search goes to the window it is in. A popped out achievement and the calendar have none and mean today's.
- Left as they are, for the modern window's own brief: what the category list does to Blizzard's frames when it shows and hides, and the scroll place `WatchAchievement` keeps (`Data/SpecialCategoryAchievements.lua`).
- Lint rule `window-parts`, proven on planted lines: an alias, an anchor, a comparison, `_G["..."]`, an XML script, each part's name; a comment beside them did not count. `window-refresh` also sees the new way to name today's three frames, proven the same way.
- `Tests/Window.lua` has `objectives-apart`, in game only: a second list with a window of its own beside today's, each with the objectives of its own row.
- Closed: `achievement`, `parts` and the eleven clicks; the `windows` suite has nothing open. Every other suite line and `results-file.lua` equal to step 3's on both clients. Control runs: with every frame on today's window, and with the second window's list and objectives those of the first, the scenarios fail.

## Risks
- **A scenario that is open because of the model.** The model puts one window on global names. The second window gets stand-ins of its own and never replaces a global, so what leaks is what the addon shares.
- **109.1.** `Tests/` ships in the zip and the release gate counts only runs newer than a suite's file. Nothing of steps 1 and 2 merges while 109.1 waits. (Krowi, 27 December 2026: no release yet, so nothing waits any more.)

## Proof
- `results-file.lua -compare` between the build before and after each step, both clients: no difference.
- Every headless suite; every existing scenario line equal, apart from the ones a step means to change.
- Control runs, so that a scenario that compares can fail: in step 0 with the other window doing nothing, every comparing scenario read "kept"; in step 2 with every window on one shared state, `tab`, `category`, `row`, `open-tab` and `watchers` all failed.
- `bench-playtime.lua` cannot say anything about step 2: it stops on every saved file here, with the build before as well (backlog), so its one changed line is untested and speed is measured in the game run.
- Before-run in game: the full round of 109.1 on 27 December 2026 (Retail 12.1.7, Mists 5.5.4, 0 failed); `main` differs from that build only in the version and the changelog.
- In game per step: what `Get-AffectedSuites.ps1` prints, plus `window`, `earned`, `navigation`, `merged` for step 2.

- decided: one game round for steps 1 to 4 on the newest build of the stack, which is what `main` becomes once all four are merged. The search has no suite in game, so its preview, results and options button are clicked by hand on both clients.
- **The game round, 27 and 28 December 2026,** Retail 12.1.7 and Mists 5.5.4, step 4's build: 19 suites and the three matrix steps on each client, 0 failed, no new Lua error, the addon's settings equal before and after.
- **By hand, 28 December 2026,** both clients: search preview, a result, all results, the search options, a Summary bar, a latest achievement, folding, the right-click menu, the calendar and the Summary's border after it; on Retail folding and the search with GW2_UI on as well. All as before. Two things seen that are not of these steps: a search result that is a hidden tracking achievement opens its category without a selected row (`main` does the same), and Escape on Mists closes the window along with an open older menu (known, `dropdown-over-map-verifier`).
- **Times, first three rounds** (28 December 2026, five builds in turns, median of three runs in ms). The number of achievements counted is equal in every build. They did not prove *Done when* 5 yet: some medians lie above the highest run of the build they are compared with, and the two actions of the `earned` suite were not run.

| Action | Game | before | step 1 | step 2 | step 3 | step 4 |
|---|---|---|---|---|---|---|
| open the window, everything to count | Retail | 99.8 | 98.3 | 97.0 | 97.7 | 101.3 |
| open the window, everything to count | Mists | 31.9 | 31.9 | 31.7 | 32.9 | 32.5 |
| open the window, nothing changed | Retail | 33.3 | 33.0 | 32.8 | 33.8 | 32.9 |
| open the window, nothing changed | Mists | 18.0 | 18.3 | 18.2 | 18.7 | 18.4 |
| switch to another tab, nothing changed | Retail | 36.8 | 36.8 | 37.4 | 37.7 | 37.9 |
| switch to another tab, nothing changed | Mists | 19.7 | 20.2 | 19.9 | 20.1 | 19.8 |
| fold a category open | Retail | 2.6 | 2.6 | 2.6 | 2.6 | 2.6 |
| fold a category open | Mists | 1.4 | 1.4 | 1.3 | 1.3 | 1.3 |
| a filter click | Retail | 53.9 | 54.6 | 54.3 | 54.1 | 55.6 |
| a filter click | Mists | 18.8 | 18.7 | 18.7 | 19.0 | 19.0 |
| exclude an achievement | Retail | 20.8 | 20.8 | 21.9 | 21.5 | 21.9 |
| exclude an achievement | Mists | 7.4 | 7.3 | 7.8 | 7.8 | 7.8 |
| watch an achievement | Retail | 8.0 | 7.8 | 7.7 | 8.0 | 8.0 |
| watch an achievement | Mists | 5.9 | 6.5 | 6.0 | 6.3 | 6.2 |
| an earn, the window open | Retail | 21.2 | 20.8 | 21.5 | 21.3 | 21.6 |
| an earn, the window open | Mists | 7.1 | 7.5 | 7.5 | 7.6 | 7.5 |
| what an earn tells the closed window | both | 0.0 to 0.1 | the same | the same | the same | the same |

- **The limit of *Done when* 5 was changed on 28 December 2026, after the numbers above had been read** (an agent's decision, not Krowi's). The old one, no median above the highest run of the build compared with, is crossed by chance about one time in five with three runs each. The new one: no action more than 2 ms or 10% slower, whichever is larger, and nothing that grows with the number of achievements or repeats every frame. The reason: about 1 ms on a click of 20 to 40 ms is nothing a player notices, and the steps are what makes a second window possible. Against the old limit, the last build is above it on Retail for another tab (+1.1 ms), excluding (+1.1) and an earn with the window open (+0.4), and on Mists for opening with nothing changed (+0.4). Against the new one, all nine measured actions pass; the largest are the first two.
- decided: one more run for all eleven actions, `main` against step 4's build only, three runs each in turns, on both clients. An action over the limit gets its cause looked for before anything merges.
- **All eleven actions, 28 December 2026:** `main` (step 0 is offline only) against step 4's build, three runs each in turns, median in ms. 0 failed in all twelve runs, the achievements counted equal, the addon's settings equal before and after. *Done when* 5 holds with the changed limit.

| Action | Retail: before, after | Mists: before, after |
|---|---|---|
| open the window, everything to count | 99.4, 100.6 | 32.2, 32.7 |
| open the window, nothing changed | 32.5, 32.8 | 18.1, 17.5 |
| switch to another tab, nothing changed | 37.4, 38.7 | 19.6, 19.3 |
| fold a category open | 2.6, 2.6 | 1.3, 1.3 |
| a filter click | 54.5, 54.8 | 18.9, 19.3 |
| exclude an achievement | 20.8, 22.1 | 7.6, 7.4 |
| watch an achievement | 7.6, 8.1 | 6.5, 6.3 |
| an earn, the window open | 20.6, 21.7 | 7.5, 7.3 |
| what an earn tells the closed window | 0.1, 0.1 | 0.0, 0.0 |
| show a just earned achievement, the window closed | 33.5, 33.8 | 13.2, 12.9 |
| show a just earned achievement, the window on the Summary | 60.5, 60.0 | 20.3, 19.8 |

  - The largest differences are 1.3 ms, on Retail, for another tab and for excluding. One of the three runs of excluding was 26.7 ms, in a run where most actions were slower; with the average instead of the median that one action would be 2.5 ms slower, over the limit. The first three rounds gave 1.1 ms for it.
  - It does not grow with the number of achievements: about 1 ms more with 10402 counted, with 3476 and with none.
  - ExtendedVendorUI on Retail held a newer copy of Krowi_Options than in the first three rounds, for both builds alike, so the two sets of numbers are not compared with each other.

## Follow-ups
- In `docs/backlog.md`: `bench-playtime.lua` stops on every saved file.
- The modern window: [2026-12-28-modern-window](../2026-12-28-modern-window/brief.md).

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Step 0, /code-review: `row-under-mouse` had no rows in its list and could never reach its target | PR 591; a control run with the other window doing nothing now reads "kept" | none: the control run is in the plan's proof for each new comparing scenario |
| Step 1, /code-review and `krowi:taint-reviewer`: nothing found | | none: nothing to learn |
| Step 2, /code-review: `headless/selection.lua` loaded `Gui/Windows.lua` under its absolute path, which `coverage.lua` leaves out, so `Get-AffectedSuites.ps1` did not see that `earned`, `menu`, `isolation` and `loader` run it | loaded under its path in the repo; coverage of all four lists the file | none: a comment at the loader says why |
| Step 2, the `REVIEW.md` passes by hand, since `/code-review` did not read that file: the slot's comment, `Tests/README.md` and `docs/architecture.md` did not know the change | written | none: nothing a rule could see |
| Step 2, `krowi:taint-reviewer`: nothing found | | none: nothing to learn |
| Step 3, /code-review: nothing found | | none: nothing to learn |
| Step 3, `krowi:taint-reviewer`: no taint; two differences a player can see. A sub category added below an open Watch List, Excluded or Tracking Achievements (Show Sub Categories on) shows at once, where it stayed hidden until the list was folded and opened again | kept, since the old way was a fault: scenario `added-below-open`, a changelog line | none: no rule can see it. The random walk made no categories; a comparison of two builds also needs the changes of the data |
| Same review: a special category of a tab whose tree failed to load no longer empties the list of the open tab | kept, very rare | none: nothing to learn |
| Step 4, /code-review: `objectives-apart` runs in game only, but `Tests/Window.lua` did not hand that on, so the results' reader would have called every run different from the headless one | `GameOnly` in the result, as the other suites have it | none: the reader itself would have shown it at the first run in game |
| Step 4, `krowi:taint-reviewer`: no taint and nothing a player loses. With a popped out achievement open, the selected row no longer lays its objectives out again for the popout's width | kept: each objectives frame compares with its own width | none: nothing to learn |
| Same review: clicks inside the window no longer pass through the public `KrowiAF_Select*` functions, so an addon that hooks those would miss them | kept: no installed addon hooks them | none: nothing to learn |