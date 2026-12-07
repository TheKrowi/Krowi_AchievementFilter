# Brief: one owner per saved variable, and a leaner saved file
Asked by Krowi (maintainer), 2026-12-07, on a voice call in the session that made the data inventory (branch `analysis/2026-12-07-data-inventory`) and the data-load benchmark (spike branch `spike/2026-12-07-data-load-bench`, never merged; its `docs/work/2026-12-07-data-load-bench/plan.md` holds every measurement quoted here). Builds on [#511](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/511) (an owner for `KrowiAF_SavedData`) and [#508](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/508) (the migrations as one ordered list).
Source: idea.
Status: signed (Krowi, 2026-12-07: "Signed.")

## What you want and why

KAF should add as little as possible to the loading screen, and must never get slower during normal play: play time matters most (Krowi: "it's even more important that the add-on is as performant as possible during normal playtime"). And every saved variable needs an owner, the one place that reads and writes it, so the next change to its shape is safe and nothing grows unnoticed (Krowi: "a function should never write to `KrowiAF_SavedData` itself. It should go via the owner").

What the measurements found (Retail, 2026-12-07; the benchmark's plan file):
- **KAF's saved file is the biggest single cost in its loading screen:** 107-116 ms warm and 134-145 ms cold, for Krowi's 6.5 MB file. 4.0 MB of it is `KrowiAF_Achievements.NotCompleted`: for each of 3,746 achievements, a table per character that has not earned it, keyed by the full GUID: about 114,000 small tables for 34 characters (90,736 of them empty `{}`). It grows with every character a player has.
- **The same character is stored by its 20-character GUID in four places** (`CharacterList`, `NotCompleted`, `Completed.EarnedBy`, `Watched`), and a character's identity is held three ways in all (the inventory's DUPLICATE D-01).
- **Only `KrowiAF_Settings` is fully owned and enforced** (the settings store, lint `settings-direct`, `settings-keys`). `KrowiAF_SavedData` got its declared owner in #511, but 30 files still name it directly (45 entries in `.claude/tools/Check-Repo.ignore`, rule `saved-data`), and the owner is a label: any caller may take a key's live table and write into it. `KrowiAF_Achievements` has an owner by habit (`Data/SavedData/AchievementData.lua`, 40 of its 54 mentions) and five other files that read or write it directly. `KrowiAF_DebugTable` and `KrowiAF_MapVerifier` have no owner at all.
- **Some saved data is never read back, or grows without end** (the inventory's LEAK flags): `LastCompleted` (rebuilt before its first use each session), the four event-reminder "already shown" lists (emptied at every login and reload), `Watched` entries of deleted characters, and the Pop Out's two forensic logs, written for every player and never read.

The outcome: each of KAF's eight saved variables has one owner, declared in one place, that alone writes it; everyone else reads. A lint rule and the tests enforce it. The per-character data is stored by a short character id, `NotCompleted` as one array per achievement. The saved file for Krowi's account loads about 50 ms faster in the loading screen and takes about 15 MB less memory for the whole session, and nothing a player does during play gets slower.

## Done when

1. **One owner per saved variable.** A `SavedVariables/` folder, loaded right after the settings store, holds one owner file per saved variable: `SavedData.lua` (moved from `Settings/SavedData.lua`), `Achievements.lua`, `DebugTable.lua`, `MapVerifier.lua`, and `Legacy.lua` declaring `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` as migration-only. `KrowiAF_Settings` stays with the settings store. Each owner declares its keys, the module that owns each key, and the saved variable's format version, and holds the write functions of the core's own keys: `Achievements.lua` those of `KrowiAF_Achievements` (earned by, not earned, criteria progress, Watch List), `SavedData.lua` those of the character registry, the excluded achievements and the other core keys. `Data/SavedData/` is gone: `CharacterData.lua` and `AchievementData.lua` move into their owners, and their 11 callers (21 calls) use the owners. A feature's keys (Event reminders, Pop Out, the Data Manager) keep their write functions in the feature's own folder: the feature declares them at the owner and takes its table only through it, because the core never names a feature (`feature-boundary`). Evidence: the files; a headless scenario that the declared keys equal the keys the code writes, per saved variable.
2. **The owner writes, everyone else reads.** Records are handed out for reading (a tooltip reads `row[id]` directly); every write goes through the owning module's functions. Evidence:
   - Lint: no saved variable named outside its owner files and `Settings/Migrations.lua`; no assignment, `tinsert`, `tremove` or `wipe` into a handed-out record outside its owning module; every key named through an owner is declared. The rule passes on the tree and fails on planted accesses (run in the scratchpad, not committed); its line in `.claude/tools/README.md`.
   - Tests: in test mode each owner logs every write; the suites snapshot the saved variables before and after each step and fail on a change the log does not hold, naming it. Headless and in the in-game `/kaftest` runs. A planted foreign write fails a suite.
3. **No exceptions left.** The 45 `saved-data` entries in `.claude/tools/Check-Repo.ignore` and the direct `KrowiAF_Achievements` accesses in `Features/DataManager/Transfer.lua`, `Gui/AchievementTooltip/MostProgress.lua`, `Gui/AchievementTooltip/OtherFaction.lua`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua` and `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua` go through their owners. Evidence: no `saved-data` or new rule's entry in the ignore file; `Check-Repo.ps1` clean on the whole tree.
4. **A character registry.** `CharacterList` gives each character an `Id`, from a counter (`NextCharacterId`), starting at 1 and never reused; the id-to-GUID lookup is built at load and not saved. Deleting a character removes it from the registry and its id from every structure (`NotCompleted`, `Completed`, `Watched`). Evidence: headless scenarios for add, delete (no other id changes, no stale entry left), and an import of a character the file already knows (keeps its id) and of a new one (next id).
5. **The new formats.**
   - `NotCompleted`: one array per achievement, slot n for the character with id n: `true` not earned with no criteria progress, `false` earned or not tracked, a table the criteria progress as today. Rows are indexed by id, never measured with `#`.
   - `Completed[id].EarnedBy` and `Watched[id]` keyed by character id.
   - `LastCompleted`, the four reminder lists (`ActiveEventPopUpsShown`, `ActiveEventChatMessagesShown`, `UpcomingCalendarEventPopUpsShown`, `UpcomingCalendarEventChatMessagesShown`) live in memory only; `PopoutHideDebug` and `PopoutLifecycleLog` are no longer written.
   - Every other key keeps its format, the tabs included.
   Evidence: the owners' declarations; the headless round trip (6).
6. **The conversion loses nothing.** One numbered migration in `Settings/Migrations.lua` converts an existing file. A headless round trip converts back and compares entry by entry, empty and absent entries included, on: every KAF saved file on this PC (all clients, counts only in any report), synthetic files (empty, missing keys, a string where a table belongs, 100+ characters, a file from before migration 1, Classic files), and generated broken data, where the conversion must never raise. Evidence: the suite, in `Tests/README.md`, green on Retail and Classic.
7. **A failed conversion is safe.** The conversion builds the new data apart, checks it with the same round trip inside the game, and only then puts it in place and removes the old keys. A broken entry is skipped and reported to `LoadDiagnostics`, never an error that stops it. If it still fails: the old data stays untouched on disk, KAF keeps working for the logged-in character (its achievements come from the game), the cross-character parts stay empty, nothing writes the old keys, and at every login and reload the player sees that converting KAF's saved data went wrong, that their data is safe, and where to report it; the error also goes to BugSack. The conversion runs again at every load. Evidence: headless scenarios that force a failure at each step (file unchanged byte for byte, the message once per load, the window and tooltips of the logged-in character working).
8. **A format version per saved variable.** Each owner declares its saved variable's format version, stored in that saved variable; `KrowiAF_Achievements` goes to 2, the rest start at 1. The migration runner checks it before the owner hands the table out. Evidence: a headless scenario per owner.
9. **Nothing slower during play.** A headless benchmark of every play-time path, run on `main` and on the branch with the same saved input: the achievement tooltip (earned by, Most Progress, other faction), earning an achievement, criteria progress, the Data Manager's character views, the Watch List, the Summary page. None slower beyond the benchmark's noise. Evidence: the benchmark's table in `plan.md` and the PR.
10. **The loading screen gains.** The data-load benchmark's timer (spike branch) on Retail, Krowi's file, the same character, before and after: the saved file's time (`SavedVarsToAddonLoaded`) goes from 107-116 ms warm to about 50 ms (expected from the offline measurement: `NotCompleted` 63 ms to 23 ms in the game's file layout; 21 to 6 MB). Evidence: the numbers in `plan.md`.
11. **The Data Manager's exchange format is unchanged.** Export turns ids back into GUIDs; an export made with today's KAF imports into the new format and back out byte for byte the same. Evidence: a headless round trip through export and import.
12. **`/kafwhere clear`** empties `KrowiAF_DebugTable.Where`, in debug mode only; the guide workflow says to run it once a guide is written from the records (the `GuideData` line of `.claude/rules/data.md`). Evidence: a headless scenario; the rule's line.
13. **In game.** Retail and Mists: the converted file of Krowi's account and of a one-character account log in with no new `Read-GameErrors.ps1` row; the suites the change can reach (`Tests/README.md`; at least `datamanager`, `tooltip`, `options`, `memory`, `events`) green. After the merge, follow-ups: Forever and Classic Era at the next release gate (KAF does not load on Forever yet).
14. **The docs follow:** `CLAUDE.md` (*Saved variables*: the owners and the rule), `docs/architecture.md` (load order, the `SavedVariables/` folder, `Data/SavedData/` gone), `.claude/tools/README.md` (the rule), the inventory's LEAK and DUPLICATE rows this closes in `docs/codebase-analysis.md`, a changelog line for players (faster loading, and that an older KAF can't read the converted file).
15. **What a player sees stays as today**, apart from the two changes Decision 7 makes (a reminder no longer skipped right after login; deleting a character clears its Watch List entries). In particular: the Watch List's `AccountWide` entries keep their meaning; watched and excluded achievements the data does not know are handled as today (inventory suggestion S-020); the Summary's latest-achievements list keeps today's content (S-036); importing over a character the file knows merges as today (S-054); "Ignore" keeps what it keeps today (S-052, S-055). Evidence: the play-time benchmark's paths also compare their output on `main` and on the branch.
16. **Checks:** `Check-Repo.ps1` clean on the whole tree; the headless suites the change can reach, Retail and Classic; `krowi:taint-reviewer` on the event and frame code touched; `/code-review` findings fixed or listed in the PR.

## Decisions

All answered by Krowi on the voice call, 2026-12-07, in his words where quoted.

### Decision 1: how `NotCompleted` is stored
- **Arrays per achievement, one slot per character id (chosen).** Loading screen: `NotCompleted` 63 to 23 ms offline in the game's layout, 21 to 6 MB; during play a plain index, as fast as today or faster; no packing at logout.
- Strings per achievement: 3 ms to load, but each tooltip unpacks (9 to 41 us) or everything is unpacked after login (+40 ms, the memory saving gone).
- Lean tables (ids, `true` for empty): 63 to 53 ms only.
- Answer: arrays. Ids start at 1 so the id is the slot (Krowi: "I would keep them equal"). Krowi rejected any play-time cost, even a first-hover unpack ("even the first time is too long").

### Decision 2: one character list for every structure
- **One registry, ids everywhere (chosen):** `Completed.EarnedBy` and `Watched` keyed by id too, as plain tables (no strings), so "earned by" lookups stay as fast as today.
- Answer: Krowi: "use the same way of storing as not completed. 1 char list assigning ids to chars. Ids are used for everything else to save on data." `Completed` stays a table, not strings (the session's recommendation, accepted: strings would save about 6 ms and slow the earned-by walk 3.6x).

### Decision 3: scope of the conversion to owners
- **All 30 files (chosen):** the exception list ends empty; touches tabs, windows, Pop Out, event reminders and the Data Manager.
- Only the ~14 files the format change touches.
- Answer: Krowi: "it should encompass everything. So all the 30 files." The work is split into stages, each merged and proven on its own (Rollout).

### Decision 4: when the conversion fails
- Answer: KAF keeps working for every player (Krowi: "the add-on should keep working for everybody"); the player is told that something went wrong, that their data is safe, and to report it; it happens at every load until fixed. The session's defences against a failure (bad entries skipped and reported, all or nothing, the in-game round trip, the tests on real and broken files) are hard requirements (Done when 6, 7).

### Decision 5: versions, downgrades, beta
- Answer: a format version per saved variable (Krowi: "there should be a version number so we can easily change it and track everything"). Downgrading to an older KAF is not supported (Krowi: "downgrading to an older KAF is not possible anymore"); the changelog says so. No beta: a normal stable release (Krowi: "it's just going to be a release").

### Decision 6: the Data Manager's export and import
- Answer: unchanged, by GUID (Krowi: "if we are going to export IDs, how are we going to map that to the new way of saving?"). Ids are local to one saved file.

### Decision 7: the clean-ups
- `LastCompleted`: dropped from the saved file (Krowi: "I think we can drop it").
- Stale `Watched` entries: removed, and deleting a character clears it everywhere (Krowi: "Agreed").
- The four reminder lists: session only (Krowi: "seems like an artifact from the past which can also go").
- `PopoutHideDebug`, `PopoutLifecycleLog`: dropped entirely (Krowi: "drop them entirely, we fixed it").
- `Where`: no cap; `/kafwhere clear` and a rule in the guide workflow (Krowi: "we can clear them after the guide work has finished. This is something that should live somewhere as a rule while writing guides"). The records' format stays: the guides use the area POIs.

### Decision 8: tabs
- Answer: only their access moves to their owner; saving tabs by name instead of position is a later item (Krowi: "this is a fix for a later moment").

### Decided by the session
- **Where the owners live:** `SavedVariables/`, loaded right after `Settings/Store.lua`, because features declare their keys while their files load, before `Data/` (which loads after Features).
- **The owner holds the core's write functions** (Krowi, 2026-12-07, asking why `Data/Records/` was still needed: "Add it that way"): one file per saved variable for all core data, so `Data/SavedData/` goes and `SavedData` names one thing. The features' keys are the exception: their functions stay in the feature, which reaches its table only through the owner.
- **Reads go straight to the records, writes through functions:** a read-only proxy would break `pairs` in Lua 5.1 and cost every read; the write log and snapshots exist only in test mode, so players pay nothing.
- **The format version** is a top-level `Version` key in each owned saved variable, set by its owner; `KrowiAF_Settings.Version` keeps counting the migrations as today.
- **The conversion retries at every load** (migration 1, the old settings import, keeps its once-per-version retry; inventory suggestion S-045 is about that one and stays open), because Krowi wants the player told at every load; it costs the conversion's time (about 250 ms in game for Krowi's file, once on success) only while it keeps failing.
- **The failure message** is one chat line in KAF's colour at each load, plus the error to BugSack; its text goes through the localization rules (every locale).

## Rollout

Each stage is its own PR from this work folder, merged by the session once its checks pass; no stage changes what a player sees until stage 3.
1. **Owners and the rule.** `SavedVariables/` with the five owner files, `Data/SavedData/` moved into them, the declarations, the format versions, the lint rule with today's accesses listed as exceptions, the test write log and snapshots. No data changes.
2. **Every access through its owner.** The 30 files and the 5 `KrowiAF_Achievements` bypassers, one area at a time (characters, achievements, tabs, windows, Pop Out, event reminders, Data Manager); each removes its exception entries. No format changes.
3. **The new formats and the conversion.** The character registry, `NotCompleted` arrays, ids in `Completed` and `Watched`, the clean-ups, the migration, the failure path, `/kafwhere clear`. The round trips, the play-time benchmark and the loading-screen measurement.
4. **Release (gated):** through `krowi:release` on Krowi's go, as for every release.

## Undo

- Stages 1 and 2: revert the merge commit; no saved data changed.
- Stage 3 before a release: revert the merge commit; only test files were converted.
- Stage 3 after a release: the conversion is one way (`Settings/Migrations.lua` runs once). It loses nothing (Done when 6), so a later numbered migration can convert back to the old shape if ever needed; for one logout the game's own `Krowi_AchievementFilter.lua.bak` holds the previous file. An older KAF cannot read the converted file (Decision 5).

## Areas of concern

Global:
- Data leaving the machine: none; counts of other clients' saved files only, never their contents.
- Money: none.
- Live devices: the local game clients, started only through the kit (asked first when the PC was used in the last 5 minutes).
- Irreversible: the conversion of players' saved files at release (Undo; Done when 6, 7).

Kit (`WowPlaybook.md`):
- Taint and secret values: no new hook on Blizzard frames; the event reminders' and window code touched go through `krowi:taint-reviewer`.
- Every client the TOCs claim: Retail and Mists in this work; Classic data shapes in the round trip; Forever and Era as follow-ups.
- Blizzard API changes: none used new.
- Other addons on the same frames: none touched; the plugins' saved data is not KAF's.
- Saved variables: the core of this brief (Decisions 1-8, Undo).
- Every locale: the failure message in all 11.
- Embedded libraries: none changed; Krowi_Options keeps its keys in `OptionsWindow`, owned by the options window.
- Data snapshots: unchanged (no data file changes).
- Player-facing text: the failure message and the changelog line, checked at review.

Repo (`docs/sdlc-playbook.md`):
- Plugins and skins: none touched.
- The data snapshots and the headless pipeline: the pipeline loads the saved data in the suites; snapshots unchanged.
- Background jobs that allocate: the login walk writes into arrays in place; the `memory` suite covers it.

### Rules nothing enforces
- A write that reaches a record through a parameter or an upvalue the lint cannot follow: caught only by the test write log, in the runs that exercise it.
- Running only the suites the change can reach (repo list).
- Asking Krowi before a client start after recent input (repo list).

## Needs you
- Only something this brief did not foresee, and the release (gated).
- The signature covers: the branch `feature/2026-12-07-saved-data-owners` and its stage branches, their pushes and PRs, merging each stage, the scripts and the headless and in-game test runs, deploying test builds to the local clients, reading the counts of every KAF saved file on this PC, and converting copies of Krowi's saved file in the scratchpad (never the game's own file).

## Out of scope
- Tabs saved by name instead of position (inventory suggestion S-001): a later item.
- `Completed` as strings.
- Loading only enUS and the player's locale, keeping the tests out of the player build, stripping the data files at packaging, the frame budget after login, the eager assert message in `AddAchievementData`: the benchmark's other findings, each its own item.
- `KrowiAF_Settings`: already owned and enforced.
- Clearing Krowi's current 82 `Where` records: Krowi runs `/kafwhere clear` once it ships.

### The inventory's rebuild suggestions
From [REBUILD_SUGGESTIONS.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/analysis/2026-12-07-data-inventory/analysis/data-inventory/REBUILD_SUGGESTIONS.md):
- **Done by this work:** S-024 (the "already reminded" records for the session only).
- **In part:** S-051 (the Pop Out logs go; the taint probe's default stays), S-052 (deleting a character clears everything keyed by it; what Ignore keeps is not restated in the Data Manager), S-064 (`/kafwhere clear` clears `Where` only, not the test runs, history or pictures).
- **Their code moves to an owner, their behaviour stays** (Done when 15), each still open: S-001, S-002, S-005, S-006, S-019, S-020, S-031, S-036, S-044, S-046, S-053, S-054, S-055, S-058, S-059, S-062, S-063, S-065. S-046 (a profile that follows a renamed character) becomes possible by character id, but `KrowiAF_Settings` is not changed here.
- **Unrelated:** the other 43.