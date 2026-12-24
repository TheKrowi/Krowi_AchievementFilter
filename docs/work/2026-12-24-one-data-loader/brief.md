# Brief: One loader for every kind of data
Asked by Krowi. Source: Krowi's go on 2026-12-24.
Status: signed (agent, 2026-12-24)

## What you want and why
The addon's data comes in nine kinds (achievements, categories, zones, events and so on). Each has its own nearly identical function in `Data/Data.lua`, and five also have a small file in `DataAddons/Loaders/`. A change to how data loads has to be made up to fourteen times. Wanted: each kind described once, and one loader that reads the descriptions. Players notice nothing; this is the first step towards loading data only when it is needed.

"Login load" below: the task groups `Data/Data.lua` queues at `PLAYER_LOGIN`.

## Done when
1. Each of the nine kinds is described in one place with its name, its owner, the kinds it refers to and when it is needed. The nine `Register...DataTasks` functions and the files in `DataAddons/Loaders/` for single kinds are gone. Evidence: the diff; `loader` scenario `kinds-described`.
2. The login load runs the same groups in the same order with the same tasks and arguments as before, on Retail and Classic, and with debug tracing on it prints the same lines. Evidence: a dump of every group and task from the old and the new code, compared (script and result in `plan.md`).
3. Plain entries get their processing function at the same moment as before, while the files load, so what reads the data before login (the event toggles in the options) sees the same tables. Evidence: the same dump, taken before login; the `options` suite.
4. The data and category snapshots are unchanged on both clients, without rewriting them. Evidence: `snapshot-data.lua` and `snapshot-categories.lua` in check mode; `git diff` shows no snapshot file.
5. A kind that refers to another one loads after it, whatever the order they are described in. A reference to a kind that is not described, kinds that refer back to each other (also through others, or a kind to itself) and a kind described twice stop with an error that names both ends. Evidence: `loader` scenarios `kinds-order`, `kinds-bad-reference`.
6. The addon loads and the affected suites pass in game on Retail and Mists. Evidence: their runs and BugGrabber, when the game turn is given. The pull request stays open until then.

## Decisions
None for Krowi. Decided by the session:
- **The descriptions are one list in one new file, `Data/DataLoader.lua`,** with the loader below it. A description beside each kind's own functions in `Api/` was the alternative; one list shows the order and the references at a glance.
- **Order:** the kinds load in the order of the list, except that a kind first pulls in the ones it refers to that have not loaded yet; the rest keep their place. The list is today's order, which already fits, so nothing moves.
- **References:** events refer to categories; categories and every other kind refer to achievements, whose objects their functions look up. Achievements refer to none.
- **A wrong description** is a mistake in the addon's own list: it raises at login, before anything is queued. The `loader` suite, which the lint runs, catches it before that.
- **When needed** is `Login` for all nine: today's moment. The loader takes the moment as its argument, so a later step can add one.
- **Owner** is `Core`, or the name of the feature that alone reads the data: only the events, read by Event Reminders. It is a note for the later step and switches nothing: the events load with that feature off, as today. Transmog sets and guides are read by the core too, so they are `Core` until they become features.
- **Achievements and categories keep their own way of making groups** (sorted by patch with the patch set first; one task per tab), as a function in their description.
- **The public functions and tables stay** (`KrowiAF.AddEventData`, `KrowiAF.EventData` and the like): plugins use them. The removed functions are on the private `addon.Data`, which no other addon reaches.
- **Tab data** is not part of the login load and has no loader today (its loader file is commented out): that file goes, nothing else about tabs changes.
- **Within a kind** the groups keep today's order: by patch for achievements, Lua's own table order for the rest. That order is the same in every headless run on the same files, so the dumps of point 2 are compared line by line.

Brief check: 2026-12-24, Sonnet, 35 cases, 2 conflicts, 8 gaps: all settled in the text above (what the order means, the references, longer circles and doubles, when a wrong description raises, how the dumps are compared, the headless tools)

## Rollout
1. A pull request into `main`, merged once headless tests, snapshots, lint, an independent review and the game test are clean.
2. The release, later and on Krowi's go.

## Undo
Revert the pull request's merge commit; nothing saved changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none; no frame, hook or Blizzard call is touched.
- Retail, Mists and Forever: one code path for all; checked on Retail and Classic.
- Saved variables and migrations: none. Data snapshots: must not change (point 4).
- Every locale: no text.
- Background jobs that allocate: none; the loader runs once per login.
- The headless tools name the removed functions (`client-env.lua`, `options-env.lua`) and call the loader instead; both called all nine before.

### Rules nothing enforces
None.

## Needs you
None.

## Out of scope
- Loading any data later, or not at all while a feature is off.
- The content and place of the data files, and moving kinds into features.