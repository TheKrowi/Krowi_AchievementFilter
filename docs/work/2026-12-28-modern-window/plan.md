# Plan: The modern window on Retail, first small version
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- Step 1a, the old attempt out: `Gui/Collections/` deleted; `Gui/FilesModern.xml`, `.luarc.json`, `.claude/blizzard-api.allow`, `.claude/tools/Check-Repo.jobs`, `Check-Repo.ps1` (two rules' exemptions), `Check-Repo.ignore` (the setting's declaration), `.claude/tools/README.md`, `docs/backlog.md`, `docs/codebase-analysis.md` row 61.
- Step 1b, the shared list: a new core file without frames for what a list shows; `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua`, `AchievementsFrame/AchievementsFrameMixin.lua`, `Gui/Windows.lua`; `Filters.lua` and `Globals.lua` (points of a series); `AchievementButtonMixin.lua` and `TrackingSlots.lua` (tracking split from its drawing); `FilterButton.lua` and `Filters.lua` (faction filters once a session); the right-click menu's sections (their row); `Features/PopOut/` (`Open` loads Blizzard's part).
- Step 2, the empty window: `Features.lua` (a default per feature, a feature without a section), `Features/ModernWindow/`, `Krowi_AchievementFilter.toc` (its files for Retail alone), `Localization/`, `Tests/Features.lua`, the headless setups.
- Steps 3 and 4: `Features/ModernWindow/`, its scenarios.
- Step 5: `Features/ModernWindow/`, its scenarios, `Tests/Escape.lua`.

## Order of work
Each step is one pull request. A step that ships files merges after its game test; steps close together share one game round.
1. **1a** the old attempt out. **1b** the shared list: the recording of what today's window lists comes from the build before; then the scenarios for the points, the menu's row and the Pop Out, red first where they are a fault; then the move.
   Done on 2026-12-28 but for their game round: `results-file.lua -compare` equal in all 113 sections on both clients, every headless suite line equal but for the added scenarios., 4. the achievement list, 5. opening and switching.
3. The look, on a branch that does not merge, with its page of screenshots. The combat test on the same build.
4. After Krowi's choice: the chosen look, the full suites and matrix.

- decided: the feature's files load on Retail alone through the `.toc`, not through a client field in the registry, because then nothing of it exists on Mists and the registry's parts need no new case.
- decided: 1a before 1b and on its own, because it touches no file that loads.
- decided: the export of the new texts to CurseForge waits until the window is for players, because nobody can see them before.

## Risks
- **The registry changes,** so `Get-AffectedSuites.ps1` asks for the whole matrix in step 2. Step 2's change to it is kept to two fields.
- **Today's window changes in step 1b** though nothing is to be seen: `results-file.lua -compare` on both clients, every suite line equal, and the `window` suite's times.
- **The points of a series:** the headless model answers Blizzard's function with a number of its own, so the comparison there says nothing about it. Proven in the game, over every achievement of a series.
- **The first count in combat** can take too long for one frame: the combat test's first line.

## Proof
- Per step: its scenarios, `Check-Repo.ps1 -ChangedOnly -Luals`, `results-file.lua -compare` where today's window changes, `/code-review`, the `REVIEW.md` passes and `krowi:taint-reviewer`, then the suites `Get-AffectedSuites.ps1` prints, in the game.
- *Done when* 6: the combat test's six lines. A session does what the kit's own command check accepts, without changing that check; the rest goes to one short sitting.
- *Done when* 7: memory after login and the `window` suite's times, with the switch off, and on with the window closed.
- *Done when* 8: the times of the first opening, the largest category and an earn, in both windows.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|