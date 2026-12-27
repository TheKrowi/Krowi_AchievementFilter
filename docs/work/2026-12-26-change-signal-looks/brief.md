# Brief: The looks on the change signal
Asked by Krowi (maintainer). Source: step 5 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-26)

## What you want and why
A setting of how an achievement row looks still redraws the window's frames by name, from the options and from two features, and the Summary and the achievement list each keep a mark of their own to draw again later. Those are the last ways around the signal.

Wanted: a look says on the signal that it changed, no code outside the window redraws its frames, and "did I miss something" is asked in one place.

## Done when
1. **Same results.** The results file, which changes no setting this step gives a new effect, is equal before and after on both clients. Evidence: `results-file.lua -compare`.
2. **The marks are gone:** `updateOnNextShow`, `updateAchievementsOnNextShow`, `UpdateAchievementsOnNextShow`. Evidence: `Check-Repo.dropped-layers`.
3. **Nobody outside the window redraws it.** Evidence: the new lint rule `window-refresh`, which fails on a planted call.
4. **A look shows** on the rows in use of the achievement list, on the Summary, and on either after it was closed or behind the other. (A row out of use can keep an old look, as before: `docs/backlog.md`.) Evidence: `window` `look-*`, `latest-*`.
5. **A look counts nothing.** Evidence: `window` `look-closed`; the reads in the results file.
6. **The merge threshold changes the achievement list too,** not only the categories. Evidence: `window` `threshold-*`.
7. **Every setting of the window that followed before still follows a profile switch, copy and reset.** Evidence: `settings` `profile-switch-window`, 29 of 29.
8. **No slower** in game: the rule of step 4's brief, for opening the window and earning.

## Decisions
Decided by the session:
- **"Looks"** is a row's icons, colors, header style and guide icon. It counts nothing.
- **"Summary"** is what only the Summary shows: how many latest achievements it has, and the window's width, which its bars follow. The achievement list does not listen to it, because a redraw scrolls it to its top.
- **Both wait 0.05 s,** as filters do, so a settings profile that changes ten of them draws once.
- **The hook on Blizzard's `AchievementFrame_ForceUpdate` keeps redrawing the list itself:** it is the list's own code. Blizzard's code calls that function on no client today.
- **The Summary draws every row in view anew** at each draw, as it did before after the first change of a session. A row kept from before could otherwise show an old color or star.
- **The threshold of Merge Small Categories and the placeholders filter fire "Filters"** and count again: they change which category lists what.
- **The window's own code may redraw itself:** `Gui/` and `Api/API.lua`, where selecting a category or an achievement draws it. So may the tests.
- `Update` and `ForceUpdate` stay as they are, and a look still redraws through them: EllesmereUI hooks them.
- **`window-refresh` looks for a redraw written with a frame's name** (`KrowiAF_<X>Frame:Update` or `:ForceUpdate`). A call through a stored reference is left to the review.
- **Several kinds at once draw once.** The first redraw that comes brings each frame up to date with everything it missed, so an "Order" one takes a waiting look along. A closed or covered frame draws at its next show, one never opened at its first.
- **Merge Small Categories itself** fired "Filters" since step 3 and is unchanged, as is what is selected after categories merge.
- **An outside caller of the removed function** would be fixed first, or the function kept. None was found (*Areas of concern*).
- **How fast a look shows** has no measured limit: it is a click in the options, and the redraw is the same as before.
Brief check: 2026-12-26, Sonnet, 51 cases, 3 conflicts, 10 gaps: the wording of the results file, the combat line and the wait corrected; the gaps answered above.

Differences a player could notice:
- After a change of the merge threshold the achievement list follows after the 0.05 s of a filter; it stayed old, also after closing and opening the window. So does it after the placeholders filter of the advanced options, and an open Summary follows both.

## Rollout
One pull request into `main`, after the one of step 4 and its in-game runs on Retail and Mists. Not part of 108.2 or 109.0; it ships with 109.1, and the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no new hook, and no existing one changed.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: `KrowiAF_SummaryFrame:UpdateAchievementsOnNextShow` is gone. No addon installed on Retail or Mists and none of Krowi's repositories calls it (searched 2026-12-26). Krowi_Reminders reads `KrowiAF_AchievementsFrame.Text`, which stays.
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.
- Combat's script time limit: only a change of the merge threshold or of the placeholders filter does more, one redraw of the list, after a click in the options.

## Needs you
None.

## Out of scope
- Steps 6 to 8 of the plan.
- The two settings of the reward icon (`rewardPreview.showIcon`, `rewardPreview.maxIndividualIcons`) redraw from their own option only, so an open window keeps the old icons after a profile switch. It was so before.