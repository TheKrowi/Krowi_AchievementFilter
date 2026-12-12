# Brief: a tool picks the in-game test runs from the diff
Asked by Krowi (maintainer), 2026-12-12, through the session that started this one. Source: idea (why a feature PR needs about 40 minutes of in-game runs).
Status: draft

## What you want and why
A feature PR runs four suites on Retail and Mists, then the whole matrix on both: about 40 minutes of game time. A colleague runs only the tests that touch the changed code. This repo already says "only the suites the change can affect" (`docs/sdlc-playbook.md`, *Feedback loop*), but nothing tells a session which ones; its own table of rules nothing enforces says so: "No tool knows which suites a change can reach". So each session guesses, and the features rule (`.claude/rules/features.md`) asks for the whole matrix on every feature PR regardless.

The outcome: one command, run when the code is done, reads the branch's diff and prints which suites to run in game, on which client, and which matrix steps, each with its reason. Runs get shorter where the change is small, and no shorter where it is wide.

What the time is today (`docs/work/2026-11-12-matrix-run-length`): a matrix step takes about 2 minutes with every feature on or off and about 1 minute with one feature alone; six steps make about 9 minutes per client. The rest is client starts and the suites themselves (`special` 14 s, `memory` 56 s, most others a few seconds).

The headless side does not need narrowing: the Stop hook already runs every headless suite on every turn, in about 30 s. The tool lists the headless suites a change reaches as information only.

## Done when
Written for Krowi's answers and the session's decisions below. Krowi's rule for all of it (2026-12-12): tests aimed at the code that changed, run during development only when code changes; the full set before a release.

1. **The tool.** `.claude/tools/Get-AffectedSuites.ps1 [-Base <ref>] [-Root <checkout>] [-Exclude <glob>,...]`. `-Base` defaults to `main`, `-Root` to the current checkout. It reads the diff from the merge base of `-Base` and HEAD to the working tree (committed, uncommitted and untracked files alike, renames detected by git), leaving out the paths `-Exclude` names. It reads `.reach` from beside itself and the suites from the `-Root` tree. It prints five headings, always all five, in this order:
   - **In game, per client** (Retail, then Mists): the suites to run, each with its reason (the changed function or file the suite runs, or the rule that names it), then one `Run-GameTests.ps1` command line that runs those suites whole. A client with no suite prints "nothing to run" and why, and no command line.
   - **Matrix, per client:** the steps and suites (Done when 6) and one `Run-GameTests.ps1 -Matrix` command line, or "no matrix" and why.
   - **Headless:** the suites the change reaches, as information.
   - **For the session to decide, per client** (D2): each change of the shared load (rule 4), and each Lua function or top-level line (rule 6), XML path (rule 7) or other path (rule 8) that no suite reaches, each with why the tool could not place it. The session reads those changes, picks the suites to add (or none), and records its choice with the reason in `plan.md`; a missing scenario it finds goes into the work. A change reached only through a `.reach` line counts as reached.
   - **Selects nothing:** the changed paths that run nothing in game, each with the rule that says so.

   The last three headings say "none" when empty. An empty diff, or one `-Exclude` empties, prints "no changes against <base>" above the five headings: "nothing to run (no changes)" per client, "no matrix (no changes)", and "none" under the rest. A `-Base` that does not resolve or has no merge base, or a `-Root` that is no git checkout, stops with an error that names it, before anything is measured.
   Evidence: the tool's output on this branch and on the past diffs (Done when 5).
2. **How it places a change** (D1). It runs every headless suite once per client under a call hook in the vendored Lua 5.1, from a wrapper around the headless runner, which runs unchanged. It records which functions of which addon file each suite runs, boots, data loads and coroutines included. First, in a Lua file changed on both sides (not added, deleted or renamed), changed lines that are only whitespace, blank or comment are dropped (a file whose stripped bytecode, `luac -s`, is the same before and after drops whole; a line with code and a comment counts as code). Then each changed path is placed by the **first** of these rules that matches:
   1. **Selects nothing in game:** `docs/**`, `raw/**`, `_Packaging/**`, `**/*.md`, all of `.claude/**` (`Run-GameTests.ps1` included: a change to it is proven by its own work item), and a path whose every changed line was dropped above. The headless models under `.claude/tools/headless/` print here and also under *Headless* as "every suite".
   2. **Data:** `DataAddons/**`, any change (a `Files.xml` there, a deleted or renamed file included): no in-game suite, because the data snapshots, the headless pipeline and `data-verifier` prove data, as today. The headless list names the data pipeline.
   3. **Locales:** `Localization/**`: `help`, both clients (it checks every text is translated).
   4. **The shared load** (D2): `Tests/Tests.lua` and every other `Tests/` file that is no suite of its own (`SavedWrites.lua`, `Files.xml`), the `.toc`, any other `Files.xml`, `Libs/**`, the old path of a deleted or renamed Lua file, and a changed Lua file that does not compile: no suite by itself; listed under *For the session to decide* on both clients, with that reason.
   5. **A suite's own file**, `Tests/<Suite>.lua`: that suite, both clients.
   6. **Lua code, by function.** Each changed line maps to the innermost function around it, its header and `end` lines included (ranges from the vendored `luac -l`); a pure deletion maps to the function around the place where the lines were; a line outside every function is top level. A function selects the suites that ran it, on the client they ran it on. A top-level change selects every suite that loads the file, since top-level code runs at load and can change what every suite sees. **On top of that**, the game-only lines of `.claude/tools/Get-AffectedSuites.reach` (`<suite> <path glob> [Retail|Mists]  # the game-only step it stands for`) add their suite for a matching path, on the client named or on both: `datamanager`, the `options` smoke and `settings-*` steps, the game-only steps of `tracking`, `timeline`, `popups` and `plugins`. A line naming one client leaves the other client to the measurement alone.
   7. **XML** (no `Files.xml`): the suites that run a function of a Lua file in the same folder, per client.
   8. **Anything else**, and each rule 6 or 7 change no suite reaches: *For the session to decide*.

   A suite that fails or stops with an error while measured still gives the functions it ran, and is selected for every rule 6 and 7 change on that client with the reason "measured incomplete", so a broken measurement never drops a suite; rules 1 to 5 are not affected. A change only an incomplete suite selects is also listed under *For the session to decide*. A suite gets 5 minutes per client; past that it counts as stopped.
   Evidence: `.claude/tools/Test-AffectedSuites.ps1`, run by hand and in the PR, on fixture diffs over a fixed fake measurement, each with its expected output: a change inside one function; a header line; an `end` line; a pure deletion; a top-level change; a function no suite runs; a comment-only change; a whitespace-only change; a line with code and a comment; an empty diff; an untracked new Lua file; a file that does not compile; a deleted Lua file; a renamed Lua file; a deleted data file; a data `Files.xml`; a locale file; an XML file; `Tests/Tests.lua`; `Tests/Escape.lua`; the `.toc`; a `Libs/` file; a doc; a headless model; a game-only line with and without a client; a client no suite reaches; a suite measured incomplete. It also fails when a suite marked game only in `Tests/README.md`, or with game-only steps there, has no `.reach` line.
3. **D2 in the tool:** rule 4 above; the session's choice for each such change is in its `plan.md` with the reason. Before a release the gate runs every suite anyway. Evidence: the fixtures of Done when 2.
4. **Wired in.** `.claude/tools/README.md` documents the tool, the wrapper and the `.reach` file. The playbook's *Feedback loop* line names the tool instead of the session's judgement, and the row "Run only the suites the change can affect" in *Rules nothing enforces* becomes "A session runs what `Get-AffectedSuites.ps1` printed, plus what a rule asks of its kind of change (the features rule's other proofs)". `Tests/README.md`'s *Which suites to run* points to the tool. For D3 and D4: `Tests/Tests.lua`, `Run-GameTests.ps1`, `Tests/README.md`'s matrix section and `.claude/rules/features.md` follow. Evidence: the diff.
5. **Proven on past merges.** For each merge below, a temporary worktree at the merge (submodules copied, as `New-Worktree.ps1` does) is measured with this branch's tool and wrapper, `-Root` pointing at it, `-Base` the merge's first parent:
   - `cab85000` (#522, event reminder lists, `Features/EventReminders/AlertSystem.lua`): the session ran `events, popups`; the fix's scenario is in `events`, proven on both clients;
   - `b2090098` (#530, tabs every profile, shared core: `Gui/Gui.lua`, `Settings/`, `Api/TabDataApi.lua`): the session ran `options`; the scenario is in `options`, both clients;
   - `e68652d1` (#515, timeline on Mists, `Features/EventReminders/Timeline/Timeline.lua`): the session ran `timeline, tracking`; the scenario is in `timeline`, on Mists;
   - `0d852611` (#534, data only): must select no in-game suite.

   The check that makes the proof mean something: each fix was built test first, so the suite holding its scenario is known. The tool runs again on each of the first three with `-Exclude 'Tests/**','.claude/**'` (the measurement stays the merge tree's) and must still select that suite on that client. `plan.md` records per merge: what the tool selects, what the session ran, every suite the tool adds against it with the reason line that justifies it, every suite it drops, and the in-game suite runs and matrix steps against what was run, with minutes estimated from the step times in `docs/work/2026-11-12-matrix-run-length` and the run times the past plans record.
6. **The matrix** (D3 A).
   - **What the tool picks,** per client, from the changed paths that rule 1 does not take: every step for the root files `Features.lua` and `Slots.lua`, or a file directly under `Features/` (its `Files.xml`); a change to `Tests/Tests.lua` is the session's to decide (rule 4), the matrix included; otherwise all on, all off and `<X>-alone` for each feature `X` (a first-level folder under `Features/`) with a changed path under `Features/<X>/` (deleted ones included) or a changed plugin part `Plugins/<P>/<X>.lua`; otherwise no matrix. A feature without a switch (the Data Manager) has no alone step, and `<X>-alone` is printed only on a client whose measurement ran a function of `X`. The suites are that client's in-game suites from Done when 1 plus `features`; a client with no suite runs no matrix. A `.toc` or `Libs/` change runs no matrix by itself; the session decides (rule 4). A PR that changes a feature and core code runs all on, all off and that feature alone: the core change runs with every feature on and with every feature off, not with each other feature alone.
   - **The runner:** `/kaftest matrix <step>[, <step> ...] [| <suite>[, <suite> ...]]` runs the named steps, in the plan's order, with the named suites (every matrix suite when none are named). Step names are the plan's own: `all-on`, `all-off`, `<Feature>-alone`. A step list is required once `|` is used. An unknown step or suite, a probe suite, or a step for a feature the client does not register is refused with the list of names, and nothing is set; a name given twice counts once. A new `/kaftest matrix` while a plan waits is refused as today. `Run-GameTests.ps1 -Matrix [-Steps <...>] [-Suites <...>]` drives it.
   - The narrowed plan keeps its steps and suites in `Matrix.Pending`, so a reload resumes it narrowed. A plan saved before this change, without them, runs whole. No arguments runs the whole matrix as today, and the release gate still wants the whole one.
   - Evidence: the `runner` suite's new scenarios (a narrowed plan's steps and suites, the plan across a reload, an unknown step, an unknown suite, a probe suite, `|` without steps, a repeated name, no arguments, an old plan without the fields), and one narrowed matrix run on Retail, green.
7. `Check-Repo.ps1` reports 0 errors, and the headless suites pass.
8. **The measurement is kept safely.** It is written to a temporary file and renamed, so a run cut short leaves no half file and two sessions on one tree do not mix. It lives outside the repo, keyed by the content of every tracked and untracked file outside rule 1's paths, plus `.claude/tools/headless/**` (the runner and its models) and the wrapper itself, so any code edit measures again (about 2 minutes). Evidence: fixtures in `Test-AffectedSuites.ps1` (a cut-short write, an edit that changes the key).

## Decisions
- **D1: Where the tool learns what each suite reaches.**
  - **(A) Recommended: measured from the headless runs, plus a short declared file for what the headless runs cannot see.**
    - You notice: nothing to maintain for most code. A new scenario that reaches new code is picked up by itself. The tool also shows which changed code no suite runs, which is where a scenario is missing.
    - Cost: about 2 minutes per tree to measure (every headless suite under a hook), reused until the code changes. The declared file needs a line when a game-only step is added (the tool's test fails a game-only suite without one).
  - **(B) Each suite declares the paths it covers.**
    - You notice: a fast tool, and lists anyone can read.
    - Cost: the lists drift as code moves; a missed path silently drops a suite, which is the failure this work exists to stop.
  - **(C) The kit's symbol map (`Find-Symbol.ps1 -Map`).**
    - It knows which areas read which, not which suite runs what: a change in `Gui` reaches nearly everything, so it selects nearly everything.
  - Without a decision: sessions keep choosing by judgement.
  - **Answer** (Krowi, 2026-12-12): "D1a".
- **D2: What a change the tool cannot place runs.**
  - **(A) Every in-game suite, with the reason printed** (the in-game runner `Tests/Tests.lua`, the `.toc`, a `Files.xml`, `Libs/`, a deleted Lua file, a file that does not compile).
    - You notice: a change to the shared load (the `.toc`, a library bump) still costs a full run; most changes don't.
  - **(B) Nothing, with a warning.**
    - Shorter runs, but a broken `.toc` or library bump then reaches the release gate before any run catches it.
  - Without a decision: such a change has no rule.
  - **Answer** (Krowi, 2026-12-12): "d2 we should have an agent work on this". So neither: the tool lists such a change under *For the session to decide*, with why it cannot place it, and the session working the item reads the change and picks the suites, recording its choice and reason in `plan.md` (Done when 1 and 3, rule 4). The release gate runs the full set before a release.
- **D3: Narrowing the matrix for a feature PR.** Today `/kaftest matrix` runs every suite with every feature on, every feature off, and each feature alone (six steps, about 9 minutes per client).
  - **(A) Recommended: the PR runs only the steps and suites the change reaches; the release gate keeps the whole matrix** (Done when 6).
    - Steps: a change inside a feature, or in a plugin's part of it, runs all on, all off and each changed feature alone. A feature that is off makes nothing (the `features` suite proves it), so the other features' alone steps cannot see the change. A change to the registry or the slots runs every step. Any other change runs no matrix, also when it comes with a feature change: core code then runs with every feature on and with every feature off, not with each other feature alone.
    - You notice: a one-feature PR's matrix is 3 steps of a few suites instead of 6 steps of 18; most fixes run no matrix.
    - Cost: a change to `Tests/Tests.lua`, `Run-GameTests.ps1` and the `runner` suite. The whole matrix moves to release day, where the release gate already asks for it: a problem only another feature's alone step would show is found there, not at the PR.
  - **(B) Keep the whole matrix on every feature PR.**
    - No runner change; about 9 minutes per client per feature PR stays.
  - Without a decision: the features rule keeps asking for the whole matrix.
  - **Answer** (Krowi, 2026-12-12): "d3a".
- **D4: The feature PR proofs follow the tool.** `.claude/rules/features.md` says every feature PR proves a whole `/kaftest matrix` on Retail and Mists. Decided by the session (Krowi, 2026-12-12: "an agent should decide about this, this is something i should not touch, i just want tests specifically for code parts and these should only run during dev if code changes, a full suite before a release"): the rule asks for the matrix steps and suites `Get-AffectedSuites.ps1` prints, and keeps its other proofs (the `features` suite headless, the boundary rule, every text in all 11 languages, memory after login with the feature off and on). Keeping the whole matrix on every feature PR would run tests the change does not reach, which Krowi's rule leaves to the release.
- **D5: Clients.** The headless runs cover Retail and Mists separately, so the tool can see when no suite reaches a change on one client. Decided by the session, on the same rule: a client runs nothing when no suite reaches the change on it and no rule names a suite for it, and the tool prints that client with the reason. A change only Retail's code path runs (the transmog tooltip, Blizzard's event scheduler) then runs on Retail only. It trusts the headless Mists model to call what the Mists client calls; the release gate's full runs on both clients catch what it misses.
- **Decided by the session:**
  - The measurement is made on the tree being tested, on demand, never committed: a committed map would describe the tree before the change.
  - Function level inside functions; file level for top-level code (Done when 2, rule 6): the suites that boot the whole addon load all 380 files, so file level everywhere would select them for any change, while top-level code really does run in all of them.
  - One first-match order (Done when 2), so data, locales and the shared load follow their rule, not the measurement; only the game-only lines add to the measurement.
  - A change the session decides on (rule 4 and the unreached code) is recorded in `plan.md` as "decided: <suites or none>, because <reason>", so a reviewer can see each choice.
  - The measurement runs from a wrapper around the headless runner, not a flag inside it, so past trees are measured unchanged (Done when 5).
  - The printed `Run-GameTests.ps1` lines run suites whole, also where only a game-only step of one is reached: only `options` takes part of itself, and a whole suite proves more.
  - `Test-AffectedSuites.ps1` runs by hand and in the PR, not in `Check-Repo.ps1`: too slow for every turn.
  - Edge cases (from the third brief check):
    - **Data paths** print under *Selects nothing*, and *Headless* names "the data pipeline and snapshots (`Check-Repo.ps1`)". For rules 3, 5 and 7, *Headless* lists the same suites as in game, plus the headless-only suites the measurement saw reach the change; for rule 4 it says "every suite (Stop hook)".
    - **Added and deleted code:** a deleted function maps to the place it was, so to the function around it or top level (file level, the safe side). A new function no suite has run yet goes under *For the session to decide*; the edited callers select their own suites.
    - **The comment filter** is Lua only: in any other file every changed line counts. A file new in the diff has no before, so nothing is dropped. A Lua file that does not compile on either side goes to rule 4.
    - **Suites:** the in-game suites are those `Tests/Files.xml` of the `-Root` tree registers, without the probes of `Tests/Tests.lua` (`scheduler`, `sources`, `pictures`, which the tool never selects) and without the headless-only suites, which appear only under *Headless*. A `.reach` line naming a suite the tree lacks is skipped with a note. A change one client's suites reach and the other's do not (a top-level line in a file that client never loads, a function only one client's code path calls) selects nothing on the other client and is not listed there: that is D5's saving and its cost. A change no suite reaches on either client goes under *For the session to decide* on both.
    - **The matrix runner:** `Run-GameTests.ps1 -Suites` without `-Steps` is refused; a waiting plan with steps but no suites runs every matrix suite; a suite gone by the time a step resumes is reported as missing.
    - **`-Exclude`:** a rename is left out when either path matches.
    - **The measurement's key** includes the submodule commits (`git submodule status`), not ignored files. Measurements older than 7 days are deleted at each run. Two sessions on one tree may both measure, a cost of 2 minutes and no harm.
    - **`-Base`** is used as given: sessions pull `main` first (`WowAddons.md`). On `main` itself the merge base is HEAD, so only uncommitted changes count.
  - Edge cases (from the fourth brief check):
    - **Order of the first steps:** a changed Lua file that does not compile goes to rule 4 before the comment filter. The filter drops a line only when it is blank or a comment outside a long string; a whitespace change inside a code line drops only when the whole file's stripped bytecode is unchanged.
    - **`.reach` lines** apply to any path rules 6 to 8 see (Lua, XML, other files). A missing or malformed `.reach`, or a `-Root` without `Tests/Files.xml`, stops the tool with an error naming it. `-Exclude` takes git glob pathspecs, relative to the root.
    - **Matrix:** the matrix suites are the in-game suites (both leave out the probes), so the printed `-Suites` list is never refused. Each client's matrix follows its own measurement: `all-on` and `all-off` when the client has a suite and a feature path changed, `<X>-alone` only where its measurement ran `X`. A `Plugins/<P>/<X>.lua` whose `X` is no feature runs no matrix. A waiting plan with suites but no steps is dropped as broken, like a plan whose step did not finish. A narrowed run never counts as a whole one for the release gate (`.claude/release-gate.ps1` takes only a `Complete` run, every step with every suite, from the matrix record): the narrowed record says so, and a `runner` scenario proves the gate's reader does not take it.
    - **Proofs on past merges:** the wrapper runs the merge tree's own runner and models; the temporary worktree checks out the submodule commits the merge records.
    - **Submodules:** a `Libs/<lib>` commit bump matches `Libs/**` (rule 4). The measurement's key holds the submodule commits; uncommitted edits inside a submodule are not in it (`Libs/` is never edited here).
    - **The measurement file:** when the rename finds a measurement already in place (another session), it keeps that one and drops its own.
    - **Headless** is one list, each suite with the clients that reached the change; a rule 1 path adds nothing to it except the headless models.

Brief check: 2026-12-12, Sonnet, two runs. First: about 48 cases, 4 conflicts, 21 gaps. Second, on the revised brief: 66 cases, 11 conflicts, 13 gaps. Third, on the rewrite: about 64 cases, 11 conflicts, 11 gaps. Every conflict and gap of the three runs is fixed in the text (one first-match order in Done when 2, the matrix rules in Done when 6, the measurement's failures in Done when 2 and 8, the decision combinations at the top of *Done when*) or decided by the session above (the edge cases). Fourth: about 75 cases, 4 conflicts (the key missing the headless models, the session's runs against the features rule's other proofs, a change no client reaches, a change only an incomplete suite selects), 15 gaps; the conflicts are fixed in Done when 2, 4 and 8 and the edge cases, and the gaps are decided by the session above. The fixtures of Done when 2 and the `runner` scenarios of Done when 6 take every case of the four runs as their test list (`plan.md`).

## Rollout
1. This brief signed; the signature also approves `plan.md` as written before the build (harness work).
2. Build on `feature/2026-12-12-affected-suites` in its kit worktree: the wrapper (`.claude/tools/headless/coverage.lua`), the test script and fixtures first, then the tool and the `.reach` file.
3. The proofs on the past merges (Done when 5), recorded in `plan.md`.
4. With D3 A: the narrowed matrix in `Tests/Tests.lua` and `Run-GameTests.ps1`, `runner` scenarios first; then one narrowed run on Retail (after `Send-GameInput.ps1 -State`; this branch deployed).
5. Docs and rules (Done when 4), `/code-review`, a PR, the merge.

## Undo
- Steps 2 to 5: revert the merge commit. The tool, its files and the wrapper are new; nothing reads them but the docs this work changes.
- The matrix: `KrowiAF_DebugTable.Tests.Matrix.Pending` (debug data, not a player setting) gains two fields; a reverted runner ignores them, and a waiting narrowed plan then runs whole. No player saved variable changes.

## Areas of concern
- Global: data leaving the machine: none (the tool reads git and runs Lua locally). Money: none. Live devices: the one narrowed matrix run on Krowi's PC, under the usual `-State` check. Anything irreversible: none.
- Kit: taint and secret values: none in the tool; the matrix change is test code that loads only in debug mode and adds no Blizzard call. Clients: the tool covers Retail and Mists; Forever does not load KAF yet. Blizzard API changes, other addons, embedded libraries, locales, player text: none. Saved variables: only the debug table's matrix plan (Undo). Data snapshots: untouched.
- KAF: taint: `Tests/Tests.lua` only (no hook, no global). Plugins and skins: none. Snapshots and the headless pipeline: untouched; the wrapper runs `run-tests.lua` unchanged (only the `runner` scenarios are added there with D3 A). Background jobs: none.
- A departure from an instruction file: the playbook's "only the suites the change can affect" and the features rule's whole matrix change wording (D3, D4); both are this brief's point.

### Rules nothing enforces
- A session runs what the tool printed, and records it in `plan.md`. Nothing reads the plan against the tool.
- The session's choice for what the tool cannot place (D2): recorded in `plan.md`, read only at review.
- The headless model calls what the game calls (D5 leans on it). Each work item updates the model when a game run differs (`.claude/rules/tests.md`), which no check enforces.
- A new game-only step gets its `.reach` line: `Test-AffectedSuites.ps1` checks it, but only when someone runs it.

## Needs you
- The signature (decisions answered or delegated by Krowi, 2026-12-12).
- Nothing else, unless a proof shows the tool missing the suite a past fix needed; then I come back with what it missed before changing the design.
- The signature covers: the branch and its pushes, the files named here and in `plan.md`, running the headless suites, temporary worktrees at past merges (removed after), one narrowed matrix run on Retail in game, the PR and its merge.

## Out of scope
- The release gate: it keeps every suite and the whole matrix on both clients.
- Choosing scenarios inside a suite (only `options` takes part of itself today).
- Other repos and the kit: the tool is KAF's; a kit version for other addons is a later item if it proves itself here.
- Speeding up the suites or the client start themselves.