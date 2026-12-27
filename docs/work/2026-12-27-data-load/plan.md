# Plan: The data load without a long frame
Brief: [brief.md](brief.md). Status: accepted

Base for "before": `main` at `36ca2349`, which is also the base of 109.1 if that ships first. Nothing here is merged until that is known.

## Files that change
Part 1:
- `Data/TaskRunner.lua`: a second run in a session, a run that takes groups added to it, a task with a frame to itself, the load on hold while the reminders read the calendar.
- `Data/EventData.lua`: the calendar read in pieces of whole months, as tasks of the load or over frames for the reminders.
- `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Options/Layout.lua`: each list its own tasks, long ones in batches; a list changed by the player meanwhile filled again at the end.
- `Data/Data.lua`, `Data/AchievementCache.lua`: the lists' tasks and the final step after the walk, in the rest of the walk's last frame.
- `Features/EventReminders/EventReminders.lua`: the login passes wait for the read.
- `Tests/SpecialCategories.lua`, `Tests/Events.lua`, `.claude/tools/headless/run-tests.lua`: the scenarios below.

Part 2, on a branch of its own on top: see its section when it starts.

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
- `events`: the month after every piece, the calendar opened between two pieces, hidden values, a month that raises, an ask in the middle and from inside a piece, the reminders after every ending.
- In game: `/kaftest` suites from `Get-AffectedSuites.ps1`, list dumps, and the times per build.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|