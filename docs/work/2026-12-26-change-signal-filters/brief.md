# Brief: The filters on the change signal
Asked by Krowi (maintainer). Source: step 3 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-26)

## What you want and why
A click in the filter menu writes the filter in one place, marks the counts there, and then each caller redraws the three frames itself, whether the window is open or not. A caller that forgets it leaves the window old, and a second window would not follow.

Wanted: one function writes a filter, and says so on the signal of step 2.

## Done when
1. **Same results.** The results file is equal before and after on both clients, and no sequence reads more. Evidence: `results-file.lua -compare`, `-numbers`.
2. **One writer.** Every choice in the filter menu goes through `addon.Filters:Set`, which writes it, marks the counts it changes and fires. No caller redraws. Evidence: `Check-Repo.dropped-layers`, the review.
3. **A closed window counts nothing,** for a filter click too; it shows the change when it opens. Evidence: `window` `filter-*-closed`, whose target is now met.
4. **The open window follows as fast as before:** 0.05 seconds after the first write of a click, once however many filters the click writes; a click within that time joins it. Evidence: `window` `filter-*-shown`, the times in game.
5. **Another order draws the rows again and nothing else,** at once while the list shows, and counts nothing; with the window closed when it opens. Evidence: `filters` `sort-pick-recounts-nothing`.
6. **No slower** in game: the times of a filter click and of opening the window with nothing changed are not above the spread of three runs of the build before, Retail and Mists. The first open after a click with the window closed now does the count that click did.

## Decisions
Decided by the session:
- **Each kind has its own wait:** an earn a second, a filter 0.05 seconds (both as before), an order none.
- **"Order" is a kind of its own,** listened to by the achievement list only. Reverse Sort is one as well; it used to count every category again for nothing.
- **A redraw takes along what else waits,** also when only the order changed: the frames that missed anything are drawn in their order, counts first, so the achievement list is never drawn before the counts it reads. A wait that then ends finds nothing left to do.
- **Changing the filter profile** is a filter change whatever differs: it marks every count itself and fires "Filters" once, without `Set`, which writes one filter.
- **Faction filters set at the window's load** are not a player's choice: they are written before anything is drawn, without `Set`, as before. Nothing else outside the menu writes a filter.
- **Picking what is already picked** writes, marks and fires like any other choice, as before. A choice writes filters or an order, never both.
- **A frame that is hidden while the window is open** is treated as in a closed window.
- **The filter button keeps its menu only.** Its `SetSelected` and `UpdateAchievementFrame` are gone.

Brief check: 2026-12-26, Sonnet, 39 cases, 3 conflicts, 11 gaps: answered in Done when 4, 5 and 6 and in *Decisions*. The menu holds no lists and no looks.

Differences a player could notice: Reverse Sort answers faster.

## Rollout
1. One pull request into `main`, after the one of step 2 and its in-game runs on Retail and Mists. Not part of 108.2 or 109.0; it ships with 109.1, and the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the menu's click runs the addon's code as before; no hook, no write on a Blizzard frame.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: nobody calls the filter button's two functions (searched 2026-12-26).
- Saved variables and migrations: the filters are written with the same function into the same tables.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.
- Combat's script time limit: the redraw after a click is the one there was.

### Rules nothing enforces
- "A filter is written through `Filters:Set`" is held by review: the lint cannot tell a filter table from another.

## Needs you
None.

## Out of scope
- Lists (watch, exclude, zones, search) and looks: steps 4 and 5.