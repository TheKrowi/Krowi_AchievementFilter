# Plan: a tool picks the in-game test runs from the diff
Brief: [brief.md](brief.md). Status: accepted (approved with the brief's signature, Krowi, 2026-12-13)

Harness work; the brief's signature approves this plan. Branch `feature/2026-12-12-affected-suites`, kit worktree `.claude\worktrees\feature-2026-12-12-affected-suites`. This file is the tool's spec: the brief says what Krowi sees, this says how the tool decides. Every rule below becomes a fixture in `Test-AffectedSuites.ps1` or a `runner` scenario; a rule that does not is named in *Results* with why.

## The spec

### Input
- `Get-AffectedSuites.ps1 [-Base <ref>] [-Root <checkout>] [-Exclude <glob>,...]`. `-Base` defaults to `main` and is used as given (sessions pull `main` first); `-Root` defaults to the current checkout.
- Checked first, each stopping with an error that names it: `-Root` is no git checkout or has no `Tests/Files.xml`; `-Base` does not resolve or has no merge base with HEAD; `.reach` (beside the tool) is missing or has a malformed line.
- The diff: merge base of `-Base` and HEAD to the working tree, committed, uncommitted and untracked files alike, renames detected by git (`-M`). `-Exclude` takes git glob pathspecs relative to the root; a rename is left out when either path matches. On `main` the merge base is HEAD, so only uncommitted changes count.
- An empty diff (also after `-Exclude`) measures nothing and prints "no changes against <base>" above the five headings: "nothing to run (no changes)" per client, "no matrix (no changes)", "none" under the rest.

### The measurement
- `.claude/tools/headless/coverage.lua <out> <run-tests.lua> <args...>` runs the given runner unchanged under a call hook (`debug.sethook(f, "c")`): for every function called, its chunk and `linedefined`-`lastlinedefined`. `coroutine.create` and `coroutine.wrap` are wrapped so each coroutine gets the hook (Lua 5.1 hooks are per thread). `os.exit` is replaced so the file is written first, then the exit code kept. `client-env.lua` names its chunks `=#<index>`: `loadstring` is wrapped to read the caller's `rel` local (works on today's runner, prototype 2026-12-12); failing that, the chunk is matched by its text against the files the context selected. Chunks outside the repo and `Tests/` chunks are dropped (suite files are placed by rule 5).
- The tool runs every suite of the `-Root` tree's `run-tests.lua` once per client, in parallel jobs, 5 minutes per suite and client; past that the suite counts as stopped. A wrapper that crashes counts as all its suites stopped. A suite that fails or stops still gives the functions it ran.
- Kept in `%TEMP%\KrowiAF-coverage\<key>\`, written to a temporary file and renamed; when the rename finds one already there (another session), that one is kept. The key: the content of every tracked and untracked file outside rule 1's paths, plus `.claude/tools/headless/**`, the wrapper, and the submodule commits (`git submodule status`); file contents as they are, so a comment edit measures again. A measurement with a suite stopped or incomplete is used for that run and not kept. An unreadable kept one is measured again. Measurements older than 7 days are deleted at each run.
- Proofs on past merges: the wrapper runs the merge tree's own runner and models, in a temporary worktree with the submodule commits the merge records. A runner the wrapper cannot run gives stopped suites, and the proof says so instead of passing.

### Suites and clients
- In-game suites: those `Tests/Files.xml` loads, without the probes `Tests/Tests.lua` names (`scheduler`, `sources`, `pictures`: never selected) and without the headless-only suites (`run-tests.lua` suites with no file in `Tests/`), which appear only under *Headless*. A suite's file is the `@Tests/<File>.lua` chunk its headless suite loads. A suite the Mists model runs but the Mists client skips is still printed; its run SKIPs there, as today.
- Per client (D5): a client lists only what its own measurement or a rule names for it. A change one client's suites reach and the other's do not selects nothing on the other client and is not listed for the session there. A change no in-game suite reaches on either client goes under *For the session to decide*.

### Lines to places
- In a Lua file changed on both sides (not added, deleted or renamed): when its stripped bytecode (`luac -s`) is the same before and after, the whole file drops (rule 1), a comment edited after code included. Otherwise a changed line drops when it is blank or only a comment outside a long string; every other changed line counts. A file new in the diff has no before: nothing drops. In other files every changed line counts. A mode-only change has no changed line: rule 1.
- A Lua file that does not compile, outside rules 1 to 3, goes to rule 4 before the filter.
- Function ranges come from the vendored `luac -l` (`function <file:12,40>`). A changed line maps to the innermost function around it, header and `end` lines included; a line in two functions (a closure whose header shares a line with outer code) maps to both. A pure deletion maps to the function around the place where the lines were; a deleted function, to the function around it or top level. A line outside every function is top level.

### The rules, first match wins per changed path
1. **Selects nothing in game:** `docs/**`, `raw/**`, `_Packaging/**`, `**/*.md`, `.claude/**` (`Run-GameTests.ps1` included), and a path whose every changed line dropped, wherever it lives. The headless models under `.claude/tools/headless/` also print under *Headless* as "every suite".
2. **Data:** `DataAddons/**`, any change (its `Files.xml`, deleted or renamed files included): no in-game suite; *Headless* names "the data pipeline and snapshots (`Check-Repo.ps1`)".
3. **Locales:** `Localization/**`: `help` on each client that runs it (a tree without `help`: skipped with a note). A locale file that does not compile stays here.
4. **The shared load** (D2): `Tests/Tests.lua` and every other `Tests/` file that is no suite's own (`SavedWrites.lua`, `Files.xml`), the probes' files, the `.toc`, any other `Files.xml`, `Libs/**` (a submodule bump included), the old path of a deleted or renamed Lua file, a Lua file that does not compile: no suite by itself; listed under *For the session to decide* with the reason. *Headless* says "every suite (Stop hook)".
5. **A suite's own file** `Tests/<Suite>.lua`: that suite on each client that runs it in game; a headless-only suite's file only under *Headless*.
6. **Lua code by function:** a function selects the suites that ran it, per client; a top-level line selects every suite that loads the file. Except the shared load (D6, Krowi 2026-12-13): a top-level line or function that every suite loading the file also runs, counted over both clients' suite runs and at least 6 of them, selects none and goes to the session ("every suite that loads the file runs it"). A suite measured incomplete or stopped is selected for every rule 6 and 7 change on its client, reason "measured incomplete"; a change only such a suite selects is also listed for the session. A new function no suite ran yet goes to the session; its edited callers select their own suites. A change only a headless-only suite reaches goes to the session and under *Headless*.
7. **XML** (no `Files.xml`): the suites that run a function of a Lua file in its folder (a deleted XML: its old folder).
8. **Anything else** (a texture, a binary, an unknown type), and each rule 6 or 7 change no in-game suite reaches: *For the session to decide*.

On top of rules 6 to 8, each `.reach` line (`<suite> <path glob> [Retail|Mists]  # the game-only step it stands for`) whose glob matches the path adds its suite on the client named, or both; a change it reaches counts as reached. Lines: `datamanager`; the `options` smoke and `settings-*` steps; the game-only steps of `tracking`, `timeline`, `popups`, `plugins`; set at the build from `Tests/README.md`. A line naming a suite the tree lacks is skipped with a note.

### The headings
1. **In game, per client** (Retail, then Mists): suites with reasons, then one `Run-GameTests.ps1` line running them whole; or "nothing to run" and why.
2. **Matrix, per client:** steps and suites and one `Run-GameTests.ps1 -Matrix -Steps ... -Suites ...` line; or "no matrix" and why.
3. **Headless:** one list, each suite with the clients that reached the change: the in-game suites selected, the headless-only suites the measurement saw run a changed function, a headless-only suite whose file changed, and the lines rules 1, 2 and 4 add.
4. **For the session to decide:** rule 4 paths and the unreached changes, each with why. The session records "decided: <suites or none>, because <reason>" in its `plan.md`.
5. **Selects nothing:** rule 1 and rule 2 paths with their rule.
Headings 3 to 5 say "none" when empty.

### The matrix pick, per client
- Read from the changed paths themselves (not rule 1's), whatever rules 2 to 8 did; a rename counts by both paths.
- Every step, on every client: `Features.lua`, `Slots.lua`, or a file directly under `Features/` (its `Files.xml`).
- Otherwise, for each feature `X` (a first-level folder under `Features/`, its registered name) with a changed path under `Features/<X>/` (deleted ones and its `Files.xml` included) or a changed plugin part `Plugins/<P>/<X>.lua` (deleted included): `all-on`, `all-off` and `<X>-alone`, on a client whose measurement ran a function of `X`. A feature without a switch (the Data Manager) has no alone step. A new feature not yet measured: `all-on` and `all-off` only. A whole feature deleted: `all-on` and `all-off` on both clients. A `Plugins/<P>/<X>.lua` whose `X` is no feature picks nothing.
- `Tests/Tests.lua`, the `.toc` and `Libs/` pick no matrix by themselves (rule 4: the session decides).
- The suites: the in-game suites selected for that client, plus `features`, plus what the session picks. A client with no step picked runs no matrix.

### The runner (`Tests/Tests.lua`, `Run-GameTests.ps1`)
- `/kaftest matrix <step>[, <step> ...] [| <suite>[, <suite> ...]]`: the named steps in the plan's order, with the named suites; `|` with nothing after it, or no `|`, means every matrix suite. Names are trimmed and match the plan's case; empty items and a trailing comma are ignored; a list that reduces to nothing is refused ("name at least one step"). An unknown step or suite, a probe, or a step for a feature the client does not register is refused with the lists of names (both when both are wrong), and nothing is set. A second `|` is refused. A repeated name counts once. A new `/kaftest matrix` while a plan waits is refused, as today. No arguments: the whole matrix, as today.
- `Matrix.Pending` keeps the steps and suites, so a reload resumes the plan narrowed. A plan without them (from before this change) runs whole; one with suites but no steps is dropped as broken. A step whose feature is no longer registered when it resumes is reported missing, and the run is not green; a missing suite is reported missing.
- The record: a narrowed run is kept beside the whole run's record and never replaces it; `.claude/release-gate.ps1` takes only a `Complete` run, so it never takes a narrowed one. A plan naming every step and every suite is recorded as whole.
- `Run-GameTests.ps1 -Matrix [-Steps ...] [-Suites ...]`; `-Suites` without `-Steps` is refused.

## Files that change
- `.claude/tools/headless/coverage.lua` (new): the wrapper.
- `.claude/tools/Get-AffectedSuites.ps1` (new) and `.claude/tools/Get-AffectedSuites.reach` (new).
- `.claude/tools/Test-AffectedSuites.ps1` (new) and `.claude/tools/fixtures/affected-suites/`: fixture diffs applied in a throwaway worktree, over a fixed fake measurement, each with its expected output. Also fails when a suite marked game only in `Tests/README.md`, or with game-only steps there, has no `.reach` line.
- `Tests/Tests.lua`, `.claude/tools/Run-GameTests.ps1`, `.claude/tools/headless/run-tests.lua` (the `runner` scenarios), and the matrix record the release gate reads (`.claude/tools/headless/read-runs.lua` or `release-gate.ps1`), so a narrowed record never reads as complete.
- `.claude/tools/README.md`, `Tests/README.md` (*Which suites to run*, *The matrix run*), `docs/sdlc-playbook.md` (*Feedback loop*, the *Rules nothing enforces* row), `.claude/rules/features.md`.

## Order of work
1. The wrapper; check `menu`, `events` and `features` against the prototype (`earned` must list `DataAddons/` and `Data/` files).
2. `Test-AffectedSuites.ps1` with its fixtures, failing; then `Get-AffectedSuites.ps1` until it passes.
3. The `.reach` file from the game-only steps in `Tests/README.md`.
4. The proofs on the past merges (brief Done when 4), results below.
5. The narrowed matrix, `runner` scenarios first; then one narrowed run on Retail (after `Send-GameInput.ps1 -State`; this branch deployed).
6. Docs and rules; `Check-Repo.ps1`; `/code-review`; PR; merge.

## Risks
- A suite reaches code through a path the hook does not see (a script the model never fires): the change goes to the session, and a `.reach` line names it once known.
- Hooks slow the data-load suites (`earned` 19 s): parallel jobs, and the kept measurement.

## Proof
- `Test-AffectedSuites.ps1`: every fixture passes. `run-tests.lua runner` passes.
- `Get-AffectedSuites.ps1` on this branch, and on the four past merges (table below).
- The narrowed matrix run on Retail: green, the steps and suites named, nothing else.
- `Check-Repo.ps1`: 0 errors.

## Results
- **The wrapper** (2026-12-13): `coverage.lua` hooks calls by function value and resolves chunk and lines once at the end, faster than the prototype's per-call `getinfo(2, "S")`: all 31 suites on both clients measure in about 24 s on this PC, not 2 minutes. `earned` lists its 116 data files through the `rel` local of `client-env.lua`.
- **Proofs on past merges** (Done when 4), each in a worktree at the merge (`New-Worktree.ps1 proof/affected-<sha> -Base <sha>`, submodules at the merge's commits), `-Base <sha>^1`, with and without `-Exclude 'Tests/**', '.claude/**'`:

  | Merge | Session ran | Tool, signed rules | Tool, boot code as shared load | Fix's suite picked |
  |---|---|---|---|---|
  | `cab85000` (#522) | `events, popups` | 8 suites both clients: `events, features, filters, help, options, popups, special, timeline`; matrix all-on, all-off, EventReminders-alone | `events, popups` both clients; 1 change for the session (the file's top level) | `events`, both clients, also with the test changes left out |
  | `b2090098` (#530) | `options` | 14 suites Retail, 15 Mists; no matrix | 8 suites both clients: `features, filters, help, options, popups, special, timeline, navigation`; 4 changes for the session | `options`, both clients |
  | `e68652d1` (#515) | `timeline, tracking` | `timeline` both clients; matrix all-on, all-off, EventReminders-alone | the same | `timeline` on Mists (and Retail) |
  | `0d852611` (#534) | nothing in game | nothing in game, no matrix | the same | none needed |

  No proof misses its fix's suite. The width comes from code every whole-addon boot runs: a top-level line (file level, as signed) and functions every boot calls (`Api/TabDataApi.lua`'s registration). "Boot code as shared load" (`-BootAsShared`): a change that every suite loading the file also runs, with at least 6 such suites, selects none of them and goes to the session's list instead. It departed from the brief's "file level for top-level code", so it went to Krowi: "Yes, narrow it" (2026-12-13, the brief's D6). It is now the tool's only behaviour; the switch is gone. With it, `cab85000` gives `events, popups` (the same as the session's own choice), `b2090098` 8 suites, `e68652d1` `timeline`, `0d852611` nothing.
- **Tests** (2026-12-13): `Test-AffectedSuites.ps1` "All checks passed" (51 cases, the kept measurement and the reach check included); `run-tests.lua runner` 12 passed on both clients, the 7 matrix scenarios recorded on the code before the change (`536ff2d5`) and at their target after it; `Check-Repo.ps1 -ChangedOnly` 0 errors.
- **The narrowed matrix in game** (Done when 3), Retail 12.1.7, 2026-12-13 15:41-15:45, this branch deployed (`Tests/Tests.lua` hash checked against the checkout): `Run-GameTests.ps1 -Matrix -Steps all-on, all-off, EventReminders-alone -Suites events, popups, features` typed `/kaftest matrix all-on, all-off, EventReminders-alone | events, popups, features`; the plan held 3 steps (`pending|1|3` to `3|3`), each ran the 3 suites; record `narrowed|12.1.7|168|0|118|...|1`, so `Matrix.Last`, the gate's, was left alone; 0 KAF errors in BugGrabber. About 4 minutes, where the whole matrix took 18 the same day. The `|` reached the game as typed.
- **A wasted first run:** the first attempt cut `Deploy.ps1`'s output with `Select-Object -First 3`, which stops the script after its third line, so nothing was copied and the game ran its old runner on the build installed before (another branch's, with Obtainability Report): the whole matrix, 7 steps, 2 failures on that build, nothing about this one. Lesson for the kit: never cut the output of a tool that acts (`Krowi_ClaudeKit: WowAddons.md`, a follow-up).
- **This branch's own list** (`Get-AffectedSuites.ps1`): `Tests/Tests.lua` goes to the session (rule 4), the rest selects nothing. Decided: the `runner` suite headless and the narrowed matrix run above, because the change is the matrix command's parsing and record, which those two exercise; no other suite reads it.

## Follow-ups
Check after: 2026-12-31 | Done when 4 | the next three work items' plans record the tool's list, their decisions on what it left to them, and what they ran; a suite the tool missed is a `.reach` line or a model fix

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| `/code-review` (medium): a chunk `client-env.lua` names `=#<index>` without a `rel` local was dropped from the measurement without a word, which would drop the data-load suites | `coverage.lua` marks such a measurement incomplete, so the tool selects the suite for every change | none: a tool's own fallback, covered by its comment and the "measured incomplete" fixtures |
| `/code-review` (medium): the old side of a file was read through PowerShell's output decoding, so a comment-only edit in a file with non-ASCII text read as a code change | `Get-AffectedSuites.ps1` `Save-OldFile` copies the blob byte for byte | `.claude/tools/Test-AffectedSuites.ps1` (the non-ASCII comment case) |
| `krowi:taint-reviewer`: not run | the change touches only `Tests/Tests.lua`'s slash-command parsing and the matrix record, test code active in debug mode, with no hook, global, frame or protected call | none: `REVIEW.md` asks for it on GUI code, hooks, event handlers, globals and protected APIs, none of which change |