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
   Done on 2026-12-28 but for their game round: `results-file.lua -compare` equal in all 113 sections on both clients, every headless suite line equal but for the added scenarios.
2. In this order, each a pull request of its own: 2. the empty window, 3. its categories, 4. the achievement list, 5. opening and switching.
3. The look, on a branch that does not merge, with its page of screenshots. The combat test on the same build.
4. After Krowi's choice: the chosen look, the full suites and matrix.

- decided: the feature's files load on Retail alone through the `.toc`, not through a client field in the registry, because then nothing of it exists on Mists and the registry's parts need no new case.
- decided: 1a before 1b and on its own, because it touches no file that loads.
- decided: the new texts go to CurseForge before the next release's import, not at the merge: an English text CurseForge lacks holds back every import of its namespace.
- decided: the minimap icon's Ctrl click comes with step 2, not 5, because without it nobody can open the empty window to test it.
- decided: the frame does not join the `MovableFrames` slot: that acts only once Blizzard's achievement window has loaded, which this window must not need. It reads *Make windows movable* at each opening.
- decided: the category list takes today's list's own functions for folding and selecting (`KrowiAF_CategoriesFrameMixin`) and draws rows of its own; a window says with `HidesSummary` that its lists have no Summary, so nothing below one is counted for it.
- decided: a change redraws the category list where it was scrolled to, where today's goes back to its top.
- decided: the achievement list keeps its selection itself, without Blizzard's selection behaviour: rows have one height, so nothing has to grow. An achievement that is no longer listed is let go, whatever took it out.
- decided: the mark for *no longer obtainable* stands on rows not shown as earned only, at the place of the date.
- decided: the round button of the event timeline is a function of the header row now (`HeaderButtons.NewRound`), since a feature may not name another and both windows need one.
- decided: the button in today's window never closes the modern one, it goes to what is selected here; the icon's click opens and closes.
- decided: the reviews of steps 3 to 5 run once over the three together, since each is of little use without the next.
- decided: the `modern` suite is no part of the release gate's own list while the feature is off by default; the matrix runs it with every feature on.

- decided: the whole matrix for steps 1a to 5 together, because the change reaches nearly every suite.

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

Results:
- 2026-12-28, the matrix on step 5's build: Retail 12.1.7 5795 passed, 0 failed; Mists 5.5.4 5063 passed, 0 failed; no error of the addon in BugGrabber on either. Again on main after the last merge (`abe7f9e8`), with the same numbers and no error.
- 2026-12-28, the `window` and `earned` suites' times, `main` against step 5's build with the switch off, three runs each in turn, medians: at most 1.2 ms more on Retail (`earn-select-closed`, 33.1 to 34.3), at most 0.3 ms on Mists. Within the limit.
- 2026-12-28, memory after login on Retail, two runs each, switch off: 66603 and 66632 KB on `main`, 66828 and 66840 KB on step 5's build. **A deviation from *Done when* 7:** about 0.2 MB more, where the runs differ by 50 KB at most. It is the size of the new code, which the client holds whether it runs or not: about 100 KB of scenarios, about 60 KB of the window, the rest small. It does not grow with the achievements or with time. With every feature on, the difference is the same.
- 2026-12-28, today's window's times with the switch on and the modern window opened and closed first: no slower than with it off.
- 2026-12-28, the combat test on Retail, on the look branch's build (step 5 with the look switches), with a training dummy toy. In combat, with nothing blocked, no error and `Blizzard_AchievementUI` not loaded: line 1 passed (the first opening after a fresh login 71 ms; 87 and 72 ms out of combat), line 3 passed. Line 2 and the first pass of line 6 worked out of combat only (the largest category 28 ms with the clicks around it, the menu 4 ms); the bags did not show in the picture, since the B key opens the group finder there. The client lost its connection before the rest.
- 2026-12-28, the rest of the combat test, the same build and place: **every line passed in combat.** Line 2: the largest category with the clicks around it 23 to 28 ms, the menu 3 to 6 ms, tracking on and off. Line 5: combat started and ended with the window open, the frame never protected. Line 6: ability, target, bags, map and game menu, before today's window was opened and after it. Line 4: today's window opened from the button in combat (111 ms), switched both ways, two Escapes took one window each. No `ADDON_ACTION_BLOCKED`, no error.
- 2026-12-28, the same, one thing seen: the first right-click menu in combat prints "Interface action failed because of an AddOn", once a session. It is Blizzard's: a menu with a title marks it for the gamepad (`MenuTemplates.CreateTitle`, `SmartNavigation_MarkFrameIgnored`), which refuses every addon's menu in combat. Today's window prints it from the same place; the menu works.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| 2, a second reader before the tests: the list of names only Blizzard's window has missed every `$parent` name and held four the game has before the load, so a wrong read could pass | step 2, `modern-model.lua` | `modern` counts every way to load it and refuses every `AchievementFrame*` read; broken on purpose three ways, each seen to fail |
| 2, `/code-review`: the first place took the width today's window has at that moment, which is 50 less until one of the addon's tabs is open, so the two could overlap | step 2, `Frame.lua` | `first-place-narrow-today`, red before the fix |
| 2, taint review: `not-movable` in the game would have rebuilt how today's window moves | step 2, `Tests/Modern.lua` | none: headless only now, and nothing in the shipped code was found |
| 2, the same: a drag's end calls `SetUserPlaced`, which the game refuses on a frame that does not move | step 2, `Frame.lua` | `not-movable`; the model refuses it too |
| 3 to 5, `/code-review`: switching chose the last earned step of a series in place of the one selected, which a category that lists every step, such as the Watch List, may not even have | step 5, `Switching.lua` | `switch-series-step`, red before the fix |
| 3 to 5, the same: after switching back, Escape closes the window behind the one in front | not changed | none: decided in the brief, Escape takes the window opened last first, whichever was clicked last |
| 3 to 5, taint review: tracking from a modern row runs the objective tracker tainted, as from today's | the brief: *Areas of concern*, and the order of the combat test | none: the game sends its event inside the call, so there is nothing to test but that the click works |
| 3 to 5, the same: the switch buttons took over Blizzard's own tooltip | step 5, `Switching.lua`, the addon's own tooltip | none: `.claude/rules/taint.md` has the rule on refreshing Blizzard's frames, and the case is rare |
| 4, the first pictures: a description of two lines ran over the name, and lost its second line in other rows, because the texts were also held at the row's middle | step 5's branch, `Achievements.lua`; rows 52 high | `achievement-row-fits`, red in the game before the fix; only the game measures a text |
| 3 to 5, the `REVIEW.md` pass: the achievement list's small tables were weak by key while each holds its key, so none was ever freed, the achievements of an earlier data load included | step 5's branch, `Achievements.lua`: weak by value | none: Lua 5.1 frees such a pair only when the value is the weak side; what a run shows of it is a few KB |