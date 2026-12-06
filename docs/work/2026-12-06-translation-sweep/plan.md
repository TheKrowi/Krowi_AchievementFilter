# Plan: every phrase translated in every language, and the wrong translations found and fixed
Brief: [brief.md](brief.md). Status: done

## Files that change

- `Localization/<lang>.lua`, `<lang>.Plugins.lua`, `<lang>.WrathClassic.lua` for zhTW (with zhCN's audit), ptBR, esES, esMX, itIT, koKR, then deDE, frFR, ruRU: the missing lines below each file's `AUTOGENTOKEN` marker (directly below its `Exported at` line, as `.claude/rules/localization.md` asks) and the audit's fixes in place.
- `_Packaging/Changelog.md`: one line per language under `### Changed`.
- `docs/backlog.md`: the 140 dead keys, for removal from enUS (with `-Delete`, which asks Krowi).
- Last PR: `.claude/tools/Check-Repo.ps1` (the `locale-complete` rule), its fixtures and test, `.claude/tools/Check-Repo.ignore` (the dead keys, until removed), `.claude/tools/README.md`.

## Step 1 results (2026-12-06, `main` at d1a8e106 merged in)

**Counts** (method in the brief): enUS 1299 base phrases. Missing: esES, esMX, itIT 687; ptBR 345; koKR 538; zhTW 31. Plugins (55) and WrathClassic (64) as the brief's table.

**Dead keys: 139 base, 1 Plugins.** No code file outside `Localization/`, `Libs/`, `docs/`, `.claude/`, `raw/` and `Tests/` quotes them, in `"..."`, `'...'` or long brackets, comments stripped. Examples:
- the old event names `Community Feast: Active`, `Assault on Azsuna` and `Fated Raids: Castle Nathria (EU)`, which the event data now builds from parts (`{addon.L["Grand Hunts"], addon.L["Ohn'ahran Plains"]}`, `DataAddons/Retail/10_Dragonflight/EventData.lua:572`);
- the race tracks;
- `Tutorial`, `FixTabs`, `Show Date Completed Time`, `for achievement`;
- Plugins' `Alert System Overwrite Desc`.

The Plugins namespace's 30 other keys no file quotes are live: `AddInfo` builds them as `"ElvUI " .. name`, `"GW2_UI " .. name` and `"EllesmereUI " .. name` (`Plugins/ElvUI.lua:610`, `Plugins/GW2_UI/GW2_UI.lua:1007`, `Plugins/EllesmereUI.lua:888`), from the literal names at `Plugins/ElvUI.lua:628-636` and the like. The built base lookups (`Gui/Gui.lua:294`, `Gui/Guide/Waypoint.lua:74`, `FilterButtonRewardTypes.lua:21`, faction names) take keys that are quoted elsewhere, so none of them is among the dead.

Of the dead keys each language misses: esES, esMX and itIT 138, ptBR 47, koKR 101, zhTW 4 (base). **To write, base:** esES, esMX and itIT 549 each; ptBR 298; koKR 437; zhTW 27.

**Dungeon names (D1's assumption), checked:** the Mists build's `journalinstance` (83 rows, wow.tools.local, `_lookup_name.ps1 -Client Classic`) has 40 of the 62 WrathClassic fallback ids. It lacks 22:
- `559` Upper Blackrock Spire;
- the raids `741` to `761` (Molten Core to The Ruby Sanctum).

On Mists `addon.GetInstanceInfoName` falls back to the locale file for those, so a Spanish, Italian, Portuguese or Korean player on Mists sees them in English. **The 22 join the work.** Their official names per language come from Retail's `journalinstance` (`-Locale <lang>`), where those ids exist. The other 40 stay out, as the brief says.

**Official Blizzard names:** `.claude/skills/add-category-data/_lookup_name.ps1 -Locale <lang>` reads a table's strings in that language (the server fetches them from the CDN). Zones come from `uimap`, dungeons and raids from `journalinstance`, events and holidays from the holidays tables of `_lookup_holidays.ps1`, as each key needs. A name with no official source found stays English and is listed on the review page.

## Order of work

Per language, in D1's order: zhTW (this branch, merged with the brief), ptBR, esES, esMX, itIT, koKR, then the last PR.
1. Branch `feature/2026-12-06-translation-sweep-<lang>` off `main` (zhTW: this branch).
2. The glossary: the file's own words for the addon's terms (Watch List, Exclude, Include, achievement, category, tab, feature, tooltip, filter, option names already used).
3. The mechanical audit of the file (placeholders, case, texts equal to enUS, Latin words, lines older than their enUS text).
4. The official names of the Blizzard-name keys, by lookup.
5. The missing lines, drafted by the session from the glossary, enUS and the official names.
6. The blind back-translation (D3, D4): subagents get the language's lines, new and existing, never the English, and return English. The session compares with enUS and fixes or flags each mismatch.
7. The review page (private Artifact): counts, glossary, the lines in doubt, the audit's changes. Krowi's approval.
8. `Check-Repo.ps1`; the changelog line; PR; `/code-review`; `main` merged in; merge; `Sync-Localization.ps1 -Export` from the updated `main`.

## Risks

- **A key exported twice before an import turns into a CurseForge conflict** (`krowi:localization`, Gotchas): each PR changes each of its keys once, audit and new lines together. A later fix to the same key waits for the next import, which asks Krowi.
- **A peer's PR adds locale lines at the same place:** `main` is merged in before each merge, and the hook's syntax check runs on every file.
- **A back-translation that saw the English proves nothing:** the subagent's prompt holds only the language's lines and the instruction to translate them.
- **A Blizzard name invented instead of looked up:** every name key's text comes from a lookup or is listed as English on the review page.
- **zhTW drafted from zhCN by script conversion would carry zhCN's errors and Simplified-only words:** zhCN's audit runs first, and zhTW keeps its own established terms (關注, 顯示, 隱藏).

## Proof

- Done when 1: the count prints 0 missing per language in scope, the dead keys aside; after the last PR, the `locale-complete` rule's test: its fixture with one line removed fails, `main` passes.
- Done when 2: the audit list below, each finding fixed or recorded as fine with the reason.
- Done when 3: Krowi's approval per language, recorded below.
- Done when 4: `Check-Repo.ps1` clean on each PR; the post-edit hook's Lua 5.1 check.
- Done when 5: each export prints "CurseForge now has every enUS phrase" and "CurseForge has them all".

## Audit findings

### zhCN and zhTW (2026-12-06)

**Method:** every line whose text differs from enUS was back-translated blind: zhCN 1400 and zhTW 1395 lines, in parts of 260, by subagents that saw only the Chinese texts. A second set of subagents then compared each back-translation with enUS and flagged what a player would notice (zhCN 34, zhTW 31). The session read each flag against the Chinese. The changed lines were back-translated blind once more.

**Fixed (objective errors):**
- Both: `Achievement was Not Earned by Me` and its description said "earned by another character" (the option shows criteria while the current character has not earned it). `Search Criteria` said "search categories". `never obtainable` said "out of print" (已绝版). `Criteria Behaviour Desc` lost "other criteria are shown in two columns". `Make windows movable Desc` lost the Data Manager and named the calendar only.
- zhCN: `Choose one of {count} rewards` said "{count} previewable rewards". `Print map info w/o reload` said only "no reload needed" (also zhTW).
- zhTW:
  - `Calendar button horizontal position Desc` and `... vertical ...` were swapped.
  - `Load Tracking Achievements Desc` translated its own key ("load achievement tracking description").
  - `Pop ups for active events` said "starting events".
  - `GW2_UI Skins Desc` showed `\"` literally inside a long string; it now uses 「」.
- Dungeon fallback names (WrathClassic) against the game's `journalinstance`, wherever Retail's English name equals ours:
  - zhTW: 20 names, for example 毒沼 → 深幽泥沼 (The Underbog), 風暴要塞 → 麥克納爾 (The Mechanar), 十字軍試煉 → 勇士試煉 (Trial of the Champion);
  - zhCN: 3 names, among them 暗影迷宮, which was written in Traditional characters.

**Recorded as fine:**
- `Add to Watch List` 关注 and `Remove from Watch List` 取消关注 drop `{watchList}`: short and clear.
- The temporary-obtainability pieces (`during` "- 限定", `from the start of`, `is`, `up until the start of`): the Chinese files build the sentence their own way. The template's extra `{thisAchievement}` is ignored by `FillText` (`Data/TemporaryObtainable.lua:269`), since "This achievement" always comes first.
- `Show Criteria Desc` renders the example as the tooltip line itself.
- `Required for` 所属成就 and `Other wings` 其他 are fitting.
- Back-translator misreadings, not errors: `Alerts placed by another addon Desc` and `N'Zoth (Uldum)`.
- Dead keys (`Fated Raids: ...`, `Community Feast: Ready`, `Mort'regar`, `Enable Desc`, `for achievement`, `Upper Reaches`, `Gathering`): left, for removal (backlog).

**Kept, shown to Krowi as doubts:**
- zhTW `War Effort` 應戰準備 (zhCN 军事行动);
- `World Events` 地图事件 / 地圖事件, which reads "map events";
- `Timeline Hint` 向后 / 向後 for "ahead" in time;
- zhTW `Revelations` left English: no source in the game's tables;
- zhTW `Coiled Nightmares` 盤蛇夢魘, built from the Coiled Isle 盤蛇島 and 夢魘 as the game writes Nightmare Mode.

### ptBR (2026-12-06)

**New lines:**
- 297 base (`Export to CSV Desc` left out, backlog), 52 Plugins, and 23 WrathClassic (the 22 raid names from the game's journal, and `Not Completed`).
- Drafted by two subagents from enUS, reading `ptBR.lua` for its words.
- Blind back-translation of all 349 new lines, then a judge: no findings.
- Official names from the game's tables (journalinstance, uimap, areatable, holidaynames, achievement titles, area POIs) for 13 name keys, among them `Broken Throne` Trono Partido, `Winds of Mysterious Fortune` Ventos da Fortuna Misteriosa and `Nightfall` Ocaso. Names with no source found stay English, as the brief says.

**Audit:** 917 existing lines back-translated blind; 12 flags.

Fixed:
- `Achievement Window` read "Achievements Tab".
- `Are you sure you want to delete character?` lost `{character}`, `{ignore}` and two sentences.
- `Calendar Events` read "calendar of events".
- `Paste to Chat` read "copy".
- `Realm First!` read "Primeirão!"; it is now the game's "Primeiro do Reino!".
- `Skyriding Races` lost "Races".

Kept: `Card Tooltips` sequências, `Compact Reminders Desc`, `Timeline Click Open`, `Timeline Open`, `Void Assaults`; and `for achievement`, which is dead.

Existing name lines that differ from the game are kept, being the translator's style: Tyrhold, Stables, Love is in the Air (capitals), Slagmire, Hour of Twilight (capitals), The Tomb of Sargeras.

### esES (2026-12-06)

**New lines:**
- 548 base, 54 Plugins (the file had none), and 24 WrathClassic (22 raid names from the game's journal, `Completed`, `Not Completed`).
- Drafted by five subagents from enUS and `esES.lua`'s own words.
- Blind back-translation of all 602 new lines, then a judge: 4 flags, none an error. "curia" is the esES client's word for covenant; `Offsets` and `Rated` were misread by the back-translator.
- 41 official names from the game's tables, for example `Hallow's End` Halloween, `Dreamsurge` Pico Onírico, `Tiragarde Sound` Estrecho de Tiragarde.

**Audit:** 602 existing lines back-translated blind; 4 flags.
- Fixed: `Battle` (Blizzard's Pet Battles category) read "Duelo"; it is now "Combate".
- Kept: `Covenant Sanctums` (curia, the client's term), `Decor Duel`, `Timeline Open`.

### esMX (2026-12-06)

**New lines:**
- The same keys as esES: 548 base, 54 Plugins, 24 WrathClassic.
- Adapted from the esES drafts by two subagents that compared `esMX.lua` with `esES.lua`. 45 lines changed, all following esMX's own choices: agregar, mouse, obtener, administrador, ancho, Pactos for covenant, fortalezas for garrisons, Shift.
- The adapted lines were not back-translated separately: they are the esES lines, whose back-translation found nothing, with esMX's word swaps.
- 45 official names from the game's esMX tables, among them `Nokhudon Hold` Fuerte Nokhudon.

**Audit:** `Battle` is now "Combate", as in esES.

### itIT (2026-12-06)

**New lines:**
- 548 base, 54 Plugins (the file had none), and 24 WrathClassic (22 raid names from the game's journal, `Completed`, `Not Completed`).
- Drafted by five subagents from enUS and `itIT.lua`'s own words.
- Blind back-translation of all 602 new lines, then a judge: no findings.
- 50 official names from the game's tables, for example `Noblegarden` Festa di Nobiluova, `Dreamsurge` Sovronirico, `Stormsong Valley` Valle dei Sacraonda.
- Two of the tables' hits were wrong and keep the draft: `Stables`, whose areatable row is untranslated in itIT, and `Shipyard`, which matched a subzone named "Porto".

### koKR (2026-12-06)

**New lines:**
- 436 base, 46 Plugins, and 23 WrathClassic (the 22 raid names from the game's journal, and `Not Completed`).
- Drafted by four subagents from enUS and `koKR.lua`'s own words.
- Blind back-translation of all 482 new lines, then a judge: 4 flags, none an error. `Pandaren` 판다렌 and the placeholder filter use the file's word 예시; the browsing history uses the file's 검색 기록.
- 30 official names from the game's tables, for example `Grand Hunts` 사냥의 제전, `Kalimdor Cup` 칼림도어 우승컵, `Thaldraszus` 탈드라서스. `Stables` and `Shipyard` keep the draft, since their areatable rows are untranslated.

**Audit:** 785 existing lines back-translated blind; 19 flags.

Fixed, and their new text back-translated blind:
- `Achievement is excluded` and `Achievement is watched` read as commands ("exclude this achievement", "add this achievement to {watchList}") in a tooltip that states a fact.
- `Always show realm Desc` said "always show characters on other servers".
- `Compact Achievements Desc` said the window shrinks to 2/3.
- `Make windows movable Desc` lost the calendar and the Data Manager.
- The three offset descriptions were outdated: they said "does not apply to other addons" and lost `{addonName}`.
- WrathClassic `Dire Maul` read 높은 망치; it is now the game's 혈투의 전장. Azjol-Nerub is now 아졸네룹.

Kept:
- Dead keys: `Aki the Chosen`, `Community Feast: Ready`.
- Fitting: `Achievement points earned by`, `Achievement was Not Earned by Me`, `Criteria of`, `Guide Travel`.
- Back-translator misreadings: the date format guide, `Timeline Nothing In View`, `Timeline Nothing To Show`, and the timeline's 표시 ("show").

### deDE, frFR, ruRU and the rule (2026-12-06, last PR)

**Audit:** every line back-translated blind: deDE 1306, frFR 1338, ruRU 1377. Judges flagged 24, 33 and 34 lines; each was read against the translation.

Fixed in deDE:
- `Paste to Chat` read "copy".
- `up until the start of` read "until the end of".
- `weeks ... of season` read "{firstWeek} weeks of {lastWeek} weeks".
- `Cross-Expansion` read "across addons"; `Glory` read "Standard"; `Side Window` read "Scroll-Leiste".
- `Exclude Excluded achievements` read "search excluded achievements".
- `Include all` is now "Alle einbeziehen" (client-fixes left it out of scope).
- The transmog set line, and `Copy Account Wide to Character`.
- `{Kategorie}` is back to `{category}`.
- Mechanical: `{Version}`, `{Warband}` and `{TemporarilyObtainable}` now have the case `ReplaceVars` needs.
- All 62 WrathClassic names lose their trailing space and follow the game's journal.

Fixed in frFR:
- The delete-character question lost `{character}`, `{ignore}` and two sentences.
- `Error Tabs Order` lost its three placeholders.
- `{exclus}` and `{Catégorie}` are back to `{excluded}` and `{category}`; `{non disponible}` is back to `{notObtainable}`.
- `Show Other Faction Warband as Completed Desc` had stray braces.
- `Reset view on open Desc` said "first category".
- 13 place names carried an "Tempête élémentaire :" or "Assaut de Fyrakka :" prefix that the event already gives ({storm, place} in `EventData.lua`).
- 13 ElvUI and GW2_UI skin descriptions lost their menu path.
- `The Eye` is now the game's L'Œil.

Fixed in ruRU:
- The two Export options read "add".
- `Keep current character` read "symbol".
- `Rated` read "valuable"; `Search Descriptions` read "search decoding"; `Show Criteria If` read "category".
- `Warband Header Color Desc` swapped enabled and disabled.
- `Realm First!` is now the game's "Первый в игровом мире!".
- Also fixed: `up until the start of`, `Achievements width offset`, `Layout`, `Print map info w/o reload`, `Reset view on open Desc`, `Help Calendar Arrow Term`, `tab` ("исп"), and `EllesmereUI Desc`.
- 7 WrathClassic names now follow the game's journal: `The Eye` Око, `Temple of Ahn'Qiraj`, and capitals.

Fixed in all three: the stale `Zygor Guides Viewer Desc` (it described the old Blizzard-tab plugin).

Kept:
- The game's own names: Sturmheim, Tausendwinter, Эпох+, Могу.
- Translator style: German "Bald" for Next, the French typographic apostrophes, the Russian temporal fragments.
- Placeholders a translation names directly (`Show Warband Icon` "du bataillon").
- Dead keys.

**New lines:** deDE and frFR get their 5 Plugins phrases (EllesmereUI and the tab spacing note), written by the session.

**The rule:**
- `locale-complete` (`.claude/tools/LocaleComplete.ps1`, run by `Check-Repo.ps1`; `Test-LocaleComplete.ps1` with `fixtures/locale-complete/`) finds 0 missing lines on this branch. Its test passes: `pass` gives nothing, and `fail` gives exactly the two missing keys (one differs only by case).
- Departure from the brief, decided by the session: the skipped keys are in `.claude/tools/Check-Repo.locale-skip`, not `Check-Repo.ignore`, whose name field cannot hold a key with spaces.
- The skip list holds the 140 dead keys, `Export to CSV Desc` and the 40 WrathClassic dungeon names out of scope.

### Audit findings of esMX and itIT existing lines (2026-12-06; fixed in their PRs)

- esMX: `Battle` "Duelo" (fixed in the esMX PR); `Dragon Isle Drake Cosmetics` kept (a back-translator misreading).
- itIT, 7 flags, all kept:
  - game terms the back-translator misread: `Delves` Scorribande, `Prey` Preda;
  - wording choices: `Battle` Scontri, `Island Expeditions`, `Most progress` Più progressi, `In` Tra, `Data Manager Most Progress Desc`.

**Other languages, found here and fixed in their own PR:**
- deDE: every WrathClassic dungeon name ends in a space.
- frFR: `The Eye` reads "Donjon de la Tempête" (Tempest Keep).
- ruRU: `The Eye` reads Крепость Бурь, and `Temple of Ahn'Qiraj` is Ан'Кираж.
- koKR: `Dire Maul` reads 높은 망치, and Azjol-Nerub is spelled differently from the game.
- The other WrathClassic differences in frFR and ruRU are typographic: ’ against ', and capitals.

## Approvals

- zhTW and zhCN: review page [Chinese translations: review](https://claude.ai/artifact/QfrsXz3iPR1TtNug9q4ijd) (2026-12-06).
- **All languages** (Krowi, 2026-12-06, on the Chinese page): "just go ahead, i have no way to verify, same for all languages". So D3's per-language approval no longer gates a merge. Each language still gets the blind back-translation and the session's check of every flag, and its findings are recorded here; no review page is published after the Chinese one. Done when 3 is met by this answer.

## Results

- Merged: [#483](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/483) zhTW, [#484](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/484) ptBR, [#486](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/486) esES, [#487](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/487) esMX, [#488](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/488) itIT, [#489](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/489) koKR, [#490](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/490) deDE, frFR, ruRU and the rule.
- Done when 1: the `locale-complete` rule finds 0 missing lines on `main`; its test passes.
- Done when 2: the audit findings above, each fixed or recorded as fine.
- Done when 3: Krowi's answer above.
- Done when 4: `Check-Repo.ps1` clean on each PR, with the post-edit Lua 5.1 check.
- Done when 5: each language's export printed "CurseForge has them all", and enUS had nothing to add. The report from `main` after the last export shows nothing to send in any language. The itIT export also sent two texts of the Transmog Sets fix, merged to `main` in the meantime, with all their translations (its own standing export).

## Follow-ups

None.