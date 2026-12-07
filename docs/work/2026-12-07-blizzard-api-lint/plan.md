# Plan: a lint for the addon's reach into Blizzard's code
Brief: [brief.md](brief.md). Status: draft

The agent's working file. No gate unless a layer adds one; this is harness work, and the signature covers this plan (`WowPlaybook.md`, Stricter rules).

## Files that change
- `.claude/tools/BlizzardApi.ps1` (new): the four rules as one function over a `luac -l` listing, dot-sourced by `Check-Repo.ps1` and by its test, as `WorkItems.ps1` and `LocaleComplete.ps1` are.
- `.claude/tools/Test-BlizzardApi.ps1` (new) and `.claude/tools/fixtures/blizzard-api/pass/*.lua`, `fail/*.lua` (new): the permanent test.
- `.claude/tools/Update-CApi.ps1` (new): writes `.claude/tools/Check-Repo.c-api` from the `wow-ui-source` clones (live; PTR only while its build is newer), through the kit's `DeprecatedApi.ps1` for the clone's version and its deprecation-file test.
- `.claude/tools/Check-Repo.c-api` (new, generated): the `C_X.Y` names Retail has, for the namespaces the addon reads.
- `.claude/tools/Check-Repo.blizzard-api` (new): the allowlist (`<path glob> <kind> <name>  # reason`, kinds `cvar`, `cwrite`, `field`, `setscript`, `hookscript`, `hook`, `capi`) and the `foreign` lines (other addons' globals, not Blizzard's).
- `.claude/tools/Check-Repo.ps1`: the listing regex keeps every instruction line, not only the global ones; the four rules run on the listing already made for `globals`; header help.
- `.claude/tools/README.md`: one row per rule, the new files in the tools table.
- `.claude/rules/taint.md`: names the rule beside each rule it enforces.
- `docs/codebase-analysis.md`: row 56's lint part fixed; a new row for `AchievementMicroButton:SetScript` (`Globals.lua:299`).

## Order of work
1. The fixtures and `Test-BlizzardApi.ps1` with an empty `BlizzardApi.ps1` stub: the test fails (every expected finding missing). Recorded below, committed.
2. `BlizzardApi.ps1`: a register tracker over each function's listing. A register holds the global it was read from and the field path read from it (`GETGLOBAL`, `GETTABLE` with a constant key, `MOVE`), or a string constant (`LOADK`); any other instruction that writes a register clears it, and every jump target clears all. Then:
   - `SETTABLE` on a register from a Blizzard global: `field` (or `cwrite` for a `C_*` root);
   - `SELF` `SetScript` / `HookScript` on one, with the script's name when it is a constant: `setscript`, `hookscript`;
   - `CALL` of `hooksecurefunc` whose first argument is a Blizzard table (method from the constant) or a constant naming a function that is not the addon's: `hook`;
   - `CALL` of `SetCVar`, `C_CVar.SetCVar`, `C_CVar.SetCVarBitfield`, `C_CVar.ResetTestCVars`... (the setters): `cvar`, with the CVar's name when constant;
   - `GETTABLE` of a constant key on a bare `C_*` global, not in `Check-Repo.c-api`: `capi` (error); missing only on the PTR list: warning.
   "Blizzard's" = not the addon's own (`KrowiAF*`, `Krowi*`, `KROWI_*`, `Lib*`, `LibStub`, a name the addon assigns as a global), not a Lua library (`string`, `table`, `math`, ...), not `SlashCmdList`/`StaticPopupDialogs`, not a `foreign` line.
3. The test passes.
4. `Update-CApi.ps1`, run; then run again, same bytes.
5. Wire into `Check-Repo.ps1`; a full run lists today's cases; write the allowlist from them, each with its reason; a full run gives 0 errors. Timing before and after.
6. README, `taint.md`, `codebase-analysis.md`.
7. `/code-review`, fixes, PR, merge, close.

## Risks
- **False findings from the register tracker** (a register reused across a branch): every jump target clears all registers; the full run's list is read case by case before it becomes the allowlist, and any finding that is not a real use is a tracker bug, fixed, not listed.
- **The turn's lint gets slower:** the listing is already made; keeping every line instead of the global ones makes the regex scan larger. Measured (Done when 4); if over about a second, scan only the target files' functions with `-ChangedOnly` for the frame rules (`capi` stays tree-wide, like `removed-api`).
- **A Classic-only `C_X.Y` read** (behind `not IsMainline`) that Retail no longer has would fail: allowlisted as `capi` with the reason; none today.
- **A stale `Check-Repo.c-api`**: the header names the build; the README says to regenerate with `Update-DeprecatedApi.ps1`.

## Proof
- Done when 1: `& .claude\tools\Test-BlizzardApi.ps1` → `PASS` (and `FAIL` with each finding missing before step 2, recorded below).
- Done when 2: `& .claude\tools\Check-Repo.ps1` → `0 error(s)`; the allowlist's lines match the dry count of the brief (differences explained below).
- Done when 3: a fail fixture's made-up `C_KafProbe.Missing` gives `capi`; `Update-CApi.ps1` twice → `git diff --stat` empty after the second.
- Done when 4: `Check-Repo.ps1 -ChangedOnly -Verbose` timing lines on `main` and on the branch, below.
- Done when 5: the diff of the three documents.
- Done when 6: `/code-review` output, findings fixed or listed in the PR.

## Follow-ups
None that need a date: everything is proven before the merge. Work items that follow (not dated checks):
- The kit version of these rules for the other addons and libraries (decision 1, A), with KAF's rules as the proven version.
- The playbook write-back: `docs/sdlc-playbook.md` and the kit's `WowPlaybook.md` name "Nothing" as what enforces hooks on Blizzard frames being brief decisions; now the `blizzard-frames` rules do, for direct uses. Its own PR (`WowPlaybook.md`, stage 5).

## Record
- **Design change at step 2 (decided by the session):** the tracker is Lua (`.claude/tools/headless/blizzard-api.lua`, run by the kit's `lua.exe` on the listing file `Check-Repo.ps1` writes), not PowerShell. The tree's listing is 12.8 MB, 300,369 instructions; a PowerShell regex loop over the 235 non-data files alone took 1,031 ms, past Done when 4's budget. Baseline on `main` e106db43: `Check-Repo.ps1 -ChangedOnly -Verbose` globals section 1,252 ms.
- **Test first (step 1), 2026-12-07:** `Test-BlizzardApi.ps1` against a stub `blizzard-api.lua` → `FAIL`, all 15 expected findings missing (14 cases in `fail/Cases.lua`, 1 stale allowlist line); commit c9a9d4bc.