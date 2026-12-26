# Plan: The login load stops at a watched or excluded achievement
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/SpecialCategoryAchievements.lua`: the two tree functions stay on the root without a category; excluding redraws only when asked; watching only with frames.
- `Gui/Gui.lua`: `RefreshView` marks and returns without frames.
- `Tests/SpecialCategories.lua`, `.claude/tools/headless/run-tests.lua`: five scenarios, boots without the frames.
- `_Packaging/Changelog.md`: three lines under 108.2.

## Order of work
1. Scenarios first: all five gave an error on `main`'s code, on both clients.
2. The fix; all five meet their target.
3. Review, pull request, merge.
4. In game with the 108.2 build: the whole round, and a login with the category off and an achievement excluded.

decided: no suite besides `special`, `window` and `earned`, because nothing was left to the session.

## Proof
- Headless, Retail and Classic: `special` 48 passed, 0 failed; before the fix 5 failed, each with its error. The other suites as before.
- **In the game.** With the 108.2 build, after the merge: see *Follow-ups*.

## Review findings
| Finding | Severity | Resolution | Lesson |
|---|---|---|---|

## Follow-ups
- The in-game round of 108.2, before that release: every suite and the login itself, on Retail and Mists. The release gate holds the release until the suites are green.