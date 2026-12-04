# Plan: Bleeding Bloodhoof shows as no longer obtainable although players still earn it
Spec: [spec.md](spec.md). Status: done

Routine data work: one line moves between files; no code, strings or saved variables change. Parked on 2026-11-02 at Krowi's request ("put on backlog and we fix tomorrow"), before step 2.

## Files that change
- `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua:242`: the 611 line leaves `["03_00_02_S"]`.
- `DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua`, block `["03_00_02"]`, between `Ach(546)` and `Ach(662)` (ids are sorted):
  `Ach(611):IsPvP():FactionSplit(faction.Alliance, 616):Obtainable("Before", "Version", {9, 0, 1}):Obtainable("From", "Date", {2021, 12, 17}), -- Bleeding Bloodhoof`
- `DataAddons/Classic/03_WrathOfTheLichKing/AchievementData.lua`, same block, same place:
  `Ach(611):IsPvP():FactionSplit(faction.Alliance, 616), -- Bleeding Bloodhoof`
  Both files already have `local faction`; 616 stays in Shared with `FactionSplit(faction.Horde, 611)`.
- `Tests/Obtainable.lua`: scenario `data-611` (Id 611) after `data-5313`; the header line about `RecordedClassic` names it too.
- `.claude/tools/headless/snapshots/Achievements.Retail.txt` and `.Classic.txt` (line 277), and any other snapshot the move touches: regenerated with `-write`.
- `_Packaging/Changelog.md`: a Fixed line under the top (unreleased) entry, saying Bleeding Bloodhoof shows as obtainable again. `Options/Window/Changelog.lua` too if recent PRs regenerated it with each changelog line (`.claude/tools/Build-ChangelogLua.ps1`); otherwise it is left to the release.
- `docs/backlog.md`: the parked entry leaves the list.
- This folder: all three files set to `done` in the last commit.

## Order of work
1. This plan, committed.
2. **Test first:** add `data-611` with Recorded as today and Target as decided:
   - Recorded `From Version 3.0.2 own .. Before Version 9.0.1; state=Past`, RecordedClassic `From Version 3.0.2 own .. Before Version 9.0.1; state=none`;
   - Target `From Version 3.0.2 own .. Before Version 9.0.1 | From Date 2021-12-17 .. Until Date 2100-1-1; state=Current`, TargetClassic `none; state=none`.
   Run `run-tests.lua "$PWD" obtainable` for Retail and Classic: PASS, open against target. Commit `test: reproduce Bleeding Bloodhoof's state in the obtainable suite`.
3. **Fix the data:** the three data edits above. Re-run the suite, then set Recorded to Target on both clients, so the scenario diff is the behaviour change.
4. Headless `load-data.lua "$PWD" Both` clean; `snapshot-data.lua` with `-write` (and `snapshot-categories.lua`, which must stay unchanged); read the diff: 611's line on both clients, and nothing beyond what the move implies.
5. Changelog line; backlog entry removed; `Check-Repo.ps1 -ChangedOnly`.
6. `data-verifier` on 611 and 616 (ids, faction pair).
7. Commit `fix: Bleeding Bloodhoof is obtainable again on Retail` by explicit path.

## Risks
- `FactionSplit` from Shared (616) to an id now registered in the client files: the `Both` load cross-checks Shared references and would report a broken one; both clients register 611, so it should stay clean.
- The headless `obtainable` suite runs on `os.time` (`.claude/tools/headless/run-tests.lua:1589`), so the date anchor resolves as in game.
- The registries snapshot may record 611's source file; that diff is expected and reviewed, not suppressed.

## Proof
- Headless: `obtainable` green with `data-611` met on Retail and Classic; data load clean; `Check-Repo` clean.
- In game, Retail: `Deploy.ps1 -WhatIf`, deploy (naming what it replaces from peer sessions' builds), `/reload`, `/kaftest obtainable`, `/reload`, `Read-GameTests.ps1`; 611's tooltip shows the red 3.0.2 to 9.0.1 line and a green line from 2021-12-17; `Read-GameErrors.ps1` shows no new rows.
- In game, Mists: the same suite; `data-611` reads `none; state=none`.
- Then the PR against `main`, linking this folder, and `/code-review`; no taint review (data only).

## Where the build departed
- Resumed 2026-12-04. Merging `main` into the branch conflicted in this file and in `docs/backlog.md`; both took `main`'s side: this file on `main` was the branch's plus the follow-up line, and the branch's only backlog change was the parked entry, which step 5 removes anyway.
- The changelog line goes under 107.1's Fixed, the unreleased entry; `Options/Window/Changelog.lua` is left to the release, as recent PRs did.
- In game not run on 2026-12-04: Krowi was playing on Retail. It is the follow-up below.

## Results
- Headless: `obtainable` 9 passed on Retail and Classic, `data-611` open before the fix and met after, `Recorded` now equals `Target`; `load-data.lua Both` 0 problems; snapshots differ only on 611 (Retail adds the record from 2021-12-17, Classic drops the 9.0.1 window); `Check-Repo.ps1 -ChangedOnly` 0 errors.
- `data-verifier`: 611 (Alliance) and 616 (Horde) exist on Retail 12.1.7.71263 and Mists 5.5.4.71089 with the names in the comments, a correct pair, no reward text; the Shared `FactionSplit` to 611 resolves on both clients.

## Follow-ups
Check after: 2026-12-02 | parked build | parked by Krowi on 2026-11-02 to build next; resume on the local branch fix/2026-11-02-bleeding-bloodhoof (worktree .claude/worktrees/fix-2026-11-02-bleeding-bloodhoof; merge main into it first, keeping both sides of this file) from step 2, test first in the obtainable suite, until its PR merges | not yet, Check after: 2026-12-11 (checked 2026-12-04: the branch still ends at the plan commit 39dd4ba2, no PR opened) | proven 2026-12-04: built from step 2 and merged by this branch's PR
Check after: 2026-12-05 | in game | `Run-GameTests.ps1 obtainable` green on Retail 12.1.7 (611's tooltip with the red 3.0.2 to 9.0.1 line and the green line from 2021-12-17) and on Mists 5.5.4 (`data-611` reads `none; state=none`), no new `Read-GameErrors.ps1` row; then intent, spec and plan go to `done` | proven 2026-12-04: `obtainable` 9 passed on Retail 12.1.7 (`data-611` Current, from 2021-12-17) and Mists 5.5.4 (`data-611` none), 0 differences from headless, 0 addon errors in BugGrabber on either