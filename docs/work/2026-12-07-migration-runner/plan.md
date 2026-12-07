# Plan: the settings migrations as one list
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Settings/Migrations.lua`: `migrations.Steps` (the ordered list), the loop in `migrations.Run`, one failure record (`Step`, `AddonVersion`, `Error` with a stack), `Traceback` with `debugstack`; `RunFirst` and `Retry` unchanged behind list entry 1; the header comment and the comment above `Run`.
- `.claude/tools/headless/settings-store.lua`: the runner's files load with a `debugstack` stub (Lua 5.1's `debug.traceback`).
- `.claude/tools/headless/run-tests.lua`: the scenarios `migrate-step-errors` and `migrate-added-step`; `migrate-errors` reads the stack.

## Order of work
1. The two scenarios on `main`'s code, `Recorded` set to what it does today.
2. The runner; `Recorded` set to `Target`.
3. Headless `settings`, `schedules`, `options` on both clients; the real-file run (`migrate-hash.lua` in the scratchpad) and `settings-dryrun.lua` diffed against the before-run; `git diff` on the fixtures; `Check-Repo.ps1 -ChangedOnly`.
4. Deploy to Retail, `/reload`, `Read-GameErrors.ps1`; the same on Mists (when the PC is free).
5. `/code-review`; PR; merge.

## Risks
- Migration 1's retry changes: its body is not touched, and the ten migration scenarios must give the same lines.
- 2 and 3 running with clearing off (no Version): the loop stops unless Version reached the step's number (`migrate-twice`).
- A later step's record starting the store's touch tracking or the chat line: no `Touched` field, `migrations.Failed` set only by migration 1 (`migrate-step-errors` reads both).
- `debugstack` missing headless: the stub; in game, the `/reload` on both clients.

## Proof
- Done when 1: `settings/migrate-added-step` met.
- Done when 2: `settings/migrate-step-errors` met.
- Done when 3: `settings` 0 failed on both clients, `migrate-errors` reads the stack.
- Done when 4: the before and after outputs of the real-file run and the dry run identical.
- Done when 5: `schedules` and `options` as the before-run; fixtures diff empty.
- Done when 6: `Read-GameErrors.ps1` 0 errors after the `/reload` on Retail and Mists.
- Done when 7: `Check-Repo.ps1 -ChangedOnly` 0 errors.

## Follow-ups
- Check after: 2026-12-08 | Done when 6 | this build loaded on Retail and Mists (a `/reload`, or the release gate's in-game run), `Read-GameErrors.ps1` 0 errors from `Settings/Migrations.lua`; merged without it on Krowi's word (2026-12-07: "merge without, tests come later") | proven on Retail 2026-12-07: `Settings/Migrations.lua` from `main` e106db43 copied into the Retail install (beside a peer's unmerged timeline files), Krowi reloaded twice; BugGrabber written 10:00:12 with the saved file, 0 Krowi_AchievementFilter errors since 09:00; `KrowiAF_Settings` at Version 3, no `MigrationFailed`. Mists goes to the release gate's in-game run (Krowi, 2026-12-07: "no mists test now, that's for release")

## Results
- **Before-run** (2026-12-07, `main` ce0e2f38): headless `settings` 0 failed on Retail and Classic; `schedules` 42 and 1 passed; `options` 32 and 32 passed. The chain in memory on the 14 real saved files: 12 migrated, 2 current, all Version 3, none failed; hashes and logs kept in the scratchpad.
- **Step 1** (2026-12-07): on `main`'s code `migrate-step-errors` gave `first=current version=1 record=none chat=no step3=not-run / again: migrated version=3 record=none`, `migrate-added-step` `no list`, `migrate-errors` `stack=no`: recorded, targets open.
- **Steps 2-3** (2026-12-07): `settings` 28 / 0 / 0 on Retail and Classic, 0 open; the 25 older scenarios give the same lines as the before-run except `migrate-errors`' new `stack=yes`. `schedules` 42 and 1, `options` 32 and 32, output identical to the before-run. The real-file run: 13 of 14 identical to the before-run; the live Retail file was rewritten by the game at 09:46, so `main`'s runner and this branch's were run on the files as they are now: all 14 identical (result, Version, log, hash). `settings-dryrun.lua` on the 14: identical lines (time aside). Fixtures: no diff. `Check-Repo.ps1 -ChangedOnly -Luals`: 0 errors, the changelog warning only (no player-visible change, brief).
- **Review** (`/code-review`, 2026-12-07): four minor findings, all fixed: a runner env per Runner, the `debugstack` stub in the whole-boot env too, `RunStep` reads `sv.Settings` after the step, only entry 1 may be `Own`. `krowi:taint-reviewer` not run: no GUI, hook, event handler or protected API in the change (`REVIEW.md`, pass 3).