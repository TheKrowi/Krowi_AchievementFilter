# Brief: The filters on the change signal
Asked by Krowi (maintainer). Source: step 3 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: draft

## What you want and why
A click in the filter menu writes the filter in one place, marks the counts there, and then each caller redraws the three frames itself, whether the window is open or not. A caller that forgets it leaves the window old, and a second window would not follow.

Wanted: one function writes a filter, and says so on the signal of step 2.

## Done when
1. **Same results.** The results file is equal before and after on both clients, and no sequence reads more. Evidence: `results-file.lua -compare`, `-numbers`.
2. **One writer.** Every choice in the filter menu goes through `addon.Filters:Set`, which writes it, marks the counts it changes and fires. No caller redraws. Evidence: `Check-Repo.dropped-layers`, the review.
3. **A closed window counts nothing,** for a filter click too; it shows the change when it opens. Evidence: `window` `filter-*-closed`, whose target is now met.
4. **The open window follows as fast as before:** 0.05 seconds after the last write of one click, once however many filters the click writes. Evidence: `window` `filter-*-shown`, the times in game.
5. **Another order draws the rows again and nothing else,** at once, and counts nothing. Evidence: `filters` `sort-pick-recounts-nothing`.
6. **No slower** in game: the times of a filter click and of opening the window are not above the spread of the build before.

## Decisions
Decided by the session:
- **Each kind has its own wait:** an earn a second, a filter 0.05 seconds (both as before), an order none.
- **"Order" is a kind of its own,** listened to by the achievement list only. Reverse Sort is one as well; it used to count every category again for nothing.
- **A redraw takes along what else waits:** the frames that missed anything are drawn in their order, so the achievement list is never drawn before the counts it reads. A wait that then ends finds nothing left to do.
- **Changing the filter profile** fires the same kind, and no longer asks whether the window is open.
- **Faction filters set at the window's load** are not a player's choice: they are written before anything is drawn, as before.
- **The filter button keeps its menu only.** Its `SetSelected` and `UpdateAchievementFrame` are gone.

Differences a player could notice: Reverse Sort answers faster.

## Rollout
1. One pull request into `main`, after the one of step 2 and its in-game runs on Retail and Mists. Not part of 108.2; the release stays Krowi's.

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