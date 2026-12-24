# Plan: Transmog sets without a description in the menu and the tooltip
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Tests/Menu.lua`, `Tests/Tooltip.lua`, `.claude/tools/headless/run-tests.lua`: the scenarios and their models.
- `Features/RightClickMenu/TransmogSets.lua`, `Gui/AchievementTooltip/TransmogObjectives.lua`: the two texts.
- `DataAddons/Retail/10_Dragonflight/TransmogSetData.lua`: the sets of 18557; the data snapshot with it.
- `_Packaging/Changelog.md`: the line for players, under 108.2.

## Order of work
1. The scenarios, failing against the target; the before-run in game (`tooltip`, `menu`).
2. The two texts, `Recorded` set to `Target`.
3. The data, the snapshot, the changelog.
4. The in-game run on the finished build, the real menu and tooltip of 18557, `Read-GameErrors.ps1`.
5. Reviews, the pull request, the merge.

## Risks
- A set with a description could change: the `transmog-set-description` scenarios hold today's texts.
- Another branch edits `run-tests.lua` and the changelog too: `git merge-tree` against it before the merge.

## Proof
- Before the fix, headless: `menu` `transmog-set-no-description` = `error` ("attempt to concatenate field 'description' (a nil value)", `TransmogSets.lua` line 44), `transmog-set-empty-description` = `name and empty brackets`; `tooltip` = `id` ("3055, 3056, 3057, 3058") and `empty`.
- Before the fix, in game (Retail 12.1.7, Krowi, 2026-12-25 00:10): `tooltip` 6 passed, 0 failed, 1 skipped; `menu` 15 passed, 0 failed, 2 skipped; both `transmog-set-no-description` as headless ("3058"; the same error at line 44). The skips are the model-only sets and the BetterWardrobe click.
- After the fix, headless: `menu` 16 passed on both clients, `tooltip` 7 passed on Retail and 2 on Mists, 0 open; the data load `Both` 0 problems; the snapshot diff is the four `TRANSMOG 18557` lines and the totals; `Check-TransmogSets.ps1` 77 achievements equal, 0 different.
- After the fix, in game (Retail 12.1.7, Krowi, 2026-12-25): `menu` 15 passed, `tooltip` 6 passed, 0 failed; the matrix all-on, all-off and RightClickMenu-alone with `features`, `menu`, `tooltip` 143 passed, 0 failed; 0 errors of the addon in BugGrabber. The real menu of 18557 lists "Icebane Plate", and the real tooltip "Icebane Plate" on each of its nine slot lines.
- After the fix, in game (Mists 5.5.4, 2026-12-25): `menu` 11 passed, `tooltip` 2 passed, 0 failed, the transmog scenarios a SKIP as Mists has no such data; the same matrix 125 passed, 0 failed; 0 errors of the addon in BugGrabber.
- Of the 2310 registered sets only these four have no description (`Check-TransmogSets.ps1 -Ids`), so no player could reach the error and the changelog has no Fixed line.

decided: `menu` and `tooltip` on Retail and Mists plus the matrix with `features`, because `Get-AffectedSuites.ps1` printed exactly those and left nothing to decide.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| `/code-review` and the taint review: the `menu` suite would never get ready on Mists, as Ready waits for every scenario's `Id` and 40469 is a Retail achievement | `Tests/Menu.lua`: the scenario names its achievement in `SetText`, not `Id` | `Tests/Menu.lua`: the reason stands at `gameEnv.SetIds`; the in-game run on Mists, which `Get-AffectedSuites.ps1` asks for, catches a repeat |
| Data check: the plan named the category snapshot, the data snapshot changed | this file | none: a slip of the pen |