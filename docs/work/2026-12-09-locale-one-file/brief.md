# Brief: one locale file per language, chosen by the .toc
Asked by Krowi (maintainer), 2026-12-09: "I want to move away from curseforge i think and have just the files in github versioned. I also want to explore if we can get rid of certain texts and maybe merge files so we don't need 3 files per language", then "briefs for: 1 file per language, 139 unused texts". Source: idea, after the locale spike ([plan.md on spike/2026-12-09-locale-toc](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/spike/2026-12-09-locale-toc/docs/work/2026-12-09-locale-toc/plan.md)).
Status: done (2026-12-09; signed by Krowi, 2026-12-09: "with typo check added")

## What you want and why

Each of KAF's eleven languages has three files in `Localization/`: the base texts, `Plugins` and `WrathClassic`, 33 in all, listed in `Localization/Files.xml`. The split exists only because CurseForge's localization project has three namespaces. Every client loads all 33 through AceLocale, which throws away the ten languages it does not need: on German Retail that costs about 15 ms per `/reload` and 4.7 MB of Lua garbage (spike, variant A).

You want one file per language, versioned on GitHub, and the files to stay simple to maintain now that sessions write the translations.

What the spike and the findings showed (2026-12-09):
- **The three files of a language never share a key**, in any language, so merging them changes no text.
- **The `.toc` can pick the files** (`deDE.lua [AllowLoadTextLocale deDE]`): proven on Retail, Mists, Anniversary, Era and Forever, both ways (an English-only file never ran on a German client, a German one did).
- **A plain text table can replace AceLocale** (`Localization/Locale.lua` on the spike branch: a missing text reads as its key, `true` as the key). On German Retail all 1454 texts were the same as `main`; the locale files took 2.8-3.4 ms per reload instead of 15, with 0.9 MB of garbage instead of 4.7. On English Retail and Mists the text counts matched `main`.
- **It fixes a bug on English clients:** the achievement tooltip's "Not earned by:" line drops the character names on `main` (AceLocale's English table keeps the first value, so `Shared.lua`'s `%s` never lands; audit item S-034). The spike shows the names.
- **WrathClassic holds 64 texts:** `Completed` and `Not Completed` (Mists has no Blizzard string for them; on Retail `Shared.lua` sets Blizzard's, after the files, so it still wins) and 62 dungeon names that the game gives itself on Mists and that are read only when it does not (`Shared.lua`, `addon.GetInstanceInfoName`), that is maybe on Titan (38002, China), which cannot be checked here.
- **CurseForge's recent part:** the imports of 2026-11-09 (two) and 2026-12-04 only re-sorted lines; the one of 2026-10-31 brought 5 new and 26 changed ruRU Plugins translations and 1 zhCN, from a CurseForge translator. What sits on CurseForge now and not here is unknown until a report runs.

This builds on [the unused-texts brief](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-09-locale-unused-texts/docs/work/2026-12-09-locale-unused-texts/brief.md), which removes the 139 texts nothing reads first; its branch starts from `main` after that one merged.

## Done when

1. **`Localization/` holds one file per language** (`enUS.lua` and ten more) and `Shared.lua` (with D2 A also `Locale.lua`); `Files.xml` (D2 A) and the 22 `Plugins` and `WrathClassic` files are gone. With D2 A the `.toc` lists `enUS.lua` and each language file as `[AllowLoadTextLocale: deDE] Localization\deDE.lua`, the form Blizzard's own Titan `.toc` uses (`wow-ui-source\classic_titan\...\Blizzard_FullscreenBrowser.toc:7`). Shown by: the diff.
2. **(D2 A) Each client runs only English and its own language's file.** Shown by: a temporary recorder build (the spike's `Spike.lua`/`SpikeEnd.lua`, not committed) on German Retail (enUS and deDE ran) and English Mists (enUS only).
3. **Every text is the same as on `main`, with two expected differences:** Retail now also holds the 64 former WrathClassic texts (never read there: `Shared.lua` sets Blizzard's `Completed` and `Not Completed` after the files, and the game names the dungeons), and with D2 A the English "Not earned by:" line has its `%s`. Shown by: the recorder's full text list before and after, on German Retail and English Mists, compared offline; for the other eight languages, the same keys and values before and after, compared offline by a script.
4. **(D2 A) Loading the texts is faster**: on German Retail the locale files take under 5 ms per `/reload` (15 ms on `main`). Shown by: the recorder.
5. **No KAF Lua error** on either client after the runs. Shown by: `Read-GameErrors.ps1`.
6. **The checks know the new layout.** `locale-complete`, `feature-texts` and `locale-unused` read one file per language; a new rule, `locale-order`, fails when a language file's keys are not in enUS's order (with D1 A of the unused-texts brief; with D1 B the imports keep CurseForge's order); a new rule, `locale-missing`, fails when KAF's code reads a literal key enUS does not have (added at the signature); each has a test with a failing fixture; `Check-Repo.ps1` is clean. The headless pipeline and the suites `Tests/README.md` names for the locale files are green.
7. **(Unused-texts D1 A) Nothing in KAF still routes texts through CurseForge:** no `AUTOGENTOKEN` marker or "Exported at" stamp, the `enus-autogen` rule retired, `.claude/rules/localization.md`, `docs/how-to/update-localization.md`, `CONTRIBUTING.md` and the other how-tos say how a text is added and translated here, and how a translator sends one (a pull request or an issue). The kit's PR (Rollout 5) is merged. **(D1 B)** instead: CurseForge's Base namespace holds the 119 former Plugins and WrathClassic phrases with their translations, the two namespaces are empty, and the report shows nothing to send or take.
8. **Krowi_Util and the other `Libs/` are unchanged** (`git diff main -- Libs` shows only KAF's own `Libs/Libs.lua`).
9. A changelog line for the English tooltip fix and the faster load.

## Decisions

**D1. Does KAF leave CurseForge's localization project?** Decided once, in the [unused-texts brief's D1](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-09-locale-unused-texts/docs/work/2026-12-09-locale-unused-texts/brief.md), which is signed first and runs the last import if KAF leaves. What it means here:
- **A (leave):** this work removes the `AUTOGENTOKEN` marker and the stamps, retires `enus-autogen`, adds `locale-order`, rewrites the docs, and opens the kit PR: `WowAddons.md`'s Localization line and `WowPlaybook.md`'s standing export permission name only the repos still on CurseForge, and `Sync-Localization.ps1` refuses a checkout whose files have no marker, so nobody runs it on KAF by mistake. Nothing is deleted on CurseForge.
- **B (stay):** the merged files map to the Base namespace; the 119 Plugins and WrathClassic phrases are exported into it with their translations, then deleted from their two namespaces (`-Export -Delete -Namespace Plugins`, then `WrathClassic`), after the merge. The marker stays and the kit is unchanged.
- Answer: **B** (unused-texts D1, Krowi, 2026-12-09: "D1 B: stay"). The D1 A paths below are not built.

**D2. Does the `.toc` choose the language files, with KAF's own text table instead of AceLocale?**
- **A (recommended): yes, as the spike did.** Each `/reload` and login spends about 3 ms on texts instead of 15 (German Retail), and English players see the character names on "Not earned by:" again. The same 33 file heads change anyway; doing it with the merge is one change instead of two. Krowi_Util stays as it is: only KAF's `Libs/Libs.lua` stops asking it for AceLocale (`InitLocalization`). The plugin API (`KrowiAF.PluginsApi:LoadPluginLocalization(L)`) still hands plugins a table they write into.
- **B: merge only, AceLocale stays.** All eleven files still load on every client (about 15 ms per reload); the English tooltip bug stays for its own fix.
- Without a decision: B.
- Answer: **A** (Krowi, 2026-12-09: "D2A"). Krowi asked whether AceLocale goes completely: no, only for KAF's own texts; Krowi_Util, Krowi_Options and Krowi_PopupDialog keep theirs (Out of scope).

**Added at the signature** (Krowi, 2026-12-09, after asking whether globals as Blizzard's would be better and hearing why not: "with typo check added"): a check that every key the code reads as a literal (`L["..."]`, `addon.L["..."]`) has an enUS line, the reverse of `locale-unused`, for all of KAF's own code; `feature-texts` does this today for feature files only. Done when 6.

**Decided by the session:**
- **Order inside a file:** one list in enUS's order, which is CurseForge's today (alphabetical, case ignored), with the Plugins and WrathClassic texts merged into it and the few texts added since the last import moved to their place. Every language file follows enUS's order, so a diff between two languages lines up; with D1 A `locale-order` keeps it, with D1 B each import does. No sections: the key names already group (`ElvUI ...`, `Timeline ...`).
- **The 62 dungeon names stay**, in the language files: Titan may need them and cannot be checked here. On Retail and Mists they cost 62 table entries and are never read.
- **The prefix form of the condition** (`[AllowLoadTextLocale: zhCN] file`), because Blizzard's own Titan `.toc` uses exactly that form; the spike proved both forms on five other clients.
- **`Completed` and `Not Completed`** go into every language's file; `Shared.lua` keeps setting Blizzard's strings on Retail after the files.
- **The spike's probes and recorder stay out of `main`**; the recorder runs only as a temporary build for Done when 2-4.
- **The checks first:** the rule changes are harness work and are planned in `plan.md` before the build (the signature covers it).

## Rollout

1. Once the unused-texts work is merged (with D1 A, its last import included): this branch merged with `main`.
2. The merge: eleven files; with D2 A the `.toc`, `Locale.lua`, the heads, `Shared.lua`'s "Not earned by:" line and `Libs/Libs.lua`, and `Files.xml` removed; the 22 files removed.
3. The checks: `locale-complete`, `feature-texts`, `locale-unused`, the headless loader; with D1 A the new `locale-order` and `enus-autogen` retired; their fixtures and README rows.
4. The docs: `.claude/rules/localization.md`, the how-tos, `CONTRIBUTING.md`, `docs/architecture.md`'s load order, the changelog line.
5. **(D1 A) The kit PR** (from a kit worktree, merged by the session): `WowAddons.md`, `WowPlaybook.md`, `Sync-Localization.ps1`'s refusal with its test.
6. In game: deploy the recorder build, German Retail and English Mists, `main` first, then the branch (Done when 2-5); then the branch without the recorder, `/reload`, `Read-GameErrors.ps1`. The client starts follow the `-State` rule.
7. `/code-review`, the PR, the merge. Back on `main`: the deploys put `main` back on both clients.
8. **(D1 B)** From the updated `main`: `-Export` (the 119 phrases into Base, with their translations), then `-Export -Delete` of those 119 in Plugins and WrathClassic.

## Undo

- Steps 1-4 and 6-7: revert the merge commit; the 33 files and AceLocale come back.
- Step 5: revert the kit PR. With D1 A, CurseForge still holds every phrase, so going back to it is the revert plus one export.
- Step 8 (D1 B): the deletion in the two namespaces cannot be undone through the API; the phrases and translations stay in Base and in git, and a reverted repo re-exports them.

## Areas of concern

- Data leaving the machine: with D1 A none (the last import belongs to the unused-texts work); with D1 B the export and delete of step 8.
- Money, live devices: none.
- Irreversible: with D1 A none, CurseForge keeps its data; with D1 B the namespace deletion (Undo).
- Taint and secret values: none; the files write only KAF's own table, no Blizzard global, no frame.
- Every client the TOCs claim: Retail and Mists tested in game; Titan (38002) not testable here. Titan's client reads the condition: Blizzard's own Titan files use `[AllowLoadTextLocale: zhCN]` (`Blizzard_FullscreenBrowser.toc:7`) and `AllowLoadGameType` in about 300 lines, so KAF uses the same prefix form.
- Blizzard API changes: `AllowLoadTextLocale` is a `.toc` feature of the current clients; nothing in the API changes.
- Other addons on the same frames, plugins and skins: third-party plugins keep `LoadPluginLocalization(L)`; their texts still land in KAF's table.
- Saved variables and migrations: none (the recorder's saved variable stays out of `main`).
- Every locale: all eleven files change; Done when 3 shows no text changes in German and English beyond the two expected. The other eight are checked offline only, by the script.
- Embedded libraries: none changed; Krowi_Util's, Krowi_Options' and the others' texts keep their AceLocale and their CurseForge projects.
- Data snapshots and the headless pipeline: the loader reads `enUS.lua` through `Locale.lua`; the snapshots do not hold texts.
- Background jobs: none.
- Player-facing text: the changelog line.

### Rules nothing enforces

- A translator's pull request is reviewed like any change; nothing checks a translation's meaning (as today).
- Titan is not run in game: that it loads only its own language rests on Blizzard's own Titan `.toc` using the same form.

## Needs you

- **D2** (D1 is the unused-texts brief's), then the signature.
- Optional, D1 A: a note on [KAF's CurseForge localization page](https://legacy.curseforge.com/wow/addons/krowi-achievement-filter/localization) that translations now go to GitHub (a click of yours; I prepare the text).
- Client starts in step 6 when `-State` shows input within 5 minutes.

The signature covers: the branch and its pushes, the kit worktree, its PR and its merge (D1 A), the deploys and client runs of step 6, the PR and its merge, and with D1 B step 8's export and the deletion of exactly the 119 Plugins and WrathClassic phrases from those two namespaces.

## Out of scope

- The 139 unread texts: the unused-texts brief.
- The 16 key pairs that differ only in case, and texts that could use a Blizzard global string: `docs/backlog.md`.
- Krowi_ExtendedVendorUI and the libraries: the same change later, each in its own repo, once this one has shipped.
- Krowi_Util's localization helper: unchanged.