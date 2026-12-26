# Plan: The login load stops at a watched or excluded achievement
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/SpecialCategoryAchievements.lua`: a list counts as emptied only when nothing is left; the two tree functions stay on the root without a category; excluding redraws only when asked; watching only with frames.
- `Gui/Gui.lua`: `RefreshView` marks and returns without frames.
- `Tests/SpecialCategories.lua`, `.claude/tools/headless/run-tests.lua`: ten scenarios, boots without the frames.
- `_Packaging/Changelog.md`: four lines under 108.2.

## Order of work
1. Scenarios first: all five gave an error on `main`'s code, on both clients.
2. The fix; all five meet their target.
3. Review, pull request, merge.
4. In game with the 108.2 build: the whole round, and a login with the category off and an achievement excluded.

decided: no suite besides `special`, `window` and `earned`, because nothing was left to the session.

## Risks
- **Saved watches deleted.** The Watch List deleted its saved watches when it was emptied, so unwatching no longer does that at all: only Clear All, after its question. Held by the `*-mixed-*` and `watch-tab-off-drop` scenarios.

## Proof
- Headless, Retail and Classic: `special` 53 passed, 0 failed; before the fix 5 failed, each with its error. The other suites as before.
- **In the game, 2026-12-26,** with the build numbered 108.2 (released as 109.0):
  - The login, Show Excluded Category off and one achievement excluded. Retail before the fix: the error at `Gui/Gui.lua:448`, Time Limited and Recently Added empty. With the fix: no error, 610 and 600 listed. Mists: no error with or without the fix, Time Limited 215 both times; why the error does not show there was not found.
  - Every suite and the whole matrix on Retail 12.1.7 (matrix 4573 passed) and Mists 5.5.4 (4322 passed), 0 failed.
- **Released as 109.0 on the 108.2 results.** The number changed after the round, and the release gate counts only runs of the version being released. Krowi, 2026-12-26: "skip the rerun as 109 is just a renumbering. We consider 108.2 identical to 109, so no new tests are needed." An exception for this release only; the gate is unchanged.
  - The two zips hold the same 640 files, byte for byte, except `Krowi_AchievementFilter.toc` and `Options/Window/Changelog.lua`; in both only the version line differs.
  - The preflight for 109.0 failed on 46 points, all "no run found" for a suite or the matrix; the same 46 were green for 108.2, and every other point passed.

## Review findings
| Finding | Severity | Resolution | Lesson |
|---|---|---|---|
| An achievement in no category now sits beside the sub categories, and unwatching it deleted every other saved watch | High | `IsEmptied` asks for neither achievements nor sub categories; four `*-mixed-*` scenarios, one of which failed on `main` too | `Tests/SpecialCategories.lua` a list scenario holds two achievements and takes one off |
| Unwatching deleted every saved watch when one tab's list was emptied (that tab switched off without a reload); older than this work | Medium | The deletion is gone from unwatching: each unwatch deletes its own; `watch-tab-off-drop` | `Tests/SpecialCategories.lua` the tabs do not always hold the same list |
| Including the last categorized achievement hid the uncategorized ones from Excluded | Medium | The same test | `Tests/SpecialCategories.lua` as above |

## Follow-ups
None. The older defects found with this one are in step 4 of docs/work/2026-12-25-facts-progress-results.