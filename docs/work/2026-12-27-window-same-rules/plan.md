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