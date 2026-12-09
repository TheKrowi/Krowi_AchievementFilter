# Plan: one locale file per language, chosen by the .toc
Brief: [brief.md](brief.md), signed 2026-12-09 (D1 B: KAF stays on CurseForge; D2 A: the `.toc` picks the files, KAF's own text table; the typo check added). Status: done (2026-12-09)

## Files that change

- `Localization/<lang>.lua` (11): each takes its `Plugins` and `WrathClassic` texts below the marker, in one list sorted by key, case ignored (CurseForge's order; the next import re-sorts by CurseForge's exact rule). Head: `local L = addon.NewLocaleWriter()`; `enUS.lua` and the ten keep `KrowiAF.PluginsApi:LoadPluginLocalization(L)` as each does today. The base file keeps its path and its `Exported at` line, so the sync's baseline still holds.
- `Localization/Locale.lua` (new): `addon.L`, a table whose missing key reads as itself, and `addon.NewLocaleWriter()`, which writes into it, `true` as the key. No language is named: the `.toc` loads only the right files.
- `Localization/Shared.lua`: the two AceLocale lines out; `L["Not earned by:"] = L["Not earned by:"]:SetColorRed() .. " %s"`.
- `Localization/Files.xml` and the 20 translated `Plugins` and `WrathClassic` files: removed.
- `Localization/enUS.Plugins.lua`, `enUS.WrathClassic.lua`: kept until the CurseForge step as a head and the marker with no texts, loaded by nothing, so `Sync-Localization.ps1` still sees the two namespaces and `-Export -Delete` empties them from `main` (it finds a namespace only through its enUS file). Removed by the closing PR. `Check-Repo.ignore` lists them for `files-xml` until then.
- `Krowi_AchievementFilter.toc`: `Localization\Files.xml` becomes `Locale.lua`, `enUS.lua`, `[AllowLoadTextLocale: <lang>] Localization\<lang>.lua` for the ten, then `Shared.lua`, in the order `Files.xml` had.
- `Libs/Libs.lua`: `InitLocalization` and `SilentLocalization` out (only `Localization` came from them; nothing else in `Libs/` reads KAF's).
- `.claude/tools/LocaleMissing.ps1` (new), `Test-LocaleMissing.ps1`, `fixtures/locale-missing/{pass,fail}`: the `locale-missing` rule. A literal key KAF's code reads (`L["..."]`, `addon.L["..."]`, either quote), in the files `locale-unused` reads, with comments removed the same way, that no `enUS*.lua` line and no `L["..."] =` in `Shared.lua` defines. One finding per read, named by its key so `Check-Repo.ignore` can except one key.
- `.claude/tools/Check-Repo.ps1`: the rule and its help line. `Check-Repo.ignore`: `Api/ApiDocumentation.lua` (never loaded; its examples name made-up categories) and `Options/Window/Model.lua` `Checked`, `Unchecked` (Krowi_Util's table, `addon.Util.L`).
- `.claude/tools/Check-Repo.locale-skip`: the 40 dungeon names move from `WrathClassic` to the base namespace.
- `.claude/tools/headless/options-env.lua`, `run-tests.lua`: `Locale.lua` loads with `enUS.lua` (the spike's change); the English globals `Shared.lua` now really puts over enUS (`ACHIEVEMENTS`, `CATEGORIES`, `WORLDMAP_BUTTON`) in the stand-in client.
- `Localization/*.lua`: `after the end of` added in all 11 (the rule's one real finding: `Data/TemporaryObtainable.lua` reads it, no file has it).
- Docs: `.claude/rules/localization.md`, `.claude/tools/README.md`, `docs/how-to/update-localization.md`, `CONTRIBUTING.md`, `docs/architecture.md` (load order), `_Packaging/Changelog.md`.

## Order of work

1. `locale-missing` and its test first, on the tree as it is: exactly the 7 reads of the sizing run (2026-12-09), then the exceptions, then `after the end of` in every language: no finding.
2. The merge by a script that moves whole statements: per language, the keys and values of the three old files (read with Lua 5.1) equal those of the new one; no key twice.
3. `Locale.lua`, the heads, `Shared.lua`, the `.toc`, `Libs/Libs.lua`, the removals; the tools and the docs.
4. Checks: `Check-Repo.ps1` (whole tree), Lua 5.1 syntax of every file, headless `load-data.lua` Both, `run-tests.lua` `options`, `help`, `guide` and every suite that loads the locale files, on Retail and Classic.
5. The recorder build (the spike's `Spike.lua`/`SpikeEnd.lua`, not committed): German Retail and English Mists, `main` then the branch; the text lists compared offline; then the branch without it, `/reload`, `Read-GameErrors.ps1`.
6. A read-only `Sync-Localization.ps1` report from the branch: Base has exactly the 118 to add, translations to send per language, no conflict.
7. `/code-review`, the PR, the merge; then from `main`: `-Export` (the 118 into Base), `-Export -Delete -Namespace Plugins` (54) and `-Namespace WrathClassic` (64), the report; the closing PR removes the two empty enUS files.

## Risks

- **English clients now take every text `Shared.lua` sets** (AceLocale's English table kept the first value). Checked offline on 2026-12-09 against the game's English strings (`globalstrings`, Retail 12.1.7.71368 and Mists 5.5.4.71317): no English text changes beyond the brief's two. Every text `Shared.lua` sets equals enUS's own or had no enUS line (so it already showed Blizzard's word); `Not Completed` differs ("Not completed"), but on Retail `Shared.lua` already set it, as the Classic file never loaded there, and on Mists it does not set it. (A first run said "World map" changes: a case-insensitive table in the comparing script mixed `World Map` with `World map`; with ordinal keys it does not.) The English Mists recorder run shows it in game.
- **A plugin's text for a key KAF also has** now loses to KAF's on English too, as it already did in every other language: each language file hands the writer to the plugins before its own lines, and AceLocale's English table kept the first value, the new one the last (code review, 2026-12-09). No plugin KAF knows writes such a key.
- **The prefix condition** (`[AllowLoadTextLocale: deDE] path`): the spike ran it only as a probe; the recorder run proves it on the real files. Every tool that reads the `.toc` drops `[...]` wherever it stands, so the headless loaders and `files-xml` read it.
- **The count is 118, not 119:** `Alert System Overwrite Desc` left with the unused-texts work.

## Proof

- **`locale-missing`** (step 1): on the tree before the merge exactly the 7 reads of the sizing run; with the three `Check-Repo.ignore` lines and `after the end of` in all 11 languages, none. `Test-LocaleMissing.ps1` PASS.
- **The merge** (step 2): per language, the three old files' statements are the new file's, byte for byte, no key twice (enUS 54 + 64 added to 1166, 1284). A first run lost the 16 case pairs (`Achievement Window`/`Achievement window`): the script's PowerShell hashtable ignored case, and its own proof used the same table. Rerun with ordinal dictionaries, and proven independently in Lua 5.1: the old three files (from the commit before) and the new one write the same keys and values in all 11 languages ("SAME"). No file has a bare LF or CR; Lua 5.1 syntax OK.
- **Checks** (step 4): `Check-Repo.ps1` whole tree 0 errors (the warnings are other work items'); `Test-LocaleComplete`, `Test-LocaleUnused`, `Test-LocaleMissing` PASS; headless `load-data.lua` Both 0 problems; `run-tests.lua`, every suite, Retail and Classic: no failure, exit 0.
- **In game, 2026-12-09** (step 5; PC idle 8 h; the kit started each client twice, `main` then the branch, each with the recorder added in the game folder only): both clients turned out English, Retail (12.1.7, 120107) and Mists (5.5.4, 50504).

  | Client | Build | Files that ran | Texts on a `/reload` | Lua memory during the files |
  |---|---|---|---|---|
  | Retail | `main` | all 33 | 12.9-13.1 ms | 4569 KB |
  | Retail | branch | `enUS` | 1.57-1.59 ms | 468 KB |
  | Mists | `main` | all 33 | 17.0-17.5 ms | 5592 KB |
  | Mists | branch | `enUS` | 1.79-1.84 ms | 468 KB |

  Every text compared, last `main` record against last branch record. Retail: the 62 dungeon names and `after the end of` are new on the branch (the first never read on Retail, the second this work's), "Not earned by:" gains its `%s` (`|cffff1919Not earned by:|r %s`); nothing else differs. Mists: `after the end of` new, "Not earned by:" the same fix; 24 `EJ_GetInstanceInfo<id>` keys only on `main`, each its own key: AceLocale's silent table stores a missing key it was read with, the new table returns the key without storing it, so the tooltip shows the same. `Read-GameErrors.ps1`: 0 KAF errors on both.
  Not shown in game: a second language loading. With English clients, the run proves that the prefix condition leaves every other language out (only `enUS` ran); that the matching language's file runs rests on the spike's German Retail run (2026-12-09, the suffix form: enUS and deDE ran) and on Blizzard's Titan `.toc` using the prefix form, and its texts on the offline Lua comparison above.

- **CurseForge, from `main` at e4eb366c** (#527 merged, 2026-12-09): `-Export -Namespace Base` sent the 119 (the 118 and `after the end of`) and every translation ("CurseForge now has every enUS phrase", "CurseForge has them all" in all ten languages). `-Export -Delete -Namespace Plugins` with the 54 keys was refused by CurseForge: `400`, error 1015, "Field `localizations` was either empty or all whitespace"; an upload with no phrases cannot empty a namespace, so nothing was deleted. `main` deployed to Retail and Mists afterwards (the recorder removed).

## Follow-ups

- Done 2026-12-09: Krowi deleted the Plugins and WrathClassic namespaces on CurseForge's localization page (the API cannot send an empty upload; Krowi: "I'll delete them", then "They're deleted"). The report, run with the two enUS files removed, shows only the Base Namespace: nothing to add, change or delete, no translation to send, take or in conflict; all 11 files "same phrases, other order or layout" (the merge sorted them; the next import puts them in CurseForge's order). The closing PR removes `enUS.Plugins.lua`, `enUS.WrathClassic.lua` and their two `Check-Repo.ignore` lines.