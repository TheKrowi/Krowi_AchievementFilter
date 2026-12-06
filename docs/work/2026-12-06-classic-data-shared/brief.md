# Brief: Classic data that copies Retail's, kept once in Shared
Asked by Krowi (maintainer). Source: the deep dive's row 18 ([KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe), Client specifics), Krowi's comment on it: "2,240 lines of Classic data copied from Retail. A tooltip fix made in one copy misses the other client. Medium, after the six, through `migrate-to-shared`." The full finding is row 54 of [docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md).
Status: done (merged in 8aad2464, [PR #501](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/501); the Retail error log is a follow-up in plan.md)

## What you want and why
Classic carries copies of Retail data. A fix made in one copy misses the other client. The aim is to keep each piece once, in `DataAddons/Shared/`, the way the achievement data already is.

Measured on `main` at c7a376e6 (line counts by `Get-Content`, tree differences by `git diff --no-index -U0` and by comparing the category snapshots):

| Copy | Classic lines | State |
|---|---|---|
| `TooltipData.lua` of Wrath, Cata and Mists, Mists `PetBattleLinkData.lua` | 1,268 | byte-identical to Retail's |
| `CategoryData_Events.lua` (Events tab) | 395 | Retail's tree with the content Classic lacks left out; on Classic it builds exactly what Retail's tree would, apart from one fixed id |
| `CategoryData_PvP.lua` and `CategoryData_Specials.lua` | 794 | drifted both ways (below) |

The drift has already reached players. **On Mists Classic, 62 Mists achievements that the addon loads sit in no category.** They show only through search, the Watch List or tracking. These are the Deepwind Gorge, Silvershard Mines and Temple of Kotmogu achievements (30), Realm First! level 90, 600 skill and Heroic dungeons (28), Diablo III (2), Hearthstone (1) and Crazy for Cats (1). `data-verifier` confirmed all 62 in the Mists Classic build 5.5.4.71317 (2026-12-06). Retail's PvP and Specials tabs gained these nodes, and Classic's copies never did. The other way round, Classic's trees hold nodes Retail lacks: Ta's Pet Collection, 75 Classic arena season achievements, two Collector's Edition entries and the "Strand of the Ancients" name without "(Legacy)".

## Done when
1. **The four identical files exist once**, under `DataAddons/Shared/03_WrathOfTheLichKing/`, `04_Cataclysm/` and `05_MistsOfPandaria/`, and the client copies are gone. Evidence: the diff; `load-data.lua Both` reports 0 problems; `snapshot-data.lua Both -check` reports 0 mismatches. Its `== Tooltips ==` and `== Pet battle links ==` sections hold these files' entries on both clients (checked: 1206 and 6606 are there), so the check covers what moves.
2. **The Events tab tree exists once**, in `DataAddons/Shared/CategoryData_Events.lua`. Evidence: `snapshot-categories.lua Both -check` shows Retail unchanged and no `ACH` line changed, added or reordered on Classic. Classic's diff holds only `CAT` lines: `Events > WoW's Anniversary` gets the fixed id 1173 it already has on Retail, and about 106 categories of Retail-only content are added. They have no achievement on Classic, so the window does not show them (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:82-95`; Classic's snapshot already holds 33 such). The diff is reviewed and committed.
3. **PvP and Specials, per decision 1.** For B, each tree exists once in Shared. The category snapshot diff then shows Retail unchanged, and on Classic only additions, none removed or reordered:
   - 31 `ACH` lines in PvP and 50 in Specials, which are the 62 achievements above plus 19 listed a second time;
   - the nodes those lines sit under;
   - empty `CAT` lines, which are not shown.

   A `### Fixed` line goes under 107.2. For A, the files stay as they are.
4. **No other change.** `snapshot-data -check` reports 0 mismatches after every step (the achievement data does not change). `Check-Repo.ps1 -ChangedOnly` reports 0 errors. `/code-review` findings are fixed or listed in the PR.
5. **In game on Retail and Mists:** after a `/reload`, `Read-GameErrors.ps1` shows no new row, and the Events tab (for B also PvP and Specials) shows its categories. Evidence: a screenshot of each moved tab per client from `Send-GameInput.ps1 -Screenshot`. No `/kaftest` suite walks the tab trees, so the headless snapshots are the proof of content and the game is the proof that it loads.
6. **Write-back:** the `migrate-to-shared` skill gets a section for whole files and tab trees, since it covers only `AchievementData` today. Row 54 of `docs/codebase-analysis.md` gets its status.

## Decisions
**1. The PvP and Specials tab trees.**
- **B. All three trees (recommended).** PvP and Specials also become one Shared tree each, built from Retail's. Classic keeps its own entries: Ta's Pet Collection, the 75 Classic arena season achievements, three Collector's Edition entries and the Strand name. What players see:
  - Retail: nothing changes.
  - Mists Classic: the 62 achievements appear where Retail has them. In PvP, Deepwind Gorge, Silvershard Mines and Temple of Kotmogu are new under Battlegrounds. In Specials, The Entitled Player gains Mists of Pandaria, Realm First! gains Level 90, 600 skill and Heroic dungeons, Promotions gains Diablo III and Hearthstone, and Other gains Crazy for Cats under Collections. Another 19 Mists achievements that Classic already lists elsewhere, mostly in the Expansions tab, are also listed in these tabs, as on Retail (Mists raid and exploration entries of The Entitled Player, Deepwind Gorge's 8360).
  - Cost: one Fixed changelog line, a larger category snapshot diff to review, and a Mists look at those two tabs.
- **A. Events only (changes least).** The four files and the Events tree move. PvP and Specials stay one copy per client. Players see nothing new on either client. Cost: 794 Classic lines stay copied. The 62 achievements stay in no category on Mists Classic until a separate item fixes them by hand in Classic's copy, which is the kind of drift this item exists to stop.
- **C. Defer all tab trees to the data design's Stage 4** (per-client scoping, [docs/data-design-review.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/data-design-review.md) §5.4). Only the four files move. Players see nothing new. Cost: 1,189 Classic lines stay copied with no date, and Stage 4 has no plan yet.

Answered by Krowi, 2026-12-06: "B".

Without a decision the build stops after Done when 2. The recommendation is B, because the 62 hidden achievements are the very harm this finding describes, and keeping each tree once is what stops it coming back. A fixes nothing for Mists players, and C waits on work that is not planned. All 62 exist in the Mists Classic build. The game database shows only that they exist, not whether they can still be earned; the addon's own obtainability data already says that on Classic. The order was checked by simulation: Retail's trees, run through Classic's registered ids and compared with Classic's snapshot line by line (`git diff --no-index`), add entries and remove or reorder none, once Classic's own entries are kept.

Decided by the session:
- **Where Classic's own nodes go (B).** Each is either attached from Classic's own file through `:Key("Name")`, which appends, or kept in the Shared tree behind `addon.Util.IsMainline`, the check the Shared expansion files already use for names. Ta's Pet Collection is the last node of Specials today, so attaching it after the shared tree keeps its place. The arena season and Collector's Edition entries are not registered on Retail, so they stay in the shared nodes unguarded (next bullet). The category snapshot proves the order either way.
- **Ids registered on only one client stay in the Shared tree unguarded.** The load drops them as `UnregisteredAchievement`, which `Data/LoadDiagnostics.lua` declares expected for Shared files, and a category left with no achievements is not shown (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:82-95`). An id that both clients register but only one tree lists is guarded instead (14 of Classic's Specials ids are registered on Retail).
- **Where things go.** The shared tab files load from `DataAddons/Shared/Files.xml`, after its expansion includes. The only outside functions they call, the Mythic+ builders (`shared.GetShadowlandsMythicPlus` and three more), are defined in `DataAddons/Shared/CategoryData.lua`, which loads first. (Corrected after signing: the draft placed those builders in Retail's expansion files. This is a mechanic, not a decision.) Classic's own nodes attach from `DataAddons/Classic/CategoryData_Specials.lua` through `KrowiAF.NewInjection`, which loads after. Tab order is fixed by `KrowiAF.CreateCategories`, not by load order. Auto-allocated category ids shift as parse positions, which the rules allow: they are never saved (`BrowsingHistory.lua:5-13`), and the category snapshot keys nodes by path.
- **When the two copies disagree,** Retail's comment text and method order win, as in `migrate-to-shared`. Classic's quoted comments (`-- "Aw, Isn't It Cute?"`) are a difference only in the comment.

## Rollout
1. Branch `feature/2026-12-06-classic-data-shared` and this work folder (done).
2. Move the four identical files, register them in the Shared expansion `Files.xml` files, and remove them from the client ones. Run the headless load and both snapshot checks.
3. Build the Shared Events tree, then run the checks and review Classic's `CAT`-only diff.
4. For B, build the Shared PvP and Specials trees, then run the checks and review Classic's diff against the 81 entries. Add the changelog line.
5. Update the skill and row 54. Run `Check-Repo`, `/code-review` and `data-verifier` on the result.
6. In game: run `Deploy.ps1 -WhatIf` and deploy to Retail, `/reload`, check errors and take screenshots of the moved tabs, then quit; then the same on Mists. One client at a time, with `Send-GameInput.ps1 -State` checked first.
7. Open the PR and merge it with a merge commit once the Done when checks pass. Release only through `krowi:release` on your go, as always.

## Undo
Each step is a commit of data files. Reverting the merge commit restores both clients' copies. No saved variable, migration or setting is involved.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none (data files in the repo; the PR is the only push).
- Taint and secret values: none; data files only, no GUI code, hooks or events.
- Retail, Mists and Forever: Retail and Mists both load the moved files, and the snapshots cover both. Forever does not load KAF yet (no 16001 in the `.toc`). A Shared tree is what Forever's Stage 5 would extend, not undo.
- Plugins and skins: plugins inject into categories by `:WithId` ids, and every one keeps its id. Classic's WoW's Anniversary gains id 1173, so an injection into it now also works on Classic. Skins: none.
- Saved variables and migrations: none; category ids that shift are auto-allocated ones, which are never saved.
- Every locale: no new string. B reuses existing names, and its changelog line is English only, like every changelog line.
- The data snapshots and the headless pipeline: they are the proof (Done when 1 to 4), and the baseline on `main` passes (0 problems, 0 mismatches).
- Background jobs: none.
- **A departure from a skill:** `migrate-to-shared` covers only `AchievementData` with `_S` keys. This item applies its rules (each thing in one place, Retail's text wins, proof by snapshots) to tooltip, pet battle link and category data. Done when 6 writes that into the skill.

### Rules nothing enforces
- Run only the suites the change can affect: the headless load and snapshots; no in-game suite covers the tab trees.
- The style of the changelog line (B).

## Needs you
- The signature, with decision 1.
- The in-game runs: whether the PC is free, if `Send-GameInput.ps1 -State` shows input in the last 5 minutes.

The signature covers the branch and worktree, the data, skill and docs files named above, the headless and in-game runs, pushing this branch, the PR and its merge.

## Out of scope
- The deep dive document itself (the parent session marks row 18).
- Stage 4 and 5 of the data design (client family, Forever's tree).
- Classic's `AchievementData.lua` files: their remaining entries differ on purpose, and `migrate-to-shared` already handled the rest.
- Any other Classic category gap outside PvP and Specials.