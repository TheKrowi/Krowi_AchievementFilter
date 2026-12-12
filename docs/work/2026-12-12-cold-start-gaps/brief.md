# Brief: what a fresh builder missed becomes rules and checks
Asked by Krowi (maintainer), 2026-12-11. Source: idea, from the cold-start test ([cold-start.md](cold-start.md)).
Status: draft

## What you want and why
Before any autonomous setup (a watcher, drafter or builder), the project has to teach a fresh agent what it needs, so that knowledge isn't lost when work passes from one agent to the next. A cold-start test on [2026-12-07-surge-end-delay](../2026-12-07-surge-end-delay/brief.md) showed what it doesn't teach yet:

- **Game behaviour nobody wrote down.** A boss seen alive has to be forgotten when the player leaves the island, at a loading screen and when the window hides. The original builder and a fresh one both missed it; only `/code-review` caught it.
- **A rule that is written but not applied.** Both builders probed each vignette for secret values, but not the list itself.
- **Review findings that never become lessons.** Both findings above sit in one plan's Results and in code comments, never in a rule.
- **A brief that contradicts itself.** Two builds from one signed brief came out different in game.

The outcome: the next builder catches these without a review, and a brief's contradictions reach you before you sign, not after the build.

## Done when
1. **Forget what was seen.**
   - `.claude/rules/events.md` holds the rule: state learned from what the game shows around the player (vignettes, POIs, widgets, the player's map) is forgotten when the player leaves that map, at `PLAYER_ENTERING_WORLD` and when the window that watches it hides. It points to the `timeline` scenarios that prove it (`left the island`, `after a loading screen`).
   - `REVIEW.md`'s Correctness pass names it for every area, since the world map and zone features observe the player's surroundings too.
   - Evidence: the diff; `Check-Repo.ps1` keeps the `instructions` budgets.
2. **Probe the list, not only its entries.** `.claude/rules/taint.md` says that a table a `C_*` call returns is probed with `canaccesstable` before it is walked, and a value before it is tested, with the vignette list as the example. It points to the kit check (Done when 8). Evidence: the diff.
3. **The brief check.**
   - Before Krowi is asked to sign, a fresh subagent (`.claude/agents/brief-tester.md`) reads only the brief. It writes the test cases each *Done when* implies, and reports every case that two parts of the brief answer differently.
   - The drafting session fixes the brief or puts the conflict to Krowi as a decision. The brief records the run as a `Brief check:` line under *Decisions*, and its cases become the build's scenario list.
   - The playbook's *Stricter rules* holds it.
   - The `work-items` lint fails a signed brief without that line, in folders dated from this work's merge on.
   - Evidence: `Test-WorkItems.ps1` with one fixture that passes and one that fails. The agent run on the surge brief as signed (`18c26f24`) reports the conflict between decision (1) and Done when 1, case 4.
4. **Every review finding names its lesson.**
   - `plan.md` gets a `## Review findings` table: finding, where it was fixed, and lesson. The lesson is the file it went to (a rule, `REVIEW.md`, a scenario, a lint rule, the backlog) or `none: <why>`.
   - The playbook's stage 6 item says so.
   - The `work-items` lint fails a `Status: done` plan without the table, or a row whose lesson is empty or names a file that doesn't exist, in folders dated from this work's merge on.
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
   - The list of calls has two sources:
     - the calls whose returns Blizzard's generated API docs mark as possibly secret (`SecretReturns`, `ConditionalSecret`, `SecretWhen*`, `SecretInChatMessagingLockdown`), built by `Update-UiSource.ps1` like the `c-api` list;
     - a hand list, each entry with its source. The docs mark nothing on `C_VignetteInfo.GetVignettes`, yet KAF found its GUIDs secret in play (the `issecretvalue(guid)` probe in `Features/EventReminders/Timeline/Timeline.lua`).
   - A case `.claude/blizzard-api.allow` lists is skipped, as for the other rules.
   - Evidence: kit test cases. The surge's `BossUp` before its review (`54b6cc48`) is flagged, the merged one (`fd77c6fa`) is not, and an allowlisted case passes. A whole-tree run on every enrolled repo gives a count per repo, recorded in `plan.md`.
9. **The general lessons in `WowAddons.md`**, *WoW facts that bite*: what the game shows around the player is forgotten when the player leaves that map, at `PLAYER_ENTERING_WORLD` and when the watching window hides; and the secret probe applies to a returned table before its entries, enforced by `secret-list`. The kit `README.md` documents the rule. Evidence: the diff, and the workspace `CLAUDE.md` republished on the merge.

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
  - **(A) Recommended: the fresh `brief-tester` subagent above.**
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
- **Decided by the session:**
  - **The brief check's record is one line in the brief.** The lint can see a line; it can't see that the agent ran.
  - **The lesson table lives in `plan.md`,** where the Results already are. The lint checks that a named file exists, not that the lesson in it is good.
  - **The rules apply only to folders from this work's merge on,** so the 107 older folders don't fail.
  - **The `brief-tester` model:** Sonnet first, since it reads one file and writes cases. Its first three runs show whether it finds what Opus would; the result goes in `plan.md`.
  - **`secret-list` starts as a warning.** It changes every enrolled repo at once, and their existing hits are addon code, which this brief doesn't change. The hits go to `docs/backlog.md` in KAF and to one kit issue for the other repos. The warning becomes an error in the work item that clears them.
  - **The kit part has no work folder of its own.** The kit PR links this brief, which holds its decisions and proof, as the kit brief of 2026-11-30 did the other way round.

## Rollout
1. Krowi signs. This is harness work in both repos (`Get-ChangeClass.ps1`: lint, rules, agent, playbook, kit tools), so the signature also approves `plan.md`.
2. `plan.md`.
3. **The kit first**, in a kit worktree on `feature/2026-12-12-secret-list`: the `secret-list` cases test first, then the rule, the list and `Update-UiSource.ps1`, then `WowAddons.md` and `README.md`. Then the kit's tests, the whole-tree count per repo, and `/code-review`. Push, then the kit PR. **Krowi merges** (every kit change is harness).
4. **Then KAF**, in this worktree: the lint fixtures test first, then the rules, `REVIEW.md`, the playbook, `CONTRIBUTING.md` and the agent.
5. The `brief-tester` run on the surge brief at `18c26f24`.
6. With D3 (A): the cold-start rerun in a local spike worktree, which is removed afterwards along with `spike/2026-12-11-cold-start-surge`.
7. `/code-review` on the KAF diff, its findings recorded in this plan's own *Review findings* table.
8. Push, then the KAF PR. **Krowi merges** (harness: the guard asks).
9. The backlog line for KAF's `secret-list` hits, and the kit issue for the other repos' hits. Then close: both checkouts back on `main`, the worktrees and branches removed.

## Undo
- **KAF:** revert the PR. The lint checks only folders dated from the merge on, so a revert breaks no older folder. A brief or plan written in the new shape still passes the old lint, which ignores the extra line and table.
- **Kit:** revert its PR. The workspace `CLAUDE.md` is republished without the two lessons, and `secret-list` is gone from every repo at once. Since it only warns, nothing depended on it.
- The kit issue and the backlog line are closed or removed with a note.

## Areas of concern
- **Data leaving the machine:** the PR on the public KAF repo, and the PR and issue on the private kit repo. They hold process text, file names and the surge item's findings; no player or account data.
- **Every enrolled repo changes at once** when the kit PR merges: a new warning on edits that walk a listed table, and two more lessons in the workspace `CLAUDE.md`, which loads into every session. Warning only, and the lessons are a few lines.
- **Embedded libraries:** `secret-list` sees `Libs/` as the other Blizzard-API rules do. A hit in a library is fixed in `Krowi_Libraries`, never in an addon's copy, and goes on the kit issue.
- **Money, live devices, anything irreversible:** none. No game client starts, and nothing deploys.
- **Taint and secret values:** no addon code changes; only the rule texts about them.
- **Retail, Mists and Forever; plugins and skins; saved variables; every locale; background jobs:** none. No addon code, saved variable or locale file changes.
- **The data snapshots and the headless pipeline:** none. Only the `work-items` lint rule and its fixtures change.
- **Cost on every future brief:** one `brief-tester` run (D2). Every future plan also gets one table.
- **A departure from the global templates:** the brief's `Brief check:` line and the plan's `## Review findings` table are KAF additions. They are stricter, which a repo layer may be (playbook, *Layers*).
- **Instruction budgets:** `REVIEW.md`, `events.md` and `taint.md` grow by a few lines each, within the `instructions` rule's 8 KB per rule.

### Rules nothing enforces
- **That the `brief-tester` read only the brief.** Its prompt says so; the `Brief check:` line can't prove it.
- **That a named lesson is a good one.** The lint sees that the file exists; the review judges the rest.
- **`secret-list` sees only straight-line code.** A table passed through a parameter, an upvalue or another table is not seen, like the `blizzard-frames` rule. The hand list is only as complete as what play has shown.

## Needs you
1. D1, D2 and D3, then the signature.
2. The merge of the kit PR, then of the KAF PR (both harness: the guard asks you).

The signature covers:
- **In KAF:**
  - the branch `docs/2026-12-12-cold-start-gaps` and its pushes;
  - edits to `.claude/rules/events.md`, `.claude/rules/taint.md`, `.claude/rules/tests.md`, `REVIEW.md`, `CONTRIBUTING.md`, `docs/sdlc-playbook.md`, `docs/backlog.md`, `.claude/tools/WorkItems.ps1` with its fixtures and `Test-WorkItems.ps1`, a new `.claude/agents/brief-tester.md`, and this work folder;
  - the PR.
- **In the kit:**
  - a worktree on `feature/2026-12-12-secret-list` and its pushes;
  - edits to `tools/blizzard-api.lua`, `tools/BlizzardApi.ps1`, `tools/Check-BlizzardApi.ps1`, `tools/Update-UiSource.ps1`, a new list file for `secret-list` and its tests, `WowAddons.md` and `README.md`;
  - the PR, and one issue for the other repos' hits.
- **Runs:**
  - the whole-tree `secret-list` count in every enrolled repo (read-only);
  - the `brief-tester` and cold-start subagent runs, in local spike worktrees removed afterwards with their branches, `spike/2026-12-11-cold-start-surge` included;
  - `/code-review` on both diffs.

## Out of scope
- Fixing the existing `secret-list` hits in any repo's addon or library code: the KAF backlog line and the kit issue hold them.
- Going back through older work folders for review findings that never became lessons: a line in `docs/backlog.md`.
- An independent tester that writes the scenario code before the build. The `brief-tester` lists cases; the builder still writes the scenarios.
- The unattended factory steps (kit #38 to #41).
- Any addon code, the surge timeline's included.