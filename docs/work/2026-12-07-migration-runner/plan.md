# Plan: the settings migrations as one list
Brief: [brief.md](brief.md). Status: building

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
None expected.

## Results
- **Before-run** (2026-12-07, `main` ce0e2f38): headless `settings` 0 failed on Retail and Classic; `schedules` 42 and 1 passed; `options` 32 and 32 passed. The chain in memory on the 14 real saved files: 12 migrated, 2 current, all Version 3, none failed; hashes and logs kept in the scratchpad.