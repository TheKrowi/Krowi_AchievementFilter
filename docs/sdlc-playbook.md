# Krowi_AchievementFilter playbook

Builds on: `Krowi_ClaudeKit/WowPlaybook.md`. This file only adds to it or makes it stricter; everything else comes from there.

## Project adaptation

Each item: a value, `as WowPlaybook.md` where the kit already covers it, or `none`.

- **Integration branch and remote:** as `WowPlaybook.md`; work branches are `fix/<id>-<slug>` or `feature/<id>-<slug>`. Straight to `main`: none; data skill runs keep a branch and PR, where their snapshot diffs are reviewed.
- **Work folder:** as `WowPlaybook.md`, with `brief.md` and `plan.md`; a plan's status is `draft`, `accepted` while building, then `done`. The `work-items` lint rule checks the shape, and still accepts the `intent.md`, `spec.md` and `plan.md` of folders from before 2026-11-30. In folders from its cutoff on (`WorkItems.ps1`) it also checks the global skill's brief check and review findings: a signed brief without its `Brief check:` line, a done plan without *Review findings*, or a lesson that names no file, `<Repo>: <path>` or `none: <why>`. A contributor without the kit copies the shape of a recent folder. Routine data work under a data skill (`add-achievement-data`, `add-category-data`, `add-zone-data`, `migrate-to-shared`, `verify-achievement-data`, `sync-mapverifier`) needs a folder only when it comes from an issue or needs a decision.
- **Follow-ups:** as `WowPlaybook.md`.
- **Areas of concern** (after the global and kit lists), one line each when they don't apply:
  - taint and secret values;
  - Retail, Mists and Forever;
  - plugins and skins on the frames involved;
  - saved variables and migrations;
  - every locale;
  - the data snapshots and the headless pipeline;
  - background jobs that allocate (`CLAUDE.md`).
- **Feedback loop:**
  - `Check-Repo.ps1` (the Stop hook runs `-ChangedOnly` on every turn);
  - the headless data pipeline and the scenario suites;
  - the `data-verifier` subagent for data changes, and `krowi:taint-reviewer` for GUI code, hooks on Blizzard frames, event handlers or protected APIs;
  - in game on each client the change touches: `Run-GameTests.ps1`, `Read-GameTests.ps1`, `Read-GameErrors.ps1`.

  **The test set before work closes** (Krowi, 2026-11-07): only the suites the change can affect, never the whole set, headless and in game. Green means it failed nothing and passed something (Krowi, 2026-11-08). `.claude/tools/Get-AffectedSuites.ps1`, run when the code is done, prints them: the in-game suites per client, the matrix steps and suites, and the changes it leaves to the session, which picks the suites for each and records `decided: <suites or none>, because <reason>` in `plan.md` (docs/work/2026-12-12-affected-suites; Krowi, 2026-12-12: "tests specifically for code parts ... only run during dev if code changes, a full suite before a release"). The headless suites all run anyway, through the Stop hook. The suites are in `Tests/README.md`.
- **Checks before a merge:** as `WowPlaybook.md`, plus the review passes in `REVIEW.md`.
- **Releases, test target and production:** as `krowi:release`.
  - The repo's gate is `.claude/release-gate.ps1`; what it needs is in `.claude/rules/release.md`.
  - After a release, `Read-GameErrors.ps1` on both clients and new issues are the production signal.
- **Standing permissions:** as `WowPlaybook.md` (the CurseForge export of a merged work item's strings; Krowi, 2026-12-04). Which `gh` calls need no asking is a repo fact in `CLAUDE.md` (*Work items and GitHub*).
- **Rules nothing enforces** (lasting, accepted knowingly; a brief lists only those its own work relies on):

  | Rule | Why nothing enforces it |
  |---|---|
  | A session runs what `Get-AffectedSuites.ps1` printed and what it decided for the changes listed for it (recorded in `plan.md`), plus what a rule asks of its kind of change | The tool prints the list; nothing reads the plan against it, so review sees it. |
  | The style of player-facing text (changelog, descriptions, setting names) | It is a judgement; `REVIEW.md` checks it at review. |
  | Ask Krowi before a client start when there was input in the last 5 minutes | `Send-GameInput.ps1 -State` reports the idle time, but the asking is an instruction. |
  | The in-game before-run on GUI work (below) | Nothing reads the run before the fix starts. |
- **Instruction file, skills, backlog:**
  - instructions: `CLAUDE.md`, the path rules in `.claude/rules/`, `REVIEW.md`;
  - skills and agents: the data skills in `.claude/skills/`, `data-verifier` in `.claude/agents/`, the kit's skills;
  - backlog: GitHub issues, `docs/backlog.md`, and the known debt in `docs/codebase-analysis.md`;
  - rebuild suggestions: `docs/rebuild-suggestions.md`, the legacy audit's proposals with a status per suggestion (Krowi, 2026-12-09: "keep this file in main and up to date").

  At stage 6 a lesson goes to `CLAUDE.md` only when every task needs it, otherwise to its path rule, a skill, a `Check-Repo` rule or a scenario; a deferred finding goes to `docs/codebase-analysis.md`. Before a work item closes, `docs/rebuild-suggestions.md` gets its line: the status and note of each suggestion it did in full or in part, with a **Now in the legacy addon** line where the behaviour changed, or, for a change players see that matches no suggestion, a new item with the next free number, in its topic, with its status.

## Stricter rules

| Rule | What enforces it |
|---|---|
| A bug fix is built test first: a scenario in the matching `Tests/` suite and its model in `.claude/tools/headless/run-tests.lua`, with `Recorded` set to the buggy behaviour and `Target` to the wanted one; after the fix `Recorded` equals `Target` (`.claude/rules/tests.md`). A data bug is reproduced by the headless pipeline or a `data-verifier` finding instead. | The `unit-tests` lint rule runs the suites on every turn; nothing checks that the scenario came first. |
| **The before-run:** for GUI behaviour, the in-game run of the suite is green before the fix starts (`Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 <suite>`; no FAIL and no unexplained difference from headless). | Nothing (listed above). |
| A brief that adds a saved-variable migration says how it is reversed: a migration runs once, one way (`Settings/Migrations.lua`). | Nothing; the brief's *Undo* shows it at the signature. |
| Before the merge, the `REVIEW.md` passes run: `/code-review`, and `krowi:taint-reviewer` where it applies; findings are fixed or listed in the PR. | Nothing. |
| Non-routine work is a decision in the brief (kit), and here that includes shared GUI code, hooks on Blizzard frames or functions, saved variables and the data API. | Hooks on Blizzard frames or functions, in part: the `blizzard-frames` lint rule fails on a new field write, `SetScript`, `HookScript` or `hooksecurefunc` on a Blizzard frame, table or function until `.claude/blizzard-api.allow` lists it with its reason ([#512](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/512)). It sees direct uses and locals set in straight-line code, not a frame reached through a parameter, an upvalue or a table, or kept across a loop (`.claude/tools/README.md`). It catches the hook, not the decision. Otherwise nothing; the brief's *Decisions* show it at the signature. |