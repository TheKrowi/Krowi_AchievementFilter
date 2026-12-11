# Plan: Legacy achievements shown as obtainable that the game no longer offers
Brief: [brief.md](brief.md). Status: done

## Files that change
- `DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua` (546), `DataAddons/Shared/04_Cataclysm/AchievementData.lua` (5297), `DataAddons/Retail/07_Legion/AchievementData.lua` (11609, 11610), `DataAddons/Retail/10_Dragonflight/AchievementData.lua` (17830, 17977, 17978): the records of the brief's table.
- `.claude/tools/headless/snapshots/Achievements.Retail.txt`, `Achievements.Classic.txt` (5297 is Shared): regenerated.
- `_Packaging/Changelog.md`: the 108.0 Fixed line of [PR #532](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/532) names Safe Deposit and the Flightstone achievements too.

## Order of work
1. Sources per achievement (warcraft.wiki.gg) and the `data-verifier` check of the seven ids on Retail 12.1.7 and Mists 5.5.4: before the edit, none of the seven had `obtainable=` on Retail.
2. The records, applied by exact-match replacement.
3. Headless pipeline `Both`, snapshots regenerated, the diff read, `Check-Repo.ps1 -ChangedOnly`.
4. Changelog, PR, merge.

## Risks
- A wrong end hides an achievement someone can still earn: only the seven with a source get one (D1 A).
- The Shared line changing Mists: its anchor is not reached there, checked below.

## Proof
- `data-verifier`: all seven exist, names match; 546 and 5297 also on Mists; nothing contradicts the records.
- `load-data.lua Both`: 0 problems.
- Snapshot diff: Retail, the seven `ACH` lines gain only `obtainable=` and time-limited records go from 2526 to 2533; Classic, only 5297 gains `Before Version 11.0.0=>none`; categories 0 mismatches.
- `Show-Achievement.ps1`: all seven Past on Retail; 546 and 5297 "obtainable, with no end scheduled" on Mists.

## Follow-ups
None.