# Brief: "Required for" no longer stays missing when first asked during the login load
Asked by Krowi (maintainer), 2026-12-05. Source: the deep dive's work item 3 ([docs/backlog.md](../../backlog.md), "From the deep dive", the small window bugs), row 40 of [docs/codebase-analysis.md](../../codebase-analysis.md); finding 8 of [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe).
Status: done (2026-12-06; signed by Krowi, 2026-12-05)

## What you want and why

An achievement that is a criterion of another one (a step of a meta achievement, say) shows a **Required for** section in its tooltip and a **Required for** group in its right-click menu's Go to, listing the achievements that need it.

What a player sees today, on Retail and Mists: in the first seconds after a login or `/reload`, while the addon still walks every achievement in the background, hovering or right-clicking such an achievement shows no Required for section. That is expected while the data is not there yet, but the empty answer is kept: that achievement's tooltip and menu lack the section **until the next `/reload`**, however long the player plays. Achievements first hovered after the load are fine.

What a player sees after the fix: the section is still absent in those first seconds, and shows on the next hover (or right-click) once the load has finished. Nothing else changes.

## Done when

1. **An achievement asked during the walk gets its Required for list once the walk is done.** Shown by: a scenario in the headless `loader` suite on Retail and Classic, which starts the walk the way the login does, asks during it and after it (`Recorded` today's "empty after", `Target` the list after; after the fix `Recorded` equals `Target`).
2. **Asking before the walk starts does not start it.** Today the question itself starts the walk, ahead of the login load (`Objects/Achievement.lua:48`). Shown by: a second `loader` scenario.
3. **Asking during a Data Manager rebuild** (unticking Ignore for the logged-in character, `Features/DataManager/Characters.lua:119-120`) **gets the list too**, from the walk that finished before. Shown by: a third `loader` scenario.
4. **An achievement asked only after the walk is unchanged.** Shown by: a control scenario in the same suite.
5. **Checks:** `Check-Repo.ps1 -ChangedOnly` clean; the headless `loader` suite green on Retail and Classic; `/code-review` findings fixed or listed in the PR.
6. **In game (after the PR is opened, before its merge; owed while no client is available):** on Retail and Mists, a Required-for achievement hovered in the first seconds after `/reload` and again after the load shows the section the second time; `Run-GameTests.ps1 tooltip, menu` with no FAIL; no new `Read-GameErrors.ps1` row. Run in the joint in-game batch of the KAF sessions (Krowi, 2026-12-05: "schedule tests together with other wow sessions").
7. **The docs follow:** a `### Fixed` changelog line, row 40's status in `docs/codebase-analysis.md`.

## Root cause

`achievement:GetRequiredForIds` (`Objects/Achievement.lua:46-60`) asks the cache for its criteria list through `addon.BuildCacheAsync(callback)` and reads a local the callback fills:
- After the walk (`coFinished`), `BuildCacheAsync` calls the callback at once (`Data/AchievementCache.lua:160-165`): the list is right.
- During the walk (`coStarted`), it only queues the callback for the walk's end (`:167-171`) and returns. The local is still `{}`, so `self.RequiredForIds` is stored empty, and every later call returns that cached empty list (`Objects/Achievement.lua:51-53`).
- Before the walk, the call starts the walk itself (`:173-193`), ahead of the login load's own start (`Data/Data.lua:162-166`), and caches empty the same way.
- A Data Manager rebuild (`addon.ResetCache()` then `BuildCacheAsync`) reopens the same window while `addon.LoadState.IsCacheBuilt()` already says true, so gating on that alone would still cache empty then.

Each call also builds a table and a closure before it looks at its cache.

## Decisions

No decision for you: what the player sees is row 40's own proposal (absent during the load, shown on the next hover), with no new text.

**Decided by the session:**
- **The question goes through `addon.LoadState`.** Until `IsCacheBuilt()`, `GetRequiredForIds` returns one shared empty list that nothing stores or writes, and neither starts nor joins the walk.
- **The list is read from the last finished walk.** `Data/AchievementCache.lua` keeps the criteria list of the last walk that finished and hands it out; during a rebuild that is the previous walk's list, which holds the same Required for links. The answer is stored on the achievement only when it came from a finished walk.
- **The cached answer is checked first**, so a call after the first allocates nothing.
- **The tooltip and the menu are not refreshed** when the walk ends: the section shows at the next hover, as for every other tooltip section that waits for data.

## Rollout

1. This branch (`fix/2026-12-05-required-for`) and its worktree, the work folder.
2. The scenarios first, in the `loader` suite (`.claude/tools/headless/run-tests.lua`, `Tests/README.md`), with `Recorded` today's behaviour; commit.
3. The fix: `Objects/Achievement.lua`, `Data/AchievementCache.lua`; `Recorded` set to `Target`; the changelog and row 40.
4. The checks: `Check-Repo.ps1`, the `loader` suite on Retail and Classic, `/code-review`.
5. Push, open the PR. **Not merged** until the in-game checks of Done when 6 pass in the joint batch.

## Undo

Revert the merge commit. No saved variable, setting or locale string is touched, so nothing outlives the revert.

## Areas of concern

- Data leaving the machine, money, live devices, anything irreversible: none (a push of this branch and a PR only).
- Taint and secret values: none. No Blizzard frame, hook, event handler or protected API changes; the criteria come from `GetAchievementCriteriaInfo` inside the existing walk, unchanged. `krowi:taint-reviewer` is not needed (no GUI, hook or event code).
- Retail, Mists and Forever: the same code on every client; proven headlessly on Retail and Classic. KAF does not load on Forever yet.
- Plugins and skins on the frames involved: none; the tooltip and menu code is unchanged.
- Saved variables and migrations: none.
- Every locale: none; no new or changed text.
- The data snapshots and the headless pipeline: unchanged; the `loader` suite gains scenarios.
- Background jobs that allocate: the walk is unchanged; the fix removes an allocation per hover.
- Embedded libraries: none.
- Player-facing text: one changelog line.
- **Departure: the before-run.** The playbook asks for an in-game run of the affected suite before the fix of GUI behaviour starts. No game client is available today, so it is not run first: the `main` build's `tooltip, menu` run goes into the joint batch, before this branch's run. The bug itself is reproduced headlessly (Done when 1).

### Rules nothing enforces
- Run only the suites the change can affect (`loader` headless; `tooltip`, `menu` in game).
- The in-game before-run, here moved to the joint batch (above).

## Needs you

- Your signature on this brief. It covers: the branch and worktree, the files in Rollout, the headless runs, pushing this branch and opening its PR.
- Nothing else until the joint in-game batch: the PR waits there, unmerged; the in-game runs are scheduled with the other KAF sessions' runs and need a free PC.

## Out of scope

- Refreshing an open tooltip or menu the moment the walk ends.
- An earn appends the earned achievement's criteria to the list again (`Data/AchievementCache.lua:223-233`, `AddToCriteriaCache` at `:44-57`), so an achievement first hovered after the one needing it was earned in the same session lists that one twice until `/reload`. It is older than this bug and rare; it goes to `docs/codebase-analysis.md` as its own row.
- The other small window bugs of work item 3 (row 39, the profile switch).