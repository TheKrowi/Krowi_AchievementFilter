# Brief: a lint for the addon's reach into Blizzard's code
Asked by Krowi (maintainer), 2026-12-07, after the explanation in this session ("yes"). Source: idea, ranked finding 16 of the deep dive of 2026-12-04 (the Claude Doc [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe)), row 56 of [docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md).
Status: done (2026-12-07; signed by Krowi, 2026-12-07: "sign"; merged in PR #512, no dated follow-ups)

## What you want and why
Most of KAF's fixes are taint: addon code that reaches into Blizzard's code, after which Blizzard's code runs tainted and something breaks later, often far from the cause. The rules against it are written down ([.claude/rules/taint.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/.claude/rules/taint.md), the workspace's *WoW facts that bite*), but only a few of them are checked, each added after its own bug (`collections-journal`, `settings-panel-close`, `globals`). The rest rely on `krowi:taint-reviewer` remembering them at review, which is late and not every turn.

The outcome: the lint that runs at the end of every turn (`Check-Repo.ps1`) fails as soon as code does one of these, so the session stops and either changes the code or lists the case with its reason:
- sets a CVar (`SetCVar`, `C_CVar.SetCVar`), which runs every `CVAR_UPDATE` handler tainted;
- assigns into a `C_*` table (`C_Foo.Bar = ...`);
- writes a field onto a Blizzard frame or table (`AchievementFrame.X = ...`), sets a script on one (`:SetScript`), or hooks one (`:HookScript`, and `hooksecurefunc` on a Blizzard frame or function: decision 2);
- calls a `C_X.Y` function the Retail client no longer has (today `removed-api` sees bare globals only, so a removed `C_X.Y` ships unseen and errors in the game).

Players see nothing. The next taint mistake of this kind is caught in the turn that writes it instead of in a player's BugSack after a release.

What it would not have caught: the Transmog Sets taint of [docs/work/2026-12-06-transmog-sets-taint](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-06-transmog-sets-taint). There the `SetCVar` sat inside Blizzard's journal code, which addon code opened; the rules see direct calls in KAF's own files only. Calls that open Blizzard's panels keep their own named rules (`collections-journal`, `settings-panel-close`).

### What it flags on `main` today (dry count, e106db43)
Addon files as the lint reads them (every `.lua` outside `Libs/`, `.claude/`, `docs/`, `raw/`), `Tests/` included.
- `SetCVar`: 3, all in `Tests/WorldMap.lua` (`miniWorldMap`, already in [docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md)).
- Writes into `C_*`: 0.
- `C_X.Y` calls (81 distinct, 304 reads): none missing on live 12.1.7 (71263), counting what Blizzard's API documentation lists plus every `C_X.Y` Blizzard's own code calls (the documentation alone misses two that exist, `C_PetJournal.GetPetInfoBySpeciesID` and `GetPetModelSceneInfoBySpeciesID`). Against Mists' documentation, 31 are missing, nearly all Retail-only code behind `IsMainline`.
- Field writes on Blizzard frames: 10 (`AchievementFrame.SearchBox`, `.ResetPosition`, `.wasShown`, `.Header` and five `.Header.*`, `AchievementTemplateMixin.ProcessClick`). Not counted: the 11 writes into `SlashCmdList` and `StaticPopupDialogs`, Blizzard's own tables for addons to register into (exempt by name).
- `SetScript` on a Blizzard frame: 1 (`AchievementMicroButton`, `Globals.lua:299`).
- `HookScript` on Blizzard frames: about 13 (`GameTooltip` 5, `SettingsPanel` 2, `AchievementFrame` 2, `AchievementFrameFilterDropdown` 2, `ItemRefTooltip`, `AchievementFrameComparison`).
- `hooksecurefunc` on Blizzard frames and functions: about 31 of 83 (`AlertFrame` 6, two of them in `Tests/PopUps.lua`, `WorldMapFrame`, `CalendarFrame`, the `AchievementFrame_*` functions, `SetItemRef`, `CollectionsJournal_SetTab`, ...).

"About": these are text searches; the rules' exact count, from the compiled code, is recorded in `plan.md`. The existing cases are not changed by this work: each goes on the allowlist with its reason, so only a new one fails.

## Done when
1. **The rules exist and fail on what they should.** `Check-Repo.ps1` has the rules `set-cvar`, `c-namespace-write`, `blizzard-frames` and `c-api` (names decided by the session). Each fails on a fixture that does the thing and passes on one that does not, in a permanent test (`Test-BlizzardApi.ps1` with `fixtures/blizzard-api/pass` and `fail`, built like `Test-WorkItems.ps1`). Evidence: the test's output, recorded in `plan.md` before the rules are wired into the tree run.
2. **`main`'s code is green, with every existing case listed.** A full `Check-Repo.ps1` run gives 0 errors; each existing case is on the allowlist with a reason (the work folder or backlog entry that covers it, or "older than the rule"). Evidence: the run's output, the allowlist's diff.
3. **A removed `C_X.Y` is caught.** The list of what Retail has is generated from the local `wow-ui-source` clone (API documentation plus every name Blizzard's own code calls), committed so the rule runs offline, and regenerated on a patch day like `Check-Repo.deprecated-api`. A name missing on live is an error; a name present on live but missing on the PTR clone is a warning (the removal is coming, but the code must still work on live), used only while the PTR clone's build is newer than live's (today it is not: PTR 12.1.0 (69587), live 12.1.7 (71263)). Evidence: a fixture with a made-up `C_X.Y` fails; the generator run twice on unchanged clones writes the same bytes.
4. **The turn's lint stays fast.** `Check-Repo.ps1 -ChangedOnly` takes no more than about a second longer than before. Evidence: the timing lines before and after, in `plan.md`.
5. **Documented.** One row per rule in [.claude/tools/README.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/.claude/tools/README.md); `.claude/rules/taint.md` names the rule beside each rule it now enforces; row 56 of `docs/codebase-analysis.md` records the lint part as fixed; a new row records the `AchievementMicroButton:SetScript` found here (it breaks "never `SetScript` a Blizzard frame's handler" and was in no list).
6. **Reviewed.** `/code-review` on the diff; findings fixed or listed in the PR.

## Decisions

**1. Where the rules live.** The same mistakes are possible in every Krowi addon, and the kit says a mechanical bug class becomes a kit check (`WowPlaybook.md`, stage 3).
- **A. (Recommended) In KAF's `Check-Repo.ps1` now; the kit later.** *You notice:* KAF's lint catches these from the merge on; the other addons don't yet. *Cost:* one PR. Lifting the rules into the kit for Krowi_ExtendedVendorUI, Krowi_Vendorer and the libraries is a follow-up work item, with the KAF rules as the proven version.
- **B. In the kit, with KAF as the first user.** *You notice:* the same in KAF; the other addons can switch it on with an allowlist of their own. *Cost:* two PRs (kit, then KAF) and a shared interface designed before it has been used once; each other repo still needs its own allowlist and dry count before it can turn it on.
- *Without a decision:* the rules go into KAF only (A), which is how `collections-journal` and `settings-panel-close` were built.
- *Why A:* the noise and the allowlist format are unproven; designing the shared version on one repo's real hits is cheaper than guessing it up front. The cost is that the kit's rule is followed one step late.

Answer (Krowi, 2026-12-07): "A: KAF first".

**2. Whether plain `hooksecurefunc` hooks on Blizzard frames and functions need a listing too.** `hooksecurefunc` is the allowed way to hook, but the kit's stricter rules make every hook on a Blizzard frame or function a brief decision, and today nothing enforces that.
- **A. (Recommended) Yes: every hook on a Blizzard frame or function is listed.** *You notice:* nothing in the game. A work item that adds a hook stops at the lint until the hook is listed with its reason, so it shows in the diff and the review. *Cost:* about 31 more lines in the allowlist (about 55 in all), and one line per new hook.
- **B. No: only `HookScript`, `SetScript` and field writes.** *You notice:* nothing. *Cost:* a new `hooksecurefunc` on a Blizzard function goes unseen until review, as today; the kit's rule stays unenforced.
- *Without a decision:* A.
- *Why A:* a `hooksecurefunc` post-hook still runs addon code inside Blizzard's call, after which anything it writes is the addon's; the listing is what makes each new hook a decision rather than a habit.

Answer (Krowi, 2026-12-07): "A: list them too".

**Decided by the session**
- *`c-api` checks against what Retail has now, not a list of what was removed.* In chat the session proposed a list of removals found by comparing builds, as `removed-api` keeps for globals. Checking against the current live clone gives the same answer for every name the addon reads (each existed when it was written, so missing now means removed), needs no older build (the clones are shallow, one build each), and also catches a mistyped name. Dry run: 0 hits on live today.
- *Retail only for `c-api`, not Mists.* Mists' API lacks 31 names the addon reads today, nearly all in Retail-only code behind `IsMainline`; a lint cannot see the branch, so a Mists check would be noise. Removals happen on Retail first; the in-game runs on Mists remain the check there.
- *All four rules cover `Tests/` too.* Test code runs in the player's game like any other; the rule is that an in-game test routine never sets a CVar. The three `Tests/WorldMap.lua` `SetCVar` calls go on the allowlist pointing to their backlog entry, whose fix (the player's own click) stays its own work item; so do the two `AlertFrame` hooks in `Tests/PopUps.lua`.
- *What counts as Blizzard's.* A global that the addon does not create itself (not `KrowiAF*`, not a frame name the addon's Lua or XML creates, not a library's) and that the `wow-ui-source` clone defines. Other addons' frames (ElvUI, GW2_UI in `Plugins/`) are not Blizzard's and are not checked. `SlashCmdList` and `StaticPopupDialogs` are exempt by name: Blizzard made them for addons to register into.
- *How the code is read.* From the `luac -l` listing the `globals` rule already makes; today it keeps only the global reads and writes, so the rules read the instructions that follow them (a field write, a method call such as `HookScript`, an index, `hooksecurefunc`'s arguments; checked on a probe file, each is visible in the listing). The intent is no second compile of the tree; Done when 4 judges the cost. It sees direct uses only: a Blizzard frame reached through a local (`local f = AchievementFrame; f.X = 1`) is not seen (below, Rules nothing enforces).
- *The allowlist.* One file, `Check-Repo.blizzard-api`, one line per file and name (`<path> <Name.field or Name:Method or function name>  # reason`), so one reason covers every line of a case in that file. The `.ignore` file keeps its other uses.
- *Secret-value guards and the headless stub* stay out (Out of scope): a pattern cannot tell whether a value can be secret, and the stub is a test-harness change of its own.

## Rollout
1. Branch `feature/2026-12-07-blizzard-api-lint` off `main` e106db43, in its worktree; this brief is its first commit.
2. `plan.md` (this is harness work, `Get-ChangeClass.ps1`; the signature covers its plan, `WowPlaybook.md`, Stricter rules).
3. Test first: the fixtures and `Test-BlizzardApi.ps1`, failing on the fail fixtures before the rules exist, recorded in `plan.md`.
4. The rules, the generator and the generated list, the allowlist from the dry count.
5. Full `Check-Repo.ps1`, the timing, the README, `taint.md` and `codebase-analysis.md` rows.
6. `/code-review`, PR against `main` linking this folder, merge by the session (no merge asks Krowi).
7. Back to `main`, worktree removed, branch deleted on GitHub.

No in-game step: nothing the game loads changes.

## Undo
- Steps 3 to 5: revert the merge commit; the rules, lists and test go together, and no addon file changes.
- One rule too noisy after the merge: list it as `* <glob>` in `Check-Repo.ignore` while a fix is made (a deliberate exception, with a comment), never by weakening the rule.

## Areas of concern
- *Data leaving the machine, money, live devices:* none; the lint runs locally on the checkout.
- *Anything irreversible:* none.
- *Taint and secret values:* the subject. No addon code changes, so no new taint; the rules may miss cases (direct uses only).
- *Every client the TOCs claim (Retail, Mists, Forever):* nothing loads differently; `c-api` checks Retail only (decided above).
- *Blizzard API changes:* the generated list goes stale between patch days, as `Check-Repo.deprecated-api` does; regenerated with it.
- *Other addons on the same frames, plugins and skins:* not checked by these rules (they are not Blizzard's).
- *Departure from the kit (decision 1, A):* the kit says a mechanical bug class becomes a kit check and the kit holds the only copy of a reusable check (`WowPlaybook.md` stage 3, `WowAddons.md`). A puts the rules in KAF first; the kit version is a follow-up in `plan.md`, not dropped.
- *Saved variables and migrations, every locale, data snapshots and headless pipeline, background jobs, embedded libraries, player-facing text:* none; no file of those changes (checked: the change is in `.claude/tools/` and `docs/` only).

### Rules nothing enforces
- A Blizzard frame or function reached through a local or a parameter (`local f = AchievementFrame`, a hook's `self`) is not seen; `krowi:taint-reviewer` and the review still carry those.
- An allowlist reason is not checked for truth; the review reads it.
- The generated `C_X.Y` list is only as current as the last `Update-UiSource.ps1` and regeneration.

## Needs you
- The two decisions above, then the signature.
- After that, nothing unless something comes up the brief did not foresee.

The signature covers: the branch and its worktree; new and changed files under `.claude/tools/`, `.claude/rules/taint.md`, `docs/codebase-analysis.md` and this folder; running `Check-Repo.ps1`, the new test and the generator; pushing this branch, opening its PR and merging it.

## Out of scope
- Changing any existing case on the allowlist (the micro button's `SetScript`, `AchievementFrame.ResetPosition`, the `WorldMap` test's CVar, the hooks): each stays until a work item of its own.
- Secret-value guards.
- The headless boot's stub that answers any unknown Blizzard name without error.
- The kit version for the other addons (decision 1, A: a follow-up).
- The playbook's *Stricter rules* row on hooks (enforced by "Nothing" today, in `docs/sdlc-playbook.md` and the kit's `WowPlaybook.md`): a write-back after the merge, in its own PR (`WowPlaybook.md`, stage 5), listed as a follow-up in `plan.md`.
- A `C_X.Y` check against Mists' API.