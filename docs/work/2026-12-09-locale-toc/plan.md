# Spike: KAF's locale files picked by the .toc, without AceLocale

Spike only, never merged (Krowi, 2026-12-09: "Test for kaf alone first. Do not change krowi util and for the spike we can ignore krowi util language handling"). It answers whether the `.toc` can load only English and the player's language, and what KAF needs instead of AceLocale. The idea is the first load-time item of `docs/backlog.md` (from the 2026-12-07 benchmark).

## What the spike changes

- `Localization/Locale.lua`: KAF's own text table (`addon.L`; a key no file has reads as itself) and the writer the locale files fill it through (`true` stored as the key, as CurseForge exports it). Replaces Krowi_Util's `LocalizationHelper` and AceLocale for KAF; Krowi_Util is unchanged.
- Each locale file's head, above `AUTOGENTOKEN`: `local L = addon.NewLocaleWriter("<file>")` instead of `addon.Localization.NewLocale(...)`, without `if not L then return end` and without the WrathClassic files' Lua check. The phrases below the marker are untouched.
- The `.toc` lists the locale files itself (`Localization/Files.xml` deleted): enUS unconditionally, every other language with `[AllowLoadTextLocale <lang>]`, the WrathClassic files with `[AllowLoadGameType wrath, cata, mists]` as well.
- `Localization/Shared.lua`: "Not earned by:" is coloured and given its `%s` on every client; the swap of `addon.L` at its end is gone.
- Spike-only: `Spike.lua` and `SpikeEnd.lua` time the locale files and record which ran into `KrowiAF_LocaleSpike`; three probe files test the `.toc` syntax (`ProbeSuffix`: `file [AllowLoadTextLocale enUS]`, `ProbeColon`: `[AllowLoadTextLocale: enUS] file`, `ProbeTwo`: `file [AllowLoadTextLocale enUS] [AllowLoadGameType mists]`).
- Headless: `run-tests.lua` loads `Locale.lua` before `enUS.lua`; `options-env.lua` loads `Locale.lua` and has the English words of `ACHIEVEMENTS`, `CATEGORIES` and `WORLDMAP_BUTTON`, which `Shared.lua` now writes over enUS.lua's own on English clients too (the same words in game).

## Results (2026-12-09, Krowi's normal addon list, both clients English)

| Client | Build | Variant | Login | Reloads | Lua memory during the files | Files that ran |
|---|---|---|---|---|---|---|
| Retail | 120107 | A: `main` (AceLocale, all 33 files) | 23.9 ms | 13.6, 16.0, 13.8 ms | 4692 KB | all |
| Retail | 120107 | B: the spike | 36.8 ms | 1.7, 1.8, 1.9 ms | 482 KB | enUS, enUS.Plugins |
| Mists | 50504 | B: the spike | 26.5 ms | 2.1, 2.0, 2.0 ms | 504 KB | enUS, enUS.WrathClassic, enUS.Plugins |

- The `.toc` conditions work on both clients: the other ten languages never ran, WrathClassic ran only on Mists, both syntaxes load, and two conditions on one line must both hold (`ProbeTwo` ran on Mists only).
- Same number of texts as `main` (1454 on Retail, 1516 on Mists); no KAF Lua error on either client (BugGrabber, after the runs).
- `main` gives "Not earned by:" without its `%s` on English Retail (seen in variant A's record), so the tooltip line drops the character names there: the audit's S-034 holds. The spike gives `|cffff1919Not earned by:|r %s`.
- No English key is set in more than one English file (checked offline), so no other English text changes.
- The login figure is one load per variant, read from disk right after the client starts; the reloads are the comparable ones.

## German Retail (2026-12-09, Krowi switched the client to deDE)

From here on `SpikeEnd.lua` also saves every text, so a run before and after the change can be compared in full. Variant A ran as the A commit's `.toc` and locale files with that recorder.

| Client | Variant | Login | Reloads | Lua memory during the files | Files that ran |
|---|---|---|---|---|---|
| Retail deDE | A: `main` | 17.8 ms | 15.0, 15.1 ms | 4686 KB | all |
| Retail deDE | B: the spike | 17.1, 3.9 ms | 2.8, 2.9, 2.8, 3.4 ms | 894 KB | enUS, enUS.Plugins, deDE, deDE.Plugins |

- All 1454 texts are the same before and after: none only before, none only after, none different.
- The English probes did not load on the German client, and the German files did: a condition loads its file only on its own language.
- "Not earned by:" was already right in German on `main` (`|cffff1919Nicht erzielt durch:|r %s`); only English had the bug.
- No KAF Lua error.

## Not checked

- `Sync-Localization.ps1`'s report on these files: its run was refused by auto mode. It reads only below `AUTOGENTOKEN` and keeps the head as it is (`LocaleFiles.ps1`), so the new heads should not matter to it.
- Mists before the change: only Retail ran variant A.

## Next idea: one file per language, GitHub only (2026-12-09, Krowi)

Krowi wants KAF's texts versioned only on GitHub, without CurseForge, fewer texts, and one file per language instead of three. Findings, offline:

- **Texts nothing reads: 139** of 1424 English ones (`Check-Repo.locale-skip`'s 141 minus two it holds wrongly). 135 are quoted nowhere in code (old event names such as `Assault on Azsuna`, race tracks, `Tutorial`, `FixTabs`; `Alert System Overwrite Desc` in Plugins), and `Enable Desc`, `Keybindings Desc` and `Show Other Faction Warband as Completed` with its `Desc` (only in commented-out code in `Options/Layout.lua`). The keys read at run time (`L[rewardTypeName]`, `L[character.Faction]`, `L[entry.Modifier]`, `L[reason]`, the plugins' `"ElvUI " .. name`, `"EJ_GetInstanceInfo" .. id`) were traced; none of the 139 comes from them.
- **The skip list holds two keys the code reads:** `Bound Silver` (the reward type's fallback name, `Shared.lua`) and `Export to CSV Desc` (`Options/General.lua:524`). The second's English text is its key (`= true`), so English players see "Export to CSV Desc" as the tooltip.
- **16 key pairs differ only in case** (`World Map`/`World map`, `Event Reminders`/`Event reminders`, `Tab`/`tab`, ...), all read; the Title Case ones are setting names, the others sit in sentences. Merging a pair needs a look at each place it shows.
- **The three files per language overlap nowhere:** no key is in more than one of base, Plugins and WrathClassic in any language, so merging them changes no text.
- **WrathClassic holds 64 texts:** `Completed` and `Not Completed` (Mists lacks `CRITERIA_COMPLETED`; `Shared.lua` sets Blizzard's on Retail and would still win there in one file) and 62 dungeon names the journal gives itself on Mists (the translation sweep checked all 40 it reads). Titan (38002) has the Cata journal in its UI source, but whether its data names those dungeons cannot be checked here.
- **What CurseForge still brought:** the last three imports (2026-11-09 twice, 2026-12-04) only re-sorted; 2026-10-31 brought 5 new and 26 changed ruRU Plugins translations and 1 zhCN, from a CurseForge translator. What is on CurseForge now and not here is unknown: the report has not run since the sweep.
- **Leaving CurseForge touches the kit:** `WowAddons.md` (Localization), `WowPlaybook.md` (the standing export permission, step 6) and the guard hook's `AUTOGENTOKEN` check, besides KAF's `.claude/rules/localization.md`, `docs/how-to/update-localization.md`, the `enus-autogen`, `locale-complete` and `feature-texts` lint rules and their fixtures.