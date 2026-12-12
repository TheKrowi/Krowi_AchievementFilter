# Plan: what a fresh builder missed becomes rules and checks
Brief: [brief.md](brief.md). Status: done

Harness work in three repos; the brief's signature (Krowi, 2026-12-12) approves this plan.

## Files that change
**Kit** (worktree `.claude\worktrees\feature-2026-12-12-secret-list`, branch `feature/2026-12-12-secret-list`):
- `tools/blizzard-api.lua`: rule `secret-list`, Warning. The register tracker tags the first result register of a `CALL` whose callee is a listed name (a `C_X.Y` read or a global) with the call. A tagged value that is indexed (`GETTABLE` with it as the table, `SELF` excluded), measured (`LEN`) or passed as the first argument to `ipairs`, `pairs` or `next` before a `canaccesstable` call took it as an argument is reported once per call site (kind `secretlist`, name the call).
  - The probe replaces the value with a probed copy in every register that holds it, never changes it in place, so a join where only one path probed drops it (no report) and `Merge` keeps its rule.
  - `Call() or {}`: a register written by `NEWTABLE` is marked fresh, and a join of a tagged value with a fresh table keeps the tag, so KAF's idiom is seen.
  - A new sixth argument names the list (`""` for no check), after `staleMode`, so every existing caller is unchanged. `secretlist` joins `ruleOfKind`, and the stale-allowlist pass skips a kind whose rule did not run.
  - KAF's `Check-Repo.ps1` calls the tracker itself and is not in the signed file list: it doesn't pass the list in this work (its changed-file promotion would make the warning an error at the Stop hook). The edit hook and `Check-BlizzardApi.ps1` run it; the KAF backlog line for the hits also holds that wiring.
- `tools/BlizzardApi.ps1`: `Build-SecretList`, which reads the live clone's generated API docs: a function (Type = "Function") with a function-level `SecretReturns`, `ConditionalSecret`, `SecretWhen*` or `SecretInChatMessagingLockdown` marker whose first return is a `table` or a structure; named `<Namespace>.<Name>`, or `<Name>` where `Namespace = ""`. Widget methods (`SecretReturnsForAspect`) stay out: the tracker does not follow methods. `Get-SecretList` caches it by clone head like `Get-CApiList`. The hand list `tools/secret-list.txt` is merged in, each line `<name>  # <source>`. `Invoke-BlizzardApi` passes the merged list.
- `tools/Check-BlizzardApi.ps1`: passes the list; prints the per-rule counts it already prints.
- `tools/Update-UiSource.ps1`: builds the secret list with the C_X.Y list.
- `tools/secret-list.txt` (new): `C_VignetteInfo.GetVignettes  # Krowi_AchievementFilter Features/EventReminders/Timeline/Timeline.lua, GUIDs found secret in play (docs/work/2026-12-07-surge-end-delay)`.
- `tests/Test-BlizzardApi.ps1`, `tests/fixtures/blizzard-api/{pass,fail}/Cases.lua`, a fixture list `tests/fixtures/blizzard-api/secret-list.txt`: cases for walk, index, `#`, `next`, `ipairs(Call())`, `Call() or {}`, the probe before, the probe on a copy, the probe after (still flagged), the probe on one branch only (not flagged, the known limit), the guarded probe `canaccesstable and not canaccesstable(t)`, an allowlisted case; and the two surge versions of `BossUp` (`54b6cc48` flagged, `fd77c6fa` clean) as fixtures cut from those commits.
- `WowAddons.md` (*WoW facts that bite*): the two lessons. `README.md`: the rule, its list and the allowlist kind `secretlist`.

**claude-global** (worktree under its `.claude\worktrees\` if gitignored there, else a sibling folder; branch `feature/2026-12-12-brief-check`):
- `home/skills/ai-native-sdlc/reference/brief-tester.md` (new): the prompt. Read only the brief; for each *Done when*, the cases it implies; for each case, the answer each part of the brief gives (Done when, Decisions with answers, Rollout, Out of scope); report the cases answered differently, the cases no part answers, and the count. Never read the repo, never fix the brief.
- `home/skills/ai-native-sdlc/playbook.md`: the brief section names the `Brief check:` line; stage 2 runs the check before pointing the maintainer to the brief; stage 5 records the review findings in `plan.md`'s table; stage 6 says the table's lesson column is where the write-back table's rows are filled in.
- `home/skills/ai-native-sdlc/templates/brief.md`: the `Brief check:` line at the end of *Decisions*. `templates/plan.md`: `## Review findings` with the table head.
- `home/skills/ai-native-sdlc/SKILL.md`: step 2 names the check, step 5 the table (one clause each).
- `docs/backlog.md`: a `work-items`-style lint for repos other than KAF.

**KAF** (this worktree):
- `.claude/tools/WorkItems.ps1` (a lesson in another repo is written `<Repo>: <path>` and its existence isn't checked): for folders dated from the cutoff on (an issue-numbered folder: the date on the brief's `Asked by` line), a signed or done brief without a `Brief check:` line under `## Decisions`, and a done plan without `## Review findings`, an empty lesson cell, or a lesson naming a path that doesn't exist (`none: <why>` passes). The cutoff is set in the last commit before the KAF PR, once the global skill is live, to the expected merge day, so no peer's brief signed before the skill publishes fails. If it covers this folder, this brief gets its own `Brief check:` line from a run before the PR.
- `.claude/tools/fixtures/work-items/{pass,fail}/`: one folder each way per rule; `Test-WorkItems.ps1`: the expected findings.
- `.claude/tools/README.md`: the `work-items` row.
- `.claude/rules/events.md`, `.claude/rules/taint.md`, `.claude/rules/tests.md`, `REVIEW.md`, `CONTRIBUTING.md`, `docs/sdlc-playbook.md`, `docs/backlog.md`: as the brief's Done when 1, 2, 5 and the backlog lines.

## Order of work
1. Kit worktree (`New-Worktree.ps1` from the kit). Fixtures and test cases first; run `tests/Test-BlizzardApi.ps1` and see the new cases fail.
2. The rule in `blizzard-api.lua` on the hand list first; the surge fixtures proven. Then the docs list builder, and before it is wired into the edit hook: a sample of its hits in KAF against the calls KAF already probes, since a `SecretWhen*` function may return an accessible table with secret fields, where `canaccesstable` is the wrong probe. If the docs list doesn't hold, the hand list ships alone and the change to Done when 8 goes to Krowi. Tests green; all kit tests that touch these files (`Test-BlizzardApi.ps1`, `Test-AfterEdit.ps1`).
3. Whole-tree `secret-list` count per enrolled repo (read-only), recorded under *Results*. `WowAddons.md`, `README.md`. `/code-review` on the kit diff, findings into *Review findings*. Push, kit PR linking this brief; Krowi merges.
4. claude-global worktree. `reference/brief-tester.md` first, then run it (fresh Sonnet subagent, the surge brief at `18c26f24` written to the scratchpad) and record the result: it must name decision (1) against Done when 1, case 4. Then the playbook, templates, `SKILL.md`, backlog. Its three test files, the shape check, the publisher's dry run in a scratch clone. `/code-review`. Push, PR; Krowi merges; pull `main` in `C:\git\claude-global` (the hooks publish); confirm `~/.claude` matches `home/`.
5. KAF: the work-items fixtures and expected findings first (`Test-WorkItems.ps1` fails), then `WorkItems.ps1` (green). Then the rules, `REVIEW.md`, playbook, `CONTRIBUTING.md`, README row.
6. The cold-start rerun (D3): a spike worktree from `18c26f24` with this branch's `.claude/rules/`, `REVIEW.md` and playbook laid over it, a fresh builder briefed as in [cold-start.md](cold-start.md). Compare its diff with the two checks of Done when 6; record under *Results*. If it misses, reword the rule once and run again. Remove the spike worktrees and branches, `spike/2026-12-11-cold-start-surge` included.
7. `Check-Repo.ps1` (whole tree), `/code-review` on the KAF diff, findings into *Review findings*.
8. Push, KAF PR; Krowi merges. Then the backlog lines (KAF's `secret-list` hits; the global lint), the kit issue for the other repos' hits, and the close.

## Risks
- **A false `secret-list` hit on every edit in every repo.** It only warns; the fixtures cover the probe on a copy and after a branch; the whole-tree counts are read before the PR, and a noisy pattern is fixed or listed before it ships.
- **The docs' list is wide** (stats, aura, unit identity calls). Only calls whose first return is a table are kept; the count goes in *Results*, and the rule is judged on the hits it finds, not the list size.
- **The rule misses KAF's own pattern** (`C_VignetteInfo.GetVignettes()` stored in a local and walked with `ipairs`). The surge fixture is that pattern, cut from the real commit.
- **The global merge publishes to every session at once.** The shape check and the dry run run on the merged result before Krowi merges; the revert republishes.
- **The brief-tester finds nothing on the surge brief.** Then the prompt is reworded once and rerun; a second miss goes to Krowi before the global PR.
- **The rerun spends 270k tokens and proves nothing new.** Accepted (D3); one run is indicative.

## Proof
- Kit: `pwsh -NoProfile -File tests\Test-BlizzardApi.ps1` prints its pass line with the new cases; the surge fixtures: `54b6cc48` one `secret-list` finding, `fd77c6fa` none.
- Kit: `Check-BlizzardApi.ps1` whole-tree in each enrolled repo, the `secret-list` count per repo under *Results*.
- claude-global: `tests/Publish-Home.Tests.ps1`, `tests/FollowUps.Tests.ps1`, `tests/ShapeCheck.Tests.ps1` print "All checks passed"; `tools/Test-Playbooks.ps1` passes every listed repo; the dry run lists only the expected files.
- claude-global: the brief-tester output on the surge brief names the conflict (Done when 10).
- KAF: `.claude\tools\Test-WorkItems.ps1` passes with the new fixtures; `Check-Repo.ps1` 0 errors.
- KAF: the rerun's diff checked for the two behaviours of Done when 6.

## Follow-ups
Check after: 2026-12-31 | Done when 10 | the first three brief-tester runs after the merge: model, tokens, conflicts found; whether Sonnet missed what an Opus run on the same brief finds

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Kit: only `canaccesstable` counted as a probe on the table | Krowi_ClaudeKit `de11fc7` | Krowi_ClaudeKit: tests/fixtures/blizzard-api/secret/Pass.lua |
| Kit: `unpack`, `table.*` and `wipe` on the table were not seen | Krowi_ClaudeKit `de11fc7` | Krowi_ClaudeKit: tests/fixtures/blizzard-api/secret/Fail.lua |
| Kit: hook changed without `claude plugin validate .` | not fixed; said in [PR #60](https://github.com/TheKrowi/Krowi_ClaudeKit/pull/60) | none: `claude` is not on PATH in this session; `plugin.json` and `hooks.json` are unchanged |
| Kit: test synopsis and README left out `secret-list` | Krowi_ClaudeKit `de11fc7` | none: a docs slip in this PR, fixed in it |
| Global: recording an answer counted as a change that needs another brief check | claude-global `e80ba79` | claude-global: home/skills/ai-native-sdlc/playbook.md |
| Global: the tester was said to see only the brief, though it loads the instruction files | claude-global `e80ba79` | claude-global: home/skills/ai-native-sdlc/reference/brief-tester.md |
| Global: `brief-tester.md` had no final newline | claude-global `e80ba79` | none: a slip in this PR, fixed in it |
| Global: a five-line brief pays the same check | not changed | none: D2 accepted one run per brief; the follow-up measures the first three runs |
| KAF: any `Status: done` line in a plan counted as the plan's status | `831e52b1` | .claude/tools/fixtures/work-items/pass/2099-01-01-building/plan.md |
| KAF: a lesson `Later: add a rule` passed as `<Repo>: <path>` | `831e52b1` | .claude/tools/fixtures/work-items/fail/2099-01-01-bad-lessons/plan.md |
| KAF: a pipe inside a cell shifted the lesson cell | `831e52b1` | .claude/tools/fixtures/work-items/pass/2099-01-01-lessons/plan.md |
| KAF: the forget rule did not load for the map and guide code | `831e52b1` | none: the rule's own `paths:`, fixed in this change |
| KAF: `Recorded` read as the in-game result, not the headless run's | `831e52b1` | none: wording in this change, fixed in it |

## Results
**The cold-start rerun, 2026-12-12** (Done when 6, D3).
- **Setup:** a spike worktree at `18c26f24` with only this work's rule changes laid over it as a patch (`.claude/rules/`, `REVIEW.md`, `CONTRIBUTING.md`, `docs/sdlc-playbook.md`, after the KAF review). The first run's prompt, word for word. The builder has to be started from a session inside the target worktree: a subagent inherits its parent's worktree, and the first attempt from this worktree was refused at once.
- **Cost:** about 290k tokens, 117 tool calls, 23 minutes (the first run: 270k, 89, 21).
- **The two misses of the first run are now covered,** checked in its code, not only its report:
  - forget what was seen on leaving the island, at `PLAYER_ENTERING_WORLD` and on hide (`Timeline.lua:1695`, `:1684`, `:1893`), with a scenario step for each and a mutation check that turns each step red when its forget is removed;
  - the vignette list probed with `canaccesstable` before it is walked (`Timeline.lua:76`).
- **The brief's contradiction came back,** as expected: the brief at `18c26f24` has no brief check. The builder resolved it a third way: a miss taken back once always waits for the second check. Two signed builds, three behaviours, which is the case for the brief check (Done when 10).
- **Confounds:**
  - One run.
  - `events.md` names the scenario (`fast-end`) and its step names, which the builder took from it. A builder on another item gets the rule, not the names.
  - No in-game step, no review.
  - The edit hook ran from the installed kit, without `secret-list` (PR #60 not merged).
- **What it still had to guess, for later:**
  - test first when the test needs a seam in addon code (`tests.md` doesn't say);
  - Lua 5.1's limit of 200 locals per chunk, which `Timeline.lua` nears (191);
  - whether a `SynchronousEvent` handler can re-enter itself.

**The brief-tester on the surge brief as signed (`18c26f24`), 2026-12-12** (Done when 10).
- **Run:** Sonnet, fresh subagent, the prompt of `reference/brief-tester.md` on the claude-global branch; 1 tool call (the one file read), about 83k tokens, 42 s.
- **Result:** 24 cases, 6 conflicts, 8 gaps.
- **Conflict 1 is the one the two builds diverged on:** Done when 1's "missing once, back, missing again ... still not over" against decision (1)'s "counts at once when the window saw it alive".
- **Two findings `/code-review` caught on the original build are in the report too:**
  - Conflict 3: nothing fires at the 30 s mark without a vignette update (review finding R2).
  - Gap 8: a pending miss when the window hides, the player leaves the island or the map changes (R1).
- **Its other conflicts** (Classic in Done when 1 against "Retail only", `Recorded` against `Target`) are real wording slips the original session corrected while building.

**Brief check on this brief, 2026-12-12** (the `Brief check:` line in [brief.md](brief.md)).
- **Why after the signature:** the lint checks folders from the global skill's merge on ([claude-global #2](https://github.com/TheKrowi/claude-global/pull/2), 2026-12-12), and this folder carries that date. The brief was not changed for it: the build already settled each case.
- **Run:** Sonnet, fresh subagent, the merged `reference/brief-tester.md` prompt; one file read, about 97k tokens, 104 s. 61 cases, 6 conflicts, 19 gaps.
- **Conflicts, and what settled them:**
  1. Done when 2's "probed with `canaccesstable`" against D5's per-field calendar probe: `taint.md` and `WowAddons.md` as built name the field probe for a readable table.
  2. Done when 9's "enforced by `secret-list`" against the hand list: the built text says the rule warns for the calls its hand list names.
  3. Done when 4's "names a file that doesn't exist" against `none: <why>`: the lint accepts `none:` with a reason (fixture `2099-01-01-lessons`).
  4. `Update-UiSource.ps1` in Rollout 3 against D5: not changed (*Results*, secret-list).
  5. The shape check's failing repo: none failed (the global run, `Test-Playbooks.ps1`).
  6. D2's three briefs measured in this plan: the 2026-12-31 `Check after:` line.
- **Conflicts 1 to 4 all come from D5,** a decision added after the signature. The merged skill now asks for another check then; this brief predates that rule.
- **Gaps:** the lint's start date and this line (3); the lint's fixtures (4 to 6, though an empty `Brief check:` line or an empty table is not checked); the kit's tests and its hand list (7 to 10, a direct `ipairs(C_X.GetList())` included in `Fail.lua`); the rerun covering both misses at once (11); the merged skill and templates (12, 13, 15, 16); the kit and global rows of *Review findings* (14); the merge order kit, global, KAF (17); the backlog's `Check-Repo.ps1` line (18); the publisher publishing only `home/` (19). The rule text answers 1 and 2: no named scenario proves hide, and `PLAYER_ENTERING_WORLD` forgets with or without a map change.
- **For the 2026-12-31 check:** 19 gaps on a brief whose build answered all of them says the report is long; whether the gaps earn their reading is part of that measure.

**secret-list, the list's sources (2026-12-12, kit `1f2f282`).**
- The rule on the hand list passes every fixture: `Surge-54b6cc48.lua` one finding (line 11, `#guids`), `Surge-fd77c6fa.lua` none.
- The documented part (live 12.1.7 (71263)): 263 functions carry a function-level secret marker, 42 of them return a table or a structure first.
- Whole-tree counts in the 17 repos that load the kit:
  - hand list alone: 0 everywhere;
  - with the documented part: 1, `Krowi_AchievementFilter` `Data/EventData.lua:39`, `C_Calendar.GetDayEvent`.
  - After D5 (hand list only), the kit PR [#60](https://github.com/TheKrowi/Krowi_ClaudeKit/pull/60): 0 `secret-list` hits in every enrolled repo; Krowi_AchievementFilter's whole tree gives the same 57 findings as `main` (`-DryCount`); KAF's `Check-Repo.ps1` against the kit branch: 0 errors.
  - No repo has a hit, so the kit issue for the other repos' hits (*Rollout* 9) is not opened, and KAF's backlog line holds the `Check-Repo.ps1` wiring instead of hits.
  - The edit hook reports only errors, so a warning would never reach a builder: it now hands a `secret-list` warning to the session as context (`hookSpecificOutput.additionalContext`) and the edit stands. `Update-UiSource.ps1` needed no change once the documented part was dropped.
- That hit is correct code. `GetDayEvent` returns a readable table whose fields turn secret, and KAF probes a field (`canaccessvalue(event.calendarType)`), which play has proven. The markers say a return can turn secret, not whether the table or its fields do, so for a structure the rule's lesson (`canaccesstable` before walking) is the wrong one. Per *Order of work* 2 this departure from Done when 8 goes to Krowi.