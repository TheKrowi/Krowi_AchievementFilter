# Plan: 24 achievements shown as obtainable that the game no longer offers
Brief: [brief.md](brief.md). Status: done

## Files that change
- `DataAddons/Retail/08_BattleForAzeroth/AchievementData.lua`, `10_Dragonflight/AchievementData.lua`, `11_TheWarWithin/AchievementData.lua`, `12_Midnight/AchievementData.lua`: the records of the brief's table, one per line (61335 carries 61336 through its `AutoFactionSplit`).
- `.claude/tools/headless/snapshots/Achievements.Retail.txt`: regenerated.
- `_Packaging/Changelog.md`: one line under 108.0's Fixed.

## Order of work
1. The `data-verifier` check of the 24 ids (a data bug is reproduced by a verifier finding or the pipeline, `docs/sdlc-playbook.md`): before the edit, the snapshot had no `obtainable=` on any of the 24.
2. The records, applied by exact-match replacement (each old text found once).
3. Headless pipeline `Both`, snapshots regenerated, the diff read, `Check-Repo.ps1 -ChangedOnly`.
4. Changelog, PR, merge.

## Risks
- A wrong window hides an achievement that can still be earned: each record copies a sibling's pattern, and the verifier found nothing against any of them.
- A record on the wrong line: the snapshot diff names each id with its new window.

## Proof
- `data-verifier`: all 24 ids exist on Retail 12.1.7, names match, the faction pair is right, nothing contradicts the records.
- `load-data.lua Both`: 0 problems; Retail 8789 achievements registered, as before.
- Snapshot diff: 24 `ACH` lines, each gaining only `obtainable=` (61188 also `pvp`), and the count of time-limited achievements up from 2464 to 2488; Classic and category snapshots unchanged (`snapshot-categories.lua Both -check`: 0 mismatches).
- `Show-Achievement.ps1`: 19192, the Aqir four, 40146, 40147 and 13075 Past; the season records left to the game's current season (PvE 18, PvP 42 live); 42807 and 61335/61336 to the in-game calendar.

## Follow-ups
None.