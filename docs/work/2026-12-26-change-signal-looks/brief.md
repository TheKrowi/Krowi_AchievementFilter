# Brief: The looks on the change signal
Asked by Krowi (maintainer). Source: step 5 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: draft

## What you want and why
A setting of how an achievement row looks still redraws the window's frames by name, from the options and from two features, and the Summary and the achievement list each keep a mark of their own to draw again later. Those are the last ways around the signal.

Wanted: a look says on the signal that it changed, no code outside the window redraws its frames, and "did I miss something" is asked in one place.

## Done when
1. **Same results.** The results file is equal before and after on both clients. Evidence: `results-file.lua -compare`.
2. **The marks are gone:** `updateOnNextShow`, `updateAchievementsOnNextShow`, `UpdateAchievementsOnNextShow`. Evidence: `Check-Repo.dropped-layers`.
3. **Nobody outside the window redraws it.** Evidence: the new lint rule `window-refresh`, which fails on a planted call.
4. **A look shows** on the achievement list, on the Summary, and on either after it was closed or behind the other. Evidence: `window` `look-*`, `latest-*`.
5. **A look counts nothing.** Evidence: `window` `look-closed`; the reads in the results file.
6. **The merge threshold changes the achievement list too,** not only the categories. Evidence: `window` `threshold-*`.
7. **Every setting of the window still follows a profile switch, copy and reset.** Evidence: `settings` `profile-switch-window`, 29 of 29.
8. **No slower** in game: the rule of step 4's brief, for opening the window and earning.

## Decisions
Decided by the session:
- **"Looks"** is a row's icons, colors, header style and guide icon, how many achievements the Summary has, and the window's width, which the Summary's bars follow. It counts nothing.
- **Looks wait 0.05 s,** as filters do, so a settings profile that changes ten of them draws once.
- **"Blizzard"** is a kind of its own: Blizzard's own redraw of the achievement window, which the addon's list follows as before, at once and without counting.
- **The threshold of Merge Small Categories and the placeholders filter fire "Filters"** and count again: they change which category lists what.
- **The window's own code may redraw itself:** `Gui/` and `Api/API.lua`, where selecting a category or an achievement draws it. So may the tests.
- `Update` and `ForceUpdate` stay as they are: EllesmereUI hooks them.

Differences a player could notice:
- After a change of the merge threshold the achievement list follows at once; it stayed old, also after closing and opening the window.

## Rollout
One pull request into `main`, after the one of step 4 and its in-game runs on Retail and Mists. Not part of 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no new hook; the hook on Blizzard's `AchievementFrame_ForceUpdate` fires the signal instead of calling the redraw, in the same call.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: `KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow` is gone; to be searched for in the skins and Krowi's addons before the merge.
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.
- Combat's script time limit: no more work than before.

## Needs you
None.

## Out of scope
- Steps 6 to 8 of the plan.