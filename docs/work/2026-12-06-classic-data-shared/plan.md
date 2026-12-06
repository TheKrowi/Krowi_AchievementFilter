# Plan: Classic data that copies Retail's, kept once in Shared
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `DataAddons/Shared/03_WrathOfTheLichKing/TooltipData.lua`, `04_Cataclysm/TooltipData.lua` and `05_MistsOfPandaria/TooltipData.lua`, plus `05_MistsOfPandaria/PetBattleLinkData.lua`: new files, Retail's bytes.
- `DataAddons/{Retail,Classic}/0{3,4,5}_*/TooltipData.lua` and `.../05_MistsOfPandaria/PetBattleLinkData.lua`: deleted.
- `Files.xml` of `DataAddons/Shared/0{3,4,5}_*` (Script added) and of `DataAddons/{Retail,Classic}/0{3,4,5}_*` (Script removed).
- `DataAddons/Shared/CategoryData_Events.lua`: Retail's file, unchanged. Classic's two Plunder lines (20508, 20509) are dropped: Classic does not register them, and Retail lists them under Plunderstorm.
- `DataAddons/Shared/CategoryData_PvP.lua` is Retail's file with three changes:
  - the Strand name becomes `addon.L["Strand of the Ancients"] .. (addon.Util.IsMainline and CT.Legacy or "")`;
  - the TBC, Wrath, Cata and Mists season nodes take Classic's arena season ids at Classic's positions. Classic's lists are supersets of Retail's in the same order, and Retail registers none of the added ids;
  - Retail's comments are kept.
- `DataAddons/Shared/CategoryData_Specials.lua`: Retail's file, with Classic's Collector's Edition ids 8913 and 8915 after 6848. Retail does not register them, and Classic does not register Retail's 8916 and 8917.
- `DataAddons/Classic/CategoryData_Specials.lua`: only Ta's Pet Collection, attached to the Specials root through `KrowiAF.NewInjection(971)`. Retail registers 14 of its ids, so it cannot sit in the shared tree.
- `DataAddons/{Retail,Classic}/CategoryData_Events.lua` and `CategoryData_PvP.lua` are deleted, as is `Retail/CategoryData_Specials.lua`. Each `Files.xml` follows: Shared lists the three tab files after its includes, Retail lists none, and Classic lists `CategoryData_Specials.lua`.
- `.claude/tools/headless/snapshots/CategoryTree.Classic.txt`: the reviewed diff.
- `_Packaging/Changelog.md`: a `### Fixed` line under 107.2.
- `.claude/skills/migrate-to-shared/SKILL.md`: a section on whole files and tab trees.
- `docs/codebase-analysis.md` row 54: its status.

## Order of work
1. Move the four files, then run the checks: load-data Both, snapshot-data -check and snapshot-categories -check, all at 0.
2. Build the Events tree, then the checks: only `CAT` lines change in Classic's category diff.
3. Build PvP and Specials, then the checks: Classic's category diff adds 31 + 50 `ACH` lines, removes none and reorders none; Retail matches.
4. Regenerate the Classic category snapshot (`-write`), review its diff and commit it with the data.
5. Changelog, skill, row 54. Then `Check-Repo.ps1 -ChangedOnly`, `data-verifier` on the result, and `/code-review`.
6. In game on Retail, then Mists: deploy, `/reload`, `Read-GameErrors.ps1`, screenshots of Events, PvP and Specials.
7. Open the PR and merge it.

## Risks
- **A wrong id order in a merged node.** Guard: Retail's snapshot must match exactly, and Classic's diff must hold only added lines.
- **An injection on Classic lands somewhere other than last in Specials.** Guard: the Classic snapshot diff.
- **A real client fails where the headless stubs pass,** for example a name helper that returns nil on Classic for a Retail-only journal or map id. Guard: the in-game `/reload` with `Read-GameErrors.ps1` on Mists. The Shared expansion files already call these helpers with Retail-only ids.
- **The headless loader not reading a new `Files.xml` entry.** Guard: load-data's file count changes by the expected amount.

## Proof
- `lua.exe .claude\tools\headless\load-data.lua "$PWD" Both` reports 0 problems.
- `snapshot-data.lua "$PWD" Both -check` reports 0 mismatches.
- `snapshot-categories.lua "$PWD" Both -check` reports Retail matching. Classic's diff is reviewed: after step 2 only `CAT` lines; after step 3, plus 81 `ACH` lines and nothing removed.
- In game: no new BugGrabber row on Retail or Mists, and screenshots of the three tabs.

Results, 2026-12-06:
- **Headless:** load-data Both reports 0 problems, and snapshot-data and snapshot-categories report 0 mismatches. Retail's category snapshot is unchanged. Classic's diff adds 81 `ACH` lines and removes none. `data-verifier` is clean. `Check-Repo.ps1` (whole tree) reports 0 errors.
- **Mists (5.5.4), in game:** PvP > Battlegrounds lists Deepwind Gorge, Silvershard Mines and Temple of Kotmogu. Strand of the Ancients keeps its Classic name. Specials ends with Ta's Pet Collection. Events shows WoW's Anniversary with id 1173. No empty category shows. `Read-GameErrors.ps1 -Client Classic` after a `/reload` shows 0 rows. This answers the code review's question about a nil category name (16544) on Mists: no error.
- **Retail, in game:** deployed and in the world, and the debug chat shows the data load finished. Not driven further: KrowiGameInput is disabled on Krowi (Frostmane), so the kit refused every command, `/reload` and `-Quit` included. The headless check proves Retail's tree is unchanged; its error log waits for the follow-up below.

## Follow-ups
- Check after: 2026-12-07 | Done when 5 | `Read-GameErrors.ps1` (Retail) after the next Retail `/reload` on a build with this merge shows no row from the files this item moved | proven 2026-12-06: `main` at c113661d deployed to Retail and reloaded; `Read-GameErrors.ps1` shows 0 rows for the addon. The Events, PvP and Specials tabs show as before, and Ta's Pet Collection is absent on Retail.