# Brief: Plunderstorm achievements get their two event periods
Asked by Krowi (maintainer), 2026-12-11: "plunderstorm was obtianable twice with date periods", after the [obtainability audit](https://claude.ai/artifact/82vryyddkSCHM6k21cd1fr). Source: error report.
Status: done (2026-12-11; signed by Krowi, 2026-12-11: "Signed")

## What you want and why

The nine achievements in Events > Plunderstorm have no window, so KAF shows them as simply obtainable, though Plunderstorm was a game mode open twice for a few weeks. The outcome: they show as no longer obtainable now, and the tooltip lists the periods they could be earned in; if Plunderstorm returns, a new window goes on top.

The two runs, from the [Plunderstorm page](https://warcraft.wiki.gg/wiki/Plunderstorm): 19 March 2024 to 1 May 2024 (patch 10.2.6), and 14 January 2025 to 25 February 2025.

## Done when

1. **Each of the nine has its windows** (table). Evidence: `Show-Achievement.ps1` on the nine ids gives Past on Retail.
2. **Nothing else changes.** Evidence: the snapshot diff touches only these nine lines, and in each only `obtainable=`; Classic and the category snapshots are unchanged.
3. **The data loads.** Evidence: the headless pipeline with `Both` reports no problem, and `Check-Repo.ps1 -ChangedOnly` is clean.
4. **The ids are right.** Evidence: the `data-verifier` subagent on the nine ids.
5. **The changelog**: the 108.0 Fixed line on obtainability names Plunderstorm.

| Id | Achievement | Windows | Source |
|---|---|---|---|
| 20508, 20509 | Plunder Wonder, Plunderkind | `Obtainable("From", "Date", {2024, 3, 19}, "Until", "Date", {2024, 5, 1}):Obtainable("From", "Date", {2025, 1, 14}, "Until", "Date", {2025, 2, 25})` | added in 10.2.6, with the first run ([wiki](https://warcraft.wiki.gg/wiki/Plunder_Wonder), [wiki](https://warcraft.wiki.gg/wiki/Plunderkind)) |
| 41152, 41153, 41154, 41156, 41157, 41160, 41163 | Lub and Plunder, Swabbie Swag, Decked Out, Buckled Up, Plunder Siege, It's a Plunderful Life, Lord of the Bling | `Obtainable("From", "Date", {2025, 1, 14}, "Until", "Date", {2025, 2, 25})` | added in 11.0.7 (2024-12-17), after the first run ([wiki](https://warcraft.wiki.gg/wiki/Lub_and_Plunder) and the other six pages) |

## Root cause

The lines were entered without a record, and an achievement without one is "simply obtainable" (`docs/obtainability.md`). Plunderstorm has no calendar event KAF knows (no Plunderstorm row in the event data), so an `Obtainable("Event", id)` is not available; dates are.

## Decisions

Decided by the session:
- **Two windows on one line** for the two achievements of both runs: the tooltip lists both, and the last one decides the state (`docs/obtainability.md`), so the second run's end makes them Past.
- **The dates are the wiki's,** first and last day as it gives them, as the anniversary gifts' windows are written.
- **The seven collection achievements get the second run only:** they came with 11.0.7, after the first run. The wiki notes that Plunder from the first run may have counted toward them; that changes when they were awarded, not when they could be earned.

## Rollout

1. Branch `fix/2026-12-11-plunderstorm-windows` in its worktree; the windows added in `DataAddons/Retail/10_Dragonflight/AchievementData.lua` (20508, 20509) and `11_TheWarWithin/AchievementData.lua` (the seven).
2. Headless pipeline, lint, snapshots regenerated and their diff read; `data-verifier`.
3. Changelog; PR; the session merges it. No release (108.0 held, Krowi, 2026-12-11).

## Undo

Revert the merge commit.

## Areas of concern

- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none, data lines only.
- Retail, Mists and Forever: Retail data only; none of the nine is registered on Classic; KAF does not load on Forever.
- Plugins and skins, saved variables, locales, background jobs: none.
- Data snapshots and the headless pipeline: the Retail achievement snapshot changes on these nine lines (Done when 2).

### Rules nothing enforces
- Run only the suites the change can affect: the headless pipeline and the snapshots.

## Needs you

Only the signature. It covers the branch and worktree, the edits to the two data files, the snapshots, the changelog, the scripts above, pushing the branch, the PR and its merge.

## Out of scope

- The other promotions and collector's editions (still Krowi's policy).
- The category file's comment for 41163 reads "Lord of the Blingtron"; the game's name is "Lord of the Bling". A comment only, left as it is.