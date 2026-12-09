# Plan: the 139 texts nothing reads leave every locale file
Brief: [brief.md](brief.md), signed 2026-12-09 (D1 B: stay on CurseForge; D2 A: Export to CSV gets its description). Status: done

## Files that change

- `Localization/<lang>.lua` (11): the 138 base lines out; `Export to CSV Desc` gets its English text and ten translations.
- `Localization/<lang>.Plugins.lua` (11): `Alert System Overwrite Desc` out.
- `.claude/tools/LocaleUnused.ps1` (new): `Get-LocaleUnusedFindings <root> <relPrefix>`. It reads every enUS file's keys below `AUTOGENTOKEN` (base and namespaces); collects every quoted string (`"..."`, `'...'`) of the addon's own Lua files outside `Localization/<lang>*.lua`, `Libs/`, `Tests/`, `docs/`, `.claude/`, with comments removed the way the other rules do (`--[[ ]]` blocks, then `--` to the line's end); a key is read when it is one of those strings, or starts with a prefix the code builds keys from (`EJ_GetInstanceInfo`, `GetCategoryInfo`, `ElvUI `, `GW2_UI `, `EllesmereUI `, each with the file that builds it in a comment). One finding per unread key, on its enUS line. Strings go into one ordinal set, so the check is a lookup, not a search per key.
- `.claude/tools/Test-LocaleUnused.ps1` (new) and `fixtures/locale-unused/{pass,fail}`: `pass` has a key read in code, one read through a listed prefix and one in Shared.lua; `fail` has keys quoted only in a line comment, a block comment, `Tests/`, a language file and `Libs/`, and expects exactly those five.
- `.claude/tools/Check-Repo.ps1`: the rule after `locale-complete`, and its help line.
- `.claude/tools/Check-Repo.locale-skip`: the "nothing reads" part, `Bound Silver` and `Export to CSV Desc` out; the 40 dungeon names it lists stay (the brief's "62" counted all of WrathClassic's; 22 of them are translated everywhere and were never on the list).
- `.claude/tools/README.md`: the rule's row; `LocaleUnused.ps1` and its test in the tools table; the `locale-complete` row's skip-list wording.
- `.claude/rules/localization.md`: a removed text's last reader removes the text (the rule says so).
- `_Packaging/Changelog.md`: Fixed, the Export to CSV description.
- `docs/backlog.md`: "140 locale keys nothing reads" and the `Export to CSV Desc` entry out; the 16 case pairs in.

## Order of work

1. The rule and its test first, run on `main`'s files: it must report exactly the 139 (plus nothing else), which proves both the rule and the list.
2. Remove the lines with a script that deletes each key's whole statement (one line, or a `[=[ ... ]=]` block), keeping CRLF, no BOM and each file's final newline as it was; then the rule reports none.
3. Skip list, Export to CSV text and translations, changelog, backlog, docs.
4. Checks: `Check-Repo.ps1` (whole tree), the kit's Lua syntax check on the 22 files (the hook), headless `run-tests.lua` for `options` and the suites that load the locale files, then in game (Retail German, Mists): deploy, `/reload`, `Read-GameErrors.ps1`.
5. `/code-review`, PR, merge; then the CurseForge step from `main`.

## Risks

- A key read only by run time construction from a prefix not listed: the run on `main` (step 1) would show it among more than 139; Done when 3's suites and the in-game reload would show a raw key.
- A multi-line value cut short: the syntax check of each file catches it.

## Proof

- **The rule on `main`'s files** (step 1): 141 findings, the 139 of `keys.md` and two more, `Left` and `Right` (base). Both are quoted only as XML `parentKey`s (`Gui/WindowFrames/AchievementButton/AchievementButton.xml:214`, `:221`), which the first count wrongly took for readers; no Lua reads them, and no text `Center`, `Top` or `Bottom` exists beside them. **Departure from the signed brief:** removed with the 139 on the branch (2 English lines, 20 translations). Krowi approved it before the merge (2026-12-09: "Yes, remove them"); `keys.md` lists them, so the CurseForge delete covers 141 keys (140 base, 1 Plugins) and 840 translations.
- **The removal** (step 2): 959 statements (139 English, 820 translations, matching the brief), then 22 for `Left`/`Right`. Per file, the keys before and after differ by exactly the listed ones; the 29 extra deleted lines are the rest of `[=[ ... ]=]` values. No file has mixed line endings; the kit's Lua 5.1 check passes on all 34 files in `Localization/`. `locale-unused` then reports nothing.
- **The rule's test:** `Test-LocaleUnused.ps1` PASS; `Test-LocaleComplete.ps1` unchanged.
- **Export to CSV Desc** (D2 A): English and ten translations, replacing the key-as-text in enUS, deDE, frFR, ruRU, zhCN and inserted in the six that lacked it. `locale-complete` passes with it off the skip list.
- **Checks:** `Check-Repo.ps1 -ChangedOnly` 0 errors (tree-wide rules included); headless `load-data.lua` Both 0 problems; `run-tests.lua` `options` 32/32 and `help` 6/6 passed on Retail and Classic.
- **In game, 2026-12-09:** the branch deployed to Retail (German) and Mists (18 files each, only this checkout's own); each client started by the kit (Krowi idle for 4.5 h), two `/reload`s, `Read-GameErrors.ps1`: 0 KAF errors on both; both clients quit. `main` goes back on them at the next deploy after the merge.

## Follow-ups

- Check after: 2026-12-09 | Done when 5 | the CurseForge delete and export from `main`, and the report after it | proven 2026-12-09 from `main` at 1e988edf (#525 merged): the report listed exactly the 141 keys of `keys.md` on CurseForge only, holding 840 translations, and `Export to CSV Desc` to change with one translation to send per language; `-Export` sent it ("CurseForge now has every enUS phrase", "CurseForge has them all" in all ten languages); `-Export -Delete` of the 140 base keys ("140 deleted"), then `-Namespace Plugins` for `Alert System Overwrite Desc` ("1 deleted"). The report after it: nothing to add, change or send, nothing on CurseForge only in any namespace; the files differ from CurseForge only in order, which the next import sorts. `main` deployed to Retail and Mists (the 11 base locale files, now with the reworded Export to CSV description); not reloaded since, as the text is the only change since the in-game run.