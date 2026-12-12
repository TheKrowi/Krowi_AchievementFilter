# Brief: what a fresh builder missed becomes rules and checks
Asked by Krowi (maintainer), 2026-12-11. Source: idea, from the cold-start test ([cold-start.md](cold-start.md)).
Status: done (signed by Krowi, 2026-12-12)

## What you want and why
Before any autonomous setup (a watcher, drafter or builder), the project has to teach a fresh agent what it needs, so that knowledge isn't lost when work passes from one agent to the next. A cold-start test on [2026-12-07-surge-end-delay](../2026-12-07-surge-end-delay/brief.md) showed what it doesn't teach yet:

- **Game behaviour nobody wrote down.** A boss seen alive has to be forgotten when the player leaves the island, at a loading screen and when the window hides. The original builder and a fresh one both missed it; only `/code-review` caught it.
- **A rule that is written but not applied.** Both builders probed each vignette for secret values, but not the list itself.
- **Review findings that never become lessons.** Both findings above sit in one plan's Results and in code comments, never in a rule.
- **A brief that contradicts itself.** Two builds from one signed brief came out different in game.

The outcome: the next builder catches these without a review, and a brief's contradictions reach you before you sign, not after the build. Each fix goes to the widest layer it holds for: the two WoW lessons and the secret check to the kit, the two process rules to the global skill, so every repo you work in gets them (D4), and what only KAF needs stays in KAF.

## Done when
In KAF:

1. **Forget what was seen.**
   - `.claude/rules/events.md` holds the rule: state learned from what the game shows around the player (vignettes, POIs, widgets, the player's map) is forgotten when the player leaves that map, at `PLAYER_ENTERING_WORLD` and when the window that watches it hides. It points to the `timeline` scenarios that prove it (`left the island`, `after a loading screen`).
   - `REVIEW.md`'s Correctness pass names it for every area, since the world map and zone features observe the player's surroundings too.
   - Evidence: the diff; `Check-Repo.ps1` keeps the `instructions` budgets.
2. **Probe the list, not only its entries.** `.claude/rules/taint.md` says that a table a `C_*` call returns is probed with `canaccesstable` before it is walked, and a value before it is tested, with the vignette list as the example. It points to the kit check (Done when 8). Evidence: the diff.
3. **The brief check, enforced.** The `work-items` lint fails a signed brief without a `Brief check:` line under *Decisions* (Done when 10), in folders dated from this work's merge on. Evidence: `Test-WorkItems.ps1` with one fixture that passes and one that fails.
4. **The review findings table, enforced.**
   - The `work-items` lint fails a `Status: done` plan without a `## Review findings` table (Done when 11), or with a row whose lesson is empty or names a file that doesn't exist, in folders dated from this work's merge on.
   - This work item's own plan has the table.
   - Evidence: `Test-WorkItems.ps1` with fixtures that pass and fail.
5. **The small gaps.**
   - `CONTRIBUTING.md` lists `test:`.
   - The playbook's *Work folder* item names a plan's statuses (`draft`, `accepted` while building, `done`).
   - `.claude/rules/tests.md` says where `Recorded` comes from: the headless run, and for GUI behaviour also the in-game before-run.
   - `REVIEW.md`'s *Gate* matches the self-merge rule: the session merges, and harness merges ask Krowi.
   - Evidence: the diff.
6. **The proof run** (Decision D3). A fresh builder reruns the cold-start test on `18c26f24` with this work's rule and review files laid over it.
   - Evidence: its diff forgets a seen boss on leaving, at a loading screen and on hide, and probes the vignette list before walking it. Or the gap is recorded in `plan.md`, and the rule text is reworded once and run again.
   - One run is indicative, and the brief says so where it reports it.
7. `Check-Repo.ps1` reports 0 errors.

In the kit (Krowi_ClaudeKit, D1 = B):

8. **The `secret-list` check**, a new rule among the kit's Blizzard-API rules (`tools/blizzard-api.lua`, run by the edit hook and `Check-BlizzardApi.ps1` in every repo that loads the kit).
   - It flags a table returned by a listed call that is walked (`ipairs`, `pairs`, `#`) or indexed in the same function without a `canaccesstable` probe on that variable first.
   - The list of calls is a hand list, each entry with its source: a call goes on it once play shows its table can be secret. The docs mark nothing on `C_VignetteInfo.GetVignettes`, yet KAF found its GUIDs secret in play (the `issecretvalue(guid)` probe in `Features/EventReminders/Timeline/Timeline.lua`). Changed after the signature (D5): the calls the docs mark are left out.
   - A case `.claude/blizzard-api.allow` lists is skipped, as for the other rules.
   - Evidence: kit test cases. The surge's `BossUp` before its review (`54b6cc48`) is flagged, the merged one (`fd77c6fa`) is not, and an allowlisted case passes. A whole-tree run on every enrolled repo gives a count per repo, recorded in `plan.md`.
9. **The general lessons in `WowAddons.md`**, *WoW facts that bite*: what the game shows around the player is forgotten when the player leaves that map, at `PLAYER_ENTERING_WORLD` and when the watching window hides; and the secret probe applies to a returned table before its entries, enforced by `secret-list`. The kit `README.md` documents the rule. Evidence: the diff, and the workspace `CLAUDE.md` republished on the merge.

In the global skill (`claude-global`, D4):

10. **The brief check.**
    - Stage 2 of the skill's playbook: before the maintainer is pointed to the brief, a fresh subagent reads only the brief, with the prompt in a new `reference/brief-tester.md`. It writes the test cases each *Done when* implies and reports every case that two parts of the brief answer differently.
    - The drafting session fixes the brief or puts the conflict to the maintainer as a decision. The brief records the run as a `Brief check:` line under *Decisions* (date, model, cases, conflicts and what became of them). Its cases become the build's test list where the repo has tests.
    - The brief template has the line, and the playbook's brief section names it. Work without a brief (small work, routine skill runs) has no check.
    - Evidence: the prompt, run from the branch on the surge brief as signed (`18c26f24`), reports the conflict between decision (1) and Done when 1, case 4.
11. **Every review finding names its lesson.**
    - Stage 5: the review's findings go into `plan.md`'s `## Review findings` table: finding, where it was fixed, and lesson. The lesson is the file it went to, by stage 6's write-back table (an instruction file, a skill, a lint rule, a test, the backlog), or `none: <why>`.
    - The plan template has the table.
12. **The global repo's own checks pass** on the merged result: its three test files print "All checks passed"; the shape check (`tools/Test-Playbooks.ps1`) passes on every listed repo; the publisher's dry run in a scratch clone lists only `playbook.md`, the two templates, `SKILL.md` if its steps change, and the new `reference/brief-tester.md`.

## Decisions
- **D1: Where the kit's part goes.** The secret-list probe is a mechanical bug class, and the kit's rule is that such a class becomes a kit check, for every repo. The "forget what was seen" lesson holds beyond KAF too.
  - **(A) Recommended: this brief does KAF only; a kit issue at the close carries the check and the general lesson.**
    - You notice: KAF's rules change now; the kit check comes later, with its own signature.
    - Cost: until then the list probe is text only. The check also needs research (which game calls return tables that turn secret), which would double this brief.
  - **(B) This brief covers the kit too.**
    - You notice: one signature, two PRs, both harness, so you merge both.
    - Cost: a bigger brief and a longer wait for the KAF part.
  - Without a decision: the kit part has no home and stays undone.
  - **Answer** (Krowi, 2026-12-12): "B: include the kit".
- **D2: How a brief gets checked before you sign.**
  - **(A) Recommended: a fresh `brief-tester` subagent that reads only the brief** (Done when 10).
    - You notice: a brief comes a few minutes later, and sometimes with one more question.
    - Cost: one subagent run per brief. Its size is measured on the first three briefs and reported in this work's `plan.md`. Small work and data skill runs have no brief, so they don't pay it.
  - **(B) The drafting session checks its own brief against a checklist.**
    - No extra cost, but it has the same blind spot: the session that wrote the surge brief didn't see the conflict.
  - **(C) Nothing.**
    - The next contradiction shows up as a build you didn't expect.
  - **Answer** (Krowi, 2026-12-12): "A: brief-tester".
- **D3: The proof run (Done when 6).**
  - **(A) Recommended: rerun the cold-start test.**
    - Cost: about 270k tokens and 20 minutes, from the first run.
    - It shows whether the new rule texts actually reach a builder.
  - **(B) Only the brief check on the surge brief.**
    - Cheap, but the rule texts stay unproven until a real build hits one.
  - **Answer** (Krowi, 2026-12-12): "A: full rerun".
- **D4: Where the brief check and the review findings table live.** Neither is about WoW: a self-contradicting brief or a lesson left in one plan can happen in any repo.
  - **(A) Recommended: the global skill.** The rules and the `brief-tester` prompt go where the brief and plan templates are; each repo's lint, where it has one, enforces them.
    - You notice: every repo you work in gets them, and there is a third merge (the global repo publishes to every session on this PC).
    - Cost: one more repo in this brief; the rules have one cold-start run behind them.
  - **(B) The kit:** every Krowi WoW repo, but not the others.
  - **(C) KAF only,** as the first draft had it.
  - **Answer** (Krowi, 2026-12-12): "yes rewrite brief", to the question whether to put both rules in the global skill.
- **D5: The documented calls in `secret-list` (after the signature, from the sample in `plan.md` *Results*).** The docs mark 42 table-returning calls as possibly secret. Over the 17 repos that load the kit, they add one hit: `C_Calendar.GetDayEvent` in KAF, whose fields turn secret while the table stays readable, and which KAF rightly probes per field. The markers don't say whether the table or its fields turn secret.
  - **(A) Recommended: the hand list only.** No false hits; a call joins once play proves its table secret. The documented calls stay a rule text.
  - **(B) Keep the docs list as signed.** KAF's correct calendar code needs an allowlist line, and every new hit needs checking in play.
  - **Answer** (Krowi, 2026-12-12): "Hand list only".
- **Decided by the session:**
  - **The brief check's record is one line in the brief.** The lint can see a line; it can't see that the agent ran.
  - **The `brief-tester` is a prompt file in the skill, not an agent file.** The drafting session starts a fresh subagent with it, so no repo installs anything and every repo gets the same prompt.
  - **The lesson table lives in `plan.md`,** where the Results already are. The lint checks that a named file exists, not that the lesson in it is good.
  - **The lint stays per repo.** The global skill has no lint of its own; KAF's `work-items` lint enforces both rules here. Other repos rely on the rule text until they add one (a line in `claude-global`'s backlog).
  - **The rules apply only to folders from this work's merge on,** as the skill already says of older folders, so KAF's 107 older folders don't fail.
  - **The `brief-tester` model:** Sonnet first, since it reads one file and writes cases. Its first three runs show whether it finds what Opus would; the result goes in `plan.md`.
  - **`secret-list` starts as a warning.** It changes every enrolled repo at once, and their existing hits are addon code, which this brief doesn't change. The hits go to `docs/backlog.md` in KAF and to one kit issue for the other repos. The warning becomes an error in the work item that clears them.
  - **The kit and global parts have no work folder of their own.** Their PRs link this brief, which holds their decisions and proof, as the kit brief of 2026-11-30 did the other way round.

Brief check: 2026-12-12, Sonnet, 61 cases, 6 conflicts, 19 gaps: run after the signature and the build, since the check started on this folder's own day; the build or D5 settled each conflict and the build, its tests or the backlog each gap ([plan.md](plan.md), *Brief check*).

## Rollout
1. Krowi signs. This is harness work in all three repos (`Get-ChangeClass.ps1`: lint, rules, playbook, kit tools; the global skill), so the signature also approves `plan.md`.
2. `plan.md`.
3. **The kit first**, in a kit worktree on `feature/2026-12-12-secret-list`: the `secret-list` cases test first, then the rule, the list and `Update-UiSource.ps1`, then `WowAddons.md` and `README.md`. Then the kit's tests, the whole-tree count per repo, and `/code-review`. Push, then the kit PR. **Krowi merges** (every kit change is harness).
4. **Then the global skill**, in a `claude-global` worktree on `feature/2026-12-12-brief-check`: `reference/brief-tester.md`, the two templates, the playbook's brief section and stages 2, 5 and 6, `SKILL.md` if its steps change, and the backlog line. Then the `brief-tester` run on the surge brief from the branch, the repo's tests, the shape check, the publisher's dry run in a scratch clone, and `/code-review`. Push, then the merge into `main` that the signature names (the repo's *Stricter rules*); the auto-mode classifier refuses Claude's own merges into `main`, so this is a PR that **Krowi merges**. Then `main` is pulled in `C:\git\claude-global`, whose hooks publish the skill.
5. **Then KAF**, in this worktree: the lint fixtures test first, then the rules, `REVIEW.md`, the playbook and `CONTRIBUTING.md`.
6. With D3 (A): the cold-start rerun in a local spike worktree, which is removed afterwards along with `spike/2026-12-11-cold-start-surge`.
7. `/code-review` on the KAF diff, its findings recorded in this plan's own *Review findings* table.
8. Push, then the KAF PR. **Krowi merges** (harness: the guard asks).
9. The backlog line for KAF's `secret-list` hits, and the kit issue for the other repos' hits. Then close: all three checkouts back on `main`, the worktrees and branches removed.

## Undo
- **KAF:** revert the PR. The lint checks only folders dated from the merge on, so a revert breaks no older folder. A brief or plan written in the new shape still passes the old lint, which ignores the extra line and table.
- **Kit:** revert its PR. The workspace `CLAUDE.md` is republished without the two lessons, and `secret-list` is gone from every repo at once. Since it only warns, nothing depended on it.
- **Global skill:** `git revert -m 1 <merge>` on `main`; the hooks republish the previous skill. Briefs and plans written meanwhile keep their extra line and table, which nothing reads any more.
- The kit issue and the backlog lines are closed or removed with a note.

## Areas of concern
- **Data leaving the machine:** the PR on the public KAF repo, and the PRs on the private kit and `claude-global` repos and the kit issue. They hold process text, file names and the surge item's findings; no player or account data.
- **Every session on this PC loads what `claude-global`'s `main` publishes,** your work repos included: from the merge on, every brief anywhere costs one `brief-tester` run before you sign, and every plan gets one table. Folders written before keep their shape (the skill's own rule).
- **Every enrolled WoW repo changes at once** when the kit PR merges: a new warning on edits that walk a listed table, and two more lessons in the workspace `CLAUDE.md`, which loads into every session. Warning only, and the lessons are a few lines.
- **The shape check:** a change to the skill's `playbook.md` runs `Test-Playbooks.ps1` on every listed repo before the merge; a repo that fails because of it gets a message to its session first.
- **Embedded libraries:** `secret-list` sees `Libs/` as the other Blizzard-API rules do. A hit in a library is fixed in `Krowi_Libraries`, never in an addon's copy, and goes on the kit issue.
- **Money, live devices, anything irreversible:** none. No game client starts, and nothing deploys.
- **Taint and secret values:** no addon code changes; only the rule texts about them.
- **Retail, Mists and Forever; plugins and skins; saved variables; every locale; background jobs:** none. No addon code, saved variable or locale file changes.
- **The data snapshots and the headless pipeline:** none. Only the `work-items` lint rule and its fixtures change.
- **Instruction budgets:** `REVIEW.md`, `events.md` and `taint.md` grow by a few lines each, within the `instructions` rule's 8 KB per rule.

### Rules nothing enforces
- **That the `brief-tester` read only the brief.** Its prompt says so; the `Brief check:` line can't prove it.
- **The brief check and the lesson table outside KAF.** Only KAF's lint checks them until another repo adds one.
- **That a named lesson is a good one.** The lint sees that the file exists; the review judges the rest.
- **`secret-list` sees only straight-line code.** A table passed through a parameter, an upvalue or another table is not seen, like the `blizzard-frames` rule. The hand list is only as complete as what play has shown.

## Needs you
1. D1 to D4, then the signature.
2. The merges: the kit PR, the `claude-global` PR, then the KAF PR (all harness).

The signature covers:
- **In KAF:**
  - the branch `docs/2026-12-12-cold-start-gaps` and its pushes;
  - edits to `.claude/rules/events.md`, `.claude/rules/taint.md`, `.claude/rules/tests.md`, `REVIEW.md`, `CONTRIBUTING.md`, `docs/sdlc-playbook.md`, `docs/backlog.md`, `.claude/tools/WorkItems.ps1` with its fixtures and `Test-WorkItems.ps1`, and this work folder;
  - the PR.
- **In the kit:**
  - a worktree on `feature/2026-12-12-secret-list` and its pushes;
  - edits to `tools/blizzard-api.lua`, `tools/BlizzardApi.ps1`, `tools/Check-BlizzardApi.ps1`, `tools/Update-UiSource.ps1`, a new list file for `secret-list` and its tests, `WowAddons.md` and `README.md`;
  - the PR, and one issue for the other repos' hits.
- **In `claude-global`:**
  - a worktree on `feature/2026-12-12-brief-check` and its pushes;
  - edits to `home/skills/ai-native-sdlc/playbook.md`, `templates/brief.md`, `templates/plan.md`, `SKILL.md`, a new `reference/brief-tester.md`, and `docs/backlog.md`;
  - the PR and its merge into `main`, which publishes the skill to every session; then pulling `main` in `C:\git\claude-global`.
- **Runs:**
  - the whole-tree `secret-list` count in every enrolled repo (read-only);
  - the shape check and the publisher's dry run, in a scratch clone against a scratch copy of the live folder;
  - the `brief-tester` and cold-start subagent runs, in local spike worktrees removed afterwards with their branches, `spike/2026-12-11-cold-start-surge` included;
  - `/code-review` on all three diffs.

## Out of scope
- Fixing the existing `secret-list` hits in any repo's addon or library code: the KAF backlog line and the kit issue hold them.
- A `work-items` lint in other repos: the line in `claude-global`'s backlog.
- Going back through older work folders for review findings that never became lessons: a line in `docs/backlog.md`.
- An independent tester that writes the scenario code before the build. The `brief-tester` lists cases; the builder still writes the scenarios.
- The unattended factory steps (kit #38 to #41).
- Any addon code, the surge timeline's included.