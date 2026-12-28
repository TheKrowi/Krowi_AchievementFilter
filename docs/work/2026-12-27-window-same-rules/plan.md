# Plan: Today's window behind the same rules as any later window
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- Step 0: `.claude/tools/headless/window-model.lua` (a second window on stand-ins of its own), `.claude/tools/headless/run-tests.lua` (the scenarios), `.claude/tools/README.md` or `Tests/README.md` for the suite's line.
- Step 1: `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua`, `AchievementsFrame/AchievementsFrameMixin.lua`, `AchievementsFrame/AchievementsFrameHeaderMixin.lua`, `SummaryFrame/SummaryFrameMixin.lua`, `Search/ResultsFrame/ResultsFrameMixin.lua`, `AchievementsObjectives/AchievementsObjectivesMixin.lua`, their callers, the changelog.
- Step 2: a new file for the window's state, the tab buttons, `Api/API.lua`, `Filters.lua`, the three frames, the row and category button, two features, the options, the tests' helper and the 13 readers.
- Steps 3 and 4: written when they start.

## Order of work
Each step is one branch on the step before it and one pull request. A step's pull request stays open until its game test has run.
1. **Step 0.** The second model window; one scenario per kind of state, each recorded as it is today and open against its target. Nothing of the addon changes.
2. **Step 1.** The border scenario first, red. Then one file at a time.
3. **Step 2.** The helper of the tests as a commit of its own, with every suite line unchanged. Then the table per window, then its readers, then the lint rule for the selection fields.
4. Steps 3 and 4 after these.

## Built
**Step 0** ([PR 591](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/591), merged): the `windows` suite, ten scenarios, all open. One recorded value differs from what was expected: with the other window clicked last, both show wrong rows, since opening the first's category folds the other's away. That one needs step 3 as well.

**Step 1** (its pull request waits for the game test):
- Two scenarios more, both red before the fix: `list-border`, the known fault, and `list-redraw`, a second fault of the same kind. Once the calendar's list was made, a row of the Summary's list that comes into view was no longer drawn anew.
- What the list, the Summary, the small list and the objectives keep is on their frame. The search results frame needed no state at all: its one caller always gives the query and the results.
- Proof: five scenarios closed; every line of the other suites and `results-file.lua` on both clients equal to `main`'s.
- To run in game, both clients: `merged`, `window`, `progress`, `earned`, and a look at the Summary's border: open the calendar, empty the latest list, fill it again.
- decided: `features` as well, because no suite in game draws the small list on purpose and that one opens the calendar.

## Risks
- **A scenario that is open because of the model.** The model puts one window on global names. The second window gets stand-ins of its own and never replaces a global, so what leaks is what the addon shares.
- **109.1.** `Tests/` ships in the zip and the release gate counts only runs newer than a suite's file. Nothing of steps 1 and 2 merges while 109.1 waits.

## Proof
- `results-file.lua -compare` between the build before and after each step, both clients: no difference.
- Every headless suite; every existing scenario line equal, apart from the ones a step means to change.
- Before-run in game: the full round of 109.1 on 27 December 2026 (Retail 12.1.7, Mists 5.5.4, 0 failed); `main` differs from that build only in the version and the changelog.
- In game per step: what `Get-AffectedSuites.ps1` prints, plus `window`, `earned`, `navigation`, `merged` for step 2.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Step 0, /code-review: `row-under-mouse` had no rows in its list and could never reach its target | PR 591; a control run with the other window doing nothing now reads "kept" | none: the control run is in the plan's proof for each new comparing scenario |
| Step 1, /code-review and `krowi:taint-reviewer`: nothing found | | none: nothing to learn |