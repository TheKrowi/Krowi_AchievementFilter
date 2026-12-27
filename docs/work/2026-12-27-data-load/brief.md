# Brief: The data load without a long frame
Asked by Krowi (maintainer). Source: step 9 of docs/work/2026-12-25-facts-progress-results.
Status: signed (agent, 2026-12-27). Parts 1 and 2 are to be built (Krowi, 26 December 2026: optimizing the data load "is something that we are going to do anyways"); they stay unmerged until it is known whether 109.1 ships first.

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
- **Why Recently Added takes 60 ms in most reloads** (measured the same day, 9 loads per game with the clearing of memory off in every second one, then 15 more with timers in the calendar read): about 12 ms is the game clearing memory. The other 45 is the calendar. The obtainable state of a holiday's achievement needs the holiday's next date, so the first one to ask reads 13 months of the game's calendar in one go: 41 to 63 ms on Retail, 13 to 15 on Mists.
- **Who asks first differs.** After a login, and in some reloads, it is Event reminders' login pass, which runs on its own timer; the same long frame then falls outside the step after the walk. On Mists Time Limited asks first, 14 of its 19 ms.
- **What is slow in it:** selecting a month, 3 to 4.5 ms each on Retail and 0.7 on Mists, because every selection makes the game's own calendar window redraw, also while it is hidden. Reading a month takes 0.3 to 1.2 ms.
- **No shorter way gives the same answer.** Months further than one away read as empty. Reading the two months beside the selected one along with it, five selections instead of thirteen, took half the time but missed 12 of 60 holidays on Retail and gave 3 a later date (Mists: 1 and 7 of 35). Fewer months would make a holiday later in the year read as over instead of coming.
- **The 34 ms on Mists** is Pop Out opening the saved pop-outs again (part 2).

## Done when
1. **The long frames are gone,** those after the walk with part 1, those before it with part 2. The work is cut into tasks, run by the load's own runner within its budget. At `targetFPS` 60 no task of the part takes more than 8.3 ms on Retail or Mists, in the middle of the runs. Together the load's work in one frame, Event reminders' reading of the calendar included, stays under 16.7 ms, since the last task of a frame may start just before the budget is spent. The middle is that of the three reloads; the login is reported next to it, and its longest frame may not be longer than the longest on `main`. A pause for clearing memory is named in the plan and left out only when the same task, run with the clearing switched off in a throwaway build, stays under the limit; whose memory it is makes no difference, but the plan says how much of it the task itself used. The plan names every task that does and why it cannot be cut; one above 16.7 ms goes to Krowi before the merge. Known beforehand: one month of the calendar on Retail is two selections, 6 to 9.5 ms, and cannot be cut; it gets a frame without other work of the load. Evidence: the time of each task and the longest stretch of our work in one frame, a login and three reloads per game.
2. **The same data.** The ids found, the achievement objects, the criteria list, the saved records and every special list are equal before and after, in content and order. Evidence: the results file outside the game; in game a dump of each, written by both builds in turns on the same character, with nothing earned in between. A difference counts unless the game's own answer changed. This is the load without an error.
3. **Loaded is said once, at the very end,** after every list task has run or failed. Nothing that fails before it can stop it. Evidence: `loader` scenarios.
4. **An error in one task costs only that task's list,** which then stays as today after an error: with what it got so far, and the error in the game's error handler. The other lists fill and loaded is still said. In a task without a list the error costs what that task makes and nothing else: one feature's start, one category tree, one tab's achievements; a failed sort leaves the list in its old order. Every later task still runs, as today. Evidence: a `loader` scenario per kind of task.
5. **Ready at most about 0.3 s later than now, on either game,** parts 1 and 2 together (decided 27 December 2026, once part 1 showed that the same work without a long frame takes more frames; it can be undone by reverting). The first wording, kept for the measurements: ready no later than now. The middle of four reloads (the mean of the two in the middle) is at or below the slowest reload of `main` just before the part, and the middle of four logins at or below its slowest login, measured in turns, per game. Evidence: four logins with one reload each, per build.
6. **A window opened during the load** shows what it shows now, and is right once the load is done, also when it was opened between two tasks (Time Limited without a readable calendar: once it has filled). The one difference allowed: a special list may already hold part of its achievements, where it is empty today. Between two tasks before the walk a tab or feature that is not there yet is absent, as it is now while the load runs. Evidence: a scenario per case, `earned` and `window`; the points in the header.

## Order
Each is a pull request of its own and can be the last one.
1. **Cut the step after the walk.** The special lists and their counts become tasks of the load, run by the same runner; the final signal follows them. A list that takes long goes in batches: Tracking Achievements, Recently Added and Time Limited. The calendar is read in pieces, a task of its own before the first list that asks for it, and Event reminders' login passes read it in pieces too before they start.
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
- **The limit follows the player's setting** as the rest of the load does; 8.3 ms is its value at 60, 16.7 ms is twice that. The runs are made at 60. A pause for clearing memory that is left out for a task is left out of its frame too.
- **Part 1 may cost frames.** More tasks can mean a few more frames. If check 5 fails for that, small tasks run in one frame together, each still protected on its own, so an error costs only one list; if both checks cannot hold, it goes back to Krowi. The same holds for part 2.
- **Each list is a task of its own.** One pass for Recently Added and Time Limited is made only if it keeps an error in one from costing the other; otherwise they stay two.
- **A list cut over several tasks** stops at its first error, as today.
- **The lists say nothing until the end.** A list task may count its own category, as Recently Added and Time Limited do now, but nothing is told to the window and nothing is drawn again before loaded; an open window counts again then, as now. Until then a special list may show part of its achievements, as it may show none today.
- **What the player does between two tasks:** the actions refused while the load runs stay refused until loaded; those allowed today stay allowed, and a list task adds nothing twice. What the player takes off a list between two tasks stays off: a task reads the saved list when it runs, not a copy made earlier. An earn between two tasks is in each list once.
- **A list the player changes after its filling began and before loaded is filled again,** whole, in the same step that says loaded: a watch or exclude, a sub category or show setting, a profile switch, for Watch List, Excluded and Tracking Achievements. Without this the change would wait for a fill that is already past, or leave a tree made half with each setting. Watch List and Excluded each stay one task. The tab switches of a list ask for a reload, as now. Filling Tracking Achievements again can take 22 ms on Retail, only when the player changes its setting in that second; that frame is outside check 1. A list whose first filling failed is filled again whole too. Recently Added and Time Limited have no setting that changes them.
- **The calendar is read in pieces of whole months,** as many as fit in the budget with the way back to today's month counted in, at least one: one on Retail, more on Mists. Today's month is selected again at the end of every piece, since other addons and the game's calendar count from the selected month. On Retail this makes about 100 ms of work over 13 frames from about 50 ms in one.
- **A piece of the calendar has its frame to itself:** the load does no other work in it. When Event reminders' login pass is the one reading, the load waits until the read has ended.
- **Who asks for a holiday while the calendar is half read** gets the full answer: the rest is read at once. That can be a long frame, but a shorter one than now, and only when something outside the load asks in that moment. An ask from inside a piece (another addon's code run by the selection) gets no answer and starts no second read.
- **The player opens the calendar while it is half read:** the reading stops, what was read is dropped, the player's month is left alone, and the next one to ask after it closes reads it, as now. Values the game hides on a restricted map stop it the same way.
- **A month that raises an error** costs that month and never ends the read: the next piece goes on after it. Now it costs every month after it as well.
- **Event reminders' login passes** start when the read has ended, however it ended: complete, stopped by the open calendar, hidden values or an error. Reminders that need no calendar never depend on it. That is up to about 15 frames after their delay; they show the same.
- **The refill is one step without a frame in between,** each list protected on its own, so nothing the player does can come after it and before loaded.
- **The load always reads the calendar,** in its own tasks before Recently Added. When it cannot be read then (open, or hidden values) the load does not wait: Recently Added counts with what is known and Time Limited fills later, as now. When it opens and closes again within the load, the next task of the read starts over, and Time Limited reads what is left in one go.
- **The day the read began on holds for the whole read,** also past midnight, as when it was one step.
- **The walk** keeps its own protection per id (docs/work/2026-12-06-error-isolation); a category tree or tab cut in part 2 stops at its first error, as a list does, so check 4's "every later task" means the tasks of other trees and lists. Which features start is settled at `ADDON_LOADED`; a profile switch asks for a reload, as now. Pop Out's start is looked into in part 2's plan.
- **Part 2 is built on part 1's branch** while that is unmerged; "`main` just before the part" is then that branch.
- **No list task writes saved data** beyond what filling does now (an id the data no longer has is dropped), so a reload or logout between two loses nothing.
- **`LoadState`'s three moments** keep their names, order and meaning; the last one follows the last list task. Features and plugins wait for them as now. A listener that errors costs only itself, as now.
- **A calendar that cannot be read yet** leaves Time Limited to fill later, as today; that fill comes after loaded and is outside checks 1 and 3.
- **Parts 2 to 4** each compare with `main` just before them. Part 3 may not make our longest stretch of work in one frame longer than part 2 left it; the limit of check 1 is then the budget part 3 gives that frame, with its upper limit written in part 3's plan. In part 4 an error in an achievement's criteria costs that achievement's criteria only as far as it does today.

Brief check: 2026-12-27, Sonnet, 47 cases, 9 conflicts, 19 gaps; second run the same day, after part 2 was added, 57 cases, 3 conflicts, 9 gaps: all answered in the checks and decisions above; third and fourth run the same day, after the calendar was added, 56 cases, 6 conflicts, 13 gaps and 75 cases, 4 conflicts, 12 gaps: answered in the same places.

## Rollout
One pull request per part into `main`, each with in-game runs on Retail and Mists: `loader` outside the game; `special`, `earned`, `window`, `progress`, `memory`, `features` in it. The release stays Krowi's.

## Undo
Revert the merge commit of the part. No saved variable changes its shape.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- **Saved data:** the walk writes what the character earned. Its order and content stay.
- **A gap between the walk and the end:** the special lists are filled over several frames, where they were filled in one. A window open then must not keep a half list: the signal at the end makes it count and draw again.
- **The player acts in between,** such as watching an achievement while the Watch List fills. The choice is saved at once and shows when the load is done, as now.
- Taint and secret values: no new hook. The calendar can be unreadable; Time Limited then fills later, as now.
- Retail, Mists and Forever: one code path; the first two are run.
- Plugins, skins and other addons: `LoadState` and its moments keep their names and order.
- Every locale: no new text.
- The data snapshots and the headless pipeline: the pipeline runs the same tasks.
- **The calendar:** the selected month is shared with the game's calendar and other addons. It is never left on another month between two frames.
- Background jobs that allocate: none after the load.

## Needs you
Nothing for parts 1 and 2. Parts 3 and 4 only if they still show a gain after them. It makes the seconds after a login smoother, not shorter.

## Out of scope
- The loading screen: reading the addon's files and its saved file (`docs/backlog.md`).
- Emptying the raw tables (#571).