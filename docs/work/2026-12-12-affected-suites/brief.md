# Brief: a tool picks the in-game test runs from the diff
Asked by Krowi (maintainer), 2026-12-12, through the session that started this one. Source: idea (why a feature PR needs about 40 minutes of in-game runs).
Status: signed (Krowi, 2026-12-13: "Signed", which also confirms the reading of D2)

## What you want and why
A feature PR runs four suites on Retail and Mists, then the whole matrix on both: about 40 minutes of game time. A colleague runs only the tests that touch the changed code. This repo already says "only the suites the change can affect" (`docs/sdlc-playbook.md`, *Feedback loop*), but nothing tells a session which ones; its own table of rules nothing enforces says so: "No tool knows which suites a change can reach". So each session guesses, and the features rule (`.claude/rules/features.md`) asks for the whole matrix on every feature PR regardless.

Krowi's rule (2026-12-12): "i just want tests specifically for code parts and these should only run during dev if code changes, a full suite before a release". The outcome: one command, run when the code is done, reads the branch's diff and prints which suites to run in game, on which client, and which matrix steps, each with its reason. What it cannot place, the session working the item decides. The release gate keeps the full set.

What the time is today (`docs/work/2026-11-12-matrix-run-length`): a matrix step takes about 2 minutes with every feature on or off and about 1 minute with one feature alone; six steps make about 9 minutes per client. The rest is client starts and the suites themselves. The headless side needs no narrowing: the Stop hook already runs every headless suite on every turn, in about 30 s.

## Done when
1. **The tool.** `.claude/tools/Get-AffectedSuites.ps1` reads the branch's changes against `main` (committed, uncommitted and new files) and prints, always in this order:
   - **In game, per client** (Retail, then Mists): the suites to run, each with its reason, and a `Run-GameTests.ps1` line that runs them; or "nothing to run" and why.
   - **Matrix, per client:** the steps and suites and a `Run-GameTests.ps1 -Matrix` line; or "no matrix" and why.
   - **Headless:** the suites the change reaches, as information.
   - **For the session to decide:** each change the tool cannot place (D2), with why.
   - **Selects nothing:** the changed paths that run nothing in game (docs, data, the harness under `.claude/`, `Run-GameTests.ps1` included), with why. The in-game runner `Tests/Tests.lua` is not among them: it is the session's to decide (Done when 2).

   It learns what each suite reaches by running every headless suite under a call hook, from a wrapper around the headless runner (`.claude/tools/headless/coverage.lua`), and recording which functions each one runs (D1), plus a declared file, `.claude/tools/Get-AffectedSuites.reach`, for the steps that only run in game. Everything else it does (the base of the diff, an empty diff, renames, data and locale files, the runner's arguments, the release gate's record) is the spec in `plan.md`. Evidence: `.claude/tools/Test-AffectedSuites.ps1`, a fixture per rule of that spec, every one passing.
2. **What the session decides** (D2). The changes the tool cannot place (the `.toc`, a `Files.xml`, `Libs/`, the in-game runner, a deleted Lua file, code no suite runs) select no suite by themselves. The session reads each one, picks the suites to run for it, or none, and records "decided: <suites or none>, because <reason>" in its `plan.md`. Evidence: the playbook and `Tests/README.md` say so (Done when 5).
3. **The narrowed matrix** (D3). The tool picks all on, all off and each changed feature alone, or every step for the feature registry and the slots, or no matrix. On a client where it picks steps, the suites are those it selected for that client plus `features`; a client where it picks no step (D5: no suite there runs the feature) runs no matrix. `/kaftest matrix` and `Run-GameTests.ps1 -Matrix` take those steps and suites; with no arguments the whole matrix runs as today, and the release gate takes only a whole one. Evidence: new `runner` scenarios, and one narrowed matrix run on Retail, green.
4. **Proven on past merges.** The tool runs on each merge's own tree, with the diff of its branch:
   - `cab85000` ([#522](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/522), event reminder lists): the session ran `events, popups`; the fix's scenario is in `events`, both clients;
   - `b2090098` ([#530](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/530), tabs every profile, shared core): the session ran `options`; the scenario is in `options`, both clients;
   - `e68652d1` ([#515](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/515), timeline on Mists): the session ran `timeline, tracking`; the scenario is in `timeline`, on Mists;
   - `0d852611` ([#534](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/534), data only): no in-game suite.

   The tool runs from this branch against each merge's tree (`-Root`), with the merge's first parent as the base, and measures that tree's own headless suites. The check that makes it mean something: each fix was built test first, so the suite holding its scenario is known. With the merge's test changes left out of the diff, the tool must still pick that suite on each client named. A miss, also one D5 would explain, fails the proof and goes to Krowi before any rule changes (*Needs you*); work on the rest goes on meanwhile. `plan.md` records per merge what the tool picks, what the session ran, why each added or dropped suite differs, and the in-game minutes against what was run.
5. **Wired in.** `.claude/tools/README.md` documents the tool, the wrapper and the `.reach` file. The playbook's *Feedback loop* names the tool, and its row "Run only the suites the change can affect" under *Rules nothing enforces* becomes "A session runs what `Get-AffectedSuites.ps1` printed and what it decided for the changes listed for it (recorded in `plan.md`), plus what a rule asks of its kind of change". `Tests/README.md` (*Which suites to run*, *The matrix run*) and `.claude/rules/features.md` (D4) follow. Evidence: the diff.
6. `Check-Repo.ps1` reports 0 errors, and the headless suites pass.

## Decisions
- **D1: Where the tool learns what each suite reaches.**
  - (A) Measured from the headless runs, plus a short declared file for what only the game runs. Nothing to maintain for most code; about 2 minutes to measure a tree, kept until the code changes; it also shows changed code no suite runs.
  - (B) Each suite declares the paths it covers: fast, but the lists drift and a missed path silently drops a suite.
  - (C) The kit's symbol map: too coarse, a change in `Gui` selects nearly everything.
  - **Answer** (Krowi, 2026-12-12): "D1a".
- **D2: What a change the tool cannot place runs.**
  - (A) Every in-game suite. (B) Nothing, with a warning.
  - **Answer** (Krowi, 2026-12-12): "d2 we should have an agent work on this". Read as: neither; the session working the item reads each such change and picks the suites for it, recording why in `plan.md` (Done when 2). The full set runs before a release anyway.
- **D3: Narrowing the matrix for a feature PR.**
  - (A) The PR runs all on, all off and each changed feature alone, with the affected suites plus `features`; the release gate keeps the whole matrix. A feature that is off makes nothing (the `features` suite proves it), so the other features' alone steps cannot see the change. Cost: a problem only another feature's alone step would show is found on release day, not at the PR.
  - (B) Keep the whole matrix on every feature PR, about 9 minutes per client.
  - **Answer** (Krowi, 2026-12-12): "d3a".
- **D4: The features rule follows the tool.** Decided by the session (Krowi, 2026-12-12: "an agent should decide about this, this is something i should not touch"): `.claude/rules/features.md` asks for the matrix steps and suites the tool prints, and keeps its other proofs (the `features` suite headless, the boundary rule, every text in all 11 languages, memory after login with the feature off and on). Keeping the whole matrix on every feature PR would run tests the change does not reach, which Krowi's rule leaves to the release.
- **D5: Clients.** Decided by the session, on the same rule: a client runs nothing when no suite reaches the change on it, and the tool says so. A change only Retail's code path runs (the transmog tooltip, Blizzard's event scheduler) then runs on Retail only. It trusts the headless Mists model to call what the Mists client calls; the release gate's full runs on both clients catch what it misses.
- **Decided by the session:** the tool's rules (which change goes where, the matrix pick, the runner's arguments, the measurement's failures and where it is kept) are the spec in `plan.md`, which the signature approves. The main ones: the measurement is made on the tree being tested, never committed; function level inside functions and file level for top-level code, since top-level code runs at every load (changed after the signature, below); data and locale files follow their own rule (data: no in-game suite, as today; locales: `help`); the printed lines run suites whole; `Test-AffectedSuites.ps1` runs by hand and in the PR, not on every turn.

- **D6, after the signature: code every boot runs.** The proofs (`plan.md`, *Results*) showed the tool picking 8 suites for #522 and 14 for #530 where the sessions ran 2 and 1, because every suite that starts the whole addon runs a file's top level and the functions every start calls. Proposed: code that every suite loading the file also runs goes to the session's list instead of selecting all of them; #522 then gives `events, popups`, #530 gives 8. **Answer** (Krowi, 2026-12-13): "Yes, narrow it".

Brief check: 2026-12-12, Sonnet, seven runs. Runs 1 to 6 checked earlier, longer drafts that held the tool's rules: their 46 conflicts were fixed, and their rule-level gaps became the spec in `plan.md` and its test cases. Run 7, on this text: 41 cases, 3 conflicts (the in-game runner under *Selects nothing*, the matrix on a client nothing reaches, the proofs' clients against D5), fixed by wording in Done when 1, 3 and 4 with no outcome changed, so no eighth run; 14 gaps, which the spec in `plan.md` answers (the base, empty diffs and sections, renames, the runner's arguments, the gate's record).

## Rollout
1. This brief signed; the signature also approves `plan.md` as written (harness work).
2. Build on `feature/2026-12-12-affected-suites` in its kit worktree: the wrapper, the test script and its fixtures first, then the tool and the `.reach` file.
3. The proofs on the past merges (Done when 4), recorded in `plan.md`.
4. The narrowed matrix in `Tests/Tests.lua` and `Run-GameTests.ps1`, `runner` scenarios first; then one narrowed run on Retail (after `Send-GameInput.ps1 -State`; this branch deployed).
5. Docs and rules (Done when 5), `/code-review`, a PR, the merge.

## Undo
- Revert the merge commit. The tool, its files and the wrapper are new; nothing reads them but the docs this work changes.
- The matrix's waiting plan (`KrowiAF_DebugTable.Tests.Matrix.Pending`, debug data, not a player setting) gains two fields; a reverted runner ignores them and runs a waiting narrowed plan whole. No player saved variable changes.

## Areas of concern
- Global: data leaving the machine: none (git and local Lua only). Money: none. Live devices: the one narrowed matrix run on Krowi's PC, under the usual `-State` check. Anything irreversible: none.
- Kit: taint and secret values: none in the tool; the matrix change is test code that loads only in debug mode and adds no Blizzard call. Clients: Retail and Mists; Forever does not load KAF yet. Blizzard API changes, other addons, embedded libraries, locales, player text: none. Saved variables: only the debug table's matrix plan (Undo). Data snapshots: untouched.
- KAF: taint: `Tests/Tests.lua` only (no hook, no global). Plugins and skins: none. Snapshots and the headless pipeline: untouched; the wrapper runs `run-tests.lua` unchanged, which only gains `runner` scenarios. Background jobs: none.
- A departure from an instruction file: the playbook's "only the suites the change can affect" and the features rule's whole matrix change wording (D3, D4); both are this brief's point.

### Rules nothing enforces
- A session runs what the tool printed, and records its own decisions for what the tool left to it. Nothing reads the plan against the tool; review sees it.
- The headless model calls what the game calls (D5 leans on it). Each work item updates the model when a game run differs (`.claude/rules/tests.md`), which no check enforces.
- A new game-only step gets its `.reach` line: `Test-AffectedSuites.ps1` checks it, but only when someone runs it.

## Needs you
- The signature, which also confirms the reading of D2 above.
- Nothing else, unless a proof shows the tool missing the suite a past fix needed; then I come back with what it missed before changing the design.
- The signature covers: the branch and its pushes, the files named here and in `plan.md`, running the headless suites, temporary worktrees at past merges (removed after), one narrowed matrix run on Retail in game, the PR and its merge.

## Out of scope
- The release gate: it keeps every suite and the whole matrix on both clients.
- Choosing scenarios inside a suite (only `options` takes part of itself today).
- Other repos and the kit: the tool is KAF's; a kit version for other addons is a later item if it proves itself here.
- Speeding up the suites or the client start themselves.