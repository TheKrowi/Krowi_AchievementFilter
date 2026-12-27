# Brief: The data load without a long frame
Asked by Krowi (maintainer). Source: step 9 of docs/work/2026-12-25-facts-progress-results.
Status: draft. Nothing is built until Krowi says so.

## What you want and why
After every login and `/reload` the addon builds its data in small pieces, half a frame at a time. A few pieces are not small. On Retail everything after the walk over the achievements runs in one frame, about 100 ms after most reloads, twelve times what a frame may take. On Mists the longest piece is the start of the features, 34 ms. The player can see such a frame as a hitch.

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

The pieces longer than their share, timed one by one on the same day, one login and four reloads per game (the middle of the reloads, in ms; the login is close to it unless named):

| Piece, each in one go | Retail | Mists |
|---|---|---|
| After the walk: Tracking Achievements | 22 | 0 |
| After the walk: Recently Added | 60 (7 after the login and after one of the four reloads) | 0.6 |
| After the walk: Time Limited | 17 | 19 |
| Before the walk: the features start on the loaded data | 2 | 34 |
| Before the walk: the achievements of Blizzard's own tabs | 18 | 8 |
| Before the walk: the first slice of the walk, with two sorts of the list | 15 | 10 |
| Before the walk: the largest category tree | 13 | 5 |

- **Nothing else in the load goes over its share.** The signal at the end and the recount take less than 0.1 ms.
- **What it would save:** no working time, only its lumps. On Retail the longest frame of our work goes from about 100 ms (45 after a login) to 18 with part 1, the longest piece before the walk, and to about 8 with part 2. On Mists part 1 takes the 20 ms frame away, but the 34 ms one stays until part 2.
- **Not known:** why Recently Added takes 60 ms in three of four reloads on Retail and 7 in the others. Its own loop is the 7. The other 53 could be the game clearing memory at that moment; then cutting the step moves that pause and does not remove it. Part 1 finds this out first. Which feature takes the 34 ms on Mists is not known either.

## Done when
1. **The long frames are gone,** those after the walk with part 1, those before it with part 2. The work is cut into tasks, run by the load's own runner within its budget. At `targetFPS` 60 no task of the part takes more than 8.3 ms on Retail or Mists, in the middle of the runs. Together our work in one frame stays under 16.7 ms, since the last task of a frame may start just before the budget is spent. The middle is that of the three reloads; the login is reported next to it and may not be longer than on `main`. A pause for clearing memory is named in the plan and left out only when the same task, run with the clearing switched off in a throwaway build, stays under the limit; whose memory it is makes no difference, but the plan says how much of it the task itself used. The plan names every task that does and why it cannot be cut; one above 16.7 ms goes to Krowi before the merge. Evidence: the time of each task and the longest stretch of our work in one frame, a login and three reloads per game.
2. **The same data.** The ids found, the achievement objects, the criteria list, the saved records and every special list are equal before and after, in content and order. Evidence: the results file outside the game; in game a dump of each, written by both builds in turns on the same character, with nothing earned in between. A difference counts unless the game's own answer changed.
3. **Loaded is said once, at the very end,** after every list task has run or failed. It is not a task that can fail: it always comes. Evidence: `loader` scenarios.
4. **An error in one task costs only that task's list,** which then stays as today after an error: with what it got so far, and the error in the game's error handler. The other lists fill and loaded is still said. In a task without a list the error costs what that task makes and nothing else: one feature's start, one category tree, one tab's achievements; a failed sort leaves the list in its old order. Every later task still runs, as today. Evidence: a `loader` scenario per kind of task.
5. **Ready no later than now.** The middle of four reloads is at or below the slowest reload of `main` just before the part, and the middle of four logins at or below its slowest login, measured in turns, per game. Evidence: four logins with one reload each, per build.
6. **A window opened during the load** shows what it shows now, and is right once the load is done, also when it was opened between two tasks. The one difference allowed: a special list may already hold part of its achievements, where it is empty today. Between two tasks before the walk a tab or feature that is not there yet is absent, as it is now while the load runs. Evidence: a scenario per case, `earned` and `window`; the points in the header.

## Order
Each is a pull request of its own and can be the last one.
1. **Cut the step after the walk.** The special lists, their counts and the final signal become tasks of the load, run by the same runner. Recently Added and Time Limited each go through every achievement; one pass may fill both.
2. **Cut the long tasks before the walk:** the start of the features, one feature a task; Blizzard's own tabs; the two sorts at the start of the walk; the category trees over the limit.
3. **The budget follows the frames.** Today it is half a frame at the player's *Target FPS* setting, whatever the real frame rate. Following the length of the last frames, with a lower and an upper limit, uses the long frames early in the load. Only if the measurement shows a shorter load without a longer frame.
4. **The criteria once** (#569), with the walk.

## Decisions
Decided by the session:
- **The walk keeps asking for every id.** The gain does not outweigh the risk. If it is ever wanted, the ids found must be equal on both games and on a test client, whose new ids no list knows.
- **Zone and tooltip data are not moved to their first use:** no work is saved, and the first use would wait for it.
- **[#571](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/571) (emptying the raw tables) is not built.** This work does not make it harder: no new code reads a raw table after its kind has loaded.
- **Part 1 holds only the work after the walk to the limit,** part 2 the tasks before it. The walk itself already stops at its budget.
- **Features start in the order they do now,** each on its own task, and all before the walk begins. Who waits for the special categories still gets them once every feature has started or failed.
- **The limit follows the player's setting** as the rest of the load does; 8.3 ms is its value at 60.
- **Part 1 may cost frames.** More tasks can mean a few more frames. If check 5 fails for that, small tasks run in one frame together, each still protected on its own, so an error costs only one list; if both checks cannot hold, it goes back to Krowi. The same holds for part 2.
- **Each list is a task of its own.** One pass for Recently Added and Time Limited is made only if it keeps an error in one from costing the other; otherwise they stay two.
- **A list cut over several tasks** stops at its first error, as today.
- **The lists say nothing until the end.** A list task may count its own category, as Recently Added and Time Limited do now, but nothing is told to the window and nothing is drawn again before loaded; an open window counts again then, as now. Until then a special list may show part of its achievements, as it may show none today.
- **What the player does between two tasks:** the actions refused while the load runs stay refused until loaded; those allowed today stay allowed, and a list task adds nothing twice. What the player takes off a list between two tasks stays off: a task reads the saved list when it runs, not a copy made earlier. An earn between two tasks is in each list once.
- **No list task writes saved data,** so a reload or logout between two loses nothing.
- **`LoadState`'s three moments** keep their names, order and meaning; the last one follows the last list task. Features and plugins wait for them as now. A listener that errors costs only itself, as now.
- **A calendar that cannot be read yet** leaves Time Limited to fill later, as today; that fill comes after loaded and is outside checks 1 and 3.
- **Parts 2 to 4** each compare with `main` just before them. Part 3 may not make our longest stretch of work in one frame longer than part 2 left it; the limit of check 1 is then the budget part 3 gives that frame, with its upper limit written in part 3's plan. In part 4 an error in an achievement's criteria costs that achievement's criteria only as far as it does today.

Brief check: 2026-12-27, Sonnet, 47 cases, 9 conflicts, 19 gaps; second run the same day, after part 2 was added, 57 cases, 3 conflicts, 9 gaps: all answered in the checks and decisions above.

## Rollout
One pull request per part into `main`, each with in-game runs on Retail and Mists: `loader` outside the game; `special`, `earned`, `window`, `progress`, `memory`, `features` in it. The release stays Krowi's.

## Undo
Revert the merge commit of the part. No saved variable changes its shape.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- **Saved data:** the walk writes what the character earned. Its order and content stay.
- **A gap between the walk and the end:** the special lists are filled over several frames, where they were filled in one. A window open then must not keep a half list: the signal at the end makes it count and draw again.
- **The player acts in between,** such as watching an achievement while the Watch List fills. The refusal "still loading" holds until the end.
- Taint and secret values: no new hook. The calendar can be unreadable; Time Limited then fills later, as now.
- Retail, Mists and Forever: one code path; the first two are run.
- Plugins, skins and other addons: `LoadState` and its moments keep their names and order.
- Every locale: no new text.
- The data snapshots and the headless pipeline: the pipeline runs the same tasks.
- Background jobs that allocate: none after the load.

## Needs you
Whether this is built. My advice: parts 1 and 2 yes, part 1 for Retail and part 2 mostly for Mists; parts 3 and 4 only if they still show a gain after them. It makes the seconds after a login smoother, not shorter.

## Out of scope
- The loading screen: reading the addon's files and its saved file (`docs/backlog.md`).
- Emptying the raw tables (#571).