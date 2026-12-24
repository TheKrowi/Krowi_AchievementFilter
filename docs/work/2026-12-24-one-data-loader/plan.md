# Plan: One loader for every kind of data
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/DataLoader.lua` (new, in `Data/Files.xml` after `LoadDiagnostics.lua`): the nine descriptions (`Kinds`), `GetOrder`, `PrepareEntries`, `QueueTasks`.
- `Data/Data.lua`: the nine `Register...DataTasks` functions go; `LoadOnPlayerLogin` calls `QueueTasks("Login")` in their place.
- `DataAddons/Loaders/`: the six files for single kinds go; `PrepareEntries.lua` (new) calls the loader at the same place in the load order.
- `.claude/tools/headless/client-env.lua`, `options-env.lua`: call the loader; `run-tests.lua`: three `loader` scenarios.
- `docs/architecture.md`, `docs/codebase-analysis.md`, `docs/backlog.md`, `.claude/rules/data.md`, `.claude/skills/add-zone-data/SKILL.md`, `Tests/README.md`: say how it loads now.

## Order of work
1. A dump of the whole load on the old code, both clients, with and without tracing.
2. The loader; the same dump on the new code, compared.
3. The scenarios, the docs, lint with the snapshots, the review, the pull request.
4. The game turn, once given.

## Risks
- **An order or an argument that shifts unnoticed:** the dump lists every group and task, with the function's name and all its arguments, and every entry of the load diagnostics.
- **What reads the data before login** (`Features/EventReminders/EventOptions.lua`): the entries are prepared while the files load, as before; the dump holds the tables at that moment too.
- **Another session's transmog data and category changes:** no data file is touched, so both merge in either order.

## Proof
- Points 2 and 3, 2026-12-24: the dump on `main` (e606062e, with the Midnight transmog sets) and on this branch, byte for byte the same on Retail and Classic, with and without tracing. It ran `client-env.lua`'s `LoadFiles` and `RunPipeline` of each checkout; per client it held each registry's tables before login, each group with its tasks, the task count, the trace lines and the diagnostics.
- Points 1 and 5: `run-tests.lua "$PWD" loader`.
- Point 4: `Check-Repo.ps1` (the `data-snapshot` and `category-snapshot` rules).
- Point 6, not run yet: in game on Retail and Mists. `Get-AffectedSuites.ps1` selects none and leaves the shared load to the session. decided: special, options, features, tooltip, events, worldmap, because each reads another kind of data the loader built (categories, event toggles, a feature's data, tooltip data, events, zones); no matrix.
- No changelog line: a player notices nothing.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|