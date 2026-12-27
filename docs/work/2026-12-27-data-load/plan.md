# Plan: The data load without a long frame
Brief: [brief.md](brief.md). Status: done

Base for "before": `main` at `36ca2349`, which stays the base of a 109.1 without this work. Both parts are merged into `main` on 27 December 2026, before it was known what 109.1 holds.

## Files that change
Part 1:
- `Data/TaskRunner.lua`: a second run in a session, a run that takes groups added to it, a task with a frame to itself, the load on hold while the reminders read the calendar.
- `Data/EventData.lua`: the calendar read in pieces of whole months, as tasks of the load or over frames for the reminders.
- `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Options/Layout.lua`: each list its own tasks, long ones in batches; a list changed by the player meanwhile filled again at the end.
- `Data/Data.lua`, `Data/AchievementCache.lua`: the lists' tasks and the final step after the walk, in the rest of the walk's last frame.
- `Features/EventReminders/EventReminders.lua`: the login passes wait for the read.
- `Tests/SpecialCategories.lua`, `Tests/Events.lua`, `.claude/tools/headless/run-tests.lua`: the scenarios below.

Part 2, on a branch of its own on top:
- `Data/TaskRunner.lua`: a task marked `CanPause` runs as a coroutine and stops at `addon.PauseLoad()` when the frame's share is spent. The work keeps its order, so what it makes is the same.
- `Data/DataLoader.lua`, `Api/CategoryDataApi.lua`: the category trees pause after each category; a tab gets its categories when its tree is whole. The plugins' trees run under `xpcall`, which Lua 5.1 cannot pause across.
- `Data/Data.lua`: Blizzard's own tab pauses, over a copy of the ids, and is linked in one go at the end; the ids are sorted in a task before the walk, and only when out of order.
- `Data/AchievementCache.lua`: the walk starts in the rest of the frame, works once in it, and does its second sort within the next slice.
- `Objects/Category.lua`, `Api/API.lua`, `Gui/BlizzardOverrides.lua`: an achievement selected while its tab is being made says that the addon is loading; after a failed step it opens in Blizzard's own list.
- `Gui/Gui.lua`: resetting the view in a window made while the data loaded.
- `.claude/tools/headless/run-tests.lua`: the scenarios below.

Not done from the brief's part 2: one feature a task. Of the features' start only Pop Out is long, on Mists, when pop-outs are saved. Nearly all of it is the game loading its own achievement window (`C_AddOns.LoadAddOn`), one call that cannot be cut.

## Order of work
1. Part 1's code with its scenarios; each scenario seen to fail with the code broken.
2. The results file of every suite equal to `main`'s, apart from the new scenarios.
3. Code review and taint review.
4. In game, one client at a time: suites, dumps of the lists before and after, times in turns.

## Risks
- **A few more frames** could make "loaded" later than now (check 5), most on Mists, whose reload is half a second. Measured first of all in game.
- **One month of the calendar on Retail** is two selections, 6 to 9.5 ms: over the 8.3 ms and not to be cut, since a month must be selected and today's selected again before the frame ends. It has a frame without other work of the load.
- **The load waits while the reminders read.** The wait must end however the read ends: each month and each piece is protected.
- **A stand-in that skips the real end of the load** keeps a scenario green: the load scenarios run the real tasks.

## Proof
- `loader`: a list that fails, a task list that cannot be made, loaded once; a task with its own frame; the hold.
- `special`: the list changed between two tasks (watch, exclude, sub categories, profile), Time Limited with the calendar in each state.
- `loader`, part 2: a task that pauses, one that raises after a pause, one whose error handler raises; the whole load paused everywhere against the load in one go; a tree with an unknown tab, core and plugin; the walk in the rest of a frame; an achievement selected during the load.
- `events`: the month after every piece, the calendar opened between two pieces, hidden values, a month that raises, an ask in the middle and from inside a piece, the reminders after every ending.
- In game: `/kaftest` suites from `Get-AffectedSuites.ps1`, list dumps, and the times per build.

## Measured
First round of part 1, 2026-12-27, 60 FPS, one login and two reloads per build, in turns, before the review fixes:

| | `main` | part 1 |
|---|---|---|
| Retail, longest frame after the walk | 102 to 107 ms | about 10 ms, calendar pieces up to 22 at the login |
| Retail, longest frame of the load | 102 to 107 ms | 26 ms (part 2) |
| Retail, loaded: login, reloads | 11.4 s, 1.89 and 1.82 s | 11.6 s, 2.10 and 2.07 s |
| Mists, longest frame after the walk | 26 to 27 ms | under 10 ms |
| Mists, longest frame of the load | 34 to 40 ms | 35 to 38 ms (part 2) |
| Mists, loaded: login, reloads | 0.84 s, 0.50 and 0.50 s | 0.77 s, 0.53 and 0.57 s |

- **Check 2 holds in game:** every category of every tab with its counts and ids, the special lists, the ids with their flags, the holidays and the criteria list are equal, 2517 lines on Retail and 1042 on Mists.
- **Check 5's first wording does not hold:** loaded comes about 0.2 s later on Retail and 0.05 s on Mists. It cannot hold together with check 1: 105 ms of work at 8.3 ms a frame takes 13 frames of 16.7 ms, twice the time it took in one.

Both parts, 2026-12-27, 60 FPS, builds in turns, medians (Retail: 4 logins and 4 reloads each on `d9c16090`; Mists: `main` 2 logins and 6 reloads, the parts 2 logins and 4 reloads on `b1bd4aa8`):

| | `main` | parts 1 and 2 |
|---|---|---|
| Retail, longest frame: login, reload | 110 and 106 ms | 22 and 13 ms |
| Retail, loaded: login, reload | 11.26 and 1.78 s | 11.27 and 2.06 s |
| Mists, longest frame: login, reload | 37 and 35 ms | 38 and 35 ms |
| Mists, loaded: login, reload | 0.80 and 0.52 s | 0.86 and 0.59 s |

Once more on the final code (`6a39a3d9`; builds in turns, medians of 2 logins and 4 reloads per build and game):

| | `main` | parts 1 and 2 |
|---|---|---|
| Retail, longest frame: login, reload | 103 and 105 ms | 31 and 13 ms |
| Retail, loaded: login, reload | 11.47 and 1.87 s | 11.30 and 2.07 s |
| Mists, longest frame: login, reload | 35 and 35 ms | 37 and 35 ms |
| Mists, loaded: login, reload | 0.77 and 0.52 s | 0.84 and 0.57 s |

- **Check 5 holds:** 0.21 to 0.28 s later after a reload on Retail, 0.05 to 0.07 s on Mists, no difference after a login on Retail. An earlier build was 0.47 s later there: the load stood still while the reminders read the calendar, in frames that were long anyway. It now goes on in those.
- **Check 1, what is left over the limit:** at a Retail login a calendar piece and a slice of the load share a frame that is 30 ms or longer by itself, 22 to 31 ms of our work against 103 to 110 on `main`. After a reload on Retail 11 to 17 ms. On Mists the 35 ms of the game loading its own achievement window for the saved Pop Outs, one call; without saved Pop Outs it does not happen.
- **Check 2 holds:** 2517 lines on Retail and 1042 on Mists equal, now with the level, parent, id and tab of every category. The same reminders on both builds.
- **Check 6 in game:** a throwaway build opened the window in the second frame after the login, switched tabs, searched and selected an achievement while the addon loaded. The window said that it is loading, filled in by itself, and its counts were those of a full recount; the search gave more results as achievements came in. `main` does the same.
- **In-game suites on `6a39a3d9`:** the fourteen named below, 0 failed on Retail 12.1.7 and Mists 5.5.4.
- **Matrix on `6a39a3d9`, all 13 steps:** Retail 5288 passed, 0 failed. Mists 5036 passed, 1 failed in the first run and 5037 passed, 0 failed in a second whole run, which had the recording escape test named below in place of the committed one. The failure was `escape/achievements` in `PetBattleLinks-alone`: one press left the window open and did not reach the game menu, so something else took it. The cause is not known. It did not come back in the second run nor in 36 more runs of the suite, 18 on `main` and 18 on this build, with a throwaway test that recorded what took the press. A press is one call without a frame between, so the load cannot run inside it.

decided: `events, special, tooltip, tracking, window, memory, options, popups, earned, features, filters, help, merged, timeline` in game for the lines no suite runs, because those are the login load itself, which every start of these runs goes through, and the timing builds showed its data equal

## Parts 3 and 4: not built
Decided 27 December 2026, on the measurements above.
- **Part 3, a budget that follows the frames,** can only shorten the wait, and the load is ready 0.05 to 0.3 s later than it was in 2 s or less after a reload. After a login on Retail nearly all of the 11 s is the game itself loading. A larger budget would make frames longer again, which is what parts 1 and 2 took away, and it would add a rule to tune per PC.
- **Part 4, the criteria read once** ([#569](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/569)), saves about 2 ms on Retail, spread over the walk, which already keeps to its budget. The player would see nothing. The issue stays open with that measurement.
- The 35 ms left on Mists is one call of the game for saved Pop Outs; neither part would change it.

## Follow-ups
- The one press of Escape on Mists that something unknown took: `docs/backlog.md`.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Part 1: a list group added in the frame after the last task was never run, so loaded was never said | `Data/TaskRunner.lua`; `loader` `group-added-after-last-task` | none: the runner now has a scenario per moment a start can come |
| Part 1: the batches went by position in the ids, which another walk sorts between two frames: achievements twice or missing | `Data/SpecialCategories.lua`; `loader` `lists-over-frames` | none: work over frames takes its own copy, said at the copy |
| Part 1: the late Time Limited fill could run before loaded | `Data/SpecialCategories.lua` | none: ordering of one call |
| Part 1: nine breakages no suite noticed (the hold in the walk, the read as tasks, the reminders' wait, batches past the first) | `loader`, `special`, `events` scenarios, each seen to fail | none: `.claude/rules/tests.md` asks for it already |
| Part 1, taint: a month is selected before the hidden values are probed, so a restriction starting between two pieces can raise in Blizzard's hidden calendar | left: the old read did the same at its start, and it takes Blizzard's calendar loaded and a restriction within 13 frames | none: accepted |
| Part 2: a tree naming an unknown tab took the categories from every later tab | `Api/CategoryDataApi.lua`; `loader` `tree-with-unknown-tab` | none: work put off to the end keeps its check at the start |
| Part 2: selecting an achievement while its tab was being made raised | `Api/API.lua`, `Objects/Category.lua`; `loader` `select-during-load` | none: found by the review, now a scenario |
| Part 2: an error handler that raises stopped the load for good | `Data/TaskRunner.lua`; `loader` `pausing-task-handler-raises` | none: a coroutine has no `xpcall` around its error |
| Part 2: without a root the Achievements tab left achievements in categories without a tab | `Data/Data.lua` | none: checked before the work |
| Part 2: the walk worked twice in the frame it started in, 16.4 ms | `Data/AchievementCache.lua`; `loader` `walk-in-rest-of-frame` | none: the old scenario had no frame boundary |
| Part 2: the scenarios passed with pausing switched off | `loader` `load-paused-everywhere` counts real pauses, on the tasks the login registers | none: `.claude/rules/tests.md` asks to see each fail |
| Part 2, taint review: after a failed step for Blizzard's tab its achievements said "Still loading" for the whole session | `Gui/BlizzardOverrides.lua`, `Api/API.lua`; `loader` `select-during-load` | none: found by the review, now a scenario |
| Last review: a feature whose `HasLongDataLoad` raises stopped the load for good, where its own step costs only that feature | `Data/TaskRunner.lua`; `loader` `own-frame-question-raises` | none: whatever the runner calls runs protected |
| Last review: four breakages no suite noticed (the walk in long frames, the limit of a long frame, Pop Out off, the view reset in an early window) | `loader` `walk-held-in-long-frames`, `load-held-in-slower-frames`, `pop-outs-own-frame`, `reset-view-after-early-window`, each seen to fail | none: `.claude/rules/tests.md` asks for it already |
| Last review: with a Target FPS far above what the PC reaches, every frame counts as long, so a calendar piece shares its frame with a slice of the load | left: the slice is then only about 3.5 ms, and no data changes | none: accepted |
| Last review: after a failed step, with the window open on one of our tabs, going to an achievement of that tab can leave our list on screen, and a click of our own does nothing | left: it takes a failed step; closing and reopening the window helps, and a fix would call into Blizzard's window tainted | none: accepted |