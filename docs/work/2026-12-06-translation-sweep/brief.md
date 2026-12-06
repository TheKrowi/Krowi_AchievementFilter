# Brief: every phrase translated in every language, and the wrong translations found and fixed
Asked by Krowi (maintainer), 2026-12-06, in D3 of [docs/work/2026-12-06-client-fixes](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-06-client-fixes/brief.md): first every wrong and missing translation, then agreed that the full sweep is a work item of its own (that brief's Out of scope). Source: idea.
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "D1A, D2A, D3A, D4A, signed")

## What you want and why

Players in five languages see a mix of their language and English. The base locale files miss these phrases on `main` (2026-12-06, [d1a8e106](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/d1a8e106)), after [client-fixes](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-06-client-fixes/brief.md) merged its 77 lines ([#477](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/477)):

| Language (file) | Has of enUS's 1299 | Missing |
|---|---|---|
| Spanish, Spain ([esES.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/esES.lua)) | 612 | 687 |
| Spanish, Mexico ([esMX.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/esMX.lua)) | 612 | 687 |
| Italian ([itIT.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/itIT.lua)) | 612 | 687 |
| Portuguese, Brazil ([ptBR.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/ptBR.lua)) | 954 | 345 |
| Korean ([koKR.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/koKR.lua)) | 761 | 538 |
| Traditional Chinese ([zhTW.lua](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/zhTW.lua)) | 1268 | 31 |

The other counts below (namespaces, the missing phrases by area, the audit's candidates) were taken on [d45a2538](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/d45a2538), before client-fixes; the namespaces did not change since.

deDE, frFR, ruRU and zhCN have every base phrase. The two namespaces have gaps of their own:

| Namespace (enUS phrases) | esES, esMX, itIT miss | ptBR | koKR | deDE, frFR, zhTW |
|---|---|---|---|---|
| [Plugins](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/enUS.Plugins.lua) (55): the skin and plugin options | 55 | 53 | 46 | 5 each |
| [WrathClassic](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/enUS.WrathClassic.lua) (64): loads on Mists and Titan | 64 | 58 | 40 | 0 |

Of WrathClassic's 64 phrases, 62 are dungeon names (`EJ_GetInstanceInfo<id>`) that [Localization/Shared.lua:11-25](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/Shared.lua#L11-L25) reads only when the game's own `EJ_GetInstanceInfo` gives no name, that is on Titan (China only, where zhCN and zhTW are complete) or for an instance the client lacks. The other two are `Completed` and `Not Completed`.

On top of the gaps, some translations already there are wrong. Only one has been seen so far: the Chinese Include all, which said "Clear all" (fixed by client-fixes). A first mechanical pass over all ten languages, made while writing this brief, finds more candidates. Each needs checking against the code before it is called wrong, since some enUS strings were the broken ones (`krowi:localization`, step 4):
- **38 lines whose `{name}` placeholders, `%s` or `|c` escapes differ from enUS.** Examples: deDE `{Version}` and `{Warband}`, which `ReplaceVars` does not fill because it is case-sensitive, so the player probably sees the braces; frFR `{non disponible}`, a translated placeholder; zhCN and zhTW `Temporarily Obtainable Text` with a `{thisAchievement}` that enUS no longer has; texts that drop a name enUS fills in (frFR `Error Tabs Order` says only "error in the tab order").
- **124 lines in koKR, ruRU, zhCN and zhTW with Latin words of four letters or more.** Most are probably addon names.
- **Texts identical to enUS:** deDE 93, frFR 66, ptBR 45, ruRU 39, zhCN and itIT 13, esES, esMX and zhTW 11, koKR 9. Many are right as they are (`PvP`), some may be untranslated.
- Translations older than the last change to their enUS text (the Zygor plugin description in deDE, frFR and ruRU still describes the old behaviour), and meaning errors like the Chinese one. Only a read finds those.

The outcome you want: a player in any of the ten languages sees no English the addon could have translated, and no translation that says something other than the English.

### Who has been translating
CurseForge already has every enUS phrase. `Sync-Localization.ps1`'s report on 2026-12-06 shows `to add (0)` in all three namespaces and nothing to take in any language. So the gaps are not waiting for an export: no translator has filled them. The history says the same:
- esES had 94 translations on 2026-10-24 and had 595 before client-fixes (612 now). The 501 between were written by sessions ([45cab09a](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/45cab09a), [2f05b104](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/2f05b104), [7fd81c5a](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/7fd81c5a) and later), mostly under the `feature-texts` rule.
- The four CurseForge imports since then ([b0bce23c](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/b0bce23c), 2026-10-31; [f4e90670](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/f4e90670) and [f4d0db5e](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/f4d0db5e), 2026-11-09; [1feb9f98](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/1feb9f98), 2026-12-04) re-sorted lines in these files and added no phrase. The import before them ([6fcd11ba](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/6fcd11ba), 2026-10-14) left esES at 93.

### What the missing phrases are
The missing phrases of one language, by the code that reads them. Counted on `main`, by the first folder whose files quote the key:

| | esES (703) | ptBR (359) | koKR (549) | zhTW (31) |
|---|---|---|---|---|
| Options pages | 212 | 183 | 168 | 5 |
| Category, event and zone names (`DataAddons/`, `Data/`) | 255 | 85 | 203 | 19 |
| Window, tooltips, API, features | 99 | 45 | 78 | 3 |
| No quoted use found | 137 | 46 | 100 | 4 |

"No quoted use found" covers keys that code builds at run time (`L[key]`, `"EJ_GetInstanceInfo" .. id`) and keys that nothing reads any more. Examples: `Assault on Azsuna` and `Community Feast: Active`, which no file outside `Localization/` names.

## Done when

1. **Every enUS phrase in scope (D1) has a line in every language**, below each file's `AUTOGENTOKEN` marker. Keys nothing reads are the exception: they are listed in [docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md) for removal, not translated, and the count and the rule below skip them through a list in [.claude/tools/Check-Repo.ignore](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/.claude/tools/Check-Repo.ignore), each with its reason, until they are removed. Shown by:
   - the count (method below) printing 0 missing per language and namespace in scope;
   - a `Check-Repo` rule, `locale-complete`, added in the last PR: it fails when an enUS key in scope has no line in some language. Its test shows it fails on a fixture with one line removed and passes on `main`.
2. **Every audit finding (D4) is fixed, or recorded as fine with the reason**, in `plan.md`. Each changed line is shown on its language's review page (D3) with what was wrong. Shown by: the list in `plan.md` and the diff.
3. **You approved each language's review page** (D3) before its PR merged. Shown by: your answer, recorded in `plan.md`.
4. **`Check-Repo.ps1` is clean on each PR**, and the kit's Lua 5.1 syntax check passes on every changed file (post-edit hook). Shown by: the hook and Stop hook output.
5. **After each merge, CurseForge has the language's lines.** The export prints "CurseForge now has every enUS phrase" and "CurseForge has them all". After the last PR, the report shows nothing to send in any language. *(Proven after each merge.)*

No in-game check: a client running in English never runs another language's file (`NewLocale` returns nil, then `if not L then return end`). The syntax check and `Check-Repo` are the proof that a file loads.

**The count**, so it can be repeated: each `Localization/<lang><namespace>.lua` is read below its `AUTOGENTOKEN` line with the kit's `tools\lua51\read-locale.lua`, and its keys are compared with enUS's **case-sensitively**. 16 enUS keys differ from another only in case, so a case-insensitive count gives 1282 instead of 1298 enUS phrases on d45a2538 and 694 esES missing instead of 703.

## Decisions

**D1. Scope and order: what goes in, and in what pieces?**
- **A (recommended): one PR per language, all its gaps and its audit fixes together.** Each PR covers the base file, Plugins and WrathClassic's `Completed` and `Not Completed`, but not WrathClassic's 62 dungeon names (see the last point of this decision). Order:
  1. zhTW (31 lines) with zhCN's audit, small enough to prove the route;
  2. ptBR (345 + 54);
  3. esES (687 + 57);
  4. esMX (687 + 57), from esES with its own words where it already has them: it differs from esES in 103 phrases today (agregar for añadir, mouse for ratón);
  5. itIT (687 + 57);
  6. koKR (538 + 47);
  7. a last PR with deDE's, frFR's and ruRU's audit, their 5 Plugins phrases, and the `locale-complete` rule.

  zhTW's PR also carries its 5 Plugins phrases.

  You notice: after each release, one more language reads fully in its own words; the others are unchanged until their turn. Cost: seven PRs, and your look at one language page at a time (D3). Each key changes once per PR, so no translation is exported twice before an import. That second export is what turns into a CurseForge conflict (`krowi:localization`, Gotchas).
- **B: one PR per area across all languages** (the options pages first, then category and event names, then the rest). You notice: the options window reads fully in all five languages at once, while the category tree stays mixed until a later PR. Cost: each review page holds five languages, and the same key is touched again by the audit's PR, which needs an import between them (asks you).
- **C: one PR for everything.** You notice: every language complete in one release. Cost: one review of about 3,250 new lines and the audit at once, and nothing ships until all of it is done.
- Without a decision: the gaps stay as the table shows.
- Recommendation A: a player gets a whole language at once, you judge one language at a time, and a language's PR touches only its own files. Other work items add lines at the same place in every locale file, so each PR merges `main` in before its own merge.
- **Answer:** A (Krowi, 2026-12-06).
- Decided by the session: the 62 dungeon names stay out. The code reads them only when the game's journal gives no name: on Titan, where Chinese is complete. On Mists the game should give the name; that is an assumption, checked in Rollout step 1, and a name the Mists journal lacks joins the work. Keys nothing reads are not translated and go to `docs/backlog.md` (Out of scope).

**D2. Who writes the texts?**
- **A (recommended): the session, then the CurseForge export after each merge.** Translators on CurseForge can still correct any line, and the next import takes their change (a text changed only on CurseForge is taken). You notice: the five languages are complete within this work item. Cost: tokens, and a text that may read less naturally than a native speaker's.
- **B: CurseForge's translators.** No export is needed: CurseForge has had every phrase all along (What you want, Who has been translating). You notice: nothing changes until someone translates. Since 2026-10-24 no translator added a phrase in these languages. Cost: nothing.
- **C: the session writes, and native speakers are asked to check.** You publish an invitation in the CurseForge description or a GitHub discussion; the text would be yours. You notice: possibly better wording later. Cost: an outward text, and replies to handle.
- Without a decision: B by default, so the gaps stay.
- Recommendation A: B has had six weeks and brought nothing. The session's texts are on CurseForge for any translator to improve, and the import keeps their work: a sync never loses a translation.
- **Answer:** A (Krowi, 2026-12-06).

**D3. How do you judge languages you do not read?**
- **A (recommended): a blind back-translation, and only the doubts reach you.** The session writes each language's lines from a short glossary taken from the file's own words (its Watch List, Include, Exclude, achievement, tab and feature). A fresh subagent that never sees the English then translates every new or changed line back into English. The session compares that with enUS and fixes or flags every line whose meaning differs. You get one private Artifact page per language:
  - the counts;
  - the glossary;
  - the lines still in doubt, in English (enUS, back-translation, why);
  - the audit's changes, each with what was wrong.

  You approve the page or correct lines; the PR merges after that. You read perhaps 10 to 40 lines per language. Cost: one more subagent pass per language.
- **B: the full table per language**, as D4 of client-fixes did: enUS, the translation and its back-translation for every line, about 3,250 lines over the six files. You notice: you see everything. Cost: hours of reading per language.
- **C: no review by you.** The session's checks and the blind back-translation decide, and CurseForge's translators and players' reports catch the rest. You notice: nothing until a report. Cost: nothing for you; a wrong text can ship.
- Without a decision: the PRs wait for a review nobody defined.
- Recommendation A: a back-translation catches meaning errors such as the Chinese "Clear all" without you reading a language, and your attention goes where the session is unsure. For a language you read yourself, say so: its page then shows every line.
- **Answer:** A (Krowi, 2026-12-06).
- Decided by the session: **Blizzard's own names are taken from the game, never translated.** Many of the 255 esES keys under category, event and zone names (203 koKR, 85 ptBR, 19 zhTW) are names the game already translates: zones (`Azsuna`), dungeons (`Brackenhide Hollow`), events (`Community Feast`). A back-translation cannot tell an invented name from the official one, since both come back as the same English. So Rollout step 1 splits those keys into Blizzard names and the addon's own texts, and finds the official source per language: wow.tools.local in that language through a parameterised lookup script under `.claude/`, if the local game data holds it, else the game's localized pages on Wowhead. A name with no official source found stays English and is listed on the review page.

**D4. How deep does the audit of the existing translations go?**
- **A (recommended): the mechanical checks on all ten languages, plus a blind back-translation of every existing line in all ten** (about 10,500 lines, the namespaces included). It finds wrong placeholders, untranslated and outdated lines, and meaning errors like the Chinese one, in translators' lines and sessions' alike. Cost: the largest part of this work's tokens (`Measure-Sessions.ps1` reports it per PR), and more lines on each review page.
- **B: the mechanical checks on all ten, and the back-translation only on what players read most:** the options pages, the buttons and the questions (about a third). Cost: about a third of A's. Meaning errors in category names and tooltips stay unfound.
- **C: the mechanical checks only** (placeholders, case, texts equal to enUS, Latin words in Korean, Russian and Chinese, lines older than their enUS text). Cost: small. A wrong meaning, as in Chinese, is not found.
- Without a decision: only the candidates listed above get looked at.
- Recommendation A: you asked for every wrong translation, and the only one found so far was a meaning error that no mechanical check would have caught.
- **Answer:** A (Krowi, 2026-12-06).
- Decided by the session, from your rule of 2026-10-24 ("you should be able to fix yourself with the skill"): a translator's objective error (a broken placeholder, a wrong meaning) is fixed in the file and sent to CurseForge, replacing the translator's text. Wording that is only a matter of taste is left as the translator wrote it and listed on the review page.

## Rollout

1. **Client-fixes has merged** ([#477](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/477), 2026-12-06), so the work can start: pull `main`, recount with the method above, and write `plan.md` with the counts. Then three sorts:
   - the keys with no quoted use: those built at run time are translated, those nothing reads are listed in `docs/backlog.md` and `Check-Repo.ignore`;
   - the name keys: Blizzard's names, with their official source per language (D3), against the addon's own texts;
   - the 62 dungeon names: whether the Mists journal gives each name (D1).

   The scratch scripts behind this brief's counts are not kept in the repo; the method under Done when is enough to rebuild them, and the `locale-complete` rule takes the count over in the last PR.
2. **Per language, in D1's order, one branch each** (`feature/2026-12-06-translation-sweep-<lang>`, off `main`; this brief's branch merges with the first):
   1. the glossary;
   2. the mechanical audit;
   3. the missing lines, below the `AUTOGENTOKEN` marker in `<lang>.lua` and `<lang>.Plugins.lua`, and `Completed` and `Not Completed` in `<lang>.WrathClassic.lua`;
   4. the back-translation (D3, D4);
   5. the review page;
   6. your approval;
   7. `Check-Repo.ps1`;
   8. the PR, with a changelog line under `### Changed`, for example "Portuguese (Brazil) translation complete";
   9. the review passes of [REVIEW.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/REVIEW.md) (`/code-review`), findings fixed or listed in the PR; `main` merged in; the merge;
   10. the export (`Sync-Localization.ps1 -Export` from the updated `main`).
3. **The last PR:** deDE's, frFR's and ruRU's audit fixes, the 5 Plugins phrases in deDE, frFR and zhTW, and the `locale-complete` rule with its test (`Check-Repo.ps1`, its fixtures, `.claude/tools/README.md`). This is harness work; its plan goes into `plan.md` before it is built, covered by the signature.
4. Back to `main`, remove the worktrees and branches, and close the work.

## Undo

- **Before a language's export:** revert its PR.
- **After the export:** a revert in the repo does not remove the text from CurseForge. The text is then "only there", and the next import brings it back. Undo is a forward correction instead: a new PR with the right text, exported over it. Or you delete the translation on CurseForge's translation page (a click).
- **The `locale-complete` rule:** revert its commit.

## Areas of concern

- **Data leaving the machine:** each language's export to CurseForge after its merge (public translations; covered by the signature, since the standing permission names new and changed strings, not translations of old ones). The back-translation subagents run in this session and send nothing outside; looking up an official name on Wowhead sends only the name's page request. The review pages are private Artifacts until you share one.
- **Money:** none.
- **Live devices:** none. No client is started.
- **Anything irreversible:** an export cannot be taken back through the sync (Undo).
- **Taint and secret values:** none; locale files hold strings only.
- **Every client the TOCs claim:** base and Plugins on Retail, Mists and Titan; WrathClassic on Mists and Titan (`IsClassicWithAchievements`); the dungeon-name fallback only where the game gives no name.
- **Blizzard API changes:** none.
- **Plugins and skins on the frames involved:** the Plugins namespace texts show in the skin and plugin options; no frame changes.
- **Saved variables and migrations:** none. Nothing saved holds a translated text (client-fixes checked this for `Excluded`).
- **Every locale:** the subject. esMX keeps its own words where it differs from esES. A phrase that puts a feature's name in a sentence uses the language's word for "feature" (`.claude/rules/localization.md`).
- **Embedded libraries:** their own locale files (Krowi_Options, Krowi_Menu and others in `Krowi_Libraries`) are not touched (Out of scope).
- **Data snapshots and the headless pipeline:** not affected; they run in English.
- **Background jobs that allocate:** none.
- **Player-facing text:** every line of this work; judged per D3, with the changelog lines in `REVIEW.md`'s style.

### Rules nothing enforces
- The blind back-translation sees no English: only the subagent's prompt holds it to that.
- esMX's own words where it differs from esES: no check knows Latin American Spanish.
- The style of player-facing text: judged at review (`REVIEW.md`; the playbook's list).

## Needs you
- The four decisions above, then the signature.
- Each language's review page (D3), before its PR merges.
- A CurseForge conflict, if a translator changes a line while its PR is open: the skill shows both texts and you pick.
- An import, if a key must change a second time before the next release's import (the skill asks).

The signature covers:
- the branches `feature/2026-12-06-translation-sweep` and `feature/2026-12-06-translation-sweep-<lang>`, their pushes, PRs and merges;
- the locale files in `Localization/`, the changelog and `docs/backlog.md`;
- the `locale-complete` rule, its fixtures and `.claude/tools/README.md` (harness);
- the back-translation subagents;
- the private review pages;
- each language's CurseForge export after its merge.

## Out of scope
- **Removing the keys nothing reads** from enUS: that deletes them and their translations on CurseForge (`-Delete`, which asks you). This work lists them in `docs/backlog.md`.
- **WrathClassic's 62 dungeon names** in esES, esMX, itIT, ptBR and koKR.
- **The libraries' own locale files** (`Krowi_Libraries`).
- **New languages**, and changes to enUS texts: an enUS text the audit finds wrong goes to `docs/backlog.md`.
- **The client-fixes lines** (77, already decided there).