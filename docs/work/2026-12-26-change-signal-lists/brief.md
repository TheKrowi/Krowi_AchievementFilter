# Brief: The lists on the change signal
Asked by Krowi (maintainer). Source: step 4 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-26)

## What you want and why
Watching or excluding an achievement, a layout option that makes one of those lists again, and the end of the login load each redraw the window's three frames themselves, from the data code, and count every category again. Forgetting one, or calling one before the window exists, gave old numbers or an error.

Wanted: these changes say on the signal of step 2 that a list changed, know no frame, and count again only what they change.

## Done when
1. **Same results.** The results file is equal before and after on both clients, except the lines named under *Differences*. No sequence of that file reads more. Evidence: `results-file.lua -compare`, `-numbers`.
2. **The data code names no frame to redraw.** `gui:RefreshView` and `gui:RefreshViewAfterPlayerLogin` are gone. Evidence: `Check-Repo.dropped-layers`.
3. **A closed window counts nothing,** for these changes too, and shows them when it opens. Evidence: `window` `*-closed`.
4. **A watch counts only the Watch List. An exclusion, an inclusion and an earn count only the categories that list the achievement,** Excluded among them before and after, and lists that do not know their achievements (Current Zone, Selected Zone, Search Results). Evidence: the reads in the results file; `window` `exclude-zone`, `earn-zone`, which fail when either is left out.
5. **An option that makes a list again shows the new list at once,** also when the window was never opened. Evidence: `window` `watch-tree-shown`; `special` `never-opened-*`, `excluded-profile-switch`.
6. **The login load does not need the window.** Evidence: `special` `load-excluded-hidden`.
7. **No slower** in game: watch, exclude, and opening the window with nothing changed stay, in each of two runs, at or below the slowest of three runs of `main` before step 1, Retail and Mists.

## Decisions
Decided by the session:
- **Two kinds:** "Lists" (a watch, an exclusion, a list made again, holidays that arrive late) and "Loaded" (the end of the login load, the Watch List loaded again for another owner). On "Loaded" the open tab starts over at its first category, as before; a window that is closed, or on one of Blizzard's tabs, keeps the category it had and shows the new numbers when it opens. The Watch List loaded again counts only itself, the end of the login load everything.
- **Both redraw at once,** without a wait: a click on a row expects its star, and watching puts the scroll position back right after the redraw.
- **Whoever changes many at once fires once.** Loading a list fires nothing per achievement.
- **Hidden is closed.** A frame that is not visible (the window closed, Blizzard's tab, the list behind the Summary) counts and draws nothing until it shows; late holidays too.
- **A selected category that goes** (Excluded hidden, a sub category dropped) gives way to the first one of the tab, as before.
- **During the login load** a watch or an exclusion is saved only, and an option says it shows once loaded; the end of the load makes the lists. As before.
- **A change of nothing** (Clear All on an empty list) fires like any other.
- **Reset, load, one redraw** for each layout option. They ran in the order reset, redraw, load, so the open window showed the emptied list.
- **A settings profile switch makes the lists again whether the window was opened or not.** Excluded is emptied first, as the other two were. It redraws once per list, three times, as before, and keeps the selected category.
- **Late holidays count everything again:** their achievements read otherwise in every category.
- **Selected Zone and Search Results** keep selecting their category after they are filled, which opens the window and draws it; a signal would draw twice. They are window code, and name the frames.

Brief check: 2026-12-26, Sonnet, 48 cases, 3 conflicts, 14 gaps: answered in Done when 1, 4 and 7 and in *Decisions*.

Differences a player could notice:
- The end of the login load stopping at an excluded achievement went ahead in docs/work/2026-12-26-login-lists-stop (in 109.0).
- A watch or an exclusion made after the special categories exist but before they are filled is saved and shows once loaded, instead of being listed twice. Include all then says to try again, as in the seconds before.
- With Character Specific on, an account-wide watch no longer leaves its star on the row.
- A window opened during the login load gets the points of its header once the load is done, on whichever tab.
- Show Sub Categories, and hiding Excluded, take effect at once, also before the window was opened.
- Excluded no longer lists each achievement twice after a settings profile switch.
- The Summary's total follows an exclusion made on the Summary (the one line that differs in the results file, Classic `exclude`: 478 before, 477 now, which is the sum of its bars).
- Watching and excluding answer faster.

## Rollout
1. One pull request into `main`, after the one of step 3 and its in-game runs on Retail and Mists. Its own check in game: an earn, a filter, a filter profile, a search and a tab switch, with the window open and closed. Not part of 108.2 or 109.0; it ships with 109.1, and the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none. Include All and Clear All empty what they emptied before, after the same question.
- Taint and secret values: no hook, no write on a Blizzard frame. The start over after a load calls Blizzard's `AchievementFrame_ShowSubFrame` as before, now only while the addon's list is visible.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: nobody calls the two removed functions (searched 2026-12-26). `Update` and `ForceUpdate`, which EllesmereUI hooks, are still what redraws.
- Saved variables and migrations: the same writes; none new.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.
- Combat's script time limit: less work in each click.

### Rules nothing enforces
- "Whoever changes a list marks its counts and fires" (Selected Zone and Search Results excepted, see *Decisions*) is held by the `window` and `special` scenarios of each list, and by review for a new one.

## Needs you
None.

## Out of scope
- Looks (icons, header style, the Summary's number of rows): step 5.
- Whether excluding keeps the scroll position, as watching does.