# Brief: 24 achievements shown as obtainable that the game no longer offers
Asked by Krowi (maintainer), 2026-12-11, from a player's report on Lil' Frostwing and Krowi's own note that the Aqir Invasions are gone ("Yes, fix the 24"). Source: error report.
Status: done (2026-12-11; signed by Krowi, 2026-12-11: "Signed")

## What you want and why

Lil' Frostwing (19192) shows as obtainable, though its pet came only with the 19th Anniversary mail gift, 2023-11-11 to 2023-12-07 ([Warcraft Wiki, the item](https://warcraft.wiki.gg/wiki/Lil%27_Frostwing), [the event](https://warcraft.wiki.gg/wiki/WoW%27s_19th_Anniversary)). The four Aqir Invasions achievements do too, though the event came in 12.1.5 and left in 12.1.7 ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Aqir_Invasions), [Icy Veins](https://www.icy-veins.com/wow/aqir-invasions-guide)). The audit of 2026-12-11 ([page](https://claude.ai/artifact/82vryyddkSCHM6k21cd1fr)) found 19 more of the same kind: achievements whose siblings already carry a window, so the record each needs is clear.

The outcome: these 24 show as no longer obtainable once their window is over (the Past filter hides them, progress bars count them red), and those still running (Midnight Season 2, Midsummer) show as time limited.

## Done when

1. **Each of the 24 has its record** (table below). Evidence: `Show-Achievement.ps1` on the 24 ids gives the state in the table's last column. A season record is settled by the game's current season, which the tool cannot know; the live seasons are PvE 18 and PvP 42 (`SeasonData.lua`), so the column gives the state in game.
2. **Nothing else changes.** Evidence: the diff of `snapshots/Achievements.Retail.txt` touches only these 24 lines, and in each only `obtainable=` (61450 keeps `pvp`; 61188 gains it with `PvP(41)`, as every other Gladiator achievement has it); `Achievements.Classic.txt` and both category snapshots are unchanged.
3. **The data loads.** Evidence: the headless pipeline with `Both` reports no unreported drop, and `Check-Repo.ps1 -ChangedOnly` is clean.
4. **The ids and names are right.** Evidence: the `data-verifier` subagent's report on the 24 ids against the Retail build.
5. **The changelog** has a line under 108.0's Fixed.

| Id | Achievement | Record added | State today |
|---|---|---|---|
| 19192 | Lil' Frostwing | `Obtainable("From", "Date", {2023, 11, 11}, "Until", "Date", {2023, 12, 7})` | Past |
| 63657, 63658, 63659, 63680 | Aqir Research Associate, No Hives Left Standing, Bane of the Swarm, Driving Back the Swarm | `Obtainable("Before", "Version", {12, 1, 7})` | Past |
| 41624, 41625 | Ahead of the Curve / Cutting Edge: Dimensius | `PvE(15)` | Past |
| 41892 | Gilded of the Ethereal | `PvE(15)` | Past |
| 18380 | Dragonflight Season 2 Hero | `PvE(10)` | Past |
| 19420 | Dragonflight Season 3 Hero | `PvE(11)` | Past |
| 40660 | The War Within Season 1: Spelunker Supreme | `PvE(13)` | Past |
| 40911 | The War Within Season 2: Master Blaster | `PvE(14)` | Past |
| 41937 | The War Within Season 3: Voidborne Victor | `PvE(15)` | Past |
| 61490 | Midnight Season 1: Champion of the Dawn | `PvE(17)` | Past |
| 62872 | Midnight Season 2: Serpent Scion | `PvE(18)` | Current |
| 63433 | Midnight: Journey's End (Season 2) | `PvE(18)` | Current |
| 61188 | Gladiator: Midnight Season 1 | `PvP(41)` | Past |
| 61450 | Galactic Gladiator's Goredrake | `PvP(41)` in place of `IsPvP()` | Past |
| 42807 | Cloudy With a Chance of Infernals | `Obtainable("Event", 1640)` (Legion Remix) | by the calendar in game |
| 61335, 61336 | Flame Keeper / Warden of Midnight | `Obtainable("Event", 341)` (Midsummer) | by the calendar in game |
| 40146, 40147 | War Within Superior / Epic | `Obtainable("Before", "Version", {12, 0, 0})` | Past |
| 13075 | Battle for Azeroth Keymaster | `Obtainable("Before", "Version", {9, 0, 1})` | Past |

## Root cause

These lines were entered without an `Obtainable()`, `PvE(n)` or `PvP(n)` record, and an achievement without one is "simply obtainable" (`docs/obtainability.md`): the Past filter never hides it and Time Limited does not list it. Their siblings have one: the 21st and 22nd Anniversary gifts a date window (`DataAddons/Retail/11_TheWarWithin/AchievementData.lua:1125`, `12_Midnight/AchievementData.lua:916`), the season's other raid and Mythic+ achievements their `PvE(n)` (`10_Dragonflight/AchievementData.lua:629-630`, `1002-1003`), the other Gladiator achievements their `PvP(n)` (`12_Midnight/AchievementData.lua:110`), the other Flame Warden achievements `Obtainable("Event", 341)` (`11_TheWarWithin/AchievementData.lua:662`), the other Superior and Epic pairs "Before" the next expansion's first patch (`10_Dragonflight/AchievementData.lua:697-698`), Legion Keymaster "Before" 8.0.1 (`07_Legion/AchievementData.lua:276`).

## Decisions

Decided by the session, each by the pattern its siblings already follow:
- **Season "feats" transmog achievements** (Hero, Spelunker Supreme, Champion of the Dawn and the like) count Mythic+, raid and rated PvP alike; they get the PvE season, as the season's Keystone Hero and Ahead of the Curve do. The PvE and PvP seasons start and end within days of each other.
- **War Within Superior and Epic** end at 12.0.0, as Draconically Superior and Epic end at 11.0.0: the item levels they ask for cannot be reached after the next expansion's first patch.
- **Lil' Frostwing** gets the dates of the 19th Anniversary, as the 21st and 22nd Anniversary gifts carry theirs. The draft had 2023-11-16 as the start; the event page gives 11 November, so the window starts then (a fact corrected after the signature, told to Krowi at the close).
- **Aqir Invasions** end with 12.1.7, the patch that removed the event (already registered in `12_Midnight/BuildVersionData.lua`).
- **No rebuild suggestion:** `docs/rebuild-suggestions.md` lists behaviour, not data lines; a data correction has no item there.

## Rollout

1. Branch `fix/2026-12-11-obtainability-misses` in its worktree; the records added in the four Retail achievement data files.
2. Headless pipeline, lint, snapshots regenerated and their diff read; `data-verifier`.
3. Changelog line; PR; the session merges it. No release: 108.0 is held until more is in (Krowi, 2026-12-11).

## Undo

Revert the merge commit: the records and the snapshot lines go back together.

## Areas of concern

- Data leaving the machine, money, live devices, anything irreversible: none (lookups only against the local game database).
- Taint and secret values: none, data lines only.
- Retail, Mists and Forever: Retail data files only; none of the 24 is registered on Classic, and KAF does not load on Forever.
- Plugins and skins: none.
- Saved variables and migrations: none.
- Every locale: none; no new texts.
- Data snapshots and the headless pipeline: the Retail achievement snapshot changes on 24 lines (Done when 2).
- Background jobs: none.

### Rules nothing enforces
- Run only the suites the change can affect: the headless pipeline and the data snapshots; no scenario suite reads these records.

## Needs you

Only the signature. It covers the branch and worktree, the edits to the four data files, the snapshots, the changelog, the scripts above, pushing the branch, the PR and its merge.

## Out of scope

- The 16 Legacy achievements without a window and the about 70 promotions, collector's editions and Plunderstorm achievements: they need a source or Krowi's policy first (the audit page).
- Missing reward tags (Gladiator: Midnight Season 1 has no `Mount()`, as Season 2's has).
- Classic data.