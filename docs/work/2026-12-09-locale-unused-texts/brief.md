# Brief: the 139 texts nothing reads leave every locale file
Asked by Krowi (maintainer), 2026-12-09, after the locale spike's findings ([plan.md on spike/2026-12-09-locale-toc](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/spike/2026-12-09-locale-toc/docs/work/2026-12-09-locale-toc/plan.md), "Next idea"): "briefs for: 1 file per language, 139 unused texts". Source: idea; the [docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md) entry "140 locale keys nothing reads" from the [translation sweep](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-06-translation-sweep/brief.md).
Status: done (2026-12-09; signed by Krowi, 2026-12-09: "Signed")

## What you want and why

KAF ships 1424 English texts (1305 base, 55 Plugins, 64 WrathClassic) and the same in ten languages. 139 of them are read by nothing: 138 base, 1 Plugins. Every new language pass, audit and CurseForge sync carries them, and the `locale-complete` rule has to skip them by hand ([Check-Repo.locale-skip](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/.claude/tools/Check-Repo.locale-skip)). Players never see them, so removing them changes nothing in game; it makes every file about 10 % shorter and the next work item (one file per language, [its brief](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-09-locale-one-file/docs/work/2026-12-09-locale-one-file/brief.md)) smaller.

The list is [keys.md](keys.md). They are:
- old event names that the event data now builds from parts (`Assault on Azsuna`, `Community Feast: Active`, `Fated Raids: Castle Nathria (EU)`, `Time Rift: Next`), race tracks (`Ruby Lifeshrine Loop`), old zone and season names;
- leftovers of removed options (`Tutorial`, `FixTabs`, `Show Date Completed Time`, `Loaded`, `Enable Desc`, `Keybindings Desc`), and in Plugins `Alert System Overwrite Desc`;
- `Show Other Faction Warband as Completed` and its `Desc`, read only by an option that is commented out ([Options/Layout.lua:923](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Options/Layout.lua#L923)).

How they were found (2026-12-09, `main` [9195aa9e](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/9195aa9e)): no code file outside `Localization/` quotes the key, and none of the keys the code builds at run time can produce it. Those are traced: `L[rewardTypeName]` (the `RewardType` enum's names), `L[character.Faction]`, `L[entry.Modifier]`, `L[reason]`, `L[textKey]`, the plugins' `"ElvUI " .. name` and their `Desc`, and `"EJ_GetInstanceInfo" .. id` / `"GetCategoryInfo" .. id` in `Localization/Shared.lua`.

The skip list holds two keys the code does read: `Bound Silver` (the reward type's fallback name, [Shared.lua:64](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Localization/Shared.lua#L64); translated everywhere) and `Export to CSV Desc` ([Options/General.lua:524](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Options/General.lua#L524)). The second has no English text (`= true`), so the Export to CSV button on the Debug page shows "Export to CSV Desc" as its tooltip, in English and in the languages that left it so; deDE and frFR translated the key itself ("Als CSV exportieren – Beschreibung"). D2 is about that one.

On CurseForge the 139 hold translations too: deDE, frFR, ruRU and zhCN all 139, zhTW 135, ptBR 91, koKR 38 (820 in the repo's files; CurseForge's own count comes from the report).

## Done when

1. **The 139 keys are in no locale file**, in no language. Shown by: a new `Check-Repo` rule, `locale-unused`, that fails on an enUS key no code reads (the method above, with the run-time prefixes listed in the rule); its test fails on a fixture with one unread key and passes on the branch. `Check-Repo.ps1` is clean on the PR.
2. **The skip list holds only what is still skipped on purpose**: WrathClassic's 62 dungeon names. `Bound Silver` and `Export to CSV Desc` are off it, and `locale-complete` passes without them.
3. **No text a player sees changes, and the files load.** Shown by: the headless suites that read option and window texts (`options`, plus those `Tests/README.md` names for the locale files) green; in game on Retail (German, as the client is set) and Mists: deploy, `/reload`, no new `Read-GameErrors.ps1` row.
4. **(D2 A) Export to CSV has a real description** in English and the ten languages, and a changelog line. Shown by: the diff and `locale-complete`.
5. **No translation made on CurseForge is lost.**
   - **D1 A:** the last `Sync-Localization.ps1` report and import ran before the 139 lines were removed, in their own commit on this branch; nothing is sent to or deleted on CurseForge. Shown by: the report's output in `plan.md` and the commit.
   - **D1 B:** after the merge, `-Export` (D2's text) and `-Export -Delete` of exactly the 139 keys, base and Plugins; the next report shows nothing on CurseForge only and "CurseForge now has every enUS phrase". *(Proven after the merge.)*
6. **The backlog no longer lists** "140 locale keys nothing reads" and, with D2 A, the `Export to CSV Desc` entry.

## Decisions

**D1. Does KAF leave CurseForge's localization project?** Asked here because it decides this work's last step and the whole of [the one-file brief](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-09-locale-one-file/docs/work/2026-12-09-locale-one-file/brief.md), which takes its answer from here.
- **A (recommended): yes, GitHub only.** Players notice nothing. This work runs one last report and import first, so no translation made on CurseForge is lost (in October a ruRU translator sent 31 there; the imports since the AI translation pass brought none). From then on KAF's files are the only source: a text is added and translated in all eleven files by the change that needs it, as the `feature-texts` and `locale-complete` rules already demand, and translators send a pull request or an issue. Nothing is deleted on CurseForge, so going back stays possible. The one-file work removes the marker, changes the docs and the kit; a note on the CurseForge project pointing to GitHub is an optional click of yours.
- **B: stay.** This work deletes the 139 keys on CurseForge after the merge (irreversible there; the repo keeps the translations). The one-file work then moves the 119 Plugins and WrathClassic phrases into CurseForge's Base namespace and deletes them from their two namespaces; every later work item keeps its export step.
- Without a decision: B, today's route.
- Answer: **B** (Krowi, 2026-12-09: "D1 B: stay"). Step 1 does not run; step 5 does.

**D2. Does Export to CSV get its description in this work?**
- **A (recommended): yes.** The Debug page's Export to CSV tooltip says what the button does, in every language; one English line and ten translations, a changelog line under Fixed. It touches the same files, and the key would otherwise stay the one skip-list exception nobody owns.
- **B: no, a later item.** The tooltip keeps showing "Export to CSV Desc"; the key stays on the skip list.
- Without a decision: B by default.
- Answer: **A** (Krowi, 2026-12-09: "D2 A: yes").

**Decided by the session:**
- **A lint rule, not a list.** `locale-unused` replaces the skip list's "nothing reads" part, so a text that loses its last reader is caught in the change that removes it. It is harness work: its plan is in `plan.md` before the build (the signature covers it).
- **The commented-out Warband option keeps its comment; its two texts go.** Should it come back, its texts and their translations come back from git history.
- **One PR**, all 22 files (11 base, 11 Plugins for the one key) and the rule.
- **The 16 key pairs that differ only in case** (`World Map`/`World map`) are all read and stay; see Out of scope.

## Rollout

1. **(D1 A) The last import**, on the branch: `Sync-Localization.ps1` report, `-Import -WhatIf`, `-Import`, its own commit (`locale: CurseForge export of 2026-12-..`). A conflict, or a translation to send that is not one of the 139, stops here and comes back to you.
2. Remove the 139 lines from each language's base and Plugins file, keeping each file's order.
3. The `locale-unused` rule with its fixtures and README row; the skip list cut to the dungeon names; D2's text if A.
4. Checks (Done when 1-4), `/code-review`, the PR, the merge.
5. **(D1 B)** From the updated `main`: `Sync-Localization.ps1` report; then `-Export` (only with D2 A) and `-Export -Delete` with the 139 keys (the base namespace's 138, then `-Namespace Plugins` for its one). The report must list exactly these as "on CurseForge only"; any other key there stops the step and comes back to you.

## Undo

- Steps 1-4: revert the merge commit; the texts and their translations come back from git, and the import's commit with it.
- Step 5 (D1 B): the CurseForge deletion cannot be undone through the API, but the repo's 820 translations stay in git history and a later `-Export` puts them back. Only a translation made on CurseForge alone and never imported would be lost; the report shows whether any exists (as "to take") before the delete, and if so it comes back to you first.

## Areas of concern

- Data leaving the machine: D1 A only reads CurseForge (step 1); D1 B also exports and deletes (step 5). Both through `krowi:localization` and the kit's stored token.
- Money, live devices: none.
- Irreversible: with D1 A none; with D1 B the CurseForge delete (Undo above).
- Taint and secret values: none; no code path changes, only unread texts.
- Every client the TOCs claim (Retail, Mists, Titan): the base and Plugins files load on all; Titan cannot be tested here, and nothing it reads is removed.
- Blizzard API changes: none.
- Other addons, plugins and skins: `Alert System Overwrite Desc` is read by no plugin, ours or third-party (`KrowiAF.PluginsApi` hands plugins the writer, not a reader of this key).
- Saved variables and migrations: none.
- Every locale: all eleven change; nothing visible changes (Done when 3).
- Embedded libraries: none; their texts are their own.
- Data snapshots and the headless pipeline: the headless model loads the enUS file; no snapshot reads these texts.
- Background jobs: none.
- Player-facing text: D2's description and its changelog line (A only).

### Rules nothing enforces

- The run-time key list inside `locale-unused` is kept by hand: a new `L[prefix .. x]` with a new prefix needs its line there, or the rule calls its keys unread. The rule says so in its message.

## Needs you

- **D1, D2**, then the signature.
- Step 1 only on a conflict or an unexpected translation to send; step 5 only if the report shows a key other than the 139 on CurseForge only, or a translation to take for one of them.

The signature covers: the branch and its pushes, the PR and its merge, the deploy and `/reload` on Retail and Mists, with D1 A step 1's import, and with D1 B step 5's `Sync-Localization.ps1 -Export` and `-Export -Delete` of exactly the 139 keys in [keys.md](keys.md) with their translations on CurseForge (820 in the repo's files). Amended before the merge (Krowi, 2026-12-09: "Yes, remove them"): `Left` and `Right`, found by the `locale-unused` rule, join the list, which then holds 141 keys and 840 translations.

## Out of scope

- One file per language, the `.toc` choosing it, and the rest of leaving CurseForge (the marker, the docs, the kit): [the next brief](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-09-locale-one-file/docs/work/2026-12-09-locale-one-file/brief.md).
- The 62 WrathClassic dungeon names: read on Titan, which cannot be checked here; that brief keeps them.
- The 16 key pairs that differ only in case: both halves are read (a setting name in Title Case, the other in a sentence). Merging one means checking each place it shows; it goes to `docs/backlog.md`.
- Texts whose English equals a Blizzard global string: not counted yet.