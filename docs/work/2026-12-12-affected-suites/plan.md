# Plan: a tool picks the in-game test runs from the diff
Brief: [brief.md](brief.md). Status: draft

Harness work; the brief's signature approves this plan. Branch `feature/2026-12-12-affected-suites`, kit worktree `.claude\worktrees\feature-2026-12-12-affected-suites`.

## Files that change
- `.claude/tools/headless/coverage.lua` (new): `lua.exe coverage.lua <out file> <run-tests.lua path> <run-tests args...>`. Runs the given `run-tests.lua` unchanged under a call hook (`debug.sethook(f, "c")`) that records, for every function called, its chunk and line range (`source`, `linedefined`, `lastlinedefined`). `coroutine.create` and `coroutine.wrap` are wrapped so each new coroutine gets the hook (Lua 5.1 hooks are per thread). `os.exit` is replaced so the file is written first (to `<out>.tmp`, then renamed), then the exit code is kept. `client-env.lua` names its chunks `=#<index>`: `loadstring` is wrapped to read the caller's `rel` local for such a name (prototype: works on today's `client-env.lua`); if it is missing, the chunk is matched by its text against the files the context selected. Output: one line per function, `<rel path>:<first>-<last>`, chunk paths outside the repo and `Tests/` dropped (Tests are placed by rule 2).
- `.claude/tools/Get-AffectedSuites.ps1` (new):
  1. The diff: `git diff --name-status -M <merge-base>` and `git diff -U0 <merge-base>` (working tree, so uncommitted changes count), plus untracked files (`git ls-files --others --exclude-standard`). New-side line numbers per hunk; a pure deletion maps to the line after it.
  2. The coverage: a key from the content of every addon `.lua` file and of `Tests/` and `.claude/tools/headless/` (`git hash-object` over the list, or `git write-tree` on a temporary index). Cached under `%TEMP%\KrowiAF-coverage\<key>\<suite>.<client>.txt`. On a miss, every suite of `run-tests.lua` runs once per client with `-coverage`, in parallel jobs (about 2 minutes on one thread, measured 87 s for the 21 in-game suites).
  3. Function ranges per changed Lua file from the vendored `luac.exe -p -l` (`function <file:12,40>` lines), so a changed line maps to the innermost function around it, executed or not.
  4. The `.reach` file (below) for what the hook cannot see.
  5. The output (brief Done when 1), and `-Json` for the tests.
- `.claude/tools/Get-AffectedSuites.reach` (new): `<suite|all|none|headless> <path glob> [<client>]  # reason`, one per line, read top to bottom, first match of a kind wins:
  - `all`: `Tests/Tests.lua`, `*.toc`, `**/Files.xml`, `Libs/**`;
  - `none`: `docs/**`, `raw/**`, `**/*.md`, `.claude/**` except `.claude/tools/headless/**`, `_Packaging/**`, `DataAddons/**` (the data proofs), `Media/**`;
  - game-only reach: `datamanager Features/DataManager/**`, `datamanager Gui/TextFrame/**` (checked against the code at build), `options Options/Window/**` for its smoke and `settings-*` steps, `tracking Gui/WindowFrames/AchievementButton/**`, `timeline Features/EventReminders/Timeline/**`, `popups Features/EventReminders/**`, `plugins Plugins/**`; XML files map to the suites of the Lua files beside them;
  - `help Localization/**`.
  The exact lines are set at the build from each suite's game-only steps in `Tests/README.md`; each line names the step it stands for.
- `.claude/tools/Test-AffectedSuites.ps1` (new) and `.claude/tools/fixtures/affected-suites/`: fixture diffs applied to a temporary copy (a throwaway worktree of the branch's HEAD) and a fixed fake coverage, so the test does not depend on the suites: the ten cases of Done when 2, plus every brief-check case. It also fails a game-only suite (in `Tests/README.md`'s table as game only, or with game-only steps) that has no `.reach` line.
- With D3 A: `Tests/Tests.lua` (`/kaftest matrix <steps> | <suites>`: `MatrixSteps` and `MatrixSuites` filtered; unknown names refused with the list; the plan records them, and its record says it was narrowed), `.claude/tools/Run-GameTests.ps1` (`-Steps`, `-Suites` with `-Matrix`), `.claude/tools/headless/run-tests.lua` (`runner` scenarios, brief Done when 6), and the matrix reader the release gate uses (`.claude/tools/headless/read-runs.lua` or `release-gate.ps1`'s `Complete`), checked so a narrowed record never reads as complete.
- The test list: every case of the brief's four checks (Done when 2's fixtures, Done when 6's scenarios, and the edge cases under *Decided by the session*); a case not turned into a test is named here with why.
- `.claude/tools/README.md`, `Tests/README.md` (*Which suites to run*, *The matrix run*), `docs/sdlc-playbook.md` (*Feedback loop*, the *Rules nothing enforces* row), `.claude/rules/features.md` (D4).

## Order of work
1. The coverage wrapper; check `menu`, `events` and `features` against the prototype (`earned` must list `DataAddons/` and `Data/` files).
2. `Test-AffectedSuites.ps1` with its fixtures first, failing; then `Get-AffectedSuites.ps1` until it passes.
3. The `.reach` file, from the game-only steps in `Tests/README.md`.
4. The proofs on the past merges (brief Done when 5), each in a throwaway kit worktree at the merge with this branch's tool files laid over it; results below.
5. With D3 A: the matrix arguments, test first in the `runner` suite; then the narrowed run on Retail.
6. Docs and rules; `Check-Repo.ps1`; `/code-review`; PR; merge.

## Risks
- A suite reaches code through a path the hook does not see (a function stored and called from C in the game, an `OnUpdate` the model never fires): the "no suite covers this" list shows it, and the `.reach` file names it once known.
- The coverage run on a tree whose suites fail: the tool still uses the coverage (a failing suite still ran its code), and says the suites failed.
- Hooks slow `earned` (19 s) and the whole-addon suites: parallel jobs, and the cache.
- A past merge's tree: the wrapper runs that tree's own `run-tests.lua` unchanged (`-Root`), so nothing is laid over it. If its `client-env.lua` names chunks differently, the text match in the wrapper covers it; `plan.md` says which one was used.

## Proof
- Done when 1, 3: `Get-AffectedSuites.ps1` on this branch, output pasted below.
- Done when 2: `Test-AffectedSuites.ps1`: every case passes.
- Done when 5: the table below, per merge.
- Done when 6: `run-tests.lua runner` passes; `Run-GameTests.ps1 -Matrix -Steps ... -Suites ...` on Retail: green, the steps and suites named, nothing else.
- Done when 4, 7: the diff; `Check-Repo.ps1`: 0 errors.

## Results

## Follow-ups
Check after: 2026-12-31 | Done when 5 | the next three work items' plans record the tool's list and what they ran; a suite the tool missed is a `.reach` line or a model fix

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|