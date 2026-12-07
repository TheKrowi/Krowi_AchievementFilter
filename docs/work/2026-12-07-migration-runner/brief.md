# Brief: the settings migrations as one list
Asked by Krowi (maintainer), 2026-12-07. Source: idea, Krowi's comment on the deep dive of 2026-12-04 (ranked finding 15, its *Settings store* findings: "the runner knows one migration").
Status: done (2026-12-07; signed by Krowi, 2026-12-07: "Sign"; merged before the in-game check on Krowi's word, a follow-up in plan.md)

## What you want and why
`Settings/Migrations.lua` now holds three migrations, chained by hand: each new one is a `RunN` function plus an `if Version == N-1` line in `migrations.Run`. Only migration 1 records a failure in the saved file; 2 and 3 only log it, so a failure in a player's file leaves no trace, and no failure carries a stack (`Traceback` returns the message alone). The outcome: the migrations as one ordered list walked in a loop; a step that errors stops the chain and leaves its error with a stack in one failure record; migration 1's retry after the next update works exactly as today; migration 4 is one list entry. Players see nothing new.

## Done when
1. `migrations.Steps` is the ordered list and `migrations.Run` walks it; a scenario appends a fourth step to the list and the chain reaches Version 4. Evidence: the `settings` suite headless on both clients, a new scenario `migrate-added-step`.
2. A later step that errors stops the chain: Version stays at the step before, the steps after it do not run, its failure is in `KrowiAF_Settings.MigrationFailed` with the step's number and the error with a stack, no chat line; the next load runs it again and the record goes once it passes. Evidence: a new scenario `migrate-step-errors`, written before the change with `Recorded` set to today's behaviour (Version stays, no record) and `Target` to this.
3. Migration 1's error record carries the stack too (`migrate-errors` reads it), and its retry is unchanged: the scenarios `migrate-fixture`, `migrate-twice`, `migrate-fails`, `retry-keeps-live-changes`, `migrate-errors`, `unread-blocks-clear`, `first-install`, `saved-data-steps`, `drop-data-manager-window`, `drop-filter-flags` give the same lines as before (before-run on `main` ce0e2f38: `settings` 0 failed on both clients).
4. The same results on real files: the whole chain run in memory on the 14 saved files under `H:\World of Warcraft\*\WTF` (12 of them still in the old format) gives the same result, Version, log and hash of every saved variable before and after; `settings-dryrun.lua` prints the same lines. Nothing is written to those files. Evidence: the two outputs diffed (kept in the scratchpad, never committed).
5. The `schedules` and `options` suites headless (they load the runner) and the baseline fixtures unchanged (`git diff` on `.claude/tools/headless/fixtures` empty).
6. A `/reload` on Retail and on Mists with this build loads without a Lua error (`Read-GameErrors.ps1`), when the PC is free.
7. `Check-Repo.ps1 -ChangedOnly` 0 errors; the header comment and the comment above `Run` name all three migrations and how to add one.

## Decisions
- **Where a later step's failure goes in the saved file** (for Krowi). Today only migration 1 writes `MigrationFailed`; 2 and 3 leave nothing.
  - *Recommended:* the same `MigrationFailed` record, with a new field `Step` (the step's number; absent means 1, as every record already in players' files has none). A file a player sends then shows which step failed and where. The field exists only while a step is failing; migration 1's other fields stay as they are.
  - *Instead:* a later step's failure only in the session's debug log, with the stack; the saved file stays exactly as today. A failure reported from a player's file then still shows nothing.
  - Without a decision: the restructure can't give the later steps any record that survives the session.
  - Answer (Krowi, 2026-12-07: "Same record, add Step"): the same `MigrationFailed` record with `Step`.
- **A later step that fails runs again at the next load** (decided by the session; the task keeps the wait-for-update for migration 1 only): as today for 2 and 3. Their steps are safe to run twice, so trying again costs nothing.
- **No chat line for a later step** (decided by the session): the line "Some of your settings could not be moved to the new format..." is about migration 1 and would be false for the others, so only migration 1's failure sets `migrations.Failed`. A later step's record carries no `Touched`, so the store does not start tracking the player's changes for it (`Settings/Store.lua`, `Load`).
- **The stack** (decided by the session): taken in the `xpcall` handler with `debugstack`, as `Data/AchievementCache.lua` does; the debug log keeps the message only, the record holds the stack. Headless, the runner's files get a `debugstack` stub in `settings-store.lua`, not a branch in the shipped code.
- **The chain advances on `Version`** (decided by the session): after each step the loop reads `KrowiAF_Settings.Version` again (migration 1 replaces the table) and stops unless the step reached its own number. With clearing off migration 1 sets no Version, so 2 and 3 do not run, as today (`migrate-twice`). Migration 1 stays as it is behind a thin list entry; the generic entry sets Version for the plain steps.

## Rollout
1. The scenarios `migrate-step-errors` (Recorded = today) and `migrate-added-step` (no list today: Recorded = an error) in the `settings` suite, run red-free on `main`'s code.
2. `Settings/Migrations.lua`: the list, the loop, the record, the stack; `settings-store.lua`: the stub. `Recorded` set to `Target`.
3. Headless `settings`, `schedules`, `options` on both clients; the real-file run and the dry run diffed; `Check-Repo.ps1`.
4. Deploy to Retail and Mists, `/reload`, `Read-GameErrors.ps1` (when the PC is free).
5. `/code-review`; PR; merge.

## Undo
Revert the PR. The saved shape is the same as today except a `Step` field in a failure record; the old code ignores it (it reads `MigrationFailed` only while Version is 0, where `Step` is absent or 1), and a later step's record left behind is harmless: the old code runs that step again at every load and never reads the record.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none. The real saved files are only read, in memory.
- Taint and secret values: none; the runner runs at `ADDON_LOADED` on plain tables and calls no Blizzard frame.
- Retail, Mists and Forever: the same file on every client; Forever does not load KAF yet.
- Plugins and skins: none.
- Saved variables and migrations: the subject. No migration is added; the only new saved field is `Step`, written only on a failure.
- Every locale: no new text.
- Data snapshots and the headless pipeline: untouched; the fixtures stay as they are.
- Background jobs: none; the runner runs once per load.

### Rules nothing enforces
- Only the suites the change can affect run (`settings`, `schedules`, `options`): no tool knows which suites a change reaches.

## Needs you
- The decision above, then the signature.
- One click in the game only if the kit is refused (Chrome Remote Desktop holding the front).
The signature covers: the branch `feature/2026-12-07-migration-runner`, the files above and this work folder, the headless suites, lint and real-file runs, a deploy and `/reload` on Retail and Mists, the push, the PR and its merge.

## Out of scope
- `KrowiAF_SavedData`'s shape and owner (the sibling session's half of the deep dive's finding).
- New migrations; migration 1's check and retry logic.
- The deep dive doc.