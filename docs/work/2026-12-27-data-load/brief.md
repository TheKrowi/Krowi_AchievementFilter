# Brief: The data load without a long frame
Asked by Krowi (maintainer). Source: step 9 of docs/work/2026-12-25-facts-progress-results.
Status: draft. Nothing is built until Krowi says so.

## What you want and why
After every login and `/reload` the addon builds its data in small pieces, half a frame at a time. The last piece is not small: on Retail everything after the walk over the achievements runs in one frame of about 98 ms, twelve times what a frame may take. The player sees a hitch.

Wanted: no frame of the load takes much more than its share, and the data is ready no later than now. The set of achievements found stays exactly the same.

## What was measured
27 December 2026, main `32d5b707` with timers, `targetFPS` 60 (8.3 ms of work a frame), one character per game. The first value is a login, the second the middle of the reloads.

| Part | Retail 12.1.7 | Mists 5.5.4 |
|---|---|---|
| Walk: ids the game knows | 119 / 112 ms (14,290 ids) | 104 / 105 ms (3,998 ids) |
| Walk: ids it does not know | 42 / 42 ms (70,175 ids) | 52 / 51 ms (79,382 ids) |
| The same without the timer itself | about 33 ms | about 41 ms |
| Pauses to the next frame during the walk | 23 | 22 |
| The step after the walk, one frame | 45 / 98 ms | 20 / 19 ms |
| Whole load, from login to done | 10.8 s / 1.76 s | 0.84 s / 0.56 s |
| Reading the criteria twice ([#569](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/569)), Retail 108.2 | about 2 ms | not measured |

What this says:
- **The step after the walk is the one to fix first.** It is the only part outside the budget by its design.
- **Skipping the unknown ids gains little:** 33 to 41 ms of work, about five frames of the walk. It is also the only idea that can lose something: an achievement the data files do not list yet is found only because the walk asks for its id.
- **Most of the whole load is waiting,** not work: the pieces run one per frame, and frames are long while the game itself still loads.
- **Not known yet:** which part of the step after the walk is the long one, why it takes twice as long after a reload as after a login on Retail, and the parts before the walk on this build. A build that times them is ready and runs in the game when it is free.

## Done when
1. **The long frame is gone.** The work after the walk is cut into tasks, run by the load's own runner within its budget. At `targetFPS` 60 no task takes more than 8.3 ms on Retail or Mists, in the middle of the runs. The plan names every task that does and why it cannot be cut; one above 16.7 ms goes to Krowi before the merge. Evidence: the time of each task and the longest stretch of our work in one frame, a login and three reloads per game.
2. **The same data.** The ids found, the achievement objects, the criteria list, the saved records and every special list are equal before and after, in content and order. Evidence: the results file outside the game; in game a dump of each, written by both builds in turns on the same character, with nothing earned in between. A difference counts unless the game's own answer changed.
3. **Loaded is said once, at the very end,** after every list task has run or failed. It is not a task that can fail: it always comes. Evidence: `loader` scenarios.
4. **An error in one task costs only that task's list,** which then stays as today after an error: with what it got so far, and the error in the game's error handler. The other lists fill and loaded is still said. Evidence: a `loader` scenario per kind of task.
5. **Ready no later than now.** The middle of the reloads and the middle of the logins are each at or below the slowest run of `main` just before the part, measured in turns, per game. Evidence: the same runs, four a build.
6. **A window opened during the load** shows what it shows now, and is right once the load is done, also when it was opened between two list tasks. Evidence: a scenario per case, `earned` and `window`; the points in the header.
## Order
Each is a pull request of its own and can be the last one.
1. **Cut the step after the walk.** The special lists, their counts and the final signal become tasks of the load, run by the same runner. Recently Added and Time Limited each go through every achievement; one pass may fill both.
2. **The budget follows the frames.** Today it is half a frame at the player's *Target FPS* setting, whatever the real frame rate. Following the length of the last frames, with a lower and an upper limit, uses the long frames early in the load. Only if the measurement shows a shorter load without a longer frame.
3. **The criteria once** (#569), with the walk.

## Decisions
Decided by the session:
- **The walk keeps asking for every id.** The gain does not outweigh the risk. If it is ever wanted, the ids found must be equal on both games and on a test client, whose new ids no list knows.
- **Zone and tooltip data are not moved to their first use:** no work is saved, and the first use would wait for it.
- **[#571](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/571) (emptying the raw tables) is not built.** This work does not make it harder: no new code reads a raw table after its kind has loaded.
- **Only the work after the walk** is held to the limit in part 1. The walk already stops at its budget, and the tasks before it are outside this part; the measured parts say whether one of them needs its own item.
- **The limit follows the player's setting** as the rest of the load does; 8.3 ms is its value at 60.
- **Part 1 may cost frames.** More tasks can mean a few more frames. If check 5 fails for that, small lists share a task until it holds; if both checks cannot hold, it goes back to Krowi.
- **Each list is a task of its own.** One pass for Recently Added and Time Limited is made only if it keeps an error in one from costing the other; otherwise they stay two.
- **A list cut over several tasks** stops at its first error, as today.
- **The lists say nothing until the end.** No count and no redraw before loaded; an open window counts again then, as now. Until then a special list may show part of its achievements, as it may show none today.
- **What the player does between two tasks:** the actions refused while the load runs stay refused until loaded; those allowed today stay allowed, and a list task adds nothing twice. An earn between two tasks is in each list once.
- **No list task writes saved data,** so a reload or logout between two loses nothing.
- **`LoadState`'s three moments** keep their names, order and meaning; the last one follows the last list task. Features and plugins wait for them as now. A listener that errors costs only itself, as now.
- **A calendar that cannot be read yet** leaves Time Limited to fill later, as today; that fill comes after loaded and is outside checks 1 and 3.
- **Parts 2 and 3** each compare with `main` just before them. Part 2 may not make the longest frame longer than part 1 left it. In part 3 an error in an achievement's criteria costs that achievement's criteria only as far as it does today.

Brief check: 2026-12-27, Sonnet, 47 cases, 9 conflicts, 19 gaps: all answered in the checks and decisions above.

## Rollout
One pull request per part into `main`, each with in-game runs on Retail and Mists: `loader` outside the game; `special`, `earned`, `window`, `progress`, `memory`, `features` in it. The release stays Krowi's.

## Undo
Revert the merge commit of the part. No saved variable changes its shape.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- **Saved data:** the walk writes what the character earned. Its order and content stay.
- **A gap between the walk and the end:** the special lists are filled over several frames, where they were filled in one. A window open then must not show a half list as final; it waits for the signal, as now.
- **The player acts in between,** such as watching an achievement while the Watch List fills. The refusal "still loading" holds until the end.
- Taint and secret values: no new hook. The calendar can be unreadable; Time Limited then fills later, as now.
- Retail, Mists and Forever: one code path; the first two are run.
- Plugins, skins and other addons: `LoadState` and its moments keep their names and order.
- Every locale: no new text.
- The data snapshots and the headless pipeline: the pipeline runs the same tasks.
- Background jobs that allocate: none after the load.

## Needs you
Whether this is built. My advice: part 1 yes, it removes a hitch every player on Retail has at each login; parts 2 and 3 only if they still show a gain after it.

## Out of scope
- The loading screen: reading the addon's files and its saved file (`docs/backlog.md`).
- Emptying the raw tables (#571).