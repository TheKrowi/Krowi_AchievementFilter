# Plan: a filters suite, then the filter and search bugs
Brief: [brief.md](brief.md). Status: done

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Tests/Filters.lua` (new): the scenarios, shared by `/kaftest filters` and the headless runner; its in-game environment (Ready on the cache build, the achievement window loaded for the radio steps).
- `Tests/Files.xml`: `Filters.lua` registered.
- `.claude/tools/headless/run-tests.lua`: `suites.filters` on a whole-addon load of its own (`options-env.lua` `New`), with the game's `GetAchievementInfo`, `GetAchievementNumCriteria` and `GetAchievementCriteriaInfo` modelled for the real ids; the header's suite list.
- `Tests/README.md`: the suite's row. `.claude/release-gate.ps1`: `filters` in the suite list (harness, signed).
- `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua`: the seam `KrowiAF_SearchBoxFrameMixin.GetResults` (suite commit); `IsExcluded`; the criteria query without the prefix; results sorted by name then id; "Only search filtered" on the all-tabs filters when there is no category or tab.
- `Filters.lua`: one Earned By completion function, used by `Validate`, the counts and the Completion sort; the collapse flag in a local; `Ignore` out of the saved profile (D1 B).
- `Globals.lua`: `GetAchievementNumbers` counts with that completion.
- `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua`: an Earned By pick recounts every tab and redraws; a radio never writes `Refresh = false`; `Refresh` out of the saved profile (D1 B).
- The other readers and writers of `Refresh` (D1 B): `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua`, `Data/Data.lua`, `Gui/Gui.lua`.
- `Settings/Migrations.lua`: migration 3 deletes `Refresh` and `Ignore` from every saved filter profile; its scenarios in the `settings` suite (`run-tests.lua`).
- `_Packaging/Changelog.md` (107.2, Fixed), `docs/backlog.md` (item 2), `docs/codebase-analysis.md` (rows 36, 37, 38, 50, 56).

## Order of work
1. The suite (one commit): every bug scenario `Recorded` with today's behaviour; headless `filters` green on Retail and Classic with the bug scenarios open. This commit is the in-game before-run's build.
2. Fix: search's `IsExcluded` (row 36).
3. Fix: Earned By's completion in the counts and the Completion sort, the recount on an Earned By pick, and a radio no longer writing `Refresh = false` (rows 37, 50, D2 B).
4. Fix: Search Criteria's query and the results' order (row 38).
5. Fix: `Validate`'s collapse flag (row 50).
6. Fix: "Only search filtered" without a category or tab (row 50).
7. Fix: `Refresh` and `Ignore` out of the saved profile, migration 3 (D1 B, row 50).
8. Docs: changelog, backlog, analysis rows.
9. Checks: the suites below, `Check-Repo.ps1`, `krowi:taint-reviewer`, `/code-review`; findings fixed or listed.
10. Push, open the PR, do not merge.

## Risks
- **A scenario that changes the player's settings in game** (Earned By, the search toggles, Only search filtered, the Watch List's Ignore filters, a placeholder setting, an achievement's category for one step): each step sets them through one helper that puts every one back after a `pcall`, also on an error. An error is covered, a script the game cuts short ("script ran too long") is not: so in game the scenarios run one per frame (`addon.Tests.Async`), and the criteria cache is built first in a frame of its own with nothing changed. A cut inside one scenario stays possible (a full search scan with a setting changed); accepted, and checked after every in-game run (below).
- **The search's order scenario on a hash order:** with few matches a random order can come out sorted by chance; the queries match thousands headlessly, and in game a step with fewer than two matches skips with its reason.
- **The criteria cache in game:** a criteria search builds it once over every achievement, as a player's first criteria search does; the cost is the player's own.
- **Changing what `Validate` returns:** `Api/`, plugins and `Tests/Plugins.lua` call it; its signature and return codes stay.
- **Migration 3 next to other work:** checked 2026-12-05, neither peer branch touches `Settings/Migrations.lua` or `Settings/Store.lua`; recheck before the PR.

## Proof
- Done when 1-5: `lua.exe .claude\tools\headless\run-tests.lua "$PWD" filters` on both clients: every scenario PASS; after the fixes every target met.
- Done when 6: the same for `progress`, `earned`, `special`, `navigation`, `plugins`, `settings`; `Check-Repo.ps1 -ChangedOnly` 0 errors.
- Done when 7-8: the review agents' reports; the PR link.

## In-game runs, owed (the client is not available to this session)
Krowi, 2026-12-05: the in-game tests are scheduled together with the other WoW sessions' runs, not in a client start of their own. The batch plan is in the shared notes folder of this group of sessions (`in-game-runs.md`); one client at a time, and each client has one AddOns folder, so the branches deploy one after the other within a client start.
- **Before-run, Retail:** deploy the suite commit (`8f208998`) with the one-scenario-a-frame commit of `Tests/Filters.lua` and `run-tests.lua` cherry-picked onto it (test files only, no fix), and `Run-GameTests.ps1 filters`; no FAIL, every difference from headless explained.
- **After every in-game `filters` run:** `Read-GameErrors.ps1` shows no "script ran too long" from `Tests/Filters.lua`; if it does, check by hand (Options and the filter menu) that Earned By, the search toggles, Only search filtered achievements, the Watch List's Ignore filters and Show placeholders are as before the run. The affected suites' before-run (`progress, earned, special, navigation, plugins`) runs on `main`'s build and can share the other sessions' `main` run.
- **After the fixes, Retail then Mists:** deploy the branch, `Run-GameTests.ps1 filters, progress, earned, special, navigation, plugins`; `Read-GameTests.ps1`; `Read-GameErrors.ps1` no new or bumped row.
- **Settings check:** `.claude/tools/Compare-SavedSettings.ps1` on Krowi's real files after the first login on the branch (migration 3 ran).
- The PR merges only after these.

**Outcome, 2026-12-06 (overnight batch, slot 4, Krowi's go; every line green):**
- Before-run on `main` 3c714ace, Retail 12.1.7: `progress` 6/0, `earned` 13/0, `special` 27/0 (3 skipped), `navigation` 10/0 (1 skipped), `plugins` 0/0 (2 skipped: no Zygor on the kit's character).
  - The first attempt was cut at the end of `special` by a "script ran too long" in `main`'s own recount (`Options/Layout.lua` Show Sub Categories set → `GetAchievementNumbers`, row 55), inside the suite's teardown after it had put everything back. The saved Watch List, excluded achievements and sub-category settings showed nothing left changed. `special` and `navigation` were run again: green.
- Before-run build (`8f208998` + the cherry-picked `a8f2486e`, throwaway worktree), Retail: `filters` 13/0, 10 open, 0 differences from headless, no new error.
- Branch head `0bca02f9` (`main` with #467 merged in), Retail 12.1.7: `filters` 13/0, 0 open, 0 differences; `progress` 6/0, `earned` 13/0, `special` 27/0 (3 skipped), `navigation` 10/0 (1 skipped), `plugins` skipped as above. No new or bumped BugGrabber row, and no "script ran too long" from `Tests/Filters.lua`.
- Branch head, Mists 5.5.4: `filters` 13/0, 0 open; `progress` 6/0, `earned` 13/0, `special` 27/0 (3 skipped: the calendar model, headless only), `navigation` 11/0, `plugins` 1/0. 0 BugGrabber rows.
- Settings, per client: a snapshot with the client closed, then the first login on the branch. Retail and Mists: `KrowiAF_Settings.Version` went from 2 to 3 on the account the kit logged in with, and every saved `Refresh`/`Ignore` went from the filter profiles (several before, 0 after). `Compare-SavedSettings.ps1` showed the files the same, and every option, filter profile and search profile the same (`-Options -Live` against the snapshot), on all five Retail accounts and the Mists account.
- `main` then gained the event timeline (#470), so it was merged in (3f5a44eb) and the runs were repeated on that build. Retail: `filters` 13/0, `progress` 6/0, `earned` 13/0, `special` 27/0 (3 skipped), `navigation` 10/0 (1 skipped).
  - In that same run `timeline`, the last suite in the chain, was cut by "script ran too long" in its put-back (`Tests/Timeline.lua` `Restore`, `Settings.SetEntry` per event). The in-game runner starts each suite from the previous one's end in the same script, so a long chain of synchronous suites can run out of time. That is not this branch's code. It left five event reminder toggles of the logged-in account on (world events 5896 and 7104, widget events 4731, 4987 and 5323). The session put them back into the saved file with the client closed, and checked that every saved setting outside the filter profiles matches the snapshot again, the version aside.
  - `timeline` then ran on its own: Retail 29/0 (2 skipped), Mists 16/0 (2 skipped), each restoring everything.
- The same build on Mists: `filters` 13/0, `progress` 6/0, `earned` 13/0, `special` 27/0 (3 skipped), `navigation` 11/0. 0 BugGrabber rows, and the settings match the snapshot, the version aside.

## Progress
- 2026-12-05: brief signed (b65efa53).
- 2026-12-05: the suite (8f208998, the before-run's build): 13 scenarios, 10 targets open, green headlessly on Retail and Classic.
- 2026-12-05: fixes, each flipping its scenarios: 5d0f1cd2 (row 36), 5938bfc5 (row 37, D2, the radio's `Refresh = false`), 6c8e005e (row 38), aa1109b3 (`Validate`'s collapse flag), 1df1501b (uncategorised search), c632fdfe (D1 B: the register, the Watch List view, migration 3 with `drop-filter-flags`; the `settings` suite's five version labels now read 3). Docs in 7d55d44c.
- 2026-12-05: **decided by the session, beyond the brief:** `RefreshFilters` marks every tab for a recount on a filters profile switch, since the new tables' counts are not the old ones'. It has no effect in the window today: its tab buttons keep the old profile's tables (found by the code review, now row 60 of `docs/codebase-analysis.md`, renumbered from 59 when `main`'s row 59 merged in, left to the profile-switch work).
- 2026-12-05: headless green on Retail and Classic: `filters` 13/0 (0 open), `settings` 23/0, `store`, `progress`, `earned`, `special`, `navigation`, `plugins`, `options`, `features`. `Check-Repo.ps1 -ChangedOnly` 0 errors.
- 2026-12-05: `/code-review` (high): four findings. The search sort now reuses the name a name match already holds; the recount on a profile switch recorded above; the stale tab buttons pre-date this work (row 60); `IsEarned`'s settings lookup per call left as it is (foreground only, row 55's count path).
- 2026-12-05: PR [#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468) opened, not merged: it waits for the batched in-game runs. Then, on review of the risks: in game the suite runs one scenario a frame, the criteria cache first (a script cut short between a set and its put-back); `Check-Repo.ps1` on the whole tree and the `loader` suite added to the proof.
- 2026-12-05: `krowi:taint-reviewer`: no hazard; every write lands on addon state, the Blizzard calls are reads, and the suite's `AchievementFrame_LoadUI()` is the call `progress`, `earned`, `escape` and `navigation` already make.

- 2026-12-06: `main` (#467) merged into the branch (0bca02f9): the changelog takes both lines, and the tab-buttons row becomes row 60 behind `main`'s row 59. Headless green on both clients (`filters`, `settings`, `store`, `loader`, `progress`, `earned`, `special`, `navigation`, `plugins`, `tooltip`, `menu`, `options`, `features`).
- 2026-12-06: the owed in-game runs are green on Retail and Mists (above). PR merged on that evidence.

- 2026-12-06: `main` with the event timeline (#470, #471) merged in (3f5a44eb); headless green on both clients (the suites above plus `timeline`, `popups`, `events`, `schedules`, `memory`; `memory`'s two open targets are on `main` too), and the in-game runs repeated on that build (above).

## Follow-ups
- The in-game runner chains synchronous suites in one script, so a long `/kaftest run` can be cut by "script ran too long" (tonight: `special`'s teardown on `main`, `timeline`'s put-back on this branch). A cut in a put-back leaves the player's settings changed. Added to `docs/backlog.md`: start each suite in a frame of its own (`C_Timer.After(0)` between suites in `Tests/Tests.lua`). A note for Krowi's own files: a version-2 build (`main` before this merge, an older branch) that runs after a version-3 login may save the Watch List's Ignore flag into a filter profile again, and migration 3 does not run twice. That can only happen on a dev machine before the release.