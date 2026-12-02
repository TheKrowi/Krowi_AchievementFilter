# Krowi_AchievementFilter playbook

Builds on: `krowi:process-issue`, the kit's adaptation of the global `ai-native-sdlc` skill. This file only adds to it or makes it stricter; everything else comes from there. Agreed in `docs/work/2026-11-30-way-of-working/brief.md`.

## Project adaptation

Each item: a value, `as krowi:process-issue` where the kit already covers it, or `none`.

- **Integration branch and remote:** as `krowi:process-issue`; work branches are `fix/<id>-<slug>` or `feature/<id>-<slug>`. Work merges through a PR with a merge commit and closes with its issue closed, naming the merge commit and the version it ships in (`CLAUDE.md`, *Work items and GitHub*). Straight to `main`: none; data skill runs keep a branch and PR, where their snapshot diffs are reviewed.
- **Work folder:** as `krowi:process-issue`: `docs/work/<id>-<slug>/` with `brief.md` and `plan.md`. The `work-items` lint rule checks the shape, and still accepts the `intent.md`, `spec.md` and `plan.md` of folders from before 2026-11-30. A contributor without the kit copies the shape of a recent folder. Routine data work under a data skill (`add-achievement-data`, `add-category-data`, `add-zone-data`, `migrate-to-shared`, `verify-achievement-data`, `sync-mapverifier`) needs a folder only when it comes from an issue or needs a decision.
- **Follow-ups:** place `docs/work/*/plan.md`; format `Check after: YYYY-MM-DD | Done when N | evidence`, the outcome appended to the line (`| proven <date>`, `| not yet, Check after: <date>` or `| failed <date>`); hook `own Krowi_ClaudeKit/hooks/Show-FollowUps.ps1`.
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

  **The test set before work closes** (Krowi, 2026-11-07): only the suites the change can affect, never the whole set, headless and in game. Green means it failed nothing and passed something (Krowi, 2026-11-08). The suites are in `Tests/README.md`.
- **Checks before a merge:** as `krowi:process-issue`, plus the review passes in `REVIEW.md`.
- **Releases, test target and production:** as `krowi:release`.
  - The repo's gate is `.claude/release-gate.ps1`; what it needs is in `.claude/rules/release.md`.
  - After a release, `Read-GameErrors.ps1` on both clients and new issues are the production signal.
- **Standing permissions:** none. Which `gh` calls need no asking is a repo fact in `CLAUDE.md` (*Work items and GitHub*).
- **Rules nothing enforces** (lasting, accepted knowingly; a brief lists only those its own work relies on):

  | Rule | Why nothing enforces it |
  |---|---|
  | Run only the suites the change can affect | No tool knows which suites a change can reach. |
  | The style of player-facing text (changelog, descriptions, setting names) | It is a judgement; `REVIEW.md` checks it at review. |
  | Ask Krowi before a client start when there was input in the last 5 minutes | `Send-GameInput.ps1 -State` reports the idle time, but the asking is an instruction. |
  | A guard hook that times out does not block | A timeout kills the hook and the call goes through (the PA hook pilot, 2026-11-30). |
  | The kit's guard lets a call through on an internal error, except `gh pr merge` | A known gap until the kit's next brief. |
  | A GUI change waits for the in-game look check before it merges | The guard checks a merge's class, not whether Krowi has looked. |
  | The in-game before-run on GUI work (below) | Nothing reads the run before the fix starts. |
- **Instruction file, skills, backlog:**
  - instructions: `CLAUDE.md`, the path rules in `.claude/rules/`, `REVIEW.md`;
  - skills and agents: the data skills in `.claude/skills/`, `data-verifier` in `.claude/agents/`, the kit's skills;
  - backlog: GitHub issues, `docs/backlog.md`, and the known debt in `docs/codebase-analysis.md`.

  At stage 6 a lesson goes to `CLAUDE.md` only when every task needs it, otherwise to its path rule, a skill, a `Check-Repo` rule or a scenario; a deferred finding goes to `docs/codebase-analysis.md`.

## Stricter rules

| Rule | What enforces it |
|---|---|
| A bug fix is built test first: a scenario in the matching `Tests/` suite and its model in `.claude/tools/headless/run-tests.lua`, with `Recorded` set to the buggy behaviour and `Target` to the wanted one; after the fix `Recorded` equals `Target` (`.claude/rules/tests.md`). A data bug is reproduced by the headless pipeline or a `data-verifier` finding instead. | The `unit-tests` lint rule runs the suites on every turn; nothing checks that the scenario came first. |
| **The before-run:** for GUI behaviour, the in-game run of the suite is green before the fix starts (`Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 <suite>`; no FAIL and no unexplained difference from headless). | Nothing (listed above). |
| A brief that adds a saved-variable migration says how it is reversed: a migration runs once, one way (`Settings/Migrations.lua`). | Nothing; the brief's *Undo* shows it at the signature. |
| Before the merge, the `REVIEW.md` passes run: `/code-review`, and `krowi:taint-reviewer` where it applies; findings are fixed or listed in the PR. | Nothing. |
| Non-routine work is a decision in the brief (kit), and here that includes shared GUI code, hooks on Blizzard frames or functions, saved variables and the data API. | Nothing; the brief's *Decisions* show it at the signature. |