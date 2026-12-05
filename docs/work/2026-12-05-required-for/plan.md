# Plan: "Required for" no longer stays missing when first asked during the login load
Brief: [brief.md](brief.md). Status: building

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Data/AchievementCache.lua`: `FinishCache` keeps the criteria list of the walk that just finished; `addon.GetBuiltCriteriaCache()` hands it out (nil before the first walk has finished). During a rebuild it is the previous walk's list.
- `Objects/Achievement.lua:46-60`: `GetRequiredForIds` checks its cached answer first; until `addon.LoadState.IsCacheBuilt()` (and a finished list exists) it returns one shared empty list, stores nothing and does not call `BuildCacheAsync`; else it builds its list from the finished list and stores it.
- `.claude/tools/headless/run-tests.lua`: four `loader` scenarios and their reads.
- `Tests/README.md`: the `loader` line names them.
- `_Packaging/Changelog.md` (`### Fixed`), `docs/codebase-analysis.md` (row 40's status; a new row for the duplicate on earn).

## Order of work
1. **Scenarios first** (one commit), in the `loader` suite, each on a client of its own with the real `Data/LoadState.lua`, `Data/AchievementCache.lua` and `Objects/Achievement.lua`; achievement 1 is a criterion (type 8) of achievement 2, the walk yields after each achievement (a stepping `debugprofilestop`), and is resumed through the helper frame's `OnUpdate`; the walk's finish triggers `TriggerOnCacheBuilt` the way `Data/Data.lua:150-166` does.
   - `required-for-during-walk`: ask achievement 1 during the walk, then after it. Recorded `during=0 after=0`, Target `during=0 after=1`.
   - `required-for-before-walk`: ask before the walk starts; whether the walk started. Recorded `walk=started`, Target `walk=not started`.
   - `required-for-during-rebuild`: walk done, `ResetCache` + `BuildCacheAsync` (the Data Manager's rebuild), ask during it, then after it. Recorded `during=0 after=0`, Target `during=1 after=1`.
   - `required-for-after-walk` (control): ask only after the walk. Recorded and Target `after=1`.
   Headless `loader` on Retail and Classic: PASS with the targets open.
2. **The fix** (one commit): `AchievementCache.lua`, `Achievement.lua`; run once with the old `Recorded` to see the three FAIL, then `Recorded` = `Target`.
3. **Docs** (one commit): changelog, `codebase-analysis.md`, `Tests/README.md`.
4. `Check-Repo.ps1 -ChangedOnly`, headless `loader` on both clients; `/code-review`.
5. Push, open the PR; **not merged** until the owed in-game checks pass.

## Progress
- 2026-12-05: brief signed by Krowi. Scenarios committed first (ed5b8de3): headless `loader` on Retail and Classic, 17 passed with the three `required-for-*` targets open (`during=0 after=0`, `walk=started after=0`, `during=0 after=0`), the control met.
- 2026-12-05: fix (c3b1ffe8). Run once with the old `Recorded`: the three FAIL with their targets met; then `Recorded` = `Target`. `loader` 17 passed, 0 failed, 0 open on Retail and Classic; `tooltip` (4 Retail, 2 Classic) and `menu` (8 and 8) green; `Check-Repo.ps1 -ChangedOnly` 0 errors, 0 warnings.
- 2026-12-05: `/code-review` (high): one text finding fixed (the changelog line names the right-click too); two older findings recorded, not fixed here: a walk that errors leaves a partial list (added to row 41), and an earn duplicates criteria (row 59). `krowi:taint-reviewer` not run: no GUI, hook, event or protected-API code changed.
- 2026-12-06, slot 1 of the joint overnight batch (Krowi asleep; each client started after `-State` read 340 s and 1013 s idle): the owed in-game checks below, all green. The base build is `main` at f35c4534 (the PR's base, `origin/main`): this branch with `Data/AchievementCache.lua` and `Objects/Achievement.lua` at f35c4534, the only shipped files the branch changes.
  - **Check 2, the hover during the load**, done by a scratch addon outside the repo (`KafProbe`, removed after): armed for one login or `/reload`, it opens the window on 1676 (Loremaster of Eastern Kingdoms, a criterion of The Loremaster) as soon as the load allows, shows the row's tooltip through `ShowTooltip` (what a hover calls) and reads whether "Required for" is in it; 60 s later it asks again, then asks 1678 (Loremaster of Kalimdor) for the first time as the control.
    | Client | Build | First ask | 60 s later | Control 1678 |
    |---|---|---|---|---|
    | Retail 12.1.7 | base | 2.3 s: absent | absent (the bug) | shown |
    | Retail 12.1.7 | branch | 2.2 s: absent | **shown** | shown |
    | Mists 5.5.4 | base | 0.8 s: absent | absent (the bug) | shown |
    | Mists 5.5.4 | branch | 0.9 s: absent | **shown** | shown |
  - **Check 1, the before-run on the base build** (Retail): `tooltip` 4 passed, `menu` 8 passed, 0 failed, 0 differences from the headless run.
  - **Check 3, this branch**: Retail `tooltip` 4 and `menu` 8 passed, Mists `tooltip` 2 and `menu` 8 passed, 0 failed, 0 differences; `Read-GameErrors.ps1 -Hours 1 -All` 0 errors on both clients (Retail's two older KAF rows are from 2026-12-05 15:29, a session without the addon).
  - Both clients quit; Retail and Mists AddOns left holding f35c4534's build. Mists held another session's build before (the event timeline files), replaced by this run.

## Risks
- **A headless suite stubbing the cache or the load state** (`run-tests.lua` 1630, 1735, 1800, 4446) reaching `GetRequiredForIds` without `addon.GetBuiltCriteriaCache`: no suite calls `GetRequiredForIds` today (grep); the `loader` scenarios load the real files.
- **The shared empty list written to by a caller:** both callers (`Gui/AchievementTooltip/RequiredFor.lua`, `Features/RightClickMenu/RequiredFor.lua`) only read `#` and iterate.
- **The order inside the walk's end:** `FinishCache` keeps the list before it calls the finish callbacks, and `IsCacheBuilt` turns true inside them, so the list exists whenever `IsCacheBuilt` is true.

## Proof
- Done when 1-4: `lua.exe .claude\tools\headless\run-tests.lua <checkout> loader` on Retail and Classic: the four `required-for-*` lines PASS with `met`.
- Done when 5: `Check-Repo.ps1 -ChangedOnly` clean; `/code-review` findings in the PR.
- Done when 7: the diff.

## Owed in game
No game client was available on 2026-12-05. These run in the joint in-game batch of the KAF sessions (Krowi, 2026-12-05: "schedule tests together with other wow sessions"; the batch notes are in the parent session's shared notes folder, `owed-ingame-runs.md`):
1. Before-run on `main`'s build: `Run-GameTests.ps1 tooltip, menu` on Retail.
2. This branch, Retail then Mists: `Deploy.ps1 -WhatIf`, deploy, `/reload`, and within the first seconds hover an achievement that is a criterion of a meta (a Required-for achievement) while the load runs; hover it again after the load: the section shows the second time (`Send-GameInput.ps1 -Screenshot` of both).
3. This branch, Retail then Mists: `Run-GameTests.ps1 tooltip, menu`, no FAIL; `Read-GameErrors.ps1`, no new row.

## Follow-ups
Proven 2026-12-06: Done when 6 | the joint in-game batch ran the three owed checks above on Retail and Mists, all green (Progress); then the PR merges