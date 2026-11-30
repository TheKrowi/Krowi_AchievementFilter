# Brief: how we work in Krowi_AchievementFilter

**Status:** draft, waiting for signature
**Date:** 2026-11-30
**Signed:** —

This brief covers only KAF's own layer. Everything general is in the shared way of working, which four sessions agreed on 2026-11-30: `C:\git\personal-assistant-home\briefs\2026-11-30-shared-way-of-working.md` (branch `chore/way-of-working`), later the global `ai-native-sdlc` skill. Where KAF follows the shared file, this brief points to it; where KAF is stricter, it says so.

| Layer | Where it lives | Covers |
|---|---|---|
| Shared | the shared file, later the global skill | briefs, follow-ups, closing, enforcement, git, messages, recurring work, Windows |
| WoW kit | `Krowi_ClaudeKit`: `krowi:process-issue`, `skills/process-issue/gates.md`, `Measure-Gates.ps1`, `Guard-ToolUse.ps1`, `WowAddons.md` | what the 5 enrolled Krowi repos share: the gate table, the gate log, the guard, the game loop, releases |
| KAF | `CLAUDE.md`, `.claude/rules/`, `docs/sdlc-playbook.md`, the data skills | what only this repo has |

## What you want and why

You decide what gets built, sign one brief for it, and the agent carries it to done, coming back only at the moments the brief lists. Today a change asks you up to four times before the build (intent, scope, design, plan). Your gate log shows that you add the most at scope and design, and that the plan is almost always taken. Follow-ups such as the 12.1.7 recheck sit in the agent's memory without a date.

## What KAF adopts from the shared file

All of it, sections 2 to 9. Only what KAF adds is written here.

- **Small work (shared §2), narrowed for KAF:** docs-only changes, data work run by a data skill, and a release through `krowi:release`. A change that comes from a GitHub issue always gets a brief.
- **Follow-ups (shared §3):** the lines sit in the work folder's `plan.md`.
- **Test set before closing (shared §5):** only the suites the change can affect (Krowi, 2026-11-07). The full in-game gate runs before a release only (`.claude/rules/release.md`).

## Where KAF is stricter than the shared file

- **Areas of concern**, one line each when they don't apply: taint and secret values; Retail, Mists and Forever; plugins and skins; saved variables and migrations; every locale; the data snapshots and the headless pipeline; background jobs that allocate.
- **Bug proof:** test first, as a `Recorded`/`Target` scenario (`.claude/rules/tests.md`).
- **Undo:** a saved-variable migration runs one way, so a brief that adds one says how it is reversed.
- **Return points no signature covers:**
  - the in-game look check (`ask*`, never relaxes);
  - merging, if D4 keeps it asking;
  - the release go;
  - starting a client when there was input in the last 5 minutes;
  - ticks at character select on Krowi's own character;
  - the remote-desktop click;
  - adding allow rules.
- **Git:** a signed brief covers pushing its own branch, as in the shared file. The shared file allows self-merge by default (§6). Today KAF and the kit tighten that: `CLAUDE.md`, `WowAddons.md` and the kit's gate table (merge `ask` in every row) say merging waits for Krowi. D4 decides whether KAF keeps that.

## Done when

1. `docs/sdlc-playbook.md` and `CLAUDE.md` describe the brief flow and the merge rule D4 sets, and point to the shared layer for the rest. Evidence: `Check-Repo.ps1` passes its `instructions` rule.
2. The `work-items` lint rule accepts a brief and a plan in new work folders, and the old intent/spec/plan files in existing ones. Evidence: one fixture folder of each kind passes, and one broken folder of each kind fails.
3. This brief moves into its work folder, next to the test-gating handoff and its phase 1 result, which today sit in the agent's memory. Evidence: `git log`.
4. The open follow-ups in the agent's memory (the 12.1.7 recheck, Bleeding Bloodhoof, #337) are `Check after:` lines in their work folders' `plan.md`, and their memory entries are removed. Evidence: the memory index and the diff.
5. The kit brief (decision D2) is signed and merged, so `Measure-Gates.ps1` counts a brief's signature and reports no malformed rows. Evidence: its output.

## Decisions

| # | Question | Options | Recommendation |
|---|---|---|---|
| D1 | The plan gate. The shared file has none by default; the kit asks for the plan on fix/gui, feature, saved-data, library and harness work. | A: drop it everywhere except harness (`ask*`). B: keep the kit's plan cells until `Measure-Gates` shows each has 10 answers with the last 8 taken; the signature covers whatever the brief names. | **B.** It is your own rule ("don't relax a gate early"). Feature and library plans were always taken so far, but on fewer than 10 answers; fix/gui was not taken twice in 5. |
| D2 | Do the kit's changes go in this brief? | A: here. B: a separate `Krowi_ClaudeKit` brief. | **B.** The kit's `process-issue`, gate table, `Gates.ps1` and `Measure-Gates.ps1` serve all 5 enrolled repos, and KEVU adopts the same change. The kit brief maps the old gate names (intent, scope, design) onto the signature, keeps existing work folders in the old format, and gives the guard a fail-closed mode for unattended runs. The KAF session writes it once the shared layer is signed. |
| D3 | Where a brief lives until the lint accepts it | A: `docs/briefs/`. B: a work folder now. | **A, for this brief only.** A work folder without `intent.md` fails the `work-items` rule today; item 3 moves it once item 2 lands. |
| D4 | Merging. The shared file now allows self-merge once the done-when checks pass; KAF and the kit ask today. | A: keep asking, stated as KAF's tightening. B: adopt the shared default; the look gate (`ask*`) still comes before the merge on GUI work, and the release stays its own gate. Harness merges keep `ask*`. | **B.** Nothing on `main` reaches players before a release, and the release never relaxes. By your 10/8 rule no class is ready yet: data, fix/logic, fix/gui and feature have 5 merge answers each, all taken, and library 4 of 5. You set the shared default yourself, which overrides that rule here; if you would rather wait for the evidence, A until each class reaches 10/8. The kit's gate table, `WowAddons.md` and `CLAUDE.md` change with it, through the kit brief (D2) and done-when item 1. |

## Known gaps

- **The kit's guard fails open.** `Guard-ToolUse.ps1` exits 0 on any internal error (its `catch`), so a guard error lets the call through. That is right for the lint and convenience guards; an unattended run's boundary needs it closed (shared §5, point A). It is fixed in the kit brief, not here.
- **Unattended runs have no boundary yet.** There is no per-job allow list, no settings profile and no wrapper. Nothing unattended starts before the kit brief builds them.

## Rules nothing enforces

Accepted knowingly.

| Rule | Why nothing enforces it |
|---|---|
| Run only the suites the change can affect | No tool knows which suites a change can reach. |
| The style of player-facing text (changelog, descriptions, setting names) | It is a judgement; `REVIEW.md` checks it at review. |
| Ask Krowi before a client start when there was input in the last 5 minutes | `Send-GameInput.ps1 -State` reports the idle time, but the asking is an instruction. |
| A guard hook that times out does not block | A timeout kills the hook and the call goes through (shared §5; to be confirmed by the PA pilot). |
| The kit's guard lets a call through on an internal error | By design for lint guards; see Known gaps. |
| Merging waits for Krowi (if D4 is A) | Branch protection on `main` requires a pull request but 0 approvals, and your allow rule for `gh pr merge` skips the auto-mode classifier. Only the instructions hold it. |

## What KAF needs from the PA hook pilot

- Whether a `pwsh -NoProfile -NonInteractive -File` registration with `|| exit 2` blocks when `pwsh` is missing or the script crashes. The kit's hooks are pwsh, so this decides how the kit's fail-closed mode is registered.
- Which shell Claude Code runs hooks in on Windows.
- Whether a JSON `permissionDecision: "deny"` with exit 0 is honoured in auto mode for a call the classifier would allow.

## Rollout

On signature: one PR in this repo (items 1 to 4) and the kit brief (item 5), each merged by your click under today's rule. No release is needed: `docs/` and `.claude/` never ship.

## Undo

Revert the PRs. Work folders written in the new format during the trial keep working, because the lint accepts both formats.

## Needs you

1. Sign the shared layer first (shared file, steps 0 to 3), then this brief, with D1 and D4 decided.
2. Merge this brief's own PRs: they change the merge rule itself, so they merge under today's rule.

Your signature covers these go-aheads: a branch, commits and a push in this repo; editing `CLAUDE.md`, `docs/sdlc-playbook.md`, the `work-items` lint rule and its fixtures; moving and removing the agent's memory files for this repo; writing the kit brief.

## Out of scope

- any change to addon code;
- the test-gating phases 2 to 4;
- the unattended profile, the watcher and schedules (the kit brief prepares the boundary; using it is later work);
- relaxing any gate other than through D1.