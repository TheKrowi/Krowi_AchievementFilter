# Brief: one locale file per language, chosen by the .toc
Asked by Krowi (maintainer), 2026-12-09: "I want to move away from curseforge i think and have just the files in github versioned. I also want to explore if we can get rid of certain texts and maybe merge files so we don't need 3 files per language", then "briefs for: 1 file per language, 139 unused texts". Source: idea, after the locale spike ([plan.md on spike/2026-12-09-locale-toc](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/spike/2026-12-09-locale-toc/docs/work/2026-12-09-locale-toc/plan.md)).
Status: draft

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

1. **`Localization/` holds one file per language** (`enUS.lua` and ten more), `Locale.lua` and `Shared.lua`; `Files.xml` and the 22 `Plugins` and `WrathClassic` files are gone, and the `.toc` lists `enUS.lua` and each language file with its `AllowLoadTextLocale` condition. Shown by: the diff.
2. **Each client runs only English and its own language's file.** Shown by: a temporary recorder build (the spike's `Spike.lua`/`SpikeEnd.lua`, not committed) on German Retail (enUS and deDE ran) and English Mists (enUS only).
3. **Every text is the same as on `main`, except the English "Not earned by:" line, which now has its `%s`.** Shown by: the recorder's full text list before and after, on German Retail and English Mists, compared offline.
4. **Loading the texts is faster**: on German Retail the locale files take under 5 ms per `/reload` (15 ms on `main`). Shown by: the recorder.
5. **No KAF Lua error** on either client after the runs. Shown by: `Read-GameErrors.ps1`.
6. **The checks know the new layout.** `locale-complete`, `feature-texts` and `locale-unused` read one file per language; a new rule, `locale-order`, fails when a language file's keys are not in enUS's order; each has a test with a failing fixture; `Check-Repo.ps1` is clean. The headless pipeline and the suites `Tests/README.md` names for the locale files are green.
7. **(D1 A) Nothing in KAF still routes texts through CurseForge:** no `AUTOGENTOKEN` marker or "Exported at" stamp, the `enus-autogen` rule retired, `.claude/rules/localization.md`, `docs/how-to/update-localization.md`, `CONTRIBUTING.md` and the other how-tos say how a text is added and translated here, and how a translator sends one (a pull request or an issue). The last CurseForge import is committed before the merge (Rollout 2). The kit's PR (Rollout 6) is merged.
8. **Krowi_Util and the other `Libs/` are unchanged** (`git diff main -- Libs` shows only KAF's own `Libs/Libs.lua`).
9. A changelog line for the English tooltip fix and the faster load.

## Decisions

**D1. Does KAF leave CurseForge's localization project?**
- **A (recommended): yes, GitHub only.** Players notice nothing. Before leaving, one last report and import, so no translation made on CurseForge is lost. Then KAF's files are the only source: the `AUTOGENTOKEN` marker and the stamps go, new texts are added in order in all eleven files by the change that needs them (as the `feature-texts` and `locale-complete` rules already demand), and `krowi:localization` is no longer run for KAF. Costs: a kit PR (`WowAddons.md`'s Localization line and `WowPlaybook.md`'s standing export permission name only the repos still on CurseForge; `Sync-Localization.ps1` refuses a checkout whose files have no marker, so nobody runs it on KAF by mistake); the CurseForge translators (one ruRU translator in October) lose their channel unless they come to GitHub. A note on the CurseForge project pointing to GitHub is a click of yours (Needs you, optional). CurseForge keeps its phrases; nothing is deleted there, so going back stays possible.
- **B: stay on CurseForge with one namespace.** The merged files map to the Base namespace; the 119 Plugins and WrathClassic phrases are exported into it with their translations and deleted from their namespaces (`-Export -Delete`, twice). The kit stays as it is, and every work item keeps its export step. The marker stays, and imports keep CurseForge's order.
- Without a decision: the merge cannot map its files; nothing starts.
- Answer: —

**D2. Does the `.toc` choose the language files, with KAF's own text table instead of AceLocale?**
- **A (recommended): yes, as the spike did.** Each `/reload` and login spends about 3 ms on texts instead of 15 (German Retail), and English players see the character names on "Not earned by:" again. The same 33 file heads change anyway; doing it with the merge is one change instead of two. Krowi_Util stays as it is: only KAF's `Libs/Libs.lua` stops asking it for AceLocale (`InitLocalization`). The plugin API (`KrowiAF.PluginsApi:LoadPluginLocalization(L)`) still hands plugins a table they write into.
- **B: merge only, AceLocale stays.** All eleven files still load on every client (about 15 ms per reload); the English tooltip bug stays for its own fix.
- Without a decision: B.
- Answer: —

**Decided by the session:**
- **Order inside a file:** one list in enUS's order, which is CurseForge's today (alphabetical, case ignored), with the Plugins and WrathClassic texts merged into it and the few texts added since the last import moved to their place. Every language file follows enUS's order; `locale-order` keeps it, so a diff between two languages lines up. No sections: the key names already group (`ElvUI ...`, `Timeline ...`).
- **The 62 dungeon names stay**, in the language files, under one comment: Titan may need them and cannot be checked here. On Retail and Mists they cost 62 table entries and are never read.
- **`Completed` and `Not Completed`** go into every language's file; `Shared.lua` keeps setting Blizzard's strings on Retail after the files.
- **The spike's probes and recorder stay out of `main`**; the recorder runs only as a temporary build for Done when 2-4.
- **The checks first:** the rule changes are harness work and are planned in `plan.md` before the build (the signature covers it).

## Rollout

1. Once the unused-texts work is merged: this branch merged with `main`.
2. **(D1 A) The last import:** `Sync-Localization.ps1` report, then `-Import -WhatIf` and `-Import`, in its own commit. A conflict or a translation to send stops here and comes back to you.
3. The merge: eleven files, the `.toc`, `Locale.lua` and the heads (D2 A), `Shared.lua`'s "Not earned by:" line, `Libs/Libs.lua`; `Files.xml` and the 22 files removed.
4. The checks: `locale-complete`, `feature-texts`, `locale-unused`, the new `locale-order`, the headless loader; `enus-autogen` retired (D1 A); their fixtures and README rows.
5. The docs: `.claude/rules/localization.md`, the how-tos, `CONTRIBUTING.md`, `docs/architecture.md`'s load order, the changelog line.
6. **(D1 A) The kit PR** (from a kit worktree, merged by the session): `WowAddons.md`, `WowPlaybook.md`, `Sync-Localization.ps1`'s refusal with its test.
7. In game: deploy the recorder build, German Retail and English Mists, `main` first, then the branch (Done when 2-5); then the branch without the recorder, `/reload`, `Read-GameErrors.ps1`. The client starts follow the `-State` rule.
8. `/code-review`, the PR, the merge. Back on `main`: the deploys put `main` back on both clients.

## Undo

- Steps 1-5 and 7-8: revert the merge commit; the 33 files and AceLocale come back.
- Step 2: the import's commit is a normal commit; reverting it puts the files back as they were.
- Step 6: revert the kit PR. CurseForge still holds every phrase (D1 A deletes nothing there), so going back to it is the revert plus one export.

## Areas of concern

- Data leaving the machine: only the read of the last report and import (step 2); nothing is sent to CurseForge.
- Money, live devices: none.
- Irreversible: none; CurseForge keeps its data.
- Taint and secret values: none; the files write only KAF's own table, no Blizzard global, no frame.
- Every client the TOCs claim: Retail and Mists tested in game; Titan (38002) not testable here. The condition syntax was proven on five other clients, not on Titan; if Titan ignores the condition, it loads all eleven files and shows the last one's language. Its zhCN and zhTW files load in the `.toc`'s order, as now.
- Blizzard API changes: `AllowLoadTextLocale` is a `.toc` feature of the current clients; nothing in the API changes.
- Other addons on the same frames, plugins and skins: third-party plugins keep `LoadPluginLocalization(L)`; their texts still land in KAF's table.
- Saved variables and migrations: none (the recorder's saved variable stays out of `main`).
- Every locale: all eleven files change; Done when 3 shows no text changes in German and English. The other eight are checked offline only: same keys and values before and after the merge, compared by a script.
- Embedded libraries: none changed; Krowi_Util's, Krowi_Options' and the others' texts keep their AceLocale and their CurseForge projects.
- Data snapshots and the headless pipeline: the loader reads `enUS.lua` through `Locale.lua`; the snapshots do not hold texts.
- Background jobs: none.
- Player-facing text: the changelog line.

### Rules nothing enforces

- A translator's pull request is reviewed like any change; nothing checks a translation's meaning (as today).
- Titan's handling of the `.toc` condition is assumed from the five clients tested.

## Needs you

- **D1, D2**, then the signature.
- Step 2, only if the last import shows a conflict or a translation to send.
- Optional, D1 A: a note on [KAF's CurseForge localization page](https://legacy.curseforge.com/wow/addons/krowi-achievement-filter/localization) that translations now go to GitHub (a click of yours; I prepare the text).
- Client starts in step 7 when `-State` shows input within 5 minutes.

The signature covers: the branch and its pushes, the last import (D1 A), the kit worktree, its PR and its merge, the deploys and client runs of step 7, the PR and its merge.

## Out of scope

- The 139 unread texts: the unused-texts brief.
- The 16 key pairs that differ only in case, and texts that could use a Blizzard global string: `docs/backlog.md`.
- Krowi_ExtendedVendorUI and the libraries: the same change later, each in its own repo, once this one has shipped.
- Krowi_Util's localization helper: unchanged.