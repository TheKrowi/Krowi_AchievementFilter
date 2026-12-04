# Brief: how we work in Krowi_AchievementFilter
Asked by Krowi (maintainer), 2026-11-30. Source: rollout step 10 of the signed global brief.
Status: done (signed by Krowi 2026-12-02; PR #441 merged 2026-12-02, 725d054)

This brief covers only KAF's own layer. The general rules are the global layer, live since 2026-11-30: the `ai-native-sdlc` skill and `~/.claude/CLAUDE.md`, versioned in `C:\git\claude-global` (its signed brief: `docs/work/2026-11-30-shared-way-of-working/brief.md`). What the WoW repos share is the kit's brief: `Krowi_ClaudeKit`, `docs/work/2026-11-30-way-of-working/brief.md`, signed by Krowi on 2026-11-30 and merged on 2026-12-02 (TheKrowi/Krowi_ClaudeKit#33, merge commit 5a7a934). Where KAF follows a layer above, this brief points to it; where KAF is stricter, it says so.

| Layer | Where it lives | Covers |
|---|---|---|
| Global | `ai-native-sdlc` skill, `~/.claude/CLAUDE.md` | the brief, follow-ups, closing, enforcement, git and merging, messages, recurring work, Windows |
| WoW kit | `Krowi_ClaudeKit`: `krowi:process-issue`, `Guard-ToolUse.ps1`, `Get-ChangeClass.ps1`, `WowAddons.md` | what the Krowi repos share: the kit's adaptation, the class check at the merge, the guard, the game loop, releases |
| KAF | `CLAUDE.md`, `.claude/rules/`, `docs/sdlc-playbook.md`, the data skills | what only this repo has |

## What you want and why

You decide what gets built, sign one brief for it, and the agent carries it to done, coming back only at the moments the brief lists. Today a change in KAF asks you up to four times before the build (intent, scope, design, plan) and once more to merge. Follow-ups such as the 12.1.7 recheck sit in the agent's memory without a date.

## What KAF adopts

The global layer as a whole and the kit brief's decisions (its lean option, K9). Only what KAF adds is written here.

- **Follow-ups:** in the work folder's `plan.md`, as the kit brief says.
- **No gate log for new work** (kit K9). KAF's existing `gates.md` files stay as history.
- **The plan stops only on harness work** (kit K2).
- **Test set before closing:** only the suites the change can affect (Krowi, 2026-11-07). The full in-game gate runs before a release only (`.claude/rules/release.md`).
- **Merging:** the agent merges once the done-when checks that can be proven before the merge pass, after the look gate on GUI work. Harness merges go to Krowi, and the guard enforces that at `gh pr merge` from the PR's diff (global D7-A, kit K3 and K10).

## Where KAF is stricter

- **Areas of concern**, one line each when they don't apply: taint and secret values; Retail, Mists and Forever; plugins and skins; saved variables and migrations; every locale; the data snapshots and the headless pipeline; background jobs that allocate.
- **Bug proof:** test first, as a `Recorded`/`Target` scenario (`.claude/rules/tests.md`).
- **Undo:** a saved-variable migration runs one way, so a brief that adds one says how it is reversed.
- **The before-run gate** on GUI work stays (`docs/sdlc-playbook.md`).
- **Return points no signature covers:**
  - the in-game look check (`ask*`);
  - merging harness changes (the guard asks you, kit K10);
  - the release go, on every release (no standing permission, global D9);
  - starting a client when there was input in the last 5 minutes;
  - ticks at character select on Krowi's own character;
  - the remote-desktop click;
  - adding allow rules.

## Done when

1. `docs/sdlc-playbook.md` takes the shape every repo now has (kit brief, K4). It has a *Builds on: krowi:process-issue* line, *Project adaptation* with each item a value or "as krowi:process-issue", and *Stricter rules*: the scenario suites, the before-run gate, the review passes and the rules above. Its *Rules nothing enforces* item holds the list under that heading below. Today it is a 118-line copy of the old global playbook, which drifts. The lifecycle facts in `CLAUDE.md` (*Work items and GitHub*, *Which suites to run*) move into it. The `Gate log: enrolled` line goes, since no gate log is kept for new work. `--stability stable` stays in `CLAUDE.md` until the kit's tools read the playbook (the kit's next brief). `CLAUDE.md` now also names `.claude/release-gate.ps1`, so the release preflight stops if that file is ever lost; today it never names it. "Merge only when the maintainer says so" is gone. Evidence: the diff, and `Check-Repo.ps1` passes its `instructions` rule.
2. The `work-items` lint rule accepts a brief and a plan in new work folders, and the old intent/spec/plan files in existing ones. Its messages name the global skill's templates instead of the kit's, which leave the kit. Evidence: one fixture folder of each kind passes, and one broken folder of each kind fails.
3. This brief moves into its work folder, next to the test-gating handoff and its phase 1 result, which today sit in the agent's memory. Evidence: `git log`.
4. The open follow-ups in the agent's memory (the 12.1.7 recheck, Bleeding Bloodhoof, #337) are `Check after:` lines in their work folders' `plan.md`, in the kit's format: an outcome is appended after a bar (`| proven <date>`, `| not yet, Check after: <date>`, `| failed <date>`). Their memory entries are removed. Evidence: the memory index and the diff, and the kit's SessionStart hook lists any line whose date has passed when a session opens in KAF.

## Decisions

| # | Question | Options (recommendation first) | Answer |
|---|---|---|---|
| D1 | The plan gate | Decided in the kit brief (K2), since the cells are the kit's. | No plan stop except harness (Krowi, kit K2). |
| D2 | Do the kit's changes go in this brief? | **B. A separate `Krowi_ClaudeKit` brief**, because the kit serves every enrolled repo. A: here. | Written: `Krowi_ClaudeKit` `docs/work/2026-11-30-way-of-working/brief.md`. |
| D3 | Where this brief lives until the lint accepts it | **A. `docs/briefs/`**, for this brief only: a work folder without `intent.md` fails the `work-items` rule today; item 3 moves it once item 2 lands. B. A work folder now. | **A** (Krowi, 2026-12-02). |
| D4 | Merging | B: follow the global self-merge default, with the look gate before GUI merges and harness merges asking. A: keep asking for every merge. | **B**: the signed global brief, stage 5 and D7-A. |

## Areas of concern

For this change itself:
- **Data leaving the machine:** only the PR on the public KAF repo. It holds process text and file names, no player or account data.
- **Money, live devices:** none.
- **Anything irreversible:** removing the agent's memory entries (item 4). Each entry's content goes into its work folder in the same commit first, so nothing is lost.
- **Taint and secret values, clients, plugins and skins, saved variables, locales, background jobs:** none. No addon code, saved variable or locale file changes.
- **Data snapshots and the headless pipeline:** none. Only the `work-items` lint rule and its fixtures change.
- **Work folders in flight** (`fix/337-loader-hardening`, the test-gating work) keep the old format, which the lint still accepts (item 2).
- **The before-run gate and the in-game look check** are unchanged.

## Known gaps

- **The kit's guard fails open, except at the merge.** After the kit brief, `gh pr merge` fails closed (kit done-when 5). Every other call still goes through when `Guard-ToolUse.ps1` errors, pushes, `gh` writes and the release path included, which the global playbook says fail closed. That is a known difference from the global layer until the kit's next brief.
- **Unattended runs have no boundary yet.** No per-job allow list, no settings profile, no wrapper. Nothing unattended starts before that brief.

## Rules nothing enforces

**This work relies on one:** the guard lets a call through on an internal error, except `gh pr merge`. This brief's pushes and its PR pass through that guard. Its lint and instruction changes go to Krowi as a harness merge, so a guard error cannot merge them unseen.

The lasting rules below go into the playbook's *Rules nothing enforces* item (done-when 1), where the global template keeps them. Accepted knowingly:

| Rule | Why nothing enforces it |
|---|---|
| Run only the suites the change can affect | No tool knows which suites a change can reach. |
| The style of player-facing text (changelog, descriptions, setting names) | It is a judgement; `REVIEW.md` checks it at review. |
| Ask Krowi before a client start when there was input in the last 5 minutes | `Send-GameInput.ps1 -State` reports the idle time, but the asking is an instruction. |
| A guard hook that times out does not block | A timeout kills the hook and the call goes through, wrapped or not (proven by the PA hook pilot, 2026-11-30). |
| The kit's guard lets a call through on an internal error, except `gh pr merge` | A known difference from the global layer until the kit's next brief; see Known gaps. |
| A GUI change waits for the in-game look check before it merges | The guard checks a merge's class, not whether Krowi has looked; the skill and the playbook hold it. Harness merges, by contrast, are enforced by the guard (kit done-when 4). |

## Rollout

The kit brief is merged, so the next step is one PR in this repo with items 1 to 4. It changes the lint rule and the instruction files, so it is class `harness`, and you merge it. No release is needed: `docs/` and `.claude/` never ship.

## Undo

Revert the PR. Work folders written in the new format keep working, because the lint accepts both formats.

## Needs you

1. Sign this brief, with D3.
2. Merge this repo's PR (harness: the guard asks you).

Your signature covers these go-aheads: a branch, commits, a push and a PR in this repo; editing `CLAUDE.md`, `docs/sdlc-playbook.md`, the `work-items` lint rule and its fixtures; moving and removing the agent's memory files for this repo.

## Out of scope

- any change to addon code;
- the test-gating phases 2 to 4;
- the unattended profile, the watcher and schedules;
- any gate change beyond the kit brief's;
- the 18 gate rows named `build`/`test` in 4 old work folders, which stay as history now that no gate log is kept for new work.