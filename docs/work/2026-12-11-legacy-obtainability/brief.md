# Brief: Legacy achievements shown as obtainable that the game no longer offers
Asked by Krowi (maintainer), 2026-12-11 ("Yes, the 16 next"), after the [obtainability audit](https://claude.ai/artifact/82vryyddkSCHM6k21cd1fr) and [PR #532](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/532). Source: error report.
Status: done (2026-12-11; signed by Krowi, 2026-12-11: "Signed")

## What you want and why

Blizzard keeps 16 achievements in its Legacy category that KAF shows as simply obtainable, with no window. Legacy usually means an achievement can no longer be earned, but not always. Each needed a source before a record goes in. The outcome: the ones a source shows to be gone show as no longer obtainable; the ones that can still be earned, or that no source settles, stay as they are.

## Done when

1. **The seven with a source get their record** (table). Evidence: `Show-Achievement.ps1` on the seven ids gives Past on Retail; 5297, in the Shared data, stays obtainable on Mists (Retail's 11.0.0 is not reached there).
2. **Nothing else changes.** Evidence: the snapshot diff touches only these seven ids' lines, and in each only `obtainable=`; the category snapshots are unchanged.
3. **The data loads.** Evidence: the headless pipeline with `Both` reports no problem, and `Check-Repo.ps1 -ChangedOnly` is clean.
4. **The ids are right.** Evidence: the `data-verifier` subagent's report on the seven ids on both builds (5297 on Mists as well).
5. **The changelog**: the 108.0 Fixed line on obtainability names Safe Deposit and the Flightstone achievements.

| Id | Achievement | Record added | Source |
|---|---|---|---|
| 546 | Safe Deposit (buy 7 bank bag slots) | `Obtainable("Before", "Version", {11, 2, 0})` | 11.2.0 replaced the bank's bag slots with bank tabs; KAF's Classic data already ends it there (`DataAddons/Classic/03_WrathOfTheLichKing/AchievementData.lua:21`) |
| 5297 | Umbrage for Umbriss (Grim Batol Heroic) | `Obtainable("Before", "Version", {11, 0, 0})` | "No longer obtainable due to encounter being overhauled", patch 11.0.0 ([wiki](https://warcraft.wiki.gg/wiki/Umbrage_for_Umbriss)) |
| 11609, 11610 | Power Unbound, Power Unleashed (artifact traits) | `Obtainable("Before", "Version", {8, 0, 1})` | Moved to Legacy in 8.0.1, when artifacts ended ([wiki](https://warcraft.wiki.gg/wiki/Power_Unbound), [wiki](https://warcraft.wiki.gg/wiki/Power_Unleashed)); Power Realized and Power Ascended already end there (`07_Legion/AchievementData.lua:260`, `465`) |
| 17830, 17977, 17978 | Stones Can't Fly!, Stones Can Try To Fly!, Stones Can Fly! (earn Flightstones) | `Obtainable("Before", "Version", {11, 0, 2})` | Flightstones were removed with The War Within's release, 2024-08-26, patch 11.0.2 ([wiki](https://warcraft.wiki.gg/wiki/Flightstones)) |

## Root cause

The lines were entered, or kept after Blizzard moved them to Legacy, without an `Obtainable()` record, and an achievement without one is "simply obtainable" (`docs/obtainability.md`). Safe Deposit got its end on Classic only.

## Decisions

### D1. The nine that stay as they are

- **Still earnable, by their sources:** In the Hall of the Thunder King (8106) and Ordos (8533), both "still obtainable despite being a legacy achievement" on the wiki; Hero of Stormshield and Hero of Warspear (9214, 9215), back in Player vs. Player since 8.2.0 when Ashran returned ([wiki](https://warcraft.wiki.gg/wiki/Hero_of_Stormshield); the Warspear page lacks that line, but the two are one faction pair on one data line).
- **No source either way:** Old Faithful and Prince of Tides (5285, 5286, Throne of the Tides, reworked in 10.2.0; the wiki only says they lost their points), Honorable Medallion (10561), I Ain't Even Cold (10679) and Squad Goals (16441).

Options:
- **A (recommended): leave all nine as they are.** Players keep seeing them as obtainable. Costs nothing; a wrong "Past" would hide an achievement someone can still earn, which is worse than the reverse.
- **B: mark the five without a source as Past too,** on Blizzard's Legacy category alone. Ordos and the Thunder King show that Legacy does not mean gone.

Answer: A (Krowi, 2026-12-11: "A, leave them").

Decided by the session:
- **Flightstones end at 11.0.2,** the patch they were removed in, not 11.0.0 as Draconically Superior does: they were still earned during the pre-patch, and an anchor names the patch the data refers to (`.claude/rules/data.md`). 11.0.2 is registered (`11_TheWarWithin/BuildVersionData.lua`).
- **Umbrage for Umbriss stays in the Shared data** with a Retail anchor; Mists does not reach 11.0.0, so it stays obtainable there, as the wiki says it is on Mists of Pandaria Classic.

## Rollout

1. Branch `fix/2026-12-11-legacy-obtainability` in its worktree; the records added in `DataAddons/Retail/03_WrathOfTheLichKing`, `07_Legion`, `10_Dragonflight` and `DataAddons/Shared/04_Cataclysm` achievement data.
2. Headless pipeline, lint, snapshots regenerated and their diff read; `data-verifier`.
3. Changelog line; PR; the session merges it. No release (108.0 held, Krowi, 2026-12-11).

## Undo

Revert the merge commit.

## Areas of concern

- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none, data lines only.
- Retail, Mists and Forever: 5297 is Shared and keeps its state on Mists (Done when 1); the rest is Retail-only data; KAF does not load on Forever.
- Plugins and skins, saved variables, locales, background jobs: none.
- Data snapshots and the headless pipeline: the achievement snapshots change on these seven lines (Done when 2).

### Rules nothing enforces
- Run only the suites the change can affect: the headless pipeline and the snapshots.

## Needs you

D1, then the signature. The signature covers the branch and worktree, the edits to the four data files, the snapshots, the changelog, the scripts above, pushing the branch, the PR and its merge.

## Out of scope

- The about 70 promotions, collector's editions and Plunderstorm achievements (Krowi's policy first).
- Other Legion artifact achievements without a record, such as Arsenal of Power (11171): not among the 16, a separate check.