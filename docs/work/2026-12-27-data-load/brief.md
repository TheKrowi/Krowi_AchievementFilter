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
1. **The long frame is gone.** The work after the walk is cut into tasks, and no task takes more than 8.3 ms on Retail or Mists, or the plan names the one that does and why it cannot be cut. Evidence: the time of each task in the game, a login and three reloads per game.
2. **The same data.** The ids found, the achievement objects, the criteria list, the saved records and every special list are equal before and after, in content and order. Evidence: the results file, and a dump of the ids found, compared on both clients.
3. **Loaded is said once, at the very end,** after every special list is filled. Evidence: `loader` scenarios.
4. **An error in one task costs only that task,** as in the rest of the load. Evidence: a `loader` scenario per kind of task.
5. **Ready no later than now,** beyond the spread between runs: the middle of the reloads, per game. Evidence: the same runs.
6. **A window opened during the load** shows what it shows now, and is right once the load is done. Evidence: `earned` and `window`; the points in the header.

## Order
Each is a pull request of its own and can be the last one.
1. **Cut the step after the walk.** The special lists, their counts and the final signal become tasks of the load, run by the same runner. Recently Added and Time Limited each go through every achievement; one pass can fill both.
2. **The budget follows the frames.** Today it is half a frame at the player's *Target FPS* setting, whatever the real frame rate. Following the length of the last frames, with a lower and an upper limit, uses the long frames early in the load. Only if the measurement shows a shorter load without a longer frame.
3. **The criteria once** (#569), with the walk.

## Decisions
Decided by the session:
- **The walk keeps asking for every id.** The gain does not outweigh the risk. If it is ever wanted, the ids found must be equal on both games and on a test client, whose new ids no list knows.
- **Zone and tooltip data are not moved to their first use:** no work is saved, and the first use would wait for it.
- **[#571](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/571) (emptying the raw tables) is not built.** This work does not make it harder: no new code reads a raw table after its kind has loaded.

Brief check: not run yet, before it is signed.

## Rollout
One pull request per part into `main`, each with in-game runs on Retail and Mists: `loader` outside the game; `special`, `earned`, `progress`, `memory`, `features` in it. The release stays Krowi's.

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