# Brief: The login load stops at a watched or excluded achievement
Asked by Krowi (maintainer). Source: found while building docs/work/2026-12-25-facts-progress-results, step 4; in 108.1 too.
Status: done, signed (agent, 2026-12-26)

## What you want and why
The end of the login load fills the special lists one after the other. An error in one stops the rest, so a player with one excluded achievement can miss Uncategorized, Recently Added and Time Limited until the next login, and again then. Wanted in 108.2: the load reaches its end.

Three causes, all older than 108.1:
- With Show Excluded Category off, `addon.ExcludeAchievement` redraws the window also when the load asks it not to. The window's frames do not exist yet.
- With Show Sub Categories on, a watched or excluded achievement that is in no category has no tree to copy.
- The same missing frames give an error when a player watches or excludes from a chat link's menu before the window was opened.

## Done when
1. **The load reaches its end** with an achievement excluded and the category hidden, and with an achievement of no category watched or excluded while sub categories show. Evidence: `special` `load-excluded-hidden`, `load-watch-uncategorized-sub`, `load-excluded-uncategorized-sub`, which give an error before the fix; a login in game on Retail and Mists with the category off and an achievement excluded, the later lists filled and no Lua error.
   Taking one of them off its list leaves the others listed and saved. Evidence: `watch-mixed-*`, `excluded-mixed-*`, `watch-tab-off-drop`.
2. **Watching and excluding from a chat link work before the window was opened.** Evidence: `special` `never-opened-watch`, `never-opened-exclude`.
3. **Nothing else changes.** Evidence: every headless suite as before on both clients.

## Decisions
Decided by the session:
- **An achievement in no category sits directly under the list,** as Tracking Achievements already does.
- **Unwatching deletes no other saved watch.** Emptying the list used to delete every saved watch, though each unwatch already deletes its own; only Clear All deletes them all now. And a list counts as empty only when it has neither achievements nor sub categories left. Before, taking off the last achievement of a category deleted the saved watches of those in no category, and so did emptying the list of a tab that was switched off without a reload.
- **Without frames there is nothing to redraw:** the numbers are marked to count again, and the window reads the lists when it opens.
- **Only these three.** The other older defects found with them wait for step 4, which rewrites the same lines: the emptied list after Show Sub Categories, options changed before the window was opened, exclusions listed twice after a profile switch, the Summary's total after an exclusion, a watch or exclusion made while the cache is built listed twice, and the star that stays after Character Specific.

Brief check: not run; a bug fix of a few lines whose cases are the scenarios above.

Differences a player could notice: only the errors gone and the lists filled.

## Rollout
One pull request into `main`, part of 108.2 (released as 109.0). The release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no hook, no write on a Blizzard frame; fewer redraws than before.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: no function or table they read changes.
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate, combat's script time limit: none added.

## Needs you
None.

## Out of scope
- Protecting each list's load on its own, so one error costs one list.