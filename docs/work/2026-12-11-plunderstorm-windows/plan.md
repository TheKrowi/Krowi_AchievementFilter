# Plan: Plunderstorm achievements get their two event periods
Brief: [brief.md](brief.md). Status: done

## Files that change
- `DataAddons/Retail/10_Dragonflight/AchievementData.lua` (20508, 20509: both windows) and `DataAddons/Retail/11_TheWarWithin/AchievementData.lua` (41152, 41153, 41154, 41156, 41157, 41160, 41163: the second window).
- `.claude/tools/headless/snapshots/Achievements.Retail.txt`: regenerated.
- `_Packaging/Changelog.md`: the 108.0 Fixed line on obtainability names Plunderstorm.

## Order of work
1. The `data-verifier` check of the nine ids: all exist on Retail 12.1.7 in the game's Plunderstorm category; before the edit none had `obtainable=`.
2. The windows, applied by exact-match replacement.
3. Headless pipeline `Both`, snapshots regenerated, the diff read, `Check-Repo.ps1 -ChangedOnly`.
4. Changelog, PR, merge.

## Risks
- A wrong date range: the dates are the wiki's; both runs are long over, so either end gives Past today.

## Proof
- `data-verifier`: nine OK; the game's Plunderstorm category holds no other KAF gap (20510, the 2024 Winter Veil gift, sits under Winter Veil on purpose).
- `load-data.lua Both`: 0 problems; `snapshot-categories.lua Both -check`: 0 mismatches.
- Snapshot diff: the nine `ACH` lines gain only `obtainable=` (20508 and 20509 two windows); time-limited records go from 2533 to 2544.
- `Show-Achievement.ps1`: 20508 "Past (the last record decides)", 41163 Past.

## Follow-ups
None.